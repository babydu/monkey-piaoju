# OCR / AI 联调清单

本文档用于联调任务 10 的 PocketBase OCR / AI 代理。

## 目标

- 让 Flutter 客户端继续只调用 PocketBase 自定义接口。
- 让 OCR / AI 的真实 provider 仅通过 PocketBase 后端环境变量切换。
- 在未配置、配置错误或第三方调用失败时返回明确错误，不伪造成功结果。

## 部署前提

开始前请确认以下条件已经满足：

1. PocketBase 已部署，并且会加载 `pb_hooks/main.pb.js`。
2. 以下 hooks 文件已部署到 PocketBase 可执行文件同级目录的 `pb_hooks/` 下：

```text
main.pb.js
custom_ocr.js
custom_ai.js
```

3. 开发者在构建 Flutter 客户端时，已通过 `--dart-define=POCKETBASE_URL=<YOUR_POCKETBASE_URL>` 预置真实 PocketBase 地址。
4. 已准备一个可登录账号，并能拿到 PocketBase `Bearer token`。

## 环境变量

### 讯飞 OCR

最小必填：

```text
OCR_PROVIDER=xfyun
XFYUN_OCR_URL=<YOUR_XFYUN_OCR_URL>
XFYUN_OCR_APP_ID=<YOUR_XFYUN_OCR_APP_ID>
XFYUN_OCR_API_KEY=<YOUR_XFYUN_OCR_API_KEY>
XFYUN_OCR_API_SECRET=<YOUR_XFYUN_OCR_API_SECRET>
XFYUN_OCR_API_NAME=sf8e6aca1
XFYUN_OCR_CATEGORY=ch_en_public_cloud
```

可选：

```text
# 一般无需修改，除非切换到别的讯飞 OCR 路由
XFYUN_OCR_API_NAME=sf8e6aca1
# 业务类别应与讯飞文档要求一致
XFYUN_OCR_CATEGORY=ch_en_public_cloud
```

### 讯飞星辰 AI

最小必填：

```text
AI_PROVIDER=xfyun_openai
XFYUN_AI_URL=<YOUR_XFYUN_AI_URL>
XFYUN_AI_API_KEY=<YOUR_XFYUN_AI_API_KEY>
XFYUN_AI_MODEL=<YOUR_XFYUN_AI_MODEL>
```

可选：

```text
AI_OPENAI_TEMPERATURE=0.2
AI_OPENAI_MAX_TOKENS=220
```

说明：

- 如果你接的是讯飞官方兼容推理接口，通常继续使用 `AI_PROVIDER=xfyun_openai`。
- 如果你接的是 One API、New API 或其他 OpenAI 兼容聚合网关，优先改用 `AI_PROVIDER=openai_compatible`。

### 兼容占位代理

如果临时不走讯飞，而是走你自己的 HTTP 代理：

```text
OCR_PROVIDER=custom_http
OCR_PROXY_URL=<YOUR_OCR_PROXY_URL>
OCR_PROXY_AUTH_HEADER=<OPTIONAL_HEADER_NAME>
OCR_PROXY_AUTH_TOKEN=<OPTIONAL_HEADER_VALUE>

AI_PROVIDER=custom_http
AI_SUMMARY_PROXY_URL=<YOUR_AI_PROXY_URL>
AI_SUMMARY_PROXY_AUTH_HEADER=<OPTIONAL_HEADER_NAME>
AI_SUMMARY_PROXY_AUTH_TOKEN=<OPTIONAL_HEADER_VALUE>
```

## 启动顺序

1. 更新 PocketBase 运行环境中的 OCR / AI 相关环境变量。
2. 确认 `custom_ocr.js` 和 `custom_ai.js` 已部署到目标实例。
3. 重启 PocketBase。
4. 先用 HTTP 接口联调，再回到 Flutter App 里验证页面链路。

## HTTP 联调顺序

### Step 1：确认登录态可用

先确认你已经拿到 PocketBase token。

如果还没有 token，请先完成已有的短信登录联调。

### Step 2：联调 `/api/custom/ocr`

请求示例：

```bash
curl -X POST "https://your-pocketbase.example.com/api/custom/ocr" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <USER_TOKEN>" \
  -d '{
    "ticketId": "ticket-001",
    "ticketType": "发票",
    "fileName": "receipt.jpg",
    "mimeType": "image/jpeg",
    "imageBase64": "<BASE64_IMAGE>"
  }'
```

预期响应：

```json
{
  "success": true,
  "provider": "xfyun",
  "text": "识别出的票据文本",
  "message": "云端 OCR 已完成"
}
```

重点检查：

1. HTTP 状态码为 `200`。
2. `success=true`。
3. `provider` 与当前环境变量选择一致。
4. `text` 非空。
5. 失败时返回明确 `message`，而不是空结果。

### Step 3：联调 `/api/custom/ai/summarize`

请求示例：

```bash
curl -X POST "https://your-pocketbase.example.com/api/custom/ai/summarize" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <USER_TOKEN>" \
  -d '{
    "ticketId": "ticket-001",
    "ticketType": "发票",
    "title": "测试票据",
    "remark": "用于联调",
    "ocrText": "这里放 OCR 文本原文"
  }'
```

预期响应：

```json
{
  "success": true,
  "provider": "xfyun_openai 或 openai_compatible",
  "summary": "50 到 150 字的中文票据摘要",
  "message": "AI 整理已完成"
}
```

重点检查：

1. `summary` 非空。
2. `provider` 与当前环境变量选择一致。
3. 摘要为纯文本，不带 Markdown。
4. 摘要长度大致符合 50 到 150 字目标。
5. 没有明显虚构 OCR 中不存在的信息。

## Flutter 端回归检查

HTTP 联调通过后，再回到 App 中检查以下链路：

1. 登录后进入某张票据详情页。
2. 点击“云端 OCR”，确认：
   - 成功后 `ocr_raw_text` 被更新。
   - 失败时 snackbar 提示明确，且本地旧数据不被覆盖。
3. 点击“AI 整理”，确认：
   - 成功后摘要被写回本地数据库。
   - 失败时仍保留旧摘要。
4. 打开设置页，确认 OCR / AI 文案仍体现“服务端 provider 决定实际提供商”。

## 常见失败定位

### 1. 返回“服务端尚未配置...”

说明目标 provider 所需环境变量没有完整注入，优先检查：

- `OCR_PROVIDER` / `AI_PROVIDER`
- 对应 provider 的 URL、key、secret、model 等字段
- PocketBase 重启后环境变量是否真正生效

### 2. 返回“当前账号缺少登录态”

说明请求没有带 `Authorization: Bearer <USER_TOKEN>`，或者 token 已失效。

### 3. OCR 返回“缺少 payload.result.text”或“解析失败”

说明第三方真实返回结构与当前代码假设不一致，需要进一步对照第三方响应体调整解析逻辑。

### 4. AI 返回“缺少摘要字段”

说明第三方返回不是标准 OpenAI 兼容结构，或者 `choices[0].message.content` 为空。

### 5. AI 返回 HTML 页面而不是 JSON

如果返回内容中出现 `<!doctype html>`、`One API` 等网页标记，说明当前 AI URL 指向了管理后台或网页入口，而不是实际 API 地址。

优先检查：

- `AI_PROVIDER` 是否应该改成 `openai_compatible`
- `AI_OPENAI_URL` 或 `XFYUN_AI_URL` 是否为完整接口地址，例如 `/v1/chat/completions`
- 当前地址是否会直接返回 JSON，而不是网页 HTML

### 6. App 里仍显示默认 PocketBase 占位域名

说明 Flutter 启动时没有传入真实 `POCKETBASE_URL`。

## 当前建议联调策略

建议按下面顺序推进：

1. 先只开 `OCR_PROVIDER=xfyun`，验证 `/api/custom/ocr`。
2. OCR 稳定后，再开 `AI_PROVIDER=xfyun_openai`，验证 `/api/custom/ai/summarize`。
3. 两个接口都稳定后，再回到 Flutter 详情页做端到端联调。

这样更容易定位问题来自 OCR、AI、PocketBase hooks，还是 Flutter 页面链路。
