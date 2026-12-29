import 'package:get/get.dart';

import '../../../routes/page_name.dart';
import '../../../widgets/morph/bar_model.dart';
import '../../../widgets/morph/bar_controller.dart';

class FailedController extends GetxController implements IBarController {
  @override
  void onInit() {
    super.onInit();
  }

  @override
  BarConfig buildConfig() {
    return BarConfig(
      initialMode: BarMode.choice,
      secondaryLabel: 'Cancel',
      primaryLabel: 'Confirm',
      onSecondary: () => Get.back(),
      onPrimary: () {
        Get.offNamed(PageName.labConfirmSend);
      },
    );
  }
}
