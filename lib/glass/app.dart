import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'routes/app_pages.dart';
import 'routes/page_name.dart';
import 'widgets/morph/bar_controller.dart';
import 'widgets/morph/bar_handle.dart';
import 'widgets/morph/bar_model.dart';
import 'widgets/morph/morph_bar.dart';

class App extends StatefulWidget {
  const App({super.key});
  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  // _AppState 的 context 在 MaterialApp 之上，ScaffoldMessenger.of(context)
  // 找不到内部的 ScaffoldMessenger，改用 GlobalKey 直接拿 state。
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  final _currentRoute = RxnString();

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
      initialRoute: PageName.home,
      routingCallback: (routing) {
        if (routing != null) {
          _currentRoute.value = routing.current;
        }
      },
      getPages: getPages,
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
              child: Material(
                type: MaterialType.transparency,
                child: Overlay(
                  initialEntries: [
                    OverlayEntry(
                      builder: (_) {
                        return Obx(() {
                          var buildConfig = BarConfig();
                          if (Get.isRegistered<IBarController>(
                            tag: _currentRoute.value,
                          )) {
                            buildConfig = Get.find<IBarController>(
                              tag: _currentRoute.value,
                            ).buildConfig();
                          }
                          return MorphBar(
                            key: BarHandle.key,
                            config: buildConfig,
                          );
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
