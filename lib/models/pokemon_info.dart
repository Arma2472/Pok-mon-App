class PokemonStat {
  final String name;
  final int value;

  const PokemonStat({required this.name, required this.value});
}

class PokemonInfo {
  final int id;
  final String name;
  final String spriteUrl;
  final List<String> types;
  final int heightDecimeters;
  final int weightHectograms;
  final List<PokemonStat> stats;

  const PokemonInfo({
    required this.id,
    required this.name,
    required this.spriteUrl,
    required this.types,
    required this.heightDecimeters,
    required this.weightHectograms,
    required this.stats,
  });

  factory PokemonInfo.fromJson(Map<String, dynamic> json) {
    final sprites = json['sprites'] as Map<String, dynamic>? ?? {};
    final other = sprites['other'] as Map<String, dynamic>? ?? {};
    final artwork = other['official-artwork'] as Map<String, dynamic>? ?? {};

    final spriteUrl = (artwork['front_default'] as String?) ??
        (sprites['front_default'] as String?) ??
        '';

    final types = (json['types'] as List<dynamic>? ?? [])
        .map((e) => (e['type']['name'] as String))
        .toList();

    final stats = (json['stats'] as List<dynamic>? ?? [])
        .map(
          (e) => PokemonStat(
            name: e['stat']['name'] as String,
            value: e['base_stat'] as int,
          ),
        )
        .toList();

    return PokemonInfo(
      id: json['id'] as int,
      name: json['name'] as String,
      spriteUrl: spriteUrl,
      types: types,
      heightDecimeters: json['height'] as int? ?? 0,
      weightHectograms: json['weight'] as int? ?? 0,
      stats: stats,
    );
  }

  double get heightMeters => heightDecimeters / 10.0;
  double get weightKg => weightHectograms / 10.0;
}
