import 'package:flutter/foundation.dart' show compute;

import '../models/category.dart';
import '../models/pet.dart';
import '../models/tag.dart';
import '../services/api_client.dart';

class PetRepository {
  PetRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<Category>> fetchCategories() async {
    final data = await _client.get('/categories/');
    return (data as List<dynamic>)
        .map((item) => Category.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<PetTag>> fetchTags() async {
    final data = await _client.get('/tags/');
    return (data as List<dynamic>)
        .map((item) => PetTag.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Pet>> fetchPets({String? category, String? query}) async {
    final params = <String, String>{};
    if (category != null && category.isNotEmpty) params['category'] = category;
    if (query != null && query.isNotEmpty) params['q'] = query;
    final data = await _client.get(
      '/pets/',
      query: params.isEmpty ? null : params,
    );
    return compute(_decodePets, data as List<dynamic>);
  }

  Future<List<Pet>> fetchFeaturedPets() async {
    final data = await _client.get('/pets/featured/');
    return compute(_decodePets, data as List<dynamic>);
  }

  Future<Pet> fetchPetDetail(int id) async {
    final data = await _client.get('/pets/$id/');
    return Pet.fromJson(data as Map<String, dynamic>);
  }

  static List<Pet> _decodePets(List<dynamic> data) {
    return data
        .map((item) => Pet.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
