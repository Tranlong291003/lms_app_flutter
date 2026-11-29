import 'package:flutter/material.dart';
import 'package:lms/apps/utils/status_chip.dart';

export 'package:lms/apps/utils/status_chip.dart' show StatusTone;

class AppStatusChip extends StatelessWidget {
  const AppStatusChip({
    super.key,
    required this.label,
    this.tone = StatusTone.neutral,
    this.showDot = true,
    this.icon,
  });

  final String label;
  final StatusTone tone;
  final bool showDot;
  final IconData? icon;

  static StatusTone toneFor(String? status) => StatusChip.toneFor(status);

  @override
  Widget build(BuildContext context) =>
      StatusChip(label: label, tone: tone, showDot: showDot, icon: icon);
}
