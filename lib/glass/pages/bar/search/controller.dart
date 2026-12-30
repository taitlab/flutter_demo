import 'package:get/get.dart';

import '../../../effect/morph/bar_model.dart';
import '../../../effect/morph/bar_controller.dart';

class BarSearchController extends GetxController implements IBarController {
  @override
  BarConfig buildBar() => const BarConfig(initialMode: BarMode.search);
}
