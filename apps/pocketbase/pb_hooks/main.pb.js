/// <reference path="../pb_data/types.d.ts" />

routerAdd("POST", "/api/custom/sms/send", (e) => {
  const smsAuth = require(`${__hooks}/custom_sms_auth.js`)
  const body = new DynamicModel({
    phone: "",
  })

  e.bindBody(body)

  return e.json(
    200,
    smsAuth.handleSmsSend({
      env: smsAuth.readRuntimeEnv(),
      phone: toString(body.phone || "").trim(),
      invokeOpenApi: smsAuth.invokeAliyunOpenApi,
    }),
  )
}, $apis.requireGuestOnly())

routerAdd("POST", "/api/custom/sms/verify", (e) => {
  const smsAuth = require(`${__hooks}/custom_sms_auth.js`)
  const body = new DynamicModel({
    phone: "",
    code: "",
    bizId: "",
  })

  e.bindBody(body)

  const authRecord = smsAuth.handleSmsVerify({
    app: $app,
    phone: toString(body.phone || "").trim(),
    code: toString(body.code || "").trim(),
    bizId: toString(body.bizId || "").trim(),
    invokeOpenApi: smsAuth.invokeAliyunOpenApi,
    ensureUserByPhone: smsAuth.ensureUserByPhone,
  })

  return $apis.recordAuthResponse(e, authRecord, "phone")
}, $apis.requireGuestOnly())

routerAdd("POST", "/api/custom/member/trial/renew", (e) => {
  const membership = require(`${__hooks}/custom_membership.js`)

  const authRecord = membership.renewTrialMembership({
    app: $app,
    authRecord: e.auth,
  })

  return $apis.recordAuthResponse(e, authRecord, "phone")
}, $apis.requireAuth())

routerAdd("POST", "/api/custom/payment/create", (e) => {
  const payment = require(`${__hooks}/custom_payment.js`)
  const body = new DynamicModel({
    productId: "",
    amount: 0,
    channel: "",
    currency: "",
  })

  e.bindBody(body)

  return e.json(
    200,
    payment.createPaymentOrder({
      app: $app,
      authRecord: e.auth,
      productId: toString(body.productId || "").trim(),
      amount: body.amount,
      channel: toString(body.channel || "").trim(),
      currency: toString(body.currency || "").trim(),
    }),
  )
}, $apis.requireAuth())

routerAdd("GET", "/api/custom/payment/order-status", (e) => {
  const payment = require(`${__hooks}/custom_payment.js`)

  return e.json(
    200,
    payment.getPaymentOrderStatus({
      app: $app,
      authRecord: e.auth,
      orderId: toString(e.requestInfo().query["orderId"] || "").trim(),
      externalOrderId: toString(e.requestInfo().query["externalOrderId"] || "").trim(),
    }),
  )
}, $apis.requireAuth())

routerAdd("POST", "/api/custom/payment/callback", (e) => {
  const payment = require(`${__hooks}/custom_payment.js`)
  const body = new DynamicModel({
    orderId: "",
    externalOrderId: "",
    status: "paid",
    channel: "",
    callbackSecret: "",
  })

  e.bindBody(body)

  return e.json(
    200,
    payment.handlePaymentCallback({
      app: $app,
      orderId: toString(body.orderId || "").trim(),
      externalOrderId: toString(body.externalOrderId || "").trim(),
      status: toString(body.status || "paid").trim(),
      channel: toString(body.channel || "").trim(),
      callbackSecret: toString(body.callbackSecret || "").trim(),
    }),
  )
})

routerAdd("POST", "/api/custom/sync/metadata/push", (e) => {
  const sync = require(`${__hooks}/custom_sync.js`)
  const body = new DynamicModel({
    syncMode: "full",
    baseSyncedAt: "",
    tickets: [],
    tags: [],
    collections: [],
  })

  e.bindBody(body)

  return e.json(
    200,
    sync.pushMetadataSnapshot({
      app: $app,
      authRecord: e.auth,
      syncMode: toString(body.syncMode || "full").trim(),
      baseSyncedAt: toString(body.baseSyncedAt || "").trim(),
      tickets: body.tickets,
      tags: body.tags,
      collections: body.collections,
    }),
  )
}, $apis.requireAuth())

routerAdd("GET", "/api/custom/sync/metadata/latest", (e) => {
  const sync = require(`${__hooks}/custom_sync.js`)
  return e.json(
    200,
    sync.pullLatestMetadataSnapshot({
      app: $app,
      authRecord: e.auth,
    }),
  )
}, $apis.requireAuth())

routerAdd("POST", "/api/custom/ocr", (e) => {
  const ocr = require(`${__hooks}/custom_ocr.js`)
  const body = new DynamicModel({
    ticketId: "",
    ticketType: "",
    imageBase64: "",
    imageUrl: "",
    fileName: "",
    mimeType: "",
    ocrTextHint: "",
  })

  e.bindBody(body)

  return e.json(
    200,
    ocr.handleCloudOcr({
      authRecord: e.auth,
      body,
    }),
  )
}, $apis.requireAuth())

routerAdd("POST", "/api/custom/ai/summarize", (e) => {
  const ai = require(`${__hooks}/custom_ai.js`)
  const body = new DynamicModel({
    ticketId: "",
    ticketType: "",
    title: "",
    remark: "",
    ocrText: "",
  })

  e.bindBody(body)

  return e.json(
    200,
    ai.handleAiSummarize({
      authRecord: e.auth,
      body,
    }),
  )
}, $apis.requireAuth())

routerAdd("POST", "/api/custom/storage/ticket-images/presign", (e) => {
  const storage = require(`${__hooks}/custom_s3.js`)
  const body = new DynamicModel({
    ticketId: "",
    fileName: "",
  })

  e.bindBody(body)

  return e.json(
    200,
    storage.presignTicketImageUpload({
      authRecord: e.auth,
      ticketId: toString(body.ticketId || "").trim(),
      fileName: toString(body.fileName || "").trim(),
    }),
  )
}, $apis.requireAuth())

routerAdd("POST", "/api/custom/storage/ticket-images/upload", (e) => {
  const storage = require(`${__hooks}/custom_s3.js`)
  return e.json(
    200,
    storage.uploadTicketImage({
      e,
      token: toString(e.requestInfo().query["token"] || "").trim(),
    }),
  )
})

routerAdd("GET", "/api/custom/storage/ticket-images/download", (e) => {
  const storage = require(`${__hooks}/custom_s3.js`)
  return storage.serveTicketImage({
    e,
    token: toString(e.requestInfo().query["token"] || "").trim(),
  })
})
