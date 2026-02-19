import 'package:hive/hive.dart';

part 'journal_entry.g.dart'; // Generated file

@HiveType(typeId: 2) // Keep same typeId for compatibility
class ProgressLog {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String content;

  @HiveField(3)
  final DateTime timestamp; // Renamed from date

  @HiveField(4)
  final List<String> imagePaths; // Local paths to images

  @HiveField(5)
  final String? voiceNotePath; // Local path to voice memo

  @HiveField(6)
  final double? latitude; // GPS latitude

  @HiveField(7)
  final double? longitude; // GPS longitude

  @HiveField(8)
  final List<String> tags; // e.g., ["Electrical", "Plumbing"]

  @HiveField(9)
  final String? linkedPhaseId; // NEW - link to specific phase

  @HiveField(10)
  final double? costLogged; // NEW - cost associated with this log

  @HiveField(11)
  final String? projectId; // NEW - link to renovation project

  ProgressLog({
    required this.id,
    required this.title,
    required this.content,
    DateTime? timestamp,
    DateTime? date, // Legacy parameter name
    this.imagePaths = const [],
    this.voiceNotePath,
    this.latitude,
    this.longitude,
    this.tags = const [],
    this.linkedPhaseId,
    this.costLogged,
    this.projectId,
  }) : timestamp = timestamp ?? date ?? DateTime.now();

  // Backward compatibility: Legacy constructor from old JournalEntry
  factory ProgressLog.fromLegacyJournalEntry({
    required String id,
    required String title,
    required String content,
    required DateTime date,
    List<String> imagePaths = const [],
    String? voiceNotePath,
    double? latitude,
    double? longitude,
    List<String> tags = const [],
  }) {
    return ProgressLog(
      id: id,
      title: title,
      content: content,
      timestamp: date,
      imagePaths: imagePaths,
      voiceNotePath: voiceNotePath,
      latitude: latitude,
      longitude: longitude,
      tags: tags,
    );
  }

  // Legacy getters for backward compatibility
  DateTime get date => timestamp;
}

// Backward compatibility: Type alias
typedef JournalEntry = ProgressLog;
