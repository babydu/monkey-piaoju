import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<bool> localSyncFileExistsImpl(String path) async => File(path).exists();

Future<Uint8List> readLocalSyncFileBytesImpl(String path) async =>
    File(path).readAsBytes();

Future<void> writeLocalSyncFileBytesImpl(String path, Uint8List bytes) async {
  final file = File(path);
  await file.parent.create(recursive: true);
  await file.writeAsBytes(bytes, flush: true);
}

Future<String> localSyncRestoreCacheDirectoryPathImpl() async {
  final directory = await getApplicationDocumentsDirectory();
  final restoreDirectory = Directory(
    p.join(directory.path, 'cloud_restore_cache'),
  );
  if (!restoreDirectory.existsSync()) {
    await restoreDirectory.create(recursive: true);
  }
  return restoreDirectory.path;
}
