import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pokemon_info.dart';

class PokeApiService {
  static const String _baseUrl = 'https://pokeapi.co/api/v2';

  final http.Client _client;
  final Map<String, PokemonInfo> _cache = {};

  PokeApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<PokemonInfo> fetchPokemon(String nameOrId) async {
    final clean = nameOrId.trim().toLowerCase();
    if (clean.isEmpty) {
      throw Exception('Nom ou ID Pokémon vide.');
    }

    if (_cache.containsKey(clean)) {
      return _cache[clean]!;
    }

    final uri = Uri.parse('$_baseUrl/pokemon/$clean');
    final response = await _client.get(uri);

    if (response.statusCode == 404) {
      throw Exception('Pokémon "$clean" introuvable sur PokéAPI.');
    }
    if (response.statusCode != 200) {
      throw Exception('Erreur PokéAPI (${response.statusCode}).');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final pokemon = PokemonInfo.fromJson(data);
    _cache[clean] = pokemon;
    _cache[pokemon.id.toString()] = pokemon;
    return pokemon;
  }

  void dispose() {
    _client.close();
  }
}
