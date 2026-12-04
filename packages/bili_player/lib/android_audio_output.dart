/// Android PCM output selection. mpv tries the Auto list in order.
/// AudioTrack comes first so the system can assign an audio session and route
/// the stream through playback capture or global audio effects. AAudio remains
/// available explicitly for low-latency playback.
enum AndroidAudioDriver {
  auto('Auto', 'audiotrack,opensles,aaudio'),
  aaudio('AAudio', 'aaudio'),
  opensles('OpenSL ES', 'opensles'),
  audiotrack('AudioTrack', 'audiotrack');

  const AndroidAudioDriver(this.label, this.mpvValue);
  final String label;
  final String mpvValue;
}

enum AndroidAudioPerformanceMode {
  none('系统默认', 'none', OpenSlPerformanceMode.none),
  lowLatency('低延迟', 'low-latency', OpenSlPerformanceMode.latency),
  powerSaving('省电', 'power-saving', OpenSlPerformanceMode.powerSaving);

  const AndroidAudioPerformanceMode(this.label, this.mpvValue, this.openSlMode);
  final String label;
  final String mpvValue;
  final OpenSlPerformanceMode openSlMode;
}

/// Native OpenSL ES values, including modes a device may report.
enum OpenSlPerformanceMode {
  latency('LATENCY'),
  none('NONE'),
  latencyEffects('LATENCY_EFFECTS'),
  powerSaving('POWER_SAVING');

  const OpenSlPerformanceMode(this.label);
  final String label;
}

typedef AndroidAudioOutput = ({
  AndroidAudioDriver driver,
  AndroidAudioPerformanceMode mode,
});

const defaultAndroidAudioOutput = (
  driver: AndroidAudioDriver.auto,
  mode: AndroidAudioPerformanceMode.none,
);

extension AndroidAudioOutputCopy on AndroidAudioOutput {
  AndroidAudioOutput copyWith({
    AndroidAudioDriver? driver,
    AndroidAudioPerformanceMode? mode,
  }) => (driver: driver ?? this.driver, mode: mode ?? this.mode);
}
