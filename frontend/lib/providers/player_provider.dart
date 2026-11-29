import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../models/audio_asset_model.dart';

class PlayerStateData {
  final AudioAssetModel? currentAsset;
  final bool isPlaying;
  final Duration position;
  final Duration duration;
  final bool isLooping;

  PlayerStateData({
    this.currentAsset,
    this.isPlaying = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.isLooping = false,
  });

  PlayerStateData copyWith({
    AudioAssetModel? currentAsset,
    bool? isPlaying,
    Duration? position,
    Duration? duration,
    bool? isLooping,
  }) {
    return PlayerStateData(
      currentAsset: currentAsset ?? this.currentAsset,
      isPlaying: isPlaying ?? this.isPlaying,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      isLooping: isLooping ?? this.isLooping,
    );
  }
}

class PlayerNotifier extends Notifier<PlayerStateData> {
  late final AudioPlayer _player;

  @override
  PlayerStateData build() {
    _player = AudioPlayer();

    _player.playerStateStream.listen((playerState) {
      state = state.copyWith(isPlaying: playerState.playing);
    });

    _player.positionStream.listen((pos) {
      state = state.copyWith(position: pos);
    });

    _player.durationStream.listen((dur) {
      if (dur != null) {
        state = state.copyWith(duration: dur);
      }
    });

    ref.onDispose(() {
      _player.dispose();
    });

    return PlayerStateData();
  }

  Future<void> playAsset(AudioAssetModel asset) async {
    if (state.currentAsset?.id == asset.id) {
      if (state.isPlaying) {
        await _player.pause();
      } else {
        await _player.play();
      }
      return;
    }

    state = state.copyWith(currentAsset: asset, position: Duration.zero);

    try {
      if (asset.audioUrl != null && asset.audioUrl!.isNotEmpty) {
        await _player.setUrl(asset.audioUrl!);
        await _player.play();
      }
    } catch (_) {}
  }

  Future<void> pause() async {
    await _player.pause();
  }

  Future<void> resume() async {
    await _player.play();
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  Future<void> seekRelative(int seconds) async {
    final target = state.position + Duration(seconds: seconds);
    final clamped = target < Duration.zero
        ? Duration.zero
        : (target > state.duration ? state.duration : target);
    await _player.seek(clamped);
  }

  Future<void> toggleLoop() async {
    final nextLoop = !state.isLooping;
    await _player.setLoopMode(nextLoop ? LoopMode.one : LoopMode.off);
    state = state.copyWith(isLooping: nextLoop);
  }
}

final playerProvider = NotifierProvider<PlayerNotifier, PlayerStateData>(PlayerNotifier.new);
