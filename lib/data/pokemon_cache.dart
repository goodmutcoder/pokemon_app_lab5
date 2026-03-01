import '../models/pokemon_detail.dart';

class PokemonCache {
  final Map<int, PokemonDetail> _detailCache = {};

  PokemonDetail? getDetail(int id) => _detailCache[id];

  void putDetail(PokemonDetail detail) {
    _detailCache[detail.id] = detail;
  }

  void clear() => _detailCache.clear();
}
