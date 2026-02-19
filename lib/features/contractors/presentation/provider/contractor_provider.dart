import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:digital_trip_planner_travel_group/features/contractors/data/models/contractor.dart';
import 'package:digital_trip_planner_travel_group/features/contractors/data/repositories/contractor_repository.dart';

final contractorRepositoryProvider = Provider<ContractorRepository>((ref) {
  return ContractorRepository();
});

final contractorsProvider =
    StateNotifierProvider<ContractorNotifier, List<Contractor>>((ref) {
  final repository = ref.watch(contractorRepositoryProvider);
  return ContractorNotifier(repository);
});

class ContractorNotifier extends StateNotifier<List<Contractor>> {
  final ContractorRepository _repository;

  ContractorNotifier(this._repository) : super([]) {
    _loadContractors();
  }

  void _loadContractors() {
    state = _repository.getAllContractors();
  }

  Future<void> addContractor(Contractor contractor) async {
    await _repository.addContractor(contractor);
    _loadContractors();
  }

  Future<void> updateContractor(Contractor contractor) async {
    await _repository.updateContractor(contractor);
    _loadContractors();
  }

  Future<void> deleteContractor(String id) async {
    await _repository.deleteContractor(id);
    _loadContractors();
  }

  Future<void> assignToProject(String contractorId, String projectId) async {
    await _repository.assignContractorToProject(contractorId, projectId);
    _loadContractors();
  }

  Future<void> removeFromProject(String contractorId, String projectId) async {
    await _repository.removeContractorFromProject(contractorId, projectId);
    _loadContractors();
  }

  List<Contractor> getContractorsByProject(String projectId) {
    return state
        .where((c) => c.assignedProjectIds.contains(projectId))
        .toList();
  }

  List<Contractor> getContractorsByRole(String role) {
    return state
        .where((c) => c.role.toLowerCase() == role.toLowerCase())
        .toList();
  }

  Contractor? getContractorById(String id) {
    try {
      return state.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }
}
