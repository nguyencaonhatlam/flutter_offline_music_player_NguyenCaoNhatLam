import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/song_model.dart';

class PlaylistService {
  static const Set<String> _supportedExtensions = {
    '.mp3',
    '.m4a',
    '.aac',
    '.wav',
    '.flac',
    '.ogg',
  };

  Future<List<SongModel>> getAllSongs() async {
    final directories = await _candidateDirectories();
    final songs = <SongModel>[];
    final seenPaths = <String>{};

    for (final directory in directories) {
      if (!await directory.exists()) {
        continue;
      }

      try {
        await for (final entity in directory.list(
          recursive: true,
          followLinks: false,
        )) {
          if (entity is! File || !_isAudioFile(entity.path)) {
            continue;
          }

          final normalizedPath = entity.path.toLowerCase();
          if (!seenPaths.add(normalizedPath)) {
            continue;
          }

          final stat = await entity.stat();
          songs.add(
            SongModel(
              id: entity.path,
              title: _titleFromPath(entity.path),
              artist: 'Unknown Artist',
              filePath: entity.path,
              fileSize: stat.size,
            ),
          );
        }
      } on FileSystemException {
        // Some public folders can be unavailable depending on Android version.
      }
    }

    songs.sort((left, right) {
      return left.title.toLowerCase().compareTo(right.title.toLowerCase());
    });
    return songs;
  }

  Future<List<SongModel>> getSongsByArtist(String artist) async {
    final songs = await getAllSongs();
    return songs.where((song) => song.artist == artist).toList();
  }

  Future<List<SongModel>> getSongsByAlbum(String album) async {
    final songs = await getAllSongs();
    return songs.where((song) => song.album == album).toList();
  }

  Future<List<SongModel>> searchSongs(String query) async {
    final songs = await getAllSongs();
    final lowerQuery = query.trim().toLowerCase();
    if (lowerQuery.isEmpty) {
      return songs;
    }

    return songs.where((song) {
      return song.title.toLowerCase().contains(lowerQuery) ||
          song.artist.toLowerCase().contains(lowerQuery) ||
          (song.album?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  Future<List<Directory>> _candidateDirectories() async {
    final directories = <Directory>[];

    if (Platform.isAndroid) {
      directories.addAll([
        Directory('/storage/emulated/0/Music'),
        Directory('/storage/emulated/0/Download'),
        Directory('/storage/emulated/0/Audio'),
      ]);
    }

    final musicDirectories = await getExternalStorageDirectories(
      type: StorageDirectory.music,
    );
    if (musicDirectories != null) {
      directories.addAll(musicDirectories);
    }

    final documentsDirectory = await getApplicationDocumentsDirectory();
    directories.add(documentsDirectory);

    final seen = <String>{};
    return directories.where((directory) => seen.add(directory.path)).toList();
  }

  bool _isAudioFile(String path) {
    final lowerPath = path.toLowerCase();
    return _supportedExtensions.any(lowerPath.endsWith);
  }

  String _titleFromPath(String path) {
    final fileName = path.split(Platform.pathSeparator).last;
    final dotIndex = fileName.lastIndexOf('.');
    final rawName = dotIndex <= 0 ? fileName : fileName.substring(0, dotIndex);
    return rawName.replaceAll(RegExp(r'[_-]+'), ' ').trim();
  }
}
