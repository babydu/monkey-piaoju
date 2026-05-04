function readRuntimeEnv() {
  return {
    AI_PROVIDER: $os.getenv('AI_PROVIDER'),
    AI_SUMMARY_PROXY_URL: $os.getenv('AI_SUMMARY_PROXY_URL'),
    AI_SUMMARY_PROXY_AUTH_HEADER: $os.getenv('AI_SUMMARY_PROXY_AUTH_HEADER'),
    AI_SUMMARY_PROXY_AUTH_TOKEN: $os.getenv('AI_SUMMARY_PROXY_AUTH_TOKEN'),
    AI_OPENAI_URL: $os.getenv('AI_OPENAI_URL'),
    AI_OPENAI_API_KEY: $os.getenv('AI_OPENAI_API_KEY'),
    AI_OPENAI_MODEL: $os.getenv('AI_OPENAI_MODEL'),
    AI_OPENAI_TEMPERATURE: $os.getenv('AI_OPENAI_TEMPERATURE'),
    AI_OPENAI_MAX_TOKENS: $os.getenv('AI_OPENAI_MAX_TOKENS'),
    XFYUN_AI_URL: $os.getenv('XFYUN_AI_URL'),
    XFYUN_AI_API_KEY: $os.getenv('XFYUN_AI_API_KEY'),
    XFYUN_AI_MODEL: $os.getenv('XFYUN_AI_MODEL'),
  }
}

function getAiProvider(env) {
  const explicit = toString(env.AI_PROVIDER || '').trim().toLowerCase()
  if (explicit) {
    return explicit
  }

  if (toString(env.XFYUN_AI_URL || '').trim()) {
    return 'xfyun_openai'
  }

  if (toString(env.AI_OPENAI_URL || '').trim()) {
    return 'openai_compatible'
  }

  if (toString(env.AI_SUMMARY_PROXY_URL || '').trim()) {
    return 'custom_http'
  }

  return ''
}

function getOpenAiCompatConfig(env, provider) {
  const isXfyun = provider === 'xfyun_openai'
  return {
    url: toString((isXfyun ? env.XFYUN_AI_URL : env.AI_OPENAI_URL) || '').trim(),
    apiKey: toString((isXfyun ? env.XFYUN_AI_API_KEY : env.AI_OPENAI_API_KEY) || '').trim(),
    model: toString((isXfyun ? env.XFYUN_AI_MODEL : env.AI_OPENAI_MODEL) || '').trim(),
    temperature: toString(env.AI_OPENAI_TEMPERATURE || '').trim(),
    maxTokens: toString(env.AI_OPENAI_MAX_TOKENS || '').trim(),
  }
}

function assertOpenAiCompatConfig(config, provider) {
  if (!config.url || !config.apiKey || !config.model) {
    const providerLabel = provider === 'xfyun_openai' ? '讯飞星辰 AI' : 'OpenAI 兼容 AI'
    throw new BadRequestError(`服务端尚未完整配置 ${providerLabel} 提供方，请先补充 AI 环境变量`)
  }
}

function _normalizeBody(body) {
  return {
    ticketId: toString(body.ticketId || '').trim(),
    ticketType: toString(body.ticketType || '').trim(),
    title: toString(body.title || '').trim(),
    remark: toString(body.remark || '').trim(),
    ocrText: toString(body.ocrText || '').trim(),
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

function _toFiniteNumber(rawValue, fallback) {
  const normalized = toString(rawValue || '').trim()
  if (!normalized) {
    return fallback
  }

  const value = Number(normalized)
  return isFinite(value) ? value : fallback
}

function _buildMessages(payload) {
  const typeText = payload.ticketType || '未分类票据'
  const titleText = payload.title || '未命名票据'
  const remarkText = payload.remark || '无'

  return [
    {
      role: 'system',
      content: '你是票据整理助手。请基于用户提供的 OCR 文本整理一段 50 到 150 字的简体中文摘要。不要虚构 OCR 中没有出现的事实；若关键信息缺失，请明确指出信息缺失。输出纯文本，不要使用 Markdown。',
    },
    {
      role: 'user',
      content: [
        `票据类型：${typeText}`,
        `当前标题：${titleText}`,
        `用户备注：${remarkText}`,
        'OCR 文本：',
        payload.ocrText,
      ].join('\n'),
    },
  ]
}

function _callCustomHttpSummary(payload, env) {
  if (!env.AI_SUMMARY_PROXY_URL) {
    throw new BadRequestError('服务端尚未配置 AI 整理提供方，请先补充 AI API 信息')
  }

  const headers = {
    'Content-Type': 'application/json',
  }
  if (env.AI_SUMMARY_PROXY_AUTH_HEADER && env.AI_SUMMARY_PROXY_AUTH_TOKEN) {
    headers[env.AI_SUMMARY_PROXY_AUTH_HEADER] = env.AI_SUMMARY_PROXY_AUTH_TOKEN
  }

  const response = $http.send({
    url: env.AI_SUMMARY_PROXY_URL,
    method: 'POST',
    headers,
    body: JSON.stringify(payload),
  })
  const statusCode = _normalizeStatusCode(response)
  const json = _parseJsonResponse(response)

  if (!json || statusCode >= 400) {
    throw new BadRequestError('AI 整理提供方调用失败')
  }

  const summary = _extractString(json, ['summary', 'text', 'content'])
  if (!summary) {
    throw new BadRequestError('AI 整理提供方返回结果缺少摘要字段')
  }

  return {
    success: true,
    provider: _extractString(json, ['provider', 'engine', 'model']) || 'custom_http',
    summary,
    message: _extractString(json, ['message']) || 'AI 整理已完成',
  }
}

function _callOpenAiCompatSummary(payload, env, provider) {
  const config = getOpenAiCompatConfig(env, provider)
  assertOpenAiCompatConfig(config, provider)

  const response = $http.send({
    url: config.url,
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${config.apiKey}`,
    },
    body: JSON.stringify({
      model: config.model,
      messages: _buildMessages(payload),
      temperature: _toFiniteNumber(config.temperature, 0.2),
      max_tokens: Math.max(64, Math.floor(_toFiniteNumber(config.maxTokens, 220))),
    }),
  })
  const statusCode = _normalizeStatusCode(response)
  const json = _parseJsonResponse(response)
  const rawText = _extractResponseText(response)

  if (!json) {
    if (rawText) {
      throw new BadRequestError(`AI 整理提供方返回非 JSON 响应：${rawText}`)
    }
    throw new BadRequestError(`AI 整理提供方返回空响应（http ${statusCode}）`)
  }

  if (statusCode >= 400) {
    const message = _extractString(json, ['message']) || _extractString(json, ['type']) || rawText || `http ${statusCode}`
    throw new BadRequestError(`AI 整理提供方调用失败：${message}`)
  }

  const summary = _extractString(json, ['summary', 'text', 'content'])
    || _extractString(json, ['content', 'text'])
    || (function () {
      const choices = json && json.choices && typeof json.choices.length === 'number' ? json.choices : []
      const first = choices.length > 0 ? choices[0] : null
      const message = first && typeof first.message === 'object' ? first.message : null
      return _extractString(message, ['content'])
    }())
  if (!summary) {
    throw new BadRequestError('AI 整理提供方返回结果缺少摘要字段')
  }

  return {
    success: true,
    provider: provider === 'xfyun_openai' ? 'xfyun_openai' : 'openai_compatible',
    summary,
    message: 'AI 整理已完成',
  }
}

function handleAiSummarize(params) {
  const env = readRuntimeEnv()
  const payload = _normalizeBody(params.body || {})
  const provider = getAiProvider(env)

  if (!payload.ocrText) {
    throw new BadRequestError('AI 整理缺少 OCR 文本')
  }

  if (!provider) {
    throw new BadRequestError('服务端尚未配置 AI 整理提供方，请先补充 AI API 信息')
  }

  if (provider === 'custom_http') {
    return _callCustomHttpSummary(payload, env)
  }

  if (provider === 'xfyun_openai' || provider === 'openai_compatible') {
    return _callOpenAiCompatSummary(payload, env, provider)
  }

  throw new BadRequestError(`暂不支持的 AI_PROVIDER：${provider}`)
}

module.exports = {
  getAiProvider,
  getOpenAiCompatConfig,
  handleAiSummarize,
  readRuntimeEnv,
}
