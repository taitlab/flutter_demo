import 'package:get/get.dart';

import '../../../widgets/morph/bar_model.dart';
import '../../../widgets/morph/bar_controller.dart';

class ManageWalletsController extends GetxController implements IBarController {
  @override
  void onInit() {
    super.onInit();
  }

  @override
  BarConfig buildConfig() {
    return BarConfig(initialMode: BarMode.back, onBack: () => Get.back());
  }
}
