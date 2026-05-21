import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:slitherlink/view/rules_page.dart';
import 'package:slitherlink/view/settings_page.dart';
import '../model/difficulty.dart';
import '../viewmodel/audio_viewmodel.dart';
import '../viewmodel/game_viewmodel.dart';
import '../viewmodel/settings_viewmodel.dart';
import 'game_page.dart';

/// 应用主界面
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  late final AnimationController _staggerController;
  bool _hasSavedGame = false;

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkSavedGame();
      final settings = context.read<SettingsViewModel>();
      final audioViewModel = context.read<AudioViewModel>();
      if (settings.musicEnabled && !audioViewModel.isMusicPlaying) {
        audioViewModel.resumeMusic();
      }
    });
  }

  Future<void> _checkSavedGame() async {
    if (!mounted) return;
    try {
      final game = context.read<GameViewModel>();
      final hasSave = await game.checkSavedGame();
      if (mounted) {
        setState(() => _hasSavedGame = hasSave);
      }
    } catch (e) {
      debugPrint('检查保存游戏失败: $e');
      if (mounted) {
        setState(() => _hasSavedGame = false);
      }
    }
  }

  @override
  void dispose() {
    _staggerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDarkMode
                ? [const Color(0xFF0F172A), const Color(0xFF1E1B4B)]
                : [const Color(0xFFEEF2FF), const Color(0xFFE0E7FF)],
          ),
        ),
        child: Stack(
          children: [
            _buildMainContent(context, isDarkMode),
            _buildTopBar(context, isDarkMode),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, bool isDarkMode) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const Spacer(),
              _buildTopIconButton(
                icon: Icons.help_outline_rounded,
                onTap: () => _showRulesDialog(context),
                isDarkMode: isDarkMode,
              ),
              const SizedBox(width: 8),
              _buildTopIconButton(
                icon: Icons.bar_chart_rounded,
                onTap: () => _showStatisticsDialog(context),
                isDarkMode: isDarkMode,
              ),
              const SizedBox(width: 8),
              _buildTopIconButton(
                icon: Icons.settings_rounded,
                onTap: () => _showSettingDialog(context),
                isDarkMode: isDarkMode,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopIconButton({
    required IconData icon,
    required VoidCallback onTap,
    required bool isDarkMode,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isDarkMode
              ? Colors.white.withAlpha(12)
              : Colors.white.withAlpha(60),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDarkMode
                ? Colors.white.withAlpha(16)
                : Colors.white.withAlpha(80),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Icon(
              icon,
              size: 20,
              color: isDarkMode
                  ? Colors.white.withAlpha(200)
                  : const Color(0xFF3730A3),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainContent(BuildContext context, bool isDarkMode) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 52),
            _buildHeader(isDarkMode),
            const SizedBox(height: 32),
            Expanded(
              child: _buildDifficultySection(context, isDarkMode),
            ),
            if (_hasSavedGame) ...[
              const SizedBox(height: 16),
              _buildLoadGameCard(context, isDarkMode),
            ],
            const SizedBox(height: 16),
            _buildFooter(isDarkMode),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDarkMode) {
    return Column(
      children: [
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFF6366F1), Color(0xFFA855F7)],
          ).createShader(bounds),
          child: Text(
            '数回游戏',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
              color: isDarkMode ? Colors.white : const Color(0xFF312E81),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDifficultySection(BuildContext context, bool isDarkMode) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final screenHeight = constraints.maxHeight;

        int crossAxisCount;
        if (screenWidth < 400) {
          crossAxisCount = 1;
        } else if (screenWidth < 600) {
          crossAxisCount = 2;
        } else {
          crossAxisCount = 2;
        }

        final rows = (Difficulty.values.length / crossAxisCount).ceil();
        final spacing = screenHeight < 400 ? 8.0 : (screenHeight < 600 ? 10.0 : 12.0);
        final totalSpacingV = spacing * (rows - 1);
        final cardHeight = (screenHeight - totalSpacingV) / rows;
        final cardWidth = (screenWidth - spacing * (crossAxisCount - 1)) / crossAxisCount;
        final childAspectRatio = cardWidth / cardHeight.clamp(40.0, 200.0);

        return GridView.count(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: spacing,
          crossAxisSpacing: spacing,
          childAspectRatio: childAspectRatio,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: Difficulty.values.asMap().entries.map((entry) {
            final index = entry.key;
            final difficulty = entry.value;
            return _buildDifficultyCard(context, difficulty, index, isDarkMode);
          }).toList(),
        );
      },
    );
  }

  Widget _buildDifficultyCard(
    BuildContext context,
    Difficulty difficulty,
    int index,
    bool isDarkMode,
  ) {
    final colors = _getDifficultyGradient(difficulty);

    return AnimatedBuilder(
      animation: _staggerController,
      builder: (context, _) {
        final delay = index * 0.1;
        final progress = ((_staggerController.value - delay).clamp(0.0, 1.0));
        final curve = Curves.easeOut.transform(progress);

        return Opacity(
          opacity: curve,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - curve)),
            child: Transform.scale(
              scale: 0.95 + 0.05 * curve,
              child: _buildCardContent(context, difficulty, colors),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCardContent(
    BuildContext context,
    Difficulty difficulty,
    (Color, Color) colors,
  ) {
    return GestureDetector(
      onTap: () => _startGame(context, difficulty),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [colors.$1, colors.$2],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: colors.$1.withAlpha(40),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                difficulty.displayName,
                style: const TextStyle(
                  fontSize: 20,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${difficulty.size}×${difficulty.size}',
                style: const TextStyle(
                  fontSize: 15,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  (Color, Color) _getDifficultyGradient(Difficulty difficulty) {
    switch (difficulty) {
      case Difficulty.easy:
        return (const Color(0xFF22C55E), const Color(0xFF4ADE80));
      case Difficulty.medium:
        return (const Color(0xFF3B82F6), const Color(0xFF60A5FA));
      case Difficulty.hard:
        return (const Color(0xFFF97316), const Color(0xFFFB923C));
      case Difficulty.expert:
        return (const Color(0xFFEF4444), const Color(0xFFF87171));
    }
  }

  Widget _buildLoadGameCard(BuildContext context, bool isDarkMode) {
    return AnimatedBuilder(
      animation: _staggerController,
      builder: (context, _) {
        final delay = Difficulty.values.length * 0.1;
        final progress = ((_staggerController.value - delay).clamp(0.0, 1.0));
        final curve = Curves.easeOut.transform(progress);

        return Opacity(
          opacity: curve,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - curve)),
            child: Transform.scale(
              scale: 0.95 + 0.05 * curve,
              child: GestureDetector(
                onTap: () => _loadGame(context),
                child: Container(
                  decoration: BoxDecoration(
                    color: isDarkMode ? Colors.white.withAlpha(8) : Colors.white.withAlpha(70),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDarkMode ? Colors.white.withAlpha(10) : Colors.white.withAlpha(120),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(isDarkMode ? 20 : 8),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.play_circle_outline_rounded, size: 24, color: const Color(0xFF6366F1)),
                            const SizedBox(width: 12),
                            Text(
                              '加载游戏',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w500,
                                color: isDarkMode ? Colors.white : const Color(0xFF1E1B4B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFooter(bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        '版本 1.0.0',
        style: TextStyle(
          fontSize: 11,
          color: isDarkMode ? Colors.white.withAlpha(50) : const Color(0xFF94A3B8),
        ),
      ),
    );
  }

  void _startGame(BuildContext context, Difficulty difficulty) {
    final game = Provider.of<GameViewModel>(context, listen: false);
    game.setDifficulty(difficulty);
    game.startNewGame();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => GamePage(shouldLoadSavedGame: false)),
    );
  }

  void _loadGame(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => GamePage(shouldLoadSavedGame: true)),
    );
  }

  void _showSettingDialog(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SettingsPage()),
    );
  }

  void _showRulesDialog(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RulesPage()),
    );
  }

  void _showStatisticsDialog(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return FutureBuilder<Map<String, int>>(
          future: context.read<GameViewModel>().loadStatistics(),
          builder: (context, snapshot) {
            final stats = snapshot.data ?? {};
            return AlertDialog(
              backgroundColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text(
                '游戏统计',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : const Color(0xFF1E1B4B),
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildStatItem('简单', stats['简单']?.toString() ?? '0', Colors.green, isDarkMode),
                  _buildStatItem('中等', stats['中等']?.toString() ?? '0', Colors.blue, isDarkMode),
                  _buildStatItem('困难', stats['困难']?.toString() ?? '0', Colors.orange, isDarkMode),
                  _buildStatItem('专家', stats['专家']?.toString() ?? '0', Colors.red, isDarkMode),
                ],
              ),
              actions: [
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('关闭'),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildStatItem(String label, String value, Color color, bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: isDarkMode ? Colors.white : const Color(0xFF1E1B4B),
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : const Color(0xFF1E1B4B),
            ),
          ),
        ],
      ),
    );
  }
}