# PocketBase 接入说明

## 目标

本目录用于补充现有 PocketBase 服务所需的 hooks、迁移和自定义接口，不重新承担生产部署职责。

## 计划内容

- `pb_hooks/`：短信登录、支付回调、同步元数据聚合、OCR 代理、AI 摘要代理。
- `migrations/`：`users` 扩展字段、`orders` 集合结构与索引。
- `.env.example`：服务端环境变量模板，不保存真实密钥。

### `sync_metadata_snapshots` 建议字段

- `user`: relation -> `users`
- `payload`: json 或 text，用于保存最近一次元数据快照原文
- `ticketCount`: number
- `tagCount`: number
- `collectionCount`: number
- `syncedAt`: date

当前 `POST /api/custom/sync/metadata/push` 已不再是纯计数占位接口，而是要求服务端存在 `sync_metadata_snapshots` 集合并真正持久化快照。

## 任务 9 文件同步约定

### 当前推荐方案

- 票据图片不再通过 `custom_s3.js` 自定义 presign 路由上传。
- Flutter 客户端直接使用 PocketBase 原生文件记录接口：
  - 查询：`GET /api/collections/ticket_images/records`
  - 新增：`POST /api/collections/ticket_images/records`
  - 更新：`PATCH /api/collections/ticket_images/records/{recordId}`
  - 下载：`GET /api/files/ticket_images/{recordId}/{fileName}`
- 图片底层存储是否落本地磁盘或 S3，由 PocketBase 服务自身的存储配置决定；客户端不再感知对象存储细节。

### `ticket_images` 集合建议

- 集合名：`ticket_images`
- 字段：
  - `user`: relation -> `users`，必填，单选
  - `ticketId`: text，必填
  - `originalImage`: file，必填，单文件
- 建议索引：
  - `user + ticketId`
- 建议 API Rule：
  - `listRule`: `@request.auth.id != "" && user = @request.auth.id`
  - `viewRule`: `@request.auth.id != "" && user = @request.auth.id`
  - `createRule`: `@request.auth.id != "" && user = @request.auth.id`
  - `updateRule`: `@request.auth.id != "" && user = @request.auth.id`
  - `deleteRule`: `@request.auth.id != "" && user = @request.auth.id`

### 说明

- `imageOriginalRemoteObjectKey` 字段现在可复用为 PocketBase 图片记录 id，而不是 S3 object key。
- `imageOriginalRemoteDownloadUrl` 字段现在保存 PocketBase 文件相对地址，例如 `/api/files/ticket_images/img-001/receipt.png`。
- 如果 PocketBase 服务端已经配置 S3 存储后端，图片文件会自动写入 S3，无需额外自定义 hook。
- OCR 与 AI 代理仍通过 PocketBase 自定义路由承载，相关密钥仍仅保存在服务端环境变量中。

## 任务 7 当前约定

### 客户端接入目标

- Flutter 客户端当前默认通过自定义接口完成短信登录：`POST /api/custom/sms/send` 与 `POST /api/custom/sms/verify`。
- 登录成功后，客户端会把本地游客票据绑定到返回的用户 ID，作为后续云同步前的账号归属步骤。
- 客户端刷新会员状态时调用 `POST /api/collections/users/auth-refresh`，并要求返回最新用户记录与 token。
- Flutter 客户端已新增 `PocketBaseBatchClient`，默认面向 `piaoju` 集合构造 `/api/batch` 请求，后续同步阶段可直接复用。

### `users` 建议扩展字段

- `phone`: string，手机号，建议唯一索引。
- `memberStatus`: string，例如 `inactive`、`active`、`expired`。
- `memberPlan`: string，例如 `monthly`、`yearly`、`lifetime`。
- `memberExpireAt`: date，可空。
- `trialEndsAt`: date，可空，用于记录试用会员到期时间。
- `isSuperAdmin`: bool，默认 `false`。
- `role`: string，可空，推荐对超级管理员使用 `super_admin`。
- `cloudSpaceUsed`: number，默认 `0`。
- `cloudSpaceQuota`: number，默认 `0`。
- `guestUpgradedAt`: date，可空，用于标记游客升级时间。

建议额外约束：

- `phone` 字段开启唯一约束，避免同手机号重复创建用户。
- `memberStatus` 默认值设为 `inactive`。
- `memberPlan` 默认值设为 `free`。
- `trialEndsAt` 默认值可为空。
- `isSuperAdmin` 默认值设为 `false`。
- `cloudSpaceUsed` 和 `cloudSpaceQuota` 默认值都设为 `0`。
- `phone` 建议允许通过 API 返回，供客户端读取当前登录手机号。

### `orders` 建议字段

- `user`: relation -> `users`
- `productId`: string
- `status`: string，例如 `pending`、`paid`、`closed`、`refunded`
- `amount`: number
- `paidAt`: date，可空
- `channel`: string，可空
- `externalOrderId`: string，可空，建议索引

建议额外约束：

- `status` 默认值可设为 `pending`。
- `externalOrderId` 建议建普通索引，支付回调阶段按该字段做幂等匹配。
- 若后续一个三方订单号只允许落一条记录，可进一步升级为唯一约束。

### `/api/custom/sms/verify` 返回建议

客户端当前兼容以下字段组合，建议至少返回这些值：

```json
{
  "token": "jwt-or-pocketbase-token",
  "record": {
    "id": "user_id",
    "phone": "13800000000",
    "isMember": false,
    "memberStatus": "inactive",
    "memberPlan": "free"
  }
}
```

如果实际返回结构不同，Flutter 端需要继续做字段适配。

## 服务器落地顺序

### 1. 配置环境变量

至少准备这些变量：

- `ALIYUN_SMS_ACCESS_KEY_ID`
- `ALIYUN_SMS_ACCESS_KEY_SECRET`
- `ALIYUN_SMS_SIGN_NAME`
- `ALIYUN_SMS_TEMPLATE_CODE`

兼容说明：

- 当前 hooks 同时兼容 `ALIYUN_SMS_ACCESS_KEY_ID` 和 `ALIYUN_ACCESS_KEY_ID`
- 当前 hooks 同时兼容 `ALIYUN_SMS_ACCESS_KEY_SECRET` 和 `ALIYUN_ACCESS_KEY_SECRET`

按需补充：

- `ALIYUN_SMS_SECURITY_TOKEN`
- `ALIYUN_SMS_ENDPOINT`
- `ALIYUN_SMS_REGION`
- `ALIYUN_SMS_TEMPLATE_PARAM_CODE_KEY`
- `ALIYUN_SMS_TEMPLATE_PARAM_MIN_KEY`
- `ALIYUN_SMS_VALID_SECONDS`
- `ALIYUN_SMS_CODE_LENGTH`
- `ALIYUN_SMS_CODE_TYPE`
- `ALIYUN_SMS_INTERVAL_SECONDS`
- `TRIAL_MEMBER_ENABLED`
- `TRIAL_MEMBER_DURATION_HOURS`
- `TRIAL_MEMBER_RENEW_WINDOW_HOURS`
- `PAYMENT_REAL_CHANNEL_ENABLED`
- `PAYMENT_DEFAULT_CHANNEL`
- `PAYMENT_DEFAULT_CURRENCY`
- `PAYMENT_MEMBER_CLOUD_SPACE_QUOTA_MB`
- `PAYMENT_CALLBACK_ENABLED`
- `PAYMENT_CALLBACK_SECRET`
- `S3_BUCKET`
- `S3_REGION`
- `S3_ENDPOINT`
- `S3_ACCESS_KEY_ID`
- `S3_SECRET_ACCESS_KEY`
- `S3_FORCE_PATH_STYLE`
- `S3_PRESIGN_TOKEN_SECRET`
- `S3_PRESIGN_EXPIRES_SECONDS`
- `OCR_PROVIDER`
- `XFYUN_OCR_URL`
- `XFYUN_OCR_APP_ID`
- `XFYUN_OCR_API_KEY`
- `XFYUN_OCR_API_SECRET`
- `XFYUN_OCR_API_NAME`
- `XFYUN_OCR_CATEGORY`
- `OCR_PROXY_URL`
- `OCR_PROXY_AUTH_HEADER`
- `OCR_PROXY_AUTH_TOKEN`
- `AI_PROVIDER`
- `XFYUN_AI_URL`
- `XFYUN_AI_API_KEY`
- `XFYUN_AI_MODEL`
- `AI_OPENAI_URL`
- `AI_OPENAI_API_KEY`
- `AI_OPENAI_MODEL`
- `AI_OPENAI_TEMPERATURE`
- `AI_OPENAI_MAX_TOKENS`
- `AI_SUMMARY_PROXY_URL`
- `AI_SUMMARY_PROXY_AUTH_HEADER`
- `AI_SUMMARY_PROXY_AUTH_TOKEN`

### 2. 上传 hooks 文件

如果您的 PocketBase 是官方二进制直接运行，请把以下文件放到 PocketBase 可执行文件同级目录的 `pb_hooks/` 下：

- `apps/pocketbase/pb_hooks/main.pb.js`
- `apps/pocketbase/pb_hooks/custom_sms_auth.js`
- `apps/pocketbase/pb_hooks/custom_membership.js`

当前不需要部署：

- `custom_sms_auth.template.js`
- `README.md`

新增支付骨架时，还需要部署：

- `apps/pocketbase/pb_hooks/custom_payment.js`

新增文件同步时，还需要部署：

- `apps/pocketbase/pb_hooks/custom_s3.js`

新增 OCR / AI 代理时，还需要部署：

- `apps/pocketbase/pb_hooks/custom_ocr.js`
- `apps/pocketbase/pb_hooks/custom_ai.js`

### 3. 在 PocketBase 后台补字段

先补 `users`：

- `phone`
- `memberStatus`
- `memberPlan`
- `memberExpireAt`
- `trialEndsAt`
- `isSuperAdmin`
- `role`
- `cloudSpaceUsed`
- `cloudSpaceQuota`
- `guestUpgradedAt`

后补 `orders`：

- `user`
- `productId`
- `status`
- `amount`
- `paidAt`
- `channel`
- `externalOrderId`

### 4. 重启 PocketBase

上传 hooks 并确认环境变量生效后，重启 PocketBase 进程。

### 5. 用 HTTP 接口联调

如果当前重点是任务 10 的 OCR / AI provider 联调，优先参考：

- `apps/pocketbase/OCR_AI_PROVIDER_SETUP.md`

先发验证码：

```bash
curl -X POST "https://your-pocketbase.example.com/api/custom/sms/send" \
  -H "Content-Type: application/json" \
  -d '{"phone":"13800000000"}'
```

预期响应至少包含：

- `success`
- `requestId`
- `bizId`
- `expireSeconds`
- `intervalSeconds`

再核验验证码：

```bash
curl -X POST "https://your-pocketbase.example.com/api/custom/sms/verify" \
  -H "Content-Type: application/json" \
  -d '{"phone":"13800000000","code":"1234","bizId":"replace-with-biz-id"}'
```

预期响应由 PocketBase `recordAuthResponse()` 生成，至少应包含：

- `token`
- `record.id`
- `record.phone`
- `record.memberStatus`
- `record.memberPlan`

说明：

- 当前登录 token 的签发与有效期由 PocketBase `users` 集合自身的 auth 配置决定。
- `custom_sms_auth.js` 当前不会额外读取或覆盖自定义 `SMS_VERIFY_JWT_*` 环境变量。

创建会员订单：

```bash
curl -X POST "https://your-pocketbase.example.com/api/custom/payment/create" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <USER_TOKEN>" \
  -d '{"productId":"member_lifetime","amount":199,"channel":"mock","currency":"CNY"}'
```

预期响应至少包含：

- `orderId`
- `externalOrderId`
- `status`
- `paymentParams`

支付回调联调：

```bash
curl -X POST "https://your-pocketbase.example.com/api/custom/payment/callback" \
  -H "Content-Type: application/json" \
  -d '{"externalOrderId":"replace-with-external-order-id","status":"paid","channel":"mock","callbackSecret":"<PAYMENT_CALLBACK_SECRET>"}'
```

当前约定：

- `productId` 必须命中服务端内置商品目录，当前仅保留 `member_monthly`、`member_yearly`、`member_lifetime`。
- `amount` 必须与服务端商品目录中的固定金额一致，不能由客户端自定义价格。
- `paymentParams` 仍是联调占位结构，后续接入真实支付渠道时再替换为真实签名参数或支付链接。
- `payment/callback` 默认关闭，只有在受控联调环境中显式开启后才可使用。
- `payment/callback` 已按订单状态做幂等处理；同一状态重复回调时会返回 `changed=false`。

查询订单状态：

```bash
curl -G "https://your-pocketbase.example.com/api/custom/payment/order-status" \
  -H "Authorization: Bearer <USER_TOKEN>" \
  --data-urlencode "externalOrderId=replace-with-external-order-id"
```

当前约定：

- 需要登录态。
- 普通用户只能查询自己的订单，超级管理员可用于调试查询任意订单。
- 当前接口仅查询 PocketBase 本地 `orders` 记录，作为“恢复购买”与后续真实查单能力的过渡骨架。

支付回调安全约束：

- 首发版本建议保持 `PAYMENT_CALLBACK_ENABLED=false`。
- 仅在受控联调环境中临时打开回调，并通过 `PAYMENT_CALLBACK_SECRET` 做服务端校验。

试用会员续期：

```bash
curl -X POST "https://your-pocketbase.example.com/api/custom/member/trial/renew" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <USER_TOKEN>"
```

当前约定：

- 仅登录用户可调用。
- 若当前账号为普通登录用户，且尚未开通付费会员，则接口会在“未开始试用”“试用已到期”或“距离到期不超过 12 小时”时把试用到期时间刷新到当前时间后 72 小时内。
- 若 `PAYMENT_REAL_CHANNEL_ENABLED=true`，该续期接口会拒绝继续使用旧试用策略。

## 常见排查点

- `/api/custom/sms/send` 返回 404：通常是 `main.pb.js` 没被 PocketBase 成功加载。
- 返回 400 且提示缺少配置：先检查 `start.sh` 是否真的把短信环境变量传给 PocketBase 进程。
- 发码成功但核验始终失败：优先确认 `bizId` 是否来自同一次发码响应，且验证码模板使用的是 `##code##` 动态码方案。
- 登录成功但客户端会员状态不对：检查 `users` 记录里 `memberStatus`、`memberPlan` 字段是否已存在且允许 API 返回。

## Flutter 端联调方式

开发者在构建或运行 Flutter 客户端时，需要预置 PocketBase 地址：

```bash
flutter run --dart-define=POCKETBASE_URL=https://your-pocketbase.example.com
```

说明：

- 这是开发者构建配置，不是最终用户在 App 内手动填写的运行时配置。
- 若未在构建时注入真实地址，短信登录、会员、云同步、云端 OCR 和 AI 整理都会不可用。

## 说明

- 当前仓库内不保存生产密钥。
- 生产环境的 Settings、S3 和支付配置保持在现有 PocketBase 后台中维护。
- 当前已提供阿里云短信认证接入模板：`pb_hooks/custom_sms_auth.template.js`。
