import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/design.dart';

class OpeningVideoContinueOverlay extends StatelessWidget {
  const OpeningVideoContinueOverlay({
    super.key,
    required this.onContinue,
    this.status,
  });

  final VoidCallback onContinue;
  final Widget? status;

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.paddingOf(context);
    final vertical = math.max(insets.top, insets.bottom);
    final horizontal = math.max(16.0, math.max(insets.left, insets.right));

    return SafeArea(
      minimum: EdgeInsets.symmetric(horizontal: horizontal, vertical: vertical),
      child: Column(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: status == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: status,
                    ),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 48),
              backgroundColor: M3.accent,
              foregroundColor: M3.onAccent,
            ),
            onPressed: onContinue,
            child: const Text('Continuar'),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}
