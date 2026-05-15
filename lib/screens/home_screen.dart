import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/song_model.dart';
import '../providers/audio_provider.dart';
import '../providers/playlist_provider.dart';
import '../services/permission_service.dart';
import '../services/playlist_service.dart';
import '../utils/constants.dart';
import '../widgets/album_art.dart';
import '../widgets/mini_player.dart';
import '../widgets/song_tile.dart';
import 'playlist_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PlaylistService _playlistService = PlaylistService();
  final PermissionService _permissionService = PermissionService();
  final TextEditingController _searchController = TextEditingController();

  List<SongModel> _songs = [];
  bool _isLoading = true;
  bool _hasPermission = false;
  String? _errorMessage;
  String _query = '';
  int _selectedIndex = 0;
  SongSortOption _sortOption = SongSortOption.title;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initializeApp() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      _hasPermission = await _permissionService.hasPermissions();
      if (!_hasPermission) {
        _hasPermission = await _permissionService.requestMusicPermission();
      }

      if (_hasPermission) {
        await _loadSongs();
      }
    } catch (error) {
      _errorMessage = error.toString();
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadSongs() async {
    try {
      final songs = await _playlistService.getAllSongs();
      if (mounted) {
        setState(() => _songs = songs);
      }
    } catch (error) {
      if (mounted) {
        setState(() => _errorMessage = error.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final visibleSongs = _filteredAndSortedSongs();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: IndexedStack(
                index: _selectedIndex,
                children: [
                  _buildLibraryTab(visibleSongs),
                  PlaylistScreen(songs: _songs),
                  const SettingsScreen(),
                ],
              ),
            ),
            const MiniPlayer(),
            NavigationBar(
              height: 68,
              backgroundColor: AppColors.surfaceAlt,
              indicatorColor: AppColors.primary.withValues(alpha: 0.22),
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) {
                setState(() => _selectedIndex = index);
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.library_music_outlined),
                  selectedIcon: Icon(Icons.library_music),
                  label: 'Songs',
                ),
                NavigationDestination(
                  icon: Icon(Icons.queue_music_outlined),
                  selectedIcon: Icon(Icons.queue_music),
                  label: 'Playlists',
                ),
                NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings),
                  label: 'Settings',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLibraryTab(List<SongModel> visibleSongs) {
    final recentlyPlayed = context
        .watch<PlaylistProvider>()
        .recentlyPlayedSongs(_songs);

    return RefreshIndicator(
      onRefresh: _initializeApp,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLibraryHero(visibleSongs),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  child: _buildSearchField(),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: _buildSortRow(visibleSongs),
                ),
              ],
            ),
          ),
          if (_isLoading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (!_hasPermission)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _PermissionState(onRequest: _initializeApp),
            )
          else if (_errorMessage != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _ErrorState(
                  message: _errorMessage!,
                  onRetry: _initializeApp,
                ),
              )
            else if (visibleSongs.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _NoSongsState(
                    onRefresh: _initializeApp,
                    onOpenSettings: _permissionService.openSettings,
                  ),
                )
              else ...[
                  if (_query.trim().isEmpty && recentlyPlayed.isNotEmpty)
                    SliverToBoxAdapter(
                      child: _RecentlyPlayedShelf(
                        songs: recentlyPlayed.take(8).toList(),
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: _SectionHeader(
                      title: _query.trim().isEmpty ? 'All songs' : 'Search results',
                      subtitle: '${visibleSongs.length} tracks',
                    ),
                  ),
                  SliverList.builder(
                    itemCount: visibleSongs.length,
                    itemBuilder: (context, index) {
                      final song = visibleSongs[index];
                      return SongTile(
                        song: song,
                        onTap: () {
                          context.read<AudioProvider>().setPlaylist(
                            visibleSongs,
                            index,
                          );
                        },
                      );
                    },
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                ],
        ],
      ),
    );
  }

  Widget _buildLibraryHero(List<SongModel> visibleSongs) {
    final artistCount = _uniqueArtistCount();
    final albumCount = _uniqueAlbumCount();
    final totalMinutes = _totalMinutes();
    final canPlay = visibleSongs.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF244437), AppColors.background],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(Icons.graphic_eq, color: AppColors.text),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Offline library',
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Ready on this device',
                      style: TextStyle(color: AppColors.mutedText),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Refresh library',
                icon: const Icon(Icons.refresh),
                onPressed: _initializeApp,
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Your Music',
            style: TextStyle(
              color: AppColors.text,
              fontSize: 34,
              height: 1,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _StatPill(label: '${_songs.length} songs'),
              _StatPill(label: '$artistCount artists'),
              _StatPill(label: '$albumCount albums'),
              _StatPill(label: '$totalMinutes min'),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              FilledButton.icon(
                onPressed: canPlay
                    ? () => context.read<AudioProvider>().setPlaylist(
                  visibleSongs,
                  0,
                )
                    : null,
                icon: const Icon(Icons.play_arrow),
                label: const Text('Play all'),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: canPlay
                    ? () {
                  final index =
                      DateTime.now().millisecondsSinceEpoch %
                          visibleSongs.length;
                  context.read<AudioProvider>().setPlaylist(
                    visibleSongs,
                    index,
                  );
                }
                    : null,
                icon: const Icon(Icons.shuffle),
                label: const Text('Shuffle'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) => setState(() => _query = value),
      decoration: InputDecoration(
        hintText: 'Search songs, artists or albums',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _query.isEmpty
            ? null
            : IconButton(
          tooltip: 'Clear search',
          icon: const Icon(Icons.close),
          onPressed: () {
            _searchController.clear();
            setState(() => _query = '');
          },
        ),
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }

  Widget _buildSortRow(List<SongModel> visibleSongs) {
    return Row(
      children: [
        Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.surfaceSoft,
            borderRadius: BorderRadius.circular(18),
          ),
          alignment: Alignment.center,
          child: Text(
            '${visibleSongs.length} tracks',
            style: const TextStyle(color: AppColors.mutedText, fontSize: 13),
          ),
        ),
        const Spacer(),
        MenuAnchor(
          builder: (context, controller, child) {
            return TextButton.icon(
              onPressed: () {
                controller.isOpen ? controller.close() : controller.open();
              },
              icon: const Icon(Icons.sort),
              label: Text(_sortOption.label),
            );
          },
          menuChildren: [
            for (final option in SongSortOption.values)
              MenuItemButton(
                leadingIcon: _sortOption == option
                    ? const Icon(Icons.check)
                    : const SizedBox(width: 24),
                onPressed: () => setState(() => _sortOption = option),
                child: Text(option.label),
              ),
          ],
        ),
      ],
    );
  }

  List<SongModel> _filteredAndSortedSongs() {
    final lowerQuery = _query.trim().toLowerCase();
    final filtered = _songs.where((song) {
      if (lowerQuery.isEmpty) {
        return true;
      }

      return song.title.toLowerCase().contains(lowerQuery) ||
          song.artist.toLowerCase().contains(lowerQuery) ||
          (song.album?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();

    filtered.sort((left, right) {
      switch (_sortOption) {
        case SongSortOption.title:
          return left.title.toLowerCase().compareTo(right.title.toLowerCase());
        case SongSortOption.artist:
          return left.artist.toLowerCase().compareTo(
            right.artist.toLowerCase(),
          );
        case SongSortOption.album:
          return (left.album ?? '').toLowerCase().compareTo(
            (right.album ?? '').toLowerCase(),
          );
        case SongSortOption.duration:
          return (left.duration ?? Duration.zero).compareTo(
            right.duration ?? Duration.zero,
          );
      }
    });

    return filtered;
  }

  int _uniqueArtistCount() {
    return _songs
        .map((song) => song.artist)
        .where((artist) {
      return artist.trim().isNotEmpty && artist != 'Unknown Artist';
    })
        .toSet()
        .length;
  }

  int _uniqueAlbumCount() {
    return _songs
        .map((song) => song.album)
        .whereType<String>()
        .where((album) => album.trim().isNotEmpty)
        .toSet()
        .length;
  }

  int _totalMinutes() {
    final totalSeconds = _songs.fold<int>(0, (sum, song) {
      return sum + (song.duration?.inSeconds ?? 0);
    });
    return (totalSeconds / 60).round();
  }
}

class _StatPill extends StatelessWidget {
  final String label;

  const _StatPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.text.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.text.withValues(alpha: 0.08)),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.text,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(color: AppColors.mutedText, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _RecentlyPlayedShelf extends StatelessWidget {
  final List<SongModel> songs;

  const _RecentlyPlayedShelf({required this.songs});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: Text(
              'Recently played',
              style: TextStyle(
                color: AppColors.text,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: songs.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final song = songs[index];
                return SizedBox(
                  width: 124,
                  child: Material(
                    color: AppColors.surfaceSoft,
                    borderRadius: BorderRadius.circular(AppSpacing.radius),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppSpacing.radius),
                      onTap: () {
                        context.read<AudioProvider>().setPlaylist(songs, index);
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AlbumArt(song: song, size: 104, radius: 7),
                            const SizedBox(height: 8),
                            Text(
                              song.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.text,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              song.artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.mutedText,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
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

class _PermissionState extends StatelessWidget {
  final VoidCallback onRequest;

  const _PermissionState({required this.onRequest});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(48),
            ),
            child: const Icon(
              Icons.folder_special,
              size: 46,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Connect your music folder',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.text,
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Grant access to scan local audio stored on this device.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.mutedText),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onRequest,
            icon: const Icon(Icons.folder_open),
            label: const Text('Grant access'),
          ),
        ],
      ),
    );
  }
}

class _NoSongsState extends StatelessWidget {
  final VoidCallback onRefresh;
  final VoidCallback onOpenSettings;

  const _NoSongsState({required this.onRefresh, required this.onOpenSettings});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, Color(0xFF4FC3F7)],
              ),
              borderRadius: BorderRadius.circular(28),
            ),
            child: const Icon(
              Icons.library_music,
              size: 56,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'No local tracks yet',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.text,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add audio files to Music or Download, then refresh the library.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.mutedText),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh'),
              ),
              OutlinedButton.icon(
                onPressed: onOpenSettings,
                icon: const Icon(Icons.settings),
                label: const Text('Permissions'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 76, color: AppColors.danger),
          const SizedBox(height: 16),
          const Text(
            'Could not load music',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.text,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.mutedText),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}
