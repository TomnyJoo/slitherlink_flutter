import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/edge_position.dart';
import '../model/game_model.dart';
import '../viewmodel/audio_viewmodel.dart';
import '../viewmodel/game_viewmodel.dart';
import 'game_complete_page.dart';
import 'home_page.dart';

/// 游戏主界面
class GamePage extends StatefulWidget {
  final bool shouldLoadSavedGame;
  const GamePage({super.key, required this.shouldLoadSavedGame});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late GameViewModel _viewModel;
  final GlobalKey _boardKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    final audioViewModel = context.read<AudioViewModel>();
    final gameViewModel = Provider.of<GameViewModel>(context, listen: false);
    gameViewModel.addListener(_onGameStateChanged);
    
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (audioViewModel.settings.musicEnabled && !audioViewModel.isMusicPlaying) {
        audioViewModel.resumeMusic();
      }
      _viewModel = gameViewModel;
      if (widget.shouldLoadSavedGame) {
        await _viewModel.loadGame();
      } else {
        _viewModel.startNewGame();
      }
    });
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onGameStateChanged);
    super.dispose();
  }

  /// 游戏状态变化回调
  void _onGameStateChanged() {
    if (_viewModel.isCompleted && !_viewModel.isShowingSolution) {
      _viewModel.stopTimer();
      _viewModel.updateStatistics();
      context.read<AudioViewModel>().playSoundEffect('music/complete_sound.mp3');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => GameCompletePage(
            time: _viewModel.elapsedTime,
            moves: _viewModel.moves,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('数回游戏'),
        actions: [
          // 返回主界面按钮
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () {
              Provider.of<GameViewModel>(context, listen: false).saveGame();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
        ],
      ),
      body: Consumer<GameViewModel>(
        builder: (context, viewModel, child) {
          return Column(
            children: [
              // 状态栏
              _buildStatusBar(viewModel),

              // 游戏面板
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: _buildGameBoard(viewModel),
                ),
              ),

              // 命令栏
              _buildCommandBar(viewModel),
            ],
          );
        },
      ),
    );
  }

  /// 构建状态栏
  Widget _buildStatusBar(GameViewModel viewModel) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      color: Theme.of(context).colorScheme.primary.withAlpha(25),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('难度: ${viewModel.difficulty.displayName}'),
          Text('时间: ${_formatTime(viewModel.elapsedTime)}'),
          Text('步数: ${viewModel.moves}'),
        ],
      ),
    );
  }

  /// 构建游戏面板
  Widget _buildGameBoard(GameViewModel viewModel) {
    final board = viewModel.gameBoard;
    final size = board.size;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxSize = min(constraints.maxWidth, constraints.maxHeight);
        return Center(
          child: AspectRatio(
            aspectRatio: 1,
            child: SizedBox(
              key: _boardKey,
              width: maxSize,
              height: maxSize,
              child: Stack(
                children: [
                  // 棋盘绘制
                  SlitherLinkBoardPainter(
                    board: board,
                    cellSize: maxSize / size,
                    onEdgeTapped: (row, col, position) {
                      viewModel.toggleEdge(row, col, position);
                    },
                  ),

                  // 数字提示
                  for (int row = 0; row < size; row++)
                    for (int col = 0; col < size; col++)
                      if (board.getCell(row, col).clue != null)
                      // 修复2：使用Center确保数字居中
                        Positioned(
                          left: col * (maxSize / size),
                          top: row * (maxSize / size),
                          width: maxSize / size,
                          height: maxSize / size,
                          child: Center(
                            child: Text(
                              board.getCell(row, col).clue.toString(),
                              style: TextStyle(
                                fontSize: maxSize / size * 0.3,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[700],
                              ),
                            ),
                          ),
                        ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// 构建命令栏
  Widget _buildCommandBar(GameViewModel viewModel) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      color: Theme.of(context).colorScheme.primary.withAlpha(25),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // 撤销按钮
          IconButton(
            icon: const Icon(Icons.undo, size: 30),
            onPressed: viewModel.canUndo ? viewModel.undo : null,
            tooltip: '撤销',
          ),

          // 重做按钮
          IconButton(
            icon: const Icon(Icons.redo, size: 30),
            onPressed: viewModel.canRedo ? viewModel.redo : null,
            tooltip: '重做',
          ),

          // 重置按钮
          IconButton(
            icon: const Icon(Icons.restart_alt, size: 30),
            onPressed: () => viewModel.reset(),
            tooltip: '重置',
          ),

          // 答案按钮
          IconButton(
            icon: Icon(viewModel.isShowingSolution ? Icons.visibility_off : Icons.lightbulb),
            onPressed: () => viewModel.showSolution(),
            tooltip: viewModel.isShowingSolution ? '隐藏答案' : '显示答案',
          ),

          // 新游戏按钮
          IconButton(
            icon: const Icon(Icons.add, size: 30),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const HomePage()),
              );
            },
            tooltip: '新游戏',
          ),
        ],
      ),
    );
  }

  /// 格式化时间显示
  String _formatTime(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainingSeconds = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remainingSeconds';
  }
}

/// 数回游戏棋盘绘制器
class SlitherLinkBoardPainter extends StatelessWidget {
  final GameBoard board;
  final double cellSize;
  final Function(int, int, EdgePosition) onEdgeTapped;

  const SlitherLinkBoardPainter({
    super.key,
    required this.board,
    required this.cellSize,
    required this.onEdgeTapped,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(board.size * cellSize, board.size * cellSize),
      painter: _BoardPainter(
        board: board,
        cellSize: cellSize,
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTapUp: (details) {
          final renderBox = context.findRenderObject() as RenderBox;
          final localPosition = renderBox.globalToLocal(details.globalPosition);
          final gridSize = board.size;

          // 限制行列索引在有效范围内
          int row = (localPosition.dy / cellSize).floor();
          int col = (localPosition.dx / cellSize).floor();
          row = row.clamp(0, gridSize - 1);
          col = col.clamp(0, gridSize - 1);

          final relativeY = localPosition.dy - row * cellSize;
          final relativeX = localPosition.dx - col * cellSize;
          // 边线点击区域判断
          const edgeThreshold = 0.25; // 25%的边界判定区域

          // 优先处理边界情况
          if (row == 0 && relativeY < cellSize * edgeThreshold) {
            onEdgeTapped(row, col, EdgePosition.top);
          }
          else if (row == gridSize - 1 && relativeY > cellSize * (1 - edgeThreshold)) {
            onEdgeTapped(row, col, EdgePosition.bottom);
          }
          else if (col == 0 && relativeX < cellSize * edgeThreshold) {
            onEdgeTapped(row, col, EdgePosition.left);
          }
          else if (col == gridSize - 1 && relativeX > cellSize * (1 - edgeThreshold)) {
            onEdgeTapped(row, col, EdgePosition.right);
          }
          // 处理普通单元格边线
          else if (relativeY < cellSize * edgeThreshold) {
            onEdgeTapped(row, col, EdgePosition.top);
          }
          else if (relativeY > cellSize * (1 - edgeThreshold)) {
            onEdgeTapped(row, col, EdgePosition.bottom);
          }
          else if (relativeX < cellSize * edgeThreshold) {
            onEdgeTapped(row, col, EdgePosition.left);
          }
          else if (relativeX > cellSize * (1 - edgeThreshold)) {
            onEdgeTapped(row, col, EdgePosition.right);
          }
        },
      ),
    );
  }
}

/// 棋盘绘制实现
class _BoardPainter extends CustomPainter {
  static const double _gridLineWidth = 1.0;
  static const double _activeLineWidth = 4.0;
  static const double _borderLineWidth = 2.0;

  final GameBoard board;
  final double cellSize;

  _BoardPainter({
    required this.board,
    required this.cellSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey[300]!
      ..strokeWidth = _gridLineWidth
      ..style = PaintingStyle.stroke;

    final activePaint = Paint()
      ..color = Colors.blue
      ..strokeWidth = _activeLineWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final borderPaint = Paint()
      ..color = Colors.grey[300]!
      ..strokeWidth = _borderLineWidth
      ..style = PaintingStyle.stroke;

    final gridSize = board.size;
    final boardSize = gridSize * cellSize;

    // 绘制背景网格
    for (int i = 0; i <= gridSize; i++) {
      // 水平线
      canvas.drawLine(Offset(0, i * cellSize), Offset(boardSize, i * cellSize), paint,);

      // 垂直线
      canvas.drawLine(Offset(i * cellSize, 0), Offset(i * cellSize, boardSize), paint,);
    }

    // 绘制外层边界
    canvas.drawRect(Rect.fromLTWH(0, 0, boardSize, boardSize), borderPaint,);

    // 绘制激活的边线
    for (int row = 0; row < gridSize; row++) {
      for (int col = 0; col < gridSize; col++) {
        final cell = board.getCell(row, col);

        // 上边
        if (cell.topEdge) {
          // 确保最上边线完整绘制
          canvas.drawLine(Offset(col * cellSize, row * cellSize), Offset((col + 1) * cellSize, row * cellSize), activePaint,);
        }

        // 右边
        if (cell.rightEdge) {
          // 确保最右边线完整绘制
          canvas.drawLine(Offset((col + 1) * cellSize, row * cellSize), Offset((col + 1) * cellSize, (row + 1) * cellSize), activePaint,);
        }

        // 下边
        if (cell.bottomEdge) {
          // 确保最下边线完整绘制
          canvas.drawLine(Offset(col * cellSize, (row + 1) * cellSize), Offset((col + 1) * cellSize, (row + 1) * cellSize), activePaint,);
        }

        // 左边
        if (cell.leftEdge) {
          // 确保最左边线完整绘制
          canvas.drawLine(Offset(col * cellSize, row * cellSize), Offset(col * cellSize, (row + 1) * cellSize), activePaint,);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}