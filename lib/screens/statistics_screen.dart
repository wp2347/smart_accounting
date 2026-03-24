import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/expense_provider.dart';
import '../models/expense.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

enum TimeRange {
  week,
  month,
  year,
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  TimeRange _selectedTimeRange = TimeRange.month;

  // 辅助方法：格式化金额，添加千位分隔符或单位转换
  String _formatAmount(double amount) {
    // 对于大金额，使用单位转换（万、亿）
    if (amount >= 100000000) {
      // 1亿以上
      return '${(amount / 100000000).toStringAsFixed(2)}亿';
    } else if (amount >= 10000) {
      // 1万以上
      return '${(amount / 10000).toStringAsFixed(2)}万';
    } else {
      // 对于小金额，使用千位分隔符
      final formatted = amount.toStringAsFixed(2);
      final parts = formatted.split('.');
      final integerPart = parts[0];
      final decimalPart = parts[1];

      // 添加千位分隔符
      final buffer = StringBuffer();
      for (int i = 0; i < integerPart.length; i++) {
        if (i > 0 && (integerPart.length - i) % 3 == 0) {
          buffer.write(',');
        }
        buffer.write(integerPart[i]);
      }

      return '$buffer.$decimalPart';
    }
  }

  @override
  Widget build(BuildContext context) {
    final expenseProvider = Provider.of<ExpenseProvider>(context);

    // Get date range based on selected time range
    final now = DateTime.now();
    DateTime startDate;
    DateTime endDate = now;

    switch (_selectedTimeRange) {
      case TimeRange.week:
        startDate = now.subtract(const Duration(days: 7));
        break;
      case TimeRange.month:
        startDate = DateTime(now.year, now.month, 1);
        break;
      case TimeRange.year:
        startDate = DateTime(now.year, 1, 1);
        break;
    }

    final categoryBreakdown =
        expenseProvider.getCategoryBreakdown(startDate, endDate);
    final summary = expenseProvider.getFinancialSummary(startDate, endDate);

    // Prepare data for pie chart
    final pieChartData = _preparePieChartData(categoryBreakdown);

    // Prepare data for bar chart
    final barChartData =
        _prepareBarChartData(expenseProvider, _selectedTimeRange);

    return Scaffold(
      appBar: AppBar(
        title: const Text('统计分析'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Time range selector
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ToggleButtons(
                  isSelected: [
                    _selectedTimeRange == TimeRange.week,
                    _selectedTimeRange == TimeRange.month,
                    _selectedTimeRange == TimeRange.year,
                  ],
                  onPressed: (index) {
                    setState(() {
                      _selectedTimeRange = TimeRange.values[index];
                    });
                  },
                  borderRadius: BorderRadius.circular(20.0),
                  selectedBorderColor: const Color(0xFFff6b9d),
                  selectedColor: Colors.white,
                  fillColor: const Color(0xFFff6b9d),
                  color: const Color(0xFFff6b9d),
                  constraints: const BoxConstraints(
                    minHeight: 40.0,
                    minWidth: 80.0,
                  ),
                  children: const [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text('本周'),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text('本月'),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text('本年'),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 24.0),

            // Summary cards
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSummaryCard(
                  title: '总收入',
                  amount: summary['totalIncome'] ?? 0.0,
                  color: Colors.green,
                  icon: Icons.arrow_downward,
                ),
                _buildSummaryCard(
                  title: '总支出',
                  amount: summary['totalExpense'] ?? 0.0,
                  color: Colors.red,
                  icon: Icons.arrow_upward,
                ),
                _buildSummaryCard(
                  title: '结余',
                  amount: summary['balance'] ?? 0.0,
                  color: Colors.blue,
                  icon: Icons.account_balance_wallet,
                ),
              ],
            ),

            const SizedBox(height: 24.0),

            // Category pie chart
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '支出分类',
                      style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16.0),
                    SizedBox(
                      height: 300.0,
                      child: pieChartData.isNotEmpty
                          ? PieChart(
                              PieChartData(
                                sections: pieChartData,
                                sectionsSpace: 2.0,
                                centerSpaceRadius: 60.0,
                                centerSpaceColor: Colors.transparent,
                                pieTouchData: PieTouchData(
                                  touchCallback:
                                      (FlTouchEvent event, pieTouchResponse) {},
                                ),
                              ),
                            )
                          : const Center(
                              child: Text('暂无数据'),
                            ),
                    ),
                    const SizedBox(height: 16.0),
                    // Legend
                    Wrap(
                      spacing: 16.0,
                      runSpacing: 8.0,
                      children: categoryBreakdown.entries.map((entry) {
                        if (entry.value > 0) {
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 12.0,
                                height: 12.0,
                                decoration: BoxDecoration(
                                  color: _getCategoryColor(entry.key),
                                  borderRadius: BorderRadius.circular(6.0),
                                ),
                              ),
                              const SizedBox(width: 4.0),
                              Text(
                                '${entry.key.name}: ¥${_formatAmount(entry.value)}',
                                style: const TextStyle(fontSize: 12.0),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ],
                          );
                        }
                        return const SizedBox.shrink();
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24.0),

            // Trend bar chart
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '收支趋势',
                      style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16.0),
                    SizedBox(
                      height: 300.0,
                      child: BarChart(
                        BarChartData(
                          barGroups: barChartData,
                          titlesData: FlTitlesData(
                            show: true,
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Text(
                                      _getBarChartLabel(
                                          value.toInt(), _selectedTimeRange),
                                      style: const TextStyle(fontSize: 10.0),
                                    ),
                                  );
                                },
                                reservedSize: 30,
                              ),
                            ),
                            leftTitles: const AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 40,
                              ),
                            ),
                            topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                          ),
                          borderData: FlBorderData(show: false),
                          gridData: const FlGridData(show: true),
                          barTouchData: BarTouchData(enabled: true),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24.0),

            // Financial analysis
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '财务分析',
                      style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16.0),
                    _buildAnalysisItem(
                        '收入最高的类别',
                        _getTopCategory(expenseProvider, ExpenseType.income,
                            startDate, endDate)),
                    _buildAnalysisItem(
                        '支出最高的类别',
                        _getTopCategory(expenseProvider, ExpenseType.expense,
                            startDate, endDate)),
                    _buildAnalysisItem('平均每日支出',
                        '¥${_formatAmount(summary['totalExpense']! / (endDate.difference(startDate).inDays + 1))}'),
                    _buildAnalysisItem('储蓄率',
                        '${(summary['totalIncome']! > 0 ? (summary['balance']! / summary['totalIncome']!) * 100 : 0).toStringAsFixed(1)}%'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required double amount,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14.0,
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
              const SizedBox(height: 8.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '¥${_formatAmount(amount)}',
                      style: TextStyle(
                        fontSize: 20.0,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                  Icon(
                    icon,
                    color: color,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<PieChartSectionData> _preparePieChartData(
      Map<ExpenseCategory, double> breakdown) {
    final total = breakdown.values.fold(0.0, (sum, value) => sum + value);

    if (total == 0) return [];

    return breakdown.entries.map((entry) {
      final percentage = (entry.value / total) * 100;
      if (percentage > 0) {
        return PieChartSectionData(
          color: _getCategoryColor(entry.key),
          value: entry.value,
          title: '${percentage.toStringAsFixed(0)}%',
          radius: 100.0,
          titleStyle: const TextStyle(
            fontSize: 12.0,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        );
      }
      return PieChartSectionData(color: Colors.transparent, value: 0);
    }).toList();
  }

  List<BarChartGroupData> _prepareBarChartData(
      ExpenseProvider expenseProvider, TimeRange timeRange) {
    final now = DateTime.now();
    List<BarChartGroupData> groups = [];

    switch (timeRange) {
      case TimeRange.week:
        // Last 7 days
        for (int i = 6; i >= 0; i--) {
          final date = now.subtract(Duration(days: i));
          final startOfDay = DateTime(date.year, date.month, date.day);
          final endOfDay =
              DateTime(date.year, date.month, date.day, 23, 59, 59);
          final summary =
              expenseProvider.getFinancialSummary(startOfDay, endOfDay);

          groups.add(
            BarChartGroupData(
              x: 6 - i,
              barRods: [
                BarChartRodData(
                  toY: summary['totalIncome'] ?? 0,
                  color: Colors.green,
                  width: 16.0,
                ),
                BarChartRodData(
                  toY: summary['totalExpense'] ?? 0,
                  color: Colors.red,
                  width: 16.0,
                ),
              ],
            ),
          );
        }
        break;

      case TimeRange.month:
        // Current month, by weeks
        final startOfMonth = DateTime(now.year, now.month, 1);
        final daysInMonth = DateTime(now.year, now.month + 1, 0).day;

        for (int week = 0; week < 5; week++) {
          final startDate = startOfMonth.add(Duration(days: week * 7));
          final endDate = startDate.add(const Duration(days: 6));
          final actualEndDate = endDate.isAfter(now) ? now : endDate;

          final summary =
              expenseProvider.getFinancialSummary(startDate, actualEndDate);

          groups.add(
            BarChartGroupData(
              x: week,
              barRods: [
                BarChartRodData(
                  toY: summary['totalIncome'] ?? 0,
                  color: Colors.green,
                  width: 16.0,
                ),
                BarChartRodData(
                  toY: summary['totalExpense'] ?? 0,
                  color: Colors.red,
                  width: 16.0,
                ),
              ],
            ),
          );
        }
        break;

      case TimeRange.year:
        // Current year, by months
        for (int month = 0; month < 12; month++) {
          final startDate = DateTime(now.year, month + 1, 1);
          final endDate = DateTime(now.year, month + 2, 0, 23, 59, 59);
          final actualEndDate = endDate.isAfter(now) ? now : endDate;

          final summary =
              expenseProvider.getFinancialSummary(startDate, actualEndDate);

          groups.add(
            BarChartGroupData(
              x: month,
              barRods: [
                BarChartRodData(
                  toY: summary['totalIncome'] ?? 0,
                  color: Colors.green,
                  width: 16.0,
                ),
                BarChartRodData(
                  toY: summary['totalExpense'] ?? 0,
                  color: Colors.red,
                  width: 16.0,
                ),
              ],
            ),
          );
        }
        break;
    }

    return groups;
  }

  String _getBarChartLabel(int index, TimeRange timeRange) {
    switch (timeRange) {
      case TimeRange.week:
        final now = DateTime.now();
        final date = now.subtract(Duration(days: 6 - index));
        return '${date.month}/${date.day}';
      case TimeRange.month:
        return '第${index + 1}周';
      case TimeRange.year:
        return '${index + 1}月';
    }
  }

  Color _getCategoryColor(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.food:
        return Colors.red;
      case ExpenseCategory.shopping:
        return Colors.pink;
      case ExpenseCategory.transportation:
        return Colors.blue;
      case ExpenseCategory.entertainment:
        return Colors.purple;
      case ExpenseCategory.utilities:
        return Colors.green;
      case ExpenseCategory.healthcare:
        return Colors.teal;
      case ExpenseCategory.education:
        return Colors.orange;
      case ExpenseCategory.other:
        return Colors.grey;
    }
  }

  Widget _buildAnalysisItem(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFFff6b9d),
            ),
          ),
        ],
      ),
    );
  }

  String _getTopCategory(ExpenseProvider provider, ExpenseType type,
      DateTime startDate, DateTime endDate) {
    final expenses = provider
        .getExpensesByDateRange(startDate, endDate)
        .where((expense) => expense.expenseType == type);

    final categoryMap = <ExpenseCategory, double>{};

    for (final expense in expenses) {
      categoryMap[expense.expenseCategory] =
          (categoryMap[expense.expenseCategory] ?? 0) + expense.amount;
    }

    if (categoryMap.isEmpty) return '暂无数据';

    final topCategory =
        categoryMap.entries.reduce((a, b) => a.value > b.value ? a : b);
    return '${topCategory.key.name}: ¥${_formatAmount(topCategory.value)}';
  }
}
