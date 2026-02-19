import 'package:hive/hive.dart';
import 'package:digital_trip_planner_travel_group/features/grouptrip/data/models/expense.dart';

class ExpenseRepository {
  final Box<Expense> _expenseBox;

  ExpenseRepository() : _expenseBox = Hive.box<Expense>('expenses');

  Future<void> addExpense(Expense expense) async {
    await _expenseBox.put(expense.id, expense);
  }

  Future<void> updateExpense(Expense expense) async {
    await _expenseBox.put(expense.id, expense);
  }

  Future<void> deleteExpense(String expenseId) async {
    await _expenseBox.delete(expenseId);
  }

  List<Expense> getAllExpenses() {
    return _expenseBox.values.toList();
  }

  List<Expense> getExpensesByTrip(String tripId) {
    // For now, we'll filter by checking if any trip member is in splitBetween
    // In a full implementation, we'd add tripId to the Expense model
    return _expenseBox.values.toList();
  }

  // Calculate who owes whom for a list of expenses
  Map<String, Map<String, double>> calculateBalances(List<Expense> expenses) {
    // Balance map: person -> (owes/owed by person -> amount)
    Map<String, double> netBalances = {};

    for (var expense in expenses) {
      // Person who paid should receive money
      netBalances[expense.paidBy] =
          (netBalances[expense.paidBy] ?? 0) + expense.amount;

      // People who split should pay
      for (var person in expense.splitBetween) {
        netBalances[person] =
            (netBalances[person] ?? 0) - expense.amountPerPerson;
      }
    }

    // Simplify balances to who owes whom
    Map<String, Map<String, double>> settlements = {};

    var debtors = netBalances.entries.where((e) => e.value < 0).toList();
    var creditors = netBalances.entries.where((e) => e.value > 0).toList();

    for (var debtor in debtors) {
      settlements[debtor.key] = {};
      var remaining = -debtor.value;

      for (var creditor in creditors) {
        if (remaining <= 0) break;
        if (creditor.value <= 0) continue;

        var amount = remaining < creditor.value ? remaining : creditor.value;
        settlements[debtor.key]![creditor.key] = amount;
        remaining -= amount;
        creditor = MapEntry(creditor.key, creditor.value - amount);
      }
    }

    return settlements;
  }
}
