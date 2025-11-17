import 'package:flutter/foundation.dart';
import '../../../database/database_helper.dart';
import '../models/health_record.dart';
import 'package:intl/intl.dart';

/// HealthProvider manages the state of health records
class HealthProvider extends ChangeNotifier {
  // Database helper instance
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // List to hold all health records
  List<HealthRecord> _records = [];

  bool _isLoading = false;

  String? _errorMessage;

  // Getters
  List<HealthRecord> get records => _records;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Load all records from database
  Future<void> loadRecords() async {
    _setLoading(true);
    _errorMessage = null;

    try {
      List<Map<String, dynamic>> recordMaps = await _dbHelper.getAllRecords();

      _records = recordMaps.map((map) => HealthRecord.fromMap(map)).toList();

      print('Loaded ${_records.length} records');
    } catch (e) {
      _errorMessage = 'Failed to load records: $e';
      print(_errorMessage);
    } finally {
      _setLoading(false);
    }
  }

  /// Add a new health record
  Future<bool> addRecord(HealthRecord record) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      // Validate the record before adding
      if (!record.isValid) {
        _errorMessage = 'Invalid record data';
        _setLoading(false);
        return false;
      }

      // Insert into database
      await _dbHelper.insertRecord(record.toMap());

      // Reload all records to update the list
      await loadRecords();

      print('Record added successfully for date: ${record.date}');
      return true;
    } catch (e) {
      _errorMessage = 'Failed to add record: $e';
      print(_errorMessage);
      _setLoading(false);
      return false;
    }
  }

  /// Update an existing health record
  Future<bool> updateRecord(HealthRecord record) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      // Validate the record before updating
      if (!record.isValid) {
        _errorMessage = 'Invalid record data';
        _setLoading(false);
        return false;
      }

      // Check if record has an ID
      if (record.id == null) {
        _errorMessage = 'Cannot update record without ID';
        _setLoading(false);
        return false;
      }

      // Update in database
      int rowsAffected = await _dbHelper.updateRecord(record.toMap());

      if (rowsAffected > 0) {
        await loadRecords();
        print('Record updated successfully: ${record.id}');
        return true;
      } else {
        _errorMessage = 'No record found with the given ID';
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = 'Failed to update record: $e';
      print(_errorMessage);
      _setLoading(false);
      return false;
    }
  }

  /// Delete a health record by ID
  Future<bool> deleteRecord(int id) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      // Delete from database
      int rowsAffected = await _dbHelper.deleteRecord(id);

      if (rowsAffected > 0) {
        _records.removeWhere((record) => record.id == id);

        print('Record deleted successfully: $id');
        notifyListeners();
        _setLoading(false);
        return true;
      } else {
        _errorMessage = 'No record found with the given ID';
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = 'Failed to delete record: $e';
      print(_errorMessage);
      _setLoading(false);
      return false;
    }
  }

  /// Search records by date
  Future<void> searchByDate(String searchQuery) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      if (searchQuery.isEmpty) {
        // If search query is empty, load all records
        await loadRecords();
        return;
      }

      // Search in database
      List<Map<String, dynamic>> recordMaps = await _dbHelper
          .searchRecordsByDate(searchQuery);

      _records = recordMaps.map((map) => HealthRecord.fromMap(map)).toList();

      print('Found ${_records.length} records matching: $searchQuery');
    } catch (e) {
      _errorMessage = 'Failed to search records: $e';
      print(_errorMessage);
    } finally {
      _setLoading(false);
    }
  }

  /// Get today's summary
  Map<String, int> getTodaySummary() {
    String todayDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

    // Find today's record
    HealthRecord? todayRecord = _records.firstWhere(
      (record) => record.date == todayDate,
      orElse: () =>
          HealthRecord(date: todayDate, steps: 0, calories: 0, water: 0),
    );

    return {
      'steps': todayRecord.steps,
      'calories': todayRecord.calories,
      'water': todayRecord.water,
    };
  }

  /// Get today's full record
  HealthRecord? getTodayRecord() {
    // Get today's date in YYYY-MM-DD format
    String todayDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

    // Find today's record
    try {
      return _records.firstWhere((record) => record.date == todayDate);
    } catch (e) {
      return null;
    }
  }

  /// Get record by date
  HealthRecord? getRecordByDate(String date) {
    try {
      return _records.firstWhere((record) => record.date == date);
    } catch (e) {
      return null;
    }
  }

  /// Check if a record exists for a specific date
  bool hasRecordForDate(String date) {
    return _records.any((record) => record.date == date);
  }

  /// Initialize database with dummy data (only if database is empty)
  Future<void> initializeDummyData() async {
    try {
      bool dataExists = await _dbHelper.isDummyDataExists();

      if (!dataExists) {
        print('No data found, inserting dummy data...');
        await _dbHelper.insertDummyData();
        await loadRecords();
      } else {
        print('Data already exists, skipping dummy data insertion');
      }
    } catch (e) {
      print('Error initializing dummy data: $e');
    }
  }

  /// Delete all records
  Future<bool> deleteAllRecords() async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await _dbHelper.deleteAllRecords();
      _records.clear();
      notifyListeners();
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete all records: $e';
      print(_errorMessage);
      _setLoading(false);
      return false;
    }
  }

  /// Helper method to set loading state and notify listeners
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
