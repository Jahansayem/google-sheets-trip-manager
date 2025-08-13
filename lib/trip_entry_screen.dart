import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'google_sheets_api.dart';

class TripEntryScreen extends StatefulWidget {
  final String spreadsheetId;
  final String sheetName;

  const TripEntryScreen({
    Key? key,
    required this.spreadsheetId,
    required this.sheetName,
  }) : super(key: key);

  @override
  State<TripEntryScreen> createState() => _TripEntryScreenState();
}

class _TripEntryScreenState extends State<TripEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController();
  final _routeController = TextEditingController();
  final _kmController = TextEditingController();
  final _fuelController = TextEditingController();
  final _tollController = TextEditingController();
  final _maintController = TextEditingController();

  final _tripFeeController = TextEditingController();
  final _notesController = TextEditingController();

  bool _isLoading = false;
  late GoogleSheetsApi _sheetsApi;

  @override
  void initState() {
    super.initState();
    _sheetsApi = GoogleSheetsApi(widget.spreadsheetId, widget.sheetName);
    _initializeApi();
    _dateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  Future<void> _initializeApi() async {
    try {
      await _sheetsApi.init();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to initialize API: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    _routeController.dispose();
    _kmController.dispose();
    _fuelController.dispose();
    _tollController.dispose();
    _maintController.dispose();

    _tripFeeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  Future<void> _submitTrip() async {
    final formState = _formKey.currentState;
    debugPrint('submitTrip: starting. formState=$formState');
    if (formState == null) {
      debugPrint('submitTrip: formState is null, aborting submit');
      return;
    }
    if (!formState.validate()) {
      debugPrint('submitTrip: validation failed.');
      return;
    }

    setState(() {
      _isLoading = true;
    });
    debugPrint(
        'submitTrip: set _isLoading=true; form now removed? formState=${_formKey.currentState}');

    try {
      // Ensure API is initialized before adding a trip to avoid null client issues
      await _sheetsApi.init();
      debugPrint('submitTrip: GoogleSheetsApi.init completed');
      final id = DateTime.now().millisecondsSinceEpoch.toString();
      final rowData = <Object>[
        _dateController.text.trim(),
        _routeController.text.trim(),
        _kmController.text.trim(),
        _fuelController.text.trim(),
        _tollController.text.trim(),
        _maintController.text.trim(),
        _tripFeeController.text.trim(),
        _notesController.text.trim(),
        id,
      ];
      debugPrint('submitTrip: prepared rowData length=${rowData.length}');

      await _sheetsApi.addTrip(rowData);
      debugPrint('submitTrip: addTrip succeeded');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('ট্রিপ সফলভাবে যোগ করা হয়েছে!',
                  style: TextStyle(fontFamily: 'TiroBangla'))),
        );
        debugPrint(
            'submitTrip: about to _clearForm. _isLoading=$_isLoading; formState before clear=${_formKey.currentState}');
        _clearForm();
        Navigator.pop(context, true); // Return true to indicate success
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Failed to add trip: $e';

        // Provide more helpful error messages for common issues
        if (e.toString().contains('403') ||
            e.toString().contains('permission')) {
          errorMessage =
              'Permission denied: Make sure your spreadsheet is shared with the service account email:\npickup-truck@pickup-truck-468815.iam.gserviceaccount.com\nwith Editor permissions.';
        } else if (e.toString().contains('404') ||
            e.toString().contains('not found')) {
          errorMessage =
              'Spreadsheet not found: Please check if the Spreadsheet ID is correct and the sheet exists.';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'OK',
              onPressed: () {},
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        debugPrint('submitTrip: finally set _isLoading=false');
      }
    }
  }

  void _clearForm() {
    debugPrint('clearForm: formState=${_formKey.currentState}');
    _formKey.currentState?.reset();
    _dateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _routeController.clear();
    _kmController.clear();
    _fuelController.clear();
    _tollController.clear();
    _maintController.clear();
    _tripFeeController.clear();
    _notesController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ড্রাইভার - ট্রিপ এন্ট্রি'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _dateController,
                        decoration: const InputDecoration(
                          labelText: 'তারিখ',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                        readOnly: true,
                        onTap: _selectDate,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please select a date';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _routeController,
                        decoration: const InputDecoration(
                          labelText: 'রুট',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter route code';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _kmController,
                        decoration: const InputDecoration(
                          labelText: 'কত কিলো',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter KM';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Please enter a valid number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _fuelController,
                        decoration: const InputDecoration(
                          labelText: 'ফুয়েল এমাউন্ট',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter fuel amount';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Please enter a valid number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _tollController,
                        decoration: const InputDecoration(
                          labelText: 'টোল এমাউন্ট',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter toll amount';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Please enter a valid number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _maintController,
                        decoration: const InputDecoration(
                          labelText: 'গাড়ির কাজ',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter maintenance amount';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Please enter a valid number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _tripFeeController,
                        decoration: const InputDecoration(
                          labelText: 'ট্রিপ ফি',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter trip fee';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Please enter a valid number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _notesController,
                        decoration: const InputDecoration(
                          labelText: 'নোট',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _submitTrip,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text(
                            'নতুন ট্রিপ যোগ করুন',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
