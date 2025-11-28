import 'package:flutter/material.dart';

import '../models/tag.dart';

class TagChip extends StatelessWidget {
  const TagChip({super.key, required this.tag});

  final PetTag tag;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      margin: const EdgeInsets.only(right: 8, bottom: 8),
      decoration: BoxDecoration(
        color: tag.color.withAlpha((0.3 * 255).round()),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        tag.name,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}
