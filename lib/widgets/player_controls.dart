import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../providers/audio_provider.dart';
import '../utils/constants.dart';

class PlayerControls extends StatelessWidget {
  final AudioProvider provider;

  const PlayerControls({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              tooltip: 'Shuffle',
              icon: Icon(
                Icons.shuffle,
                color: provider.isShuffleEnabled
                    ? AppColors.primary
                    : AppColors.mutedText,
              ),
              onPressed: provider.toggleShuffle,
            ),
            const SizedBox(width: 56),
            IconButton(
              tooltip: 'Repeat',
              icon: Icon(_repeatIcon, color: _repeatColor),
              onPressed: provider.toggleRepeat,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              tooltip: 'Previous',
              icon: const Icon(
                Icons.skip_previous,
                color: AppColors.text,
                size: 40,
              ),
              onPressed: provider.previous,
            ),
            StreamBuilder<bool>(
              stream: provider.playingStream,
              builder: (context, snapshot) {
                final isPlaying = snapshot.data ?? false;
                return SizedBox.square(
                  dimension: 72,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.text,
                      shape: const CircleBorder(),
                      padding: EdgeInsets.zero,
                    ),
                    onPressed: provider.playPause,
                    child: Icon(
                      isPlaying ? Icons.pause : Icons.play_arrow,
                      size: 42,
                    ),
                  ),
                );
              },
            ),
            IconButton(
              tooltip: 'Next',
              icon: const Icon(
                Icons.skip_next,
                color: AppColors.text,
                size: 40,
              ),
              onPressed: provider.next,
            ),
          ],
        ),
      ],
    );
  }

  IconData get _repeatIcon {
    return provider.loopMode == LoopMode.one ? Icons.repeat_one : Icons.repeat;
  }

  Color get _repeatColor {
    return provider.loopMode == LoopMode.off
        ? AppColors.mutedText
        : AppColors.primary;
  }
}
