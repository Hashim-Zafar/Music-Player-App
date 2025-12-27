// screens/player_screen.dart

import 'package:flutter/material.dart';

class PlayerScreen extends StatefulWidget {
  final List<dynamic> tracks;
  final int initialIndex;

  const PlayerScreen({
    super.key,
    required this.tracks,
    required this.initialIndex,
  });

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  late int currentIndex;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
  }

  Map<String, dynamic> get currentTrack => widget.tracks[currentIndex];

  void playPrevious() {
    if (currentIndex > 0) {
      setState(() {
        currentIndex--;
      });
    }
  }

  void playNext() {
    if (currentIndex < widget.tracks.length - 1) {
      setState(() {
        currentIndex++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final track = currentTrack;
    final String title = track['name'] ?? 'Unknown Track';
    final String artist = track['artists']?[0]['name'] ?? 'Unknown Artist';
    final String albumName = track['album']?['name'] ?? '';
    final String imageUrl = track['album']?['images']?.isNotEmpty == true
        ? track['album']['images'][0]['url']
        : '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Now Playing'),
        backgroundColor: Colors.green,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Scrollable top part
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                  child: Column(
                    children: [
                      // Album Art
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: imageUrl.isNotEmpty
                            ? Image.network(
                                imageUrl,
                                width: 300,
                                height: 300,
                                fit: BoxFit.cover,
                                loadingBuilder:
                                    (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return Container(
                                        width: 300,
                                        height: 300,
                                        color: Colors.grey[800],
                                        child: const Center(
                                          child: CircularProgressIndicator(
                                            color: Colors.green,
                                          ),
                                        ),
                                      );
                                    },
                                errorBuilder: (_, __, ___) => Container(
                                  width: 300,
                                  height: 300,
                                  color: Colors.grey[800],
                                  child: const Icon(
                                    Icons.album,
                                    size: 120,
                                    color: Colors.white54,
                                  ),
                                ),
                              )
                            : Container(
                                width: 300,
                                height: 300,
                                color: Colors.grey[800],
                                child: const Icon(
                                  Icons.music_note,
                                  size: 120,
                                  color: Colors.white54,
                                ),
                              ),
                      ),
                      const SizedBox(height: 40),

                      // Track Info
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        artist,
                        style: const TextStyle(
                          fontSize: 20,
                          color: Colors.white70,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (albumName.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          albumName,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white54,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                      const SizedBox(height: 60),
                    ],
                  ),
                ),
              ),
            ),

            // Fixed bottom controls
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFF121212),
                border: Border(top: BorderSide(color: Colors.white12)),
              ),
              child: Column(
                children: [
                  // Progress bar (mock)
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 4,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 0,
                      ),
                    ),
                    child: Slider(
                      value: 0.4,
                      activeColor: Colors.green,
                      inactiveColor: Colors.white24,
                      onChanged: null, // Disabled for mock
                    ),
                  ),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('1:23', style: TextStyle(color: Colors.white54)),
                      Text('3:45', style: TextStyle(color: Colors.white54)),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Playback controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.skip_previous, size: 48),
                        color: currentIndex > 0 ? Colors.white : Colors.white38,
                        onPressed: currentIndex > 0 ? playPrevious : null,
                      ),
                      const SizedBox(width: 32),
                      IconButton(
                        icon: const Icon(
                          Icons.play_circle_fill,
                          size: 80,
                          color: Colors.green,
                        ),
                        onPressed: () {
                          // In real app: toggle play/pause
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Play/Pause (Mock)')),
                          );
                        },
                      ),
                      const SizedBox(width: 32),
                      IconButton(
                        icon: const Icon(Icons.skip_next, size: 48),
                        color: currentIndex < widget.tracks.length - 1
                            ? Colors.white
                            : Colors.white38,
                        onPressed: currentIndex < widget.tracks.length - 1
                            ? playNext
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
