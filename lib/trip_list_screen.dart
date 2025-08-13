import 'package:flutter/material.dart';
import 'google_sheets_api.dart';

class TripListScreen extends StatefulWidget {
  final String spreadsheetId;
  final String sheetName;

  const TripListScreen({
    Key? key,
    required this.spreadsheetId,
    required this.sheetName,
  }) : super(key: key);

  @override
  State<TripListScreen> createState() => _TripListScreenState();
}

class _TripListScreenState extends State<TripListScreen> {
  late GoogleSheetsApi _sheetsApi;
  List<List<Object?>> _trips = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _sheetsApi = GoogleSheetsApi(widget.spreadsheetId, widget.sheetName);
    _initializeAndLoadTrips();
  }

  Future<void> _initializeAndLoadTrips() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await _sheetsApi.init();
      await _loadTrips();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load trips: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadTrips() async {
    try {
      final trips = await _sheetsApi.listTrips();
      setState(() {
        _trips = trips;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load trips: $e')),
        );
      }
    }
  }

  Future<void> _deleteTrip(int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Trip'),
        content: const Text('Are you sure you want to delete this trip?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _sheetsApi.deleteTrip(index);
        await _loadTrips();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Trip deleted successfully!')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete trip: $e')),
          );
        }
      }
    }
  }

  // Status editing has been removed.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver - My Trips (with Income)'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTrips,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _trips.isEmpty
              ? const Center(
                  child: Text(
                    'No trips found',
                    style: TextStyle(fontSize: 18),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadTrips,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _trips.length,
                    itemBuilder: (context, index) {
                      final trip = _trips[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Date: ${trip.isNotEmpty ? trip[0] : ''}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text('Route: ${trip.length > 1 ? trip[1] : ''}'),
                              Text('Fuel: ${trip.length > 3 ? trip[3] : ''}'),
                              Text('Toll: ${trip.length > 4 ? trip[4] : ''}'),
                              Text('Maint: ${trip.length > 5 ? trip[5] : ''}'),
                              Text(
                                  'Trip Fee: ${trip.length > 6 ? trip[6] : ''}'),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () => _deleteTrip(index),
                                    icon: const Icon(Icons.delete),
                                    label: const Text('Delete'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  // Status color mapping removed.
}
