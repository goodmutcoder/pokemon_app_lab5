import 'package:flutter/material.dart';
import '../data/pokemon_repository.dart';
import '../models/pokemon.dart';
import '../models/pokemon_detail.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';

class PokemonDetailScreen extends StatefulWidget {
  final Pokemon pokemon;
  final PokemonRepository repo;

  const PokemonDetailScreen({
    super.key,
    required this.pokemon,
    required this.repo,
  });

  @override
  State<PokemonDetailScreen> createState() => _PokemonDetailScreenState();
}

class _PokemonDetailScreenState extends State<PokemonDetailScreen> {
  PokemonDetail? _detail;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      setState(() {
        _loading = true;
        _error = null;
      });

      final d = await widget.repo.fetchPokemonDetail(widget.pokemon.id);

      setState(() {
        _detail = d;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pokemon;

    return Scaffold(
      appBar: AppBar(title: Text(p.name)),
      body: _loading
          ? const LoadingView(message: 'Loading details...')
          : _error != null
          ? ErrorView(message: _error!, onRetry: _load)
          : _buildBody(),
    );
  }

  Widget _buildBody() {
    final d = _detail!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(child: Image.network(widget.pokemon.imageUrl, height: 180)),
        const SizedBox(height: 16),
        Text('Types: ${d.types.join(", ")}'),
        const SizedBox(height: 8),
        Text('Height: ${d.heightMeters} m'),
        Text('Weight: ${d.weightKg} kg'),
        const SizedBox(height: 16),
        const Text('Sprites:', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            if (d.frontSprite != null)
              Image.network(d.frontSprite!, width: 96, height: 96),
            if (d.shinySprite != null)
              Image.network(d.shinySprite!, width: 96, height: 96),
          ],
        ),
      ],
    );
  }
}
