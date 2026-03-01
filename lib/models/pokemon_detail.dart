class PokemonDetail {
  final int id;
  final String name;
  final int height;
  final int weight;
  final List<String> types;
  final String? frontSprite;
  final String? shinySprite;

  const PokemonDetail({
    required this.id,
    required this.name,
    required this.height,
    required this.weight,
    required this.types,
    required this.frontSprite,
    required this.shinySprite,
  });

  double get heightMeters => height / 10.0;
  double get weightKg => weight / 10.0;

  factory PokemonDetail.fromJson(Map<String, dynamic> json) {
    final typesJson = (json['types'] as List<dynamic>? ?? []);
    final types = typesJson
        .map(
          (t) =>
              ((t as Map<String, dynamic>)['type']
                      as Map<String, dynamic>)['name']
                  as String,
        )
        .toList();

    final sprites = (json['sprites'] as Map<String, dynamic>? ?? {});
    return PokemonDetail(
      id: json['id'] as int,
      name: json['name'] as String,
      height: json['height'] as int,
      weight: json['weight'] as int,
      types: types,
      frontSprite: sprites['front_default'] as String?,
      shinySprite: sprites['front_shiny'] as String?,
    );
  }
}
