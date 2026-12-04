import 'dart:async';

import 'package:flutter/foundation.dart';

import '../common/uuid.dart';
import 'config_verifier.dart';
import 'credit_union_config.dart';
import 'device_id_reader.dart';
import 'device_platform.dart';
import 'device_status.dart';
import 'provisioning_api.dart';
import 'provisioning_exception.dart';
import 'provisioning_failure.dart';
import 'provisioning_phase.dart';
import 'provisioning_store.dart';
import 'registration_ticket.dart';
import 'status_check.dart';

/// Decides whether this computer needs first-run setup, runs it, and keeps
/// the verified config the rest of the app uses (project doc "New feature",
/// section 8).
class ProvisioningController extends ChangeNotifier {
  ProvisioningController({
    required ProvisioningApi api,
    required ProvisioningStore store,
    required ConfigVerifier? verifier,
    required ReadDeviceId readDeviceId,
    CreditUnionConfig? developerConfig,
    DateTime Function()? now,
  })  : _api = api,
        _store = store,
        _verifier = verifier,
        _readDeviceId = readDeviceId,
        _developerConfig = developerConfig,
        _now = now ?? DateTime.now;

  static const String releasedNotice =
      'Bynex Labs released this computer from its credit union. Enter a '
      'setup code to set it up again.';

  static const String invalidConfigNotice =
      "This computer's setup couldn't be confirmed, so it has to be set up "
      'again. Enter your setup code.';

  final ProvisioningApi _api;
  final ProvisioningStore _store;
  final ConfigVerifier? _verifier;
  final ReadDeviceId _readDeviceId;
  final CreditUnionConfig? _developerConfig;
  final DateTime Function() _now;

  ProvisioningPhase _phase = ProvisioningPhase.starting;
  CreditUnionConfig? _config;
  ProvisioningFailure? _startFailure;
  String? _setupNotice;
  String? _appId;
  String? _deviceId;
  RegistrationTicket? _ticket;
  Future<void>? _statusCheck;

  ProvisioningPhase get phase => _phase;

  /// The verified config while [phase] is `ready`.
  CreditUnionConfig? get config => _config;

  /// Why [phase] is `failed`.
  ProvisioningFailure? get startFailure => _startFailure;

  /// Shown on the setup screen after a release or a refused config.
  String? get setupNotice => _setupNotice;

  /// The background status check started by [start], for tests.
  @visibleForTesting
  Future<void>? get statusCheck => _statusCheck;

  /// Reads the stored setup. Starts the background status check when there
  /// is a valid config; never waits for it.
  Future<void> start() async {
    final developerConfig = _developerConfig;
    if (developerConfig != null) {
      _becomeReady(developerConfig);
      return;
    }
    _startFailure = null;
    try {
      _requireVerifier();
      _appId = await _loadOrCreateAppId();
      _deviceId = await _readDeviceId();
    } on ProvisioningException catch (error) {
      _fail(error.failure);
      return;
    } on Exception {
      _fail(ProvisioningFailure.deviceUnavailable);
      return;
    }

    final stored = await _readStoredConfig();
    final config = stored == null ? null : await _verifyOrNull(stored);
    if (config == null) {
      if (stored != null) {
        await _forgetConfig();
      }
      _phase = ProvisioningPhase.needsSetup;
      notifyListeners();
      return;
    }
    _becomeReady(config);
    _statusCheck = _checkStatus(config);
  }

  /// Sends [setupCode] and returns the verified config, which is already
  /// stored. The phase stays `needsSetup` until [finishSetup], so the
  /// setup screen can show which credit union this computer now belongs
  /// to. Throws [ProvisioningException] with what went wrong.
  Future<CreditUnionConfig> activate(String setupCode) async {
    final appId = _appId;
    final deviceId = _deviceId;
    if (appId == null || deviceId == null) {
      throw const ProvisioningException(ProvisioningFailure.deviceUnavailable);
    }
    final signed = await _activateWithRetries(setupCode, appId, deviceId);
    final config = await _verifier!.verify(
      signed,
      appId: appId,
      deviceId: deviceId,
    );
    await _saveConfig(signed);
    return config;
  }

  /// Leaves the setup screen for the credit union's sign-in.
  void finishSetup(CreditUnionConfig config) {
    _setupNotice = null;
    _becomeReady(config);
  }

  Future<String> _activateWithRetries(
    String setupCode,
    String appId,
    String deviceId,
  ) async {
    var ticket = await _usableTicket(appId, deviceId);
    try {
      return await _activateOnceMore(ticket.token, setupCode);
    } on ProvisioningException catch (error) {
      if (error.failure != ProvisioningFailure.invalidToken) {
        rethrow;
      }
      // The token ran out or was refused: register again silently and try
      // once more (spec section 3).
      _ticket = null;
      ticket = await _usableTicket(appId, deviceId);
      return _activateOnceMore(ticket.token, setupCode);
    }
  }

  /// A plain 409 means two activations met at the same moment; the spec
  /// says to retry once.
  Future<String> _activateOnceMore(String token, String setupCode) async {
    try {
      return await _api.activate(
        registrationToken: token,
        setupCode: setupCode,
      );
    } on ProvisioningException catch (error) {
      if (error.failure != ProvisioningFailure.conflict) {
        rethrow;
      }
      return _api.activate(registrationToken: token, setupCode: setupCode);
    }
  }

  Future<RegistrationTicket> _usableTicket(
    String appId,
    String deviceId,
  ) async {
    final current = _ticket;
    if (current != null && current.isUsableAt(_now())) {
      return current;
    }
    final ticket = await _api.register(
      appId: appId,
      deviceId: deviceId,
      platform: devicePlatform,
    );
    _ticket = ticket;
    return ticket;
  }

  /// Spec section 4. A network or server failure changes nothing: the
  /// stored, verified config keeps the credit union's staff working.
  Future<void> _checkStatus(CreditUnionConfig config) async {
    final StatusCheck result;
    try {
      result = await _api.status(config.signedConfig);
    } on ProvisioningException catch (error) {
      if (error.failure == ProvisioningFailure.invalidConfig) {
        await _returnToSetup(invalidConfigNotice);
      }
      return;
    }
    if (result.status == DeviceStatus.released) {
      await _returnToSetup(releasedNotice);
      return;
    }
    final updated = result.updatedConfig;
    if (updated != null) {
      await _applyUpdatedConfig(updated);
    }
  }

  /// A newer config is used only if it verifies; otherwise the old one
  /// stays.
  Future<void> _applyUpdatedConfig(String signed) async {
    final config = await _verifyOrNull(signed);
    if (config == null || _phase != ProvisioningPhase.ready) {
      return;
    }
    try {
      await _store.writeConfig(signed);
    } on Exception {
      return;
    }
    _config = config;
    notifyListeners();
  }

  Future<void> _returnToSetup(String notice) async {
    await _forgetConfig();
    _config = null;
    _ticket = null;
    _setupNotice = notice;
    _phase = ProvisioningPhase.needsSetup;
    notifyListeners();
  }

  void _becomeReady(CreditUnionConfig config) {
    _config = config;
    _phase = ProvisioningPhase.ready;
    notifyListeners();
  }

  void _fail(ProvisioningFailure failure) {
    _startFailure = failure;
    _phase = ProvisioningPhase.failed;
    notifyListeners();
  }

  void _requireVerifier() {
    if (_verifier == null) {
      throw const ProvisioningException(
        ProvisioningFailure.notConfigured,
        detail: 'no CONFIG_PUBLIC_KEY in this build',
      );
    }
  }

  Future<String> _loadOrCreateAppId() async {
    final stored = await _store.readAppId();
    if (stored != null) {
      return stored;
    }
    final appId = newUuid();
    await _store.writeAppId(appId);
    return appId;
  }

  Future<String?> _readStoredConfig() async {
    try {
      return await _store.readConfig();
    } on Exception {
      return null;
    }
  }

  Future<CreditUnionConfig?> _verifyOrNull(String signed) async {
    try {
      return await _verifier!.verify(
        signed,
        appId: _appId!,
        deviceId: _deviceId!,
      );
    } on ProvisioningException {
      return null;
    }
  }

  Future<void> _saveConfig(String signed) async {
    try {
      await _store.writeConfig(signed);
    } on Exception catch (error) {
      throw ProvisioningException(
        ProvisioningFailure.deviceUnavailable,
        detail: 'could not save the config: $error',
      );
    }
  }

  /// A config that can't be deleted is refused again at the next start,
  /// so failing to delete it isn't fatal.
  Future<void> _forgetConfig() async {
    try {
      await _store.deleteConfig();
    } on Exception {
      return;
    }
  }
}
