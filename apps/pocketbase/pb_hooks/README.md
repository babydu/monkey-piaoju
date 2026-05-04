# PocketBase Hooks 说明

## 目标

本目录用于放置 PocketBase 自定义路由与服务端集成代码。

当前任务 7 先落短信认证骨架，后续再继续接支付、S3、OCR 与 AI 代理。
当前任务 9 已新增元数据同步快照接口，要求 PocketBase 侧提供 `sync_metadata_snapshots` 集合做真实持久化。
当前任务 9 还新增了票据原图对象存储代理路由，供 Flutter 在元数据同步后继续上传图片。

## 当前建议目录

```text
pb_hooks/
  README.md
  main.pb.js
  custom_sms_auth.js
  custom_membership.js
  custom_payment.js
  custom_s3.js
  custom_ocr.js
  custom_ai.js
  custom_sms_auth.template.js
```

## 约束

- Flutter 客户端只调用 PocketBase 自定义接口，不直接调用阿里云、讯飞或其他第三方。
- Flutter 客户端当前也只调用 PocketBase 自定义文件同步接口，不直接调用真实对象存储。
- 阿里云 AccessKey、签名、模板等配置只通过服务端环境变量注入。
- S3 AccessKey、Secret、Endpoint、Bucket 等配置也只通过服务端环境变量注入。
- 如使用 STS 临时凭证，额外通过 `ALIYUN_SMS_SECURITY_TOKEN` 注入安全令牌。
- OCR / AI 提供商优先通过 PocketBase 后端环境变量切换，不要求客户端跟随发版。
- 仓库里只保存模板与占位，不保存真实密钥。

## 任务 10 OCR / AI 代理约定

### `POST /api/custom/ocr`

当前支持的 `OCR_PROVIDER`：

- `xfyun`
- `custom_http`

当前行为：

- Flutter 客户端仍只请求 PocketBase 的 `/api/custom/ocr`。
- 当 `OCR_PROVIDER=xfyun` 时，hooks 会从 `XFYUN_OCR_*` 环境变量读取签名信息，并直接调用讯飞 OCR WebAPI。
- 当 `OCR_PROVIDER=custom_http` 时，hooks 会继续把标准化后的 JSON 请求转发到 `OCR_PROXY_URL`。
- 未配置 provider 或关键环境变量缺失时，接口必须返回明确错误，不能伪造成功结果。

建议环境变量：

```text
OCR_PROVIDER=xfyun
XFYUN_OCR_URL=<YOUR_XFYUN_OCR_URL>
XFYUN_OCR_APP_ID=<YOUR_XFYUN_OCR_APP_ID>
XFYUN_OCR_API_KEY=<YOUR_XFYUN_OCR_API_KEY>
XFYUN_OCR_API_SECRET=<YOUR_XFYUN_OCR_API_SECRET>
XFYUN_OCR_API_NAME=sf8e6aca1
XFYUN_OCR_CATEGORY=ch_en_public_cloud
```

兼容占位代理：

```text
OCR_PROVIDER=custom_http
OCR_PROXY_URL=<YOUR_OCR_PROXY_URL>
OCR_PROXY_AUTH_HEADER=<OPTIONAL_HEADER_NAME>
OCR_PROXY_AUTH_TOKEN=<OPTIONAL_HEADER_VALUE>
```

### `POST /api/custom/ai/summarize`

当前支持的 `AI_PROVIDER`：

- `xfyun_openai`
- `openai_compatible`
- `custom_http`

当前行为：

- Flutter 客户端仍只请求 PocketBase 的 `/api/custom/ai/summarize`。
- 当 provider 为 `xfyun_openai` 或 `openai_compatible` 时，hooks 会按 OpenAI 兼容的 chat completions 协议发起非流式摘要请求。
- 当 provider 为 `custom_http` 时，hooks 会继续把标准化后的 JSON 请求转发到 `AI_SUMMARY_PROXY_URL`。
- 摘要要求固定为 50 到 150 字的简体中文纯文本，且不得虚构 OCR 中不存在的事实。

建议环境变量：

```text
AI_PROVIDER=xfyun_openai
XFYUN_AI_URL=<YOUR_XFYUN_AI_URL>
XFYUN_AI_API_KEY=<YOUR_XFYUN_AI_API_KEY>
XFYUN_AI_MODEL=<YOUR_XFYUN_AI_MODEL>
AI_OPENAI_TEMPERATURE=0.2
AI_OPENAI_MAX_TOKENS=220
```

通用 OpenAI 兼容 provider：

```text
AI_PROVIDER=openai_compatible
AI_OPENAI_URL=<YOUR_OPENAI_COMPAT_URL>
AI_OPENAI_API_KEY=<YOUR_OPENAI_COMPAT_API_KEY>
AI_OPENAI_MODEL=<YOUR_OPENAI_COMPAT_MODEL>
```

兼容占位代理：

```text
AI_PROVIDER=custom_http
AI_SUMMARY_PROXY_URL=<YOUR_AI_PROXY_URL>
AI_SUMMARY_PROXY_AUTH_HEADER=<OPTIONAL_HEADER_NAME>
AI_SUMMARY_PROXY_AUTH_TOKEN=<OPTIONAL_HEADER_VALUE>
```

## 任务 9 文件同步接口约定

### `POST /api/custom/storage/ticket-images/presign`

请求头：

```text
Authorization: Bearer <USER_TOKEN>
```

请求体：

```json
{
  "ticketId": "ticket-001",
  "fileName": "receipt.png"
}
```

当前行为：

- 需要登录态，并校验当前用户是否具备该票据的同步权限。
- 服务端生成 `objectKey`，并返回 PocketBase 自身的 upload/download 路由与短时 token。
- 不直接向客户端暴露真实 S3 presigned URL 或 S3 凭证。

### `POST /api/custom/storage/ticket-images/upload`

请求方式：

- `multipart/form-data`
- 通过 `token` 查询参数携带 `presign` 阶段签发的短时上传 token

当前行为：

- 由 `custom_s3.js` 解析 token 后调用 `$filesystem.newS3()` 写入对象存储。
- 上传成功后返回 `objectKey`、`fileName` 和 PocketBase 的下载地址。

### `GET /api/custom/storage/ticket-images/download`

查询参数：

- `token=<short-lived-download-token>`

当前行为：

- 服务端校验 token 后再代理对象存储下载。
- 下载权限同样限制到单个 `userId + ticketId + objectKey`。

## 任务 7 接口约定

### `POST /api/custom/sms/send`

请求体：

```json
{
  "phone": "13800000000"
}
```

建议响应：

```json
{
  "success": true,
  "requestId": "aliyun-request-id",
  "bizId": "aliyun-biz-id",
  "expireSeconds": 300,
  "intervalSeconds": 60
}
```

说明：

- 当前 `/api/custom/sms/verify` 成功后，直接复用 PocketBase `recordAuthResponse()` 返回标准登录响应。
- token 的签发与有效期由 PocketBase `users` 集合的 auth 配置统一控制，不额外依赖自定义 `SMS_VERIFY_JWT_*` 环境变量。

### `POST /api/custom/sms/verify`

请求体：

```json
{
  "phone": "13800000000",
  "code": "1234",
  "bizId": "aliyun-biz-id"
}
```

### `POST /api/custom/member/trial/renew`

请求头：

```text
Authorization: Bearer <USER_TOKEN>
```

当前行为：

- 需要登录态。
- 超级管理员和已开通付费会员账号会直接返回当前账号状态。
- 普通登录用户在“未开始试用”“试用已到期”或“距离到期不超过 12 小时”时，可把试用到期时间刷新到当前时间后 72 小时内。
- 若 `PAYMENT_REAL_CHANNEL_ENABLED=true`，接口会拒绝继续按旧试用策略续期。

### `POST /api/custom/payment/create`

请求体：

```json
{
  "productId": "member_lifetime",
  "amount": 199,
  "channel": "mock",
  "currency": "CNY"
}
```

当前约束：

- 需要登录态。
- `productId` 必须命中服务端内置商品目录，当前仅保留 `member_monthly`、`member_yearly`、`member_lifetime`。
- `amount` 必须与服务端商品目录中的金额完全一致，不能由客户端自行定义价格。

建议响应：

```json
{
  "orderId": "order_id",
  "externalOrderId": "tm_1710000000000_abcd1234",
  "status": "pending",
  "channel": "mock",
  "amount": 199,
  "currency": "CNY",
  "paymentParams": {
    "mode": "manual_callback",
    "orderId": "order_id",
    "externalOrderId": "tm_1710000000000_abcd1234"
  },
  "pollAfterSeconds": 3
}
```

### `POST /api/custom/payment/callback`

请求体：

```json
{
  "orderId": "order_id",
  "externalOrderId": "tm_1710000000000_abcd1234",
  "status": "paid",
  "channel": "mock",
  "callbackSecret": "<PAYMENT_CALLBACK_SECRET>"
}
```

说明：

- 当前 `/api/custom/payment/create` 需要登录态，创建 `orders` 集合中的 `pending` 订单并返回联调占位 `paymentParams`。
- 当前 `/api/custom/payment/callback` 默认关闭，只有在 `PAYMENT_CALLBACK_ENABLED=true` 且 `PAYMENT_CALLBACK_SECRET` 已配置时才允许调用。
- 当前 `/api/custom/payment/callback` 已包含订单状态幂等处理；当状态首次更新为 `paid` 时，会同步更新对应用户的会员状态和云空间额度。

### `GET /api/custom/payment/order-status`

请求头：

```text
Authorization: Bearer <USER_TOKEN>
```

查询参数：

- `orderId` 或 `externalOrderId` 二选一

当前行为：

- 需要登录态。
- 普通用户只能查询自己的订单；超级管理员可用于调试查询任意订单。
- 当前只返回本地 `orders` 集合中的订单状态快照，不主动调用第三方支付查单接口。
- 当订单状态为 `paid` 时，响应会带上 `canRefreshMembership=true`，供客户端决定是否继续刷新会员状态。

建议响应：

```json
{
  "orderId": "order_id",
  "externalOrderId": "tm_1710000000000_abcd1234",
  "productId": "member_lifetime",
  "status": "pending",
  "channel": "mock",
  "amount": 199,
  "paidAt": null,
  "canRefreshMembership": false,
  "pollAfterSeconds": 3
}
```

## 与阿里云接口的映射

- 发送验证码：阿里云 `SendSmsVerifyCode`
- 校验验证码：阿里云 `CheckSmsVerifyCode`

当前模板默认采用阿里云自动生成验证码的方式：

- `TemplateParam` 使用 `##code##`
- 服务端不自行保存明文验证码
- 核验时直接调用阿里云校验接口

## 落地顺序

1. 在 PocketBase 运行环境配置 `.env.example` 中的环境变量。
2. 在 `pb_hooks/main.pb.js` 中注册短信、同步和文件存储相关路由。
3. 在 `pb_hooks/custom_sms_auth.js`、`custom_sync.js`、`custom_s3.js` 中实现参数校验、权限判断和服务端代理逻辑。
4. 补齐并配置短信和对象存储所需环境变量。
5. 为 `users` 集合补字段与索引，并确保存在 `sync_metadata_snapshots` 集合。
6. 与 Flutter 客户端联调 `send` / `verify`、元数据同步和票据图片上传。

## 当前状态

- `main.pb.js` 已按 PocketBase 0.37 JS hooks 官方路由方式注册短信接口。
- `custom_sms_auth.js` 已完成：参数读取、手机号校验、用户查找或创建、标准 auth response 对接。
- 当前 `invokeAliyunOpenApi()` 已按 ACS3-HMAC-SHA256 实现对 `dypnsapi.aliyuncs.com` 的 RPC 风格 `POST /?query...` 调用。
- 如果运行环境使用 STS 临时凭证，请同时注入 `ALIYUN_SMS_SECURITY_TOKEN`。

## 部署方式

如果您的服务器是官方二进制直接运行 PocketBase，则需要把这些文件放到 PocketBase 可执行文件同级目录下的 `pb_hooks/` 中：

```text
your-pocketbase-dir/
  pocketbase
  start.sh
  pb_data/
  pb_hooks/
    main.pb.js
    custom_sms_auth.js
```

完成后重启 PocketBase。官方二进制会自动加载 `pb_hooks/*.pb.js` 文件。

说明：

- `custom_sms_auth.js` 是被 `main.pb.js` 通过 `require()` 加载的本地模块。
- `custom_membership.js` 同样是被 `main.pb.js` 通过 `require()` 加载的本地模块。
- `custom_payment.js` 同样是被 `main.pb.js` 通过 `require()` 加载的本地模块。
- 真正会被 PocketBase 自动发现的入口文件是 `main.pb.js`。
- 如果后续您需要编辑 hooks 文件，在 UNIX 系统下 PocketBase 通常会自动重载，但正式环境仍建议手动重启后再观察日志。
