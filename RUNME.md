# 智能记账软件 - 运行指南

## 修复说明

我已经修复了项目中的主要问题，特别是 Hive 数据模型的问题。主要修复内容包括：

1. **修复了 Hive 数据模型**：将枚举类型的直接存储改为使用整数存储，并添加了辅助方法来转换枚举类型
2. **移除了不必要的 Hive 适配器注册**：由于修改了数据模型，不再需要特殊的适配器来处理枚举类型
3. **更新了所有访问枚举类型的代码**：使用新的辅助方法来访问枚举类型，确保代码的一致性

## 运行步骤

### 步骤 1：安装依赖

```bash
flutter pub get
```

### 步骤 2：运行项目

```bash
# 运行在Android设备/模拟器
flutter run -d android

# 运行在iOS设备/模拟器
flutter run -d ios

# 运行在Web
flutter run -d chrome
```

## 项目结构

```
lib/
├── main.dart                 # 应用入口
├── models/                   # 数据模型
│   └── expense.dart          # 收支记录模型（已修复）
├── providers/                # 状态管理
│   ├── theme_provider.dart   # 主题管理
│   └── expense_provider.dart # 收支记录管理（已修复）
├── screens/                  # 页面组件
│   ├── home_screen.dart      # 首页（已修复）
│   ├── record_screen.dart    # 记账页
│   ├── statistics_screen.dart # 统计页（已修复）
│   └── profile_screen.dart   # 我的页面
└── utils/                    # 工具类
    └── export_utils.dart     # 数据导出工具
```

## 核心功能

- 智能记账与分类
- 数据可视化图表
- 食物热量分析
- 多格式数据导出
- 主题切换

## 技术栈

- **开发框架**：Flutter 3.10.0+
- **状态管理**：Provider
- **本地存储**：Hive
- **图表可视化**：fl_chart
- **数据导出**：excel + syncfusion_flutter_xlsio
- **图像处理**：image_picker

现在您可以按照上述步骤运行项目，享受智能记账软件带来的便利！
