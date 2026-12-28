import 'package:flutter/material.dart';

import '../../../widgets/bar/morph_bar.dart';
import '../../../widgets/bar/bar_shared.dart';

import 'package:get/get.dart';

import 'controller.dart';

class SliderPage extends GetView<SliderController> {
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
