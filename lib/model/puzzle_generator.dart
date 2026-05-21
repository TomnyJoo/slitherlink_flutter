import 'dart:math';
import 'vertex_model.dart';
import 'difficulty.dart';
import 'direction.dart';
import 'game_model.dart';

/// 高效数回游戏生成器
class PuzzleGenerator {
  static const int _edgePadding = 2;
  static const double _minLoopCoverage = 0.5;
  static const int _maxLoopAttempts = 100;
  
  /// 生成谜题并返回答案板和游戏
  List<GameBoard> generatePuzzle(Difficulty difficulty) {
    final size = difficulty.size;

    try {
      // 生成闭合回路
      final loop = generateClosedLoop(size);
      // 转换为游戏面板（保留所有线索）
      final board = convertLoopToBoard(loop, size);
      // 移除部分线索（根据难度）
      final gameBoard = _removeClues(board.copy(), difficulty); // 游戏板移除部分线索
      final answerBoard = gameBoard.copy(); // 保存答案板

      // 重置游戏板的边线状态
      _resetEdges(gameBoard);

      return [answerBoard, gameBoard];
    } catch (e) {
      if (e is RangeError || e is StateError) {
        throw Exception('生成的回路无效: $e');
      } else if (e is ConcurrentModificationError) {
        throw Exception('并发冲突，请重试: $e');
      } else {
        throw Exception('生成失败: $e');
      }
    }
  }

  /// 生成闭合回路的函数
  List<Vertex> generateClosedLoop(int gridSize) {
    final pointSize = gridSize + 1; // 顶点网格尺寸
    final rnd = Random();

    // 方向偏好矩阵：directionPrefs[x][y][方向索引]
    final directionPrefs = List.generate(
      pointSize,
          (_) =>
          List.generate(
            pointSize,
                (_) => List.filled(4, 0), // 4个方向的初始偏好值为0
          ),
    );

    for (var attempt = 1; attempt <= _maxLoopAttempts; attempt++) {
      // 访问标记矩阵，记录顶点是否已访问
      final visited = List.generate(
          pointSize,
              (_) => List.filled(pointSize, false)
      );

      // 当前路径
      final path = <Vertex>[];

      // 索引映射：记录每个顶点在路径中的位置
      final indexMap = List.generate(
          pointSize,
              (_) => List.filled(pointSize, -1)
      );

      // 随机起点（避开边缘）
      final start = Vertex(
        rnd.nextInt(pointSize - _edgePadding * 2) + _edgePadding,
        rnd.nextInt(pointSize - _edgePadding * 2) + _edgePadding,
      );

      path.add(start);
      indexMap[start.row][start.col] = 0; // 起点索引为0
      visited[start.row][start.col] = true;
      var current = start;
      Direction? lastDir; // 上次移动方向

      // 最大步数限制，防止无限循环
      final maxSteps = 8 * gridSize * gridSize;

      // 路径探索循环
      for (var step = 1; step <= maxSteps; step++) {
        // 获取所有可能方向（排除回退方向）
        final directions = Direction.values
            .where((dir) {
          // 计算下一个位置
          final next = Vertex(current.row + dir.dx, current.col + dir.dy);

          // 检查位置有效性：在网格内且不是回退方向
          return next.row >= 0 &&
              next.row < pointSize &&
              next.col >= 0 &&
              next.col < pointSize &&
              (lastDir == null || dir != lastDir.opposite());
        })
            .map((dir) {
          // 计算方向权重 = 探索次数 + 随机值
          final exploreCount = directionPrefs[current.row][current.col][dir
              .index];
          final weight = exploreCount + rnd.nextDouble(); // 添加随机权重避免固定模式
          return MapEntry(dir, weight);
        })
            .toList()
          ..sort((a, b) => a.value.compareTo(b.value)); // 按权重升序排序（优先探索少的）

        // 无可用方向则中断
        if (directions.isEmpty) break;

        var moved = false; // 是否成功移动标记

        // 尝试所有可能方向
        for (final entry in directions) {
          final dir = entry.key;
          final next = Vertex(current.row + dir.dx, current.col + dir.dy);

          // 增加当前方向的探索计数
          directionPrefs[current.row][current.col][dir.index]++;

          // 如果是未访问点，添加到路径
          if (!visited[next.row][next.col]) {
            path.add(next);
            indexMap[next.row][next.col] = path.length - 1;
            visited[next.row][next.col] = true;
            current = next;
            lastDir = dir;
            moved = true;
            break; // 移动到新点后中断方向尝试
          }
          // 检测环路闭合（遇到已访问点且不是前一点）
          else if (indexMap[next.row][next.col] >= 0 &&
              (path.length < 2 || next != path[path.length - 2])) {
            final idx = indexMap[next.row][next.col];
            final loopSize = path.length - idx;

            if (loopSize >= 4 && loopSize >= (gridSize * gridSize * _minLoopCoverage).round()) {
              return path.sublist(idx); // 返回闭合环路
            }
          }
        }

        // 回溯机制：当前点无路可走
        if (!moved) {
          // 路径只剩起点则中断
          if (path.length <= 1) break;

          // 移除当前点并标记为未访问
          visited[current.row][current.col] = false;
          indexMap[current.row][current.col] = -1;
          path.removeLast();
          current = path.last;

          // 根据倒数第二个点计算方向
          if (path.length >= 2) {
            final prev = path[path.length - 2];
            if (prev.row < current.row) {
              lastDir = Direction.right;
            } else if (prev.row > current.row) {
              lastDir = Direction.left;
            } else if (prev.col < current.col) {
              lastDir = Direction.down;
            } else {
              lastDir = Direction.up;
            }
          } else {
            lastDir = null;
          }
        }
      }
    }

    // 100次尝试失败抛出异常
    throw Exception("尝试100次生成闭合回路失败");
  }

  /// 将顶点回路转换为游戏板边线
  GameBoard convertLoopToBoard(List<Vertex> loop, int gridSize) {
    final board = GameBoard(gridSize);

    // 遍历回路中的所有边
    for (int i = 0; i < loop.length; i++) {
      final p1 = loop[i];
      final p2 = loop[(i + 1) % loop.length]; // 下一个点（循环连接）

      // 水平边 (相同x坐标)
      if (p1.row == p2.row) {
        final yMin = p1.col < p2.col ? p1.col : p2.col; // 取较小y值
        final x = p1.row;

        // 设置上方单元格的下边（如果存在）
        if (x > 0) {
          board.cells[x - 1][yMin].bottomEdge = true;
        }

        // 设置下方单元格的上边（如果存在）
        if (x < gridSize) {
          board.cells[x][yMin].topEdge = true;
        }
      }
      // 垂直边 (相同y坐标)
      else if (p1.col == p2.col) {
        final xMin = p1.row < p2.row ? p1.row : p2.row; // 取较小x值
        final y = p1.col;

        // 设置左侧单元格的右边（如果存在）
        if (y > 0) {
          board.cells[xMin][y - 1].rightEdge = true;
        }

        // 设置右侧单元格的左边（如果存在）
        if (y < gridSize) {
          board.cells[xMin][y].leftEdge = true;
        }
      }
    }

    // 遍历面板所有单元格，计算线索数量
    for (int row = 0; row < gridSize; row++) {
      for (int col = 0; col < gridSize; col++) {
        final cell = board.getCell(row, col);
        int edgeCount = 0;
        if (cell.topEdge) edgeCount++;
        if (cell.rightEdge) edgeCount++;
        if (cell.bottomEdge) edgeCount++;
        if (cell.leftEdge) edgeCount++;
        cell.clue = edgeCount;
      }
    }

    return board;
  }

  /// 根据难度移除线索（保留部分线索）
  GameBoard  _removeClues(GameBoard board, Difficulty difficulty) {
    final size = board.size;
    final retentionRate = difficulty.retentionRate;
    final random = Random();
    final List<(int, int)> allClues = [];

    // 收集所有线索位置，非零线索添加3次以增加选中概率
    for (int row = 0; row < size; row++) {
      for (int col = 0; col < size; col++) {
        final clue = board.cells[row][col].clue;
        if (clue != null) {
          // 非零线索添加3次，零线索添加1次
          final count = clue > 0 ? 3 : 1;
          for (int i = 0; i < count; i++) {
            allClues.add((row, col));
          }
        }
      }
    }

    // 打乱列表（保持随机性）
    allClues.shuffle(random);

    // 计算需要保留的线索总数
    int cluesToKeep = (size * size * retentionRate).round().clamp(1, size * size);

    // 保留前N个唯一的位置（使用Set去重）
    final preserved = allClues
        .take(cluesToKeep * 3) // 多取一些防止去重后数量不足
        .toSet()
        .take(cluesToKeep)
        .toList();

    // 移除非保留位置线索
    for (int row = 0; row < size; row++) {
      for (int col = 0; col < size; col++) {
        if (!preserved.contains((row, col))) {
          board.getCell(row, col).clue = null;
        }
      }
    }

    return board;
  }

  /// 重置边线状态
  GameBoard  _resetEdges(GameBoard board) {
    final size = board.size;

    for (int y = 0; y < size; y++) {
      for (int x = 0; x < size; x++) {
        final cell = board.getCell(y, x);
        cell.topEdge = false;
        cell.rightEdge = false;
        cell.bottomEdge = false;
        cell.leftEdge = false;
      }
    }

    return board;
  }
}