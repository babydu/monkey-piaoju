import 'dart:typed_data';

import 'local_sync_file_stub.dart'
    if (dart.library.io) 'local_sync_file_io.dart';

Future<bool> localSyncFileExists(String path) => localSyncFileExistsImpl(path);

Future<Uint8List> readLocalSyncFileBytes(String path) =>
    readLocalSyncFileBytesImpl(path);

Future<void> writeLocalSyncFileBytes(String path, Uint8List bytes) =>
    writeLocalSyncFileBytesImpl(path, bytes);

Future<String> localSyncRestoreCacheDirectoryPath() =>
    localSyncRestoreCacheDirectoryPathImpl();
