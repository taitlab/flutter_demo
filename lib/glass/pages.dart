import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    return const _PageShell(
      title: '首页',
      subtitle: '欢迎回来 👋',
      children: [_Card(title: '今日概览', text: 'GetX 路由跳转，底部栏浮在最上层。')],
    );
  }
}

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const _PageShell(
      title: '发现',
      subtitle: '探索精彩内容',
      children: [_Card(title: '推荐', text: 'Get.offNamed 替换页面，底部栏始终可见。')],
    );
  }
}

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const _PageShell(
      title: '通知',
      subtitle: '最新动态',
      children: [_Card(title: '系统通知', text: 'GetX 路由跳转，底部栏单列布局。')],
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) {
    return const _PageShell(
      title: '我的',
      subtitle: '个人中心',
      children: [_Card(title: '张三', text: 'zhangsan@example.com')],
    );
  }
}

class _PageShell extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> children;

  const _PageShell({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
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

class _Card extends StatelessWidget {
  final String title;
  final String text;
  const _Card({required this.title, required this.text});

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
