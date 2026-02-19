import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:digital_trip_planner_travel_group/features/grouptrip/data/repo/expense_repo.dart';
import 'package:digital_trip_planner_travel_group/features/grouptrip/data/models/expense.dart';

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return ExpenseRepository();
});

final expensesProvider =
    StateNotifierProvider<ExpensesNotifier, List<Expense>>((ref) {
  return ExpensesNotifier(ref.read(expenseRepositoryProvider));
});

class ExpensesNotifier extends StateNotifier<List<Expense>> {
  final ExpenseRepository _repository;

  ExpensesNotifier(this._repository) : super(_repository.getAllExpenses());

  Future<void> addExpense(Expense expense) async {
    await _repository.addExpense(expense);
    state = _repository.getAllExpenses();
  }

  Future<void> updateExpense(Expense expense) async {
    await _repository.updateExpense(expense);
    state = _repository.getAllExpenses();
  }

  Future<void> deleteExpense(String expenseId) async {
    await _repository.deleteExpense(expenseId);
    state = _repository.getAllExpenses();
  }

  Map<String, Map<String, double>> calculateBalances(List<Expense> expenses) {
    return _repository.calculateBalances(expenses);
  }
}
