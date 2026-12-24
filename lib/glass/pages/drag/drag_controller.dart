import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import 'draggable_dock.dart';

class DragController extends GetxController {
  late final DraggableDockController dockController;
  late final ScrollController nestedScrollController;

  double _lastOffset = 0;
  bool _initialized = false;
  RxBool isUp = false.obs;

  @override
  void onInit() {
    super.onInit();
    dockController = DraggableDockController();
    nestedScrollController = ScrollController();
  }

  @override
  void onReady() {
    super.onReady();
    dockController.registerScrollController(nestedScrollController);
    nestedScrollController.addListener(_onScroll);
  }

  @override
  void onClose() {
    dockController.unregisterScrollController(nestedScrollController);
    nestedScrollController.removeListener(_onScroll);
    nestedScrollController.dispose();
    super.onClose();
  }

  void _onScroll() {
    final current = nestedScrollController.offset;

    if (!_initialized) {
      _lastOffset = current;
      _initialized = true;
      return;
    }

    final diff = current - _lastOffset;
    _lastOffset = current;

    if (diff > 0) {
      isUp.value = true;
    } else if (diff < 0) {
      isUp.value = false;
    }
  }
}
