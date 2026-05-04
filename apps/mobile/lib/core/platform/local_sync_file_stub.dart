import 'dart:typed_data';

Future<bool> localSyncFileExistsImpl(String path) async => false;

Future<Uint8List> readLocalSyncFileBytesImpl(String path) async {
  throw UnsupportedError('当前平台不支持读取本地同步文件');
}

Future<void> writeLocalSyncFileBytesImpl(String path, Uint8List bytes) async {
  throw UnsupportedError('当前平台不支持写入本地同步文件');
}

Future<String> localSyncRestoreCacheDirectoryPathImpl() async {
  throw UnsupportedError('当前平台不支持创建恢复缓存目录');
}
