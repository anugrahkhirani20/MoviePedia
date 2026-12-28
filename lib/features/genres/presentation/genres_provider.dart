import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../data/models/movie_model.dart';

final genresProvider = FutureProvider<List<GenreModel>>((ref) async {
  ref.watch(tokenRevisionProvider);
  return ref.watch(movieRepositoryProvider).getGenres();
});
