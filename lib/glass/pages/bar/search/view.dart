import 'package:flutter/material.dart';

import '../../../widgets/morph/bar_shared.dart';

import 'package:get/get.dart';

import 'controller.dart';

class SearchPage extends GetView<BarSearchController> {
  const SearchPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const BarPageShell(
      title: 'search',
      subtitle: '搜索形态，自动聚焦弹键盘',
      children: [
        BarCard(
          title: 'BarMode.search',
          text: '进入页面时全局底部栏 go(BarMode.search)。',
        ),
      ],
    );
  }
}
