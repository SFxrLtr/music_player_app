import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'settings_page.dart';

class MusicPlayer extends StatefulWidget {
  const MusicPlayer({super.key});

  @override
  State<MusicPlayer> createState() => _MusicPlayerState();
}

class _MusicPlayerState extends State<MusicPlayer> {

  final AudioPlayer player = AudioPlayer();

  bool isLoading = false;
  bool audioLoaded = false;

  int themeIndex = 0;

  String searchText = '';
  String errorMessage = '';

  List<dynamic> searchResults = [];

  Map<String, dynamic>? selectedSong;

  List<List<Color>> themes = [
    [Color(0xFF6A11CB), Color(0xFF2575FC)],
    [Color(0xFFFF512F), Color(0xFFDD2476)],
    [Color(0xFF11998E), Color(0xFF38EF7D)],
    [Color(0xFF232526), Color(0xFF414345)],
    [Color(0xFFFF8008), Color(0xFFFFC837)],
  ];

  List<String> themeNames = [
    'Purple Blue',
    'Pink Sunset',
    'Ocean Green',
    'Dark Grey',
    'Golden',
  ];

  // Search the music API
  Future<void> searchSongs() async {

    if (searchText.isEmpty) {
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final url = Uri.https(
        'itunes.apple.com',
        '/search',
        {
          'term': searchText,
          'entity': 'song',
          'limit': '10',
          'country': 'US',
        },
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {

        final data = jsonDecode(response.body);

        setState(() {
          searchResults = data['results'];
          isLoading = false;
        });

      } else {
        setState(() {
          errorMessage = 'Could not get songs.';
          isLoading = false;
        });
      }

    } catch (error) {
      setState(() {
        errorMessage = 'Check your internet connection.';
        isLoading = false;
      });
    }
  }

  // Select and play a song preview
  Future<void> selectSong(int index) async {

    final song = Map<String, dynamic>.from(
      searchResults[index],
    );

    setState(() {
      selectedSong = song;
      audioLoaded = false;
      errorMessage = '';
    });

    final previewUrl = song['previewUrl'];

    if (previewUrl == null) {
      setState(() {
        errorMessage = 'No audio preview available.';
      });
      return;
    }

    try {
      await player.setUrl(previewUrl);
      audioLoaded = true;
      await player.play();

    } catch (error) {
      setState(() {
        errorMessage = 'Could not play this preview.';
      });
    }
  }

  // Play or pause
  Future<void> togglePlayback() async {

    if (!audioLoaded) {
      return;
    }

    if (player.playing) {
      await player.pause();
    } else {
      await player.play();
    }
  }

  // Next song
  void nextSong() {

    if (searchResults.isEmpty) {
      return;
    }

    int currentIndex = searchResults.indexOf(selectedSong);

    currentIndex++;

    if (currentIndex >= searchResults.length) {
      currentIndex = 0;
    }

    selectSong(currentIndex);
  }

  // Previous song
  void previousSong() {

    if (searchResults.isEmpty) {
      return;
    }

    int currentIndex = searchResults.indexOf(selectedSong);

    currentIndex--;

    if (currentIndex < 0) {
      currentIndex = searchResults.length - 1;
    }

    selectSong(currentIndex);
  }

  // Format song time
  String formatTime(Duration duration) {

    int minutes = duration.inMinutes;
    int seconds = duration.inSeconds % 60;

    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  // Open settings page
  void openSettings() {

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SettingsPage(
          selectedTheme: themeIndex,
          themeNames: themeNames,
          themes: themes,
          onThemeChanged: (index) {
            setState(() {
              themeIndex = index;
            });
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Container(
      width: double.infinity,
      height: double.infinity,

      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: themes[themeIndex],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),

      child: SingleChildScrollView(
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(25),

            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(25),
            ),

            child: Column(
              children: [

                // Heading and settings
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [

                    const Text(
                      'MY MUSIC PLAYER',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    IconButton(
                      onPressed: openSettings,
                      icon: const Icon(Icons.settings),
                      color: Colors.white,
                    ),

                  ],
                ),

                const SizedBox(height: 15),

                // Search bar
                TextField(
                  style: const TextStyle(color: Colors.white),

                  decoration: InputDecoration(
                    hintText: 'Search for a song...',
                    hintStyle: const TextStyle(
                      color: Colors.white70,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Colors.white,
                    ),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.15),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),

                  onChanged: (value) {
                    searchText = value;
                  },

                  onSubmitted: (value) {
                    searchSongs();
                  },
                ),

                const SizedBox(height: 10),

                ElevatedButton(
                  onPressed: searchSongs,
                  child: const Text('Search Songs'),
                ),

                if (isLoading)
                  const CircularProgressIndicator(
                    color: Colors.white,
                  ),

                const SizedBox(height: 20),

                // Album artwork
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: selectedSong != null
                      ? Image.network(
                          selectedSong!['artworkUrl100'] ?? '',
                          width: 230,
                          height: 230,
                          fit: BoxFit.cover,
                        )
                      : const Icon(
                          Icons.album,
                          size: 180,
                          color: Colors.white70,
                        ),
                ),

                const SizedBox(height: 20),

                // Song title
                Text(
                  selectedSong?['trackName'] ?? 'Choose a Song',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                // Artist
                Text(
                  selectedSong?['artistName'] ?? 'Search for music above',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),

                if (errorMessage.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Text(
                      errorMessage,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),

                const SizedBox(height: 20),

                // Actual playback progress
                StreamBuilder<Duration>(
                  stream: player.positionStream,
                  initialData: Duration.zero,
                  builder: (context, snapshot) {

                    final position = snapshot.data ?? Duration.zero;

                    final duration =
                        player.duration ?? const Duration(seconds: 30);

                    double maxValue =
                        duration.inMilliseconds.toDouble();

                    if (maxValue <= 0) {
                      maxValue = 30000;
                    }

                    double currentValue =
                        position.inMilliseconds.toDouble();

                    if (currentValue > maxValue) {
                      currentValue = maxValue;
                    }

                    return Column(
                      children: [

                        Slider(
                          value: currentValue,
                          min: 0,
                          max: maxValue,
                          onChanged: (value) {
                            player.seek(
                              Duration(
                                milliseconds: value.toInt(),
                              ),
                            );
                          },
                          activeColor: Colors.white,
                          inactiveColor: Colors.white30,
                        ),

                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              formatTime(position),
                              style: const TextStyle(
                                color: Colors.white70,
                              ),
                            ),
                            Text(
                              formatTime(duration),
                              style: const TextStyle(
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 15),

                // Music controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [

                    IconButton(
                      onPressed: previousSong,
                      icon: const Icon(Icons.skip_previous),
                      color: Colors.white,
                      iconSize: 40,
                    ),

                    StreamBuilder<bool>(
                      stream: player.playingStream,
                      initialData: false,
                      builder: (context, snapshot) {

                        bool playing = snapshot.data ?? false;

                        return IconButton(
                          onPressed: togglePlayback,
                          icon: Icon(
                            playing
                                ? Icons.pause_circle_filled
                                : Icons.play_circle_fill,
                          ),
                          color: Colors.white,
                          iconSize: 60,
                        );
                      },
                    ),

                    IconButton(
                      onPressed: nextSong,
                      icon: const Icon(Icons.skip_next),
                      color: Colors.white,
                      iconSize: 40,
                    ),

                  ],
                ),

                const SizedBox(height: 20),

                // Search results
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'SEARCH RESULTS',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: searchResults.length,

                  itemBuilder: (context, index) {

                    final song = searchResults[index];

                    return ListTile(
                      leading: Image.network(
                        song['artworkUrl100'] ?? '',
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                      ),

                      title: Text(
                        song['trackName'] ?? 'Unknown Song',
                        style: const TextStyle(
                          color: Colors.white,
                        ),
                      ),

                      subtitle: Text(
                        song['artistName'] ?? 'Unknown Artist',
                        style: const TextStyle(
                          color: Colors.white70,
                        ),
                      ),

                      trailing: const Icon(
                        Icons.play_arrow,
                        color: Colors.white,
                      ),

                      onTap: () {
                        selectSong(index);
                      },
                    );
                  },
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}
