import 'package:flutter/material.dart';

import 'morph_bar.dart';
import 'bar_shared.dart';

class SliderPage extends StatelessWidget {
  const SliderPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const BarPageShell(
      mode: BarMode.slider,
      title: 'slider',
      subtitle: '滑动确认形态',
      children: [
        BarCard(
          title: 'BarMode.slider',
          text: '进入页面时全局底部栏 go(BarMode.slider)。',
        ),
      ],
    );
  }
}
