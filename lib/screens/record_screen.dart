import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../providers/expense_provider.dart';
import '../models/expense.dart';

class RecordScreen extends StatefulWidget {
  const RecordScreen({super.key});

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  ExpenseType _selectedType = ExpenseType.expense;
  ExpenseCategory _selectedCategory = ExpenseCategory.other;
  PaymentMethod _selectedPaymentMethod = PaymentMethod.mobilePayment;
  DateTime _selectedDate = DateTime.now();
  File? _imageFile;
  double? _calories;
  Map<String, double>? _nutritionInfo;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (_formKey.currentState!.validate()) {
      final expenseProvider =
          Provider.of<ExpenseProvider>(context, listen: false);

      final expense = expenseProvider.createExpense(
        title: _titleController.text,
        amount: double.parse(_amountController.text),
        type: _selectedType,
        category: _selectedCategory,
        paymentMethod: _selectedPaymentMethod,
        date: _selectedDate,
        description: _descriptionController.text.isNotEmpty
            ? _descriptionController.text
            : null,
        imagePath: _imageFile?.path,
        calories: _calories,
        nutritionInfo: _nutritionInfo,
      );

      expenseProvider.addExpense(expense);

      // Reset form
      _resetForm();

      // Show success message and navigate back after snackbar is closed
      ScaffoldMessenger.of(context)
          .showSnackBar(
            const SnackBar(content: Text('记账成功！')),
          )
          .closed
          .then((_) {
        // Only navigate back if we're not on the root page
        if (ModalRoute.of(context)?.isCurrent == false) {
          Navigator.pop(context);
        }
      });
    }
  }

  void _resetForm() {
    _formKey.currentState!.reset();
    _titleController.clear();
    _amountController.clear();
    _descriptionController.clear();
    _selectedType = ExpenseType.expense;
    _selectedCategory = ExpenseCategory.other;
    _selectedPaymentMethod = PaymentMethod.mobilePayment;
    _selectedDate = DateTime.now();
    _imageFile = null;
    _calories = null;
    _nutritionInfo = null;
  }

  Future<void> _pickImage() async {
    // Create a simple bottom sheet instead of dialog to avoid navigator context issues
    showModalBottomSheet<ImageSource>(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('拍摄照片'),
                onTap: () {
                  Navigator.pop(context, ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('从相册上传'),
                onTap: () {
                  Navigator.pop(context, ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.cancel),
                title: const Text('取消'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    ).then((source) async {
      if (source != null) {
        final picker = ImagePicker();
        final pickedFile = await picker.pickImage(source: source);

        if (pickedFile != null) {
          setState(() {
            _imageFile = File(pickedFile.path);
          });

          // Simulate image recognition for calories
          // In real app, this would call an API or ML model
          await _simulateImageRecognition();
        }
      }
    });
  }

  Future<void> _simulateImageRecognition() async {
    // Simulate API call delay
    await Future.delayed(const Duration(seconds: 1));

    // Mock nutrition data
    setState(() {
      _calories = 520.0;
      _nutritionInfo = {
        '蛋白质': 25.5,
        '碳水化合物': 65.2,
        '脂肪': 18.7,
        '膳食纤维': 8.3,
      };
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('食物识别成功！已添加热量信息')),
    );
  }

  void _updateCategory() {
    final expenseProvider =
        Provider.of<ExpenseProvider>(context, listen: false);
    if (_titleController.text.isNotEmpty) {
      setState(() {
        _selectedCategory =
            expenseProvider.autoCategorize(_titleController.text);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('添加记录'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Type selection (Income/Expense)
              const Text(
                '类型',
                style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8.0),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<ExpenseType>(
                      title: const Text('收入'),
                      value: ExpenseType.income,
                      groupValue: _selectedType,
                      onChanged: (value) {
                        setState(() {
                          _selectedType = value!;
                        });
                      },
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<ExpenseType>(
                      title: const Text('支出'),
                      value: ExpenseType.expense,
                      groupValue: _selectedType,
                      onChanged: (value) {
                        setState(() {
                          _selectedType = value!;
                        });
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16.0),

              // Title input
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: '项目名称',
                  hintText: '例如：午餐、购物、工资',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '请输入项目名称';
                  }
                  return null;
                },
                onChanged: (value) => _updateCategory(),
              ),

              const SizedBox(height: 16.0),

              // Amount input
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: '金额',
                  hintText: '0.00',
                  prefixText: '¥',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '请输入金额';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null || amount <= 0) {
                    return '请输入有效的金额';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16.0),

              // Category selection
              const Text(
                '分类',
                style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8.0),
              Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                children: ExpenseCategory.values.map((category) {
                  return FilterChip(
                    label: Text(category.name),
                    selected: _selectedCategory == category,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 16.0),

              // Payment method selection
              const Text(
                '支付方式',
                style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8.0),
              DropdownButtonFormField<PaymentMethod>(
                initialValue: _selectedPaymentMethod,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                ),
                items: PaymentMethod.values.map((method) {
                  return DropdownMenuItem(
                    value: method,
                    child: Text(method.name),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedPaymentMethod = value!;
                  });
                },
              ),

              const SizedBox(height: 16.0),

              // Date selection
              const Text(
                '日期',
                style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8.0),
              InkWell(
                onTap: () async {
                  final pickedDate = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );

                  if (pickedDate != null) {
                    setState(() {
                      _selectedDate = pickedDate;
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12.0, vertical: 16.0),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
                        style: const TextStyle(fontSize: 16.0),
                      ),
                      const Icon(Icons.calendar_today),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16.0),

              // Image upload for food recognition
              if (_selectedType == ExpenseType.expense &&
                  _selectedCategory == ExpenseCategory.food) ...[
                const Text(
                  '食物照片（可选）',
                  style: TextStyle(
                    fontSize: 16.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8.0),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('拍摄照片'),
                      ),
                    ),
                    const SizedBox(width: 12.0),
                    if (_imageFile != null) ...[
                      Container(
                        width: 80.0,
                        height: 80.0,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8.0),
                          image: DecorationImage(
                            image: FileImage(_imageFile!),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (_calories != null) ...[
                  const SizedBox(height: 12.0),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '营养信息',
                            style: TextStyle(
                              fontSize: 14.0,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8.0),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('热量:'),
                              Text('${_calories?.toStringAsFixed(1)} 卡路里'),
                            ],
                          ),
                          if (_nutritionInfo != null) ...[
                            for (final entry in _nutritionInfo!.entries) ...[
                              const SizedBox(height: 4.0),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('${entry.key}:'),
                                  Text('${entry.value.toStringAsFixed(1)}g'),
                                ],
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16.0),
              ],

              // Description
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: '备注（可选）',
                  hintText: '添加一些备注信息...',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: 3,
              ),

              const SizedBox(height: 24.0),

              // Submit button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    textStyle: const TextStyle(fontSize: 18.0),
                  ),
                  child: const Text('保存记录'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
