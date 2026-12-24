import 'dart:async';

import 'package:flutter/foundation.dart';

import '../common/uuid.dart';
import 'config_verifier.dart';
import 'credit_union_config.dart';
import 'device_id_reader.dart';
import 'device_name.dart';
import 'device_platform.dart';
import 'device_status.dart';
import 'provisioning_api.dart';
import 'provisioning_exception.dart';
import 'provisioning_failure.dart';
import 'provisioning_phase.dart';
import 'provisioning_store.dart';
import 'registration_ticket.dart';
import 'status_check.dart';
import 'status_check_outcome.dart';
import 'status_check_trigger.dart';

/// Decides whether this computer needs first-run setup, runs it, keeps the
/// verified config the rest of the app uses, and acts on the status checks
/// (Company Backend doc, Part 3.9).
class ProvisioningController extends ChangeNotifier {
  ProvisioningController({
    required this._api,
    required this._store,
    required this._verifier,
    required this._readDeviceId,
    this._readDeviceName = readWindowsDeviceName,
    this._developerConfig,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  static const String releasedNotice =
      'Bynex Labs released this computer from its credit union. Enter a '
      'setup code to set it up again.';

  static const String invalidConfigNotice =
      "This computer's setup couldn't be confirmed, so it has to be set up "
      'again. Enter your setup code.';

  /// A foreground check this soon after the last one that reached the
  /// server is skipped (Part 3.6).
  static const Duration foregroundQuietPeriod = Duration(minutes: 5);

  final ProvisioningApi _api;
  final ProvisioningStore _store;
  final ConfigVerifier? _verifier;
  final ReadDeviceId _readDeviceId;
  final ReadDeviceName _readDeviceName;
  final CreditUnionConfig? _developerConfig;
  final DateTime Function() _now;

  ProvisioningPhase _phase = ProvisioningPhase.starting;
  CreditUnionConfig? _config;
  ProvisioningFailure? _startFailure;
  String? _setupNotice;
  String? _appId;
  String? _deviceId;
  RegistrationTicket? _ticket;
  Future<StatusCheckOutcome>? _checkInFlight;
  Future<StatusCheckOutcome>? _startCheck;
  DateTime? _lastReachedAt;
  DateTime? _lastCheckedAt;

  ProvisioningPhase get phase => _phase;

  /// The verified config while [phase] is `ready` or `suspended`.
  CreditUnionConfig? get config => _config;

  /// Why [phase] is `failed`.
  ProvisioningFailure? get startFailure => _startFailure;

  /// Shown on the setup screen after a release or a refused config.
  String? get setupNotice => _setupNotice;

  /// When the last status check finished, whatever its result; the
  /// 30-minute timer counts from here.
  DateTime? get lastCheckedAt => _lastCheckedAt;

  /// The status check started by [start], for tests.
  @visibleForTesting
  Future<StatusCheckOutcome>? get statusCheck => _startCheck;

  /// Reads the stored setup. Starts the first status check when there is a
  /// valid config; never waits for it.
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
    _startCheck = checkStatus(StatusCheckTrigger.start);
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

  /// The credit union's own backend answered `403 SERVICE_SUSPENDED`
  /// (Part 3.7): the instant path, which also works when the company
  /// backend can't be reached.
  void markSuspended() {
    if (_phase != ProvisioningPhase.ready) {
      return;
    }
    _phase = ProvisioningPhase.suspended;
    notifyListeners();
  }

  /// "Try again" on the suspended screen.
  Future<StatusCheckOutcome> retryAfterSuspension() async {
    final developerConfig = _developerConfig;
    if (developerConfig != null) {
      // No company backend to ask: go back to sign-in, where the credit
      // union's backend answers again if it's still suspended.
      _becomeReady(developerConfig);
      return StatusCheckOutcome.active;
    }
    return checkStatus(StatusCheckTrigger.retry);
  }

  /// Asks the company backend about this computer (Part 3.4). One check
  /// runs at a time; a second request while one runs gets its result.
  /// Never throws: a failure leaves everything as it was.
  Future<StatusCheckOutcome> checkStatus(StatusCheckTrigger trigger) {
    final running = _checkInFlight;
    if (running != null) {
      return running;
    }
    if (!_canCheck(trigger)) {
      return Future.value(StatusCheckOutcome.skipped);
    }
    final check = _runCheck(_config!).whenComplete(() {
      _checkInFlight = null;
      _lastCheckedAt = _now();
    });
    _checkInFlight = check;
    return check;
  }

  bool _canCheck(StatusCheckTrigger trigger) {
    final hasConfig = _phase == ProvisioningPhase.ready ||
        _phase == ProvisioningPhase.suspended;
    if (_developerConfig != null || !hasConfig || _config == null) {
      return false;
    }
    final lastReached = _lastReachedAt;
    final tooSoon = lastReached != null &&
        _now().difference(lastReached) < foregroundQuietPeriod;
    return !(trigger == StatusCheckTrigger.foreground && tooSoon);
  }

  Future<StatusCheckOutcome> _runCheck(CreditUnionConfig config) async {
    final StatusCheck result;
    try {
      result = await _api.status(config.signedConfig);
    } on ProvisioningException catch (error) {
      if (error.failure == ProvisioningFailure.invalidConfig) {
        _lastReachedAt = _now();
        await _returnToSetup(invalidConfigNotice);
        return StatusCheckOutcome.backToSetup;
      }
      return StatusCheckOutcome.unreachable;
    }
    _lastReachedAt = _now();
    switch (result.status) {
      case DeviceStatus.released:
        await _returnToSetup(releasedNotice);
        return StatusCheckOutcome.backToSetup;
      case DeviceStatus.suspended:
        _becomeSuspended();
        return StatusCheckOutcome.suspended;
      case DeviceStatus.active:
        await _applyActive(result.updatedConfig);
        return StatusCheckOutcome.active;
    }
  }

  /// Back to sign-in if the computer was suspended, with the newer config
  /// when one came and verifies; otherwise the old one stays.
  Future<void> _applyActive(String? updatedSigned) async {
    final updated =
        updatedSigned == null ? null : await _verifyOrNull(updatedSigned);
    if (updated != null && await _tryStore(updatedSigned!)) {
      _config = updated;
    }
    final current = _config;
    if (current != null) {
      _becomeReady(current);
    }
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
      // once more (Part 3.3).
      _ticket = null;
      ticket = await _usableTicket(appId, deviceId);
      return _activateOnceMore(ticket.token, setupCode);
    }
  }

  /// A plain 409 can be two activations meeting at the same moment, so it
  /// is tried once more. A second 409 means the computer is tied to another
  /// credit union (Company Backend — Session Log, Part C.1.3).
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
    }
    try {
      return await _api.activate(
        registrationToken: token,
        setupCode: setupCode,
      );
    } on ProvisioningException catch (error) {
      if (error.failure != ProvisioningFailure.conflict) {
        rethrow;
      }
      throw ProvisioningException(
        ProvisioningFailure.deviceAlreadyTied,
        detail: error.detail,
      );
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
      deviceName: _readDeviceName(),
      platform: devicePlatform,
    );
    _ticket = ticket;
    return ticket;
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
    final changed = _phase != ProvisioningPhase.ready || _config != config;
    _config = config;
    _phase = ProvisioningPhase.ready;
    if (changed) {
      notifyListeners();
    }
  }

  void _becomeSuspended() {
    if (_phase == ProvisioningPhase.suspended) {
      return;
    }
    _phase = ProvisioningPhase.suspended;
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

  /// An updated config that can't be saved isn't used, so the stored and
  /// in-memory configs never disagree.
  Future<bool> _tryStore(String signed) async {
    try {
      await _store.writeConfig(signed);
      return true;
    } on Exception {
      return false;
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
