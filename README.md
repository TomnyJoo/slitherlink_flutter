# Slitherlink Game

一款基于 Flutter 开发的数回（Slitherlink）益智游戏。

## 游戏简介

数回（Slitherlink）是一款经典的逻辑益智游戏，玩家需要在网格点之间画线，形成一个单一的闭合回路。每个数字表示其周围四条边中被使用的数量。

## 功能特点

- 🎮 **多种难度级别** - 支持简单、中等、困难三种难度
- 🎵 **音效支持** - 游戏音效增强体验
- 💾 **进度保存** - 自动保存游戏进度
- 📱 **跨平台** - 支持 Android、iOS、Web、Windows、macOS、Linux
- 🎨 **精美界面** - 现代化的 UI 设计

## 技术栈

- **框架**: Flutter 3.x
- **语言**: Dart
- **状态管理**: ViewModel 模式
- **本地存储**: Shared Preferences
- **音频**: AudioPlayers

## 快速开始

### 环境要求

- Flutter SDK 3.0+
- Dart SDK 3.0+

### 安装步骤

```bash
# 克隆仓库
git clone https://github.com/TomnyJoo/slitherlink_flutter.git
cd slitherlink_flutter

# 安装依赖
flutter pub get

# 运行项目
flutter run
```

### 构建命令

```bash
# Android
flutter build apk

# iOS
flutter build ios

# Web
flutter build web

# Windows
flutter build windows

# macOS
flutter build macos

# Linux
flutter build linux
```

## 游戏规则

1. 在网格的点之间画线
2. 每个数字表示其周围需要画的线条数量（0-3）
3. 最终形成一个单一的闭合回路
4. 不允许有分支或孤立的线段

## 项目结构

```
slitherlink_flutter/
├── lib/
│   ├── model/          # 数据模型
│   │   ├── difficulty.dart
│   │   ├── direction.dart
│   │   ├── edge_position.dart
│   │   ├── game_cell.dart
│   │   ├── game_model.dart
│   │   ├── puzzle_generator.dart
│   │   └── vertex_model.dart
│   ├── view/           # 视图层
│   │   ├── game_complete_page.dart
│   │   ├── game_page.dart
│   │   ├── home_page.dart
│   │   ├── rules_page.dart
│   │   └── settings_page.dart
│   ├── viewmodel/      # 视图模型
│   │   ├── audio_viewmodel.dart
│   │   ├── game_viewmodel.dart
│   │   └── settings_viewmodel.dart
│   ├── services/       # 服务层
│   │   └── storage_service.dart
│   ├── app_theme.dart  # 主题配置
│   └── main.dart       # 入口文件
├── assets/             # 资源文件
│   ├── icon/
│   ├── images/
│   └── music/
├── android/            # Android 配置
├── ios/                # iOS 配置
├── web/                # Web 配置
├── windows/            # Windows 配置
├── linux/              # Linux 配置
├── macos/              # macOS 配置
└── pubspec.yaml        # 项目依赖
```

## 贡献

欢迎提交 Issue 和 Pull Request！

## 许可证

MIT License

## 联系方式

如有问题或建议，请通过 GitHub Issues 联系。
