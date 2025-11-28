import 'category.dart';
import 'tag.dart';

class PetMedia {
  final int id;
  final String imageUrl;
  final bool isPrimary;

  const PetMedia({
    required this.id,
    required this.imageUrl,
    required this.isPrimary,
  });

  factory PetMedia.fromJson(Map<String, dynamic> json) {
    return PetMedia(
      id: json['id'] as int,
      imageUrl: json['image_url'] as String,
      isPrimary: json['is_primary'] as bool? ?? false,
    );
  }
}

class Pet {
  final int id;
  final String name;
  final String breed;
  final String sex;
  final double ageYears;
  final String ageDisplay;
  final double distanceKm;
  final double? priceUsd;
  final String description;
  final String temperament;
  final String coverImage;
  final bool isFeatured;
  final bool isFavorite;
  final Category category;
  final List<PetTag> tags;
  final List<PetMedia> media;

  const Pet({
    required this.id,
    required this.name,
    required this.breed,
    required this.sex,
    required this.ageYears,
    required this.ageDisplay,
    required this.distanceKm,
    required this.priceUsd,
    required this.description,
    required this.temperament,
    required this.coverImage,
    required this.isFeatured,
    required this.isFavorite,
    required this.category,
    required this.tags,
    required this.media,
  });

  factory Pet.fromJson(Map<String, dynamic> json) {
    return Pet(
      id: json['id'] as int,
      name: json['name'] as String,
      breed: json['breed'] as String,
      sex: json['sex'] as String,
      ageYears: (json['age_years'] as num).toDouble(),
      ageDisplay: json['age_display'] as String? ?? '',
      distanceKm: (json['distance_km'] as num).toDouble(),
      priceUsd: json['price_usd'] == null
          ? null
          : (json['price_usd'] as num).toDouble(),
      description: json['description'] as String? ?? '',
      temperament: json['temperament'] as String? ?? '',
      coverImage: json['cover_image'] as String,
      isFeatured: json['is_featured'] as bool? ?? false,
      isFavorite: json['is_favorite'] as bool? ?? false,
      category: Category.fromJson(json['category'] as Map<String, dynamic>),
      tags: (json['tags'] as List<dynamic>? ?? [])
          .map((tag) => PetTag.fromJson(tag as Map<String, dynamic>))
          .toList(),
      media: (json['media'] as List<dynamic>? ?? [])
          .map((item) => PetMedia.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
