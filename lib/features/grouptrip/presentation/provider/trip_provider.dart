import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:digital_trip_planner_travel_group/features/grouptrip/data/repo/trip_repo.dart';

final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  return ProjectRepository();
});

// Backward compatibility alias
final tripRepositoryProvider = projectRepositoryProvider;
