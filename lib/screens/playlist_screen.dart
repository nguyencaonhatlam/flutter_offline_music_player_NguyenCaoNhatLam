import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/playlist_model.dart';
import '../models/song_model.dart';
import '../providers/audio_provider.dart';
import '../providers/playlist_provider.dart';
import '../utils/constants.dart';
import '../widgets/playlist_card.dart';
import '../widgets/song_tile.dart';

class PlaylistScreen extends StatelessWidget {
  final List<SongModel> songs;

  const PlaylistScreen({super.key, required this.songs});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlaylistProvider>(
      builder: (context, provider, child) {
        final recentlyPlayed = provider.recentlyPlayedSongs(songs);
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 22, 16, 20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF352848), AppColors.background],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.queue_music,
                            color: AppColors.text,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Your Playlists',
                                style: TextStyle(
                                  color: AppColors.text,
                                  fontSize: 28,
                                  height: 1,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Group songs for study, focus and chill time',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: AppColors.mutedText),
                              ),
                            ],
                          ),
                        ),
                        IconButton.filled(
                          tooltip: 'Create playlist',
                          icon: const Icon(Icons.add),
                          onPressed: () => _showCreateDialog(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _PlaylistStat(
                          label: '${provider.playlists.length} lists',
                        ),
                        _PlaylistStat(label: '${recentlyPlayed.length} recent'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (recentlyPlayed.isNotEmpty) ...[
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text(
                    'Recently played',
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              SliverList.builder(
                itemCount: recentlyPlayed.take(5).length,
                itemBuilder: (context, index) {
                  final song = recentlyPlayed[index];
                  return SongTile(
                    song: song,
                    onTap: () {
                      context.read<AudioProvider>().setPlaylist(
                        recentlyPlayed,
                        index,
                      );
                    },
                  );
                },
              ),
            ],
            if (provider.playlists.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyPlaylistState(),
              )
            else
              SliverList.builder(
                itemCount: provider.playlists.length,
                itemBuilder: (context, index) {
                  final playlist = provider.playlists[index];
                  return PlaylistCard(
                    playlist: playlist,
                    onTap: () =>
                        _showPlaylistDetails(context, provider, playlist),
                    onRename: () =>
                        _showRenameDialog(context, provider, playlist),
                    onDelete: () => provider.deletePlaylist(playlist.id),
                  );
                },
              ),
          ],
        );
      },
    );
  }

  Future<void> _showCreateDialog(BuildContext context) async {
    final controller = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('New playlist'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Playlist name'),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => Navigator.pop(context),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                await context.read<PlaylistProvider>().createPlaylist(
                  controller.text,
                );
                if (context.mounted) {
                  Navigator.pop(context);
                }
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showRenameDialog(
      BuildContext context,
      PlaylistProvider provider,
      PlaylistModel playlist,
      ) async {
    final controller = TextEditingController(text: playlist.name);
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Rename playlist'),
          content: TextField(controller: controller, autofocus: true),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                await provider.renamePlaylist(playlist.id, controller.text);
                if (context.mounted) {
                  Navigator.pop(context);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showPlaylistDetails(
      BuildContext context,
      PlaylistProvider provider,
      PlaylistModel playlist,
      ) {
    final playlistSongs = provider.songsForPlaylist(playlist, songs);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      showDragHandle: true,
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          minChildSize: 0.42,
          maxChildSize: 0.94,
          builder: (context, scrollController) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              playlist.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.text,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '${playlistSongs.length} songs',
                              style: const TextStyle(
                                color: AppColors.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: playlistSongs.isEmpty
                            ? null
                            : () {
                          context.read<AudioProvider>().setPlaylist(
                            playlistSongs,
                            0,
                          );
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Play'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: playlistSongs.isEmpty
                      ? const Center(
                    child: Text(
                      'No songs in this playlist yet',
                      style: TextStyle(color: AppColors.mutedText),
                    ),
                  )
                      : ListView.builder(
                    controller: scrollController,
                    itemCount: playlistSongs.length,
                    itemBuilder: (context, index) {
                      final song = playlistSongs[index];
                      return Dismissible(
                        key: ValueKey('${playlist.id}_${song.id}'),
                        background: Container(
                          color: AppColors.danger,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          child: const Icon(
                            Icons.delete,
                            color: AppColors.text,
                          ),
                        ),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) {
                          provider.removeSongFromPlaylist(
                            playlist.id,
                            song.id,
                          );
                        },
                        child: SongTile(
                          song: song,
                          onTap: () {
                            context.read<AudioProvider>().setPlaylist(
                              playlistSongs,
                              index,
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _PlaylistStat extends StatelessWidget {
  final String label;

  const _PlaylistStat({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.text.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(18),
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

class _EmptyPlaylistState extends StatelessWidget {
  const _EmptyPlaylistState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.queue_music, size: 72, color: AppColors.mutedText),
            SizedBox(height: 16),
            Text(
              'Create your first playlist',
              style: TextStyle(
                color: AppColors.text,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Use the add button above, then add songs from the music library.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.mutedText),
            ),
          ],
        ),
      ),
    );
  }
}
