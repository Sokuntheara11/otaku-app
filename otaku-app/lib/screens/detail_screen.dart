import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/anime.dart';
import '../providers/favorites_provider.dart';
import '../services/jikan_service.dart';
import '../widgets/glass_container.dart';

/// Detail — poster header, stats row, synopsis, trailer button.
class DetailScreen extends StatefulWidget {
  final int animeId;
  const DetailScreen({super.key, required this.animeId});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Future<Anime> _future;

  @override
  void initState() {
    super.initState();
    _future = JikanService().details(widget.animeId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Anime>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final a = snap.data!;
          final favs = context.watch<FavoritesProvider>();
          final isFav = favs.isFavorite(a.malId);

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 360,
                pinned: true,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                leading: const BackButton(),
                actions: [
                  IconButton(
                    onPressed: () =>
                        context.read<FavoritesProvider>().toggle(a),
                    icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? Colors.pinkAccent : null,
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                          imageUrl: a.largeImageUrl, fit: BoxFit.cover),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Theme.of(context).scaffoldBackgroundColor,
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildListDelegate([
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.title,
                            style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800)),
                        if (a.titleEnglish != null &&
                            a.titleEnglish != a.title)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(a.titleEnglish!,
                                style: const TextStyle(
                                    color: Colors.grey)),
                          ),
                        const SizedBox(height: 12),
                        if (a.score != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withOpacity(0.15),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star,
                                    color: Colors.amber, size: 16),
                                const SizedBox(width: 6),
                                Text(
                                  '${a.score!.toStringAsFixed(2)}${a.scoredBy != null ? "  ·  ${a.scoredBy} votes" : ""}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: a.genres
                              .map((g) => Chip(
                                    label: Text(g,
                                        style:
                                            const TextStyle(fontSize: 11)),
                                    visualDensity:
                                        VisualDensity.compact,
                                  ))
                              .toList(),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _stat(Icons.tv, 'Type', a.type ?? '—'),
                            const SizedBox(width: 8),
                            _stat(Icons.event, 'Episodes',
                                a.episodes?.toString() ?? '—'),
                            const SizedBox(width: 8),
                            _stat(Icons.schedule, 'Duration',
                                (a.duration ?? '—').split('per').first),
                          ],
                        ),
                        const SizedBox(height: 20),
                        if (a.synopsis != null) ...[
                          GlassContainer(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                const Text('Synopsis',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700)),
                                const SizedBox(height: 8),
                                Text(a.synopsis!,
                                    style: const TextStyle(height: 1.5)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (a.trailerYoutubeId != null)
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () => launchUrl(
                                Uri.parse(
                                    'https://www.youtube.com/watch?v=${a.trailerYoutubeId}'),
                                mode: LaunchMode.externalApplication,
                              ),
                              icon:
                                  const Icon(Icons.play_circle_outline),
                              label: const Text('Watch Trailer'),
                            ),
                          ),
                        if (a.studios.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Text(
                              'Studio: ${a.studios.join(", ")}',
                              style:
                                  const TextStyle(color: Colors.grey),
                            ),
                          ),
                      ],
                    ),
                  ),
                ]),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _stat(IconData icon, String label, String value) {
    return Expanded(
      child: GlassContainer(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Icon(icon,
                size: 18,
                color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 4),
            Text(label,
                style: const TextStyle(
                    fontSize: 10,
                    letterSpacing: 1,
                    color: Colors.grey)),
            const SizedBox(height: 2),
            Text(value,
                style: const TextStyle(fontWeight: FontWeight.w700),
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
