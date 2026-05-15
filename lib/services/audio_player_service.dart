import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';

import '../models/playback_state_model.dart';

class AudioPlayerService {
  final AudioPlayer _audioPlayer = AudioPlayer();

  AudioPlayerService() {
    _configureAudioSession();
  }

  Stream<Duration> get positionStream => _audioPlayer.positionStream;
  Stream<Duration?> get durationStream => _audioPlayer.durationStream;
  Stream<PlayerState> get playerStateStream => _audioPlayer.playerStateStream;
  Stream<bool> get playingStream => _audioPlayer.playingStream;

  Duration get currentPosition => _audioPlayer.position;
  Duration? get currentDuration => _audioPlayer.duration;
  bool get isPlaying => _audioPlayer.playing;

  Stream<PlaybackStateModel> get playbackStateStream {
    return Rx.combineLatest3<Duration, Duration?, bool, PlaybackStateModel>(
      positionStream,
      durationStream,
      playingStream,
          (position, duration, isPlaying) {
        return PlaybackStateModel(
          position: position,
          duration: duration ?? Duration.zero,
          isPlaying: isPlaying,
        );
      },
    );
  }

  Future<void> _configureAudioSession() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
  }

  Future<void> loadAudio(String filePath) async {
    try {
      await _audioPlayer.setFilePath(filePath);
    } on PlayerException catch (error) {
      throw Exception('Cannot load audio file: ${error.message}');
    } on PlayerInterruptedException {
      throw Exception('Audio loading was interrupted.');
    }
  }

  Future<void> play() => _audioPlayer.play();

  Future<void> pause() => _audioPlayer.pause();

  Future<void> stop() => _audioPlayer.stop();

  Future<void> seek(Duration position) => _audioPlayer.seek(position);

  Future<void> setVolume(double volume) {
    return _audioPlayer.setVolume(volume.clamp(0, 1));
  }

  Future<void> setSpeed(double speed) {
    return _audioPlayer.setSpeed(speed.clamp(0.5, 2));
  }

  Future<void> setLoopMode(LoopMode loopMode) {
    return _audioPlayer.setLoopMode(loopMode);
  }

  Future<void> dispose() async {
    await _audioPlayer.dispose();
  }
}
