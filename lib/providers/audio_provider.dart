import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../models/playback_state_model.dart';
import '../models/song_model.dart';
import '../services/audio_player_service.dart';
import '../services/storage_service.dart';

class AudioProvider extends ChangeNotifier {
  final AudioPlayerService _audioService;
  final StorageService _storageService;
  final Random _random = Random();

  StreamSubscription<PlayerState>? _playerStateSubscription;
  StreamSubscription<Duration>? _positionSubscription;

  List<SongModel> _playlist = [];
  int _currentIndex = 0;
  bool _isShuffleEnabled = false;
  LoopMode _loopMode = LoopMode.off;
  double _volume = 1;
  String? _errorMessage;

  AudioProvider(this._audioService, this._storageService) {
    _init();
    _playerStateSubscription = _audioService.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        _handleTrackCompleted();
      }
    });
    _positionSubscription = _audioService.positionStream.listen((position) {
      if (position.inSeconds % 5 == 0) {
        _storageService.saveLastPosition(position);
      }
    });
  }

  List<SongModel> get playlist => List.unmodifiable(_playlist);
  int get currentIndex => _currentIndex;
  SongModel? get currentSong =>
      _playlist.isEmpty ? null : _playlist[_currentIndex];
  bool get isShuffleEnabled => _isShuffleEnabled;
  LoopMode get loopMode => _loopMode;
  double get volume => _volume;
  String? get errorMessage => _errorMessage;

  Stream<Duration> get positionStream => _audioService.positionStream;
  Stream<Duration?> get durationStream => _audioService.durationStream;
  Stream<bool> get playingStream => _audioService.playingStream;
  Stream<PlaybackStateModel> get playbackStateStream =>
      _audioService.playbackStateStream;

  Future<void> _init() async {
    _isShuffleEnabled = await _storageService.getShuffleState();
    final savedRepeatMode = await _storageService.getRepeatMode();
    _loopMode =
    LoopMode.values[savedRepeatMode.clamp(0, LoopMode.values.length - 1)];
    _volume = await _storageService.getVolume();
    await _audioService.setLoopMode(_loopMode);
    await _audioService.setVolume(_volume);
    notifyListeners();
  }

  Future<void> setPlaylist(List<SongModel> songs, int startIndex) async {
    if (songs.isEmpty || startIndex < 0 || startIndex >= songs.length) {
      return;
    }

    _playlist = List<SongModel>.from(songs);
    await _playSongAtIndex(startIndex);
  }

  Future<void> _playSongAtIndex(int index) async {
    if (index < 0 || index >= _playlist.length) {
      return;
    }

    _currentIndex = index;
    final song = _playlist[index];
    _errorMessage = null;

    try {
      await _audioService.loadAudio(song.filePath);
      await _audioService.play();
      await _storageService.saveLastPlayed(song.id);
      await _storageService.addRecentlyPlayed(song.id);
    } catch (error) {
      _errorMessage = error.toString();
    }

    notifyListeners();
  }

  Future<void> playPause() async {
    if (currentSong == null) {
      return;
    }

    if (_audioService.isPlaying) {
      await _audioService.pause();
    } else {
      await _audioService.play();
    }
    notifyListeners();
  }

  Future<void> stop() async {
    await _audioService.stop();
    notifyListeners();
  }

  Future<void> next() async {
    if (_playlist.isEmpty) {
      return;
    }

    if (_isShuffleEnabled && _playlist.length > 1) {
      _currentIndex = _randomIndexExcluding(_currentIndex);
    } else {
      _currentIndex = (_currentIndex + 1) % _playlist.length;
    }

    await _playSongAtIndex(_currentIndex);
  }

  Future<void> previous() async {
    if (_playlist.isEmpty) {
      return;
    }

    if (_audioService.currentPosition.inSeconds > 3) {
      await _audioService.seek(Duration.zero);
      return;
    }

    if (_isShuffleEnabled && _playlist.length > 1) {
      _currentIndex = _randomIndexExcluding(_currentIndex);
    } else {
      _currentIndex = (_currentIndex - 1 + _playlist.length) % _playlist.length;
    }

    await _playSongAtIndex(_currentIndex);
  }

  Future<void> seek(Duration position) async {
    await _audioService.seek(position);
    await _storageService.saveLastPosition(position);
  }

  Future<void> toggleShuffle() async {
    _isShuffleEnabled = !_isShuffleEnabled;
    await _storageService.saveShuffleState(_isShuffleEnabled);
    notifyListeners();
  }

  Future<void> toggleRepeat() async {
    switch (_loopMode) {
      case LoopMode.off:
        _loopMode = LoopMode.all;
        break;
      case LoopMode.all:
        _loopMode = LoopMode.one;
        break;
      case LoopMode.one:
        _loopMode = LoopMode.off;
        break;
    }

    await _audioService.setLoopMode(_loopMode);
    await _storageService.saveRepeatMode(_loopMode.index);
    notifyListeners();
  }

  Future<void> setVolume(double volume) async {
    _volume = volume.clamp(0, 1);
    await _audioService.setVolume(_volume);
    await _storageService.saveVolume(_volume);
    notifyListeners();
  }

  Future<void> setSpeed(double speed) async {
    await _audioService.setSpeed(speed);
  }

  Future<void> _handleTrackCompleted() async {
    if (_playlist.isEmpty) {
      return;
    }

    if (_loopMode == LoopMode.one) {
      await seek(Duration.zero);
      await _audioService.play();
      return;
    }

    final isLastSong = _currentIndex == _playlist.length - 1;
    if (_loopMode == LoopMode.off && isLastSong && !_isShuffleEnabled) {
      await _audioService.pause();
      return;
    }

    await next();
  }

  int _randomIndexExcluding(int current) {
    if (_playlist.length <= 1) {
      return current;
    }

    var nextIndex = _random.nextInt(_playlist.length);
    while (nextIndex == current) {
      nextIndex = _random.nextInt(_playlist.length);
    }
    return nextIndex;
  }

  @override
  void dispose() {
    _playerStateSubscription?.cancel();
    _positionSubscription?.cancel();
    _audioService.dispose();
    super.dispose();
  }
}
