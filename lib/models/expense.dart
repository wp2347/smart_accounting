// 导入Hive数据库包，用于本地数据存储
import 'package:hive/hive.dart';

// 这是一个生成的文件，用于Hive数据库的序列化和反序列化
// 运行flutter packages pub run build_runner build可以生成
part 'expense.g.dart';

// 注释说明：Hive不直接支持枚举类型，所以我们使用整数来存储枚举值
// 并提供辅助方法在整数和枚举之间进行转换

// @HiveType是Hive的注解，用于标记这是一个Hive数据模型
// typeId是唯一标识符，每个Hive模型必须有一个唯一的typeId
@HiveType(typeId: 0)
// Expense类继承自HiveObject，这样它就可以使用Hive的CRUD操作
class Expense extends HiveObject {
  // @HiveField是Hive的注解，用于标记字段的索引
  // 每个字段都有一个唯一的索引，用于数据库存储
  @HiveField(0)
  String id; // 支出记录的唯一标识符

  @HiveField(1)
  String title; // 支出记录的标题

  @HiveField(2)
  double amount; // 支出金额

  @HiveField(3)
  int type; // 类型：0表示收入，1表示支出

  @HiveField(4)
  int category; // 分类：0-7分别表示不同的支出类别

  @HiveField(5)
  int paymentMethod; // 支付方式：0-4分别表示不同的支付方式

  @HiveField(6)
  DateTime date; // 支出日期

  @HiveField(7)
  String? description; // 备注，使用?表示可选字段

  @HiveField(8)
  String? imagePath; // 图片路径，用于食物识别功能

  @HiveField(9)
  double? calories; // 热量，用于食物热量分析

  @HiveField(10)
  Map<String, double>? nutritionInfo; // 营养信息，包含蛋白质、碳水化合物等

  // 构造函数，用于创建Expense对象
  // required关键字表示必填字段
  Expense({
    required this.id,
    required this.title,
    required this.amount,
    required int type, // 直接使用整数类型，避免Hive适配器问题
    required int category,
    required int paymentMethod,
    required this.date,
    this.description,
    this.imagePath,
    this.calories,
    this.nutritionInfo,
  })   // 直接赋值，不做转换
  : type = type,
        category = category,
        paymentMethod = paymentMethod;

  // 工厂构造函数，用于从枚举创建对象
  factory Expense.fromEnums({
    required String id,
    required String title,
    required double amount,
    required ExpenseType type,
    required ExpenseCategory category,
    required PaymentMethod paymentMethod,
    required DateTime date,
    String? description,
    String? imagePath,
    double? calories,
    Map<String, double>? nutritionInfo,
  }) {
    return Expense(
      id: id,
      title: title,
      amount: amount,
      type: type == ExpenseType.income ? 0 : 1,
      category: category.index,
      paymentMethod: paymentMethod.index,
      date: date,
      description: description,
      imagePath: imagePath,
      calories: calories,
      nutritionInfo: nutritionInfo,
    );
  }

  // Getter方法，用于将整数转换为枚举类型
  // 这样外部代码可以直接使用expense.expenseType获取枚举值，而不需要处理整数
  ExpenseType get expenseType =>
      type == 0 ? ExpenseType.income : ExpenseType.expense;

  // Setter方法，用于将枚举类型转换为整数存储
  set expenseType(ExpenseType value) {
    type = value == ExpenseType.income ? 0 : 1;
  }

  // 分类的Getter和Setter方法
  ExpenseCategory get expenseCategory => ExpenseCategory.values[category];

  set expenseCategory(ExpenseCategory value) {
    category = value.index;
  }

  // 支付方式的Getter和Setter方法
  PaymentMethod get paymentMethodType => PaymentMethod.values[paymentMethod];

  set paymentMethodType(PaymentMethod value) {
    paymentMethod = value.index;
  }

  // 工厂方法，用于从JSON数据创建Expense对象
  // 常用于从API获取数据后转换为对象
  factory Expense.fromJson(Map<String, dynamic> json) {
    final expenseType = ExpenseType.values.byName(json['type']);
    final expenseCategory = ExpenseCategory.values.byName(json['category']);
    final paymentMethodType =
        PaymentMethod.values.byName(json['paymentMethod']);

    return Expense(
      id: json['id'],
      title: json['title'],
      amount: json['amount'].toDouble(),
      type: expenseType == ExpenseType.income ? 0 : 1, // 转换为整数
      category: expenseCategory.index, // 转换为整数
      paymentMethod: paymentMethodType.index, // 转换为整数
      date: DateTime.parse(json['date']), // 解析ISO格式的日期字符串
      description: json['description'],
      imagePath: json['imagePath'],
      calories: json['calories']?.toDouble(), // 使用?表示可能为null
      nutritionInfo: json['nutritionInfo'] != null
          ? Map<String, double>.from(json['nutritionInfo']) // 转换为Map类型
          : null,
    );
  }

  // toJson方法，用于将Expense对象转换为JSON格式
  // 常用于将数据发送到API或保存为JSON文件
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'type': expenseType.name, // 使用枚举的name属性获取字符串值
      'category': expenseCategory.name,
      'paymentMethod': paymentMethodType.name,
      'date': date.toIso8601String(), // 转换为ISO格式的日期字符串
      'description': description,
      'imagePath': imagePath,
      'calories': calories,
      'nutritionInfo': nutritionInfo,
    };
  }

  // Getter方法，用于格式化日期
  String get formattedDate {
    return '${date.year}-${_twoDigits(date.month)}-${_twoDigits(date.day)}';
  }

  // Getter方法，用于格式化金额
  // 添加货币符号和两位小数，以及千位分隔符
  String get formattedAmount {
    return '¥${_formatAmount(amount)}';
  }

  // 辅助方法：将数字格式化为两位小数
  String _twoDigits(int n) {
    return n.toString().padLeft(2, '0');
  }

  // 辅助方法：格式化金额，确保在各种场景下完整显示
  String _formatAmount(double amount) {
    // 优化金额显示，确保在各种组件中完整显示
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

  // Getter方法，用于获取分类的中文名称
  String get categoryName {
    switch (expenseCategory) {
      case ExpenseCategory.food:
        return '餐饮';
      case ExpenseCategory.shopping:
        return '购物';
      case ExpenseCategory.transportation:
        return '交通';
      case ExpenseCategory.entertainment:
        return '娱乐';
      case ExpenseCategory.utilities:
        return '水电费';
      case ExpenseCategory.healthcare:
        return '医疗';
      case ExpenseCategory.education:
        return '教育';
      case ExpenseCategory.other:
        return '其他';
    }
  }

  // Getter方法，用于获取类型的中文名称
  String get typeName {
    return expenseType == ExpenseType.income ? '收入' : '支出';
  }

  // Getter方法，用于获取支付方式的中文名称
  String get paymentMethodName {
    switch (paymentMethodType) {
      case PaymentMethod.cash:
        return '现金';
      case PaymentMethod.creditCard:
        return '信用卡';
      case PaymentMethod.debitCard:
        return '借记卡';
      case PaymentMethod.mobilePayment:
        return '移动支付';
      case PaymentMethod.bankTransfer:
        return '银行转账';
    }
  }
}

// 枚举类型：支出类型
// 枚举类型提供了类型安全性，避免使用魔法数字
enum ExpenseType {
  income, // 收入
  expense, // 支出
}

// 枚举类型：支出分类
enum ExpenseCategory {
  food, // 餐饮
  shopping, // 购物
  transportation, // 交通
  entertainment, // 娱乐
  utilities, // 水电费
  healthcare, // 医疗
  education, // 教育
  other, // 其他
}

// 枚举类型：支付方式
enum PaymentMethod {
  cash, // 现金
  creditCard, // 信用卡
  debitCard, // 借记卡
  mobilePayment, // 移动支付
  bankTransfer, // 银行转账
}
