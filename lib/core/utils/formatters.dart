import 'package:intl/intl.dart';

class Formatters {
  const Formatters._();

  static final NumberFormat _currencyFormatter = NumberFormat.currency(
    locale: 'en_US',
    symbol: '\$',
    decimalDigits: 0,
  );

  static final DateFormat _displayDateFormatter = DateFormat('MMM d, yyyy');

  /// Extracts a 4-digit year string from an ISO date (`yyyy-MM-dd`).
  static String releaseYear(String? dateStr) {
    if (dateStr == null || dateStr.trim().isEmpty) return 'TBA';
    final trimmed = dateStr.trim();
    if (trimmed.length >= 4) return trimmed.substring(0, 4);
    return trimmed;
  }

  /// Formats an ISO date (`yyyy-MM-dd`) into a readable date like `May 14, 2024`.
  static String releaseDate(String? dateStr) {
    if (dateStr == null || dateStr.trim().isEmpty) return 'Unknown date';
    final parsed = DateTime.tryParse(dateStr.trim());
    if (parsed == null) return dateStr;
    return _displayDateFormatter.format(parsed);
  }

  /// Formats runtime in minutes to e.g. `2h 18m`.
  static String runtime(int? minutes) {
    if (minutes == null || minutes <= 0) return 'N/A';
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (hours == 0) return '${mins}m';
    if (mins == 0) return '${hours}h';
    return '${hours}h ${mins}m';
  }

  /// Formats budget or revenue into USD currency.
  static String currency(int? amount) {
    if (amount == null || amount <= 0) return 'N/A';
    return _currencyFormatter.format(amount);
  }

  /// Formats a TMDB vote average (`0.0 - 10.0`).
  static String rating(double value) {
    if (value <= 0) return 'NR';
    return value.toStringAsFixed(1);
  }

  /// Time-aware greeting for the Home screen.
  static String greeting([DateTime? now]) {
    final hour = (now ?? DateTime.now()).hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  /// Builds a YouTube watch URL from a video key.
  static String youtubeWatchUrl(String videoKey) =>
      'https://www.youtube.com/watch?v=$videoKey';

  /// Builds a YouTube thumbnail URL from a video key.
  static String youtubeThumbnailUrl(String videoKey) =>
      'https://img.youtube.com/vi/$videoKey/hqdefault.jpg';

  /// Builds a TMDB movie page URL for sharing.
  static String tmdbMovieUrl(int movieId) =>
      'https://www.themoviedb.org/movie/$movieId';
}
