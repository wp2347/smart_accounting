import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../providers/theme_provider.dart';
import '../models/expense.dart';
import 'record_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final expenseProvider = Provider.of<ExpenseProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final todayExpenses = expenseProvider.getTodayExpenses();
    final todayCalories = expenseProvider.getTodayCalories();

    // Get today's summary
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final todaySummary =
        expenseProvider.getFinancialSummary(startOfDay, endOfDay);

    // Get this month's summary
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
    final monthSummary =
        expenseProvider.getFinancialSummary(startOfMonth, endOfMonth);

    return Scaffold(
      appBar: AppBar(
        title: const Text('智能记账软件'),
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: () => themeProvider.toggleTheme(),
            tooltip: '切换主题',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome message with anime-style design
            const Text(
              '欢迎回来！',
              style: TextStyle(
                fontSize: 24.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8.0),
            Text(
              '今天是 ${now.year}年${now.month}月${now.day}日',
              style: TextStyle(
                fontSize: 16.0,
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),

            const SizedBox(height: 24.0),

            // Financial overview cards
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildOverviewCard(
                  context,
                  title: '今日收入',
                  amount: todaySummary['totalIncome'] ?? 0.0,
                  color: Colors.green,
                  icon: Icons.arrow_downward,
                ),
                const SizedBox(width: 8.0), // 添加间距
                _buildOverviewCard(
                  context,
                  title: '今日支出',
                  amount: todaySummary['totalExpense'] ?? 0.0,
                  color: Colors.red,
                  icon: Icons.arrow_upward,
                ),
                const SizedBox(width: 8.0), // 添加间距
                _buildOverviewCard(
                  context,
                  title: '本月结余',
                  amount: monthSummary['balance'] ?? 0.0,
                  color: Colors.blue,
                  icon: Icons.account_balance_wallet,
                ),
              ],
            ),

            const SizedBox(height: 24.0),

            // Quick record button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const RecordScreen()),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('快速记账'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  textStyle: const TextStyle(fontSize: 18.0),
                ),
              ),
            ),

            const SizedBox(height: 24.0),

            // Today's calories
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '今日热量摄入',
                      style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${todayCalories.toStringAsFixed(0)} 卡路里',
                          style: const TextStyle(
                            fontSize: 32.0,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFff6b9d),
                          ),
                        ),
                        const Icon(
                          Icons.fastfood,
                          size: 48.0,
                          color: Color(0xFFff6b9d),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8.0),
                    LinearProgressIndicator(
                      value:
                          todayCalories / 2000, // 2000 calories as daily goal
                      backgroundColor: Colors.grey[200],
                      valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFFff6b9d)),
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      '建议每日摄入: 2000 卡路里',
                      style: TextStyle(
                        fontSize: 12.0,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24.0),

            // Recent expenses
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '最近记录',
                  style: TextStyle(
                    fontSize: 18.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    // Navigate to statistics screen or full list
                  },
                  child: const Text('查看全部'),
                ),
              ],
            ),

            const SizedBox(height: 12.0),

            // Expense list
            todayExpenses.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Text('今天还没有记账记录哦～'),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount:
                        todayExpenses.length > 5 ? 5 : todayExpenses.length,
                    itemBuilder: (context, index) {
                      final expense = todayExpenses[index];
                      return _buildExpenseItem(context, expense);
                    },
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewCard(
    BuildContext context, {
    required String title,
    required double amount,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        elevation: 2,
        child: Container(
          padding: const EdgeInsets.all(12.0), // 调整内边距
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13.0, // 减小标题字体
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
              const SizedBox(height: 6.0), // 调整间距
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '¥${_formatAmount(amount)}',
                      style: TextStyle(
                        fontSize: 18.0, // 调整金额字体大小
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                      softWrap: false,
                      overflow: TextOverflow.clip, // 直接裁剪而不是显示省略号
                    ),
                  ),
                  const SizedBox(width: 6.0), // 添加图标间距
                  Icon(
                    icon,
                    color: color,
                    size: 18.0, // 调整图标大小
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 辅助方法：格式化金额，确保在卡片中完整显示
  String _formatAmount(double amount) {
    // 优化金额显示，确保在卡片中完整显示
    if (amount >= 100000000) {
      // 1亿以上
      // 保留1位小数，减少字符数
      return '${(amount / 100000000).toStringAsFixed(1)}亿';
    } else if (amount >= 10000) {
      // 1万以上
      // 保留1位小数，减少字符数
      return '${(amount / 10000).toStringAsFixed(1)}万';
    } else if (amount >= 1000) {
      // 1千以上
      // 不显示小数，减少字符数
      return amount.toStringAsFixed(0);
    } else {
      // 小金额显示两位小数
      return amount.toStringAsFixed(2);
    }
  }

  Widget _buildExpenseItem(BuildContext context, Expense expense) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4.0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          width: 48.0,
          height: 48.0,
          decoration: BoxDecoration(
            color: expense.expenseType == ExpenseType.income
                ? Colors.green[100]
                : Colors.red[100],
            borderRadius: BorderRadius.circular(12.0),
          ),
          child: Icon(
            expense.expenseType == ExpenseType.income
                ? Icons.arrow_downward
                : Icons.arrow_upward,
            color: expense.expenseType == ExpenseType.income
                ? Colors.green
                : Colors.red,
          ),
        ),
        title: Text(expense.title),
        subtitle: Text(
          '${expense.formattedDate} • ${expense.categoryName}',
          style: TextStyle(
            fontSize: 12.0,
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              expense.formattedAmount,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: expense.type == ExpenseType.income
                    ? Colors.green
                    : Colors.red,
              ),
            ),
            if (expense.calories != null) ...[
              const SizedBox(height: 4.0),
              Text(
                '${expense.calories?.toStringAsFixed(0)} 卡路里',
                style: const TextStyle(
                  fontSize: 10.0,
                  color: Color(0xFFff6b9d),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
