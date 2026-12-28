import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'pages/bar/add_wallet/controller.dart';
import 'pages/bar/add_wallet/view.dart';
import 'pages/bar/back/controller.dart';
import 'pages/bar/back/view.dart';
import 'pages/bar/choice/controller.dart';
import 'pages/bar/choice/view.dart';
import 'pages/bar/detail/controller.dart';
import 'pages/bar/detail/view.dart';
import 'pages/bar/menu/controller.dart';
import 'pages/bar/menu/view.dart';
import 'pages/bar/search/controller.dart';
import 'pages/bar/search/view.dart';
import 'pages/bar/share/controller.dart';
import 'pages/bar/share/view.dart';
import 'pages/bar/slider/controller.dart';
import 'pages/bar/slider/view.dart';
import 'pages/bar/toolbar/controller.dart';
import 'pages/bar/toolbar/view.dart';
import 'pages/lab/confirm_send/controller.dart';
import 'pages/lab/confirm_send/view.dart';
import 'pages/lab/failed/controller.dart';
import 'pages/lab/failed/view.dart';
import 'pages/lab/receipt/controller.dart';
import 'pages/lab/receipt/view.dart';
import 'pages/lab/success/controller.dart';
import 'pages/lab/success/view.dart';
import 'pages/home/controller.dart';
import 'pages/home/view.dart';
import 'shared/glass_routes.dart';
import 'widgets/bar/morph_bar.dart';

class App extends StatefulWidget {
  const App({super.key});
  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  // _AppState 的 context 在 MaterialApp 之上，ScaffoldMessenger.of(context)
  // 找不到内部的 ScaffoldMessenger，改用 GlobalKey 直接拿 state。
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  // 统一注册入口：把 LabPushTransition 挂到 customTransition，使命名路由
  // （Get.toNamed / Get.offNamed …）也走完整自定义动画（底页左移30%+压暗45%）；
  // transitionDuration 控制时长。binding 负责注入各页 controller.dart 里的
  // GetxController。所有跳转统一走命名路由（Get.toNamed 等），无旁路入口。
  static GetPage route(
    String name,
    Widget Function() page, {
    Bindings? binding,
  }) => GetPage(
    name: name,
    page: page,
    binding: binding,
    customTransition: LabPushTransition.shared,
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
      initialRoute: '/wallet_home',
      getPages: [
        route(
          '/wallet_home',
          () => const HomePage(),
          // 立即 put（非 lazyPut）：HomePage.build 不访问 controller，惰性注入
          // 会跳过 onInit，DragController 就永远注册不上。
          binding: BindingsBuilder(() {
            Get.put(HomeController());
          }),
        ),

        // 每个 BarMode 一页；controller.onInit 经 configureBar 切形态。
        route(
          '/bar/toolbar',
          () => const ToolbarPage(),
          binding: BindingsBuilder(() {
            Get.put(ToolbarController());
          }),
        ),
        route(
          '/bar/add-wallet',
          () => const AddWalletPage(),
          binding: BindingsBuilder(() {
            Get.put(AddWalletController());
          }),
        ),
        route(
          '/bar/share',
          () => const SharePage(),
          binding: BindingsBuilder(() {
            Get.put(ShareController());
          }),
        ),
        route(
          '/bar/search',
          () => const SearchPage(),
          binding: BindingsBuilder(() {
            Get.put(BarSearchController());
          }),
        ),
        route(
          '/bar/detail',
          () => const DetailPage(),
          binding: BindingsBuilder(() {
            Get.put(DetailController());
          }),
        ),
        route(
          '/bar/menu',
          () => const MenuPage(),
          binding: BindingsBuilder(() {
            Get.put(BarMenuController());
          }),
        ),
        route(
          '/bar/back',
          () => const BackPage(),
          binding: BindingsBuilder(() {
            Get.put(BackController());
          }),
        ),
        route(
          '/bar/choice',
          () => const ChoicePage(),
          binding: BindingsBuilder(() {
            Get.put(ChoiceController());
          }),
        ),
        route(
          '/bar/slider',
          () => const SliderPage(),
          binding: BindingsBuilder(() {
            Get.put(SliderController());
          }),
        ),

        route(
          '/lab/confirm-send',
          () => const ConfirmSendPage(),
          binding: BindingsBuilder(
            () => Get.lazyPut(ConfirmSendController.new),
          ),
        ),
        route(
          '/lab/success',
          () => const SuccessPage(),
          binding: BindingsBuilder(() => Get.lazyPut(SuccessController.new)),
        ),
        route(
          '/lab/receipt',
          () => const ReceiptPage(),
          binding: BindingsBuilder(() => Get.lazyPut(ReceiptController.new)),
        ),
        route(
          '/lab/failed',
          () => const FailedPage(),
          binding: BindingsBuilder(() => Get.lazyPut(FailedController.new)),
        ),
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
                        key: barKey, // 页面经 configureBar/configure 配置
                        onMenuItem: _toast,
                        onPrimary: () => _toast('Primary tapped'),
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

  void _toast(String m){
    Get.bottomSheet(ListTile(title: Text('Test'),));
  }
}
