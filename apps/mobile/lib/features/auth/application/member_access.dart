import 'auth_state.dart';

enum MemberCapability {
  privacyVault,
  cloudOcr,
  aiSummary,
  cloudSync,
}

class MemberAccess {
  const MemberAccess(this.authState);

  final AuthState authState;

  bool get isGuest => authState.isGuest;
  bool get hasMemberAccess => authState.hasMemberAccess;

  bool canAccess(MemberCapability capability) {
    switch (capability) {
      case MemberCapability.privacyVault:
      case MemberCapability.cloudOcr:
      case MemberCapability.aiSummary:
      case MemberCapability.cloudSync:
        return hasMemberAccess;
    }
  }

  String lockMessage(MemberCapability capability) {
    final featureLabel = _featureLabel(capability);
    if (isGuest) {
      return '$featureLabel为会员专属能力，请先登录并升级会员。';
    }
    if (authState.canRenewTrial) {
      return '$featureLabel为会员专属能力，当前账号可先开启或续期 3 天试用会员。';
    }
    return '$featureLabel为会员专属能力，当前账号可先升级会员后再使用。';
  }

  String unavailableMessage(MemberCapability capability) {
    return '${_featureLabel(capability)}将在后续阶段接入，当前版本先保留入口。';
  }

  String _featureLabel(MemberCapability capability) {
    switch (capability) {
      case MemberCapability.privacyVault:
        return '隐私箱';
      case MemberCapability.cloudOcr:
        return '云端 OCR';
      case MemberCapability.aiSummary:
        return 'AI 整理';
      case MemberCapability.cloudSync:
        return '云端保存';
    }
  }
}
