import 'image_import_service.dart';

class WebImageImportService implements ImageImportService {
  @override
  Future<String?> importFromGallery({required String ticketId}) async {
    return null;
  }

  @override
  Future<String?> importFromCamera({required String ticketId}) async {
    return null;
  }
}

ImageImportService createPlatformImageImportService() =>
    WebImageImportService();
