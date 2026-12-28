import 'package:flutter/material.dart';

import '../../../widgets/bar/morph_bar.dart';
import '../../../widgets/bar/bar_shared.dart';

import 'package:get/get.dart';

import 'controller.dart';

class BackPage extends GetView<BackController> {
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
