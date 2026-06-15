import 'dart:async';
import 'package:flutter/material.dart';

import '../models/anime.dart';
import '../services/jikan_service.dart';
import '../widgets/anime_card.dart';

/// Search — debounced TextField → Jikan search → grid results.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  final _api = JikanService();
  Timer? _debounce;
  Future<List<Anime>>? _future;
  String _query = '';

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      setState(() {
        _query = value.trim();
        _future = _query.length >= 2 ? _api.search(_query) : null;
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Search',
                  style: TextStyle(
                      fontSize: 26, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text('Find any anime by title',
                  style: TextStyle(color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                onChanged: _onChanged,
                autofocus: true,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: "Try 'Naruto', 'Frieren', 'Jujutsu Kaisen'...",
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(child: _results()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _results() {
    if (_query.length < 2) {
      return const Center(
        child: Text('Type at least 2 characters to start searching.',
            style: TextStyle(color: Colors.grey)),
      );
    }
    return FutureBuilder<List<Anime>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snap.data ?? [];
        if (items.isEmpty) {
          return Center(
              child: Text('No anime found for "$_query".',
                  style: const TextStyle(color: Colors.grey)));
        }
        return GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 14,
            childAspectRatio: 0.55,
          ),
          itemCount: items.length,
          itemBuilder: (_, i) => AnimeCard(anime: items[i]),
        );
      },
    );
  }
}
