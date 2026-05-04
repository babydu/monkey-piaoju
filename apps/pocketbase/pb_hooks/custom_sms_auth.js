function readRuntimeEnv() {
  return {
    ALIYUN_SMS_ACCESS_KEY_ID: $os.getenv('ALIYUN_SMS_ACCESS_KEY_ID'),
    ALIYUN_ACCESS_KEY_ID: $os.getenv('ALIYUN_ACCESS_KEY_ID'),
    ALIYUN_SMS_ACCESS_KEY_SECRET: $os.getenv('ALIYUN_SMS_ACCESS_KEY_SECRET'),
    ALIYUN_ACCESS_KEY_SECRET: $os.getenv('ALIYUN_ACCESS_KEY_SECRET'),
    ALIYUN_SMS_SECURITY_TOKEN: $os.getenv('ALIYUN_SMS_SECURITY_TOKEN'),
    ALIYUN_SMS_ENDPOINT: $os.getenv('ALIYUN_SMS_ENDPOINT'),
    ALIYUN_SMS_REGION: $os.getenv('ALIYUN_SMS_REGION'),
    ALIYUN_SMS_SIGN_NAME: $os.getenv('ALIYUN_SMS_SIGN_NAME'),
    ALIYUN_SMS_TEMPLATE_CODE: $os.getenv('ALIYUN_SMS_TEMPLATE_CODE'),
    ALIYUN_SMS_TEMPLATE_PARAM_CODE_KEY: $os.getenv('ALIYUN_SMS_TEMPLATE_PARAM_CODE_KEY'),
    ALIYUN_SMS_TEMPLATE_PARAM_MIN_KEY: $os.getenv('ALIYUN_SMS_TEMPLATE_PARAM_MIN_KEY'),
    ALIYUN_SMS_VALID_SECONDS: $os.getenv('ALIYUN_SMS_VALID_SECONDS'),
    ALIYUN_SMS_CODE_LENGTH: $os.getenv('ALIYUN_SMS_CODE_LENGTH'),
    ALIYUN_SMS_CODE_TYPE: $os.getenv('ALIYUN_SMS_CODE_TYPE'),
    ALIYUN_SMS_INTERVAL_SECONDS: $os.getenv('ALIYUN_SMS_INTERVAL_SECONDS'),
  }
}

function getSmsConfig(env) {
  return {
    accessKeyId: env.ALIYUN_SMS_ACCESS_KEY_ID || env.ALIYUN_ACCESS_KEY_ID,
    accessKeySecret: env.ALIYUN_SMS_ACCESS_KEY_SECRET || env.ALIYUN_ACCESS_KEY_SECRET,
    endpoint: env.ALIYUN_SMS_ENDPOINT || 'dypnsapi.aliyuncs.com',
    region: env.ALIYUN_SMS_REGION || 'cn-hangzhou',
    signName: env.ALIYUN_SMS_SIGN_NAME,
    templateCode: env.ALIYUN_SMS_TEMPLATE_CODE,
    templateParamCodeKey: env.ALIYUN_SMS_TEMPLATE_PARAM_CODE_KEY || 'code',
    templateParamMinKey: env.ALIYUN_SMS_TEMPLATE_PARAM_MIN_KEY || 'min',
    validSeconds: Number(env.ALIYUN_SMS_VALID_SECONDS || 300),
    codeLength: Number(env.ALIYUN_SMS_CODE_LENGTH || 4),
    codeType: Number(env.ALIYUN_SMS_CODE_TYPE || 1),
    intervalSeconds: Number(env.ALIYUN_SMS_INTERVAL_SECONDS || 60),
  }
}

function assertSmsConfig(config) {
  const requiredFields = [
    'accessKeyId',
    'accessKeySecret',
    'signName',
    'templateCode',
  ]

  for (let i = 0; i < requiredFields.length; i += 1) {
    const field = requiredFields[i]
    if (!config[field]) {
      throw new BadRequestError(`missing sms config field: ${field}`)
    }
  }
}

function validatePhone(phone) {
  if (!phone) {
    throw new BadRequestError('phone is required')
  }

  if (!/^\+?[0-9]{11,20}$/.test(phone)) {
    throw new BadRequestError('invalid phone number')
  }
}

function buildSendSmsVerifyCodePayload(config, phone) {
  const minutes = Math.max(1, Math.ceil(config.validSeconds / 60)).toString()

  return {
    PhoneNumber: phone,
    SignName: config.signName,
    TemplateCode: config.templateCode,
    TemplateParam: JSON.stringify({
      [config.templateParamCodeKey]: '##code##',
      [config.templateParamMinKey]: minutes,
    }),
    CodeLength: config.codeLength,
    ValidTime: config.validSeconds,
    Interval: config.intervalSeconds,
    CodeType: config.codeType,
  }
}

function percentEncode(value) {
  return encodeURIComponent(value == null ? '' : String(value))
    .replace(/[!'()*]/g, (char) =>
      `%${char.charCodeAt(0).toString(16).toUpperCase()}`,
    )
}

function buildCanonicalQueryString(payload) {
  const entries = Object.keys(payload)
    .filter((key) => payload[key] !== undefined && payload[key] !== null)
    .sort()
    .map((key) => `${percentEncode(key)}=${percentEncode(payload[key])}`)

  return entries.join('&')
}

function buildCanonicalHeaders(headers) {
  const signedHeaderNames = Object.keys(headers)
    .map((key) => key.toLowerCase())
    .filter((key) => key === 'host' || key === 'content-type' || key.indexOf('x-acs-') === 0)
    .sort()

  let canonicalHeaders = ''
  for (let i = 0; i < signedHeaderNames.length; i += 1) {
    const name = signedHeaderNames[i]
    canonicalHeaders += `${name}:${String(headers[name]).trim()}\n`
  }

  return {
    canonicalHeaders,
    signedHeaders: signedHeaderNames.join(';'),
  }
}

function normalizeHex(value) {
  return String(value || '').trim().toLowerCase()
}

function unwrapHmacResult(value) {
  if (typeof value === 'string') {
    return normalizeHex(value)
  }

  if (value && typeof value.hex === 'function') {
    return normalizeHex(value.hex())
  }

  if (value && typeof value.string === 'function') {
    return normalizeHex(value.string())
  }

  if (value && typeof value.toString === 'function') {
    return normalizeHex(value.toString())
  }

  throw new InternalServerError('failed to encode aliyun signature')
}

function toUtcIsoString(date) {
  return date.toISOString().replace(/\.\d{3}Z$/, 'Z')
}

function parseAliyunJsonBody(response) {
  if (response && response.json && typeof response.json === 'object') {
    return response.json
  }

  const body = response && typeof response.body === 'string'
    ? response.body
    : response && typeof response.raw === 'string'
      ? response.raw
      : ''

  if (!body) {
    return null
  }

  try {
    return JSON.parse(body)
  } catch (_) {
    return null
  }
}

function buildAliyunErrorMessage(result, action, fallback) {
  const code = result && result.Code ? result.Code : 'UNKNOWN_CODE'
  const message = result && result.Message ? result.Message : fallback
  const requestId = result && result.RequestId
    ? result.RequestId
    : result && result.Model && result.Model.RequestId
      ? result.Model.RequestId
      : 'N/A'
  const recommend = result && result.Recommend ? result.Recommend : null

  return recommend
    ? `aliyun ${action} failed; code=${code}; message=${message}; requestId=${requestId}; recommend=${recommend}`
    : `aliyun ${action} failed; code=${code}; message=${message}; requestId=${requestId}`
}

function ensureAliyunSuccess(result, action, statusCode) {
  if (!result) {
    throw new InternalServerError(`aliyun ${action} returned empty response`)
  }

  if (statusCode >= 400) {
    throw new BadRequestError(
      buildAliyunErrorMessage(result, action, `http ${statusCode}`),
    )
  }

  if (result.Success !== true && result.Code !== 'OK') {
    throw new BadRequestError(
      buildAliyunErrorMessage(result, action, 'request rejected'),
    )
  }
}

function invokeAliyunOpenApi(params) {
  const env = readRuntimeEnv()
  const config = getSmsConfig(env)
  const accessKeyId = config.accessKeyId
  const accessKeySecret = config.accessKeySecret
  const endpoint = config.endpoint
  const url = `https://${endpoint}/?${buildCanonicalQueryString(params.payload || {})}`
  const payloadHash = normalizeHex($security.sha256(''))
  const headers = {
    host: endpoint,
    'x-acs-action': params.action,
    'x-acs-content-sha256': payloadHash,
    'x-acs-date': toUtcIsoString(new Date()),
    'x-acs-signature-nonce': $security.randomString(32),
    'x-acs-version': params.version,
  }

  if (env.ALIYUN_SMS_SECURITY_TOKEN) {
    headers['x-acs-security-token'] = env.ALIYUN_SMS_SECURITY_TOKEN
  }

  const canonicalHeadersResult = buildCanonicalHeaders(headers)
  const canonicalRequest = [
    'POST',
    '/',
    buildCanonicalQueryString(params.payload || {}),
    canonicalHeadersResult.canonicalHeaders,
    canonicalHeadersResult.signedHeaders,
    payloadHash,
  ].join('\n')
  const stringToSign = `ACS3-HMAC-SHA256\n${normalizeHex($security.sha256(canonicalRequest))}`
  const signature = unwrapHmacResult(
    $security.hs256(stringToSign, accessKeySecret),
  )
  const requestHeaders = {
    Host: endpoint,
    'x-acs-action': params.action,
    'x-acs-content-sha256': payloadHash,
    'x-acs-date': headers['x-acs-date'],
    'x-acs-signature-nonce': headers['x-acs-signature-nonce'],
    'x-acs-version': params.version,
    Authorization: `ACS3-HMAC-SHA256 Credential=${accessKeyId},SignedHeaders=${canonicalHeadersResult.signedHeaders},Signature=${signature}`,
    Accept: 'application/json',
  }

  if (env.ALIYUN_SMS_SECURITY_TOKEN) {
    requestHeaders['x-acs-security-token'] = env.ALIYUN_SMS_SECURITY_TOKEN
  }

  const response = $http.send({
    method: 'POST',
    url,
    headers: requestHeaders,
  })
  const result = parseAliyunJsonBody(response)

  ensureAliyunSuccess(result, params.action, Number(response.statusCode || 0))

  return result
}

function sendSmsCodeWithAliyun(env, phone, invokeOpenApiFn) {
  const config = getSmsConfig(env)
  assertSmsConfig(config)

  return invokeOpenApiFn({
    action: 'SendSmsVerifyCode',
    version: '2017-05-25',
    payload: buildSendSmsVerifyCodePayload(config, phone),
  })
}

function checkSmsCodeWithAliyun(bizId, phone, code, invokeOpenApiFn) {
  return invokeOpenApiFn({
    action: 'CheckSmsVerifyCode',
    version: '2017-05-25',
    payload: {
      BizId: bizId,
      PhoneNumber: phone,
      VerifyCode: code,
    },
  })
}

function handleSmsSend(args) {
  const env = args.env
  const phone = args.phone
  const invokeOpenApiFn = args.invokeOpenApi

  validatePhone(phone)

  const result = sendSmsCodeWithAliyun(env, phone, invokeOpenApiFn)

  return {
    success: result.Success === true || result.Code === 'OK',
    requestId: result.RequestId || (result.Model ? result.Model.RequestId : null),
    bizId: result.Model ? result.Model.BizId : null,
    expireSeconds: Number(env.ALIYUN_SMS_VALID_SECONDS || 300),
    intervalSeconds: Number(env.ALIYUN_SMS_INTERVAL_SECONDS || 60),
  }
}

function ensureUserByPhone(args) {
  const app = args.app
  const phone = args.phone

  try {
    return app.findFirstRecordByData('users', 'phone', phone)
  } catch (error) {
    if (!isUserNotFoundError(error)) {
      throw error
    }

    const collection = app.findCollectionByNameOrId('users')
    const record = new Record(collection)

    record.set('phone', phone)
    record.setVerified(true)
    record.set('memberStatus', 'inactive')
    record.set('memberPlan', 'free')
    record.set('cloudSpaceUsed', 0)
    record.set('cloudSpaceQuota', 0)
    record.setRandomPassword()

    app.save(record)
    return record
  }
}

function isUserNotFoundError(error) {
  if (!error) {
    return false
  }

  if (Number(error.status || error.statusCode || error.code || 0) === 404) {
    return true
  }

  const message = String(error.message || error.data || error).toLowerCase()

  return message.indexOf('no rows in result set') >= 0 ||
    message.indexOf('not found') >= 0 ||
    message.indexOf('missing') >= 0
}

function handleSmsVerify(args) {
  const bizId = args.bizId
  const phone = args.phone
  const code = args.code

  validatePhone(phone)

  if (!code) {
    throw new BadRequestError('code is required')
  }

  if (!bizId) {
    throw new BadRequestError('bizId is required')
  }

  const verifyResult = checkSmsCodeWithAliyun(
    bizId,
    phone,
    code,
    args.invokeOpenApi,
  )

  const verifyStatus = verifyResult.VerifyResult || (verifyResult.Model && verifyResult.Model.VerifyResult)

  if (verifyStatus !== 'PASS' && verifyResult.VerifyResult !== true) {
    throw new BadRequestError(verifyResult.Message || 'sms verify failed')
  }

  return args.ensureUserByPhone({
    app: args.app,
    phone,
  })
}

module.exports = {
  readRuntimeEnv,
  getSmsConfig,
  buildSendSmsVerifyCodePayload,
  invokeAliyunOpenApi,
  handleSmsSend,
  handleSmsVerify,
  ensureUserByPhone,
}
