import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../effect/shared/glass_routes.dart';
import '../pages/bar/add_wallet/controller.dart';
import '../pages/bar/add_wallet/view.dart';
import '../pages/bar/back/controller.dart';
import '../pages/bar/back/view.dart';
import '../pages/bar/choice/controller.dart';
import '../pages/bar/choice/view.dart';
import '../pages/bar/detail/controller.dart';
import '../pages/bar/detail/view.dart';
import '../pages/bar/menu/controller.dart';
import '../pages/bar/menu/view.dart';
import '../pages/bar/search/controller.dart';
import '../pages/bar/search/view.dart';
import '../pages/bar/share/controller.dart';
import '../pages/bar/share/view.dart';
import '../pages/bar/slider/controller.dart';
import '../pages/bar/slider/view.dart';
import '../pages/bar/toolbar/controller.dart';
import '../pages/bar/toolbar/view.dart';
import '../pages/lab/confirm_send/controller.dart';
import '../pages/lab/confirm_send/view.dart';
import '../pages/lab/failed/controller.dart';
import '../pages/lab/failed/view.dart';
import '../pages/lab/receipt/controller.dart';
import '../pages/lab/receipt/view.dart';
import '../pages/lab/success/controller.dart';
import '../pages/lab/success/view.dart';
import '../pages/home/controller.dart';
import '../pages/home/view.dart';
import '../effect/morph/bar_controller.dart';
import 'page_name.dart';

GetPage _route({
  required String name,
  required Widget Function() page,
  Bindings? binding,
}) => GetPage(
  name: name,
  page: page,
  binding: binding,
  customTransition: LabPushTransition.shared,
  transitionDuration: const Duration(milliseconds: 300),
);

/// 注册页面 controller：
/// - 按具体类型无 tag 注入，供页面的 `GetView<XxxController>.controller` 取用；
/// - 同一实例再按路由名 tag 以 IBarController 注册一次，app.dart 的全局
///   MorphBar 通过 `Get.find<IBarController>(tag: 当前路由名)` 取 buildBar()。
/// GetX 的 onInit/onClose 有幂等保护，同一实例注册两次不会重复触发生命周期。
void _putBarController<T extends IBarController>(T controller, String tag) {
  Get.put<T>(controller);
  Get.put<IBarController>(controller, tag: tag);
}

final List<GetPage<dynamic>> getPages = [
  _route(
    name: PageName.home,
    page: () => const HomePage(),
    binding: BindingsBuilder(() {
      Get.put(HomeController());
    }),
  ),

  _route(
    name: PageName.barToolbar,
    page: () => const ToolbarPage(),
    binding: BindingsBuilder(() {
      _putBarController(ToolbarController(), PageName.barToolbar);
    }),
  ),
  _route(
    name: PageName.barAddWallet,
    page: () => const AddWalletPage(),
    binding: BindingsBuilder(() {
      _putBarController(AddWalletController(), PageName.barAddWallet);
    }),
  ),
  _route(
    name: PageName.barShare,
    page: () => const SharePage(),
    binding: BindingsBuilder(() {
      _putBarController(ShareController(), PageName.barShare);
    }),
  ),
  _route(
    name: PageName.barSearch,
    page: () => const SearchPage(),
    binding: BindingsBuilder(() {
      _putBarController(BarSearchController(), PageName.barSearch);
    }),
  ),
  _route(
    name: PageName.barDetail,
    page: () => const DetailPage(),
    binding: BindingsBuilder(() {
      _putBarController(DetailController(), PageName.barDetail);
    }),
  ),
  _route(
    name: PageName.barMenu,
    page: () => const MenuPage(),
    binding: BindingsBuilder(() {
      _putBarController(BarMenuController(), PageName.barMenu);
    }),
  ),
  _route(
    name: PageName.barBack,
    page: () => const BackPage(),
    binding: BindingsBuilder(() {
      _putBarController(BackController(), PageName.barBack);
    }),
  ),
  _route(
    name: PageName.barChoice,
    page: () => const ChoicePage(),
    binding: BindingsBuilder(() {
      _putBarController(ChoiceController(), PageName.barChoice);
    }),
  ),
  _route(
    name:  PageName.barSlider,
    page: () => const SliderPage(),
    binding: BindingsBuilder(() {
      _putBarController(SliderController(), PageName.barSlider);
    }),
  ),

  _route(
    name: PageName.labConfirmSend,
    page: () => const ConfirmSendPage(),
    binding: BindingsBuilder(() {
      _putBarController(ConfirmSendController(), PageName.labConfirmSend);
    }),
  ),
  _route(
    name: PageName.labSuccess,
    page: () => const SuccessPage(),
    binding: BindingsBuilder(() {
      Get.put(SuccessController());
    }),
  ),
  _route(
    name: PageName.labReceipt,
    page: () => const ReceiptPage(),
    binding: BindingsBuilder(() {
      _putBarController(ReceiptController(), PageName.labReceipt);
    }),
  ),
  _route(
    name: PageName.labFailed,
    page: () => const FailedPage(),
    binding: BindingsBuilder(() {
      _putBarController(FailedController(), PageName.labFailed);
    }),
  ),
];
