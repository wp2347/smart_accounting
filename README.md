# 智能记账软件（Flutter 跨端）

一款基于 Flutter 框架的跨平台智能记账软件，旨在通过智能化数据分析帮助用户实现财务健康管理。

## 主要功能

1. **用户收支管理系统**

   - 详细的收支记录录入功能
   - 智能分类系统，自动对支出进行类型划分
   - 多维度数据可视化：
     - 支出分类统计（饼图）
     - 周期统计分析（柱状图）
     - 自定义时间范围查询与数据对比

2. **智能财务分析与提醒**

   - 消费行为分析算法
   - 目标管理功能（月度/年度收入目标与储蓄目标）
   - 智能提醒系统
   - 定期生成财务健康报告

3. **数据导出与备份功能**

   - 多格式数据导出（Excel、TXT）
   - 一键复制功能
   - 本地备份与云端同步选项

4. **食物热量智能分析**

   - 图像识别功能，支持拍照或上传图片识别食物
   - 对接营养学数据库，实现食物种类识别与热量计算
   - 显示详细营养成分信息
   - 关联消费记录，自动为餐饮类支出添加热量标签

5. **个性化 UI/UX 设计**
   - 二次元可爱风格设计语言
   - 全响应式布局
   - 主题切换系统（浅色/深色模式）
   - 流畅的动画过渡效果

## 技术栈

- **开发框架**：Flutter 3.10.0+
- **编程语言**：Dart 3.0.0+
- **状态管理**：Provider
- **本地存储**：Hive
- **图表可视化**：fl_chart
- **图像选择**：image_picker
- **Excel 导出**：excel + syncfusion_flutter_xlsio
- **网络请求**：http
- **日期处理**：intl

## 项目结构

```
lib/
├── main.dart                 # 应用入口
├── models/                   # 数据模型
│   └── expense.dart          # 收支记录模型
├── providers/                # 状态管理
│   ├── theme_provider.dart   # 主题管理
│   └── expense_provider.dart # 收支记录管理
├── screens/                  # 页面组件
│   ├── home_screen.dart      # 首页
│   ├── record_screen.dart    # 记账页
│   ├── statistics_screen.dart # 统计页
│   └── profile_screen.dart   # 我的页面
└── utils/                    # 工具类
    └── export_utils.dart     # 数据导出工具
```

## 安装与运行

### 前置条件

- Flutter SDK 3.10.0+（[Flutter 安装指南](https://flutter.dev/docs/get-started/install)）
- Dart SDK 3.0.0+
- Android Studio 或 VS Code（推荐）

### 安装依赖

```bash
flutter pub get
```

### 生成 Hive 适配器

```bash
flutter packages pub run build_runner build
```

### 运行应用

```bash
# 运行在Android模拟器/设备
flutter run -d android

# 运行在iOS模拟器/设备
flutter run -d ios

# 运行在Web
flutter run -d chrome
```

### 构建应用

```bash
# 构建Android APK
flutter build apk

# 构建iOS IPA
flutter build ios

# 构建Web应用
flutter build web
```

## 开发说明

### 主题设计

应用采用二次元可爱风格设计，主要配色方案：

- 主色调：粉色系（#ff6b9d）
- 辅助色：青色系（#4ecdc4）、黄色系（#ffe66d）
- 深色模式：深色背景配合亮色强调色

### 智能分类规则

系统会根据收支记录的标题自动进行分类：

- 餐饮类：包含"food"、"restaurant"、"meal"等关键词
- 购物类：包含"shop"、"buy"、"clothes"等关键词
- 交通类：包含"transport"、"bus"、"train"等关键词
- 娱乐类：包含"entertain"、"movie"、"game"等关键词
- 水电类：包含"utility"、"electric"、"water"等关键词
- 医疗类：包含"health"、"hospital"、"doctor"等关键词
- 教育类：包含"education"、"school"、"university"等关键词

### 食物识别功能

应用集成了图像识别功能，支持用户通过拍照或上传图片识别食物，并自动计算热量和营养成分。目前使用模拟数据，实际应用中需要对接真实的图像识别 API 或 ML 模型。

## 注意事项

1. 首次运行应用时，需要授予相机权限（用于食物识别功能）
2. 数据默认存储在本地 Hive 数据库中，建议定期备份
3. 食物识别功能需要网络连接（如果对接云端 API）
4. 导出功能生成的文件默认保存在应用文档目录中

## 未来规划

1. 接入云端同步功能，实现多设备数据同步
2. 优化食物识别算法，提高识别准确率
3. 添加预算管理功能，支持设置各类别支出预算
4. 实现数据加密存储，提高数据安全性
5. 添加更多数据可视化图表类型
6. 支持导入功能，允许从其他记账软件导入数据

## 许可证

MIT License
