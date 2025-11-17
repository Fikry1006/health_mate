import '../../../database/database_helper.dart';

/// HealthRecord model class to represent a single health record
class HealthRecord {
  final int? id;
  final String date;
  final int steps;
  final int calories;
  final int water;

  /// Constructor
  HealthRecord({
    this.id,
    required this.date,
    required this.steps,
    required this.calories,
    required this.water,
  });

  /// Create HealthRecord from database map
  factory HealthRecord.fromMap(Map<String, dynamic> map) {
    return HealthRecord(
      id: map[DatabaseHelper.columnId] as int?,
      date: map[DatabaseHelper.columnDate] as String,
      steps: map[DatabaseHelper.columnSteps] as int,
      calories: map[DatabaseHelper.columnCalories] as int,
      water: map[DatabaseHelper.columnWater] as int,
    );
  }

  /// Convert HealthRecord to database map
  Map<String, dynamic> toMap() {
    return {
      DatabaseHelper.columnId: id,
      DatabaseHelper.columnDate: date,
      DatabaseHelper.columnSteps: steps,
      DatabaseHelper.columnCalories: calories,
      DatabaseHelper.columnWater: water,
    };
  }

  /// Create a copy of HealthRecord for updating records
  HealthRecord copyWith({
    int? id,
    String? date,
    int? steps,
    int? calories,
    int? water,
  }) {
    return HealthRecord(
      id: id ?? this.id,
      date: date ?? this.date,
      steps: steps ?? this.steps,
      calories: calories ?? this.calories,
      water: water ?? this.water,
    );
  }

  /// Validation: Check if steps value is valid
  static String? validateSteps(int? steps) {
    if (steps == null || steps <= 0) {
      return 'Steps must be greater than 0';
    }
    if (steps > 100000) {
      return 'Steps cannot exceed 100,000';
    }
    return null;
  }

  /// Validation: Check if calories value is valid
  static String? validateCalories(int? calories) {
    if (calories == null || calories <= 0) {
      return 'Calories must be greater than 0';
    }
    if (calories > 10000) {
      return 'Calories cannot exceed 10,000';
    }
    return null;
  }

  /// Validation: Check if water value is valid
  static String? validateWater(int? water) {
    if (water == null || water <= 0) {
      return 'Water intake must be greater than 0';
    }
    if (water > 10000) {
      return 'Water intake cannot exceed 10,000 ml';
    }
    return null;
  }

  /// Validate all fields at once
  Map<String, String> validateAll() {
    Map<String, String> errors = {};

    String? stepsError = validateSteps(steps);
    if (stepsError != null) errors['steps'] = stepsError;

    String? caloriesError = validateCalories(calories);
    if (caloriesError != null) errors['calories'] = caloriesError;

    String? waterError = validateWater(water);
    if (waterError != null) errors['water'] = waterError;

    return errors;
  }

  bool get isValid {
    return validateAll().isEmpty;
  }

  @override
  String toString() {
    return 'HealthRecord{id: $id, date: $date, steps: $steps, calories: $calories, water: $water}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is HealthRecord &&
        other.id == id &&
        other.date == date &&
        other.steps == steps &&
        other.calories == calories &&
        other.water == water;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        date.hashCode ^
        steps.hashCode ^
        calories.hashCode ^
        water.hashCode;
  }
}
