import 'package:flutter/material.dart';

import 'draggable_dock.dart';

class DockNestedScrollRegistration extends StatefulWidget {
  const DockNestedScrollRegistration({
    super.key,
    required this.dockController,
    required this.child,
  });

  final DraggableDockController dockController;
  final Widget child;

  @override
  State<DockNestedScrollRegistration> createState() =>
      _DockNestedScrollRegistrationState();
}

class _DockNestedScrollRegistrationState
    extends State<DockNestedScrollRegistration> {
  ScrollController? _registeredController;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _registerController();
  }

  @override
  void didUpdateWidget(covariant DockNestedScrollRegistration oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.dockController != widget.dockController) {
      if (_registeredController != null) {
        oldWidget.dockController.unregisterScrollController(
          _registeredController!,
        );
      }
      _registeredController = null;
      _registerController();
    }
  }

  void _registerController() {
    final controller = PrimaryScrollController.maybeOf(context);

    if (identical(controller, _registeredController)) return;

    if (_registeredController != null) {
      widget.dockController.unregisterScrollController(
        _registeredController!,
      );
    }

    _registeredController = controller;

    if (controller != null) {
      widget.dockController.registerScrollController(controller);
    }
  }

  @override
  void dispose() {
    if (_registeredController != null) {
      widget.dockController.unregisterScrollController(
        _registeredController!,
      );
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}