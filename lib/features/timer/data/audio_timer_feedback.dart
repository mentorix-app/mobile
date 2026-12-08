import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:mentorix_app/core/logging/app_logger.dart';
import 'package:mentorix_app/features/timer/domain/timer_effects.dart';

/// Звук (`audioplayers`, короткие WAV из `assets/sounds/`) и вибрация
/// (`HapticFeedback`). Звук смешивается с музыкой атлета, а не глушит её.
/// Ошибка звука таймер не ломает — только пишется в лог.
class AudioTimerFeedback implements TimerFeedback {
  AudioTimerFeedback();

  static const _tick = 'sounds/timer_tick.wav';
  static const _go = 'sounds/timer_go.wav';
  static const _end = 'sounds/timer_end.wav';

  AudioPlayer? _player;

  Future<AudioPlayer> _ensurePlayer() async {
    final existing = _player;
    if (existing != null) return existing;
    final player = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
    await player.setAudioContext(
      AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build(),
    );
    return _player = player;
  }

  Future<void> _play(String asset) async {
    try {
      final player = await _ensurePlayer();
      await player.stop();
      await player.play(AssetSource(asset));
    } on Object catch (e, st) {
      AppLogger.error('Timer sound failed', e, st);
    }
  }

  @override
  Future<void> start({required bool sound}) async {
    await HapticFeedback.heavyImpact();
    if (sound) await _play(_go);
  }

  @override
  Future<void> phaseChange({required bool sound}) async {
    await HapticFeedback.mediumImpact();
    if (sound) await _play(_go);
  }

  @override
  Future<void> tick({required bool sound}) async {
    await HapticFeedback.selectionClick();
    if (sound) await _play(_tick);
  }

  @override
  Future<void> end({required bool sound}) async {
    await HapticFeedback.heavyImpact();
    if (sound) await _play(_end);
  }
}
