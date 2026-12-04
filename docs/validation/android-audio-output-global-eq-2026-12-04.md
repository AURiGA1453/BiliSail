# Android 音频输出与全局音效识别

## 目标与结论

验证 Android 普通播放的音频流能否被全局音效应用识别，并在不牺牲 mpv 格式兼容性的前提下选定默认输出。结论：**AudioTrack 会由系统分配有效 audio session，可被 RootlessJamesDSP 发现并挂接 AudioEffect；AAudio 默认使用 `AAUDIO_SESSION_ID_NONE`，JamesDSP 看不到可处理的 session。** 因此 Android 的 Auto 顺序改为 AudioTrack、OpenSL ES、AAudio，低延迟 AAudio 仍保留为显式选项。

## 设备与构建

- 设备：vivo V2361GA，Android 15（API 35），`adb` 序列号 `10AE9Q263Z001DK`。
- 应用：官方包 `dev.bilisail.bilisail` 1.3.2（versionCode 13206，targetSdk 36，uid 10432），不可调试；未使用 `.test` 包。
- 全局音效：RootlessJamesDSP（uid 10430），通过 MediaProjection + `REMOTE_SUBMIX` 采集，按 session 创建 `DynamicsProcessing` effect。
- 测试内容：B 站普通点播 AAC 音轨，44.1 kHz 双声道。

## AAudio 基线

设置保持默认 Auto，实际落到 AAudio。打开视频后采样；采样时播放器处于暂停状态，但 session 值不随暂停变化：

```text
AudioPlaybackConfiguration piid:15239
  type:android.media.AAudio u/pid:10432/29402
  state:paused
  attr: usage=USAGE_MEDIA content=CONTENT_TYPE_UNKNOWN
  sessionId:-1
```

`sessionId:-1` 表示没有可挂接的 audio session。启动 JamesDSP 后，`dumpsys audio` 中没有该 session 的处理记录，也没有对应的 effect。这与 AAudio 的 `AAUDIO_SESSION_ID_NONE` 默认值一致，不是音量为零或播放器未注册到 AudioManager。

## AudioTrack 对照

在「设置 → 播放 → 音频输出」手动选择 **AudioTrack**，性能模式保持「系统默认」。重新播放后：

```text
AudioPlaybackConfiguration piid:15519
  type:android.media.AudioTrack u/pid:10432/29402
  state:started
  attr: usage=USAGE_MEDIA content=CONTENT_TYPE_UNKNOWN flags=0xA00
  sessionId:18953
  FormatInfo: channelMask=0x3, sampleRate=44100
```

启动 JamesDSP 采集后：

```text
Effect ID: 6947 Session ID: 18953
  name: Dynamics Processing
  implementor: The Android Open Source Project
  client pid=11440 uid=10430 (me.timschneeberger.rootlessjamesdsp)
1 effects for session 18953
```

JamesDSP 同时创建自己的输出：

```text
AudioPlaybackConfiguration piid:15535
  type:android.media.AudioTrack u/pid:10430/11440
  state:started
  sessionId:18969
```

原声播放器（BiliSail session 18953）与 JamesDSP 输出（session 18969）同时处于 started；effect 6947 挂在 BiliSail 的 session 上，用于抑制原声并由 JamesDSP 输出处理后的声音。手动恢复播放后再次复核，两个 track 仍为 started，effect 仍在，排除暂停残留。

## 实现与边界

- Auto 的 mpv 值改为 `audiotrack,opensles,aaudio`；固定 AAudio/OpenSL ES/AudioTrack 选项保留。
- AudioTrack 仍由 mpv 解码，所有现有 mpv 支持的音轨格式不受影响；全局音效只处理最终 PCM。
- 本次设备验证使用的是 1.3.2 正式包中的**手动 AudioTrack 设置**，不是修改后的默认代码。工作区没有 Flutter、Dart 或 Java 工具链，未能构建安装包含新默认值的 APK；默认值行为需在后续构建中复测。
- JamesDSP 通过 `getActivePlaybackConfigurations()`/session 枚举发现 AudioTrack，不需要应用主动广播 `ACTION_OPEN_AUDIO_EFFECT_CONTROL_SESSION`。依赖该广播的 AudioEffect 应用仍可能需要在原生层补 session 广播；本次未实现。
- JOC 走 Media3 的 AudioTrack 路径，默认也应可被捕获；压缩透传和无 session 的原生输出不在本次覆盖范围。
- 未验证：其他品牌设备、其他全局 EQ、低延迟 AudioTrack、后台播放和长时间稳定性。
