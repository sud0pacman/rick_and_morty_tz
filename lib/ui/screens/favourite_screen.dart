import 'package:flutter/material.dart';
import 'package:rick_and_morty/models/character_model.dart';
import 'package:rick_and_morty/services/storage/storage_service.dart';
import 'package:rick_and_morty/ui/widgets/character_card.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Character> _favoriteCharacters = [];
  String _sortBy = 'name';

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final favorites = await StorageService.getFavorites();
    final allCharacters = await StorageService.getCharacters();
    
    setState(() {
      _favoriteCharacters = allCharacters
          .where((c) => favorites.contains(c.id))
          .toList();
      _sortCharacters();
    });
  }

  void _sortCharacters() {
    setState(() {
      if (_sortBy == 'name') {
        _favoriteCharacters.sort((a, b) => a.name.compareTo(b.name));
      } else if (_sortBy == 'status') {
        _favoriteCharacters.sort((a, b) => a.status.compareTo(b.status));
      } else if (_sortBy == 'species') {
        _favoriteCharacters.sort((a, b) => a.species.compareTo(b.species));
      }
    });
  }

  Future<void> _removeFavorite(int id) async {
    await StorageService.removeFavorite(id);
    await _loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            onSelected: (value) {
              setState(() => _sortBy = value);
              _sortCharacters();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'name', child: Text('Sort by Name')),
              const PopupMenuItem(value: 'status', child: Text('Sort by Status')),
              const PopupMenuItem(value: 'species', child: Text('Sort by Species')),
            ],
          ),
        ],
      ),
      body: _favoriteCharacters.isEmpty
          ? const Center(
              child: Text(
                'No favorites yet',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: _favoriteCharacters.length,
              itemBuilder: (context, index) {
                final character = _favoriteCharacters[index];
                return CharacterCard(
                  character: character,
                  isFavorite: true,
                  onFavoriteToggle: () => _removeFavorite(character.id),
                );
              },
            ),
    );
  }
}
