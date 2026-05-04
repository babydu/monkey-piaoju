abstract class ImageImportService {
  Future<String?> importFromGallery({required String ticketId});

  Future<String?> importFromCamera({required String ticketId});
}
