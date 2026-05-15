import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/playback_state_model.dart';
import '../providers/audio_provider.dart';
import '../utils/color_extractor.dart';
import '../utils/constants.dart';
import '../widgets/album_art.dart';
import '../widgets/player_controls.dart';
import '../widgets/progress_bar.dart';

class NowPlayingScreen extends StatelessWidget {
  const NowPlayingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AudioProvider>(
      builder: (context, provider, child) {
        final song = provider.currentSong;
        final accent = song == null
            ? AppColors.primary
            : ColorExtractor.fallbackForTitle(song.title);

        return Scaffold(
          backgroundColor: AppColors.background,
          body: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  accent.withValues(alpha: 0.42),
                  AppColors.background,
                  AppColors.surfaceAlt,
                ],
                stops: const [0, 0.46, 1],
              ),
            ),
            child: SafeArea(
              child: song == null
                  ? const Center(
                child: Text(
                  'No song playing',
                  style: TextStyle(color: AppColors.text),
                ),
              )
                  : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          tooltip: 'Back',
                          icon: const Icon(
                            Icons.keyboard_arrow_down,
                            color: AppColors.text,
                            size: 34,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Column(
                          children: [
                            Text(
                              'PLAYING FROM',
                              style: TextStyle(
                                color: AppColors.mutedText,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Offline Library',
                              style: TextStyle(
                                color: AppColors.text,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          tooltip: 'Stop',
                          icon: const Icon(
                            Icons.stop_circle_outlined,
                            color: AppColors.text,
                          ),
                          onPressed: provider.stop,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final artSize = constraints.maxWidth
                            .clamp(252, 360)
                            .toDouble();
                        return SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(
                            24,
                            18,
                            24,
                            32,
                          ),
                          child: Column(
                            children: [
                              AlbumArt(song: song, size: artSize),
                              const SizedBox(height: 36),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  song.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.text,
                                    fontSize: 27,
                                    height: 1.08,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  song.album?.isNotEmpty ?? false
                                      ? '${song.artist} - ${song.album}'
                                      : song.artist,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.mutedText,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 28),
                              StreamBuilder<PlaybackStateModel>(
                                stream: provider.playbackStateStream,
                                builder: (context, snapshot) {
                                  final state = snapshot.data;
                                  return ProgressBar(
                                    position:
                                    state?.position ?? Duration.zero,
                                    duration:
                                    state?.duration ?? Duration.zero,
                                    onSeek: provider.seek,
                                  );
                                },
                              ),
                              const SizedBox(height: 24),
                              PlayerControls(provider: provider),
                              const SizedBox(height: 22),
                              _VolumeControl(provider: provider),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _VolumeControl extends StatelessWidget {
  final AudioProvider provider;

  const _VolumeControl({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: AppColors.text.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(23),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          const Icon(Icons.volume_down, color: AppColors.mutedText),
          Expanded(
            child: Slider(
              value: provider.volume,
              min: 0,
              max: 1,
              onChanged: provider.setVolume,
            ),
          ),
          const Icon(Icons.volume_up, color: AppColors.mutedText),
        ],
      ),
    );
  }
}
