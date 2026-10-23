import 'dart:convert';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_config.dart';
import 'print_state.dart';
import 'service_locator.dart';

class RemoteAppSettings {
  const RemoteAppSettings({
    this.minSupportedVersion = '0.0.0',
    this.latestVersion = '1.0.0',
    this.forceUpdateMessage = const {},
    this.forceUpdateLink = const {},
    this.maintenanceMode = false,
    this.maintenanceOfflineOnly = false,
    this.maintenanceMessage = const {},
    this.featureFlags = const {},
  });

  final String minSupportedVersion;
  final String latestVersion;
  final Map<String, String> forceUpdateMessage;
  final Map<String, String> forceUpdateLink;
  final bool maintenanceMode;
  final bool maintenanceOfflineOnly;
  final Map<String, String> maintenanceMessage;
  final Map<String, bool> featureFlags;

  bool flag(String key, {bool fallback = false}) =>
      featureFlags[key] ?? fallback;
}

class RemoteConfigService {
  RemoteAppSettings settings = const RemoteAppSettings();

  static const _defaults = {
    'min_supported_version': '0.0.0',
    'latest_version': '1.0.0',
    'force_update_message':
        '{"ar":"حدّث التطبيق للمتابعة","en":"Please update the app to continue","fr":"Veuillez mettre à jour l\'application"}',
    'force_update_link_android': '',
    'force_update_link_ios': '',
    'maintenance_mode': false,
    'maintenance_offline_only': false,
    'maintenance_message':
        '{"ar":"التطبيق تحت الصيانة مؤقتاً","en":"The app is temporarily under maintenance","fr":"L\'application est en maintenance"}',
    'enable_whatsapp_share': true,
    'enable_owner_digital_approval': false,
    'enable_ocr_receipt': false,
  };

  Future<RemoteAppSettings> fetch() async {
    await _fromSupabase();
    try {
      await _overlayFirebase();
    } catch (e, st) {
      printState('remoteConfig firebase failed $e');
      printState(st);
    }
    printState('remoteConfig maintenance=${settings.maintenanceMode}');
    return settings;
  }

  Future<void> _overlayFirebase() async {
    final rc = FirebaseRemoteConfig.instance;
    await rc.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 8),
        minimumFetchInterval: kDebugMode
            ? Duration.zero
            : const Duration(hours: 1),
      ),
    );
    await rc.setDefaults(_defaults);
    await rc.fetchAndActivate();

    String overlayString(String key, String current) {
      final value = rc.getValue(key);
      if (value.source != ValueSource.valueRemote) return current;
      return value.asString().isEmpty ? current : value.asString();
    }

    bool overlayBool(String key, bool current) {
      final value = rc.getValue(key);
      return value.source == ValueSource.valueRemote ? value.asBool() : current;
    }

    Map<String, String> overlayLang(String key, Map<String, String> current) {
      final value = rc.getValue(key);
      if (value.source != ValueSource.valueRemote) return current;
      final parsed = _parseLang(value.asString());
      return parsed.isEmpty ? current : parsed;
    }

    final flags = Map<String, bool>.from(settings.featureFlags);
    for (final key in [
      'enable_whatsapp_share',
      'enable_owner_digital_approval',
      'enable_ocr_receipt',
    ]) {
      final value = rc.getValue(key);
      if (value.source == ValueSource.valueRemote) {
        flags[key] = value.asBool();
      }
    }

    settings = RemoteAppSettings(
      minSupportedVersion: overlayString(
        'min_supported_version',
        settings.minSupportedVersion,
      ),
      latestVersion: overlayString('latest_version', settings.latestVersion),
      forceUpdateMessage: overlayLang(
        'force_update_message',
        settings.forceUpdateMessage,
      ),
      forceUpdateLink: {
        'android': overlayString(
          'force_update_link_android',
          settings.forceUpdateLink['android'] ?? '',
        ),
        'ios': overlayString(
          'force_update_link_ios',
          settings.forceUpdateLink['ios'] ?? '',
        ),
      },
      maintenanceMode: overlayBool(
        'maintenance_mode',
        settings.maintenanceMode,
      ),
      maintenanceOfflineOnly: overlayBool(
        'maintenance_offline_only',
        settings.maintenanceOfflineOnly,
      ),
      maintenanceMessage: overlayLang(
        'maintenance_message',
        settings.maintenanceMessage,
      ),
      featureFlags: flags,
    );
    printState('remoteConfig overlay=firebase');
  }

  Future<void> _fromSupabase() async {
    try {
      final rows = await sl<SupabaseClient>().from('app_config').select();
      final map = <String, dynamic>{};
      for (final row in rows as List) {
        final key = '${(row as Map)['key']}';
        map[key] = row['value'];
      }
      final flags = _asFlagMap(map['feature_flags']);
      final links = _asLangMap(map['force_update_link']);
      settings = RemoteAppSettings(
        minSupportedVersion: _asString(map['min_supported_version'], '0.0.0'),
        latestVersion: _asString(map['latest_version'], '1.0.0'),
        forceUpdateMessage: _asLangMap(map['force_update_message']),
        forceUpdateLink: {
          'android': links['android'] ?? '',
          'ios': links['ios'] ?? '',
        },
        maintenanceMode: _asBool(map['maintenance_mode']),
        maintenanceOfflineOnly: _asBool(map['maintenance_offline_only']),
        maintenanceMessage: _asLangMap(map['maintenance_message']),
        featureFlags: flags,
      );
      printState('remoteConfig source=supabase');
    } catch (e, st) {
      printState('remoteConfig supabase failed $e');
      printState(st);
      settings = const RemoteAppSettings();
    }
  }

  bool mustForceUpdate(String currentVersion) {
    return _compareVersions(currentVersion, settings.minSupportedVersion) < 0;
  }

  String messageFor(Map<String, String> messages, String lang) {
    return messages[lang] ??
        messages['ar'] ??
        messages['en'] ??
        AppConfig.appName;
  }

  static Map<String, String> _parseLang(String raw) {
    if (raw.trim().startsWith('{')) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          return decoded.map((k, v) => MapEntry('$k', '$v'));
        }
      } catch (_) {}
    }
    if (raw.isEmpty) return const {};
    return {'ar': raw, 'en': raw, 'fr': raw};
  }

  static String _asString(dynamic value, String fallback) {
    if (value is String && value.isNotEmpty) return value;
    if (value != null) return '$value';
    return fallback;
  }

  static bool _asBool(dynamic value) {
    if (value is bool) return value;
    return '$value' == 'true';
  }

  static Map<String, String> _asLangMap(dynamic value) {
    if (value is Map) {
      return value.map((k, v) => MapEntry('$k', '$v'));
    }
    if (value is String) return _parseLang(value);
    return const {};
  }

  static Map<String, bool> _asFlagMap(dynamic value) {
    if (value is Map) {
      return value.map((k, v) => MapEntry('$k', v == true || '$v' == 'true'));
    }
    return const {};
  }

  static int _compareVersions(String a, String b) {
    List<int> parts(String v) => v
        .split('.')
        .map((p) => int.tryParse(p.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();
    final aa = parts(a);
    final bb = parts(b);
    final len = aa.length > bb.length ? aa.length : bb.length;
    for (var i = 0; i < len; i++) {
      final x = i < aa.length ? aa[i] : 0;
      final y = i < bb.length ? bb[i] : 0;
      if (x != y) return x.compareTo(y);
    }
    return 0;
  }
}
