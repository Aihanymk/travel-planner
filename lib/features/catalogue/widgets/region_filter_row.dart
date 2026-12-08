import 'package:flutter/material.dart';

class RegionFilterRow extends StatelessWidget {
  const RegionFilterRow({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  static const regions = ['Africa', 'Americas', 'Asia', 'Europe', 'Oceania'];

  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          for (final region in <String?>[null, ...regions])
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                label: Text(region ?? 'All'),
                selected: selected == region,
                onSelected: (_) => onSelected(region),
              ),
            ),
        ],
      ),
    );
  }
}
