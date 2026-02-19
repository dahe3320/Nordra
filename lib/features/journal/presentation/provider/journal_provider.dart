import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:digital_trip_planner_travel_group/features/journal/data/repo/journal_repo.dart';
import 'package:digital_trip_planner_travel_group/features/journal/data/models/journal_entry.dart';

final progressLogRepositoryProvider = Provider<ProgressLogRepository>((ref) {
  return ProgressLogRepository();
});

// Backward compatibility alias
final journalRepositoryProvider = progressLogRepositoryProvider;

final progressLogsProvider =
    StateNotifierProvider<ProgressLogsNotifier, List<ProgressLog>>((ref) {
  return ProgressLogsNotifier(ref.read(progressLogRepositoryProvider));
});

// Backward compatibility alias
final journalEntriesProvider = progressLogsProvider;

class ProgressLogsNotifier extends StateNotifier<List<ProgressLog>> {
  final ProgressLogRepository _repository;

  ProgressLogsNotifier(this._repository) : super(_repository.getAllLogs());

  Future<void> addLog(ProgressLog log) async {
    await _repository.addLog(log);
    state = _repository.getAllLogs();
  }

  Future<void> updateLog(ProgressLog log) async {
    await _repository.updateLog(log);
    state = _repository.getAllLogs();
  }

  Future<void> deleteLog(String logId) async {
    await _repository.deleteLog(logId);
    state = _repository.getAllLogs();
  }

  // Backward compatibility methods
  Future<void> addEntry(ProgressLog log) => addLog(log);
  Future<void> updateEntry(ProgressLog log) => updateLog(log);
  Future<void> deleteEntry(String logId) => deleteLog(logId);
}

// Backward compatibility alias
typedef JournalEntriesNotifier = ProgressLogsNotifier;
