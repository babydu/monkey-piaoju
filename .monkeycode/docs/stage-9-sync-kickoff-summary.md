# 阶段摘要：任务 8 收口与任务 9 起步

## 本轮目标

1. 补齐会员中心异常路径测试，完善会员页回归保护。
2. 按既定 tasklist 开始推进任务 9，同步编排阶段先落元数据推送骨架。
3. 形成一份便于后续提交与阶段审查的变更摘要。

## 本轮完成内容

### 1. 会员中心异常路径测试补齐

- `apps/mobile/test/widget_test.dart`
- 新增两条会员中心异常路径测试：
  - 已登录但未输入 `orderId` / `externalOrderId` 时，查询按钮保持禁用，并显示提示文案。
  - 查单接口返回错误时，页面展示错误消息，且不会错误显示“刷新会员状态”动作。
- 现有会员中心相关 widget test 已覆盖：
  - 游客态禁用查单
  - paid 状态查单后显示刷新会员状态入口
  - 缺少标识符时禁用查单
  - 查单失败时展示错误文案

### 2. 同步阶段起步实现

- PocketBase 新增同步元数据推送接口骨架：
  - `POST /api/custom/sync/metadata/push`
  - 文件：
    - `apps/pocketbase/pb_hooks/custom_sync.js`
    - `apps/pocketbase/pb_hooks/main.pb.js`
- 当前服务端行为：
  - 需要登录态
  - 仅允许具备会员能力的账号使用（试用会员 / 付费会员 / 超级管理员）
  - 校验 `tickets`、`tags`、`collections` 三类载荷
  - 返回 accepted / total 统计和 warnings
  - 当前为 `metadata_push_stub` 阶段，不直接假设现网 PocketBase 集合 schema

- Flutter 端新增同步应用层：
  - `apps/mobile/lib/features/sync/application/sync_api_client.dart`
  - `apps/mobile/lib/features/sync/application/sync_service.dart`
  - `apps/mobile/lib/features/sync/application/sync_providers.dart`
- 当前客户端行为：
  - 从本地数据库导出完整票据、标签、合集元数据快照
  - 调用同步元数据推送接口
  - 返回同步统计结果

### 3. 本地数据库导出能力补齐

- `apps/mobile/lib/core/database/database_models.dart`
- `apps/mobile/lib/core/database/app_database_service.dart`
- `apps/mobile/lib/core/database/app_database.dart`
- `apps/mobile/lib/core/database/app_database_web.dart`

新增导出模型与接口：

- `SyncTicketRecord`
- `SyncTagRecord`
- `SyncCollectionRecord`
- `exportSyncTickets()`
- `exportSyncTags()`
- `exportSyncCollections()`

这为后续真正接入 `pocketbase_drift`、同步队列和 S3 文件直传提供了本地快照出口。

### 4. 个人中心增加手动同步入口

- `apps/mobile/lib/features/profile/presentation/profile_page.dart`

新增内容：

- “手动同步票据元数据”按钮
- 最近一次同步统计展示
- 成功/失败 Snackbar 反馈

当前口径：

- 这是任务 9 的起步能力，不代表文件直传和双端重放已经完成。
- 当前只实现元数据快照推送骨架，不会伪装成完整云同步已上线。

## 测试与验证

本轮已通过：

- `flutter analyze`
- `flutter test test/widget_test.dart`
- `flutter test test/sync_api_client_test.dart`
- `flutter test test/payment_api_client_test.dart test/auth_state_test.dart test/member_access_test.dart`
- `node --check pb_hooks/custom_sync.js && node --check pb_hooks/main.pb.js`

## 当前剩余缺口

任务 9 仍有以下内容待继续：

1. 将当前 `metadata_push_stub` 升级为真实的 PocketBase 元数据入库或 `pocketbase_drift` 同步链路。
2. 增加同步队列、失败重试、离线重放和冲突处理。
3. 增加 S3 预签名 URL、文件上传下载和图片文件同步。
4. 补齐退出应用同步、定时同步和更多页面入口。
5. 为同步状态机补更多测试，覆盖离线、重试和冲突路径。

## 审查关注点

本轮改动应重点审查以下事项：

1. 会员中心测试是否已经覆盖主要正常/异常路径。
2. 手动同步入口是否只对具备会员能力的账号开放，且失败提示是否准确。
3. 同步接口是否明确标注为骨架阶段，没有误导为完整云同步上线。
4. 数据库导出模型是否与后续真实同步字段规划兼容。
