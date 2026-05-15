import 'package:flutter/material.dart';

import '../models/playlist_model.dart';
import '../models/song_model.dart';
import '../services/storage_service.dart';

class PlaylistProvider extends ChangeNotifier {
  final StorageService _storageService;

  List<PlaylistModel> _playlists = [];
  List<String> _recentlyPlayedSongIds = [];
  bool _isLoading = true;

  PlaylistProvider(this._storageService) {
    loadPlaylists();
  }

  List<PlaylistModel> get playlists => List.unmodifiable(_playlists);
  List<String> get recentlyPlayedSongIds =>
      List.unmodifiable(_recentlyPlayedSongIds);
  bool get isLoading => _isLoading;

  Future<void> loadPlaylists() async {
    _isLoading = true;
    notifyListeners();
    _playlists = await _storageService.getPlaylists();
    _recentlyPlayedSongIds = await _storageService.getRecentlyPlayed();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> createPlaylist(String name) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      return;
    }

    _playlists = [..._playlists, PlaylistModel.create(trimmedName)];
    await _save();
  }

  Future<void> renamePlaylist(String playlistId, String newName) async {
    final trimmedName = newName.trim();
    if (trimmedName.isEmpty) {
      return;
    }

    _playlists = _playlists.map((playlist) {
      if (playlist.id != playlistId) {
        return playlist;
      }
      return playlist.copyWith(name: trimmedName);
    }).toList();

    await _save();
  }

  Future<void> deletePlaylist(String playlistId) async {
    _playlists = _playlists
        .where((playlist) => playlist.id != playlistId)
        .toList();
    await _save();
  }

  Future<void> addSongToPlaylist(String playlistId, SongModel song) async {
    _playlists = _playlists.map((playlist) {
      if (playlist.id != playlistId || playlist.songIds.contains(song.id)) {
        return playlist;
      }

      return playlist.copyWith(songIds: [...playlist.songIds, song.id]);
    }).toList();

    await _save();
  }

  Future<void> removeSongFromPlaylist(String playlistId, String songId) async {
    _playlists = _playlists.map((playlist) {
      if (playlist.id != playlistId) {
        return playlist;
      }

      return playlist.copyWith(
        songIds: playlist.songIds.where((id) => id != songId).toList(),
      );
    }).toList();

    await _save();
  }

  List<SongModel> songsForPlaylist(
      PlaylistModel playlist,
      List<SongModel> availableSongs,
      ) {
    final songById = {for (final song in availableSongs) song.id: song};
    return playlist.songIds
        .map((id) => songById[id])
        .whereType<SongModel>()
        .toList();
  }

  List<SongModel> recentlyPlayedSongs(List<SongModel> availableSongs) {
    final songById = {for (final song in availableSongs) song.id: song};
    return _recentlyPlayedSongIds
        .map((id) => songById[id])
        .whereType<SongModel>()
        .toList();
  }

  Future<void> _save() async {
    await _storageService.savePlaylists(_playlists);
    notifyListeners();
  }
}
