import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/card_ocr_service.dart';
import '../services/poke_api_service.dart';
import 'pokemon_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final PokeApiService _pokeApi = PokeApiService();
  final CardOcrService _ocrService = CardOcrService();
  final ImagePicker _picker = ImagePicker();

  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _searchController.dispose();
    _pokeApi.dispose();
    _ocrService.dispose();
    super.dispose();
  }

  Future<void> _lookupPokemon(String query) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final pokemon = await _pokeApi.fetchPokemon(query);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PokemonDetailScreen(pokemon: pokemon),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _scanCard(ImageSource source) async {
    setState(() => _error = null);
    final file = await _picker.pickImage(source: source, imageQuality: 85);
    if (file == null) return;

    setState(() => _isLoading = true);
    try {
      final candidate = await _ocrService.extractPokemonNameCandidate(file.path);
      if (candidate == null) {
        setState(() {
          _error = 'Aucun nom détecté sur la carte. Essaie une photo plus nette.';
          _isLoading = false;
        });
        return;
      }
      _searchController.text = candidate;
      await _lookupPokemon(candidate);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Erreur OCR : $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PokéScan')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: _lookupPokemon,
              decoration: InputDecoration(
                labelText: 'Nom anglais ou ID (ex: pikachu, 25)',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _isLoading
                      ? null
                      : () => _lookupPokemon(_searchController.text),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed:
                  _isLoading ? null : () => _scanCard(ImageSource.camera),
              icon: const Icon(Icons.camera_alt),
              label: const Text('Scanner une carte (Caméra)'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed:
                  _isLoading ? null : () => _scanCard(ImageSource.gallery),
              icon: const Icon(Icons.photo_library),
              label: const Text('Importer depuis la galerie'),
            ),
            const SizedBox(height: 24),
            if (_isLoading)
              const Center(child: CircularProgressIndicator()),
            if (_error != null)
              Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
