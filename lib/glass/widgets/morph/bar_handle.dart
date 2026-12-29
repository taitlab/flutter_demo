
// ---------------------------------------------------------------------------
// Global handle (merged from the old pages/morph/morph_bar.dart)
//

import 'package:flutter/cupertino.dart';

import 'morph_bar.dart';

abstract final class BarHandle {

  static final key = GlobalKey<MorphBarState>();

  static void show() => key.currentState?.show();

  static void hide(bool immediate) => key.currentState?.hide(immediate);
}
