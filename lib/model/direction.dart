
/// 方向枚举，用于描述移动或边线方向
enum Direction {
  /// 上方向，x轴不变，y轴减1
  up(0, -1),
  /// 右方向，x轴加1，y轴不变
  right(1, 0),
  /// 下方向，x轴不变，y轴加1
  down(0, 1),
  /// 左方向，x轴减1，y轴不变
  left(-1, 0);

  /// x轴方向变化量
  final int dx;
  /// y轴方向变化量
  final int dy;

  /// 构造函数，初始化方向变化量
  const Direction(this.dx, this.dy);

  /// 获取当前方向的相反方向
  Direction opposite() {
    switch (this) {
      case Direction.up:
        return Direction.down;
      case Direction.right:
        return Direction.left;
      case Direction.down:
        return Direction.up;
      case Direction.left:
        return Direction.right;
    }
  }
}