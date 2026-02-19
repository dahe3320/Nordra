import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:digital_trip_planner_travel_group/core/themes/app_theme.dart';
import 'package:digital_trip_planner_travel_group/features/grouptrip/data/models/itinerary_item.dart';
import 'package:digital_trip_planner_travel_group/features/grouptrip/data/models/trip_model.dart';
import 'package:digital_trip_planner_travel_group/features/grouptrip/data/models/expense.dart';
import 'package:digital_trip_planner_travel_group/shared/presentation/home_screen.dart';
import 'package:digital_trip_planner_travel_group/shared/presentation/splash_screen.dart';
import 'package:digital_trip_planner_travel_group/features/journal/data/models/journal_entry.dart';
import 'package:digital_trip_planner_travel_group/features/contractors/data/models/contractor.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Required for Hive
  await Hive.initFlutter(); // Initialize Hive

  // Register enum adapters
  Hive.registerAdapter(ProjectStatusAdapter());
  Hive.registerAdapter(ProjectTypeAdapter());
  Hive.registerAdapter(PhaseStatusAdapter());
  Hive.registerAdapter(PhaseItemAdapter());

  // Register model adapters
  Hive.registerAdapter(RenovationProjectAdapter()); // Renamed from TripAdapter
  Hive.registerAdapter(PhaseAdapter()); // Renamed from ItineraryItemAdapter
  await Hive.openBox<RenovationProject>('projects'); // Renamed box from 'trips'

  Hive.registerAdapter(
      ProgressLogAdapter()); // Renamed from JournalEntryAdapter
  await Hive.openBox<ProgressLog>(
      'progress_logs'); // Renamed box from 'journal_entries'

  Hive.registerAdapter(ExpenseAdapter());
  await Hive.openBox<Expense>('expenses');

  Hive.registerAdapter(ContractorAdapter());
  await Hive.openBox<Contractor>('contractors');

  runApp(
    ProviderScope(
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nordra - Construction planned easily.',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
