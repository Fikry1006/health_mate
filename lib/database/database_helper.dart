import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// DatabaseHelper class to manage SQLite database operations
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();

  // Database instance
  static Database? _database;

  static const String _databaseName = 'healthmate.db';
  static const int _databaseVersion = 1;

  // Table and column names
  static const String tableHealthRecords = 'health_records';
  static const String columnId = 'id';
  static const String columnDate = 'date';
  static const String columnSteps = 'steps';
  static const String columnCalories = 'calories';
  static const String columnWater = 'water';

  // Private constructor
  DatabaseHelper._internal();

  factory DatabaseHelper() {
    return _instance;
  }

  /// Get database instance, create if doesn't exist
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Initialize database and create tables
  Future<Database> _initDatabase() async {
    try {
      // Get the path to the database
      String path = join(await getDatabasesPath(), _databaseName);

      // Open the database, create if doesn't exist
      return await openDatabase(
        path,
        version: _databaseVersion,
        onCreate: _onCreate,
      );
    } catch (e) {
      print('Error initializing database: $e');
      rethrow;
    }
  }

  /// Create database tables
  Future<void> _onCreate(Database db, int version) async {
    try {
      await db.execute('''
        CREATE TABLE $tableHealthRecords (
          $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
          $columnDate TEXT NOT NULL UNIQUE,
          $columnSteps INTEGER NOT NULL,
          $columnCalories INTEGER NOT NULL,
          $columnWater INTEGER NOT NULL
        )
      ''');
      print('Database table created successfully');
    } catch (e) {
      print('Error creating table: $e');
      rethrow;
    }
  }

  /// Insert a new health record
  Future<int> insertRecord(Map<String, dynamic> record) async {
    try {
      Database db = await database;
      return await db.insert(tableHealthRecords, record);
    } catch (e) {
      print('Error inserting record: $e');
      rethrow;
    }
  }

  /// Get all health records sorted by date
  Future<List<Map<String, dynamic>>> getAllRecords() async {
    try {
      Database db = await database;
      return await db.query(tableHealthRecords, orderBy: '$columnDate DESC');
    } catch (e) {
      print('Error getting all records: $e');
      rethrow;
    }
  }

  /// Update an existing health record
  Future<int> updateRecord(Map<String, dynamic> record) async {
    try {
      Database db = await database;
      return await db.update(
        tableHealthRecords,
        record,
        where: '$columnId = ?',
        whereArgs: [record[columnId]],
      );
    } catch (e) {
      print('Error updating record: $e');
      rethrow;
    }
  }

  /// Delete a health record by ID
  Future<int> deleteRecord(int id) async {
    try {
      Database db = await database;
      return await db.delete(
        tableHealthRecords,
        where: '$columnId = ?',
        whereArgs: [id],
      );
    } catch (e) {
      print('Error deleting record: $e');
      rethrow;
    }
  }

  /// Search records by date
  Future<List<Map<String, dynamic>>> searchRecordsByDate(
    String searchQuery,
  ) async {
    try {
      Database db = await database;
      return await db.query(
        tableHealthRecords,
        where: '$columnDate LIKE ?',
        whereArgs: ['%$searchQuery%'],
        orderBy: '$columnDate DESC',
      );
    } catch (e) {
      print('Error searching records: $e');
      rethrow;
    }
  }

  /// Insert dummy data
  Future<void> insertDummyData() async {
    try {
      // Sample data for demonstration
      List<Map<String, dynamic>> dummyRecords = [
        {
          columnDate: '2025-11-09',
          columnSteps: 8500,
          columnCalories: 450,
          columnWater: 2000,
        },
        {
          columnDate: '2025-11-08',
          columnSteps: 6200,
          columnCalories: 320,
          columnWater: 1500,
        },
        {
          columnDate: '2025-11-07',
          columnSteps: 10000,
          columnCalories: 550,
          columnWater: 2500,
        },
        {
          columnDate: '2025-11-06',
          columnSteps: 7500,
          columnCalories: 400,
          columnWater: 1800,
        },
        {
          columnDate: '2025-11-05',
          columnSteps: 9200,
          columnCalories: 480,
          columnWater: 2200,
        },
      ];

      for (var record in dummyRecords) {
        await insertRecord(record);
      }

      print('Dummy data inserted successfully');
    } catch (e) {
      print('Error inserting dummy data: $e');
    }
  }

  /// Check if dummy data already exists
  Future<bool> isDummyDataExists() async {
    try {
      List<Map<String, dynamic>> records = await getAllRecords();
      return records.isNotEmpty;
    } catch (e) {
      print('Error checking dummy data: $e');
      return false;
    }
  }

  /// Delete all records
  Future<int> deleteAllRecords() async {
    try {
      Database db = await database;
      return await db.delete(tableHealthRecords);
    } catch (e) {
      print('Error deleting all records: $e');
      rethrow;
    }
  }

  /// Close database connection
  Future<void> close() async {
    Database db = await database;
    await db.close();
  }
}
