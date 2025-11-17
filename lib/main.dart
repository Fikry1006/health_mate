import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/health_records/providers/health_provider.dart';
import 'features/health_records/screens/dashboard_screen.dart';

/// Main entry point of the Health Mate application
void main() async {
  // Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const HealthMateApp());
}

/// Root widget of the application
class HealthMateApp extends StatelessWidget {
  const HealthMateApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Wrap the app with ChangeNotifierProvider to manage state
    return ChangeNotifierProvider(
      create: (context) {
        // Create HealthProvider and initialize with dummy data
        final provider = HealthProvider();
        provider.initializeDummyData(); // Load dummy data on first run
        return provider;
      },
      child: MaterialApp(
        // App configuration
        title: 'Health Mate',
        debugShowCheckedModeBanner: false, // Remove debug banner
        // Theme configuration
        theme: ThemeData(
          // Primary color scheme (Teal)
          primarySwatch: Colors.teal,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.teal,
            primary: Colors.teal,
            secondary: Colors.tealAccent,
          ),

          // App bar theme
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.teal,
            foregroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
          ),

          // Elevated button theme
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              elevation: 2,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),

          // Floating action button theme
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: Colors.teal,
            foregroundColor: Colors.white,
          ),

          // Card theme
          cardTheme: CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),

          // Input decoration theme
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            filled: true,
            fillColor: Colors.grey[50],
          ),

          // Use Material 3 design
          useMaterial3: true,
        ),

        // Set dashboard as home screen
        home: const DashboardScreen(),
      ),
    );
  }
}
