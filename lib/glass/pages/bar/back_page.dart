import 'package:flutter/material.dart';

import '../../widgets/morph_bar.dart';
import 'bar_shared.dart';

class BackPage extends StatelessWidget {
  const BackPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const BarPageShell(
      mode: BarMode.back,
      title: 'back',
      subtitle: '返回形态，底部栏出返回键',
      children: [
        BarCard(title: 'BarMode.back', text: '进入页面时全局底部栏 go(BarMode.back)。'),
      ],
    );
  }
}
