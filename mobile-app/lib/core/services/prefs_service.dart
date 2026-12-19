import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class PrefsService {
  PrefsService._();

  static const String _kThemeMode = 'cura_theme_mode';
  static const String _kLanguage = 'cura_language';
  static const String _kLanguageSelected = 'cura_language_selected';
  static const String _kActiveMode = 'cura_active_mode';
  static const String _kOnboardingCompleted = 'cura_onboarding_completed';

  // Accessibility preferences
  static const String _kAccessTextScale = 'cura_access_text_scale';
  static const String _kAccessHighContrast = 'cura_access_high_contrast';
  static const String _kAccessReduceMotion = 'cura_access_reduce_motion';
  static const String _kAccessVoiceReadTitles = 'cura_access_voice_read_titles';
  static const String _kAccessSpeechSpeed = 'cura_access_speech_speed';
  static const String _kAccessSimpleNav = 'cura_access_simple_nav';
  static const String _kAccessLargeTargets = 'cura_access_large_targets';

  // Isolated mock session preferences (never mixed with real secure tokens)
  static const String _kMockUserId = 'cura_mock_user_id';
  static const String _kMockUserName = 'cura_mock_user_name';
  static const String _kMockUserEmail = 'cura_mock_user_email';

  static const _sessionKey = 'cura.demo.session';
  static SharedPreferences? _injected;
  static SharedPreferences? _prefs;

  static Future<void> init({SharedPreferences? preferences}) async {
    _injected = preferences;
    await refreshInstance();
  }

  static Future<void> refreshInstance() async {
    _prefs = _injected ?? await SharedPreferences.getInstance();
  }

  static void resetForTesting() {
    _prefs = null;
    _injected = null;
  }

  static SharedPreferences get _instance {
    final prefs = _prefs;
    if (prefs == null) {
      throw StateError('PrefsService.init() must be called before use.');
    }
    return prefs;
  }

  static Future<void> _persist(Future<bool> write) async {
    if (!await write) {
      throw StateError('Preference write failed');
    }
  }

  // Theme
  static String get themeMode => _instance.getString(_kThemeMode) ?? 'system';

  static Future<void> setThemeMode(String value) =>
      _persist(_instance.setString(_kThemeMode, value));

  // Language
  static String get language => _instance.getString(_kLanguage) ?? 'en';

  static bool get isLanguageSelected =>
      _instance.getBool(_kLanguageSelected) ?? false;

  static Future<void> setLanguage(String value) async {
    await _persist(_instance.setString(_kLanguage, value));
    await _persist(_instance.setBool(_kLanguageSelected, true));
  }

  // Active adaptive mode
  static String get activeMode => _instance.getString(_kActiveMode) ?? 'normal';

  static Future<void> setActiveMode(String value) =>
      _instance.setString(_kActiveMode, value);

  // Per-profile interface and preview choices. This never grants device permissions.
  static Map<String, dynamic> readModePreferences(String account) {
    final raw = _instance.get('cura.interface.$account');

    if (raw is String) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) return decoded;
      } on FormatException {
        return const {};
      }
    }
    return const {};
  }

  static Future<void> saveModePreferences(
      String account, Map<String, dynamic> values) async {
    final prefs = _instance;
    try {
      if (!await prefs.setString(
          'cura.interface.$account', jsonEncode(values))) {
        throw StateError('Unable to save interface preferences.');
      }
    } catch (_) {
      // SharedPreferences changes the in-memory cache before the platform write.
      await prefs.reload();
      rethrow;
    }
  }

  // Onboarding
  static bool get isOnboardingCompleted =>
      _instance.getBool(_kOnboardingCompleted) ?? false;

  static Future<void> setOnboardingCompleted(bool value) =>
      _instance.setBool(_kOnboardingCompleted, value);

  // Accessibility
  static double get accessTextScale =>
      _instance.getDouble(_kAccessTextScale) ?? 1.0;

  static Future<void> setAccessTextScale(double value) =>
      _persist(_instance.setDouble(_kAccessTextScale, value));

  static bool get accessHighContrast =>
      _instance.getBool(_kAccessHighContrast) ?? false;

  static Future<void> setAccessHighContrast(bool value) =>
      _persist(_instance.setBool(_kAccessHighContrast, value));

  static bool get accessReduceMotion =>
      _instance.getBool(_kAccessReduceMotion) ?? false;

  static Future<void> setAccessReduceMotion(bool value) =>
      _persist(_instance.setBool(_kAccessReduceMotion, value));

  static bool get accessVoiceReadTitles =>
      _instance.getBool(_kAccessVoiceReadTitles) ?? false;

  static Future<void> setAccessVoiceReadTitles(bool value) =>
      _persist(_instance.setBool(_kAccessVoiceReadTitles, value));

  static double get accessSpeechSpeed =>
      _instance.getDouble(_kAccessSpeechSpeed) ?? 1.0;

  static Future<void> setAccessSpeechSpeed(double value) =>
      _persist(_instance.setDouble(_kAccessSpeechSpeed, value));

  static bool get accessSimpleNav =>
      _instance.getBool(_kAccessSimpleNav) ?? false;

  static Future<void> setAccessSimpleNav(bool value) =>
      _persist(_instance.setBool(_kAccessSimpleNav, value));

  static bool get accessLargeTargets =>
      _instance.getBool(_kAccessLargeTargets) ?? false;

  static Future<void> setAccessLargeTargets(bool value) =>
      _persist(_instance.setBool(_kAccessLargeTargets, value));

  // Read both generations of demo sessions. Keep the Phase 1A atomic record
  // authoritative and retire the old split keys on write or sign-out.
  static Map<String, dynamic> get _session {
    final raw = _instance.getString(_sessionKey);
    if (raw == null) {
      return {
        'id': _instance.getString(_kMockUserId),
        'email': _instance.getString(_kMockUserEmail),
        'name': _instance.getString(_kMockUserName)
      };
    }
    try {
      final data = jsonDecode(raw);
      if (data is Map<String, dynamic>) return data;
    } on FormatException {
      return const {};
    }
    return const {};
  }

  static String? _field(String key) {
    final value = _session[key];
    return value is String ? value : null;
  }

  static String? get mockUserId => _field('id');
  static String? get mockUserName => _field('name');
  static String? get mockUserEmail => _field('email');

  static Future<void> saveMockSession(
      {required String id, required String name, required String email}) async {
    final saved = await _instance.setString(
        _sessionKey, jsonEncode({'id': id, 'name': name, 'email': email}));
    if (!saved) {
      await _instance.reload();
      throw StateError('Session write failed');
    }
    await _clearLegacy();
  }

  static Future<void> _clearLegacy() async {
    for (final key in [_kMockUserId, _kMockUserName, _kMockUserEmail]) {
      if (_instance.containsKey(key) && !await _instance.remove(key)) {
        throw StateError('Legacy session removal failed');
      }
    }
  }

  static Future<void> clearMockSession() async {
    await _clearLegacy();
    if (!await _instance.remove(_sessionKey)) {
      throw StateError('Session removal failed');
    }
  }
}
