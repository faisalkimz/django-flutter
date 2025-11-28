import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/pet.dart';
import '../repositories/pet_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/stat_chip.dart';
import '../widgets/tag_chip.dart';

class PetDetailScreen extends StatefulWidget {
  const PetDetailScreen({super.key, required this.petId, this.initialPet});

  final int petId;
  final Pet? initialPet;

  @override
  State<PetDetailScreen> createState() => _PetDetailScreenState();
}

class _PetDetailScreenState extends State<PetDetailScreen> {
  final PetRepository _repository = PetRepository();
  late Future<Pet> _petFuture;

  @override
  void initState() {
    super.initState();
    _petFuture = _repository.fetchPetDetail(widget.petId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<Pet>(
          future: _petFuture,
          initialData: widget.initialPet,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final pet = snapshot.data!;
            return Column(
              children: [
                _buildHero(pet),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 20,
                    ),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(32),
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Pet Name: ${pet.name}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${pet.distanceKm.toStringAsFixed(1)} km nearby',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              Icon(
                                Icons.favorite,
                                color: AppColors.primary,
                                size: 30,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: StatChip(label: 'Sex', value: pet.sex),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: StatChip(
                                  label: 'Age',
                                  value: pet.ageDisplay,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: StatChip(
                                  label: 'Breed',
                                  value: pet.breed,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'About ${pet.name}',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            pet.description,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppColors.textMuted,
                                  height: 1.4,
                                ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            children: pet.tags
                                .map((tag) => TagChip(tag: tag))
                                .toList(),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              _iconPill(Icons.call, 'Call'),
                              const SizedBox(width: 12),
                              _iconPill(Icons.message, 'Message'),
                              const Spacer(),
                              ElevatedButton(
                                onPressed: () {},
                                child: const Text('I Want Her'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHero(Pet pet) {
    return Stack(
      children: [
        Hero(
          tag: 'pet-${pet.id}',
          child: CachedNetworkImage(
            imageUrl: pet.coverImage,
            width: double.infinity,
            height: 320,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          top: 16,
          left: 16,
          child: _circleButton(
            icon: Icons.arrow_back_ios_new,
            onTap: () => Navigator.of(context).pop(),
          ),
        ),
        Positioned(
          top: 16,
          right: 16,
          child: _circleButton(icon: Icons.favorite_border, onTap: () {}),
        ),
      ],
    );
  }

  Widget _circleButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.textDark),
      ),
    );
  }

  Widget _iconPill(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: AppColors.background,
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
