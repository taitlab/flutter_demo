// Global handle for the bottom MorphBar (the one app.dart builds in its
// GetMaterialApp.builder, outside the Navigator). Bar pages declare a
// BarMode on their shell; entering a page morphs the bar to that mode.

import 'package:flutter/widgets.dart';

import '../../widgets/morph_bar.dart';

/// The app.dart global MorphBar must be created with this key, otherwise
/// [setBarMode] silently does nothing.
final barKey = GlobalKey<MorphBarState>();

/// Switch the global bar to [mode] after the current build frame, so the
/// morph animation starts from a settled state.
void setBarMode(BarMode mode) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    barKey.currentState?.go(mode);
  });
}
