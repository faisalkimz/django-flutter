import 'package:flutter/material.dart';

class PetTag {
  final int id;
  final String name;
  final String slug;
  final Color color;

  const PetTag({
    required this.id,
    required this.name,
    required this.slug,
    required this.color,
  });

  factory PetTag.fromJson(Map<String, dynamic> json) {
    return PetTag(
      id: json['id'] as int,
      name: json['name'] as String,
      slug: json['slug'] as String,
      color: _hexToColor(json['color_hex'] as String? ?? '#EFEFEF'),
    );
  }

  static Color _hexToColor(String value) {
    final buffer = StringBuffer();
    if (!value.startsWith('#')) buffer.write('#');
    buffer.write(value.replaceFirst('#', ''));
    final hexColor = buffer.toString();
    return Color(int.parse('FF${hexColor.substring(1)}', radix: 16));
  }
}
