// 导入Flutter的核心包
import 'package:flutter/material.dart';
// 导入状态管理库Provider
import 'package:provider/provider.dart';
// 导入本地存储库Hive
import 'package:hive_flutter/hive_flutter.dart';

// 导入自定义的状态管理类
import 'providers/theme_provider.dart';
import 'providers/expense_provider.dart';

// 导入自定义的页面组件
import 'screens/home_screen.dart';
import 'screens/record_screen.dart';
import 'screens/statistics_screen.dart';
import 'screens/profile_screen.dart';

// 导入自定义的数据模型
import 'models/expense.dart';

// 应用程序的入口点
void main() async {
  // 确保Flutter绑定已初始化（在使用异步操作前必须调用）
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化Hive本地存储
  await Hive.initFlutter();

  // 注册Hive适配器
  Hive.registerAdapter(ExpenseAdapter());

  // 打开Hive数据盒（类似数据库表）
  // 用于存储支出记录
  await Hive.openBox<Expense>('expenses');
  // 用于存储应用设置
  await Hive.openBox('settings');

  // 启动应用程序
  runApp(
    // 使用MultiProvider管理多个状态
    MultiProvider(
      // 注册状态提供者
      providers: [
        // 主题状态管理
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        // 支出记录状态管理
        ChangeNotifierProvider(create: (_) => ExpenseProvider()),
      ],
      // 根组件
      child: const MyApp(),
    ),
  );
}

// 应用程序的根组件，是一个无状态组件（StatelessWidget）
// 无状态组件：状态不会改变，一旦创建就不会重新渲染
class MyApp extends StatelessWidget {
  // 构造函数，使用super.key传递key
  // const关键字表示组件是不可变的，提高性能
  const MyApp({super.key});

  // 构建方法，返回Widget树
  @override
  Widget build(BuildContext context) {
    // 从Provider中获取主题状态
    final themeProvider = Provider.of<ThemeProvider>(context);

    // MaterialApp是Flutter应用的核心组件，提供了应用的基本配置
    return MaterialApp(
      // 应用标题
      title: '智能记账软件',
      // 隐藏调试模式的横幅
      debugShowCheckedModeBanner: false,
      // 浅色主题配置
      theme: themeProvider.lightTheme,
      // 深色主题配置
      darkTheme: themeProvider.darkTheme,
      // 当前使用的主题模式
      themeMode: themeProvider.themeMode,
      // 应用的首页
      home: const MainScreen(),
    );
  }
}

// 主屏幕组件，是一个有状态组件（StatefulWidget）
// 有状态组件：状态可以改变，当状态改变时会重新渲染
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  // 创建状态对象
  @override
  State<MainScreen> createState() => _MainScreenState();
}

// 主屏幕的状态类
class _MainScreenState extends State<MainScreen> {
  // 当前选中的底部导航栏索引
  int _currentIndex = 0;

  // 页面列表，包含应用的四个主要页面
  final List<Widget> _screens = [
    const HomeScreen(),   // 首页
    const RecordScreen(), // 记账页
    const StatisticsScreen(), // 统计页
    const ProfileScreen(), // 我的页面
  ];

  // 构建方法，返回主屏幕的Widget树
  @override
  Widget build(BuildContext context) {
    // Scaffold是Material Design的基本布局结构
    return Scaffold(
      // 主体内容，根据当前选中的索引显示对应的页面
      body: _screens[_currentIndex],
      // 底部导航栏
      bottomNavigationBar: BottomNavigationBar(
        // 当前选中的索引
        currentIndex: _currentIndex,
        // 点击导航项时的回调函数
        onTap: (index) {
          // 使用setState更新状态，触发重新渲染
          setState(() {
            _currentIndex = index;
          });
        },
        // 导航栏类型，fixed表示所有项都显示标签
        type: BottomNavigationBarType.fixed,
        // 导航项列表
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home), // 图标
            label: '首页', // 标签
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle),
            label: '记账',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: '统计',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: '我的',
          ),
        ],
      ),
    );
  }
}