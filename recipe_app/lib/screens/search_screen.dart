import 'package:flutter/material.dart';
import '../services/spotify_api_service.dart';
import '../models/search_type.dart';
import '../widgets/song_tile.dart'; // Contains SearchResultTile
import 'artist_detail_screen.dart';
import 'album_detail_screen.dart';
import 'player_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _api = SpotifyApiService();
  final _controller = TextEditingController();

  SearchType _selectedType = SearchType.track;
  List<dynamic> _results = [];
  bool _loading = false;

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.isEmpty) {
      setState(() => _results = []);
      return;
    }

    setState(() => _loading = true);

    try {
      final data = await _api.search(query, _selectedType);
      setState(() => _results = data);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _loading = false);
    }
  }

  String _getImage(dynamic item) {
    if (item['images'] != null && item['images'].isNotEmpty) {
      return item['images'][0]['url'] ?? '';
    }
    if (item['album']?['images'] != null &&
        item['album']['images'].isNotEmpty) {
      return item['album']['images'][0]['url'] ?? '';
    }
    return '';
  }

  String _getTitle(dynamic item) => item['name'] ?? 'Unknown';

  String _getSubtitle(dynamic item) {
    switch (_selectedType) {
      case SearchType.track:
        final artists = item['artists'] as List<dynamic>?;
        return artists?.isNotEmpty == true
            ? artists![0]['name']
            : 'Unknown Artist';
      case SearchType.artist:
        return 'Artist';
      case SearchType.album:
        final artists = item['artists'] as List<dynamic>?;
        return artists?.isNotEmpty == true
            ? artists![0]['name']
            : 'Unknown Artist';
      case SearchType.playlist:
        return item['owner']?['display_name'] ?? 'Playlist';
    }
  }

  Widget _category(String label, SearchType type) {
    final selected = _selectedType == type;
    return GestureDetector(
      onTap: () {
        if (_selectedType != type) {
          setState(() {
            _selectedType = type;
            _results = []; // Clear previous results
          });
        }
        if (_controller.text.trim().isNotEmpty) {
          _search();
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.green : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white24),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.black : Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    if (_loading) return const SizedBox();

    if (_controller.text.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Search for songs, artists, or albums',
            style: TextStyle(color: Colors.white54, fontSize: 18),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Center(
      child: Text(
        'No ${_selectedType.name}s found for "${_controller.text}"',
        style: const TextStyle(color: Colors.white54, fontSize: 16),
        textAlign: TextAlign.center,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rhythmo'),
        backgroundColor: Colors.green,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Search...',
                filled: true,
                fillColor: Colors.grey[900],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _search,
                ),
              ),
              onSubmitted: (_) => _search(),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _category('Songs', SearchType.track),
                _category('Artists', SearchType.artist),
                _category('Albums', SearchType.album),
              ],
            ),
          ),

          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _results.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    itemCount: _results.length,
                    itemBuilder: (context, index) {
                      final item = _results[index];

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            if (_selectedType == SearchType.track) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PlayerScreen(
                                    tracks: _results,
                                    initialIndex: index,
                                  ),
                                ),
                              );
                            } else if (_selectedType == SearchType.artist) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ArtistAlbumsScreen(artist: item),
                                ),
                              );
                            } else if (_selectedType == SearchType.album) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      AlbumDetailScreen(album: item),
                                ),
                              );
                            }
                            // Playlists can be extended later if needed
                          },
                          child: SearchResultTile(
                            imageUrl: _getImage(item),
                            title: _getTitle(item),
                            subtitle: _getSubtitle(item),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
