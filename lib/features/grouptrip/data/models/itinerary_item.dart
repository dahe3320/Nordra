import 'package:hive/hive.dart';

part 'itinerary_item.g.dart'; // Generated file

@HiveType(typeId: 12)
enum PhaseStatus {
  @HiveField(0)
  pending,
  @HiveField(1)
  inProgress,
  @HiveField(2)
  done,
}

@HiveType(typeId: 13)
class PhaseItem {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String description;

  @HiveField(2)
  final bool isCompleted;

  @HiveField(3)
  final String? quantity; // e.g., "10 bags", "2 units"

  PhaseItem({
    required this.id,
    required this.description,
    this.isCompleted = false,
    this.quantity,
  });

  PhaseItem copyWith({
    String? id,
    String? description,
    bool? isCompleted,
    String? quantity,
  }) {
    return PhaseItem(
      id: id ?? this.id,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      quantity: quantity ?? this.quantity,
    );
  }
}

@HiveType(typeId: 1) // Keep same typeId for compatibility
class Phase {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final DateTime startDate; // Renamed from deadline

  @HiveField(3)
  final String location; // Location name/address

  @HiveField(4)
  final String? notes;

  @HiveField(5)
  final double? latitude;

  @HiveField(6)
  final double? longitude;

  @HiveField(7)
  final List<String>
      assignedContractorIds; // Contractors assigned to this phase

  @HiveField(8)
  final PhaseStatus status;

  @HiveField(10)
  final double? estimatedCost;

  @HiveField(11)
  final int order; // For ordering phases

  @HiveField(12)
  final DateTime? endDate; // NEW - End date for the phase

  @HiveField(13)
  final List<PhaseItem> items; // NEW - Shopping list / To-do items

  @HiveField(14)
  final bool isCompleted; // NEW - Quick completion status

  Phase({
    required this.id,
    required this.title,
    DateTime? startDate,
    DateTime? deadline, // Legacy parameter name
    DateTime? dateTime, // Legacy parameter name
    required this.location,
    this.notes,
    this.latitude,
    this.longitude,
    List<String>? assignedContractorIds,
    List<String>? participants, // Legacy parameter name
    this.status = PhaseStatus.pending,
    this.estimatedCost,
    this.order = 0,
    this.endDate,
    this.items = const [],
    this.isCompleted = false,
  })  : startDate = startDate ?? deadline ?? dateTime ?? DateTime.now(),
        assignedContractorIds = assignedContractorIds ?? participants ?? [];

  // Backward compatibility: Legacy constructor from old ItineraryItem
  factory Phase.fromLegacyItineraryItem({
    required String id,
    required String title,
    required DateTime dateTime,
    required String location,
    String? notes,
    double? latitude,
    double? longitude,
    List<String> participants = const [],
  }) {
    return Phase(
      id: id,
      title: title,
      startDate: dateTime,
      location: location,
      notes: notes,
      latitude: latitude,
      longitude: longitude,
      assignedContractorIds: participants,
    );
  }

  // Legacy getters for backward compatibility
  DateTime get dateTime => startDate;
  DateTime get deadline => startDate;
  List<String> get participants => assignedContractorIds;

  // Copy with method for updates
  Phase copyWith({
    String? id,
    String? title,
    DateTime? startDate,
    String? location,
    String? notes,
    double? latitude,
    double? longitude,
    List<String>? assignedContractorIds,
    PhaseStatus? status,
    double? estimatedCost,
    int? order,
    DateTime? endDate,
    List<PhaseItem>? items,
    bool? isCompleted,
  }) {
    return Phase(
      id: id ?? this.id,
      title: title ?? this.title,
      startDate: startDate ?? this.startDate,
      location: location ?? this.location,
      notes: notes ?? this.notes,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      assignedContractorIds:
          assignedContractorIds ?? this.assignedContractorIds,
      status: status ?? this.status,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      order: order ?? this.order,
      endDate: endDate ?? this.endDate,
      items: items ?? this.items,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

// Backward compatibility: Type alias
typedef ItineraryItem = Phase;
