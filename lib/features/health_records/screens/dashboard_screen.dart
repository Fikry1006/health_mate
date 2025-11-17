import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/health_provider.dart';
import '../widgets/summary_card.dart';
import 'add_record_screen.dart';
import 'records_list_screen.dart';

/// Dashboard screen - home screen showing today's health summary
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Load records
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  /// Load health records from database
  Future<void> _loadData() async {
    final provider = Provider.of<HealthProvider>(context, listen: false);
    await provider.loadRecords();
  }

  /// Refresh data when user pulls down
  Future<void> _refreshData() async {
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Health Mate Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        elevation: 0,
        actions: [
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

          // Show error message if any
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

          // Get today's summary
          Map<String, int> todaySummary = healthProvider.getTodaySummary();

          return RefreshIndicator(
            onRefresh: _refreshData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Today\'s Activity',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _getCurrentDate(),
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        // Edit button for today's record
                        if (healthProvider.getTodayRecord() != null)
                          ElevatedButton.icon(
                            onPressed: () async {
                              final todayRecord = healthProvider
                                  .getTodayRecord();
                              if (todayRecord != null) {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        AddRecordScreen(record: todayRecord),
                                  ),
                                );
                                if (result == true) {
                                  _refreshData();
                                }
                              }
                            },
                            icon: const Icon(Icons.edit, size: 18),
                            label: const Text('Edit'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Summary cards
                    Row(
                      children: [
                        // Steps card
                        Expanded(
                          child: SummaryCard(
                            title: 'Steps',
                            value: todaySummary['steps']!,
                            icon: Icons.directions_walk,
                            color: Colors.green,
                            unit: 'steps',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        // Calories card
                        Expanded(
                          child: SummaryCard(
                            title: 'Calories',
                            value: todaySummary['calories']!,
                            icon: Icons.local_fire_department,
                            color: Colors.orange,
                            unit: 'kcal',
                          ),
                        ),

                        const SizedBox(width: 16),

                        // Water card
                        Expanded(
                          child: SummaryCard(
                            title: 'Water',
                            value: todaySummary['water']!,
                            icon: Icons.water_drop,
                            color: Colors.blue,
                            unit: 'ml',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // View all records button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RecordsListScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.list),
                        label: const Text('View All Records'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Info card
                    _buildInfoCard(healthProvider),
                  ],
                ),
              ),
            ),
          );
        },
      ),

      // Action button to add new record
      floatingActionButton: FloatingActionButton.extended(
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
        icon: const Icon(Icons.add),
        label: const Text('Add Record'),
        tooltip: 'Add new health record',
      ),
    );
  }

  /// Info card for statistics
  Widget _buildInfoCard(HealthProvider provider) {
    int totalRecords = provider.records.length;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              Icons.info_outline,
              color: Theme.of(context).primaryColor,
              size: 32,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Records',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$totalRecords ${totalRecords == 1 ? 'record' : 'records'} saved',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Get current date in readable format
  String _getCurrentDate() {
    DateTime now = DateTime.now();
    List<String> months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${months[now.month - 1]} ${now.day}, ${now.year}';
  }
}
