import 'package:digital_trip_planner_travel_group/features/grouptrip/data/models/itinerary_item.dart';
import 'package:hive/hive.dart';

part 'trip_model.g.dart'; // Generated file

@HiveType(typeId: 10)
enum ProjectStatus {
  @HiveField(0)
  planning,
  @HiveField(1)
  active,
  @HiveField(2)
  paused,
  @HiveField(3)
  completed,
}

@HiveType(typeId: 11)
enum ProjectType {
  @HiveField(0)
  renovation,
  @HiveField(1)
  newBuild,
  @HiveField(2)
  diy,
}

@HiveType(typeId: 0) // Keep same typeId for compatibility
class RenovationProject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final DateTime startDate;

  @HiveField(3)
  final DateTime estimatedEndDate; // Renamed from endDate

  @HiveField(4)
  final List<String> contractorIds; // Renamed from memberIds

  @HiveField(5)
  final List<Phase> phases; // Renamed from itinerary

  @HiveField(6)
  final String? description;

  @HiveField(7)
  final String? imagePath;

  @HiveField(8)
  final double budget; // NEW

  @HiveField(9)
  final ProjectStatus status; // NEW

  @HiveField(10)
  final ProjectType projectType; // NEW

  @HiveField(11)
  final double? latitude; // NEW - project location

  @HiveField(12)
  final double? longitude; // NEW - project location

  RenovationProject({
    required this.id,
    required this.name,
    required this.startDate,
    DateTime? estimatedEndDate,
    DateTime? endDate, // Legacy parameter name
    List<String>? contractorIds,
    List<String>? memberIds, // Legacy parameter name
    List<Phase>? phases,
    List<Phase>? itinerary, // Legacy parameter name
    this.description,
    this.imagePath,
    this.budget = 0.0,
    this.status = ProjectStatus.planning,
    this.projectType = ProjectType.renovation,
    this.latitude,
    this.longitude,
  })  : estimatedEndDate = estimatedEndDate ?? endDate ?? DateTime.now(),
        contractorIds = contractorIds ?? memberIds ?? [],
        phases = phases ?? itinerary ?? [];

  // Backward compatibility: Legacy constructor from old Trip model
  factory RenovationProject.fromLegacyTrip({
    required String id,
    required String name,
    required DateTime startDate,
    required DateTime endDate,
    required List<String> memberIds,
    required List<Phase> itinerary,
    String? description,
    String? imagePath,
  }) {
    return RenovationProject(
      id: id,
      name: name,
      startDate: startDate,
      estimatedEndDate: endDate,
      contractorIds: memberIds,
      phases: itinerary,
      description: description,
      imagePath: imagePath,
    );
  }

  // Legacy getters for backward compatibility
  DateTime get endDate => estimatedEndDate;
  List<String> get memberIds => contractorIds;
  List<Phase> get itinerary => phases;
}

// Backward compatibility: Type alias
typedef Trip = RenovationProject;
