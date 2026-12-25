import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';

import '../common/names.dart';
import 'credit_union_config.dart';
import 'device_platform.dart';
import 'provisioning_exception.dart';
import 'provisioning_failure.dart';

/// Checks a signed config (a compact JWS signed with Ed25519) before the app
/// stores or uses it, and again at every start (Company Backend doc,
/// Part 3.5). The backend URL inside is where staff type their passwords,
/// so a config that fails any check is never used.
class ConfigVerifier {
  ConfigVerifier({
    required List<int> publicKey,
    required this.keyId,
    this.allowPlainHttp = kDebugMode,
  }) : _publicKey = SimplePublicKey(publicKey, type: KeyPairType.ed25519);

  /// Reads the base64 raw key from the build (`CONFIG_PUBLIC_KEY`). Throws
  /// [ProvisioningException] (`notConfigured`) when it's missing or isn't a
  /// 32-byte key.
  factory ConfigVerifier.fromBase64({
    required String publicKeyBase64,
    required String keyId,
  }) {
    final List<int> key;
    try {
      key = base64.decode(publicKeyBase64.trim());
    } on FormatException {
      throw const ProvisioningException(
        ProvisioningFailure.notConfigured,
        detail: 'CONFIG_PUBLIC_KEY is not base64',
      );
    }
    if (key.length != ed25519KeyLength) {
      throw const ProvisioningException(
        ProvisioningFailure.notConfigured,
        detail: 'CONFIG_PUBLIC_KEY is not a 32-byte Ed25519 key',
      );
    }
    return ConfigVerifier(publicKey: key, keyId: keyId);
  }

  static const int ed25519KeyLength = 32;
  static const int ed25519SignatureLength = 64;
  static const String expectedAlgorithm = 'EdDSA';
  static const String expectedIssuer = 'bynexlabs';
  static const int supportedConfigVersion = 1;

  final SimplePublicKey _publicKey;
  final String keyId;

  /// Developer builds may use a local `http://` backend; release builds
  /// accept `https://` only.
  final bool allowPlainHttp;

  final Ed25519 _algorithm = Ed25519();

  /// Returns the config's values when every check passes. Throws
  /// [ProvisioningException] (`invalidConfig`) otherwise.
  Future<CreditUnionConfig> verify(
    String signedConfig, {
    required String appId,
    required String deviceId,
  }) async {
    final parts = signedConfig.split('.');
    if (parts.length != 3) {
      throw _invalid('not three parts');
    }
    final header = _decodeJson(parts[0], 'header');
    if (header['alg'] != expectedAlgorithm) {
      throw _invalid('alg is not EdDSA');
    }
    if (header['kid'] != keyId) {
      throw _invalid('signed with another key');
    }

    await _checkSignature(parts);

    final claims = _decodeJson(parts[1], 'payload');
    _checkClaims(claims, appId: appId, deviceId: deviceId);

    return CreditUnionConfig(
      signedConfig: signedConfig,
      creditUnionId: claims['creditUnionId'] as String,
      // Sent in capitals; shown in title case (owner decision, 24 December
      // 2026). The signed config itself is kept as it came.
      creditUnionName: displayName(claims['creditUnionName'] as String),
      backendBaseUrl: _backendUrl(claims['backendBaseUrl']),
      passwordResetUrl: _passwordResetUrl(claims['passwordResetUrl']),
    );
  }

  Future<void> _checkSignature(List<String> parts) async {
    final List<int> signatureBytes;
    try {
      signatureBytes = base64Url.decode(base64Url.normalize(parts[2]));
    } on FormatException {
      throw _invalid('signature is not base64url');
    }
    if (signatureBytes.length != ed25519SignatureLength) {
      throw _invalid('signature has the wrong length');
    }
    final signedBytes = ascii.encode('${parts[0]}.${parts[1]}');
    final valid = await _algorithm.verify(
      signedBytes,
      signature: Signature(signatureBytes, publicKey: _publicKey),
    );
    if (!valid) {
      throw _invalid('signature does not match');
    }
  }

  void _checkClaims(
    Map<String, dynamic> claims, {
    required String appId,
    required String deviceId,
  }) {
    if (claims['iss'] != expectedIssuer) {
      throw _invalid('issuer is not bynexlabs');
    }
    if (claims['configVersion'] != supportedConfigVersion) {
      throw _invalid('unknown config version');
    }
    // Stops a config copied from another computer or another install.
    if (claims['appId'] != appId) {
      throw _invalid('issued to another app ID');
    }
    if (claims['deviceId'] != deviceId) {
      throw _invalid('issued to another device');
    }
    if (claims['platform'] != devicePlatform) {
      throw _invalid('issued for another platform');
    }
    for (final name in ['creditUnionId', 'creditUnionName']) {
      final value = claims[name];
      if (value is! String || value.trim().isEmpty) {
        throw _invalid('$name is missing');
      }
    }
  }

  String _backendUrl(Object? value) {
    if (value is! String) {
      throw _invalid('backendBaseUrl is missing');
    }
    final uri = Uri.tryParse(value.trim());
    final schemeAllowed = uri != null &&
        (uri.scheme == 'https' || (allowPlainHttp && uri.scheme == 'http'));
    if (!schemeAllowed || uri.host.isEmpty) {
      throw _invalid('backendBaseUrl is not an https address');
    }
    final text = value.trim();
    return text.endsWith('/') ? text.substring(0, text.length - 1) : text;
  }

  /// The optional `passwordResetUrl` claim (company backend, 24 December
  /// 2026). An address the app can't use is treated as missing rather than
  /// refusing the config (owner decision): the computer keeps working, and
  /// only "Forgot password?" is affected. The same scheme rule as the
  /// server address applies.
  String? _passwordResetUrl(Object? value) {
    if (value is! String) {
      return null;
    }
    final text = value.trim();
    final uri = Uri.tryParse(text);
    final schemeAllowed = uri != null &&
        (uri.scheme == 'https' || (allowPlainHttp && uri.scheme == 'http'));
    if (!schemeAllowed || uri.host.isEmpty) {
      return null;
    }
    return text;
  }

  Map<String, dynamic> _decodeJson(String part, String name) {
    try {
      final text = utf8.decode(base64Url.decode(base64Url.normalize(part)));
      final decoded = jsonDecode(text);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } on FormatException {
      // Falls through to the error below.
    }
    throw _invalid('$name is not a JSON object');
  }

  ProvisioningException _invalid(String reason) => ProvisioningException(
        ProvisioningFailure.invalidConfig,
        detail: reason,
      );
}
