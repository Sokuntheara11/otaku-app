import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/anime.dart';
import '../providers/theme_provider.dart';
import '../services/jikan_service.dart';
import '../widgets/anime_card.dart';
import 'detail_screen.dart';

/// Home — hero (top #1), This Season grid, All-Time Top grid.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _api = JikanService();
  late Future<List<Anime>> _top;
  late Future<List<Anime>> _season;

  @override
  void initState() {
    super.initState();
    _top = _api.topAnime();
    _season = _api.seasonNow();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            setState(() {
              _top = _api.topAnime();
              _season = _api.seasonNow();
            });
            await Future.wait([_top, _season]);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              _header(context),
              const SizedBox(height: 16),
              _hero(),
              const SizedBox(height: 24),
              _section('This Season', _season),
              const SizedBox(height: 24),
              _section('All-Time Top', _top),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Discover Anime',
                style: TextStyle(
                    fontSize: 26, fontWeight: FontWeight.w800)),
            SizedBox(height: 4),
            Text('Top picks, fresh from MyAnimeList',
                style: TextStyle(fontSize: 13, color: Colors.grey)),
          ],
        ),
        IconButton(
          onPressed: () => context.read<ThemeProvider>().toggle(),
          icon: Icon(theme.isDark ? Icons.light_mode : Icons.dark_mode),
        ),
      ],
    );
  }

  /// Cinematic hero card — uses the #1 top anime.
  Widget _hero() {
    return FutureBuilder<List<Anime>>(
      future: _top,
      builder: (context, snap) {
        if (!snap.hasData || snap.data!.isEmpty) {
          return Container(
            height: 220,
            decoration: BoxDecoration(
              color: Colors.black12,
              borderRadius: BorderRadius.circular(24),
            ),
          );
        }
        final hero = snap.data!.first;
        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => DetailScreen(animeId: hero.malId)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              children: [
                CachedNetworkImage(
                  imageUrl: hero.largeImageUrl,
                  height: 240,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                Container(
                  height: 240,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Theme.of(context)
                            .scaffoldBackgroundColor
                            .withOpacity(0.95),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 20,
                  bottom: 20,
                  right: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('#1 TRENDING',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontSize: 11,
                            letterSpacing: 2,
                            fontWeight: FontWeight.w700,
                          )),
                      const SizedBox(height: 6),
                      Text(
                        hero.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${hero.type ?? ""} · ⭐ ${hero.score?.toStringAsFixed(2) ?? "—"} · ${hero.episodes ?? "?"} ep',
                        style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).hintColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _section(String title, Future<List<Anime>> future) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        FutureBuilder<List<Anime>>(
          future: future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const SizedBox(
                  height: 200,
                  child: Center(child: CircularProgressIndicator()));
            }
            if (snap.hasError) {
              return Text('Failed to load: ${snap.error}',
                  style: const TextStyle(color: Colors.redAccent));
            }
            final items = snap.data ?? [];
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 14,
                childAspectRatio: 0.55,
              ),
              itemCount: items.length,
              itemBuilder: (_, i) => AnimeCard(anime: items[i]),
            );
          },
        ),
      ],
    );
  }
}
