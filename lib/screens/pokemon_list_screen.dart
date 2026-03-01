import 'package:flutter/material.dart';

import '../data/pokemon_repository.dart';
import '../models/pokemon.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/pokemon_tile.dart';
import 'pokemon_detail_screen.dart';

class PokemonListScreen extends StatefulWidget {
  const PokemonListScreen({super.key});

  @override
  State<PokemonListScreen> createState() => _PokemonListScreenState();
}

class _PokemonListScreenState extends State<PokemonListScreen> {
  final PokemonRepository _repo = PokemonRepository.create();

  final List<Pokemon> _all = [];
  List<Pokemon> _visible = [];

  bool _loading = true;
  String? _error;

  int _offset = 0;
  final int _limit = 30;
  bool _loadingMore = false;

  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    _offset = 0;
    _all.clear();
    _visible = [];
    await _loadPage(reset: true);
  }

  Future<void> _loadPage({required bool reset}) async {
    try {
      setState(() {
        _loading = reset;
        _error = null;
      });

      final page = await _repo.fetchPokemonPage(limit: _limit, offset: _offset);
      _all.addAll(page);
      _offset += _limit;

      _applyFilter();

      setState(() {
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _applyFilter() {
    if (_query.trim().isEmpty) {
      _visible = List.of(_all);
      return;
    }
    final q = _query.toLowerCase();
    _visible = _all.where((p) => p.name.toLowerCase().contains(q)).toList();
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _loading || _error != null) return;

    setState(() => _loadingMore = true);
    try {
      final page = await _repo.fetchPokemonPage(limit: _limit, offset: _offset);
      _all.addAll(page);
      _offset += _limit;
      _applyFilter();
    } catch (_) {
      // ignore load-more errors silently or show snackbar
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Failed to load more')));
      }
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lab 5 - Advanced (Dio + Repo)'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadInitial),
        ],
      ),
      body: _loading
          ? const LoadingView(message: 'Loading Pokémon...')
          : _error != null
          ? ErrorView(message: _error!, onRetry: _loadInitial)
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Search Pokémon...',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) {
                      setState(() {
                        _query = v;
                        _applyFilter();
                      });
                    },
                  ),
                ),
                Expanded(
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (sn) {
                      if (sn.metrics.pixels >=
                          sn.metrics.maxScrollExtent - 200) {
                        _loadMore();
                      }
                      return false;
                    },
                    child: RefreshIndicator(
                      onRefresh: _loadInitial,
                      child: ListView.builder(
                        itemCount: _visible.length + (_loadingMore ? 1 : 0),
                        itemBuilder: (_, i) {
                          if (_loadingMore && i == _visible.length) {
                            return const Padding(
                              padding: EdgeInsets.all(16),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }

                          final p = _visible[i];
                          return PokemonTile(
                            pokemon: p,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PokemonDetailScreen(
                                    pokemon: p,
                                    repo: _repo,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
