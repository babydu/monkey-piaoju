function parseNumber(value, fallback) {
  const parsed = Number(value)
  return Number.isFinite(parsed) ? parsed : fallback
}

function parseRuntimeConfig() {
  return {
    defaultChannel: $os.getenv('PAYMENT_DEFAULT_CHANNEL') || 'mock',
    defaultCurrency: $os.getenv('PAYMENT_DEFAULT_CURRENCY') || 'CNY',
    defaultCloudSpaceQuota: parseNumber($os.getenv('PAYMENT_MEMBER_CLOUD_SPACE_QUOTA_MB'), 1024),
    callbackEnabled: String($os.getenv('PAYMENT_CALLBACK_ENABLED') || 'false').toLowerCase() === 'true',
    callbackSecret: toString($os.getenv('PAYMENT_CALLBACK_SECRET') || '').trim(),
  }
}

const PRODUCT_CATALOG = {
  member_monthly: {
    productId: 'member_monthly',
    amount: 19,
    memberPlan: 'monthly',
  },
  member_yearly: {
    productId: 'member_yearly',
    amount: 99,
    memberPlan: 'yearly',
  },
  member_lifetime: {
    productId: 'member_lifetime',
    amount: 199,
    memberPlan: 'lifetime',
  },
}

function ensureAuthenticatedUser(authRecord) {
  if (!authRecord || !authRecord.id) {
    throw new UnauthorizedError('auth user is required')
  }

  return authRecord
}

function asBool(value) {
  if (typeof value === 'boolean') {
    return value
  }

  const normalized = toString(value || '').trim().toLowerCase()
  if (normalized === 'true' || normalized === '1') {
    return true
  }
  if (normalized === 'false' || normalized === '0') {
    return false
  }

  return false
}

function normalizeProductId(productId) {
  const normalized = toString(productId || '').trim()
  if (!normalized) {
    throw new BadRequestError('productId is required')
  }

  return normalized
}

function normalizeAmount(amount) {
  const normalized = parseNumber(amount, NaN)
  if (!Number.isFinite(normalized) || normalized < 0) {
    throw new BadRequestError('amount must be a non-negative number')
  }

  return normalized
}

function getProductDefinition(productId) {
  const normalized = normalizeProductId(productId).toLowerCase()
  const product = PRODUCT_CATALOG[normalized]
  if (!product) {
    throw new BadRequestError('productId is not supported in current payment catalog')
  }

  return product
}

function buildExternalOrderId() {
  return `tm_${Date.now()}_${$security.randomString(10)}`
}

function buildPaymentParams(args) {
  return {
    mode: 'manual_callback',
    channel: args.channel,
    currency: args.currency,
    orderId: args.orderId,
    externalOrderId: args.externalOrderId,
    productId: args.productId,
    amount: args.amount,
  }
}

function createPaymentOrder(args) {
  const app = args.app
  const authRecord = ensureAuthenticatedUser(args.authRecord)
  const product = getProductDefinition(args.productId)
  const requestedAmount = normalizeAmount(args.amount)
  if (requestedAmount !== product.amount) {
    throw new BadRequestError('amount does not match server-side product catalog')
  }
  const config = parseRuntimeConfig()
  const channel = toString(args.channel || config.defaultChannel).trim() || config.defaultChannel
  const currency = toString(args.currency || config.defaultCurrency).trim() || config.defaultCurrency
  const collection = app.findCollectionByNameOrId('orders')
  const record = new Record(collection)
  const externalOrderId = buildExternalOrderId()

  record.set('user', authRecord.id)
  record.set('productId', product.productId)
  record.set('status', 'pending')
  record.set('amount', product.amount)
  record.set('channel', channel)
  record.set('externalOrderId', externalOrderId)

  app.save(record)

  return {
    orderId: record.id,
    externalOrderId,
    status: 'pending',
    channel,
    amount: product.amount,
    currency,
    paymentParams: buildPaymentParams({
      channel,
      currency,
      orderId: record.id,
      externalOrderId,
      productId: product.productId,
      amount: product.amount,
    }),
    pollAfterSeconds: 3,
  }
}

function ensureCallbackAllowed(args) {
  const config = parseRuntimeConfig()
  if (!config.callbackEnabled) {
    throw new ForbiddenError('payment callback is disabled in current environment')
  }
  if (!config.callbackSecret) {
    throw new ForbiddenError('payment callback secret is not configured')
  }

  const providedSecret = toString(args.callbackSecret || '').trim()
  if (!providedSecret || providedSecret !== config.callbackSecret) {
    throw new ForbiddenError('payment callback signature is invalid')
  }
}

function isRecordNotFoundError(error) {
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

function findOrderForCallback(app, orderId, externalOrderId) {
  const normalizedOrderId = toString(orderId || '').trim()
  const normalizedExternalOrderId = toString(externalOrderId || '').trim()

  if (normalizedOrderId) {
    try {
      return app.findRecordById('orders', normalizedOrderId)
    } catch (error) {
      if (!isRecordNotFoundError(error)) {
        throw error
      }
    }
  }

  if (!normalizedExternalOrderId) {
    throw new BadRequestError('orderId or externalOrderId is required')
  }

  try {
    return app.findFirstRecordByData('orders', 'externalOrderId', normalizedExternalOrderId)
  } catch (error) {
    if (isRecordNotFoundError(error)) {
      throw new BadRequestError('order not found')
    }
    throw error
  }
}

function isSuperAdminRecord(record) {
  if (!record) {
    return false
  }

  if (typeof record.get === 'function') {
    if (asBool(record.get('isSuperAdmin'))) {
      return true
    }

    const role = toString(record.get('role') || '').trim().toLowerCase()
    return role === 'super_admin' || role === 'developer' || role === 'admin'
  }

  return false
}

function ensureOrderReadableByUser(orderRecord, authRecord) {
  const orderUserId = toString(orderRecord.get('user') || '').trim()
  if (!orderUserId) {
    throw new BadRequestError('order user is required')
  }

  if (orderUserId !== authRecord.id && !isSuperAdminRecord(authRecord)) {
    throw new ForbiddenError('order is not readable by current user')
  }
}

function buildOrderStatusResponse(orderRecord) {
  return {
    orderId: orderRecord.id,
    externalOrderId: toString(orderRecord.get('externalOrderId') || '').trim(),
    productId: toString(orderRecord.get('productId') || '').trim(),
    status: toString(orderRecord.get('status') || 'pending').trim() || 'pending',
    channel: toString(orderRecord.get('channel') || '').trim(),
    amount: readNumberField(orderRecord, 'amount'),
    paidAt: toString(orderRecord.get('paidAt') || '').trim() || null,
    canRefreshMembership: toString(orderRecord.get('status') || '').trim().toLowerCase() === 'paid',
    pollAfterSeconds: 3,
  }
}

function getPaymentOrderStatus(args) {
  const authRecord = ensureAuthenticatedUser(args.authRecord)
  const orderRecord = findOrderForCallback(args.app, args.orderId, args.externalOrderId)

  ensureOrderReadableByUser(orderRecord, authRecord)

  return buildOrderStatusResponse(orderRecord)
}

function inferMemberPlan(productId) {
  return getProductDefinition(productId).memberPlan
}

function inferMemberExpireAt(productId) {
  const normalized = toString(productId || '').trim().toLowerCase()
  const expiresAt = new Date()

  if (normalized.indexOf('lifetime') >= 0 || normalized.indexOf('life') >= 0) {
    return null
  }
  if (normalized.indexOf('year') >= 0) {
    expiresAt.setFullYear(expiresAt.getFullYear() + 1)
    return expiresAt.toISOString()
  }

  expiresAt.setMonth(expiresAt.getMonth() + 1)
  return expiresAt.toISOString()
}

function readNumberField(record, fieldName) {
  try {
    return parseNumber(record.get(fieldName), 0)
  } catch (_) {
    return 0
  }
}

function applyMembershipFromOrder(app, orderRecord) {
  const config = parseRuntimeConfig()
  const userId = toString(orderRecord.get('user') || '').trim()
  if (!userId) {
    throw new BadRequestError('order user is required')
  }

  const userRecord = app.findRecordById('users', userId)
  const productId = toString(orderRecord.get('productId') || '').trim()
  const currentQuota = readNumberField(userRecord, 'cloudSpaceQuota')

  userRecord.set('memberStatus', 'active')
  userRecord.set('memberPlan', inferMemberPlan(productId))
  userRecord.set('memberExpireAt', inferMemberExpireAt(productId))
  userRecord.set('cloudSpaceQuota', Math.max(currentQuota, config.defaultCloudSpaceQuota))
  app.save(userRecord)

  return userRecord
}

function handlePaymentCallback(args) {
  ensureCallbackAllowed(args)
  const app = args.app
  const orderRecord = findOrderForCallback(app, args.orderId, args.externalOrderId)
  const targetStatus = toString(args.status || 'paid').trim().toLowerCase()
  const normalizedStatus = targetStatus || 'paid'
  const currentStatus = toString(orderRecord.get('status') || '').trim().toLowerCase()

  if (currentStatus === normalizedStatus) {
    return {
      success: true,
      orderId: orderRecord.id,
      status: currentStatus,
      changed: false,
      userUpdated: currentStatus === 'paid',
    }
  }

  orderRecord.set('status', normalizedStatus)
  if (normalizedStatus === 'paid') {
    orderRecord.set('paidAt', new Date().toISOString())
  }
  if (args.channel) {
    orderRecord.set('channel', toString(args.channel).trim())
  }
  if (args.externalOrderId) {
    orderRecord.set('externalOrderId', toString(args.externalOrderId).trim())
  }
  app.save(orderRecord)

  if (normalizedStatus !== 'paid') {
    return {
      success: true,
      orderId: orderRecord.id,
      status: normalizedStatus,
      changed: true,
      userUpdated: false,
    }
  }

  const userRecord = applyMembershipFromOrder(app, orderRecord)

  return {
    success: true,
    orderId: orderRecord.id,
    status: normalizedStatus,
    changed: true,
    userUpdated: true,
    userId: userRecord.id,
    memberStatus: toString(userRecord.get('memberStatus') || ''),
    memberPlan: toString(userRecord.get('memberPlan') || ''),
    cloudSpaceQuota: readNumberField(userRecord, 'cloudSpaceQuota'),
  }
}

module.exports = {
  createPaymentOrder,
  getPaymentOrderStatus,
  handlePaymentCallback,
}
