import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:excel/excel.dart';
import '../models/expense.dart';

class ExportUtils {
  // Export expenses to Excel file
  static Future<File?> exportToExcel(List<Expense> expenses) async {
    try {
      // Create Excel instance
      final excel = Excel.createExcel();
      
      // Create sheet
      final sheet = excel['记账记录'];
      
      // Set headers
      sheet.appendRow([
        'ID',
        '项目名称',
        '金额',
        '类型',
        '分类',
        '支付方式',
        '日期',
        '备注',
        '热量',
        '蛋白质',
        '碳水化合物',
        '脂肪',
        '膳食纤维',
      ]);
      
      // Add data rows
      for (final expense in expenses) {
        sheet.appendRow([
          expense.id,
          expense.title,
          expense.amount,
          expense.typeName,
          expense.categoryName,
          expense.paymentMethodName,
          expense.formattedDate,
          expense.description ?? '',
          expense.calories ?? '',
          expense.nutritionInfo?['蛋白质'] ?? '',
          expense.nutritionInfo?['碳水化合物'] ?? '',
          expense.nutritionInfo?['脂肪'] ?? '',
          expense.nutritionInfo?['膳食纤维'] ?? '',
        ]);
      }
      
      // Get downloads directory
      final directory = await getApplicationDocumentsDirectory();
      final path = '${directory.path}/记账记录_${DateTime.now().toString().split(' ')[0]}.xlsx';
      
      // Save file
      final file = File(path);
      final bytes = excel.encode()!;
      await file.writeAsBytes(bytes);
      
      return file;
    } catch (e) {
      print('Error exporting to Excel: $e');
      return null;
    }
  }
  
  // Export expenses to TXT file
  static Future<File?> exportToTxt(List<Expense> expenses) async {
    try {
      // Create content
      String content = '智能记账软件 - 记账记录\n';
      content += '=' * 50 + '\n\n';
      
      for (final expense in expenses) {
        content += '项目名称: ${expense.title}\n';
        content += '金额: ${expense.formattedAmount}\n';
        content += '类型: ${expense.typeName}\n';
        content += '分类: ${expense.categoryName}\n';
        content += '支付方式: ${expense.paymentMethodName}\n';
        content += '日期: ${expense.formattedDate}\n';
        
        if (expense.description != null) {
          content += '备注: ${expense.description}\n';
        }
        
        if (expense.calories != null) {
          content += '热量: ${expense.calories?.toStringAsFixed(1)} 卡路里\n';
          
          if (expense.nutritionInfo != null) {
            for (final entry in expense.nutritionInfo!.entries) {
              content += '${entry.key}: ${entry.value.toStringAsFixed(1)}g\n';
            }
          }
        }
        
        content += '-' * 50 + '\n\n';
      }
      
      // Get downloads directory
      final directory = await getApplicationDocumentsDirectory();
      final path = '${directory.path}/记账记录_${DateTime.now().toString().split(' ')[0]}.txt';
      
      // Save file
      final file = File(path);
      await file.writeAsString(content);
      
      return file;
    } catch (e) {
      print('Error exporting to TXT: $e');
      return null;
    }
  }
  
  // Copy single expense to clipboard
  static String copyExpense(Expense expense) {
    String content = '项目名称: ${expense.title}\n';
    content += '金额: ${expense.formattedAmount}\n';
    content += '类型: ${expense.typeName}\n';
    content += '分类: ${expense.categoryName}\n';
    content += '支付方式: ${expense.paymentMethodName}\n';
    content += '日期: ${expense.formattedDate}\n';
    
    if (expense.description != null) {
      content += '备注: ${expense.description}\n';
    }
    
    if (expense.calories != null) {
      content += '热量: ${expense.calories?.toStringAsFixed(1)} 卡路里\n';
      
      if (expense.nutritionInfo != null) {
        for (final entry in expense.nutritionInfo!.entries) {
          content += '${entry.key}: ${entry.value.toStringAsFixed(1)}g\n';
        }
      }
    }
    
    return content;
  }
  
  // Copy multiple expenses to clipboard
  static String copyMultipleExpenses(List<Expense> expenses) {
    String content = '智能记账软件 - 记账记录\n';
    content += '=' * 50 + '\n\n';
    
    for (final expense in expenses) {
      content += copyExpense(expense);
      content += '-' * 50 + '\n\n';
    }
    
    return content;
  }
}
