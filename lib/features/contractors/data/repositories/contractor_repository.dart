import 'package:hive_flutter/hive_flutter.dart';
import 'package:digital_trip_planner_travel_group/features/contractors/data/models/contractor.dart';

class ContractorRepository {
  static const String _boxName = 'contractors';

  // Get the already-opened box (opened in main.dart)
  Box<Contractor> get _contractorBox => Hive.box<Contractor>(_boxName);

  List<Contractor> getAllContractors() {
    return _contractorBox.values.toList();
  }

  Contractor? getContractorById(String id) {
    return _contractorBox.get(id);
  }

  List<Contractor> getContractorsByProject(String projectId) {
    return _contractorBox.values
        .where(
            (contractor) => contractor.assignedProjectIds.contains(projectId))
        .toList();
  }

  List<Contractor> getContractorsByRole(String role) {
    return _contractorBox.values
        .where(
            (contractor) => contractor.role.toLowerCase() == role.toLowerCase())
        .toList();
  }

  Future<void> addContractor(Contractor contractor) async {
    await _contractorBox.put(contractor.id, contractor);
  }

  Future<void> updateContractor(Contractor contractor) async {
    await _contractorBox.put(contractor.id, contractor);
  }

  Future<void> deleteContractor(String id) async {
    await _contractorBox.delete(id);
  }

  Future<void> assignContractorToProject(
      String contractorId, String projectId) async {
    final contractor = getContractorById(contractorId);
    if (contractor != null) {
      final updatedProjectIds =
          List<String>.from(contractor.assignedProjectIds);
      if (!updatedProjectIds.contains(projectId)) {
        updatedProjectIds.add(projectId);
        final updatedContractor = contractor.copyWith(
          assignedProjectIds: updatedProjectIds,
        );
        await updateContractor(updatedContractor);
      }
    }
  }

  Future<void> removeContractorFromProject(
      String contractorId, String projectId) async {
    final contractor = getContractorById(contractorId);
    if (contractor != null) {
      final updatedProjectIds =
          List<String>.from(contractor.assignedProjectIds);
      updatedProjectIds.remove(projectId);
      final updatedContractor = contractor.copyWith(
        assignedProjectIds: updatedProjectIds,
      );
      await updateContractor(updatedContractor);
    }
  }

  Future<void> clearAll() async {
    await _contractorBox.clear();
  }
}
