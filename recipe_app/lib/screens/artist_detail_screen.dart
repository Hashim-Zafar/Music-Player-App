import 'package:flutter/material.dart';
import '../services/spotify_api_service.dart';
import '../widgets/song_tile.dart';
import 'album_detail_screen.dart';

class ArtistAlbumsScreen extends StatefulWidget {
  final Map<String, dynamic> artist;

  const ArtistAlbumsScreen({super.key, required this.artist});

  @override
  State<ArtistAlbumsScreen> createState() => _ArtistAlbumsScreenState();
}

class _ArtistAlbumsScreenState extends State<ArtistAlbumsScreen> {
  final _api = SpotifyApiService();
  List<dynamic> _albums = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAlbums();
  }

  Future<void> _loadAlbums() async {
    try {
      final albums = await _api.getArtistAlbums(widget.artist['id']);
      setState(() {
        _albums = albums;
        _loading = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to load albums: $e')));
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final artistName = widget.artist['name'];

    return Scaffold(
      appBar: AppBar(
        title: Text("$artistName Albums"),
        backgroundColor: Colors.green,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _albums.isEmpty
          ? const Center(
              child: Text(
                'No albums found',
                style: TextStyle(color: Colors.white54),
              ),
            )
          : ListView.builder(
              itemCount: _albums.length,
              itemBuilder: (context, index) {
                final album = _albums[index];
                final imageUrl = album['images']?.isNotEmpty == true
                    ? album['images'][0]['url']
                    : '';

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AlbumDetailScreen(album: album),
                        ),
                      );
                    },
                    child: SearchResultTile(
                      imageUrl: imageUrl,
                      title: album['name'],
                      subtitle:
                          album['release_date']?.substring(0, 4) ?? 'Album',
                    ),
                  ),
                );
              },
            ),
    );
  }
}
