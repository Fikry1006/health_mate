import 'package:flutter/material.dart';
import '../models/health_record.dart';
import 'package:intl/intl.dart';

/// RecordCard widget displays a single health record
/// Used in the records list screen
class RecordCard extends StatelessWidget {
  final HealthRecord record;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const RecordCard({
    Key? key,
    required this.record,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  /// Format date
  String _formatDate(String date) {
    try {
      DateTime dateTime = DateTime.parse(date);
      return DateFormat('MMM dd, yyyy').format(dateTime);
    } catch (e) {
      return date;
    }
  }

  /// Get day name
  String _getDayName(String date) {
    try {
      DateTime dateTime = DateTime.parse(date);
      return DateFormat('EEEE').format(dateTime);
    } catch (e) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date header with action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Date information
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatDate(record.date),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getDayName(record.date),
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),

                // Action buttons
                Row(
                  children: [
                    // Edit button
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: onEdit,
                      tooltip: 'Edit record',
                    ),

                    // Delete button
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _showDeleteConfirmation(context),
                      tooltip: 'Delete record',
                    ),
                  ],
                ),
              ],
            ),

            const Divider(height: 24),

            // Metrics
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // Steps metric
                _buildMetricItem(
                  icon: Icons.directions_walk,
                  label: 'Steps',
                  value: record.steps.toString(),
                  color: Colors.green,
                ),

                Container(height: 60, width: 1, color: Colors.grey[300]),

                // Calories metric
                _buildMetricItem(
                  icon: Icons.local_fire_department,
                  label: 'Calories',
                  value: '${record.calories} kcal',
                  color: Colors.orange,
                ),

                Container(height: 60, width: 1, color: Colors.grey[300]),

                // Water metric
                _buildMetricItem(
                  icon: Icons.water_drop,
                  label: 'Water',
                  value: '${record.water} ml',
                  color: Colors.blue,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Single metric item widget
  Widget _buildMetricItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  /// Show confirmation dialog before deleting
  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Record'),
          content: Text(
            'Are you sure you want to delete the record for ${_formatDate(record.date)}?',
          ),
          actions: [
            // Cancel button
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),

            // Delete button
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                onDelete(); // Execute delete callback
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}
