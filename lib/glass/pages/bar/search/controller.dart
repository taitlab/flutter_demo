import 'package:get/get.dart';

import '../../../widgets/morph/bar_model.dart';
import '../../../widgets/morph/bar_controller.dart';

class BarSearchController extends GetxController implements IBarController {
  @override
  BarConfig buildConfig() => const BarConfig(initialMode: BarMode.search);
}
