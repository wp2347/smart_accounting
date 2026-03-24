import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/expense.dart';

class ExpenseProvider with ChangeNotifier {
  final Box<Expense> _expenseBox = Hive.box<Expense>('expenses');
  List<Expense> _expenses = [];

  ExpenseProvider() {
    _loadExpenses();
  }

  List<Expense> get expenses => _expenses;

  void _loadExpenses() {
    _expenses = _expenseBox.values.toList();
    _sortExpenses();
  }

  void _sortExpenses() {
    _expenses.sort((a, b) => b.date.compareTo(a.date));
  }

  void addExpense(Expense expense) {
    _expenseBox.put(expense.id, expense);
    _loadExpenses();
    notifyListeners();
  }

  void updateExpense(Expense expense) {
    expense.save();
    _loadExpenses();
    notifyListeners();
  }

  void deleteExpense(String id) {
    _expenseBox.delete(id);
    _loadExpenses();
    notifyListeners();
  }

  void deleteMultipleExpenses(List<String> ids) {
    _expenseBox.deleteAll(ids);
    _loadExpenses();
    notifyListeners();
  }

  Expense? getExpenseById(String id) {
    return _expenseBox.get(id);
  }

  List<Expense> getExpensesByDateRange(DateTime startDate, DateTime endDate) {
    return _expenses.where((expense) {
      return expense.date
              .isAfter(startDate.subtract(const Duration(days: 1))) &&
          expense.date.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }

  List<Expense> getExpensesByType(ExpenseType type) {
    return _expenses.where((expense) => expense.expenseType == type).toList();
  }

  List<Expense> getExpensesByCategory(ExpenseCategory category) {
    return _expenses
        .where((expense) => expense.expenseCategory == category)
        .toList();
  }

  // Smart categorization based on title
  ExpenseCategory autoCategorize(String title) {
    final lowercaseTitle = title.toLowerCase();

    if (lowercaseTitle.contains('food') ||
        lowercaseTitle.contains('restaurant') ||
        lowercaseTitle.contains('meal') ||
        lowercaseTitle.contains('dinner') ||
        lowercaseTitle.contains('lunch') ||
        lowercaseTitle.contains('breakfast') ||
        lowercaseTitle.contains('snack') ||
        lowercaseTitle.contains('food')) {
      return ExpenseCategory.food;
    }

    if (lowercaseTitle.contains('shop') ||
        lowercaseTitle.contains('buy') ||
        lowercaseTitle.contains('clothes') ||
        lowercaseTitle.contains('shoes') ||
        lowercaseTitle.contains('mall') ||
        lowercaseTitle.contains('shopping')) {
      return ExpenseCategory.shopping;
    }

    if (lowercaseTitle.contains('transport') ||
        lowercaseTitle.contains('bus') ||
        lowercaseTitle.contains('train') ||
        lowercaseTitle.contains('taxi') ||
        lowercaseTitle.contains('car') ||
        lowercaseTitle.contains('gas') ||
        lowercaseTitle.contains('fuel') ||
        lowercaseTitle.contains('transportation')) {
      return ExpenseCategory.transportation;
    }

    if (lowercaseTitle.contains('entertain') ||
        lowercaseTitle.contains('movie') ||
        lowercaseTitle.contains('game') ||
        lowercaseTitle.contains('fun') ||
        lowercaseTitle.contains('party') ||
        lowercaseTitle.contains('entertainment')) {
      return ExpenseCategory.entertainment;
    }

    if (lowercaseTitle.contains('utility') ||
        lowercaseTitle.contains('electric') ||
        lowercaseTitle.contains('water') ||
        lowercaseTitle.contains('gas') ||
        lowercaseTitle.contains('internet') ||
        lowercaseTitle.contains('bill') ||
        lowercaseTitle.contains('utilities')) {
      return ExpenseCategory.utilities;
    }

    if (lowercaseTitle.contains('health') ||
        lowercaseTitle.contains('hospital') ||
        lowercaseTitle.contains('doctor') ||
        lowercaseTitle.contains('medicine') ||
        lowercaseTitle.contains('pharmacy') ||
        lowercaseTitle.contains('healthcare')) {
      return ExpenseCategory.healthcare;
    }

    if (lowercaseTitle.contains('education') ||
        lowercaseTitle.contains('school') ||
        lowercaseTitle.contains('university') ||
        lowercaseTitle.contains('course') ||
        lowercaseTitle.contains('book') ||
        lowercaseTitle.contains('study')) {
      return ExpenseCategory.education;
    }

    return ExpenseCategory.other;
  }

  // Financial summary
  Map<String, double> getFinancialSummary(
      DateTime startDate, DateTime endDate) {
    final filteredExpenses = getExpensesByDateRange(startDate, endDate);

    double totalIncome = 0;
    double totalExpense = 0;

    for (final expense in filteredExpenses) {
      if (expense.expenseType == ExpenseType.income) {
        totalIncome += expense.amount;
      } else {
        totalExpense += expense.amount;
      }
    }

    return {
      'totalIncome': totalIncome,
      'totalExpense': totalExpense,
      'balance': totalIncome - totalExpense,
    };
  }

  // Category breakdown for expenses
  Map<ExpenseCategory, double> getCategoryBreakdown(
      DateTime startDate, DateTime endDate) {
    final filteredExpenses = getExpensesByDateRange(startDate, endDate)
        .where((expense) => expense.expenseType == ExpenseType.expense);

    final breakdown = <ExpenseCategory, double>{};

    for (final category in ExpenseCategory.values) {
      breakdown[category] = 0;
    }

    for (final expense in filteredExpenses) {
      breakdown[expense.expenseCategory] =
          breakdown[expense.expenseCategory]! + expense.amount;
    }

    return breakdown;
  }

  // Generate a new expense with auto-categorization
  Expense createExpense({
    required String title,
    required double amount,
    required ExpenseType type,
    ExpenseCategory? category,
    required PaymentMethod paymentMethod,
    required DateTime date,
    String? description,
    String? imagePath,
    double? calories,
    Map<String, double>? nutritionInfo,
  }) {
    final autoCategory = category ??
        (type == ExpenseType.expense
            ? autoCategorize(title)
            : ExpenseCategory.other);

    return Expense.fromEnums(
      id: const Uuid().v4(),
      title: title,
      amount: amount,
      type: type,
      category: autoCategory,
      paymentMethod: paymentMethod,
      date: date,
      description: description,
      imagePath: imagePath,
      calories: calories,
      nutritionInfo: nutritionInfo,
    );
  }

  // Get today's expenses
  List<Expense> getTodayExpenses() {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59);

    return getExpensesByDateRange(startOfDay, endOfDay);
  }

  // Get this month's expenses
  List<Expense> getThisMonthExpenses() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    return getExpensesByDateRange(startOfMonth, endOfMonth);
  }

  // Calculate total calories consumed from food expenses today
  double getTodayCalories() {
    final todayExpenses = getTodayExpenses();
    final foodExpenses = todayExpenses.where((expense) =>
        expense.expenseCategory == ExpenseCategory.food &&
        expense.calories != null);

    return foodExpenses.fold(
        0.0, (sum, expense) => sum + (expense.calories ?? 0));
  }

  // Get expense trends by week
  Map<String, Map<String, double>> getWeeklyTrends(int weeks) {
    final trends = <String, Map<String, double>>{};
    final now = DateTime.now();

    for (int i = 0; i < weeks; i++) {
      final endDate = DateTime(now.year, now.month, now.day - (i * 7));
      final startDate = endDate.subtract(const Duration(days: 6));

      final summary = getFinancialSummary(startDate, endDate);
      final weekKey = 'Week ${weeks - i}';

      trends[weekKey] = summary;
    }

    return trends;
  }

  // Get expense trends by month
  Map<String, Map<String, double>> getMonthlyTrends(int months) {
    final trends = <String, Map<String, double>>{};
    final now = DateTime.now();

    for (int i = 0; i < months; i++) {
      final month = now.month - i;
      final year = now.year;
      final adjustedMonth = month > 0 ? month : 12 + month;
      final adjustedYear = month > 0 ? year : year - 1;

      final startDate = DateTime(adjustedYear, adjustedMonth, 1);
      final endDate = DateTime(adjustedYear, adjustedMonth + 1, 0, 23, 59, 59);

      final summary = getFinancialSummary(startDate, endDate);
      final monthKey =
          '$adjustedYear-${adjustedMonth.toString().padLeft(2, '0')}';

      trends[monthKey] = summary;
    }

    return trends;
  }
}
