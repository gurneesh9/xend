import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum RelayMode {
  dhtWithFallback, // Try DHT first, relay as fallback (recommended)
  dhtOnly,         // DHT only — no relay ever
  relayOnly,       // Relay only — never attempts DHT
}

extension RelayModeLabel on RelayMode {
  String get label {
    switch (this) {
      case RelayMode.dhtWithFallback:
        return 'DHT with relay fallback';
      case RelayMode.dhtOnly:
        return 'DHT only';
      case RelayMode.relayOnly:
        return 'Relay only';
    }
  }
}

class PreferencesService {
  static const _relayKey = 'relay_mode';
  static RelayMode _relayMode = RelayMode.dhtWithFallback;

  static RelayMode get relayMode => _relayMode;

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final idx = prefs.getInt(_relayKey) ?? 0;
      if (idx >= 0 && idx < RelayMode.values.length) {
        _relayMode = RelayMode.values[idx];
      }
    } catch (e) {
      debugPrint('[Prefs] load: $e');
    }
  }

  static Future<void> setRelayMode(RelayMode mode) async {
    _relayMode = mode;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_relayKey, mode.index);
    } catch (e) {
      debugPrint('[Prefs] save: $e');
    }
  }
}
