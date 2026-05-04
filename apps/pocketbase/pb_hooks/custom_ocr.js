function readRuntimeEnv() {
  return {
    OCR_PROVIDER: $os.getenv('OCR_PROVIDER'),
    OCR_PROXY_URL: $os.getenv('OCR_PROXY_URL'),
    OCR_PROXY_AUTH_HEADER: $os.getenv('OCR_PROXY_AUTH_HEADER'),
    OCR_PROXY_AUTH_TOKEN: $os.getenv('OCR_PROXY_AUTH_TOKEN'),
    XFYUN_OCR_URL: $os.getenv('XFYUN_OCR_URL'),
    XFYUN_OCR_APP_ID: $os.getenv('XFYUN_OCR_APP_ID'),
    XFYUN_OCR_API_KEY: $os.getenv('XFYUN_OCR_API_KEY'),
    XFYUN_OCR_API_SECRET: $os.getenv('XFYUN_OCR_API_SECRET'),
    XFYUN_OCR_API_NAME: $os.getenv('XFYUN_OCR_API_NAME'),
    XFYUN_OCR_CATEGORY: $os.getenv('XFYUN_OCR_CATEGORY'),
  }
}

function getOcrProvider(env) {
  const explicit = toString(env.OCR_PROVIDER || '').trim().toLowerCase()
  if (explicit) {
    return explicit
  }

  if (toString(env.XFYUN_OCR_URL || '').trim()) {
    return 'xfyun'
  }

  if (toString(env.OCR_PROXY_URL || '').trim()) {
    return 'custom_http'
  }

  return ''
}

function getXfyunOcrConfig(env) {
  return {
    url: toString(env.XFYUN_OCR_URL || '').trim(),
    appId: toString(env.XFYUN_OCR_APP_ID || '').trim(),
    apiKey: toString(env.XFYUN_OCR_API_KEY || '').trim(),
    apiSecret: toString(env.XFYUN_OCR_API_SECRET || '').trim(),
    apiName: toString(env.XFYUN_OCR_API_NAME || '').trim() || 'sf8e6aca1',
    category: toString(env.XFYUN_OCR_CATEGORY || '').trim() || 'ch_en_public_cloud',
  }
}

function assertXfyunOcrConfig(config) {
  if (!config.url || !config.appId || !config.apiKey || !config.apiSecret) {
    throw new BadRequestError('服务端尚未完整配置讯飞 OCR 提供方，请先补充 XFYUN_OCR_* 环境变量')
  }
}

function _normalizeBody(body) {
  return {
    ticketId: toString(body.ticketId || '').trim(),
    ticketType: toString(body.ticketType || '').trim(),
    imageBase64: toString(body.imageBase64 || '').trim(),
    imageUrl: toString(body.imageUrl || '').trim(),
    fileName: toString(body.fileName || '').trim(),
    mimeType: toString(body.mimeType || '').trim(),
    ocrTextHint: toString(body.ocrTextHint || '').trim(),
  }
}

function _extractString(json, keys) {
  for (let i = 0; i < keys.length; i += 1) {
    const value = json && json[keys[i]] != null ? toString(json[keys[i]]).trim() : ''
    if (value) {
      return value
    }
  }

  const nestedKeys = ['result', 'data']
  for (let i = 0; i < nestedKeys.length; i += 1) {
    const nested = json && typeof json[nestedKeys[i]] === 'object' ? json[nestedKeys[i]] : null
    if (!nested) {
      continue
    }
    const nestedValue = _extractString(nested, keys)
    if (nestedValue) {
      return nestedValue
    }
  }

  return ''
}

function _parseJsonResponse(response) {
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

function _extractResponseText(response) {
  if (response && typeof response.body === 'string' && response.body.trim()) {
    return response.body.trim()
  }

  if (response && typeof response.raw === 'string' && response.raw.trim()) {
    return response.raw.trim()
  }

  return ''
}

function _normalizeStatusCode(response) {
  return response && response.statusCode ? Number(response.statusCode) : 500
}

function _parseHttpUrl(rawUrl) {
  const normalized = toString(rawUrl || '').trim()
  const match = normalized.match(/^https?:\/\/([^/]+)(\/.*)?$/i)
  if (!match) {
    throw new BadRequestError('讯飞 OCR URL 配置格式无效')
  }

  return {
    url: normalized,
    host: match[1],
    path: match[2] || '/',
  }
}

function _urlEncode(value) {
  return encodeURIComponent(toString(value || ''))
}

function _appendQueryParams(url, params) {
  const pairs = []
  const keys = Object.keys(params || {})
  for (let i = 0; i < keys.length; i += 1) {
    const key = keys[i]
    pairs.push(`${_urlEncode(key)}=${_urlEncode(params[key])}`)
  }

  if (pairs.length === 0) {
    return url
  }

  return url.indexOf('?') >= 0
    ? `${url}&${pairs.join('&')}`
    : `${url}?${pairs.join('&')}`
}

function _unwrapHmacResult(value) {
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

  throw new InternalServerError('failed to encode xfyun signature')
}

function _looksLikeHex(value) {
  const normalized = toString(value || '').trim()
  return normalized.length > 0 && normalized.length % 2 === 0 && /^[0-9a-fA-F]+$/.test(normalized)
}

function _utf8Encode(input) {
  return unescape(encodeURIComponent(toString(input || '')))
}

function _utf8Decode(input) {
  return decodeURIComponent(escape(toString(input || '')))
}

function _base64EncodeBytes(bytes) {
  const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
  let result = ''

  for (let i = 0; i < bytes.length; i += 3) {
    const a = bytes[i]
    const b = i + 1 < bytes.length ? bytes[i + 1] : NaN
    const c = i + 2 < bytes.length ? bytes[i + 2] : NaN
    const triple = (a << 16) | ((isNaN(b) ? 0 : b) << 8) | (isNaN(c) ? 0 : c)

    result += alphabet[(triple >> 18) & 63]
    result += alphabet[(triple >> 12) & 63]
    result += isNaN(b) ? '=' : alphabet[(triple >> 6) & 63]
    result += isNaN(c) ? '=' : alphabet[triple & 63]
  }

  return result
}

function _base64EncodeString(value) {
  const utf8 = _utf8Encode(value)
  const bytes = []
  for (let i = 0; i < utf8.length; i += 1) {
    bytes.push(utf8.charCodeAt(i) & 255)
  }
  return _base64EncodeBytes(bytes)
}

function _hexToBytes(hex) {
  const normalized = toString(hex || '').trim()
  const bytes = []
  for (let i = 0; i < normalized.length; i += 2) {
    bytes.push(parseInt(normalized.substr(i, 2), 16))
  }
  return bytes
}

function _base64DecodeToBytes(value) {
  const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
  const clean = toString(value || '').replace(/\s+/g, '')
  const bytes = []

  for (let i = 0; i < clean.length; i += 4) {
    const c1 = clean.charAt(i)
    const c2 = clean.charAt(i + 1)
    const c3 = clean.charAt(i + 2)
    const c4 = clean.charAt(i + 3)

    const e1 = alphabet.indexOf(c1)
    const e2 = alphabet.indexOf(c2)
    const e3 = c3 === '=' ? -1 : alphabet.indexOf(c3)
    const e4 = c4 === '=' ? -1 : alphabet.indexOf(c4)

    if (e1 < 0 || e2 < 0 || (c3 !== '=' && e3 < 0) || (c4 !== '=' && e4 < 0)) {
      throw new BadRequestError('讯飞 OCR 返回的 Base64 数据无效')
    }

    const triple = (e1 << 18) | (e2 << 12) | ((e3 < 0 ? 0 : e3) << 6) | (e4 < 0 ? 0 : e4)
    bytes.push((triple >> 16) & 255)
    if (c3 !== '=') {
      bytes.push((triple >> 8) & 255)
    }
    if (c4 !== '=') {
      bytes.push(triple & 255)
    }
  }

  return bytes
}

function _base64DecodeToString(value) {
  const bytes = _base64DecodeToBytes(value)
  let binary = ''
  for (let i = 0; i < bytes.length; i += 1) {
    binary += String.fromCharCode(bytes[i])
  }
  return _utf8Decode(binary)
}

function _buildXfyunAuthorization(config, requestInfo, dateHeader) {
  const signatureOrigin = `host: ${requestInfo.host}\ndate: ${dateHeader}\nPOST ${requestInfo.path} HTTP/1.1`
  const hmacResult = _unwrapHmacResult($security.hs256(signatureOrigin, config.apiSecret))
  const signature = _looksLikeHex(hmacResult)
    ? _base64EncodeBytes(_hexToBytes(hmacResult))
    : hmacResult
  const authorizationOrigin = `api_key="${config.apiKey}", algorithm="hmac-sha256", headers="host date request-line", signature="${signature}"`
  return _base64EncodeString(authorizationOrigin)
}

function _buildXfyunOcrBody(payload, config) {
  if (!payload.imageBase64) {
    throw new BadRequestError('讯飞 OCR 当前要求客户端上传 imageBase64')
  }

  const apiName = config.apiName
  const category = config.category
  const imageKey = `${apiName}_data_1`
  const mimeType = toString(payload.mimeType || '').trim().toLowerCase()
  const encoding = mimeType === 'image/png'
    ? 'png'
    : mimeType === 'image/bmp'
      ? 'bmp'
      : mimeType === 'image/jpeg'
        ? 'jpeg'
        : 'jpg'

  return {
    header: {
      app_id: config.appId,
      status: 3,
    },
    parameter: (function () {
      const parameter = {}
      parameter[apiName] = {
        category,
        result: {
          encoding: 'utf8',
          compress: 'raw',
          format: 'json',
        },
      }
      return parameter
    }()),
    payload: (function () {
      const body = {}
      body[imageKey] = {
        encoding,
        image: payload.imageBase64,
        status: 3,
      }
      return body
    }()),
  }
}

function _flattenXfyunWords(words) {
  if (!words || typeof words.length !== 'number') {
    return ''
  }

  const parts = []
  for (let i = 0; i < words.length; i += 1) {
    const item = words[i]
    const content = item && item.content != null ? toString(item.content).trim() : ''
    if (content) {
      parts.push(content)
    }
  }

  return parts.join('')
}

function _extractXfyunOcrText(resultJson) {
  const direct = _extractString(resultJson, ['text', 'content', 'ocrText', 'whole_text'])
  if (direct) {
    return direct
  }

  const pages = resultJson && resultJson.pages && typeof resultJson.pages.length === 'number'
    ? resultJson.pages
    : []
  const lines = []
  for (let i = 0; i < pages.length; i += 1) {
    const page = pages[i]
    const pageLines = page && page.lines && typeof page.lines.length === 'number'
      ? page.lines
      : []
    for (let j = 0; j < pageLines.length; j += 1) {
      const line = pageLines[j]
      const lineText = line && line.words && typeof line.words.length === 'number'
        ? _flattenXfyunWords(line.words)
        : _extractString(line, ['content', 'text'])
      if (lineText) {
        lines.push(lineText)
      }
    }
  }

  return lines.join('\n').trim()
}

function _ensureXfyunSuccess(json, statusCode, rawText) {
  if (!json) {
    if (statusCode >= 400 && rawText) {
      throw new BadRequestError(`讯飞 OCR 调用失败：${rawText}`)
    }
    throw new BadRequestError('讯飞 OCR 返回空响应')
  }

  if (statusCode >= 400) {
    const message = _extractString(json, ['message', 'msg']) || rawText || `http ${statusCode}`
    throw new BadRequestError(`讯飞 OCR 调用失败：${message}`)
  }

  const header = json && typeof json.header === 'object' ? json.header : null
  const code = header && header.code != null ? Number(header.code) : 0
  if (header && code !== 0) {
    const message = header.message ? toString(header.message).trim() : 'request rejected'
    throw new BadRequestError(`讯飞 OCR 调用失败：${message}`)
  }
}

function _callCustomHttpOcr(payload, env) {
  if (!env.OCR_PROXY_URL) {
    throw new BadRequestError('服务端尚未配置云端 OCR 提供方，请先补充 OCR API 信息')
  }

  const headers = {
    'Content-Type': 'application/json',
  }
  if (env.OCR_PROXY_AUTH_HEADER && env.OCR_PROXY_AUTH_TOKEN) {
    headers[env.OCR_PROXY_AUTH_HEADER] = env.OCR_PROXY_AUTH_TOKEN
  }

  const response = $http.send({
    url: env.OCR_PROXY_URL,
    method: 'POST',
    headers,
    body: JSON.stringify(payload),
  })
  const statusCode = _normalizeStatusCode(response)
  const json = _parseJsonResponse(response)

  if (!json || statusCode >= 400) {
    throw new BadRequestError('云端 OCR 提供方调用失败')
  }

  const text = _extractString(json, ['text', 'ocrText', 'content'])
  if (!text) {
    throw new BadRequestError('云端 OCR 提供方返回结果缺少文本字段')
  }

  return {
    success: true,
    provider: _extractString(json, ['provider', 'engine', 'model']) || 'custom_http',
    text,
    message: _extractString(json, ['message']) || '云端 OCR 已完成',
  }
}

function _callXfyunOcr(payload, env) {
  const config = getXfyunOcrConfig(env)
  assertXfyunOcrConfig(config)

  const requestInfo = _parseHttpUrl(config.url)
  const dateHeader = new Date().toUTCString()
  const authorization = _buildXfyunAuthorization(config, requestInfo, dateHeader)
  const signedUrl = _appendQueryParams(requestInfo.url, {
    host: requestInfo.host,
    date: dateHeader,
    authorization,
  })
  const response = $http.send({
    url: signedUrl,
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(_buildXfyunOcrBody(payload, config)),
  })
  const statusCode = _normalizeStatusCode(response)
  const json = _parseJsonResponse(response)
  const rawText = _extractResponseText(response)

  _ensureXfyunSuccess(json, statusCode, rawText)

  const resultPayload = json && json.payload && typeof json.payload === 'object' ? json.payload : null
  const resultNode = resultPayload && resultPayload.result && typeof resultPayload.result === 'object'
    ? resultPayload.result
    : null
  const resultBase64 = _extractString(resultNode, ['text'])
  if (!resultBase64) {
    throw new BadRequestError('讯飞 OCR 返回结果缺少 payload.result.text')
  }

  let resultJson = null
  try {
    resultJson = JSON.parse(_base64DecodeToString(resultBase64))
  } catch (_) {
    throw new BadRequestError('讯飞 OCR 返回结果解析失败')
  }

  const text = _extractXfyunOcrText(resultJson)
  if (!text) {
    throw new BadRequestError('讯飞 OCR 返回结果缺少可用文本')
  }

  return {
    success: true,
    provider: 'xfyun',
    text,
    message: '云端 OCR 已完成',
  }
}

function handleCloudOcr(params) {
  const env = readRuntimeEnv()
  const payload = _normalizeBody(params.body || {})
  const provider = getOcrProvider(env)

  if (!payload.imageBase64 && !payload.imageUrl) {
    throw new BadRequestError('云端 OCR 缺少可用图片内容')
  }

  if (!provider) {
    throw new BadRequestError('服务端尚未配置云端 OCR 提供方，请先补充 OCR API 信息')
  }

  if (provider === 'xfyun') {
    return _callXfyunOcr(payload, env)
  }

  if (provider === 'custom_http') {
    return _callCustomHttpOcr(payload, env)
  }

  throw new BadRequestError(`暂不支持的 OCR_PROVIDER：${provider}`)
}

module.exports = {
  handleCloudOcr,
  getOcrProvider,
  getXfyunOcrConfig,
  readRuntimeEnv,
}
