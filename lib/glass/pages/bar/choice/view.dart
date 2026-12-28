import 'package:flutter/material.dart';

import '../../../widgets/bar/morph_bar.dart';
import '../../../widgets/bar/bar_shared.dart';

import 'package:get/get.dart';

import 'controller.dart';

class ChoicePage extends GetView<ChoiceController> {
  const ChoicePage({super.key});
  @override
  Widget build(BuildContext context) {
    return const BarPageShell(
      mode: BarMode.choice,
      title: 'choice',
      subtitle: '双按钮选择形态',
      children: [
        BarCard(
          title: 'BarMode.choice',
          text: '进入页面时全局底部栏 go(BarMode.choice)。',
        ),
      ],
    );
  }
}
