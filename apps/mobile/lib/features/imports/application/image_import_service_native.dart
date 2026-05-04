import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'import_file_namer.dart';
import 'image_import_service.dart';

class NativeImageImportService implements ImageImportService {
  NativeImageImportService({ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<String?> importFromGallery({required String ticketId}) async {
    return _importFromSource(
      ticketId: ticketId,
      source: ImageSource.gallery,
    );
  }

  @override
  Future<String?> importFromCamera({required String ticketId}) async {
    return _importFromSource(
      ticketId: ticketId,
      source: ImageSource.camera,
    );
  }

  Future<String?> _importFromSource({
    required String ticketId,
    required ImageSource source,
  }) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile == null) {
      return null;
    }

    final documentsDirectory = await getApplicationDocumentsDirectory();
    final importDirectory = Directory(
      p.join(documentsDirectory.path, 'ticket_images'),
    );
    if (!importDirectory.existsSync()) {
      await importDirectory.create(recursive: true);
    }

    final extension = p.extension(pickedFile.path).toLowerCase();
    final savedFile = File(
      p.join(
        importDirectory.path,
        buildOriginalImageFileName(ticketId, extension),
      ),
    );

    await File(pickedFile.path).copy(savedFile.path);

    return savedFile.path;
  }
}

ImageImportService createPlatformImageImportService() =>
    NativeImageImportService();
