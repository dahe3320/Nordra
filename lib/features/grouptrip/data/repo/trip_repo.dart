import 'package:hive/hive.dart';
import 'package:digital_trip_planner_travel_group/features/grouptrip/data/models/trip_model.dart';
import 'package:digital_trip_planner_travel_group/features/grouptrip/data/models/itinerary_item.dart';

class ProjectRepository {
  final Box<RenovationProject> _projectBox;

  ProjectRepository() : _projectBox = Hive.box<RenovationProject>('projects');

  // Add a new project
  Future<void> addProject(RenovationProject project) async {
    await _projectBox.put(project.id, project);
  }

  // Get all projects
  List<RenovationProject> getAllProjects() {
    return _projectBox.values.toList();
  }

  // Update a project
  Future<void> updateProject(RenovationProject project) async {
    await _projectBox.put(project.id, project);
  }

  // Delete a project
  Future<void> deleteProject(String projectId) async {
    await _projectBox.delete(projectId);
  }

  // Add a phase to a project
  Future<void> addPhase(String projectId, Phase phase) async {
    final project = _projectBox.get(projectId);
    if (project != null) {
      project.phases.add(phase);
      await _projectBox.put(projectId, project);
    }
  }

  // Update a phase in a project
  Future<void> updatePhase(String projectId, Phase phase) async {
    final project = _projectBox.get(projectId);
    if (project != null) {
      final index = project.phases.indexWhere((p) => p.id == phase.id);
      if (index != -1) {
        project.phases[index] = phase;
        await _projectBox.put(projectId, project);
      }
    }
  }

  // Delete a phase from a project
  Future<void> deletePhase(String projectId, String phaseId) async {
    final project = _projectBox.get(projectId);
    if (project != null) {
      project.phases.removeWhere((p) => p.id == phaseId);
      await _projectBox.put(projectId, project);
    }
  }

  // Backward compatibility aliases
  Future<void> addTrip(RenovationProject project) => addProject(project);
  List<RenovationProject> getAllTrips() => getAllProjects();
  Future<void> updateTrip(RenovationProject project) => updateProject(project);
  Future<void> deleteTrip(String projectId) => deleteProject(projectId);
  Future<void> addItineraryItem(String projectId, Phase phase) =>
      addPhase(projectId, phase);
  Future<void> updateItineraryItem(String projectId, Phase phase) =>
      updatePhase(projectId, phase);
  Future<void> deleteItineraryItem(String projectId, String phaseId) =>
      deletePhase(projectId, phaseId);
}

// Backward compatibility: Type alias
typedef TripRepository = ProjectRepository;
