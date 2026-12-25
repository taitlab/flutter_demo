import 'package:flutter/material.dart';

import 'morph_bar.dart';
import 'bar_shared.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const BarPageShell(
      mode: BarMode.search,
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
