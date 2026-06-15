/// Anime model — mirrors the subset of fields we use from the Jikan v4 API.
class Anime {
  final int malId;
  final String title;
  final String? titleEnglish;
  final String imageUrl;
  final String largeImageUrl;
  final double? score;
  final int? scoredBy;
  final int? episodes;
  final String? status;
  final String? type;
  final String? synopsis;
  final String? duration;
  final String? trailerYoutubeId;
  final List<String> genres;
  final List<String> studios;

  Anime({
    required this.malId,
    required this.title,
    required this.imageUrl,
    required this.largeImageUrl,
    this.titleEnglish,
    this.score,
    this.scoredBy,
    this.episodes,
    this.status,
    this.type,
    this.synopsis,
    this.duration,
    this.trailerYoutubeId,
    this.genres = const [],
    this.studios = const [],
  });

  /// Build from Jikan JSON. Jikan returns webp + jpg; prefer webp large.
  factory Anime.fromJson(Map<String, dynamic> json) {
    final images = json['images'] as Map<String, dynamic>? ?? {};
    final webp = images['webp'] as Map<String, dynamic>? ?? {};
    final jpg = images['jpg'] as Map<String, dynamic>? ?? {};
    final trailer = json['trailer'] as Map<String, dynamic>?;

    return Anime(
      malId: json['mal_id'] as int,
      title: json['title'] as String? ?? 'Untitled',
      titleEnglish: json['title_english'] as String?,
      imageUrl: (webp['image_url'] ?? jpg['image_url'] ?? '') as String,
      largeImageUrl:
          (webp['large_image_url'] ?? jpg['large_image_url'] ?? '') as String,
      score: (json['score'] as num?)?.toDouble(),
      scoredBy: json['scored_by'] as int?,
      episodes: json['episodes'] as int?,
      status: json['status'] as String?,
      type: json['type'] as String?,
      synopsis: json['synopsis'] as String?,
      duration: json['duration'] as String?,
      trailerYoutubeId: trailer?['youtube_id'] as String?,
      genres: ((json['genres'] as List?) ?? [])
          .map((g) => g['name'] as String)
          .toList(),
      studios: ((json['studios'] as List?) ?? [])
          .map((s) => s['name'] as String)
          .toList(),
    );
  }

  /// Minimal JSON used to persist favorites in shared_preferences.
  Map<String, dynamic> toStorageJson() => {
        'mal_id': malId,
        'title': title,
        'images': {
          'webp': {'image_url': imageUrl, 'large_image_url': largeImageUrl},
          'jpg': {'image_url': imageUrl, 'large_image_url': largeImageUrl},
        },
        'score': score,
        'type': type,
        'episodes': episodes,
      };
}
