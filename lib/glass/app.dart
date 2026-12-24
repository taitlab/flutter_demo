import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'pages.dart';
import 'widgets/morph_bar.dart';

class App extends StatefulWidget {
  const App({super.key});
  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  final _bar = GlobalKey<MorphBarState>();
  // _AppState 的 context 在 MaterialApp 之上，ScaffoldMessenger.of(context)
  // 找不到内部的 ScaffoldMessenger，改用 GlobalKey 直接拿 state。
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'GetX + 全局底部栏',
      scaffoldMessengerKey: _messenger,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.black,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      initialRoute: '/home',
      getPages: [
        GetPage(name: '/home', page: () => const HomePage()),
        GetPage(name: '/discover', page: () => const DiscoverPage()),
        GetPage(name: '/notification', page: () => const NotificationPage()),
        GetPage(name: '/profile', page: () => const ProfilePage()),
      ],
      // 关键：builder 把底部栏包在根 Navigator 之外
      builder: (context, child) {
        return Stack(
          children: [
            Positioned.fill(
              child: child ?? SizedBox.shrink(), // 根 Navigator 在这里
            ),
            // MorphBar 在 Navigator 之外，没有 Overlay 祖先；搜索框获得焦点时
            // EditableText 需要 Overlay 来绘制光标手柄/放大镜/选择工具条，
            // 所以这里给它包一个自己的 Overlay。全屏放置（见 MorphBar 注释），
            // 空白区域不拦截点击，事件照常落到下面的 Navigator。
            Positioned.fill(
              child: Overlay(
                initialEntries: [
                  OverlayEntry(
                    builder: (_) => Material(
                      type: MaterialType.transparency,
                      child: MorphBar(
                        key: _bar,
                        onMenuItem: _toast,
                        onAddWallet: () => _toast('Add Wallet tapped'),
                        onShare: () => _toast('Share tapped'),
                        onSearch: (q) => _toast('Search $q'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  void _toast(String m) =>
      _messenger.currentState?.showSnackBar(SnackBar(content: Text(m)));
}
