import 'package:flutter/material.dart';
import '../services/spotify_api_service.dart';
import '../widgets/song_tile.dart';
import 'player_screen.dart';

class AlbumDetailScreen extends StatefulWidget {
  final Map<String, dynamic> album;

  const AlbumDetailScreen({super.key, required this.album});

  @override
  State<AlbumDetailScreen> createState() => _AlbumDetailScreenState();
}

class _AlbumDetailScreenState extends State<AlbumDetailScreen> {
  final _api = SpotifyApiService();
  List<dynamic> _tracks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTracks();
  }

  Future<void> _loadTracks() async {
    try {
      final tracks = await _api.getAlbumTracks(widget.album['id']);
      setState(() {
        _tracks = tracks;
        _loading = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to load tracks: $e')));
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final albumName = widget.album['name'];
    final artistName = widget.album['artists']?[0]['name'] ?? 'Unknown Artist';
    final coverUrl = widget.album['images']?.isNotEmpty == true
        ? widget.album['images'][0]['url']
        : '';

    return Scaffold(
      appBar: AppBar(title: Text(albumName), backgroundColor: Colors.green),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _tracks.isEmpty
          ? const Center(
              child: Text(
                'No tracks found',
                style: TextStyle(color: Colors.white54),
              ),
            )
          : ListView.builder(
              itemCount: _tracks.length,
              itemBuilder: (context, index) {
                final track = _tracks[index];
                final trackNumber = track['track_number'].toString();

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: InkWell(
                    // Add this InkWell for navigation
                    borderRadius: BorderRadius.circular(12),
                    // Inside ListView.builder's InkWell
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PlayerScreen(
                            tracks: _tracks,
                            initialIndex: index,
                          ),
                        ),
                      );
                    },
                    child: SearchResultTile(
                      imageUrl: coverUrl,
                      title: track['name'],
                      subtitle: '$trackNumber • $artistName',
                    ),
                  ),
                );
              },
            ),
    );
  }
}
