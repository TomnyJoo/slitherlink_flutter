import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 设置视图模型，负责管理应用设置
class SettingsViewModel extends ChangeNotifier {
  // region 【私有属性】
  bool _darkMode = false;
  bool _musicEnabled = false;
  bool _soundEffectsEnabled = true;
  bool _autoSaveEnabled = true;
  final bool _systemIsDark;
  // endregion

  // region 【用于保存游戏的键名】
  static const String _darkModeKey = 'slitherlink_dark_mode';
  static const String _musicKey = 'slitherlink_music';
  static const String _soundEffectsKey = 'slitherlink_sound_effects';
  static const String _autoSaveKey = 'slitherlink_auto_save';
  static const String _statsKey = 'slitherlink_game_stats';
  // endregion

  // region 【公共访问器】
  bool get darkMode => _darkMode;
  bool get musicEnabled => _musicEnabled;
  bool get soundEffectsEnabled => _soundEffectsEnabled;
  bool get autoSaveEnabled => _autoSaveEnabled;
  String get statsKey => _statsKey;
  // endregion

  // region 【构造函数】
  SettingsViewModel() : _systemIsDark = WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark;
  // endregion

  // region 【设置切换方法】
  /// 加载本地设置
  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _darkMode = prefs.getBool(_darkModeKey) ?? _systemIsDark;
    _musicEnabled = prefs.getBool(_musicKey) ?? true;
    _soundEffectsEnabled = prefs.getBool(_soundEffectsKey) ?? true;
    _autoSaveEnabled = prefs.getBool(_autoSaveKey) ?? true;
    notifyListeners();
  }

  /// 切换深色模式
  void toggleDarkMode(bool value) async {
    _darkMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, value); // 持久化
    notifyListeners();
  }

  /// 切换背景音乐
  void toggleMusic(bool value) async {
    _musicEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_musicKey, value);
    notifyListeners();
  }

  /// 切换游戏音效
  void toggleSoundEffects(bool value) async {
    _soundEffectsEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundEffectsKey, value);
    notifyListeners();
  }

  /// 切换自动保存
  void toggleAutoSave(bool value) async {
    _autoSaveEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoSaveKey, value);
    notifyListeners();
  }

  /// 统一更新设置
  void updateSettings({
    bool? darkMode,
    bool? musicEnabled,
    bool? soundEffectsEnabled,
    bool? autoSaveEnabled,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (darkMode != null) {
      _darkMode = darkMode;
      await prefs.setBool(_darkModeKey, darkMode);
    }
    if (musicEnabled != null) {
      _musicEnabled = musicEnabled;
      await prefs.setBool(_musicKey, musicEnabled);
    }
    if (soundEffectsEnabled != null) {
      _soundEffectsEnabled = soundEffectsEnabled;
      await prefs.setBool(_soundEffectsKey, soundEffectsEnabled);
    }
    if (autoSaveEnabled != null) {
      _autoSaveEnabled = autoSaveEnabled;
      await prefs.setBool(_autoSaveKey, autoSaveEnabled);
    }
    notifyListeners();
  }
  // endregion
}