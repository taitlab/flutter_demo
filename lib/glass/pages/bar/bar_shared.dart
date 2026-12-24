// Shared shell and card for the bar demo pages (pages/bar/*).

import 'package:flutter/material.dart';

import '../../widgets/morph_bar.dart';
import 'morph_bar.dart';

class BarPageShell extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> children;

  /// 进入该页面时，全局底部 MorphBar 切到的形态（setBarMode → go）。
  final BarMode mode;

  const BarPageShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.mode = BarMode.toolbar,
  });

  @override
  Widget build(BuildContext context) {
    setBarMode(mode); // post-frame 执行，重复同值时 go 内部直接忽略
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
            ),
            const Divider(height: 32),
            ...children,
          ],
        ),
      ),
    );
  }
}

class BarCard extends StatelessWidget {
  final String title;
  final String text;
  const BarCard({super.key, required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            text,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }
}
