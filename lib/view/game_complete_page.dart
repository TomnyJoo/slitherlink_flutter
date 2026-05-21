import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodel/audio_viewmodel.dart';
import 'home_page.dart';

/// 游戏完成界面
class GameCompletePage extends StatelessWidget {
  static const String _completeSoundPath = 'music/complete_sound.mp3';

  final int time; // 完成时间（秒）
  final int moves; // 操作步数

  const GameCompletePage({super.key, required this.time, required this.moves});

  /// 格式化时间显示
  String _formatTime(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainingSeconds = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remainingSeconds';
  }

  @override
  Widget build(BuildContext context) {
    // 获取音频视图模型并播放完成音效
    final audio = Provider.of<AudioViewModel>(context, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      audio.playSoundEffect(_completeSoundPath);
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('游戏完成'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 庆祝图标
            const Icon(Icons.celebration, size: 80, color: Colors.amber),
            const SizedBox(height: 30),

            // 完成标题
            const Text(
              '恭喜完成游戏！',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),

            // 用时统计
            _buildStatItem(Icons.timer, '用时: ${_formatTime(time)}'),
            const SizedBox(height: 20),

            // 步数统计
            _buildStatItem(Icons.directions_walk, '步数: $moves'),
            const SizedBox(height: 40),

            // 保存成绩按钮
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('成绩已保存')),
                );
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const HomePage()),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                backgroundColor: Colors.green,
              ),
              child: const Text('保存成绩', style: TextStyle(fontSize: 18)),
            ),
            const SizedBox(height: 15),

            // 返回主菜单按钮
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const HomePage()),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                backgroundColor: Colors.blue,
              ),
              child: const Text('返回主菜单', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }

  /// 构建统计项
  Widget _buildStatItem(IconData icon, String text) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 30, color: Colors.blue),
        const SizedBox(width: 10),
        Text(text, style: const TextStyle(fontSize: 22)),
      ],
    );
  }
}