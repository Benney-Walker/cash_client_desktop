import 'dart:io';

import 'package:cash_client_desktop/provisioning/file_provisioning_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory folder;
  late FileProvisioningStore store;

  setUp(() async {
    final temp = await Directory.systemTemp.createTemp('provisioning_test');
    folder = Directory('${temp.path}${Platform.pathSeparator}Cash Client');
    store = FileProvisioningStore(folder);
  });

  tearDown(() async {
    await folder.parent.delete(recursive: true);
  });

  test('nothing is stored before first launch', () async {
    expect(await store.readAppId(), isNull);
    expect(await store.readConfig(), isNull);
  });

  test('keeps the app ID and config, creating the folder', () async {
    await store.writeAppId('app-1');
    await store.writeConfig('a.b.c');

    final reopened = FileProvisioningStore(folder);
    expect(await reopened.readAppId(), 'app-1');
    expect(await reopened.readConfig(), 'a.b.c');
  });

  test('a new config replaces the old one and leaves no temporary file',
      () async {
    await store.writeConfig('old.config.jws');
    await store.writeConfig('new.config.jws');

    expect(await store.readConfig(), 'new.config.jws');
    final names = folder.listSync().map((entry) => entry.uri.pathSegments.last);
    expect(names, isNot(contains(endsWith('.tmp'))));
  });

  test('deleting the config keeps the app ID', () async {
    await store.writeAppId('app-1');
    await store.writeConfig('a.b.c');

    await store.deleteConfig();
    await store.deleteConfig();

    expect(await store.readConfig(), isNull);
    expect(await store.readAppId(), 'app-1');
  });
}
