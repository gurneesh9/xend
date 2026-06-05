/// Thin service wrapper around the generated FRB API.
///
/// Every method is safe to call even if Rust init failed — they return
/// empty/null/throw descriptive errors rather than letting FRB's internal
/// StateError surface to the UI.
library;

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../bridge/generated.dart/frb_generated.dart';
import '../bridge/generated.dart/api.dart';
import '../models/contact.dart' as app;

export '../bridge/generated.dart/api.dart'
    show ApiIdentity, ApiContact, ApiTransferResult;

class RustNotAvailableError extends StateError {
  RustNotAvailableError() : super('Rust library not available on this platform');
}

class RustService {
  static bool _initialized = false;
  static bool _available = false;

  static bool get isAvailable => _available;

  /// Initialize the Rust FFI layer. Never throws.
  static Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      await RustLib.init();
      _available = true;
      // Tell Rust where to store data — must happen before any identity/contact call.
      // On iOS the app bundle is read-only; getApplicationSupportDirectory() gives
      // the correct writable sandbox path.
      try {
        final dir = await getApplicationSupportDirectory();
        apiSetDataDir(path: dir.path);
        debugPrint('[RustService] data dir: ${dir.path}');
      } catch (e) {
        debugPrint('[RustService] data dir fallback: $e');
      }
      // Auto-create identity on first run so all API calls work immediately.
      try {
        if (apiGetIdentity() == null) {
          apiResetIdentity(displayName: 'Me');
          debugPrint('[RustService] identity created on first run');
        }
      } catch (identityErr) {
        debugPrint('[RustService] identity init: $identityErr');
      }
      debugPrint('[RustService] initialized OK');
    } catch (e, st) {
      _available = false;
      debugPrint('[RustService] init failed — mock mode: $e');
      debugPrintStack(stackTrace: st, maxFrames: 5);
    }
  }

  // ── Guard helper ─────────────────────────────────────────────────────────────

  static void _require() {
    if (!_available) throw RustNotAvailableError();
  }

  // ── Identity ─────────────────────────────────────────────────────────────────

  static ApiIdentity? getIdentity() {
    if (!_available) return null;
    try {
      return apiGetIdentity();
    } catch (e) {
      debugPrint('[RustService] getIdentity: $e');
      return null;
    }
  }

  /// Throws [RustNotAvailableError] if the library is not loaded.
  static ApiIdentity resetIdentity(String displayName) {
    _require();
    return apiResetIdentity(displayName: displayName);
  }

  static void setDisplayName(String name) {
    if (!_available) return;
    try {
      apiSetDisplayName(name: name);
    } catch (e) {
      debugPrint('[RustService] setDisplayName: $e');
    }
  }

  // ── Contacts ─────────────────────────────────────────────────────────────────

  static List<ApiContact> listContacts() {
    if (!_available) return [];
    try {
      return apiListContacts();
    } catch (e) {
      debugPrint('[RustService] listContacts: $e');
      return [];
    }
  }

  /// Throws [RustNotAvailableError] if the library is not loaded.
  static ApiContact addContact(String fingerprint, String displayName) {
    _require();
    return apiAddContact(fingerprint: fingerprint, displayName: displayName);
  }

  static void removeContact(String id) {
    if (!_available) return;
    try {
      apiRemoveContact(id: id);
    } catch (e) {
      debugPrint('[RustService] removeContact: $e');
    }
  }

  static Future<List<ApiContact>> checkPresence() async {
    if (!_available) return [];
    try {
      return await apiCheckPresence();
    } catch (e) {
      debugPrint('[RustService] checkPresence: $e');
      return [];
    }
  }

  // ── Sessions — all require Rust ───────────────────────────────────────────────

  /// Generate a share code immediately (no network activity).
  static String generateShareCode() {
    _require();
    return apiGenerateShareCode();
  }

  /// Phase 2: announce with the given code, wait for peer, return handle.
  /// Full flow: LAN mDNS + DHT + relay fallback.
  static Future<BigInt> beginSend(String code) {
    _require();
    return apiBeginSend(code: code);
  }

  /// Phase 2: LAN-only send (mDNS, no DHT/relay).
  static Future<BigInt> beginSendLanOnly(String code) {
    _require();
    return apiBeginSendLanOnly(code: code);
  }

  /// Phase 2: relay-only send with pre-generated code.
  static Future<BigInt> beginSendRelayOnly(String code) {
    _require();
    return apiBeginSendRelayOnly(code: code);
  }

  static Future<(String, BigInt)> createSendSession() {
    _require();
    return apiCreateSendSession();
  }

  static Future<void> driveSend(BigInt handle, String filePath) {
    _require();
    return apiDriveSend(sessionHandle: handle, filePath: filePath);
  }

  /// Receiver: connect via LAN-only (mDNS). Returns session handle.
  static Future<BigInt> connectLanOnly(String code) {
    _require();
    return apiConnectLanOnly(code: code);
  }

  static Future<(BigInt, String)> connectToCode(String code) {
    _require();
    return apiConnectToCode(code: code);
  }

  static Future<ApiTransferResult> driveReceive(BigInt handle, String outputDir) {
    _require();
    return apiDriveReceive(sessionHandle: handle, outputDir: outputDir);
  }

  static Future<(BigInt, String)> connectToContact(String contactId) {
    _require();
    return apiConnectToContact(contactId: contactId);
  }

  static Future<String> sendFileRelay(String filePath) {
    _require();
    return apiSendFileRelay(filePath: filePath);
  }

  static Future<ApiTransferResult> receiveFileRelay(String code, String outputDir) {
    _require();
    return apiReceiveFileRelay(code: code, outputDir: outputDir);
  }

  static String sessionType(BigInt handle) {
    if (!_available) return 'unknown';
    try {
      return apiSessionType(sessionHandle: handle);
    } catch (_) {
      return 'unknown';
    }
  }

  static void closeSession(BigInt handle) {
    if (!_available) return;
    try {
      apiCloseSession(sessionHandle: handle);
    } catch (_) {}
  }

  // ── Model converters ─────────────────────────────────────────────────────────

  static app.Contact apiContactToModel(ApiContact c) => app.Contact(
        id: c.id,
        name: c.displayName,
        fingerprint: c.fingerprint,
        isOnline: c.isOnline,
      );
}
