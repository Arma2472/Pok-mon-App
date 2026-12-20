import 'package:flutter/material.dart';
import '../models/pokemon_info.dart';

class PokemonDetailScreen extends StatelessWidget {
  final PokemonInfo pokemon;

  const PokemonDetailScreen({super.key, required this.pokemon});

  @override
  Widget build(BuildContext context) {
    final displayName = pokemon.name.isEmpty
        ? ''
        : pokemon.name[0].toUpperCase() + pokemon.name.substring(1);

    return Scaffold(
      appBar: AppBar(
        title: Text('#${pokemon.id} $displayName'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (pokemon.spriteUrl.isNotEmpty)
            Center(
              child: Image.network(
                pokemon.spriteUrl,
                height: 220,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.catching_pokemon, size: 120),
              ),
            ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: pokemon.types
                .map(
                  (type) => Chip(
                    label: Text(type.toUpperCase()),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _Metric(label: 'Taille', value: '${pokemon.heightMeters} m'),
                  _Metric(label: 'Poids', value: '${pokemon.weightKg} kg'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Statistiques de base',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          ...pokemon.stats.map(
            (stat) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(stat.name.toUpperCase()),
                      Text('${stat.value}'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: (stat.value / 180).clamp(0.0, 1.0),
                    minHeight: 8,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;

  const _Metric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.titleLarge),
      ],
    );
  }
}
