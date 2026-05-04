// PocketBase 短信认证模板
//
// 这是一个接入模板，不直接假设当前 PocketBase 运行时的 hook API 细节。
// 实际落地时，请把下面的业务函数接到当前实例支持的 route 注册方式上。

const SMS_VERIFY_ROUTE = '/api/custom/sms/verify'
const SMS_SEND_ROUTE = '/api/custom/sms/send'

function getSmsConfig(env) {
  return {
    accessKeyId: env.ALIYUN_SMS_ACCESS_KEY_ID,
    accessKeySecret: env.ALIYUN_SMS_ACCESS_KEY_SECRET,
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

  for (const field of requiredFields) {
    if (!config[field]) {
      throw new Error(`missing sms config field: ${field}`)
    }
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

async function sendSmsCodeWithAliyun({ env, phone, invokeOpenApi }) {
  const config = getSmsConfig(env)
  assertSmsConfig(config)

  const payload = buildSendSmsVerifyCodePayload(config, phone)

  // TODO:
  // 1. 使用阿里云 OpenAPI SDK 或已签名 HTTP 请求调用 SendSmsVerifyCode
  // 2. 返回阿里云响应中的 RequestId / BizId / Success / Code
  return invokeOpenApi({
    action: 'SendSmsVerifyCode',
    version: '2017-05-25',
    payload,
  })
}

async function checkSmsCodeWithAliyun({ bizId, phone, code, invokeOpenApi }) {
  // TODO:
  // 1. 按阿里云 CheckSmsVerifyCode 接口要求补齐参数
  // 2. 返回 VerifyResult / Code / Message
  return invokeOpenApi({
    action: 'CheckSmsVerifyCode',
    version: '2017-05-25',
    payload: {
      BizId: bizId,
      PhoneNumber: phone,
      VerifyCode: code,
    },
  })
}

async function handleSmsSend({ env, phone, invokeOpenApi }) {
  if (!phone) {
    throw new Error('phone is required')
  }

  const result = await sendSmsCodeWithAliyun({
    env,
    phone,
    invokeOpenApi,
  })

  return {
    success: result.Success === true || result.Code === 'OK',
    requestId: result.RequestId || result.Model?.RequestId || null,
    bizId: result.Model?.BizId || null,
    expireSeconds: Number(env.ALIYUN_SMS_VALID_SECONDS || 300),
    intervalSeconds: Number(env.ALIYUN_SMS_INTERVAL_SECONDS || 60),
  }
}

async function handleSmsVerify({
  app,
  phone,
  code,
  bizId,
  invokeOpenApi,
  ensureUserByPhone,
  issueAuthResponse,
}) {
  if (!phone || !code) {
    throw new Error('phone and code are required')
  }

  const verifyResult = await checkSmsCodeWithAliyun({
    bizId,
    phone,
    code,
    invokeOpenApi,
  })

  if (verifyResult.VerifyResult !== true && verifyResult.Success !== true) {
    throw new Error(verifyResult.Message || 'sms verify failed')
  }

  const user = await ensureUserByPhone({ app, phone })
  return issueAuthResponse({ app, user })
}

module.exports = {
  SMS_SEND_ROUTE,
  SMS_VERIFY_ROUTE,
  getSmsConfig,
  buildSendSmsVerifyCodePayload,
  handleSmsSend,
  handleSmsVerify,
}
