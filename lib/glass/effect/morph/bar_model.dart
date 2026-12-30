import 'package:flutter/cupertino.dart';

import 'morph_bar.dart';

/// back: back button only (forms, lists, and the Confirmation page, where
/// SlideToConfirm sits beside it). addWallet: back + one wide action
/// (primaryLabel). share: back + secondary + primary (secondaryLabel, primaryLabel).
/// choice: [ secondary ] [ primary ], half and half, no back (Transaction failed: Cancel / Confirm).
/// slider: back + an empty glass track; lay SlideToConfirm (clear track) over
/// the right shape so Send / Confirm morph into the slider instead of it
/// sliding in with the page.
/// none: nothing at all — the morph fades out (no glass, no buttons, no taps).
enum BarMode {
  toolbar,
  addWallet,
  share,
  search,
  detail,
  menu,
  back,
  choice,
  slider,
  none,
}

class BarConfig {
  final VoidCallback? onBack;
  final VoidCallback? onSecondary;
  final String primaryLabel;
  final String secondaryLabel;
  final bool primaryEnabled;
  final bool secondaryEnabled;
  final ValueNotifier<bool>? mini;
  final List<String> menuItems;
  final ValueChanged<String>? onMenuItem;
  final VoidCallback? onPrimary;
  final ValueChanged<String>? onSearch;
  final BarMode initialMode;

  const BarConfig({
    this.mini,
    this.onBack,
    this.onSearch,
    this.menuItems = const [],
    this.onMenuItem,
    this.onPrimary,
    this.onSecondary,
    this.primaryLabel = 'Confirm',
    this.secondaryLabel = 'Cancel',
    this.primaryEnabled = true,
    this.secondaryEnabled = true,
    this.initialMode = BarMode.none,
  });
}
