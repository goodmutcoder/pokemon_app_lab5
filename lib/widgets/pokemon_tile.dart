import 'package:flutter/material.dart';
import '../models/pokemon.dart';

class PokemonTile extends StatelessWidget {
  final Pokemon pokemon;
  final VoidCallback onTap;

  const PokemonTile({super.key, required this.pokemon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Image.network(pokemon.imageUrl, width: 48, height: 48),
      title: Text(pokemon.name),
      subtitle: Text('ID: ${pokemon.id}'),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
