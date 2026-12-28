import 'package:flutter/material.dart';

import '../../../widgets/bar/morph_bar.dart';
import '../../../widgets/bar/bar_shared.dart';

import 'package:get/get.dart';

import 'controller.dart';

class MenuPage extends GetView<BarMenuController> {
  const MenuPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const BarPageShell(
      mode: BarMode.menu,
      title: 'menu',
      subtitle: '菜单展开形态',
      children: [
        BarCard(
          title: 'BarMode.menu',
          text: '进入页面时全局底部栏 go(BarMode.menu)，遮罩点击回 detail。',
        ),
      ],
    );
  }
}
