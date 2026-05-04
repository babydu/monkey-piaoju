function parseNumber(value, fallback) {
  const parsed = Number(value)
  return Number.isFinite(parsed) ? parsed : fallback
}

function readNumberField(record, fieldName) {
  if (!record || typeof record.get !== 'function') {
    return 0
  }

  return parseNumber(record.get(fieldName), 0)
}

function readMembershipConfig() {
  return {
    trialEnabled: String($os.getenv('TRIAL_MEMBER_ENABLED') || 'true').toLowerCase() !== 'false',
    trialDurationHours: Number($os.getenv('TRIAL_MEMBER_DURATION_HOURS') || 72),
    trialRenewWindowHours: Number($os.getenv('TRIAL_MEMBER_RENEW_WINDOW_HOURS') || 12),
    trialCloudSpaceQuota: parseNumber($os.getenv('TRIAL_MEMBER_CLOUD_SPACE_QUOTA_MB'), 256),
    realPaymentEnabled: String($os.getenv('PAYMENT_REAL_CHANNEL_ENABLED') || 'false').toLowerCase() === 'true',
  }
}

function ensureAuthenticatedUser(authRecord) {
  if (!authRecord || !authRecord.id) {
    throw new UnauthorizedError('auth user is required')
  }

  return authRecord
}

function parseDate(value) {
  const text = toString(value || '').trim()
  if (!text) {
    return null
  }

  const parsed = new Date(text)
  if (Number.isNaN(parsed.getTime())) {
    return null
  }

  return parsed
}

function isPaidMember(record) {
  const explicit = record.getBool && record.getBool('isMember')
  if (explicit === true) {
    return true
  }

  const status = toString(record.get('memberStatus') || '').trim().toLowerCase()
  const plan = toString(record.get('memberPlan') || '').trim().toLowerCase()
  const expireAt = parseDate(record.get('memberExpireAt'))

  if (status === 'expired' || status === 'inactive' || status === 'trial' || status === 'trial_expired') {
    return false
  }

  if (status === 'active' || status === 'paid') {
    return !expireAt || expireAt.getTime() > Date.now()
  }

  if (plan === '' || plan === 'free' || plan === 'trial') {
    return false
  }

  return !!expireAt && expireAt.getTime() > Date.now()
}

function isSuperAdmin(record) {
  if (record.getBool && record.getBool('isSuperAdmin') === true) {
    return true
  }

  const role = toString(record.get('role') || '').trim().toLowerCase()
  return role === 'super_admin' || role === 'developer' || role === 'admin'
}

function renewTrialMembership(args) {
  const config = readMembershipConfig()
  if (!config.trialEnabled) {
    throw new BadRequestError('trial membership is disabled')
  }
  if (config.realPaymentEnabled) {
    throw new BadRequestError('trial renewal is closed after real payment is enabled')
  }

  const authRecord = ensureAuthenticatedUser(args.authRecord)
  const userRecord = args.app.findRecordById('users', authRecord.id)

  if (isSuperAdmin(userRecord)) {
    return userRecord
  }
  if (isPaidMember(userRecord)) {
    return userRecord
  }

  const now = new Date()
  const currentTrialEndsAt = parseDate(userRecord.get('trialEndsAt'))
  const renewWindowMs = config.trialRenewWindowHours * 60 * 60 * 1000

  if (currentTrialEndsAt && currentTrialEndsAt.getTime() - now.getTime() > renewWindowMs) {
    throw new BadRequestError('trial renewal is only available within 12 hours before expiry or after expiry')
  }

  const newTrialEndsAt = new Date(now.getTime() + config.trialDurationHours * 60 * 60 * 1000)
  const currentQuota = readNumberField(userRecord, 'cloudSpaceQuota')
  const currentUsed = readNumberField(userRecord, 'cloudSpaceUsed')
  userRecord.set('trialEndsAt', newTrialEndsAt.toISOString())
  userRecord.set('memberStatus', 'trial')
  if (!toString(userRecord.get('memberPlan') || '').trim()) {
    userRecord.set('memberPlan', 'free')
  }
  userRecord.set('cloudSpaceUsed', Math.max(currentUsed, 0))
  userRecord.set('cloudSpaceQuota', Math.max(currentQuota, config.trialCloudSpaceQuota))
  args.app.save(userRecord)

  return userRecord
}

module.exports = {
  renewTrialMembership,
}
