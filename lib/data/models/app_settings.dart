import 'package:material_ui/material_ui.dart' show ThemeMode;

import 'cheer_message.dart';

/// User preferences persisted on the device.
class AppSettings {
  const AppSettings({
    this.sound = true,
    this.music = true,
    this.haptics = true,
    this.themeMode = ThemeMode.dark,
    this.boardThemeId = 'jungle',
    this.voice = true,
    this.cheers = CheerMessages.defaults,
    this.languageCode = 'system',
    this.onboardingDone = false,
    this.loaded = false,
  });

  final bool sound;
  final bool music;
  final bool haptics;
  final ThemeMode themeMode;

  /// Visual theme id (see `BoardTheme.all`).
  final String boardThemeId;

  /// Spoken announcer (cheers and key moments).
  final bool voice;

  /// The ten quick cheer messages.
  final List<String> cheers;

  /// 'system' or a supported locale code (en, hi, te, ta).
  final String languageCode;
  final bool onboardingDone;

  /// False until the stored values have been read.
  final bool loaded;

  AppSettings copyWith({
    bool? sound,
    bool? music,
    bool? haptics,
    ThemeMode? themeMode,
    String? boardThemeId,
    bool? voice,
    List<String>? cheers,
    String? languageCode,
    bool? onboardingDone,
    bool? loaded,
  }) {
    return AppSettings(
      sound: sound ?? this.sound,
      music: music ?? this.music,
      haptics: haptics ?? this.haptics,
      themeMode: themeMode ?? this.themeMode,
      boardThemeId: boardThemeId ?? this.boardThemeId,
      voice: voice ?? this.voice,
      cheers: cheers ?? this.cheers,
      languageCode: languageCode ?? this.languageCode,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      loaded: loaded ?? this.loaded,
    );
  }

  Map<String, Object> toMap() => {
        'sound': sound,
        'music': music,
        'haptics': haptics,
        'themeMode': themeMode.name,
        'boardThemeId': boardThemeId,
        'voice': voice,
        'cheers': cheers,
        'languageCode': languageCode,
        'onboardingDone': onboardingDone,
      };

  factory AppSettings.fromMap(Map<String, Object?> m) => AppSettings(
        sound: (m['sound'] as bool?) ?? true,
        music: (m['music'] as bool?) ?? true,
        haptics: (m['haptics'] as bool?) ?? true,
        themeMode: ThemeMode.values.firstWhere(
          (t) => t.name == m['themeMode'],
          orElse: () => ThemeMode.dark,
        ),
        boardThemeId: (m['boardThemeId'] as String?) ?? 'jungle',
        voice: (m['voice'] as bool?) ?? true,
        cheers: m['cheers'] is List ? CheerMessages.normalize((m['cheers'] as List).map((e) => '$e').toList()) : CheerMessages.defaults,
        languageCode: (m['languageCode'] as String?) ?? 'system',
        onboardingDone: (m['onboardingDone'] as bool?) ?? false,
        loaded: true,
      );
}
