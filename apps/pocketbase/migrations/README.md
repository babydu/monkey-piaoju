# Migrations 说明

当前仓库还没有提交真实 PocketBase migration 文件。任务 7 先采用“后台手工补字段 + 联调通过后再固化 migration”的方式，避免在未确认现网 schema 的情况下写出不匹配的迁移脚本。

## `users` 最小字段清单

| 字段名 | 类型 | 默认值 | 说明 |
| --- | --- | --- | --- |
| `phone` | text | 无 | 手机号，建议唯一约束 |
| `memberStatus` | text | `inactive` | 会员状态 |
| `memberPlan` | text | `free` | 套餐标识 |
| `memberExpireAt` | date | `null` | 会员到期时间 |
| `cloudSpaceUsed` | number | `0` | 已用云空间 |
| `cloudSpaceQuota` | number | `0` | 云空间额度 |
| `guestUpgradedAt` | date | `null` | 游客转正式账号时间 |

建议索引：

- 唯一索引：`phone`

## `orders` 最小字段清单

| 字段名 | 类型 | 默认值 | 说明 |
| --- | --- | --- | --- |
| `user` | relation -> `users` | 无 | 所属用户 |
| `productId` | text | 无 | 产品标识 |
| `status` | text | `pending` | 订单状态 |
| `amount` | number | 无 | 订单金额 |
| `paidAt` | date | `null` | 支付时间 |
| `channel` | text | `null` | 支付渠道 |
| `externalOrderId` | text | `null` | 第三方订单号 |

建议索引：

- 普通索引：`externalOrderId`

## 手工变更顺序

1. 先在测试 PocketBase 实例中补 `users` 字段和 `phone` 唯一索引。
2. 部署 `pb_hooks/main.pb.js` 与 `pb_hooks/custom_sms_auth.js`。
3. 联调 `POST /api/custom/sms/send` 与 `POST /api/custom/sms/verify`。
4. 认证闭环稳定后，再补 `orders` 集合字段。
5. 最后再从测试环境导出或整理为正式 migration 文件。

## 现网数据注意事项

- 如果现有 `users` 里已经有历史数据，创建 `phone` 唯一索引前先检查是否存在重复手机号或空值脏数据。
- 如果旧记录没有 `memberStatus` 和 `memberPlan`，建议先批量回填为 `inactive` 和 `free`。
- 在支付能力上线前，`orders` 可以先只建字段，不急于加复杂状态机约束。
