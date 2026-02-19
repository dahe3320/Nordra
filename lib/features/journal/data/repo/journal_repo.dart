import 'package:hive/hive.dart';
import 'package:digital_trip_planner_travel_group/features/journal/data/models/journal_entry.dart';

class ProgressLogRepository {
  final Box<ProgressLog> _logBox;

  ProgressLogRepository() : _logBox = Hive.box<ProgressLog>('progress_logs');

  // CRUD Operations
  Future<void> addLog(ProgressLog log) async {
    await _logBox.put(log.id, log);
  }

  Future<void> updateLog(ProgressLog log) async {
    await _logBox.put(log.id, log);
  }

  Future<void> deleteLog(String logId) async {
    await _logBox.delete(logId);
  }

  List<ProgressLog> getAllLogs() {
    return _logBox.values.toList();
  }

  List<ProgressLog> getLogsByTag(String tag) {
    return _logBox.values.where((log) => log.tags.contains(tag)).toList();
  }

  // Get logs by project
  List<ProgressLog> getLogsByProject(String projectId) {
    return _logBox.values.where((log) => log.projectId == projectId).toList();
  }

  // Get logs by phase
  List<ProgressLog> getLogsByPhase(String phaseId) {
    return _logBox.values.where((log) => log.linkedPhaseId == phaseId).toList();
  }

  // Backward compatibility aliases
  Future<void> addEntry(ProgressLog log) => addLog(log);
  Future<void> updateEntry(ProgressLog log) => updateLog(log);
  Future<void> deleteEntry(String logId) => deleteLog(logId);
  List<ProgressLog> getAllEntries() => getAllLogs();
  List<ProgressLog> getEntriesByTag(String tag) => getLogsByTag(tag);
}

// Backward compatibility: Type alias
typedef JournalRepository = ProgressLogRepository;
