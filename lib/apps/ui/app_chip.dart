import 'package:flutter/material.dart';

class AppChip extends StatelessWidget {
  const AppChip({super.key, required this.label, this.avatar, this.onDeleted});
  final Widget label;
  final Widget? avatar;
  final VoidCallback? onDeleted;
  @override
  Widget build(BuildContext context) =>
      Chip(label: label, avatar: avatar, onDeleted: onDeleted);
}

class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    this.onSelected,
    this.avatar,
  });
  final Widget label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final Widget? avatar;
  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: label,
    selected: selected,
    onSelected: onSelected,
    avatar: avatar,
  );
}
