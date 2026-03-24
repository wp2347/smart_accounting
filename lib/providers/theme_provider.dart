// 导入Flutter的主题相关包
import 'package:flutter/material.dart';
// 导入Hive数据库包，用于主题设置的持久化存储
import 'package:hive/hive.dart';

// ThemeProvider类使用with关键字混入ChangeNotifier
// ChangeNotifier是Flutter提供的一个简单的状态管理类，用于通知监听者状态变化
class ThemeProvider with ChangeNotifier {
  // 从Hive获取设置数据盒
  final Box _settingsBox = Hive.box('settings');
  // 主题模式，默认跟随系统
  ThemeMode _themeMode = ThemeMode.system;

  // 构造函数，在创建ThemeProvider实例时调用
  ThemeProvider() {
    // 加载保存的主题设置
    _loadTheme();
  }

  // Getter方法，用于获取当前主题模式
  ThemeMode get themeMode => _themeMode;

  // 私有方法，用于从Hive加载主题设置
  void _loadTheme() {
    // 从Hive获取保存的主题模式
    final savedTheme = _settingsBox.get('themeMode');
    // 如果有保存的主题模式，则使用保存的主题模式
    if (savedTheme != null) {
      // ThemeMode.values.byName()将字符串转换为ThemeMode枚举值
      _themeMode = ThemeMode.values.byName(savedTheme);
    }
  }

  // 切换主题模式的方法
  void toggleTheme() {
    // 如果当前是浅色模式，则切换为深色模式，否则切换为浅色模式
    _themeMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    // 保存主题设置到Hive
    _saveTheme();
    // 通知所有监听者主题模式已变化
    notifyListeners();
  }

  // 设置主题模式的方法
  void setTheme(ThemeMode mode) {
    // 设置主题模式
    _themeMode = mode;
    // 保存主题设置到Hive
    _saveTheme();
    // 通知所有监听者主题模式已变化
    notifyListeners();
  }

  // 私有方法，用于将主题设置保存到Hive
  void _saveTheme() {
    // 将主题模式的名称保存到Hive
    _settingsBox.put('themeMode', _themeMode.name);
  }

  // Getter方法，用于获取浅色主题数据
  // ThemeData是Flutter的主题数据类，包含了应用的所有样式设置
  ThemeData get lightTheme => ThemeData(
        brightness: Brightness.light, // 亮度：浅色
        primaryColor: const Color(0xFFff6b9d), // 主色调：粉色
        secondaryHeaderColor: const Color(0xFF4ecdc4), // 次要色调：青色
        scaffoldBackgroundColor: const Color(0xFFf7fff7), // 页面背景色
        cardColor: const Color(0xFFFFFFFF), // 卡片背景色
        canvasColor: const Color(0xFFffe66d), // 画布背景色
        textTheme: const TextTheme(
          // 文本主题
          headlineLarge: TextStyle(
            // 大标题样式
            fontSize: 32.0,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2f2f2f),
          ),
          headlineMedium: TextStyle(
            // 中标题样式
            fontSize: 24.0,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2f2f2f),
          ),
          bodyLarge: TextStyle(
            // 大文本样式
            fontSize: 16.0,
            color: Color(0xFF2f2f2f),
          ),
          bodyMedium: TextStyle(
            // 中文本样式
            fontSize: 14.0,
            color: Color(0xFF555555),
          ),
          labelLarge: TextStyle(
            // 标签样式
            fontSize: 14.0,
            fontWeight: FontWeight.bold,
            color: Color(0xFFff6b9d),
          ),
        ),
        buttonTheme: const ButtonThemeData(
          // 按钮主题
          buttonColor: Color(0xFFff6b9d),
          textTheme: ButtonTextTheme.primary,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          // 高架按钮主题
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFff6b9d),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.0),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          // 轮廓按钮主题
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFff6b9d),
            side: const BorderSide(color: Color(0xFFff6b9d)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.0),
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          // 文本按钮主题
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFFff6b9d),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          // 输入框主题
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15.0),
            borderSide: const BorderSide(color: Color(0xFFff6b9d), width: 2.0),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15.0),
            borderSide: const BorderSide(color: Color(0xFFe0e0e0)),
          ),
        ),
        appBarTheme: const AppBarTheme(
          // 应用栏主题
          backgroundColor: Color(0xFFff6b9d),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          // 底部导航栏主题
          backgroundColor: Colors.white,
          selectedItemColor: Color(0xFFff6b9d),
          unselectedItemColor: Color(0xFF9e9e9e),
          elevation: 8,
        ),
        cardTheme: CardThemeData(
          // 卡片主题
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          elevation: 4,
          shadowColor: Colors.black.withOpacity(0.1),
        ),
        colorScheme: ColorScheme.fromSwatch(
                primarySwatch: Colors.pink,
                brightness: Brightness.light) // 颜色方案
            .copyWith(surface: const Color(0xFFf7fff7)),
      );

  // Getter方法，用于获取深色主题数据
  ThemeData get darkTheme => ThemeData(
        brightness: Brightness.dark, // 亮度：深色
        primaryColor: const Color(0xFFff6b9d), // 主色调：粉色
        secondaryHeaderColor: const Color(0xFF4ecdc4), // 次要色调：青色
        scaffoldBackgroundColor: const Color(0xFF1a1a1a), // 页面背景色
        cardColor: const Color(0xFF2d2d2d), // 卡片背景色
        canvasColor: const Color(0xFF4ecdc4), // 画布背景色
        textTheme: const TextTheme(
          // 文本主题
          headlineLarge: TextStyle(
            // 大标题样式
            fontSize: 32.0,
            fontWeight: FontWeight.bold,
            color: Color(0xFFffffff),
          ),
          headlineMedium: TextStyle(
            // 中标题样式
            fontSize: 24.0,
            fontWeight: FontWeight.bold,
            color: Color(0xFFffffff),
          ),
          bodyLarge: TextStyle(
            // 大文本样式
            fontSize: 16.0,
            color: Color(0xFFffffff),
          ),
          bodyMedium: TextStyle(
            // 中文本样式
            fontSize: 14.0,
            color: Color(0xFFb0b0b0),
          ),
          labelLarge: TextStyle(
            // 标签样式
            fontSize: 14.0,
            fontWeight: FontWeight.bold,
            color: Color(0xFFff6b9d),
          ),
        ),
        buttonTheme: const ButtonThemeData(
          // 按钮主题
          buttonColor: Color(0xFFff6b9d),
          textTheme: ButtonTextTheme.primary,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          // 高架按钮主题
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFff6b9d),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.0),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          // 轮廓按钮主题
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFff6b9d),
            side: const BorderSide(color: Color(0xFFff6b9d)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.0),
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          // 文本按钮主题
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFFff6b9d),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          // 输入框主题
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15.0),
            borderSide: const BorderSide(color: Color(0xFFff6b9d), width: 2.0),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15.0),
            borderSide: const BorderSide(color: Color(0xFF424242)),
          ),
          fillColor: const Color(0xFF2d2d2d),
          filled: true,
        ),
        appBarTheme: const AppBarTheme(
          // 应用栏主题
          backgroundColor: Color(0xFF2d2d2d),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          // 底部导航栏主题
          backgroundColor: Color(0xFF2d2d2d),
          selectedItemColor: Color(0xFFff6b9d),
          unselectedItemColor: Color(0xFF757575),
          elevation: 8,
        ),
        cardTheme: CardThemeData(
          // 卡片主题
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          elevation: 4,
          shadowColor: Colors.black.withOpacity(0.3),
        ),
        colorScheme: ColorScheme.fromSwatch(
                primarySwatch: Colors.pink, brightness: Brightness.dark) // 颜色方案
            .copyWith(surface: const Color(0xFF2d2d2d)),
      );
}
