// Effect lab view: exercises the building blocks on top of MorphBar,
// embedded as tab1 of the wallet reveal entry page.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../shared/capsule_glass.dart';
import '../../shared/show_glass_drawer.dart';
import '../lab/confirm_send_page.dart';
import '../lab/failed_page.dart';
import '../../shared/glass_routes.dart';
import '../../shared/glass_shared.dart';

/// The lab body without a Scaffold or header: scroll progress (used by the
/// host's TopGlass) is no longer tracked here — the wallet home view wraps
/// this widget in its own NotificationListener instead.
/// Embedded in EasyRefresh.nested, so the ListView rides the host's primary
/// scroll controller.
class TabEffectLabView extends StatelessWidget {
  const TabEffectLabView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 60),
      children: [
        GlassCard(
          icon: Icons.swipe_right_alt,
          title: 'Slide to confirm → Success',
          sub: 'Slide the knob: glass knob, Hero morph into the check circle, confetti, timer button and GrowRoute into a receipt',
          onTap: () => context.pushDemo(const ConfirmSendPage()),
        ),
        GlassCard(
          icon: Icons.error_outline,
          title: 'Transaction failed · Cancel / Confirm',
          sub: 'BarMode.choice: two half-width actions, no back button',
          onTap: () => context.pushDemo(const FailedPage()),
        ),
        GlassCard(
          icon: Icons.vertical_align_bottom,
          title: 'Bottom drawer',
          sub: 'showGlassDrawer: slides up with a spring, inset glass when partly open, opaque and edge-anchored at full height. Drag it.',
          onTap: () => _openDrawer(context),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'Scroll: the header above turns into glass',
            style: TextStyle(color: Colors.white38, fontSize: 13),
          ),
        ),
        const SizedBox(height: 640),
      ],
    );
  }
}

Future<void> _openDrawer(BuildContext context) async {
  final copied = await showGlassDrawer<bool>(
    context,
    builder: (_) => const _ReceiveSheet(),
  );
  if (copied == true && context.mounted) glassToast(context, 'Address copied');
}

// ---------------------------------------------------------------------------
// Bottom drawer content

class _ReceiveSheet extends StatelessWidget {
  const _ReceiveSheet();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Receive USDT',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Drag the sheet up for full height, down to dismiss.',
            style: TextStyle(color: Colors.white60, fontSize: 14),
          ),
          const SizedBox(height: 18),
          Center(
            child: Container(
              width: 148,
              height: 148,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.qr_code_2,
                size: 128,
                color: Color(0xFF101020),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: [
                Icon(Icons.link, color: Colors.white60, size: 18),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '0x71C9…9A2F 3B41 77E0 5C8D',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.white, fontSize: 15),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () async {
              await Clipboard.setData(
                const ClipboardData(text: '0x71C9A2F3B4177E05C8D'),
              );
              if (context.mounted) Navigator.of(context).pop(true);
            },
            child: Container(
              height: 54,
              decoration: BoxDecoration(
                color: kBlue,
                borderRadius: BorderRadius.circular(27),
              ),
              alignment: Alignment.center,
              child: const Text(
                'Copy address',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
