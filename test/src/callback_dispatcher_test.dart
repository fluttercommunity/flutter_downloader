import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_downloader/src/callback_dispatcher.dart';
import 'package:flutter_test/flutter_test.dart';

final _events = <List<Object>>[];

@pragma('vm:entry-point')
void _downloadCallback(String id, int status, int progress) {
  _events.add([id, status, progress]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const backgroundChannel = MethodChannel('vn.hunghd/downloader_background');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];

  Future<void> sendEvent(List<Object> arguments) {
    return messenger.handlePlatformMessage(
      backgroundChannel.name,
      backgroundChannel.codec.encodeMethodCall(MethodCall('', arguments)),
      (_) {},
    );
  }

  setUp(() {
    calls.clear();
    _events.clear();
    messenger.setMockMethodCallHandler(backgroundChannel, (call) async {
      calls.add(call);
      return null;
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(backgroundChannel, null);
  });

  test('notifies the platform that the dispatcher is initialized', () {
    callbackDispatcher();

    expect(calls.single.method, 'didInitializeDispatcher');
  });

  test('forwards events to the registered callback', () async {
    final handle = PluginUtilities.getCallbackHandle(_downloadCallback)!;
    callbackDispatcher();

    await sendEvent([handle.toRawHandle(), 'id', 2, 50]);

    expect(_events, [
      ['id', 2, 50],
    ]);
  });

  test('ignores events for a callback that is not registered', () async {
    callbackDispatcher();

    await sendEvent([0, 'id', 2, 50]);

    expect(_events, isEmpty);
  });
}
