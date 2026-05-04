class AppConfig {
  static const _defaultPocketBaseUrl = 'https://your-pocketbase.example.com';
  static const pocketBaseUnavailableMessage = '当前版本暂未连接云端服务，请稍后再试';
  static const trialMemberDuration = Duration(hours: 72);

  static const pocketBaseUrl = String.fromEnvironment(
    'POCKETBASE_URL',
    defaultValue: _defaultPocketBaseUrl,
  );

  static const enableDemoSeed = bool.fromEnvironment(
    'ENABLE_DEMO_SEED',
    defaultValue: false,
  );

  static bool get hasPocketBaseConfigured =>
      isConfiguredPocketBaseUrl(pocketBaseUrl);

  static bool isConfiguredPocketBaseUrl(String? url) {
    final normalized = url?.trim();
    return normalized != null &&
        normalized.isNotEmpty &&
        normalized != _defaultPocketBaseUrl;
  }

  static const pocketBaseTicketCollection = String.fromEnvironment(
    'POCKETBASE_TICKET_COLLECTION',
    defaultValue: 'piaoju',
  );

  static const pocketBaseTicketImageCollection = String.fromEnvironment(
    'POCKETBASE_TICKET_IMAGE_COLLECTION',
    defaultValue: 'ticket_images',
  );

  static const pocketBaseTicketImageField = String.fromEnvironment(
    'POCKETBASE_TICKET_IMAGE_FIELD',
    defaultValue: 'originalImage',
  );
}
