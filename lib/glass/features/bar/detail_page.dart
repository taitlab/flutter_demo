import 'package:flutter/material.dart';

import 'morph_bar.dart';
import 'bar_shared.dart';

class DetailPage extends StatelessWidget {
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
