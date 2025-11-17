import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/health_record.dart';
import '../providers/health_provider.dart';

/// AddRecordScreen - Screen for adding or editing health records
class AddRecordScreen extends StatefulWidget {
  final HealthRecord? record;

  const AddRecordScreen({Key? key, this.record}) : super(key: key);

  @override
  State<AddRecordScreen> createState() => _AddRecordScreenState();
}

class _AddRecordScreenState extends State<AddRecordScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for text fields
  late TextEditingController _stepsController;
  late TextEditingController _caloriesController;
  late TextEditingController _waterController;

  // Selected date
  late DateTime _selectedDate;

  // Loading state
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    // Initialize controllers with existing data for edit mode or empty
    if (widget.record != null) {
      _stepsController = TextEditingController(
        text: widget.record!.steps.toString(),
      );
      _caloriesController = TextEditingController(
        text: widget.record!.calories.toString(),
      );
      _waterController = TextEditingController(
        text: widget.record!.water.toString(),
      );
      _selectedDate = DateTime.parse(widget.record!.date);
    } else {
      _stepsController = TextEditingController();
      _caloriesController = TextEditingController();
      _waterController = TextEditingController();
      _selectedDate = DateTime.now();
    }
  }

  @override
  void dispose() {
    // Clean up controllers
    _stepsController.dispose();
    _caloriesController.dispose();
    _waterController.dispose();
    super.dispose();
  }

  /// Show date picker dialog
  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      helpText: 'Select Date',
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  /// Check if a record exists for the selected date and show warning
  Future<bool> _checkExistingRecord(String formattedDate) async {
    final healthProvider = Provider.of<HealthProvider>(context, listen: false);

    HealthRecord? existingRecord = healthProvider.getRecordByDate(
      formattedDate,
    );

    if (existingRecord != null &&
        (widget.record == null || existingRecord.id != widget.record!.id)) {
      // Show warning dialog
      final shouldReplace = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Colors.orange[700],
                size: 28,
              ),
              const SizedBox(width: 12),
              const Text('Record Already Exists'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'A record already exists for ${DateFormat('MMMM dd, yyyy').format(_selectedDate)}:',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildExistingRecordInfo(existingRecord),
              const SizedBox(height: 16),
              const Text(
                'Do you want to replace it with the new values?',
                style: TextStyle(fontSize: 14),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Edit Existing',
                style: TextStyle(color: Colors.orange),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                // Navigate to edit the existing record
                Navigator.pop(context, null);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        AddRecordScreen(record: existingRecord),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              child: const Text('Go to Edit'),
            ),
          ],
        ),
      );

      // If user chose to replace or cancelled
      if (shouldReplace == true) {
        return true;
      } else if (shouldReplace == null) {
        return false;
      } else {
        return false;
      }
    }

    return true;
  }

  /// Widget to display existing record info
  Widget _buildExistingRecordInfo(HealthRecord record) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange[200]!),
      ),
      child: Column(
        children: [
          _buildInfoRow(
            Icons.directions_walk,
            'Steps',
            '${record.steps}',
            Colors.green,
          ),
          const Divider(height: 12),
          _buildInfoRow(
            Icons.local_fire_department,
            'Calories',
            '${record.calories} kcal',
            Colors.orange,
          ),
          const Divider(height: 12),
          _buildInfoRow(
            Icons.water_drop,
            'Water',
            '${record.water} ml',
            Colors.blue,
          ),
        ],
      ),
    );
  }

  /// Info row for existing record display
  Widget _buildInfoRow(IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        const Spacer(),
        Text(value, style: const TextStyle(fontSize: 14)),
      ],
    );
  }

  /// Save the record
  Future<void> _saveRecord() async {
    // Validate form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      int steps = int.parse(_stepsController.text);
      int calories = int.parse(_caloriesController.text);
      int water = int.parse(_waterController.text);

      String formattedDate = DateFormat('yyyy-MM-dd').format(_selectedDate);

      // Check for existing record
      if (widget.record == null || widget.record!.date != formattedDate) {
        bool canProceed = await _checkExistingRecord(formattedDate);
        if (!canProceed) {
          setState(() {
            _isSaving = false;
          });
          return;
        }
      }

      final healthProvider = Provider.of<HealthProvider>(
        context,
        listen: false,
      );

      // Check if we need to update an existing record for this date
      HealthRecord? existingRecord = healthProvider.getRecordByDate(
        formattedDate,
      );

      // Create health record
      HealthRecord record;
      if (widget.record != null && widget.record!.date == formattedDate) {
        // Edit the same record
        record = HealthRecord(
          id: widget.record!.id,
          date: formattedDate,
          steps: steps,
          calories: calories,
          water: water,
        );
      } else if (existingRecord != null &&
          existingRecord.id != widget.record?.id) {
        // Replace a different existing record
        record = HealthRecord(
          id: existingRecord.id,
          date: formattedDate,
          steps: steps,
          calories: calories,
          water: water,
        );
      } else {
        // Add new record
        record = HealthRecord(
          id: widget.record?.id,
          date: formattedDate,
          steps: steps,
          calories: calories,
          water: water,
        );
      }

      bool success;
      String message;

      // Add or update record
      if (record.id == null) {
        // Add new record
        success = await healthProvider.addRecord(record);
        message = success
            ? 'Record added successfully!'
            : 'Failed to add record';
      } else {
        // Update existing record
        success = await healthProvider.updateRecord(record);
        message = success
            ? 'Record updated successfully!'
            : 'Failed to update record';
      }

      setState(() {
        _isSaving = false;
      });

      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );

          Navigator.pop(context, true);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isSaving = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isEditMode = widget.record != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Record' : 'Add New Record'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date selector
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: const Icon(
                      Icons.calendar_today,
                      color: Colors.teal,
                    ),
                    title: const Text('Date'),
                    subtitle: Text(
                      DateFormat('MMMM dd, yyyy').format(_selectedDate),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: _selectDate,
                  ),
                ),

                const SizedBox(height: 24),

                // Steps input
                _buildInputField(
                  controller: _stepsController,
                  label: 'Steps',
                  icon: Icons.directions_walk,
                  color: Colors.green,
                  hint: 'Enter number of steps',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter steps';
                    }
                    int? steps = int.tryParse(value);
                    return HealthRecord.validateSteps(steps);
                  },
                ),

                const SizedBox(height: 16),

                // Calories input
                _buildInputField(
                  controller: _caloriesController,
                  label: 'Calories (kcal)',
                  icon: Icons.local_fire_department,
                  color: Colors.orange,
                  hint: 'Enter calories burned',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter calories';
                    }
                    int? calories = int.tryParse(value);
                    return HealthRecord.validateCalories(calories);
                  },
                ),

                const SizedBox(height: 16),

                // Water input
                _buildInputField(
                  controller: _waterController,
                  label: 'Water (ml)',
                  icon: Icons.water_drop,
                  color: Colors.blue,
                  hint: 'Enter water intake in ml',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter water intake';
                    }
                    int? water = int.tryParse(value);
                    return HealthRecord.validateWater(water);
                  },
                ),

                const SizedBox(height: 32),

                // Save button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveRecord,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Text(
                            isEditMode ? 'Update Record' : 'Save Record',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 12),

                // Cancel button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _isSaving ? null : () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Cancel', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Build input field widget
  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required Color color,
    required String hint,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly, // Only allow digits
      ],
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: color),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      validator: validator,
    );
  }
}
