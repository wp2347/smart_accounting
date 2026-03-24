import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../providers/theme_provider.dart';
import '../providers/expense_provider.dart';
import '../models/expense.dart';
import '../utils/export_utils.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _showGoals = false;
  bool _showDataManagement = false;
  bool _showSettings = false;

  // Mock goal data
  double _monthlyIncomeGoal = 10000.0;
  double _monthlySavingGoal = 3000.0;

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
    final themeProvider = Provider.of<ThemeProvider>(context);
    final expenseProvider = Provider.of<ExpenseProvider>(context);

    // Get this month's summary for goal progress
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
    final monthSummary =
        expenseProvider.getFinancialSummary(startOfMonth, endOfMonth);

    final incomeProgress = _monthlyIncomeGoal > 0
        ? (monthSummary['totalIncome'] ?? 0.0) / _monthlyIncomeGoal
        : 0.0;
    final savingProgress = _monthlySavingGoal > 0
        ? (monthSummary['balance'] ?? 0.0) / _monthlySavingGoal
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('我的'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User profile card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    // Avatar
                    Container(
                      width: 80.0,
                      height: 80.0,
                      decoration: BoxDecoration(
                        color: const Color(0xFFff6b9d),
                        borderRadius: BorderRadius.circular(40.0),
                      ),
                      child: const Center(
                        child: Text(
                          '用户',
                          style: TextStyle(
                            fontSize: 24.0,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16.0),
                    // User info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '智能记账用户',
                            style: TextStyle(
                              fontSize: 18.0,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8.0),
                          Text(
                            '记账天数: ${_calculateDaysUsing(expenseProvider)} 天',
                            style: TextStyle(
                              color:
                                  Theme.of(context).textTheme.bodyMedium?.color,
                            ),
                          ),
                          const SizedBox(height: 4.0),
                          Text(
                            '累计记录: ${expenseProvider.expenses.length} 条',
                            style: TextStyle(
                              color:
                                  Theme.of(context).textTheme.bodyMedium?.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24.0),

            // Goals section
            _buildExpandableSection(
              title: '目标管理',
              isExpanded: _showGoals,
              onToggle: () => setState(() => _showGoals = !_showGoals),
              children: [
                const SizedBox(height: 16.0),
                // Monthly income goal
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('月度收入目标'),
                        Text('¥${_formatAmount(_monthlyIncomeGoal)}'),
                      ],
                    ),
                    const SizedBox(height: 8.0),
                    LinearProgressIndicator(
                      value: incomeProgress > 1 ? 1.0 : incomeProgress,
                      backgroundColor: Colors.grey[200],
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(Colors.green),
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      '已完成: ¥${_formatAmount(monthSummary['totalIncome'] ?? 0.0)} / ¥${_formatAmount(_monthlyIncomeGoal)}',
                      style: const TextStyle(fontSize: 12.0),
                    ),
                  ],
                ),
                const SizedBox(height: 16.0),
                // Monthly saving goal
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('月度储蓄目标'),
                        Text('¥${_formatAmount(_monthlySavingGoal)}'),
                      ],
                    ),
                    const SizedBox(height: 8.0),
                    LinearProgressIndicator(
                      value: savingProgress > 1 ? 1.0 : savingProgress,
                      backgroundColor: Colors.grey[200],
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(Colors.blue),
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      '已完成: ¥${monthSummary['balance']?.toStringAsFixed(2) ?? '0.00'} / ¥${_monthlySavingGoal.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 12.0),
                    ),
                  ],
                ),
                const SizedBox(height: 16.0),
                // Edit goals button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      // Show edit goals dialog
                      _showEditGoalsDialog();
                    },
                    child: const Text('修改目标'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16.0),

            // Data management section
            _buildExpandableSection(
              title: '数据管理',
              isExpanded: _showDataManagement,
              onToggle: () =>
                  setState(() => _showDataManagement = !_showDataManagement),
              children: [
                const SizedBox(height: 16.0),
                // Export options
                Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.file_download),
                      title: const Text('导出为Excel'),
                      subtitle: const Text('导出所有记账记录到Excel文件'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16.0),
                      onTap: () => _handleExport('excel'),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.file_copy),
                      title: const Text('导出为TXT'),
                      subtitle: const Text('导出所有记账记录到文本文件'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16.0),
                      onTap: () => _handleExport('txt'),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.copy_all),
                      title: const Text('复制记录'),
                      subtitle: const Text('复制单条或多条记录到剪贴板'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16.0),
                      onTap: () => _handleCopy(),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.backup),
                      title: const Text('本地备份'),
                      subtitle: const Text('创建数据备份到本地存储'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16.0),
                      onTap: () => _handleBackup(),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 16.0),

            // Settings section
            _buildExpandableSection(
              title: '设置',
              isExpanded: _showSettings,
              onToggle: () => setState(() => _showSettings = !_showSettings),
              children: [
                const SizedBox(height: 16.0),
                // Theme settings
                ListTile(
                  leading: const Icon(Icons.brightness_6),
                  title: const Text('主题设置'),
                  subtitle: Text(
                    themeProvider.themeMode == ThemeMode.light
                        ? '浅色模式'
                        : themeProvider.themeMode == ThemeMode.dark
                            ? '深色模式'
                            : '跟随系统',
                  ),
                  trailing: Switch(
                    value: themeProvider.themeMode == ThemeMode.dark,
                    onChanged: (value) {
                      themeProvider
                          .setTheme(value ? ThemeMode.dark : ThemeMode.light);
                    },
                    activeThumbColor: const Color(0xFFff6b9d),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.notifications),
                  title: const Text('提醒设置'),
                  subtitle: const Text('设置预算提醒和目标达成通知'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16.0),
                  onTap: () => _handleNotifications(),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.security),
                  title: const Text('隐私设置'),
                  subtitle: const Text('管理数据隐私和安全选项'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16.0),
                  onTap: () => _handlePrivacy(),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.info),
                  title: const Text('关于应用'),
                  subtitle: const Text('版本 1.0.0'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16.0),
                  onTap: () => _handleAbout(),
                ),
              ],
            ),

            const SizedBox(height: 24.0),

            // Financial health tips
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '财务健康小贴士',
                      style: TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    const Text(
                      '💡 建议将每月收入的30%用于储蓄',
                      style: TextStyle(fontSize: 14.0),
                    ),
                    const SizedBox(height: 8.0),
                    const Text(
                      '💡 餐饮支出最好控制在收入的20%以内',
                      style: TextStyle(fontSize: 14.0),
                    ),
                    const SizedBox(height: 8.0),
                    const Text(
                      '💡 定期查看统计分析，了解自己的消费习惯',
                      style: TextStyle(fontSize: 14.0),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandableSection({
    required String title,
    required bool isExpanded,
    required VoidCallback onToggle,
    required List<Widget> children,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: const Color(0xFFff6b9d),
                  ),
                  onPressed: onToggle,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            // Content
            if (isExpanded)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: children,
              ),
          ],
        ),
      ),
    );
  }

  int _calculateDaysUsing(ExpenseProvider provider) {
    if (provider.expenses.isEmpty) return 0;

    final firstExpense =
        provider.expenses.reduce((a, b) => a.date.isBefore(b.date) ? a : b);
    final days = DateTime.now().difference(firstExpense.date).inDays + 1;

    return days;
  }

  void _showEditGoalsDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('设置目标'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Monthly income goal
              TextField(
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: '月度收入目标',
                  prefixText: '¥',
                ),
                controller:
                    TextEditingController(text: _monthlyIncomeGoal.toString()),
                onChanged: (value) {
                  if (value.isNotEmpty) {
                    _monthlyIncomeGoal = double.parse(value);
                  }
                },
              ),
              const SizedBox(height: 16.0),
              // Monthly saving goal
              TextField(
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: '月度储蓄目标',
                  prefixText: '¥',
                ),
                controller:
                    TextEditingController(text: _monthlySavingGoal.toString()),
                onChanged: (value) {
                  if (value.isNotEmpty) {
                    _monthlySavingGoal = double.parse(value);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  // Goals are already updated via onChanged callbacks
                });
                Navigator.pop(context);
              },
              child: const Text('保存'),
            ),
          ],
        );
      },
    );
  }

  void _handleExport(String format) async {
    final expenseProvider =
        Provider.of<ExpenseProvider>(context, listen: false);
    final expenses = expenseProvider.expenses;

    if (expenses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('暂无记账记录可导出')),
      );
      return;
    }

    File? file;
    String message;

    if (format == 'excel') {
      file = await ExportUtils.exportToExcel(expenses);
      message = file != null ? 'Excel导出成功！' : 'Excel导出失败';
    } else {
      file = await ExportUtils.exportToTxt(expenses);
      message = file != null ? 'TXT导出成功！' : 'TXT导出失败';
    }

    if (file != null) {
      message += ' 文件路径: ${file.path}';
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _handleCopy() async {
    final expenseProvider =
        Provider.of<ExpenseProvider>(context, listen: false);
    final expenses = expenseProvider.expenses;

    if (expenses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('暂无记账记录可复制')),
      );
      return;
    }

    // Copy all expenses to clipboard
    final content = ExportUtils.copyMultipleExpenses(expenses);
    await Clipboard.setData(ClipboardData(text: content));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('复制成功！已复制到剪贴板')),
    );
  }

  void _handleBackup() {
    // In real app, implement backup functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('备份功能开发中...')),
    );
  }

  void _handleNotifications() {
    // In real app, implement notification settings
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('通知设置开发中...')),
    );
  }

  void _handlePrivacy() {
    // In real app, implement privacy settings
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('隐私设置开发中...')),
    );
  }

  void _handleAbout() {
    // In real app, implement about page
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('关于页面开发中...')),
    );
  }
}
