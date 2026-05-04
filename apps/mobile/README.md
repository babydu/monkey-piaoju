# Ticket Manager Mobile

## Build Notes

本 App 的 PocketBase 地址属于开发者预置的后端配置，不是最终用户在 App 内手动填写的运行时参数。

以下能力默认依赖这个预置后端地址：

- 短信验证码登录
- 会员状态与试用续期
- 云端保存与图片同步
- 会员云端 OCR
- AI 整理

开发者在本地运行或构建 APK 时，需要注入真实 PocketBase 地址：

```bash
flutter run --dart-define=POCKETBASE_URL=https://your-pocketbase.example.com

flutter build apk --release --dart-define=POCKETBASE_URL=https://your-pocketbase.example.com
```

如果未注入真实地址，App 会把相关云能力统一视为“当前版本暂未连接云端服务”，而不是提示最终用户去配置后端地址。

## Release Build Helper

仓库提供了 `build_release.sh`，用于在构建时强制检查 `POCKETBASE_URL` 是否已经由开发者提供。
