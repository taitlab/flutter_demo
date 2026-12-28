import 'package:flutter/material.dart';

import '../../../widgets/bar/morph_bar.dart';
import '../../../widgets/bar/bar_shared.dart';

import 'package:get/get.dart';

import 'controller.dart';

class ToolbarPage extends GetView<ToolbarController> {
  const ToolbarPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const BarPageShell(
      mode: BarMode.toolbar,
      title: 'toolbar',
      subtitle: '默认工具栏形态',
      children: [
        BarCard(
          title: 'BarMode.toolbar',
          text: '进入页面时全局底部栏 go(BarMode.toolbar)。',
        ),
      ],
    );
  }
}
