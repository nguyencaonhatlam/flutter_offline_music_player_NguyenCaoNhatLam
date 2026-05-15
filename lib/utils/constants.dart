import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF1DB954);
  static const Color background = Color(0xFF191414);
  static const Color surface = Color(0xFF282828);
  static const Color surfaceAlt = Color(0xFF121212);
  static const Color surfaceSoft = Color(0xFF1F1F1F);
  static const Color text = Color(0xFFFFFFFF);
  static const Color mutedText = Color(0xFFB3B3B3);
  static const Color danger = Color(0xFFE53935);
}

class AppSpacing {
  static const double page = 16;
  static const double radius = 8;
  static const double miniPlayerHeight = 80;
}

class AppStrings {
  static const String appName = 'Offline Music Player';
}

enum SongSortOption { title, artist, album, duration }

extension SongSortOptionLabel on SongSortOption {
  String get label {
    switch (this) {
      case SongSortOption.title:
        return 'Title';
      case SongSortOption.artist:
        return 'Artist';
      case SongSortOption.album:
        return 'Album';
      case SongSortOption.duration:
        return 'Duration';
    }
  }
}
