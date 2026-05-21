import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:slitherlink/app_theme.dart';
import 'package:slitherlink/view/home_page.dart';
import 'package:slitherlink/viewmodel/audio_viewmodel.dart';
import 'package:slitherlink/viewmodel/game_viewmodel.dart';
import 'package:slitherlink/viewmodel/settings_viewmodel.dart';

/// 应用入口
void main() async {
  // 确保Flutter绑定初始化（异步操作需要）
  WidgetsFlutterBinding.ensureInitialized();

  // 手动创建并等待SettingsViewModel初始化完成
  final settingsViewModel = SettingsViewModel();
  await settingsViewModel.loadSettings(); // 等待异步加载完成

  runApp(
    MultiProvider(
      providers: [
        /// 优先创建设置模型，强制立即初始化，因为游戏模型依赖于设置模型
        ChangeNotifierProvider.value(value: settingsViewModel),
        /// 提供AudioViewModel（依赖已初始化的settings）
        ChangeNotifierProxyProvider<SettingsViewModel, AudioViewModel>(
          create: (context) => AudioViewModel(settings: context.read<SettingsViewModel>()),
          update: (context, settings, audio) {
            audio?.updateSettings(settings);
            return audio ?? AudioViewModel(settings: settings);
          },
        ),
        /// GameViewModel（依赖已初始化的settings和audio）
        ChangeNotifierProxyProvider2<SettingsViewModel, AudioViewModel, GameViewModel>(
          create: (context) => GameViewModel(
            audioViewModel: context.read<AudioViewModel>(),
            settings: context.read<SettingsViewModel>(),
          ),
          update: (context, settings, audio, game) {
            game?.updateSettings(settings);
            return game ?? GameViewModel(
              audioViewModel: audio,
              settings: settings,
            );
          },
        ),
      ],
      child: const SlitherLinkApp(),
    ),
  );
}

class SlitherLinkApp extends StatelessWidget {
  const SlitherLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsViewModel>(context);

    return MaterialApp(
      title: '数回游戏',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}