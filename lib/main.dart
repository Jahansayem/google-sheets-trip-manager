import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'google_sheets_api.dart';
import 'trip_entry_screen.dart';
import 'trip_list_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Trip Manager',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          elevation: 2,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            elevation: 2,
          ),
        ),
        cardTheme: const CardThemeData(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.blue, width: 2),
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Fixed spreadsheet configuration
  static const String _spreadsheetId =
      '1AOF3r9sHncRqVzc1ey55XcCiJthBYfvsg9QYBjB2Hlk';
  static const String _sheetName = 'Sheet1';

  List<List<Object?>> _trips = [];
  bool _isLoading = true;
  late GoogleSheetsApi _sheetsApi;

  @override
  void initState() {
    super.initState();
    _sheetsApi = GoogleSheetsApi(_spreadsheetId, _sheetName);
    _initializeAndLoadTrips();
  }

  Future<void> _initializeAndLoadTrips() async {
    try {
      await _sheetsApi.init();
      await _loadTrips();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load trips: $e')),
        );
      }
    }
  }

  Future<void> _loadTrips() async {
    try {
      final trips = await _sheetsApi.listTrips();
      if (mounted) {
        setState(() {
          _trips = trips.reversed.toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load trips: $e')),
        );
      }
    }
  }

  void _navigateToTripEntry() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TripEntryScreen(
          spreadsheetId: _spreadsheetId,
          sheetName: _sheetName,
        ),
      ),
    );
    // Reload trips if a new trip was added
    if (result == true) {
      _loadTrips();
    }
  }

  void _navigateToTripList() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TripListScreen(
          spreadsheetId: _spreadsheetId,
          sheetName: _sheetName,
        ),
      ),
    );
  }

  void _navigateToTripDetails(int index) {
    if (index >= 0 && index < _trips.length) {
      final trip = _trips[index];
      // Show a detailed trip dialog or navigate to a detailed screen
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('ট্রিপ বিস্তারিত', style: GoogleFonts.tiroBangla()),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDetailRow('তারিখ',
                    trip.isNotEmpty ? trip[0]?.toString() ?? 'N/A' : 'N/A'),
                _buildDetailRow('রুট',
                    trip.length > 1 ? trip[1]?.toString() ?? 'N/A' : 'N/A'),
                _buildDetailRow(
                    'কিলোমিটার', trip.length > 2 ? '${trip[2]} কিমি' : 'N/A'),
                _buildDetailRow(
                    'ফুয়েল', trip.length > 3 ? '৳${trip[3]}' : 'N/A'),
                _buildDetailRow('টোল', trip.length > 4 ? '৳${trip[4]}' : 'N/A'),
                _buildDetailRow(
                    'গাড়ির কাজ', trip.length > 5 ? '৳${trip[5]}' : 'N/A'),
                _buildDetailRow(
                    'ট্রিপ ফি', trip.length > 6 ? '৳${trip[6]}' : 'N/A'),
                _buildDetailRow('নোট',
                    trip.length > 7 ? trip[7]?.toString() ?? 'N/A' : 'N/A'),
                // status removed
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('বন্ধ করুন', style: GoogleFonts.tiroBangla()),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: GoogleFonts.tiroBangla(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: GoogleFonts.tiroBangla()),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('ট্রিপ ম্যানেজার', style: GoogleFonts.tiroBangla()),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _loadTrips,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Add trip button
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _navigateToTripEntry,
                      icon: const Icon(Icons.add),
                      label: Text('নতুন ট্রিপ যোগ করুন',
                          style: GoogleFonts.tiroBangla()),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ),
                // Trip history header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'ট্রিপ ইতিহাস',
                        style: GoogleFonts.tiroBangla(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: _navigateToTripList,
                        child:
                            Text('সব দেখুন', style: GoogleFonts.tiroBangla()),
                      ),
                    ],
                  ),
                ),
                // Trip cards
                Expanded(
                  child: _trips.isEmpty
                      ? Center(
                          child: Text(
                            'কোনো ট্রিপ পাওয়া যায়নি',
                            style: GoogleFonts.tiroBangla(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          itemCount: _trips.length > 5
                              ? 5
                              : _trips.length, // Show max 5 recent trips
                          itemBuilder: (context, index) {
                            final trip = _trips[index];
                            if (trip.isEmpty) return const SizedBox.shrink();

                            return Card(
                              margin: const EdgeInsets.only(bottom: 8.0),
                              child: ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: Colors.blue,
                                  child: Icon(Icons.local_shipping,
                                      color: Colors.white),
                                ),
                                title: Text(
                                  'রুট: ${trip.length > 1 ? trip[1] ?? 'N/A' : 'N/A'}',
                                  style: GoogleFonts.tiroBangla(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'তারিখ: ${trip.isNotEmpty ? trip[0] ?? 'N/A' : 'N/A'}',
                                      style: GoogleFonts.tiroBangla(),
                                    ),
                                    Text(
                                      'কিলোমিটার: ${trip.length > 2 ? trip[2] ?? 'N/A' : 'N/A'} কিমি',
                                      style: GoogleFonts.tiroBangla(),
                                    ),
                                  ],
                                ),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'ট্রিপ ফি',
                                      style: GoogleFonts.tiroBangla(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    Text(
                                      '৳${trip.length > 6 ? trip[6] ?? '0' : '0'}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                      ),
                                    ),
                                  ],
                                ),
                                onTap: () => _navigateToTripDetails(index),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
