import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../data/models/movie_model.dart';

final watchlistProvider =
    NotifierProvider<WatchlistNotifier, List<MovieModel>>(
  WatchlistNotifier.new,
);

class WatchlistNotifier extends Notifier<List<MovieModel>> {
  @override
  List<MovieModel> build() {
    final storage = ref.watch(localStorageProvider);
    final raw = storage.getWatchlistJson();
    if (raw == null || raw.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(MovieModel.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  bool contains(int movieId) => state.any((m) => m.id == movieId);

  Future<void> addToWatchlist(MovieModel movie) async {
    if (contains(movie.id)) return;
    final next = [movie, ...state];
    state = next;
    await _persist(next);
  }

  Future<void> removeFromWatchlist(int movieId) async {
    final next = state.where((m) => m.id != movieId).toList();
    state = next;
    await _persist(next);
  }

  Future<bool> toggleWatchlist(MovieModel movie) async {
    if (contains(movie.id)) {
      await removeFromWatchlist(movie.id);
      return false;
    } else {
      await addToWatchlist(movie);
      return true;
    }
  }

  Future<void> clearWatchlist() async {
    state = const [];
    await _persist(const []);
  }

  Future<void> _persist(List<MovieModel> movies) async {
    final encoded = jsonEncode(movies.map((m) => m.toJson()).toList());
    await ref.read(localStorageProvider).saveWatchlistJson(encoded);
  }
}
