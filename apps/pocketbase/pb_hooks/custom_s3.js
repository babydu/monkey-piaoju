function readRuntimeEnv() {
  return {
    S3_BUCKET: $os.getenv('S3_BUCKET'),
    S3_REGION: $os.getenv('S3_REGION'),
    S3_ENDPOINT: $os.getenv('S3_ENDPOINT'),
    S3_ACCESS_KEY_ID: $os.getenv('S3_ACCESS_KEY_ID'),
    S3_SECRET_ACCESS_KEY: $os.getenv('S3_SECRET_ACCESS_KEY'),
    S3_FORCE_PATH_STYLE: $os.getenv('S3_FORCE_PATH_STYLE'),
    S3_PRESIGN_TOKEN_SECRET: $os.getenv('S3_PRESIGN_TOKEN_SECRET'),
    S3_PRESIGN_EXPIRES_SECONDS: $os.getenv('S3_PRESIGN_EXPIRES_SECONDS'),
  }
}

function ensureAuthenticatedUser(authRecord) {
  if (!authRecord || !authRecord.id) {
    throw new UnauthorizedError('auth user is required')
  }

  return authRecord
}

function toNumber(value, fallback) {
  const parsed = Number(value)
  return Number.isFinite(parsed) && parsed > 0 ? parsed : fallback
}

function asBool(value) {
  if (typeof value === 'boolean') {
    return value
  }

  const normalized = toString(value || '').trim().toLowerCase()
  return normalized === 'true' || normalized === '1'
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

function isSuperAdminRecord(record) {
  if (!record || typeof record.get !== 'function') {
    return false
  }

  if (asBool(record.get('isSuperAdmin'))) {
    return true
  }

  const role = toString(record.get('role') || '').trim().toLowerCase()
  return role === 'super_admin' || role === 'developer' || role === 'admin'
}

function hasMemberSyncAccess(record) {
  if (!record || typeof record.get !== 'function') {
    return false
  }

  if (isSuperAdminRecord(record)) {
    return true
  }

  if (asBool(record.get('isMember'))) {
    return true
  }

  const status = toString(record.get('memberStatus') || '').trim().toLowerCase()
  if (status === 'active' || status === 'paid') {
    return true
  }

  const trialEndsAt = parseDate(record.get('trialEndsAt'))
  return !!trialEndsAt && trialEndsAt.getTime() > Date.now()
}

function unwrapHmacResult(value) {
  if (typeof value === 'string') {
    return toString(value).trim()
  }

  if (value && typeof value.hex === 'function') {
    return toString(value.hex()).trim()
  }

  if (value && typeof value.string === 'function') {
    return toString(value.string()).trim()
  }

  if (value && typeof value.toString === 'function') {
    return toString(value.toString()).trim()
  }

  throw new InternalServerError('failed to sign file token')
}

function getStorageConfig(env) {
  return {
    bucketName: toString(env.S3_BUCKET || '').trim(),
    region: toString(env.S3_REGION || '').trim(),
    endpoint: toString(env.S3_ENDPOINT || '').trim(),
    accessKey: toString(env.S3_ACCESS_KEY_ID || '').trim(),
    secretKey: toString(env.S3_SECRET_ACCESS_KEY || '').trim(),
    forcePathStyle: asBool(env.S3_FORCE_PATH_STYLE),
    signingSecret: toString(env.S3_PRESIGN_TOKEN_SECRET || '').trim(),
    presignExpiresSeconds: toNumber(env.S3_PRESIGN_EXPIRES_SECONDS, 300),
  }
}

function assertStorageConfig(config) {
  const requiredFields = [
    'bucketName',
    'region',
    'endpoint',
    'accessKey',
    'secretKey',
    'signingSecret',
  ]

  for (let i = 0; i < requiredFields.length; i += 1) {
    const field = requiredFields[i]
    if (!config[field]) {
      throw new BadRequestError(`missing s3 config field: ${field}`)
    }
  }
}

function sanitizeTicketId(ticketId) {
  const normalized = toString(ticketId || '').trim()
  if (!normalized) {
    throw new BadRequestError('ticketId is required')
  }

  return normalized.replace(/[^a-zA-Z0-9_-]/g, '_')
}

function sanitizeFileName(fileName) {
  const raw = toString(fileName || '').trim().split('/').pop().split('\\').pop()
  if (!raw) {
    throw new BadRequestError('fileName is required')
  }

  const normalized = raw.replace(/[^a-zA-Z0-9._-]/g, '_')
  if (!normalized) {
    throw new BadRequestError('fileName is invalid')
  }

  return normalized
}

function buildObjectKey(userId, ticketId, fileName) {
  return `ticket-files/${userId}/${ticketId}/original/${fileName}`
}

function buildFileTokenSignature(input, signingSecret) {
  return unwrapHmacResult($security.hs256(input, signingSecret))
}

function issueFileToken(args) {
  const expiresAt = Date.now() + args.config.presignExpiresSeconds * 1000
  const payload = {
    action: args.action,
    exp: expiresAt,
    fileName: args.fileName,
    objectKey: args.objectKey,
    ticketId: args.ticketId,
    userId: args.userId,
  }
  const canonical = JSON.stringify(payload)
  return JSON.stringify({
    payload,
    sig: buildFileTokenSignature(canonical, args.config.signingSecret),
  })
}

function parseFileToken(token, config, expectedAction) {
  const normalized = toString(token || '').trim()
  if (!normalized) {
    throw new UnauthorizedError('token is required')
  }

  let envelope = null
  try {
    envelope = JSON.parse(normalized)
  } catch (error) {
    throw new UnauthorizedError('token is invalid')
  }

  const claims = envelope && typeof envelope === 'object' ? envelope.payload : null
  const signature = toString(envelope && envelope.sig || '').trim()
  if (!claims || !signature) {
    throw new UnauthorizedError('token payload is invalid')
  }

  const expectedSignature = buildFileTokenSignature(
    JSON.stringify(claims),
    config.signingSecret,
  )
  if (signature !== expectedSignature) {
    throw new UnauthorizedError('token signature is invalid')
  }

  const expiresAt = Number(claims.exp || 0)
  if (!Number.isFinite(expiresAt) || expiresAt <= Date.now()) {
    throw new UnauthorizedError('token has expired')
  }

  const action = toString(claims.action || '').trim()
  if (action !== expectedAction) {
    throw new UnauthorizedError('token action is invalid')
  }

  const userId = toString(claims.userId || '').trim()
  const ticketId = sanitizeTicketId(claims.ticketId)
  const fileName = sanitizeFileName(claims.fileName)
  const objectKey = toString(claims.objectKey || '').trim()
  if (!userId || !objectKey) {
    throw new UnauthorizedError('token payload is invalid')
  }

  return {
    userId,
    ticketId,
    fileName,
    objectKey,
  }
}

function createS3Filesystem(config) {
  return $filesystem.newS3(
    config.bucketName,
    config.region,
    config.endpoint,
    config.accessKey,
    config.secretKey,
    config.forcePathStyle,
  )
}

function presignTicketImageUpload(args) {
  const authRecord = ensureAuthenticatedUser(args.authRecord)
  if (!hasMemberSyncAccess(authRecord)) {
    throw new ForbiddenError('cloud sync is only available for member-capable accounts')
  }

  const config = getStorageConfig(readRuntimeEnv())
  assertStorageConfig(config)

  const ticketId = sanitizeTicketId(args.ticketId)
  const fileName = sanitizeFileName(args.fileName)
  const objectKey = buildObjectKey(authRecord.id, ticketId, fileName)
  const uploadToken = issueFileToken({
    action: 'upload',
    config,
    userId: authRecord.id,
    ticketId,
    objectKey,
    fileName,
  })
  const downloadToken = issueFileToken({
    action: 'download',
    config,
    userId: authRecord.id,
    ticketId,
    objectKey,
    fileName,
  })

  return {
    success: true,
    bucket: config.bucketName,
    objectKey,
    fileName,
    method: 'POST',
    expiresInSeconds: config.presignExpiresSeconds,
    uploadUrl: `/api/custom/storage/ticket-images/upload?token=${encodeURIComponent(uploadToken)}`,
    downloadUrl: `/api/custom/storage/ticket-images/download?token=${encodeURIComponent(downloadToken)}`,
  }
}

function uploadTicketImage(args) {
  const config = getStorageConfig(readRuntimeEnv())
  assertStorageConfig(config)

  const claims = parseFileToken(args.token, config, 'upload')
  const files = args.e.findUploadedFiles('file')
  if (!files || files.length === 0) {
    throw new BadRequestError('multipart file field "file" is required')
  }

  const s3 = createS3Filesystem(config)
  try {
    s3.uploadFile(files[0], claims.objectKey)
  } finally {
    s3.close()
  }

  return {
    success: true,
    objectKey: claims.objectKey,
    fileName: claims.fileName,
    ticketId: claims.ticketId,
    userId: claims.userId,
  }
}

function serveTicketImage(args) {
  const config = getStorageConfig(readRuntimeEnv())
  assertStorageConfig(config)

  const claims = parseFileToken(args.token, config, 'download')
  const s3 = createS3Filesystem(config)
  try {
    s3.serve(args.e.response, args.e.request, claims.objectKey, claims.fileName)
  } finally {
    s3.close()
  }
}

module.exports = {
  presignTicketImageUpload,
  readRuntimeEnv,
  serveTicketImage,
  uploadTicketImage,
}
