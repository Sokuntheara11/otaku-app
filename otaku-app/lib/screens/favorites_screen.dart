import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorites_provider.dart';
import '../widgets/anime_card.dart';

/// Favorites — local list from FavoritesProvider.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favs = context.watch<FavoritesProvider>();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Favorites',
                  style: TextStyle(
                      fontSize: 26, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('${favs.count} saved title${favs.count == 1 ? "" : "s"}',
                  style:
                      const TextStyle(color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 16),
              Expanded(
                child: favs.items.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.favorite_border,
                                size: 56, color: Colors.grey),
                            SizedBox(height: 12),
                            Text('No favorites yet.',
                                style: TextStyle(color: Colors.grey)),
                            SizedBox(height: 4),
                            Text(
                                'Tap the heart on any anime to save it here.',
                                style: TextStyle(
                                    color: Colors.grey, fontSize: 12)),
                          ],
                        ),
                      )
                    : GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 14,
                          childAspectRatio: 0.55,
                        ),
                        itemCount: favs.items.length,
                        itemBuilder: (_, i) =>
                            AnimeCard(anime: favs.items[i]),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
