import 'package:flutter/material.dart';
import 'package:rick_and_morty/models/character_model.dart';
import 'package:rick_and_morty/services/api/api_service.dart';
import 'package:rick_and_morty/services/storage/storage_service.dart';
import 'package:rick_and_morty/ui/widgets/character_card.dart';

class CharactersListScreen extends StatefulWidget {
  const CharactersListScreen({super.key});

  @override
  State<CharactersListScreen> createState() => _CharactersListScreenState();
}

class _CharactersListScreenState extends State<CharactersListScreen> {
  List<Character> _characters = [];
  List<int> _favorites = [];
  int _currentPage = 1;
  bool _isLoading = false;
  bool _hasMore = true;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  Future<void> _loadInitialData() async {
    _favorites = await StorageService.getFavorites();
    final cached = await StorageService.getCharacters();
    
    if (cached.isNotEmpty) {
      setState(() => _characters = cached);
    }

    _loadMore();
  }

  Future<void> _loadMore() async {
    if (_isLoading || !_hasMore) return;

    setState(() => _isLoading = true);

    final newCharacters = await ApiService.fetchCharacters(_currentPage);
    
    if (newCharacters.isEmpty) {
      setState(() {
        _hasMore = false;
        _isLoading = false;
      });
      return;
    }

    await StorageService.saveCharacters(newCharacters);

    setState(() {
      _characters.addAll(newCharacters);
      _currentPage++;
      _isLoading = false;
    });
  }

  Future<void> _toggleFavorite(int id) async {
    if (_favorites.contains(id)) {
      await StorageService.removeFavorite(id);
      setState(() => _favorites.remove(id));
    } else {
      await StorageService.addFavorite(id);
      setState(() => _favorites.add(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rick and Morty Characters'),
        centerTitle: true,
      ),
      body: _characters.isEmpty && _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                setState(() {
                  _characters.clear();
                  _currentPage = 1;
                  _hasMore = true;
                });
                await _loadMore();
              },
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(8),
                itemCount: _characters.length + (_hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _characters.length) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  final character = _characters[index];
                  final isFavorite = _favorites.contains(character.id);

                  return CharacterCard(
                    character: character,
                    isFavorite: isFavorite,
                    onFavoriteToggle: () => _toggleFavorite(character.id),
                  );
                },
              ),
            ),
    );
  }
}
