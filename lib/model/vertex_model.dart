import 'edge_position.dart';

/// 棋盘顶点模型，表示棋盘上的交点
class Vertex {
  final int row; // 行坐标
  final int col; // 列坐标
  bool visited = false; // 是否已访问（用于回路验证）
  List<EdgePosition> connectedEdges = []; // 连接的边

  Vertex(this.row, this.col);
}