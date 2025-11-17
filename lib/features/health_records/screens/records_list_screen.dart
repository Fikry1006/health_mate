import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/health_provider.dart';
import '../models/health_record.dart';
import '../widgets/record_card.dart';
import 'add_record_screen.dart';

/// RecordsListScreen - Display all health records with search functionality
class RecordsListScreen extends StatefulWidget {
  const RecordsListScreen({Key? key}) : super(key: key);

  @override
  State<RecordsListScreen> createState() => _RecordsListScreenState();
}

class _RecordsListScreenState extends State<RecordsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Refresh data when user pulls down
  Future<void> _refreshData() async {
    final provider = Provider.of<HealthProvider>(context, listen: false);
    await provider.loadRecords();
  }

  /// Search records by date
  void _searchRecords(String query) {
    final provider = Provider.of<HealthProvider>(context, listen: false);
    provider.searchByDate(query);
  }

  /// Clear search and show all records
  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _isSearching = false;
    });
    _refreshData();
  }

  /// Navigate to edit screen
  void _editRecord(HealthRecord record) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddRecordScreen(record: record)),
    );

    // Refresh data if record was updated
    if (result == true) {
      _refreshData();
    }
  }

  /// Delete a record
  void _deleteRecord(int id) async {
    final provider = Provider.of<HealthProvider>(context, listen: false);
    bool success = await provider.deleteRecord(id);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success ? 'Record deleted successfully' : 'Failed to delete record',
          ),
          backgroundColor: success ? Colors.green : Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.black),
                decoration: const InputDecoration(
                  hintText: 'Search by date (YYYY-MM-DD)...',
                  hintStyle: TextStyle(color: Colors.black),
                  border: InputBorder.none,
                ),
                onChanged: _searchRecords,
              )
            : const Text('Health Records'),
        elevation: 0,
        actions: [
          // Search button
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              if (_isSearching) {
                _clearSearch();
              } else {
                setState(() {
                  _isSearching = true;
                });
              }
            },
            tooltip: _isSearching ? 'Clear search' : 'Search',
          ),

          // Refresh button
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Consumer<HealthProvider>(
        builder: (context, healthProvider, child) {
          // Show loading indicator
          if (healthProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // Show error message
          if (healthProvider.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                  const SizedBox(height: 16),
                  Text(
                    healthProvider.errorMessage!,
                    style: const TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _refreshData,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          // Show empty state
          if (healthProvider.records.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    _isSearching ? 'No records found' : 'No health records yet',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isSearching
                        ? 'Try a different search term'
                        : 'Add your first record to get started',
                    style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                  ),
                  if (!_isSearching) ...[
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AddRecordScreen(),
                          ),
                        );
                        if (result == true) {
                          _refreshData();
                        }
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Add Record'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          }

          // Show list of records
          return RefreshIndicator(
            onRefresh: _refreshData,
            child: Column(
              children: [
                // Search info banner
                if (_isSearching && _searchController.text.isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    color: Colors.blue[50],
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          size: 20,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Showing ${healthProvider.records.length} result(s) for "${_searchController.text}"',
                            style: const TextStyle(color: Colors.blue),
                          ),
                        ),
                        TextButton(
                          onPressed: _clearSearch,
                          child: const Text('Clear'),
                        ),
                      ],
                    ),
                  ),

                // Records count
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Text(
                        '${healthProvider.records.length} ${healthProvider.records.length == 1 ? 'Record' : 'Records'}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),

                // List of records
                Expanded(
                  child: ListView.builder(
                    itemCount: healthProvider.records.length,
                    itemBuilder: (context, index) {
                      final record = healthProvider.records[index];
                      return RecordCard(
                        record: record,
                        onEdit: () => _editRecord(record),
                        onDelete: () => _deleteRecord(record.id!),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),

      // Action button to add new record
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddRecordScreen()),
          );

          // Refresh data if record was added
          if (result == true) {
            _refreshData();
          }
        },
        child: const Icon(Icons.add),
        tooltip: 'Add new record',
      ),
    );
  }
}
