import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'cloud_vision_service.dart';
import 'local_ocr_service.dart';
import 'local_ocr_service_factory.dart';

final localOcrServiceProvider = Provider<LocalOcrService>((ref) {
  return createLocalOcrService();
});

final cloudVisionApiClientProvider = Provider<CloudVisionApiClient>((ref) {
  return CloudVisionApiClient();
});

final cloudVisionServiceProvider = Provider<CloudVisionService>((ref) {
  return CloudVisionService(
    apiClient: ref.watch(cloudVisionApiClientProvider),
  );
});
