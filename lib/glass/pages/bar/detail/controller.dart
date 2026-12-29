import 'package:get/get.dart';

import '../../../widgets/bar/bar_model.dart';
import '../../../widgets/bar/bar_controller.dart';

class DetailController extends GetxController implements IBarController {
  @override
  BarConfig buildConfig() => const BarConfig(initialMode: BarMode.detail);
}
