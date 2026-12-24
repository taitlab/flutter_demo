// WalletRevealShell  home slides down to reveal Manage Wallet behind it
// ---------------------------------------------------------------------------
// Wallet switch: home is a curtain over Manage Wallet. Opening slides the whole
// home page down; Manage Wallet behind grows from 94% to full size and undims.

import 'dart:math' as math;

import 'package:flutter/material.dart';

class WalletRevealShell extends StatefulWidget {
  const WalletRevealShell({
    super.key,
    required this.home,
    required this.wallets,
    this.onChanged,
  });
  final Widget home, wallets;
  final ValueChanged<bool>?
  onChanged; // e.g. bar.go(open ? addWallet : toolbar)
  @override
  State<WalletRevealShell> createState() => WalletRevealShellState();
}

class WalletRevealShellState extends State<WalletRevealShell>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
  );
  bool get isOpen => _c.value > .5;

  void open() {
    _c.forward();
    widget.onChanged?.call(true);
  }

  void close() {
    _c.reverse();
    widget.onChanged?.call(false);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && isOpen) close();
      },
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final e = Curves.easeInOutCubic.transform(_c.value);
          final h = MediaQuery.sizeOf(context).height;
          return Stack(
            children: [
              Transform.scale(
                scale: .94 + .06 * e,
                alignment: Alignment.topCenter,
                child: Stack(
                  children: [
                    widget.wallets,
                    IgnorePointer(
                      child: ColoredBox(
                        color: Colors.black.withValues(alpha: .5 * (1 - e)),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ],
                ),
              ),
              if (e < 1)
                Transform.translate(
                  offset: Offset(0, e * h),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: .55 * math.min(1, e * 3),
                          ),
                          blurRadius: 50,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        34 * math.min(1, e * 4),
                      ),
                      child: widget.home,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
