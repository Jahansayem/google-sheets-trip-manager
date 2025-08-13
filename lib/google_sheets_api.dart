import 'package:googleapis/sheets/v4.dart' as sheets;
import 'package:googleapis_auth/auth_io.dart';
import 'package:flutter/services.dart' show rootBundle;

class GoogleSheetsApi {
  static const _scopes = [sheets.SheetsApi.spreadsheetsScope];
  final String _spreadsheetId;
  final String _sheetName;
  sheets.SheetsApi? _sheetsApi;

  GoogleSheetsApi(this._spreadsheetId, this._sheetName);

  Future<void> init() async {
    // Debug: init called
    // Using debugPrint to avoid log truncation in release
    // ignore: avoid_print
    print('GoogleSheetsApi.init: begin');
    final jsonCredentials =
        await rootBundle.loadString('assets/google_service_account.json');
    final accountCredentials =
        ServiceAccountCredentials.fromJson(jsonCredentials);

    final client = await clientViaServiceAccount(
      accountCredentials,
      _scopes,
    );
    _sheetsApi = sheets.SheetsApi(client);
    // ignore: avoid_print
    print('GoogleSheetsApi.init: client ready');
  }

  Future<List<List<Object?>>> listTrips() async {
    if (_sheetsApi == null) {
      throw Exception('GoogleSheetsApi not initialized. Call init() first.');
    }
    // ignore: avoid_print
    print('GoogleSheetsApi.listTrips: fetching from $_sheetName');
    final response = await _sheetsApi!.spreadsheets.values.get(
      _spreadsheetId,
      '$_sheetName!A:Z',
    );
    return response.values ?? [];
  }

  Future<void> addTrip(List<Object> rowData) async {
    if (_sheetsApi == null) {
      throw Exception('GoogleSheetsApi not initialized. Call init() first.');
    }
    // ignore: avoid_print
    print('GoogleSheetsApi.addTrip: appending ${rowData.length} columns');
    // Ensure all values are non-null strings and write to a fixed A:I range
    final normalizedRow = rowData.map((value) => value.toString()).toList();
    final valueRange = sheets.ValueRange(values: [normalizedRow]);
    await _sheetsApi!.spreadsheets.values.append(
      valueRange,
      _spreadsheetId,
      '$_sheetName!A:I',
      valueInputOption: 'USER_ENTERED',
    );
    // ignore: avoid_print
    print('GoogleSheetsApi.addTrip: append completed');
  }

  Future<void> updateTrip(int rowIndex, List<Object> rowData) async {
    if (_sheetsApi == null) {
      throw Exception('GoogleSheetsApi not initialized. Call init() first.');
    }
    final valueRange = sheets.ValueRange(values: [rowData]);
    await _sheetsApi!.spreadsheets.values.update(
      valueRange,
      _spreadsheetId,
      '$_sheetName!A${rowIndex + 1}',
      valueInputOption: 'RAW',
    );
  }

  Future<void> deleteTrip(int rowIndex) async {
    if (_sheetsApi == null) {
      throw Exception('GoogleSheetsApi not initialized. Call init() first.');
    }
    final deleteRequest = sheets.DeleteDimensionRequest(
      range: sheets.DimensionRange(
        sheetId: 0, // Assuming the first sheet, adjust if needed
        dimension: 'ROWS',
        startIndex: rowIndex,
        endIndex: rowIndex + 1,
      ),
    );
    final batchUpdateRequest = sheets.BatchUpdateSpreadsheetRequest(
      requests: [sheets.Request(deleteDimension: deleteRequest)],
    );
    await _sheetsApi!.spreadsheets.batchUpdate(
      batchUpdateRequest,
      _spreadsheetId,
    );
  }
}
