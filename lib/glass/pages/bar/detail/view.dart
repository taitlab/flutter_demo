import 'package:flutter/material.dart';

import '../../../widgets/bar/morph_bar.dart';
import '../../../widgets/bar/bar_shared.dart';

import 'package:get/get.dart';

import 'controller.dart';

class DetailPage extends GetView<DetailController> {
  const DetailPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const BarPageShell(
      mode: BarMode.detail,
      title: 'detail',
      subtitle: '详情形态',
      children: [
        BarCard(
          title: 'BarMode.detail',
          text: '进入页面时全局底部栏 go(BarMode.detail)。',
        ),
      ],
    );
  }
}
