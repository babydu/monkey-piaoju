String buildOriginalImageFileName(String ticketId, String extension) {
  return '${ticketId}_original${_normalizeExtension(extension, '.jpg')}';
}

String buildPdfSourceFileName(String batchId, String extension) {
  return '${batchId}_source${_normalizeExtension(extension, '.pdf')}';
}

String buildPdfPageImageFileName(String ticketId, int pageNumber) {
  final normalizedPage = pageNumber.toString().padLeft(3, '0');
  return '${ticketId}_page_$normalizedPage.png';
}

String _normalizeExtension(String extension, String fallback) {
  if (extension.isEmpty) {
    return fallback;
  }

  return extension.startsWith('.')
      ? extension.toLowerCase()
      : '.${extension.toLowerCase()}';
}
