import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DownloadTaskStatus', () {
    test('fromInt maps every known value', () {
      expect(DownloadTaskStatus.fromInt(0), DownloadTaskStatus.undefined);
      expect(DownloadTaskStatus.fromInt(1), DownloadTaskStatus.enqueued);
      expect(DownloadTaskStatus.fromInt(2), DownloadTaskStatus.running);
      expect(DownloadTaskStatus.fromInt(3), DownloadTaskStatus.complete);
      expect(DownloadTaskStatus.fromInt(4), DownloadTaskStatus.failed);
      expect(DownloadTaskStatus.fromInt(5), DownloadTaskStatus.canceled);
      expect(DownloadTaskStatus.fromInt(6), DownloadTaskStatus.paused);
    });

    test('fromInt matches the index of each value', () {
      for (final status in DownloadTaskStatus.values) {
        expect(DownloadTaskStatus.fromInt(status.index), status);
      }
    });

    test('fromInt throws on unknown value', () {
      expect(() => DownloadTaskStatus.fromInt(-1), throwsArgumentError);
      expect(() => DownloadTaskStatus.fromInt(7), throwsArgumentError);
    });
  });

  group('DownloadTask', () {
    DownloadTask createTask({String taskId = 'id', bool allowCellular = true}) {
      return DownloadTask(
        taskId: taskId,
        status: DownloadTaskStatus.running,
        progress: 42,
        url: 'https://example.com/file.pdf',
        filename: 'file.pdf',
        savedDir: '/downloads',
        timeCreated: 1700000000000,
        allowCellular: allowCellular,
      );
    }

    test('tasks with the same fields are equal', () {
      expect(createTask(), createTask());
      expect(createTask().hashCode, createTask().hashCode);
    });

    test('tasks with different fields are not equal', () {
      expect(createTask(), isNot(createTask(taskId: 'other')));
      expect(createTask(), isNot(createTask(allowCellular: false)));
    });

    test('toString contains all fields', () {
      expect(
        createTask().toString(),
        'DownloadTask(taskId: id, status: DownloadTaskStatus.running, progress: 42, url: https://example.com/file.pdf, filename: file.pdf, savedDir: /downloads, timeCreated: 1700000000000, allowCellular: true)',
      );
    });
  });
}
