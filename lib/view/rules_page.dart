import 'package:flutter/material.dart';

/// 游戏规则说明界面
class RulesPage extends StatelessWidget {
  const RulesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('游戏规则'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题
            const Text(
              '数回游戏规则说明',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // 规则说明
            _buildRuleItem('1. 游戏目标', '形成一个单一的闭合回路，不交叉也不分叉。'),
            _buildRuleItem('2. 数字提示', '格子中的数字表示该格子四条边中被使用的边数。'),
            _buildRuleItem('3. 连线规则', '所有线必须形成一条闭合的环线，且不能有分支或交叉。'),
            _buildRuleItem('4. 边线状态', '每条边可以是激活（蓝色）或未激活（灰色）状态。'),
            _buildRuleItem('5. 操作方式', '点击边线可切换其激活状态。'),
            const SizedBox(height: 30),

            // 操作说明
            const Text(
              '操作说明',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            _buildInstruction(Icons.undo, '撤销: 撤销上一步操作'),
            _buildInstruction(Icons.redo, '重做: 恢复被撤销的操作'),
            _buildInstruction(Icons.restart_alt, '重置: 重置当前游戏'),
            _buildInstruction(Icons.lightbulb, '答案: 显示完整解决方案'),
            _buildInstruction(Icons.add, '新游戏: 开始一局新游戏'),
            const SizedBox(height: 20),

            // 返回按钮
            Center(
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('返回主菜单'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 构建规则项
  Widget _buildRuleItem(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(content, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }

  /// 构建操作说明
  Widget _buildInstruction(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue),
          const SizedBox(width: 10),
          Text(text, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}