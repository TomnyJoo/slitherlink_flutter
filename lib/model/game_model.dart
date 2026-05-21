import 'vertex_model.dart';
import 'edge_position.dart';
import 'game_cell.dart';

/// 游戏棋盘模型
class GameBoard {
  // region 【属性】
  final int size; // 棋盘尺寸 (N x N)
  final List<List<GameCell>> cells; // 格子集合
  late List<List<Vertex>> vertices; // 顶点集合
  // endregion

  // region 【构造函数】
  GameBoard(this.size)
      : cells = List.generate(size, (i) => List.generate(size, (j) => GameCell())) {
    // 初始化顶点网格 (size+1) x (size+1)
    vertices = List.generate(size + 1, (i) =>
        List.generate(size + 1, (j) => Vertex(i, j)));
  }
  // endregion

  // region 【公共方法】
  /// 获取指定位置的格子
  GameCell getCell(int row, int col) {
    return cells[row][col];
  }

  /// 切换边线状态
  void toggleEdge(int row, int col, EdgePosition position) {
    final cell = cells[row][col];

    switch (position) {
      case EdgePosition.top:
        cell.topEdge = !cell.topEdge;
        if (row > 0) {
          cells[row - 1][col].bottomEdge = cell.topEdge;
        }
        break;
      case EdgePosition.right:
        cell.rightEdge = !cell.rightEdge;
        if (col < size - 1) {
          cells[row][col + 1].leftEdge = cell.rightEdge;
        }
        break;
      case EdgePosition.bottom:
        cell.bottomEdge = !cell.bottomEdge;
        if (row < size - 1) {
          cells[row + 1][col].topEdge = cell.bottomEdge;
        }
        break;
      case EdgePosition.left:
        cell.leftEdge = !cell.leftEdge;
        if (col > 0) {
          cells[row][col - 1].rightEdge = cell.leftEdge;
        }
        break;
    }

    _updateVertexConnections();
  }

  /// 检查游戏是否完成
  bool isCompleted() {
    return _checkCluesMatched() && _isValidLoop();
  }
  // endregion

  // region 【私有方法】
  /// 更新顶点连接关系
  void _updateVertexConnections() {
    // 重置所有顶点连接
    for (int row = 0; row <= size; row++) {
      for (int col = 0; col <= size; col++) {
        vertices[row][col].connectedEdges.clear();
      }
    }

    // 水平边线（连接左右顶点）
    for (int row = 0; row <= size; row++) {
      for (int col = 0; col < size; col++) {
        if (row < size && cells[row][col].topEdge ||
            row > 0 && cells[row-1][col].bottomEdge) {
          vertices[row][col].connectedEdges.add(EdgePosition.right);
          vertices[row][col+1].connectedEdges.add(EdgePosition.left);
        }
      }
    }

    // 垂直边线（连接上下顶点）
    for (int row = 0; row < size; row++) {
      for (int col = 0; col <= size; col++) {
        if (col < size && cells[row][col].leftEdge ||
            col > 0 && cells[row][col-1].rightEdge) {
          vertices[row][col].connectedEdges.add(EdgePosition.bottom);
          vertices[row+1][col].connectedEdges.add(EdgePosition.top);
        }
      }
    }
  }

  /// 检查数字提示是否匹配
  bool _checkCluesMatched() {
    for (int row = 0; row < size; row++) {
      for (int col = 0; col < size; col++) {
        final cell = getCell(row, col);
        int edgeCount = 0;
        if (cell.topEdge) edgeCount++;
        if (cell.rightEdge) edgeCount++;
        if (cell.bottomEdge) edgeCount++;
        if (cell.leftEdge) edgeCount++;
        if (cell.clue != null && edgeCount != cell.clue!) {
          return false;
        }
      }
    }
    return true;
  }

  /// 检查是否形成单一闭合回路
  bool _isValidLoop() {
    int connectedVertices = 0;
    int degreeTwoVertices = 0;

    for (int row = 0; row <= size; row++) {
      for (int col = 0; col <= size; col++) {
        final connections = vertices[row][col].connectedEdges.length;
        if (connections > 0) {
          connectedVertices++;
          if (connections == 2) {
            degreeTwoVertices++;
          } else {
            return false;
          }
        }
      }
    }

    if (connectedVertices < 4 || connectedVertices != degreeTwoVertices) {
      return false;
    }

    return _checkLoopConnectivity();
  }

  bool _checkLoopConnectivity() {
    Vertex? startVertex;
    outerLoop:
    for (int row = 0; row <= size; row++) {
      for (int col = 0; col <= size; col++) {
        if (vertices[row][col].connectedEdges.isNotEmpty) {
          startVertex = vertices[row][col];
          break outerLoop;
        }
      }
    }

    if (startVertex == null) return true;

    final visited = <Vertex>{};
    final queue = <Vertex>[startVertex];
    visited.add(startVertex);

    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);
      for (final edge in current.connectedEdges) {
        Vertex? next;
        switch (edge) {
          case EdgePosition.top:
            if (current.row > 0) {
              next = vertices[current.row - 1][current.col];
            }
            break;
          case EdgePosition.bottom:
            if (current.row < size) {
              next = vertices[current.row + 1][current.col];
            }
            break;
          case EdgePosition.left:
            if (current.col > 0) {
              next = vertices[current.row][current.col - 1];
            }
            break;
          case EdgePosition.right:
            if (current.col < size) {
              next = vertices[current.row][current.col + 1];
            }
            break;
        }
        if (next != null && !visited.contains(next)) {
          visited.add(next);
          queue.add(next);
        }
      }
    }

    for (int row = 0; row <= size; row++) {
      for (int col = 0; col <= size; col++) {
        if (vertices[row][col].connectedEdges.isNotEmpty && !visited.contains(vertices[row][col])) {
          return false;
        }
      }
    }

    return true;
  }
  // endregion
}

/// 游戏棋盘复制扩展
extension GameBoardCopy on GameBoard {
  GameBoard copy() {
    final newBoard = GameBoard(size);
    for (int row = 0; row < size; row++) {
      for (int col = 0; col < size; col++) {
        final originalCell = cells[row][col];
        final newCell = newBoard.cells[row][col];
        newCell.clue = originalCell.clue;
        newCell.topEdge = originalCell.topEdge;
        newCell.rightEdge = originalCell.rightEdge;
        newCell.bottomEdge = originalCell.bottomEdge;
        newCell.leftEdge = originalCell.leftEdge;
      }
    }
    return newBoard;
  }
}