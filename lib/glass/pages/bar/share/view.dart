import 'package:flutter/material.dart';

import '../../../widgets/bar/morph_bar.dart';
import '../../../widgets/bar/bar_shared.dart';

import 'package:get/get.dart';

import 'controller.dart';

class SharePage extends GetView<ShareController> {
  const SharePage({super.key});
  @override
  Widget build(BuildContext context) {
    return const BarPageShell(
      mode: BarMode.share,
      title: 'share',
      subtitle: '分享形态',
      children: [
        BarCard(title: 'BarMode.share', text: '进入页面时全局底部栏 go(BarMode.share)。'),
      ],
    );
  }
}
