import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/providers/app_providers.dart';

final recentSearchesProvider =
    NotifierProvider<RecentSearchesNotifier, List<String>>(
  RecentSearchesNotifier.new,
);

class RecentSearchesNotifier extends Notifier<List<String>> {
  @override
  List<String> build() {
    return ref.watch(localStorageProvider).getRecentSearches();
  }

  Future<void> addSearch(String query) async {
    final cleaned = query.trim();
    if (cleaned.length < 2) return;
    final next = [
      cleaned,
      ...state.where((q) => q.toLowerCase() != cleaned.toLowerCase()),
    ].take(AppConstants.maxRecentSearches).toList();
    state = next;
    await ref.read(localStorageProvider).saveRecentSearches(next);
  }

  Future<void> removeSearch(String query) async {
    final next = state.where((q) => q != query).toList();
    state = next;
    await ref.read(localStorageProvider).saveRecentSearches(next);
  }

  Future<void> clearAll() async {
    state = const [];
    await ref.read(localStorageProvider).saveRecentSearches(const []);
  }
}
