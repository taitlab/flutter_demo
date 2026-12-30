import 'package:get/get.dart';

import 'bar_model.dart';

abstract class IBarController {
  BarConfig buildBar();
}

mixin NoneBarController implements IBarController {
  @override
  BarConfig buildBar() {
    return BarConfig(initialMode: BarMode.none);
  }
}

mixin BackBarController implements IBarController {
  @override
  BarConfig buildBar() {
    return BarConfig(
      initialMode: BarMode.back,
      onBack: () {
        if (Get.key.currentState?.canPop() ?? false) {
          Get.back();
        }
      },
    );
  }
}
