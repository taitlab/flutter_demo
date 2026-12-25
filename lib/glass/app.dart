import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'features/bar/add_wallet_page.dart';
import 'features/bar/back_page.dart';
import 'features/bar/choice_page.dart';
import 'features/bar/detail_page.dart';
import 'features/bar/menu_page.dart';
import 'features/bar/search_page.dart';
import 'features/bar/share_page.dart';
import 'features/bar/slider_page.dart';
import 'features/bar/toolbar_page.dart';
import 'features/lab/confirm_send_page.dart';
import 'features/lab/failed_page.dart';
import 'features/lab/receipt_page.dart';
import 'features/lab/success_page.dart';
import 'features/home/home_page.dart';
import 'features/bar/morph_bar.dart';

class App extends StatefulWidget {
  const App({super.key});
  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  // _AppState 的 context 在 MaterialApp 之上，ScaffoldMessenger.of(context)
  // 找不到内部的 ScaffoldMessenger，改用 GlobalKey 直接拿 state。
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  // 统一注册入口：GetPage 只能选内置转场枚举，最接近 demoPushRoute 的是
  // rightToLeft；页面内部的 context.pushDemo 仍走完整的 demoPushRoute 动画。
  static GetPage route(String name, Widget Function() page) => GetPage(
    name: name,
    page: page,
    transition: Transition.rightToLeft,
    transitionDuration: const Duration(milliseconds: 550),
  );

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'GetX + 全局底部栏',
      scaffoldMessengerKey: _messenger,
      theme: ThemeData(
        scaffoldBackgroundColor: Color(0xFF12122A),
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      initialRoute: '/home',
      getPages: [
        route('/home', () => const HomePage()),

        // 每个 BarMode 一页，进入即 go(对应形态)。
        route('/bar/toolbar', () => const ToolbarPage()),
        route('/bar/add-wallet', () => const AddWalletPage()),
        route('/bar/share', () => const SharePage()),
        route('/bar/search', () => const SearchPage()),
        route('/bar/detail', () => const DetailPage()),
        route('/bar/menu', () => const MenuPage()),
        route('/bar/back', () => const BackPage()),
        route('/bar/choice', () => const ChoicePage()),
        route('/bar/slider', () => const SliderPage()),

        route('/lab/confirm-send', () => const ConfirmSendPage()),
        route('/lab/success', () => const SuccessPage()),
        route('/lab/receipt', () => const ReceiptPage()),
        route('/lab/failed', () => const FailedPage()),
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
                        key: barKey, // features/bar 页面进入时经 setBarMode 切形态
                        onMenuItem: _toast,
                        onAddWallet: () => _toast('Add Wallet tapped'),
                        onShare: () => _toast('Share tapped'),
                        onSearch: (q) => () {},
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
