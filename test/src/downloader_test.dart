import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:flutter_test/flutter_test.dart';

@pragma('vm:entry-point')
void _downloadCallback(String id, int status, int progress) {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('vn.hunghd/downloader');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final savedDir = Directory.systemTemp.path;
  final calls = <MethodCall>[];
  Object? result;
  PlatformException? exception;

  setUpAll(() async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (exception != null) {
        throw exception!;
      }
      return result;
    });

    await FlutterDownloader.initialize(ignoreSsl: true);
  });

  setUp(() {
    calls.clear();
    result = null;
    exception = null;
  });

  tearDownAll(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  group('initialize', () {
    test('marks the plugin as initialized', () {
      expect(FlutterDownloader.initialized, isTrue);
      expect(FlutterDownloader.debug, isFalse);
    });

    test('throws when called more than once', () {
      expect(FlutterDownloader.initialize, throwsAssertionError);
    });
  });

  group('enqueue', () {
    test('returns the id of the created task', () async {
      result = 'id';

      final taskId = await FlutterDownloader.enqueue(
        url: 'https://example.com/file.pdf',
        savedDir: savedDir,
        fileName: 'file.pdf',
        headers: {'auth': 'token'},
        showNotification: false,
        openFileFromNotification: false,
        requiresStorageNotLow: false,
        saveInPublicStorage: true,
        allowCellular: false,
        timeout: 5000,
      );

      expect(taskId, 'id');
      expect(calls.single.method, 'enqueue');
      expect(calls.single.arguments, {
        'url': 'https://example.com/file.pdf',
        'saved_dir': savedDir,
        'file_name': 'file.pdf',
        'headers': jsonEncode({'auth': 'token'}),
        'show_notification': false,
        'open_file_from_notification': false,
        'requires_storage_not_low': false,
        'save_in_public_storage': true,
        'timeout': 5000,
        'allow_cellular': false,
      });
    });

    test('uses default values', () async {
      result = 'id';

      await FlutterDownloader.enqueue(
        url: 'https://example.com/file.pdf',
        savedDir: savedDir,
      );

      expect(calls.single.arguments, {
        'url': 'https://example.com/file.pdf',
        'saved_dir': savedDir,
        'file_name': null,
        'headers': '{}',
        'show_notification': true,
        'open_file_from_notification': true,
        'requires_storage_not_low': true,
        'save_in_public_storage': false,
        'timeout': 15000,
        'allow_cellular': true,
      });
    });

    test('returns null when the platform returns null', () async {
      final taskId = await FlutterDownloader.enqueue(
        url: 'https://example.com/file.pdf',
        savedDir: savedDir,
      );

      expect(taskId, isNull);
    });

    test('returns null when the platform throws', () async {
      exception = PlatformException(code: 'error');

      final taskId = await FlutterDownloader.enqueue(
        url: 'https://example.com/file.pdf',
        savedDir: savedDir,
      );

      expect(taskId, isNull);
    });

    test('throws when savedDir does not exist', () {
      expect(
        () => FlutterDownloader.enqueue(
          url: 'https://example.com/file.pdf',
          savedDir: '$savedDir/does_not_exist',
        ),
        throwsAssertionError,
      );
    });
  });

  group('loadTasks', () {
    test('returns the loaded tasks', () async {
      result = [
        {
          'task_id': 'first',
          'status': 3,
          'progress': 100,
          'url': 'https://example.com/first.pdf',
          'file_name': 'first.pdf',
          'saved_dir': savedDir,
          'time_created': 1700000000000,
          'allow_cellular': false,
        },
        {
          'task_id': 'second',
          'status': 2,
          'progress': 50,
          'url': 'https://example.com/second.pdf',
          'file_name': null,
          'saved_dir': savedDir,
          'time_created': 1700000000001,
        },
      ];

      final tasks = await FlutterDownloader.loadTasks();

      expect(calls.single.method, 'loadTasks');
      expect(tasks, [
        DownloadTask(
          taskId: 'first',
          status: DownloadTaskStatus.complete,
          progress: 100,
          url: 'https://example.com/first.pdf',
          filename: 'first.pdf',
          savedDir: savedDir,
          timeCreated: 1700000000000,
          allowCellular: false,
        ),
        DownloadTask(
          taskId: 'second',
          status: DownloadTaskStatus.running,
          progress: 50,
          url: 'https://example.com/second.pdf',
          filename: null,
          savedDir: savedDir,
          timeCreated: 1700000000001,
          allowCellular: true,
        ),
      ]);
    });

    test('returns null when the platform returns null', () async {
      expect(await FlutterDownloader.loadTasks(), isNull);
    });

    test('returns null when the platform throws', () async {
      exception = PlatformException(code: 'error');

      expect(await FlutterDownloader.loadTasks(), isNull);
    });
  });

  group('loadTasksWithRawQuery', () {
    test('returns the loaded tasks', () async {
      result = [
        {
          'task_id': 'id',
          'status': 3,
          'progress': 100,
          'url': 'https://example.com/file.pdf',
          'file_name': 'file.pdf',
          'saved_dir': savedDir,
          'time_created': 1700000000000,
          'allow_cellular': true,
        },
      ];

      final tasks = await FlutterDownloader.loadTasksWithRawQuery(
        query: 'SELECT * FROM task WHERE status=3',
      );

      expect(calls.single.method, 'loadTasksWithRawQuery');
      expect(calls.single.arguments, {
        'query': 'SELECT * FROM task WHERE status=3',
      });
      expect(tasks, [
        DownloadTask(
          taskId: 'id',
          status: DownloadTaskStatus.complete,
          progress: 100,
          url: 'https://example.com/file.pdf',
          filename: 'file.pdf',
          savedDir: savedDir,
          timeCreated: 1700000000000,
          allowCellular: true,
        ),
      ]);
    });

    test('returns null when the platform throws', () async {
      exception = PlatformException(code: 'error');

      final tasks = await FlutterDownloader.loadTasksWithRawQuery(
        query: 'SELECT * FROM task',
      );

      expect(tasks, isNull);
    });
  });

  test('cancel cancels the task', () async {
    await FlutterDownloader.cancel(taskId: 'id');

    expect(calls.single.method, 'cancel');
    expect(calls.single.arguments, {'task_id': 'id'});
  });

  test('cancelAll cancels all tasks', () async {
    await FlutterDownloader.cancelAll();

    expect(calls.single.method, 'cancelAll');
    expect(calls.single.arguments, isNull);
  });

  test('pause pauses the task', () async {
    await FlutterDownloader.pause(taskId: 'id');

    expect(calls.single.method, 'pause');
    expect(calls.single.arguments, {'task_id': 'id'});
  });

  group('resume', () {
    test('returns the id of the new task', () async {
      result = 'new_id';

      final taskId = await FlutterDownloader.resume(
        taskId: 'id',
        requiresStorageNotLow: false,
        timeout: 5000,
      );

      expect(taskId, 'new_id');
      expect(calls.single.method, 'resume');
      expect(calls.single.arguments, {
        'task_id': 'id',
        'requires_storage_not_low': false,
        'timeout': 5000,
      });
    });

    test('returns null when the platform throws', () async {
      exception = PlatformException(code: 'error');

      expect(await FlutterDownloader.resume(taskId: 'id'), isNull);
    });
  });

  group('retry', () {
    test('returns the id of the new task', () async {
      result = 'new_id';

      final taskId = await FlutterDownloader.retry(taskId: 'id');

      expect(taskId, 'new_id');
      expect(calls.single.method, 'retry');
      expect(calls.single.arguments, {
        'task_id': 'id',
        'requires_storage_not_low': true,
        'timeout': 15000,
      });
    });

    test('returns null when the platform throws', () async {
      exception = PlatformException(code: 'error');

      expect(await FlutterDownloader.retry(taskId: 'id'), isNull);
    });
  });

  test('remove removes the task', () async {
    await FlutterDownloader.remove(taskId: 'id', shouldDeleteContent: true);

    expect(calls.single.method, 'remove');
    expect(calls.single.arguments, {
      'task_id': 'id',
      'should_delete_content': true,
    });
  });

  group('open', () {
    test('returns true when the file can be opened', () async {
      result = true;

      expect(await FlutterDownloader.open(taskId: 'id'), isTrue);
      expect(calls.single.method, 'open');
      expect(calls.single.arguments, {'task_id': 'id'});
    });

    test('returns false when the file cannot be opened', () async {
      result = false;

      expect(await FlutterDownloader.open(taskId: 'id'), isFalse);
    });

    test('returns false when the platform throws', () async {
      exception = PlatformException(code: 'error');

      expect(await FlutterDownloader.open(taskId: 'id'), isFalse);
    });
  });

  group('registerCallback', () {
    test('registers the callback', () async {
      final handle = PluginUtilities.getCallbackHandle(_downloadCallback)!;

      await FlutterDownloader.registerCallback(_downloadCallback, step: 5);

      expect(calls.single.method, 'registerCallback');
      expect(calls.single.arguments, [handle.toRawHandle(), 5]);
    });

    test('throws when step is out of range', () {
      expect(
        () => FlutterDownloader.registerCallback(_downloadCallback, step: -1),
        throwsAssertionError,
      );
      expect(
        () => FlutterDownloader.registerCallback(_downloadCallback, step: 101),
        throwsAssertionError,
      );
    });
  });
}
