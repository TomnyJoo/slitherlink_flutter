import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodel/audio_viewmodel.dart';
import '../viewmodel/settings_viewmodel.dart';

/// 设置界面
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsViewModel>();
    final audioViewModel = context.read<AudioViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 主题设置
            const Text('主题设置', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SwitchListTile(
              title: const Text('深色模式'),
              value: settings.darkMode,
              onChanged: (value) => settings.toggleDarkMode(value),
            ),
            const SizedBox(height: 30),

            // 声音设置
            const Text('声音设置', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SwitchListTile(
              title: const Text('背景音乐'),
              value: settings.musicEnabled,
              onChanged: (value) {
                // 直接更新设置并同步音频状态
                settings.toggleMusic(value);
                // 立即更新音频状态
                if (value) {audioViewModel.resumeMusic();}
                else {audioViewModel.pauseMusic();}
              },
            ),
            SwitchListTile(
              title: const Text('游戏音效'),
              value: settings.soundEffectsEnabled,
              onChanged: (value) => settings.toggleSoundEffects(value),
            ),
            const SizedBox(height: 30),

            // 游戏设置
            const Text('游戏设置', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SwitchListTile(
              title: const Text('自动保存游戏进度'),
              value: settings.autoSaveEnabled,
              onChanged: (value) => settings.toggleAutoSave(value),
            ),
            const Spacer(),

            // 保存设置按钮
            Center(
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                ),
                child: const Text('保存设置', style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}