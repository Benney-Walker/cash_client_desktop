import 'package:cash_client_desktop/provisioning/config_verifier.dart';
import 'package:cash_client_desktop/provisioning/provisioning_exception.dart';
import 'package:cash_client_desktop/provisioning/provisioning_failure.dart';
import 'package:flutter_test/flutter_test.dart';

import 'config_signer.dart';

void main() {
  late ConfigSigner signer;
  late ConfigVerifier verifier;

  setUp(() async {
    signer = await ConfigSigner.create();
    verifier = ConfigVerifier(
      publicKey: signer.publicKey,
      keyId: ConfigSigner.keyId,
      allowPlainHttp: false,
    );
  });

  Future<void> expectRefused(String signed) => expectLater(
        verifier.verify(
          signed,
          appId: ConfigSigner.appId,
          deviceId: ConfigSigner.deviceId,
        ),
        throwsA(isA<ProvisioningException>().having(
          (error) => error.failure,
          'failure',
          ProvisioningFailure.invalidConfig,
        )),
      );

  test('a config signed with the shipped key gives its values', () async {
    final signed = await signer.sign();

    final config = await verifier.verify(
      signed,
      appId: ConfigSigner.appId,
      deviceId: ConfigSigner.deviceId,
    );

    expect(config.creditUnionName, 'Tarkwa Credit Union');
    expect(config.backendBaseUrl, 'https://api.tarkwacu.com');
    expect(config.creditUnionId, '5e8a2b1c-7f3d-4a6e-9b0c-1d2e3f4a5b6c');
    expect(config.signedConfig, signed);
    expect(config.isDeveloperOverride, isFalse);
  });

  test('the reset website address comes from the config', () async {
    final config = await verifier.verify(
      await signer.sign(),
      appId: ConfigSigner.appId,
      deviceId: ConfigSigner.deviceId,
    );

    expect(
        config.passwordResetUrl, 'https://reset.tarkwacu.com/password-reset');
  });

  test('a missing or unusable reset address is left out, not refused',
      () async {
    for (final value in [null, 'http://reset.tarkwacu.com', 'not a url', 42]) {
      final config = await verifier.verify(
        await signer.sign(overrides: {'passwordResetUrl': value}),
        appId: ConfigSigner.appId,
        deviceId: ConfigSigner.deviceId,
      );
      expect(config.passwordResetUrl, isNull, reason: '$value');
      expect(config.backendBaseUrl, 'https://api.tarkwacu.com');
    }
  });

  test('a name sent in capitals is shown in title case', () async {
    final signed = await signer.sign(
        overrides: {'creditUnionName': 'TARKWA CREDIT UNION'});

    final config = await verifier.verify(
      signed,
      appId: ConfigSigner.appId,
      deviceId: ConfigSigner.deviceId,
    );

    expect(config.creditUnionName, 'Tarkwa Credit Union');
    expect(config.signedConfig, signed);
  });

  test('a trailing slash on the backend address is dropped', () async {
    final signed = await signer.sign(
      overrides: {'backendBaseUrl': 'https://api.tarkwacu.com/'},
    );

    final config = await verifier.verify(
      signed,
      appId: ConfigSigner.appId,
      deviceId: ConfigSigner.deviceId,
    );

    expect(config.backendBaseUrl, 'https://api.tarkwacu.com');
  });

  test('a changed payload is refused', () async {
    final signed = await signer.sign();
    final other = await signer.sign(
      overrides: {'backendBaseUrl': 'https://fake.example'},
    );
    final parts = signed.split('.');
    final tampered = '${parts[0]}.${other.split('.')[1]}.${parts[2]}';

    await expectRefused(tampered);
  });

  test('a config signed with another key is refused', () async {
    final stranger = await ConfigSigner.create();

    await expectRefused(await stranger.sign());
  });

  test('only EdDSA with the shipped key id is accepted', () async {
    await expectRefused(
      await signer.sign(header: {'kid': ConfigSigner.keyId, 'alg': 'none'}),
    );
    await expectRefused(
      await signer.sign(header: {'kid': ConfigSigner.keyId, 'alg': 'HS256'}),
    );
    await expectRefused(
      await signer.sign(header: {'kid': 'other-key', 'alg': 'EdDSA'}),
    );
  });

  test('a config for another install, device or platform is refused',
      () async {
    await expectRefused(await signer.sign(overrides: {'appId': 'other'}));
    await expectRefused(await signer.sign(overrides: {'deviceId': 'other'}));
    await expectRefused(await signer.sign(overrides: {'platform': 'ANDROID'}));
  });

  test('the wrong issuer or an unknown version is refused', () async {
    await expectRefused(await signer.sign(overrides: {'iss': 'someone'}));
    await expectRefused(await signer.sign(overrides: {'configVersion': 2}));
  });

  test('an http or missing backend address is refused', () async {
    await expectRefused(
      await signer.sign(overrides: {'backendBaseUrl': 'http://api.test'}),
    );
    await expectRefused(
      await signer.sign(overrides: {'backendBaseUrl': null}),
    );
  });

  test('a missing credit union name is refused', () async {
    await expectRefused(await signer.sign(overrides: {'creditUnionName': ''}));
  });

  test('text that is not a signed config is refused', () async {
    await expectRefused('');
    await expectRefused('one.two');
    await expectRefused('a.b.c');
  });

  test('the build key must be a 32-byte base64 key', () {
    expect(
      () => ConfigVerifier.fromBase64(publicKeyBase64: '', keyId: 'k'),
      throwsA(isA<ProvisioningException>().having(
        (error) => error.failure,
        'failure',
        ProvisioningFailure.notConfigured,
      )),
    );
    expect(
      () => ConfigVerifier.fromBase64(publicKeyBase64: 'not base64!', keyId: 'k'),
      throwsA(isA<ProvisioningException>()),
    );
    expect(
      ConfigVerifier.fromBase64(
        publicKeyBase64: signer.publicKeyBase64,
        keyId: 'k',
      ),
      isA<ConfigVerifier>(),
    );
  });
}
