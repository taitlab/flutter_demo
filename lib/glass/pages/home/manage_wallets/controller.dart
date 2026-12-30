import 'package:get/get.dart';

import '../../../effect/morph/bar_model.dart';
import '../../../effect/morph/bar_controller.dart';

class ManageWalletsController extends GetxController implements IBarController {
  @override
  void onInit() {
    super.onInit();
  }

  @override
  BarConfig buildBar() {
    return BarConfig(initialMode: BarMode.back, onBack: () => Get.back());
  }
}
