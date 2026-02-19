import 'package:hive/hive.dart';

part 'expense.g.dart';

@HiveType(typeId: 3)
class Expense {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String description;

  @HiveField(2)
  final double amount;

  @HiveField(3)
  final String paidBy; // Name of person who paid

  @HiveField(4)
  final List<String> splitBetween; // Names of people splitting

  @HiveField(5)
  final String category; // Food, Transport, Accommodation, Activity, Other

  @HiveField(6)
  final DateTime date;

  @HiveField(7)
  final String? notes;

  Expense({
    required this.id,
    required this.description,
    required this.amount,
    required this.paidBy,
    required this.splitBetween,
    required this.category,
    required this.date,
    this.notes,
  });

  // Calculate how much each person owes
  double get amountPerPerson => amount / splitBetween.length;

  // Get a copy with updated fields
  Expense copyWith({
    String? id,
    String? description,
    double? amount,
    String? paidBy,
    List<String>? splitBetween,
    String? category,
    DateTime? date,
    String? notes,
  }) {
    return Expense(
      id: id ?? this.id,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      paidBy: paidBy ?? this.paidBy,
      splitBetween: splitBetween ?? this.splitBetween,
      category: category ?? this.category,
      date: date ?? this.date,
      notes: notes ?? this.notes,
    );
  }
}
