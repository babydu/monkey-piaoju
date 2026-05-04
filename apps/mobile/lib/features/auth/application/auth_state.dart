enum AuthMode { guest, authenticated }

class AuthState {
  const AuthState({
    required this.mode,
    required this.isMember,
    required this.isSuperAdmin,
    required this.memberLabel,
    required this.syncStatus,
    required this.cloudSpaceLabel,
    this.memberStatus,
    this.memberPlan,
    this.trialEndsAt,
    this.cloudSpaceUsed,
    this.cloudSpaceQuota,
    this.userId,
    this.phone,
    this.token,
  });

  const AuthState.guest()
      : mode = AuthMode.guest,
        isMember = false,
        isSuperAdmin = false,
        memberLabel = '未开通',
        syncStatus = '未登录，不启用云端保存',
        cloudSpaceLabel = '0 MB / 0 MB',
        memberStatus = null,
        memberPlan = null,
        trialEndsAt = null,
        cloudSpaceUsed = null,
        cloudSpaceQuota = null,
        userId = null,
        phone = null,
        token = null;

  final AuthMode mode;
  final String? userId;
  final String? phone;
  final String? token;
  final String? memberStatus;
  final String? memberPlan;
  final DateTime? trialEndsAt;
  final double? cloudSpaceUsed;
  final double? cloudSpaceQuota;
  final bool isMember;
  final bool isSuperAdmin;
  final String memberLabel;
  final String syncStatus;
  final String cloudSpaceLabel;

  bool get isGuest => mode == AuthMode.guest;
  bool get isAuthenticated => mode == AuthMode.authenticated;

  bool get hasActiveTrial {
    final endsAt = trialEndsAt?.toUtc();
    if (isGuest || endsAt == null) {
      return false;
    }
    return endsAt.isAfter(DateTime.now().toUtc());
  }

  bool get trialExpired {
    final endsAt = trialEndsAt?.toUtc();
    if (isGuest || endsAt == null) {
      return false;
    }
    return !endsAt.isAfter(DateTime.now().toUtc());
  }

  bool get hasMemberAccess => isSuperAdmin || isMember || hasActiveTrial;

  bool get canRenewTrial {
    if (!isAuthenticated || isSuperAdmin || isMember) {
      return false;
    }

    final endsAt = trialEndsAt?.toUtc();
    if (endsAt == null) {
      return true;
    }

    final now = DateTime.now().toUtc();
    if (!endsAt.isAfter(now)) {
      return true;
    }

    return endsAt.difference(now) <= const Duration(hours: 12);
  }

  String get trialStatusLabel {
    if (isGuest) {
      return '登录后可开启 3 天试用会员';
    }
    if (isSuperAdmin) {
      return '开发者账号，无需试用续期';
    }
    if (isMember) {
      return '已开通付费会员';
    }
    final endsAt = trialEndsAt?.toUtc();
    if (endsAt == null) {
      return '未开始试用，可立即开启 3 天试用';
    }
    final formattedEndsAt = _formatDateTime(endsAt);
    if (hasActiveTrial) {
      return '试用至 $formattedEndsAt';
    }
    return '试用已于 $formattedEndsAt 到期，可立即续期';
  }

  String get displayName {
    if (isGuest) {
      return '游客模式';
    }
    final normalizedPhone = phone?.trim();
    if (normalizedPhone != null && normalizedPhone.isNotEmpty) {
      return normalizedPhone;
    }
    return '已登录账号';
  }

  String get description {
    if (isGuest) {
      return '当前设备本地可用，绑定手机号后可升级为会员账号。';
    }
    if (isSuperAdmin) {
      return '当前账号为开发者维护账号，已拥有全部会员能力。';
    }
    if (hasActiveTrial) {
      return '当前账号处于试用会员期内，可继续体验云端保存与 AI 能力。';
    }
    return '当前账号已连接云端服务，可继续同步会员状态与后续云能力。';
  }

  Map<String, dynamic> toJson() {
    return {
      'mode': mode.name,
      'userId': userId,
      'phone': phone,
      'token': token,
      'memberStatus': memberStatus,
      'memberPlan': memberPlan,
      'trialEndsAt': trialEndsAt?.toUtc().toIso8601String(),
      'cloudSpaceUsed': cloudSpaceUsed,
      'cloudSpaceQuota': cloudSpaceQuota,
      'isMember': isMember,
      'isSuperAdmin': isSuperAdmin,
      'memberLabel': memberLabel,
      'syncStatus': syncStatus,
      'cloudSpaceLabel': cloudSpaceLabel,
    };
  }

  factory AuthState.fromJson(Map<String, dynamic> json) {
    final modeName = json['mode']?.toString();
    final mode = modeName == AuthMode.authenticated.name
        ? AuthMode.authenticated
        : AuthMode.guest;
    final memberStatus = _asString(json['memberStatus']);
    final memberPlan = _asString(json['memberPlan']);
    final trialEndsAt = _asDateTime(json['trialEndsAt']);
    final cloudSpaceUsed = _asDouble(json['cloudSpaceUsed']);
    final cloudSpaceQuota = _asDouble(json['cloudSpaceQuota']);
    final isMember = _asBool(json['isMember']) ?? false;
    final isSuperAdmin = _asBool(json['isSuperAdmin']) ?? false;
    final hasActiveTrial = _hasActiveTrial(trialEndsAt);

    return AuthState(
      mode: mode,
      userId: _asString(json['userId']),
      phone: _asString(json['phone']),
      token: _asString(json['token']),
      memberStatus: memberStatus,
      memberPlan: memberPlan,
      trialEndsAt: trialEndsAt,
      cloudSpaceUsed: cloudSpaceUsed,
      cloudSpaceQuota: cloudSpaceQuota,
      isMember: isMember,
      isSuperAdmin: isSuperAdmin,
      memberLabel: _buildMemberLabel(
        isSuperAdmin: isSuperAdmin,
        memberPlan: memberPlan ?? '',
        memberStatus: memberStatus ?? '',
        isMember: isMember,
        hasActiveTrial: hasActiveTrial,
        hasTrialRecord: trialEndsAt != null,
      ),
      syncStatus: mode == AuthMode.guest
          ? '未登录，不启用云端保存'
          : _buildSyncStatus(
              isSuperAdmin: isSuperAdmin,
              isMember: isMember,
              hasActiveTrial: hasActiveTrial,
            ),
      cloudSpaceLabel: _formatCloudSpaceLabel(
        used: cloudSpaceUsed,
        quota: cloudSpaceQuota,
      ),
    );
  }

  factory AuthState.fromPocketBasePayload(
    Map<String, dynamic> payload, {
    String? fallbackPhone,
    String? fallbackToken,
  }) {
    final record = _asMap(payload['record']) ??
        _asMap(payload['user']) ??
        _asMap(payload['data']) ??
        payload;
    final token = _asString(payload['token']) ?? fallbackToken;
    final phone = _asString(record['phone']) ?? fallbackPhone;
    final userId = _asString(record['id']);
    final memberPlan = _asString(record['memberPlan']) ??
        _asString(record['membershipPlan']) ??
        _asString(payload['memberPlan']) ??
        _asString(payload['membershipPlan']) ??
        '';
    final memberStatus = _asString(record['memberStatus']) ??
        _asString(payload['memberStatus']) ??
        '';
    final trialEndsAt = _asDateTime(record['trialEndsAt']) ??
        _asDateTime(record['trialExpireAt']) ??
        _asDateTime(record['trialExpiresAt']) ??
        _asDateTime(payload['trialEndsAt']) ??
        _asDateTime(payload['trialExpireAt']) ??
        _asDateTime(payload['trialExpiresAt']);
    final cloudSpaceUsed = _asDouble(record['cloudSpaceUsed']) ??
        _asDouble(payload['cloudSpaceUsed']);
    final cloudSpaceQuota = _asDouble(record['cloudSpaceQuota']) ??
        _asDouble(payload['cloudSpaceQuota']);
    final explicitSuperAdmin = _asBool(record['isSuperAdmin']) ??
        _asBool(payload['isSuperAdmin']) ??
        _looksLikeSuperAdmin(record['role']) ??
        _looksLikeSuperAdmin(payload['role']) ??
        false;
    final explicitMember =
        _asBool(record['isMember']) ?? _asBool(payload['isMember']);
    final isMember = explicitMember ??
        _looksLikeMember(value: memberStatus) ??
        _looksLikeMember(value: memberPlan) ??
        false;
    final hasActiveTrial = _hasActiveTrial(trialEndsAt);
    final memberLabel = _buildMemberLabel(
      isSuperAdmin: explicitSuperAdmin,
      memberPlan: memberPlan,
      memberStatus: memberStatus,
      isMember: isMember,
      hasActiveTrial: hasActiveTrial,
      hasTrialRecord: trialEndsAt != null,
    );
    final syncStatus = _buildSyncStatus(
      isSuperAdmin: explicitSuperAdmin,
      isMember: isMember,
      hasActiveTrial: hasActiveTrial,
    );
    final cloudSpaceLabel = _formatCloudSpaceLabel(
      used: cloudSpaceUsed,
      quota: cloudSpaceQuota,
    );

    if (token == null && userId == null && phone == null) {
      return const AuthState.guest();
    }

    return AuthState(
      mode: AuthMode.authenticated,
      userId: userId,
      phone: phone,
      token: token,
      memberStatus: memberStatus.isEmpty ? null : memberStatus,
      memberPlan: memberPlan.isEmpty ? null : memberPlan,
      trialEndsAt: trialEndsAt,
      cloudSpaceUsed: cloudSpaceUsed,
      cloudSpaceQuota: cloudSpaceQuota,
      isMember: isMember,
      isSuperAdmin: explicitSuperAdmin,
      memberLabel: memberLabel,
      syncStatus: syncStatus,
      cloudSpaceLabel: cloudSpaceLabel,
    );
  }

  static String? _asString(Object? value) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty || text == 'null') {
      return null;
    }
    return text;
  }

  static bool? _asBool(Object? value) {
    if (value is bool) {
      return value;
    }
    final text = value?.toString().trim().toLowerCase();
    if (text == 'true' || text == '1') {
      return true;
    }
    if (text == 'false' || text == '0') {
      return false;
    }
    return null;
  }

  static double? _asDouble(Object? value) {
    if (value is num) {
      return value.toDouble();
    }
    final text = value?.toString().trim();
    if (text == null || text.isEmpty || text == 'null') {
      return null;
    }
    return double.tryParse(text);
  }

  static DateTime? _asDateTime(Object? value) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty || text == 'null') {
      return null;
    }
    return DateTime.tryParse(text)?.toUtc();
  }

  static Map<String, dynamic>? _asMap(Object? value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return value.map(
        (key, item) => MapEntry(key.toString(), item),
      );
    }
    return null;
  }

  static bool? _looksLikeMember({required String value}) {
    final normalized = value.trim().toLowerCase();
    if (normalized.isEmpty) {
      return null;
    }

    const memberValues = {
      'vip',
      'member',
      'pro',
      'active',
      'paid',
      'premium',
      '已开通',
      '会员',
    };
    if (memberValues.contains(normalized)) {
      return true;
    }

    const nonMemberValues = {
      'free',
      'guest',
      'inactive',
      'expired',
      'trial',
      'trial_active',
      'trial_expired',
      '未开通',
    };
    if (nonMemberValues.contains(normalized)) {
      return false;
    }

    if (normalized.contains('已开通') || normalized.contains('会员')) {
      return true;
    }
    if (normalized.contains('未开通')) {
      return false;
    }

    return null;
  }

  static bool? _looksLikeSuperAdmin(Object? value) {
    final normalized = value?.toString().trim().toLowerCase();
    if (normalized == null || normalized.isEmpty) {
      return null;
    }

    const adminValues = {'super_admin', 'developer', 'admin'};
    if (adminValues.contains(normalized)) {
      return true;
    }

    return false;
  }

  static bool _hasActiveTrial(DateTime? value) {
    final endsAt = value?.toUtc();
    if (endsAt == null) {
      return false;
    }
    return endsAt.isAfter(DateTime.now().toUtc());
  }

  static String _buildMemberLabel({
    required bool isSuperAdmin,
    required String memberPlan,
    required String memberStatus,
    required bool isMember,
    required bool hasActiveTrial,
    required bool hasTrialRecord,
  }) {
    if (isSuperAdmin) {
      return '超级管理员';
    }
    if (hasActiveTrial) {
      return '试用会员';
    }
    if (!hasActiveTrial && hasTrialRecord && !isMember) {
      return '试用已到期';
    }
    final normalizedPlan = memberPlan.trim().toLowerCase();
    if (normalizedPlan == 'free') {
      return '免费版';
    }
    if (normalizedPlan.isNotEmpty) {
      return memberPlan;
    }

    final normalizedStatus = memberStatus.trim().toLowerCase();
    if (normalizedStatus == 'inactive') {
      return '未开通';
    }
    if (normalizedStatus == 'active') {
      return '已开通';
    }
    if (memberStatus.isNotEmpty) {
      return memberStatus;
    }

    return isMember ? '已开通' : '未开通';
  }

  static String _buildSyncStatus({
    required bool isSuperAdmin,
    required bool isMember,
    required bool hasActiveTrial,
  }) {
    if (isSuperAdmin) {
      return '开发者权限，已解锁全部能力';
    }
    if (isMember) {
      return '已登录，可使用会员云能力';
    }
    if (hasActiveTrial) {
      return '试用中，可体验会员云能力';
    }
    return '已登录，可继续升级会员并启用云端保存';
  }

  static String _formatCloudSpaceLabel({
    required double? used,
    required double? quota,
  }) {
    final normalizedUsed = used ?? 0;
    final normalizedQuota = quota ?? 0;
    return '${_formatStorageValue(normalizedUsed)} / ${_formatStorageValue(normalizedQuota)}';
  }

  static String _formatStorageValue(double value) {
    if (value >= 1024) {
      final gbValue = value / 1024;
      return '${_formatCompactNumber(gbValue)} GB';
    }
    return '${_formatCompactNumber(value)} MB';
  }

  static String _formatCompactNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }

  static String _formatDateTime(DateTime value) {
    final normalized = value.toLocal();
    final month = normalized.month.toString().padLeft(2, '0');
    final day = normalized.day.toString().padLeft(2, '0');
    final hour = normalized.hour.toString().padLeft(2, '0');
    final minute = normalized.minute.toString().padLeft(2, '0');
    return '${normalized.year}-$month-$day $hour:$minute';
  }
}
