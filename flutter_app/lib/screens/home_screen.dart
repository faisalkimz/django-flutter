import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/pet.dart';
import '../models/tag.dart';
import '../repositories/pet_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/category_chip.dart';
import '../widgets/paw_button.dart';
import '../widgets/pet_card.dart';
import '../widgets/tag_chip.dart';
import 'pet_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const String routeName = '/home';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PetRepository _repository = PetRepository();
  late Future<void> _bootstrapFuture;
  late Future<List<Pet>> _petsFuture = Future.value(const []);

  List<Category> _categories = const [];
  List<PetTag> _tags = const [];
  List<Pet> _featured = const [];
  Category? _selectedCategory;
  String _searchTerm = '';

  @override
  void initState() {
    super.initState();
    _bootstrapFuture = _bootstrap();
  }

  Future<void> _bootstrap() async {
    final categories = await _repository.fetchCategories();
    final tags = await _repository.fetchTags();
    final featured = await _repository.fetchFeaturedPets();
    if (!mounted) return;
    setState(() {
      _categories = categories;
      _tags = tags;
      _featured = featured;
    });
    await _loadPets();
  }

  Future<void> _loadPets() async {
    final future = _repository.fetchPets(
      category: _selectedCategory?.slug,
      query: _searchTerm.isEmpty ? null : _searchTerm,
    );
    if (!mounted) return;
    setState(() {
      _petsFuture = future;
    });
    await future;
  }

  void _onCategorySelected(Category? category) {
    setState(() {
      _selectedCategory = _selectedCategory?.id == category?.id
          ? null
          : category;
    });
    _loadPets();
  }

  void _onSearchChanged(String value) {
    _searchTerm = value;
    _loadPets();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: _buildBottomNav(),
      body: SafeArea(
        child: FutureBuilder<void>(
          future: _bootstrapFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            return RefreshIndicator(
              onRefresh: () async {
                await _bootstrap();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context),
                    const SizedBox(height: 20),
                    _buildSearchBar(),
                    const SizedBox(height: 20),
                    _buildCategoryRow(),
                    const SizedBox(height: 20),
                    _buildFeaturedCarousel(),
                    const SizedBox(height: 20),
                    Text(
                      'Popular Tags',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildTagsRow(),
                    const SizedBox(height: 20),
                    _buildPetListSection(),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hi, Justine 🐾',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              'Good morning',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: CachedNetworkImage(
            imageUrl:
                'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=200',
            width: 56,
            height: 56,
            fit: BoxFit.cover,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      onChanged: _onSearchChanged,
      decoration: InputDecoration(
        hintText: 'Search by breed, size, or name',
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildCategoryRow() {
    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          return CategoryChip(
            category: category,
            selected: _selectedCategory?.id == category.id,
            onTap: () => _onCategorySelected(category),
          );
        },
      ),
    );
  }

  Widget _buildFeaturedCarousel() {
    if (_featured.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 360,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _featured.length,
        itemBuilder: (context, index) {
          final pet = _featured[index];
          return PetCard(pet: pet, onTap: () => _openDetail(pet));
        },
      ),
    );
  }

  Widget _buildTagsRow() {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _tags.length,
        itemBuilder: (context, index) {
          return TagChip(tag: _tags[index]);
        },
      ),
    );
  }

  Widget _buildPetListSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nearby Friends',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        FutureBuilder<List<Pet>>(
          future: _petsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final pets = snapshot.data ?? const [];
            if (pets.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Text('No pets found. Try a different filter.'),
              );
            }
            return Column(
              children: pets
                  .map(
                    (pet) =>
                        _PetListTile(pet: pet, onTap: () => _openDetail(pet)),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.home_filled, color: AppColors.primary),
          ),
          IconButton(onPressed: () {}, icon: const Icon(Icons.favorite_border)),
          PawButton(onPressed: () {}),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.chat_bubble_outline),
          ),
          IconButton(onPressed: () {}, icon: const Icon(Icons.person_outline)),
        ],
      ),
    );
  }

  void _openDetail(Pet pet) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PetDetailScreen(petId: pet.id, initialPet: pet),
      ),
    );
  }
}

class _PetListTile extends StatelessWidget {
  const _PetListTile({required this.pet, required this.onTap});

  final Pet pet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Hero(
            tag: 'pet-${pet.id}',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: CachedNetworkImage(
                imageUrl: pet.coverImage,
                width: 90,
                height: 90,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pet.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${pet.category.name} · ${pet.sex}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  pet.temperament,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onTap,
            icon: const Icon(Icons.arrow_forward_ios, size: 16),
          ),
        ],
      ),
    );
  }
}
