
/// 游戏单元格类，表示数回游戏中的一个格子
class GameCell {
  int? clue;          // 格子中的数字提示，可为空
  bool topEdge = false;    // 上边线是否激活
  bool rightEdge = false;   // 右边线是否激活
  bool bottomEdge = false;  // 下边线是否激活
  bool leftEdge = false;    // 左边线是否激活

  GameCell({this.clue});  // 构造函数，可选传入数字提示

  /// 计算激活的边线数量
  int calculateActiveEdges() {
    if (clue != null) {
      int edgeCount = 0;
      if (topEdge) edgeCount++;
      if (rightEdge) edgeCount++;
      if (bottomEdge) edgeCount++;
      if (leftEdge) edgeCount++;
      return edgeCount;
    }
    return 0;
  }
}
