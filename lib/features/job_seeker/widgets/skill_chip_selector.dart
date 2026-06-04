import 'package:flutter/material.dart';

class SkillChipSelector extends StatelessWidget {
  const SkillChipSelector({
    super.key,
    required this.options,
    required this.selectedValues,
    required this.onToggle,
    this.icon,
  });

  final List<String> options;
  final List<String> selectedValues;
  final ValueChanged<String> onToggle;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) {
      return const SizedBox.shrink();
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((String skill) {
        final bool selected = selectedValues.contains(skill);
        return FilterChip(
          avatar: icon == null ? null : Icon(icon, size: 16),
          label: Text(skill),
          selected: selected,
          selectedColor: Theme.of(
            context,
          ).colorScheme.primary.withOpacity(0.14),
          onSelected: (_) => onToggle(skill),
        );
      }).toList(),
    );
  }
}
