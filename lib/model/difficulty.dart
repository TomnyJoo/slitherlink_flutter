/// 游戏难度枚举，包含显示名称、棋盘尺寸和保留率
enum Difficulty {
  easy('简单', 5, 0.8),
  medium('中等', 7, 0.6),
  hard('困难', 10, 0.4),
  expert('专家', 12, 0.2);

  final String displayName; // 显示名称
  final int size; // 棋盘尺寸
  final double retentionRate; // 保留率（用于谜题生成）

  const Difficulty(this.displayName, this.size, this.retentionRate);

  /// 根据显示名称获取难度枚举
  static Difficulty? fromDisplayName(String name) {
    for (var value in values) {if (value.displayName == name) return value;}
    return null;
  }
}