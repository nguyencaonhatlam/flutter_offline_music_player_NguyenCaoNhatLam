import 'dart:io';

import 'package:flutter/material.dart';

import '../models/song_model.dart';
import '../utils/color_extractor.dart';
import '../utils/constants.dart';

class AlbumArt extends StatelessWidget {
  final SongModel song;
  final double size;
  final double radius;

  const AlbumArt({
    super.key,
    required this.song,
    required this.size,
    this.radius = AppSpacing.radius,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ColorExtractor.fallbackForTitle(song.title),
            AppColors.surface,
          ],
        ),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.24),
            blurRadius: size * 0.16,
            offset: Offset(0, size * 0.06),
          ),
        ],
      ),
      child: Icon(
        Icons.music_note,
        color: AppColors.text.withValues(alpha: 0.78),
        size: size * 0.42,
      ),
    );

    if (song.albumArt != null && song.albumArt!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.file(
          File(song.albumArt!),
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => fallback,
        ),
      );
    }

    return fallback;
  }
}
