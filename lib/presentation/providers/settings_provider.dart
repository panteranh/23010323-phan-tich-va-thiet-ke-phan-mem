import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  final bool cloudSync;
  final bool volumeKeyNav;
  final bool keepScreenAwake;
  final bool wifiOnlyDownload;
  final bool autoDeleteRead;
  final bool notifyNewChapter;
  final bool notifyComments;
  final bool doNotDisturb;
  final bool incognitoMode;
  final bool nsfwFilter;

  const AppSettings({
    required this.cloudSync,
    required this.volumeKeyNav,
    required this.keepScreenAwake,
    required this.wifiOnlyDownload,
    required this.autoDeleteRead,
    required this.notifyNewChapter,
    required this.notifyComments,
    required this.doNotDisturb,
    required this.incognitoMode,
    required this.nsfwFilter,
  });

  AppSettings copyWith({
    bool? cloudSync,
    bool? volumeKeyNav,
    bool? keepScreenAwake,
    bool? wifiOnlyDownload,
    bool? autoDeleteRead,
    bool? notifyNewChapter,
    bool? notifyComments,
    bool? doNotDisturb,
    bool? incognitoMode,
    bool? nsfwFilter,
  }) {
    return AppSettings(
      cloudSync: cloudSync ?? this.cloudSync,
      volumeKeyNav: volumeKeyNav ?? this.volumeKeyNav,
      keepScreenAwake: keepScreenAwake ?? this.keepScreenAwake,
      wifiOnlyDownload: wifiOnlyDownload ?? this.wifiOnlyDownload,
      autoDeleteRead: autoDeleteRead ?? this.autoDeleteRead,
      notifyNewChapter: notifyNewChapter ?? this.notifyNewChapter,
      notifyComments: notifyComments ?? this.notifyComments,
      doNotDisturb: doNotDisturb ?? this.doNotDisturb,
      incognitoMode: incognitoMode ?? this.incognitoMode,
      nsfwFilter: nsfwFilter ?? this.nsfwFilter,
    );
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Phải override sharedPreferencesProvider tại main.dart');
});

class SettingsNotifier extends Notifier<AppSettings> {
  late SharedPreferences _prefs;

  @override
  AppSettings build() {
    _prefs = ref.watch(sharedPreferencesProvider);

    return AppSettings(
      cloudSync: _prefs.getBool('cloudSync') ?? true,
      volumeKeyNav: _prefs.getBool('volumeKeyNav') ?? false,
      keepScreenAwake: _prefs.getBool('keepScreenAwake') ?? true,
      wifiOnlyDownload: _prefs.getBool('wifiOnlyDownload') ?? true,
      autoDeleteRead: _prefs.getBool('autoDeleteRead') ?? false,
      notifyNewChapter: _prefs.getBool('notifyNewChapter') ?? true,
      notifyComments: _prefs.getBool('notifyComments') ?? true,
      doNotDisturb: _prefs.getBool('doNotDisturb') ?? false,
      incognitoMode: _prefs.getBool('incognitoMode') ?? false,
      nsfwFilter: _prefs.getBool('nsfwFilter') ?? true,
    );
  }

  // --- Hệ thống hàm cập nhật đồng loạt xuống SharedPreferences ---
  Future<void> toggleCloudSync(bool value) async {
    await _prefs.setBool('cloudSync', value);
    state = state.copyWith(cloudSync: value);
  }

  Future<void> toggleVolumeKeyNav(bool value) async {
    await _prefs.setBool('volumeKeyNav', value);
    state = state.copyWith(volumeKeyNav: value);
  }

  Future<void> toggleKeepScreenAwake(bool value) async {
    await _prefs.setBool('keepScreenAwake', value);
    state = state.copyWith(keepScreenAwake: value);
  }

  Future<void> toggleWifiOnlyDownload(bool value) async {
    await _prefs.setBool('wifiOnlyDownload', value);
    state = state.copyWith(wifiOnlyDownload: value);
  }

  Future<void> toggleAutoDeleteRead(bool value) async {
    await _prefs.setBool('autoDeleteRead', value);
    state = state.copyWith(autoDeleteRead: value);
  }

  Future<void> toggleNotifyNewChapter(bool value) async {
    await _prefs.setBool('notifyNewChapter', value);
    state = state.copyWith(notifyNewChapter: value);
  }

  Future<void> toggleNotifyComments(bool value) async {
    await _prefs.setBool('notifyComments', value);
    state = state.copyWith(notifyComments: value);
  }

  Future<void> toggleDoNotDisturb(bool value) async {
    await _prefs.setBool('doNotDisturb', value);
    state = state.copyWith(doNotDisturb: value);
  }

  Future<void> toggleIncognitoMode(bool value) async {
    await _prefs.setBool('incognitoMode', value);
    state = state.copyWith(incognitoMode: value);
  }

  Future<void> toggleNsfwFilter(bool value) async {
    await _prefs.setBool('nsfwFilter', value);
    state = state.copyWith(nsfwFilter: value);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);