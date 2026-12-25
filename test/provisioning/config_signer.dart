import 'dart:convert';

import 'package:cryptography/cryptography.dart';

/// Signs configs the way the company backend does (compact JWS, EdDSA), so
/// tests can check the app's verification with a real Ed25519 key pair.
class ConfigSigner {
  ConfigSigner._(this._keyPair, this.publicKey);

  static const String keyId = 'bynex-config-1';
  static const String appId = '0f8fad5b-d9cb-469f-a165-70867728950e';
  static const String deviceId = '3f2504e0-4f89-11d3-9a0c-0305e82c3301';

  static Future<ConfigSigner> create() async {
    final keyPair = await Ed25519().newKeyPair();
    final publicKey = await keyPair.extractPublicKey();
    return ConfigSigner._(keyPair, publicKey.bytes);
  }

  final SimpleKeyPair _keyPair;
  final List<int> publicKey;

  String get publicKeyBase64 => base64.encode(publicKey);

  /// The claims of a valid config, with any of them replaced.
  static Map<String, Object?> claims({
    Map<String, Object?> overrides = const {},
  }) =>
      {
        'iss': 'bynexlabs',
        'sub': '9b2f6c1e-3d4a-4f5b-8c7d-0e1f2a3b4c5d',
        'appId': appId,
        'deviceId': deviceId,
        'platform': 'WINDOWS',
        'creditUnionId': '5e8a2b1c-7f3d-4a6e-9b0c-1d2e3f4a5b6c',
        'creditUnionName': 'Tarkwa Credit Union',
        'backendBaseUrl': 'https://api.tarkwacu.com',
        'passwordResetUrl': 'https://reset.tarkwacu.com/password-reset',
        'configVersion': 1,
        'iat': 1764838440,
        ...overrides,
      };

  Future<String> sign({
    Map<String, Object?> overrides = const {},
    Map<String, Object?> header = const {'kid': keyId, 'alg': 'EdDSA'},
  }) async {
    final head = _encode(header);
    final body = _encode(claims(overrides: overrides));
    final signature = await Ed25519().sign(
      ascii.encode('$head.$body'),
      keyPair: _keyPair,
    );
    return '$head.$body.${_base64Url(signature.bytes)}';
  }

  static String _encode(Map<String, Object?> json) =>
      _base64Url(utf8.encode(jsonEncode(json)));

  static String _base64Url(List<int> bytes) =>
      base64Url.encode(bytes).replaceAll('=', '');
}
