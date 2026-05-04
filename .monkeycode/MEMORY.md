# 用户指令记忆

本文件记录了用户的指令、偏好和教导，用于在未来的交互中提供参考。

## 格式

### 用户指令条目
用户指令条目应遵循以下格式：

[用户指令摘要]
- Date: [YYYY-MM-DD]
- Context: [提及的场景或时间]
- Instructions:
  - [用户教导或指示的内容，逐行描述]

### 项目知识条目
Agent 在任务执行过程中发现的条目应遵循以下格式：

[项目知识摘要]
- Date: [YYYY-MM-DD]
- Context: Agent 在执行 [具体任务描述] 时发现
- Category: [代码结构|代码模式|代码生成|构建方法|测试方法|依赖关系|环境配置]
- Instructions:
  - [具体的知识点，逐行描述]

## 去重策略
- 添加新条目前，检查是否存在相似或相同的指令
- 若发现重复，跳过新条目或与已有条目合并
- 合并时，更新上下文或日期信息
- 这有助于避免冗余条目，保持记忆文件整洁

## 条目

[会员云端 OCR 与 AI 整理当前采用统一云端服务抽象]
- Date: 2026-04-22
- Context: Agent 在推进任务 10 的最小闭环实现时发现
- Category: 代码模式
- Instructions:
  - Flutter 端当前通过 `apps/mobile/lib/features/ocr/application/cloud_vision_service.dart` 统一承载云端 OCR 与 AI 整理调用，默认走 PocketBase 代理路由。
  - `CloudVisionService` 负责会员能力校验、图片读取与请求编排；`CloudVisionApiClient` 负责 Dio 请求和错误解析。
  - Ticket 详情页当前已接入真正可点击的“云端 OCR”和“AI 整理”动作，成功后分别写回 `ocr_raw_text` 与 `aiSummary`，失败时保留本地数据并展示可重试提示。
  - PocketBase 当前新增 `/api/custom/ocr` 和 `/api/custom/ai/summarize` 骨架，默认依赖 `OCR_PROXY_URL` 与 `AI_SUMMARY_PROXY_URL` 等环境变量；未配置时必须返回明确错误，不能伪造成功结果。

[设置页不向客户端暴露联调配置状态]
- Date: 2026-04-22
- Context: 用户在修复短信登录问题时补充客户端产品要求
- Instructions:
  - 设置页不应向客户端用户显式展示 PocketBase 联调配置状态。
  - 类似“联调配置”“未配置 PocketBase 服务地址”这类面向开发调试的信息应从客户端界面移除。

[PocketBase 地址应由开发者预置到客户端构建中]
- Date: 2026-04-22
- Context: 用户在要求构建新 APK 前补充后端接入约束
- Instructions:
  - PocketBase 是 App 的后端基础设施地址，应由开发者在构建或发版流程中预置，不应要求最终用户手动填写或理解该配置。
  - 会员功能、短信验证码、云端 OCR、AI 整理等能力都默认依赖这个预置后端地址。
  - 面向最终用户的错误提示不应暴露 `--dart-define`、服务地址配置等开发术语。

[新增票据页 OCR 交互后续需优化]
- Date: 2026-04-22
- Context: 用户在继续修复会员与云能力问题时补充后续产品想法
- Instructions:
  - 新增票据页面的 OCR 区域后续应先只显示一个“开始识别”按钮。
  - 用户第一次点击“开始识别”并完成一次识别后，再显示“重试”按钮。
  - 点击“重试”时，弹出小弹窗，提供“继续本地 OCR”和“云端 OCR”两个入口。
  - 该优化可以不在当前修复轮次内完成，但应纳入后续开发计划。

[短信登录必须以真实登录态为准]
- Date: 2026-04-22
- Context: Agent 在修复短信验证码发送失败与假登录提示问题时发现
- Category: 代码模式
- Instructions:
  - `AuthApiClient.sendSmsCode()` 不能仅按 HTTP 200 判成功；当返回 `success=false` 或缺少 `bizId` 时必须按失败处理。
  - `AuthApiClient.verifySmsCode()` 若解析后的 `AuthState` 仍为游客态，必须按失败处理，不能让 UI 显示登录成功。
  - 登录弹窗必须先完成一次成功发码并持有对应 `bizId`，才允许继续验证码校验。

[Android release 包必须在主清单声明网络权限]
- Date: 2026-04-22
- Context: Agent 在排查 release APK 中短信验证码发送失败时发现
- Category: 环境配置
- Instructions:
  - `apps/mobile/android/app/src/main/AndroidManifest.xml` 必须声明 `android.permission.INTERNET`，不能只放在 `debug` 或 `profile` 清单中。
  - 否则 release APK 中所有 PocketBase 相关网络请求都可能直接失败，即使后端地址已正确注入。

[认证状态变更失败必须向 UI 继续抛错]
- Date: 2026-04-22
- Context: Agent 在排查试用会员续期误报成功时发现
- Category: 代码模式
- Instructions:
  - `apps/mobile/lib/features/auth/application/auth_providers.dart` 中会改变认证态或会员态的异步操作，不能只把异常写入 `AsyncValue` 后吞掉。
  - 对于 `verifySmsCode()`、`refreshMembership()`、`renewTrialMembership()` 这类操作，Provider 层在更新 state 后仍需把失败继续抛给 UI，避免界面把真实失败误判为成功。
  - 会员中心对“试用已更新”这类成功提示，必须建立在最新 `AuthState.hasMemberAccess` 已生效的前提上。

[票据详情页后续交互优化按既定计划推进]
- Date: 2026-04-23
- Context: 用户在确认会员试用与 OCR/AI 基础链路可用后，补充后续体验优化方向
- Instructions:
  - `AI 整理` 功能区后续应上移到 `OCR 识别` 区域正下方，优先形成识别后立即整理的操作流。
  - AI 整理结果后续除生成摘要外，还应自动提取票据标题；等票据日期、失效日期、位置、标签、合集等字段补齐后，应继续自动填充这些字段。
  - 标签和合集在 AI 推荐后仍应由用户点击确认，不直接自动落库。
  - 票据图片后续应支持点击放大查看，采用灯箱式预览体验。
  - 已保存票据再次进入详情页时默认应为只读查看态，需显式点击顶部编辑按钮后才进入二次编辑。
  - 当前开发阶段可暂时保留云端 OCR / AI 来源等调试提示，后期产品化阶段应收敛这些提示。
  - 会员试用成功后若云空间仍显示 `0 MB / 0 MB`，需要结合 S3 存储接入计划重新评估字段语义和展示逻辑。
  - `刷新会员状态` 按钮是否保留，需要在后续会员状态链路稳定后再做一次验证和精简判断，由 Agent 按产品合理性决定是否移除。

[试用会员需要分配可用云空间配额]
- Date: 2026-04-23
- Context: Agent 在继续推进任务 9 并排查试用会员云空间显示时发现
- Category: 依赖关系
- Instructions:
  - PocketBase 的 `custom_membership.js` 在开启或续期试用会员时，应为试用用户分配非零 `cloudSpaceQuota`，否则客户端会一直显示 `0 MB / 0 MB`。
  - 当前试用配额建议通过环境变量 `TRIAL_MEMBER_CLOUD_SPACE_QUOTA_MB` 控制，默认值为 `256`。

[本地票据数据必须按账号隔离，禁止多账号串库]
- Date: 2026-04-23
- Context: 用户在实测多账号登录切换时发现严重数据隔离缺陷
- Category: 代码结构
- Instructions:
  - 当前本地数据库不能继续采用“游客数据与任意登录用户共享可见”的默认策略；不同登录账号、游客身份之间必须隔离票据、标签、合集和回收站数据。
  - `getHomeTickets()`、`searchTickets()`、`getTicketDetail()`、`getDeletedTickets()`、`getAllTags()`、`getAllCollections()` 等前台读操作，后续必须按当前身份作用域查询，而不是直接读取全表。
  - 当前实现已收紧为严格作用域：游客只访问 `userId == null` 的数据，登录用户只访问 `userId == 当前用户` 的数据。
  - `bindGuestDataToUser()` 原先会把所有 `userId` 为空的数据直接归属到首次登录用户；该策略现已临时停用为 no-op，后续需要重新设计安全迁移方案，避免游客数据污染多个账号视图。
  - 在该问题修复前，不应将“多账号可安全切换使用同一设备”视为已完成能力。

[云空间已用量当前由同步元数据快照回写]
- Date: 2026-04-27
- Context: Agent 在继续修复任务 9 的云空间显示问题时发现
- Category: 依赖关系
- Instructions:
  - Flutter 同步层在推送元数据快照前，会为每条票据补充 `imageOriginalByteSize`，以便服务端在不依赖 PocketBase 文件元数据 API 的情况下重建当前账号图片已用空间。
  - PocketBase `custom_sync.js` 在每次 `pushMetadataSnapshot()` 成功持久化后，会基于最新 full snapshot 加后续 incrementals 重建票据视图，并将汇总后的图片字节数换算为 MB 后回写到 `users.cloudSpaceUsed`。
  - `users.cloudSpaceUsed` 与 `users.cloudSpaceQuota` 在客户端和服务端都统一按 MB 语义处理；服务端不能把原始字节数直接写入该字段。

[个人中心云空间展示直接依赖认证态刷新]
- Date: 2026-05-02
- Context: Agent 在继续排查任务 9 的会员刷新与云空间显示链路时发现
- Category: 代码模式
- Instructions:
  - 个人中心中的“云空间”展示直接读取 `authControllerProvider` 当前 `AuthState.cloudSpaceLabel`，因此单独执行 `refreshMembership()` 后不需要额外 `invalidate` 也会刷新。
  - 只有“保存进度”“最近保存”“恢复页摘要”这类派生同步 provider，才需要在手动云保存成功后显式 `invalidate`。

[部分同步失败后应保留旧摘要并标记本地仍待保存]
- Date: 2026-05-03
- Context: Agent 在排查“图片已上传但 metadata push 失败”场景时发现
- Category: 代码模式
- Instructions:
  - 当一次手动云保存在部分步骤完成后最终失败时，个人中心与恢复页都不应伪造新的成功摘要。
  - 此时个人中心“保存进度”应回到“当前还有本地内容未保存到云端”，恢复页应继续展示最近一次成功的旧摘要，并提示当前设备仍有未保存到云端的本地变更。

[用户希望先产出设计开发方案]
- Date: 2026-04-20
- Context: 用户提交票据管理 App 功能规范说明书，并要求先设计开发方案，由 AI 后续独立开发
- Instructions:
  - 在开始实现前，先输出可执行的设计开发方案。
  - 方案需要考虑后续由 AI 独立完成开发，因此应明确分层、模块边界、迭代顺序和待确认事项。

[首版采用 Android 优先策略]
- Date: 2026-04-20
- Context: 用户确认票据管理 App 首个可运行版本的交付策略
- Instructions:
  - 首个可运行版本先以 Android 为主，优先打通本地闭环、登录、支付和同步。
  - iOS 在 Android 方案稳定后再补齐适配和联调。

[用户已提供现成 PocketBase 服务]
- Date: 2026-04-20
- Context: 用户补充后端部署前提
- Instructions:
  - PocketBase 已由用户自行部署，开发方案应默认接入现有服务，而不是重新规划部署链路。
  - 后续实施时优先围绕现有 PocketBase 服务做集合、字段、hooks 与接口适配。

[首页采用无底部导航的单页入口布局]
- Date: 2026-04-20
- Context: 用户补充首页 UI 结构要求
- Instructions:
  - 首页顶部左侧为个人中心入口，中间为可返回首页的 logo，右侧为三横线菜单入口。
  - 顶部下方依次为搜索按钮区、标签和合集筛选区、票据列表区。
  - 应用不使用底部导航菜单，主要功能通过首页入口、侧边菜单和页面内操作完成。

[项目当前为空仓库起步]
- Date: 2026-04-20
- Context: Agent 在执行票据管理 App 方案设计时发现
- Category: 代码结构
- Instructions:
  - 当前仓库除 Git 元数据和 `.monkeycode` 外没有现成应用代码，需要按从零初始化项目的方式实施。
  - 方案和任务清单应包含工程初始化、目录结构和基础设施搭建步骤。

[本地 Flutter Android 工具链已安装]
- Date: 2026-04-20
- Context: Agent 在执行开发环境搭建时发现
- Category: 构建方法
- Instructions:
  - Flutter SDK 安装在 `/workspace/tools/flutter`。
  - Android SDK 安装在 `/workspace/tools/android-sdk`，当前可用平台为 `android-34`，构建工具为 `34.0.0`。
  - 运行 Android 相关 Flutter 命令时需要带上 `ANDROID_HOME`、`ANDROID_SDK_ROOT` 和 `JAVA_HOME` 环境变量。

[本地数据库层使用 Drift 代码生成]
- Date: 2026-04-20
- Context: Agent 在为首页接入本地数据库并完成验证时发现
- Category: 代码生成
- Instructions:
  - 修改 `apps/mobile/lib/core/database/app_database.dart` 后，需要在 `apps/mobile` 下执行 `dart run build_runner build` 重新生成 `app_database.g.dart`。
  - 数据库查询面向首页展示时，使用 `AppTag`、`TicketCollection` 和 `TicketCardRecord` 作为界面层模型，避免与 Drift 生成的数据类重名。

[首页顶部栏高度与测试视口保持一致]
- Date: 2026-04-20
- Context: Agent 在修复首页 widget test 渲染异常时发现
- Category: 代码模式
- Instructions:
  - `HomeTopBar` 当前实际高度为 `70`，`SliverPersistentHeader` 的 `minExtent` 和 `maxExtent` 需要与其一致。
  - 否则在 widget test 默认视口下会触发 `layoutExtent exceeds paintExtent` 的渲染断言。

[首页导入入口先走本地草稿闭环]
- Date: 2026-04-20
- Context: Agent 在继续实现导入流程最小闭环时发现
- Category: 代码模式
- Instructions:
  - 首页 FAB 当前通过底部弹层提供“拍照/相册/PDF”三个入口，都会先创建本地草稿票据，再跳转到详情页。
  - 票据详情路由采用 `/tickets/:ticketId`，首页列表和导入流程都通过 `TicketDetailPage.buildPath(ticketId)` 进入详情页。

[按既定路线图分阶段开发并阶段性审查]
- Date: 2026-04-20
- Context: 用户在要求修复代码审查问题时补充长期执行要求
- Instructions:
  - 后续开发需要持续遵循最初的功能规划和已产出的设计开发方案，整体按路线图推进。
  - 每完成一个阶段后，都需要对当阶段代码做一次审查，再继续下一阶段开发。

[恢复链路优先推进核心功能]
- Date: 2026-04-23
- Context: 用户在继续推进云端恢复链路时补充实现优先级要求
- Instructions:
  - 云端恢复相关开发优先做核心功能链路，先保证真正可用的下载、恢复编排和数据正确性。
  - 辅助性的展示、附加说明和体验增强可以延后到后续轮次再完善。

[PocketBase 短信 hooks 采用阿里云 ACS3 RPC 签名调用]
- Date: 2026-04-21
- Context: Agent 在推进任务 7 的 PocketBase 短信认证服务端集成时发现
- Category: 代码模式
- Instructions:
  - `apps/pocketbase/pb_hooks/custom_sms_auth.js` 当前通过阿里云 ACS3-HMAC-SHA256 签名，向 `dypnsapi.aliyuncs.com` 发起 RPC 风格 `POST /?query...` 请求。
  - 若运行环境使用 STS 临时凭证，需同时提供 `ALIYUN_SMS_SECURITY_TOKEN`，并让该请求头参与签名。

[PocketBase 集合变更先手工联调后固化迁移]
- Date: 2026-04-21
- Context: Agent 在整理任务 7 的服务端部署与 schema 变更说明时发现
- Category: 构建方法
- Instructions:
  - 当前 PocketBase 的 `users` 和 `orders` 集合变更优先在测试实例中手工补字段和索引，先验证 Flutter 与 hooks 联调通过。
  - 待现网 schema 和字段权限确认稳定后，再将这些变更固化为正式 migration 文件，避免写出与用户现有 PocketBase 数据结构不匹配的迁移脚本。

[默认直接执行明确建议]
- Date: 2026-04-21
- Context: 用户在确认继续推进当前主线阶段时补充执行偏好
- Instructions:
  - 当我已经有明确的下一步建议时，应默认直接执行，而不是每次都先询问用户。
  - 只有在涉及较大功能更新、技术方案选择、关键信息缺失或需要用户亲自验证的场景时，再停下来征求用户意见。

[认证会话启动时自动刷新]
- Date: 2026-04-21
- Context: Agent 在收口任务 7 的 Flutter 认证与会员状态链路时发现
- Category: 代码模式
- Instructions:
  - `apps/mobile/lib/features/auth/application/auth_providers.dart` 当前会在读取本地持久化登录态后，若已配置 PocketBase 且存在 token，则自动调用 `auth-refresh` 刷新服务端状态。
  - 若刷新因网络超时、连接失败等临时错误而失败，客户端保留本地会话作为兜底。
  - 若刷新明确返回 401/403 等认证失效结果，客户端应清空本地会话并回退游客态，避免继续误判为已登录。

[会员专属能力统一走 MemberAccess]
- Date: 2026-04-21
- Context: Agent 在收口任务 7 的免费版与会员版功能开关骨架时发现
- Category: 代码模式
- Instructions:
  - `apps/mobile/lib/features/auth/application/member_access.dart` 是当前统一的会员能力判定入口。
  - 隐私箱、云端 OCR、AI 整理、云同步等会员能力，后续应通过 `MemberCapability` 和 `MemberAccess` 判断，不要在各页面重复散落权限分支。

[任务 8 先落订单与会员中心骨架]
- Date: 2026-04-21
- Context: Agent 在继续推进支付下单与会员开通流程时发现
- Category: 代码模式
- Instructions:
  - `apps/pocketbase/pb_hooks/custom_payment.js` 当前先实现订单创建、支付回调幂等和会员状态更新骨架，`paymentParams` 仍为联调占位结构。
  - Flutter 端的会员中心入口位于 `apps/mobile/lib/features/payments/presentation/membership_page.dart`，当前负责创建订单、展示最近一次订单返回值，并通过刷新认证态执行“恢复购买”。

[真实支付延后并启用可续期试用会员]
- Date: 2026-04-21
- Context: 用户决定首个上线版本暂不接入真实支付渠道，并重新定义会员体验方案
- Instructions:
  - 首个上线版本暂不集成真实支付渠道，但必须继续保留真实支付的服务端接口抽象、客户端入口骨架和详细接入方案文档，方便后续升级。
  - 首个上线版本中，普通登录用户与付费会员仍需区分；普通登录用户可开启 3 天试用会员体验。
  - 试用续期窗口为“已到期”或“距离到期不超过 12 小时”；每次续期后剩余试用时长不得超过 3 天。
  - 在真实支付渠道正式接入前，普通登录用户可以重复续期试用；真实支付接入后，再按新方案收敛试用规则。
  - 超级管理员继续拥有全部会员能力，不受试用和付费状态限制。

[支付订单状态查询保留本地骨架]
- Date: 2026-04-21
- Context: Agent 在继续补齐真实支付升级边界时发现
- Category: 代码模式
- Instructions:
  - PocketBase 当前已提供 `GET /api/custom/payment/order-status`，用于按 `orderId` 或 `externalOrderId` 查询本地 `orders` 集合中的订单状态快照。
  - 普通用户只能查询自己的订单；超级管理员可用于调试查询任意订单。
  - Flutter 端对应入口为 `PaymentApiClient.getOrderStatus()`，当前仅用于保留“恢复购买/查单”升级边界，不直接接入首发版 UI 主流程。

[会员中心已接入手动订单状态查询占位交互]
- Date: 2026-04-21
- Context: Agent 在继续补齐会员中心的真实支付升级边界时发现
- Category: 代码模式
- Instructions:
  - `apps/mobile/lib/features/payments/presentation/membership_page.dart` 当前已提供手动输入 `orderId` 或 `externalOrderId` 的订单状态查询卡片。
  - 当前查询结果只展示 PocketBase 本地订单快照，并在订单状态为 `paid` 时引导用户继续刷新会员状态。
  - 该交互用于首发版保留“恢复购买/查单”入口，不改变当前以试用会员为主的首发流程。

[支付骨架默认关闭公开回调并由服务端校验商品目录]
- Date: 2026-04-21
- Context: Agent 在修复支付预留骨架的安全风险时发现
- Category: 代码模式
- Instructions:
  - PocketBase 的 `payment/create` 现在只接受服务端商品目录中的商品，当前内置 `member_monthly`、`member_yearly`、`member_lifetime`，并要求客户端 `amount` 与服务端价格完全一致。
  - PocketBase 的 `payment/callback` 现在默认关闭；只有在 `PAYMENT_CALLBACK_ENABLED=true` 且请求携带正确的 `PAYMENT_CALLBACK_SECRET` 时才允许联调。
  - 这样可以在首发版继续保留支付升级边界，同时避免公开占位回调直接开通会员。

[超级管理员全功能与普通登录用户短期试用]
- Date: 2026-04-21
- Context: 用户在要求先做代码审查再继续下一阶段开发时补充的功能口径
- Instructions:
  - 超级管理员（开发者账号）应拥有 App 的全部功能权限。
  - 其他普通登录用户（非付费会员）后续应支持短期试用会员能力。
  - 该试用功能不需要立即插入当前阶段，应结合整体开发进度与既定开发方案，在合适阶段纳入实现。

[阶段审查需同时检查功能目标达成]
- Date: 2026-04-20
- Context: 用户在继续推进开发时补充对审查方式的要求
- Instructions:
  - 代码审查时不仅要检查代码质量和风险，还要检查该阶段功能是否真正实现了预期目标。
  - 开发过程中必须严格按照既定开发规划和设计方案推进；如关键信息不足，需要主动要求或引导用户补充。

[相册导入当前采用本地沙箱保存策略]
- Date: 2026-04-20
- Context: Agent 在实现任务 4 的相册导入最小闭环时发现
- Category: 代码模式
- Instructions:
  - 当前相册导入通过 `image_picker` 选择单张图片，并保存到应用文档目录下的 `ticket_images/` 子目录。
  - 导入文件名使用 `${ticketId}_original.<ext>`，确保图片文件与票据元数据通过 `ticket.id` 稳定关联。
  - 本阶段仅“相册导入”是真实可用能力；拍照导入和 PDF 导入仍保留为后续步骤提示，避免假实现混入已完成能力。

[Web 预览使用平台分离实现]
- Date: 2026-04-20
- Context: Agent 在修复 Flutter Web 预览编译失败问题时发现
- Category: 代码模式
- Instructions:
  - 数据库访问统一通过 `AppDatabaseService` 抽象；原生端继续使用 Drift，Web 端使用 `AppDatabaseWeb` 内存实现，仅承担界面预览所需能力。
  - 本地文件图片预览通过 `core/platform/local_image.dart` 条件导入封装，避免页面层直接依赖 `dart:io`。
  - Web 预览不提供真实相册导入，本地图片保存与预览能力仍以 Android 原生链路为准。

[继续开发需遵循既有规划并适时引导补充 PocketBase 信息]
- Date: 2026-04-20
- Context: 用户在确认 Web 预览可打开后补充长期执行要求
- Instructions:
  - 后续开发需要持续结合最初的功能规划和 `.monkeycode/specs/ticket-manager-app/` 下的开发方案推进。
  - 涉及后端能力时默认使用 PocketBase；当实现依赖具体 API、集合结构、鉴权或服务配置时，应适时提示并引导用户补充必要信息。

[本地 OCR 优先采用 PaddleOCR 路线]
- Date: 2026-04-20
- Context: 用户在进入任务 5 前确认本地 OCR 技术路线
- Instructions:
  - 本地 OCR 继续按既有方案优先接 PaddleOCR 适配层。
  - 后续如需模型、SDK、插件或仓库来源信息，应围绕 PaddleOCR 路线展开实现与补充。 

[Android 本地 OCR 采用通用轻量 PaddleOCR 方案]
- Date: 2026-04-20
- Context: 用户在确认继续接入 Android 原生 OCR 时补充实现偏好
- Instructions:
  - Android 本地 OCR 采用通用 PaddleOCR Android SDK 方案。
  - 优先选择实现简洁、包体较小的集成方式，同时兼顾可接受的识别精度。

[Android PaddleOCR 资源通过 Gradle 开关控制]
- Date: 2026-04-20
- Context: Agent 在继续推进任务 5 的 Android 原生 OCR 接入时发现
- Category: 构建方法
- Instructions:
  - `apps/mobile/android/gradle.properties` 新增 `paddleOcrDownloadAssets` 和 `paddleOcrAssetDir`，默认不开启模型下载，避免把大模型直接提交到仓库。
  - Android 构建入口预留了 `preparePaddleOcrAssets` 任务，启用后会把 PaddleOCR 轻量模型和字典下载到 `apps/mobile/android/app/src/main/assets/paddleocr/`。

[当前 Android Gradle 校验受远端依赖握手失败影响]
- Date: 2026-04-20
- Context: Agent 在验证 PaddleOCR Android 改动时发现
- Category: 构建方法
- Instructions:
  - `flutter analyze` 当前可通过。
  - `./gradlew :app:compileDebugKotlin` 在解析 `sqlite3_flutter_libs` 依赖的 Android Gradle Plugin `8.7.3` 时，访问 `https://dl.google.com/dl/android/maven2` 发生 TLS handshake failure，导致无法完成 Android 侧编译验证。

[Android PaddleOCR JNI 骨架已预留]
- Date: 2026-04-20
- Context: Agent 在继续推进任务 5 的 Android 原生 OCR 接入时发现
- Category: 代码结构
- Instructions:
  - `apps/mobile/android/app/src/main/cpp/` 已新增 `CMakeLists.txt` 和 `paddle_ocr_jni.cpp`，当前仅作为 JNI/CMake 连线骨架。
  - Kotlin 侧通过 `PaddleOcrNativeBridge` 调 JNI，运行开关由 `paddleOcrEnableNative` 控制，默认关闭。
  - 当前 native runner 仍是 stub，后续需要把 PaddleOCR Android Demo 的最小 C++ 推理链路移植进来，并接入 PaddleLite/OpenCV。

[Android 本地 OCR 改为 vendored Flutter 插件接入]
- Date: 2026-04-20
- Context: Agent 在重新审计 PaddleOCR Android 集成路线并完成最小接入时发现
- Category: 代码结构
- Instructions:
  - 当前 Android 本地 OCR 不再优先走 `ticket_manager_app/local_ocr` 自研 MethodChannel，而是通过 `apps/mobile/pubspec.yaml` 中的本地 path dependency 引入 `vendor/paddle_ocr_flutter`。
  - Flutter 侧 `local_ocr_service_native.dart` 直接调用 `PaddleOcrFlutter().init()` 与 `recognize()`，并把多段识别结果按换行合并为 `ocr_raw_text` 输入。
  - Web 端仍保留“不支持本地 OCR”的分离实现，避免把 Android 插件能力误暴露到 Web 预览链路。

[Vendored PaddleOCR 插件需保持当前工程兼容配置]
- Date: 2026-04-20
- Context: Agent 在验证 `vendor/paddle_ocr_flutter` 可接入当前 Flutter 3.24.5 / Dart 3.5.4 工程时发现
- Category: 构建方法
- Instructions:
  - `vendor/paddle_ocr_flutter/pubspec.yaml` 的 Dart SDK 约束需要保持为 `>=3.3.0 <4.0.0`，否则当前工程无法解析该本地依赖。
  - `vendor/paddle_ocr_flutter/android/build.gradle` 目前已下调到 Kotlin `1.8.22`、AGP `8.1.0`，并使用 `compileSdk = 35` 以兼容主工程。
  - 主工程 `apps/mobile/android/app/build.gradle` 当前也已提升到 `compileSdk = 35` 且 `minSdk = 24`，以满足 OCR 插件和现有 Android 依赖的最低要求。

[当前 Android 编译阻塞点已从仓库握手问题转为 pdfx 插件兼容性]
- Date: 2026-04-20
- Context: Agent 在完成 vendored PaddleOCR 接入后的 Android Kotlin 编译验证时发现
- Category: 构建方法
- Instructions:
  - `./gradlew :app:compileDebugKotlin` 现已能编译 `paddle_ocr_flutter` 子模块，说明 OCR 插件接入链路本身可用。
  - 当前 Android 构建失败点位于 `pdfx` 插件：`pdfx-2.9.2/android/src/main/kotlin/io/scer/pdfx/Messages.kt` 未适配当前 Flutter `TextureRegistry.SurfaceProducer.Callback` 接口。
  - 后续若要完成 Android 整体构建，需要单独处理 `pdfx` 版本升级、替换或本地补丁，而不是继续排查 OCR 插件本身。

[pdfx 已切换为本地 vendored 依赖并打 Android 回调兼容补丁]
- Date: 2026-04-20
- Context: Agent 在继续打通 Android 编译链路时发现
- Category: 构建方法
- Instructions:
  - `apps/mobile/pubspec.yaml` 中的 `pdfx` 现已改为本地 path dependency：`../../vendor/pdfx`，避免兼容修复只存在于全局 pub cache。
  - 当前用于 Flutter 3.24 / Android 构建的最小补丁位于 `vendor/pdfx/android/src/main/kotlin/io/scer/pdfx/Messages.kt`，将 `SurfaceProducer.Callback` 的 `onSurfaceAvailable/onSurfaceCleanup` 改为 `onSurfaceCreated/onSurfaceDestroyed`。
  - 若后续升级 `pdfx` 版本，应先确认该 Android 回调补丁是否仍然需要，再决定是否移除 vendored 依赖。

[当前工作空间可构建 APK 但没有可用 Android 模拟器镜像]
- Date: 2026-04-20
- Context: Agent 在继续做 Android 运行级验证时发现
- Category: 环境配置
- Instructions:
  - 当前环境下 `flutter build apk --debug` 可成功生成 `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk`。
  - 但 `flutter emulators` 返回没有可用 emulator sources，说明工作空间当前未安装 AVD 镜像，无法直接做本地模拟器运行验证。
  - 如需继续做 OCR 真机/模拟器运行验证，需要用户提供已连接设备，或先补充 Android AVD/system image 环境。

[当前 release APK 可构建但仍使用 debug 签名]
- Date: 2026-04-20
- Context: Agent 在任务 5 阶段审查后尝试产出可下载安装包时发现
- Category: 构建方法
- Instructions:
  - 当前可成功生成 `apps/mobile/build/app/outputs/flutter-apk/app-release.apk`，文件大小约 89.9MB。
  - 但 `apps/mobile/android/app/build.gradle` 的 `release` 构建类型仍配置 `signingConfig = signingConfigs.debug`，因此该包适合内部真机测试，不应视为正式发布包。

[用户要求新增问题与改动项应优先并入既定开发路径]
- Date: 2026-04-21
- Context: 用户在任务 5 阶段审查后补充多个 UI、流程和功能问题时说明执行方式
- Instructions:
  - 当用户补充新的修正项、体验问题或功能诉求时，应先对照既有功能方案和 tasklist 分配到对应阶段，而不是立即打断主线开发。
  - 可以把这类事项作为后续开发待办或阶段验收项处理，但需要明确告知哪些属于当前阶段应插入修正，哪些属于后续阶段功能。

[任务 5 收尾已完成详情页返回与 OCR 操作区前置]
- Date: 2026-04-21
- Context: Agent 在按既定路径完成任务 5 的两项收尾修正时发现
- Category: 代码模式
- Instructions:
  - 票据详情页当前在“保存草稿”成功后会直接返回上一页列表，而不是停留在详情页。
  - OCR 识别按钮当前已从“OCR 原始文本”区上移到票据图片预览下方，原始文本区只负责展示识别结果和状态消息。

[需要信息时主动引导用户补充服务地址与配置]
- Date: 2026-04-21
- Context: 用户在确认任务 5 收尾完成后补充后续协作方式
- Instructions:
  - 当后续开发需要 PocketBase API 地址、云端 OCR 地址、AI 接口地址、鉴权配置或其他外部服务信息时，应主动引导用户补充。
  - 在未依赖这些信息的阶段，继续按既定开发路径推进，不提前阻塞。

[仅在阶段完成或较大更新后构建安装包]
- Date: 2026-04-21
- Context: 用户在确认任务 5 收尾完成后补充构建节奏要求
- Instructions:
  - 后续不要频繁构建 APK 或安装包。
  - 仅在完成一个阶段、出现较大功能更新或重要 bug 修复、或用户明确要求时，再构建安装包供测试。

[任务 6 页面返回后需主动刷新列表状态]
- Date: 2026-04-21
- Context: Agent 在执行本地核心闭环检查与回收站恢复联调时发现
- Category: 代码模式
- Instructions:
  - 搜索页从票据详情页返回后，需要对当前 query 对应的 `ticketSearchProvider` 执行 invalidate，确保删除或编辑后的结果立即反映在列表中。
  - 回收站恢复票据后，需要同时 invalidate `recycleBinProvider` 和 `homePageDataProvider`，否则首页列表可能不会立刻显示已恢复票据。

[任务 7 默认由 Agent 规划 PocketBase 所需字段]
- Date: 2026-04-21
- Context: 用户在提供现有 PocketBase 服务接入方式后确认任务 7 的协作边界
- Instructions:
  - 后续进入认证与会员阶段时，由 Agent 根据既定方案自行规划并接入所需的 PocketBase 字段与客户端调用。
  - 若我对 PocketBase Dart SDK 的理解不足，用户可以再补充调用示例代码；否则默认由我先行实现。

[短信验证通过 PocketBase 集成阿里云服务]
- Date: 2026-04-21
- Context: 用户在继续推进任务 7 时补充短信验证服务选型
- Category: 依赖关系
- Instructions:
  - 短信验证码能力不直接由客户端调用第三方，而是由 PocketBase 自定义接口集成阿里云短信验证服务。
  - 后续实现 `POST /api/custom/sms/send` 与验证码校验链路时，应按阿里云短信验证服务的接口约定接入。
  - 如需阿里云相关密钥、Key 或签名配置，后续再由用户提供，不应在代码中硬编码。

[会员中心 Widget 测试优先直接测内容层]
- Date: 2026-04-21
- Context: Agent 在补齐会员中心订单状态查询 widget test 时发现
- Category: 测试方法
- Instructions:
  - `apps/mobile/lib/features/payments/presentation/membership_page.dart` 当前已将正文抽为 `MembershipPageContent`，适合直接用于 widget test。
  - 会员中心的“订单状态查询”卡片位于页面较下方，测试中需要先滚动到可见区域，再断言按钮、文案和输入框交互。
  - 这样可以避免外层 Riverpod 生命周期和首屏可见区域对页面测试造成干扰。

[默认连续执行已明确的后续步骤]
- Date: 2026-04-21
- Context: 用户要求继续补异常测试、推进下一阶段功能并整理阶段摘要时补充执行方式
- Instructions:
  - 当用户已经明确给出连续的后续步骤时，我应默认连续执行；没有特殊情况时，不需要再次询问是否继续。
  - 只有在遇到关键阻塞、信息缺失或高影响技术分叉时，再停下来说明并询问。

[任务 9 已切换为真实快照入库和本地同步队列]
- Date: 2026-04-21
- Context: Agent 在修复同步阶段代码审查问题并继续推进任务 9 时发现
- Category: 代码模式
- Instructions:
  - `POST /api/custom/sync/metadata/push` 不再允许 `metadata_push_stub` 式假成功，当前要求 PocketBase 侧存在 `sync_metadata_snapshots` 集合，并把票据、标签、合集元数据快照真实持久化。
  - 服务端当前会校验 `userId` 作用域；客户端若上传了不属于当前登录用户的元数据，会被跳过并记录 warning。
  - Flutter 端的 `SyncService` 当前会先把 `metadata_push` 任务入本地队列，再取 runnable task 执行；失败任务会写回 `failed` 状态和 `nextRetryAt`，用于后续离线重放与重试。
  - 本地数据库导出接口 `exportSyncTickets/Tags/Collections` 已按当前用户作用域过滤，并把游客遗留的 `null userId` 数据映射到当前登录用户后再上传。

[任务 9 文件同步改为 PocketBase 签名路由代理 S3]
- Date: 2026-04-21
- Context: Agent 在继续推进任务 9 的票据图片云同步时发现
- Category: 代码模式
- Instructions:
  - PocketBase 当前新增了 `POST /api/custom/storage/ticket-images/presign`、`POST /api/custom/storage/ticket-images/upload`、`GET /api/custom/storage/ticket-images/download` 三个文件同步路由，由 hooks 通过 `$filesystem.newS3()` 代理真实 S3 读写。
  - 服务端不直接向客户端暴露 S3 密钥，而是使用 `S3_PRESIGN_TOKEN_SECRET` 签发短时 JWT token，把上传和下载权限限制到单个 `userId + ticketId + objectKey`。
  - Flutter 端当前在元数据同步成功后，会继续扫描本地 `imageOriginalPath`，把票据原图作为 `ticket_image_upload` 任务入本地同步队列并立即尝试上传；失败任务同样会进入重试窗口。

[S3 信息缺失时主动引导补充且优先走服务端环境变量切换]
- Date: 2026-04-21
- Context: 用户在确认继续推进任务 9 时补充对象存储使用偏好
- Instructions:
  - 当后续联调或部署需要真实 S3 参数时，我应主动引导用户补充对象存储地址、bucket、region、access key、secret 等必要信息。
  - 对象存储提供商优先通过 PocketBase 后端环境变量切换，不要求客户端发版；当前用户计划先使用又拍云 S3，后续可能改为腾讯云或阿里云。
  - 若“仅后端换环境变量即可切换存储商”可以低成本实现，就优先保持这种实现；若代价过高，则先保证首版可用。

[任务 9 图片上传状态已持久化到本地票据表]
- Date: 2026-04-21
- Context: Agent 在收口任务 9 的票据图片上传去重与状态回写时发现
- Category: 代码模式
- Instructions:
  - `apps/mobile/lib/core/database/app_database.dart` 的 `tickets` 表当前已新增 `imageOriginalRemoteObjectKey`、`imageOriginalRemoteDownloadUrl`、`imageOriginalUploadedAt` 三个字段，`schemaVersion` 已提升到 `3`。
  - `SyncService` 当前会根据 `imageOriginalUploadedAt` 跳过已成功上传的原图，并结合本地 `ticket_image_upload` 队列按 `ticketId + filePath` 去重，避免重复排队与重复上传。

[任务 9 图片上传成功后立即补推元数据快照]
- Date: 2026-04-21
- Context: Agent 在继续收口任务 9 的远端图片状态同步时发现
- Category: 代码模式
- Instructions:
  - `apps/mobile/lib/features/sync/application/sync_service.dart` 当前会先推一次 metadata snapshot，再上传票据图片；如果本轮有图片上传成功，会立即再补推一次最新 metadata snapshot，把 `imageOriginalRemoteObjectKey`、`imageOriginalRemoteDownloadUrl`、`imageOriginalUploadedAt` 一并写入服务端快照。
  - 这样可以避免远端图片状态必须等待下一次手动同步才进入 PocketBase 的 `sync_metadata_snapshots`。

[任务 9 已新增应用切后台自动同步骨架]
- Date: 2026-04-21
- Context: Agent 在继续推进任务 9 的退出应用同步入口时发现
- Category: 代码模式
- Instructions:
  - `apps/mobile/lib/app/app.dart` 当前通过 `WidgetsBindingObserver` 监听 `paused` 和 `detached` 生命周期，在非游客且当前未同步时自动触发一次云同步。
  - 自动同步目前带有 30 秒冷却时间，避免切后台或生命周期抖动导致重复触发。

[同步首发方案收敛为备份优先]
- Date: 2026-04-21
- Context: 用户要求再次核查同步逻辑并明确首发阶段执行偏好
- Instructions:
  - 首发阶段的云端能力应优先收敛为简洁、便捷、可靠的“云端备份 + 云端恢复”，而不是复杂的多端实时同步。
  - 方案应尽量减少技术栈、资源消耗和性能损耗，并优先避免云端与本地的冲突。
  - 触发方式可以保留手动触发、应用启动时触发和应用关闭时尽力触发，但不应把首发目标定义为强一致多端同步。

[隐私票据云端备份需要单独同意开关]
- Date: 2026-04-21
- Context: 用户为任务 9 后续实现补充隐私约束
- Instructions:
  - 隐私票据必须提供单独的云端同步或云端备份授权开关，默认不上传。
  - 只有在用户明确同意后，隐私票据才允许加密后上云。
  - 这个约束需要纳入开发计划，并在后续隐私能力阶段实现。

[同步方案建议仅作为输入由我综合决策]
- Date: 2026-04-21
- Context: 用户补充说明同步与云端备份相关意见的决策权边界
- Instructions:
  - 关于同步或云端备份的具体方案，用户前述意见属于重要输入和建议，但不构成强制约束；我需要结合方案优缺点、实现复杂度、逻辑顺畅度、用户体验、应用场景和当前技术栈综合做决定。
  - 仍然需要坚持本地优先、隐私优先作为约束性开发思路。

[自动云端同步现已增加本地脏数据判断]
- Date: 2026-04-21
- Context: Agent 在重新审视任务 9 的自动触发策略并收敛资源消耗时发现
- Category: 代码模式
- Instructions:
  - `SyncService.shouldPushMetadataSnapshot()` 当前会先检查会员能力、用户标识和 `AppDatabaseService.hasPendingCloudSyncChanges()`，只有存在未上云变更时才允许自动触发云端动作。
  - `syncLifecycleTriggerProvider` 现在默认走 `pushMetadataSnapshotIfNeeded()`，因此应用启动、前台定时和切后台的自动同步都会跳过无变更场景，减少重复快照和无意义上传。

[云端同步优先采用增量方式]
- Date: 2026-04-21
- Context: 用户强调云端同步是重点能力并补充资源与体验约束
- Instructions:
  - 云端同步或云端备份是本项目的重点能力，后续实现要优先把逻辑和技术栈收敛稳定，避免频繁返工。
  - 在同步资源损耗和用户体验之间，应优先采用增量方式，而不是默认全量方式。

[任务 9 元数据上传已切到增量优先]
- Date: 2026-04-21
- Context: Agent 在继续收敛任务 9 的云端同步链路时发现
- Category: 代码模式
- Instructions:
  - `SyncService` 当前会基于最近一次成功的 `metadata_push` 时间，优先导出增量票据、标签和合集；只有首次上云或缺少基线时才走全量上传。
  - `SyncApiClient.pushMetadataSnapshot()` 与 PocketBase `/api/custom/sync/metadata/push` 当前已支持 `syncMode` 和 `baseSyncedAt`，服务端会把该信息一并持久化到 `sync_metadata_snapshots`。
  - 图片上传成功后的补推元数据，当前会沿用本轮第一次成功上云时间作为基线，从而把第二次补推收敛为真正的增量上报。

[云端能力文案避免区分元数据和图片文件]
- Date: 2026-04-21
- Context: 用户补充云端能力的交互与文案体验要求
- Instructions:
  - 在用户体验上，不要过度区分票据图片文件上云和票据元数据上云，应统一为单一的云端能力心智。
  - “上云”这个词也应避免继续直接作为主要用户文案，后续统一改为更自然的表达。

[个人中心已接入云端保存状态与恢复入口骨架]
- Date: 2026-04-22
- Context: Agent 在继续收口任务 9 的云端保存体验时发现
- Category: 代码模式
- Instructions:
  - `apps/mobile/lib/features/profile/presentation/profile_page.dart` 当前已展示“待保存变更”“最近成功保存时间”和“从云端恢复”入口，作为云端保存状态的统一入口。
  - `apps/mobile/lib/features/sync/presentation/cloud_restore_page.dart` 当前已接入“当前账号”“最近成功保存时间”“本地待保存变更”展示，以及“覆盖恢复/合并恢复”两种模式说明，但仍不包含真实恢复逻辑。
  - 个人中心信息卡片中的值文本已改为支持右对齐换行，避免长状态文案或最近保存摘要在窄屏下溢出。

[继续推进时需持续校准云端保存逻辑]
- Date: 2026-04-22
- Context: 用户在要求继续推进恢复页与云端保存能力时补充执行约束
- Instructions:
  - 后续实现仍需持续遵循整体功能方案、技术设计和任务清单，不脱离既定开发路径。
  - 云端保存能力需要持续关注逻辑是否符合“本地优先、尽量增量、尽量减少用户感知”的原则。
  - 增量策略需要同时覆盖上传与下载恢复视角，尤其要继续关注票据图片文件的处理方式，不要只关注元数据。

[最近一次云端保存摘要已持久化到 metadata_push 任务载荷]
- Date: 2026-04-22
- Context: Agent 在继续完善恢复页数据来源时发现
- Category: 代码模式
- Instructions:
  - `SyncService` 当前会在 `metadata_push` 任务成功后，把最近一次云端保存摘要写回任务 `payload`，其中包含同步方式、票据/标签/合集计数、图片上传结果、提醒数量和结果文案。
  - `latestSuccessfulCloudSaveSummary()` 当前优先从最近成功的 `metadata_push` 任务载荷读取摘要，因此恢复页不依赖临时页面状态，也不会丢失票据图片上传结果。
  - 这一实现保持了用户侧“单一云端保存能力”的心智，把元数据结果和图片上传结果统一到同一份最近保存摘要中展示。

[任务 9 云保存状态必须按当前 userId 作用域计算]
- Date: 2026-04-24
- Context: Agent 在修复个人中心“保存进度 / 最近保存”被多账号遗留同步任务污染的问题时发现
- Category: 代码模式
- Instructions:
  - `SyncService.latestSuccessfulMetadataSyncAt()`、`latestSuccessfulCloudSaveSummary()`、`pendingTicketImageUploadCount()`、`hasPendingCloudSyncChanges()` 都必须基于当前 `userId` 过滤 `metadata_push` 和 `ticket_image_upload` 任务，不能跨账号复用本地同步任务状态。
  - `hasPendingCloudSyncChanges()` 计算本地待同步内容时，应优先使用成功摘要中的 `summary.syncedAt` 作为基准时间，再回退到任务 `updatedAt`。
  - 个人中心“最近保存”应读取持久化的 `latestCloudSaveSummaryProvider`，不要继续依赖瞬时内存态 `syncControllerProvider.valueOrNull`，否则自动同步或无变化保存会把摘要覆盖成 `0/0`。
  - 手动“保存到云端”成功后，应立即调用 `refreshMembership()` 刷新最新会员记录，让 `cloudSpaceLabel` 至少能同步服务端最新的配额或已用量字段。

[恢复页当前先强调恢复前风险而不执行真实恢复]
- Date: 2026-04-22
- Context: Agent 在继续推进恢复页骨架时发现
- Category: 代码模式
- Instructions:
  - `cloud_restore_page.dart` 当前会优先展示“恢复前请先确认”卡片，并根据本地是否仍有待保存变更给出不同强度的提示。
  - 当本地仍有待保存内容时，页面文案会明确建议用户先回个人中心执行“保存到云端”，避免后续恢复覆盖掉本地未上云内容。
  - 页面也会根据最近一次云端保存摘要里是否包含图片上传结果，提示后续恢复时需要同时关注票据图片文件和元数据的一致性。

[个人中心手动云保存成功后需要显式刷新派生 provider]
- Date: 2026-04-29
- Context: Agent 在补“云空间 / 最近保存 / 保存进度”联动测试时发现
- Category: 代码模式
- Instructions:
  - `profile_page.dart` 中手动“保存到云端”成功且 `refreshMembership()` 完成后，应显式 `invalidate` `cloudSavePendingProvider`、`latestCloudSaveAtProvider`、`latestCloudSaveSummaryProvider`、`cloudRestorePreparationProvider`、`cloudSaveRetryHintProvider`、`cloudSaveProgressHintProvider`。
  - 这样可以确保个人中心里的云空间、最近保存摘要、保存进度和恢复前检查在同一次成功同步后统一重读，避免局部状态刷新而派生文案残留旧值。

[恢复页摘要展示依赖 cloudRestorePreparationProvider 重算]
- Date: 2026-04-29
- Context: Agent 在补恢复页与最近保存摘要联动测试时发现
- Category: 代码模式
- Instructions:
  - 恢复页“最近一次云端保存”卡片来自 `cloudRestorePreparationProvider`，不是直接读取 `syncControllerProvider`。
  - 当云端保存状态已变化但恢复页仍显示旧摘要时，应优先检查该 provider 是否被触发重算（例如路由重建或显式 `invalidate`）。

[恢复页已补模式选择骨架与影响范围说明]
- Date: 2026-04-22
- Context: Agent 在继续完善恢复入口的用户决策信息时发现
- Category: 代码模式
- Instructions:
  - `cloud_restore_page.dart` 当前已将“恢复模式预览”升级为“恢复模式选择骨架”，用更接近真实恢复的卡片形态展示“覆盖恢复”和“合并恢复”。
  - 页面当前还会展示“预期影响范围”，单独说明本地票据元数据、票据图片文件和云端侧数据各自会受到什么影响。
  - 这样可以在不执行真实恢复的前提下，先把用户对恢复模式差异、图片与元数据一致性、以及恢复影响范围的理解收敛清楚。

[恢复页应保持轻量提醒而非展开复杂说明]
- Date: 2026-04-22
- Context: 用户要求重新审查同步与恢复复杂度后补充的执行偏好
- Instructions:
  - 恢复说明页如果保留，应只保留基础提醒，不需要把所有影响项或复杂恢复逻辑全部提前铺开。
  - 在同步与恢复功能上，应优先保持主链路清晰，避免为了未来可能的恢复场景过度设计当前页面。

[图片失败重试应通过轻量状态提示暴露给用户]
- Date: 2026-04-22
- Context: Agent 在继续审查同步主链路与重试体验时发现
- Category: 代码模式
- Instructions:
  - 同步主链路可以保留图片单独上传和失败重试机制，但用户侧不需要看到复杂任务细节。
  - 更合适的做法是在个人中心用轻量文案提示“还有多少张票据图片待补传，系统会自动重试”，并在手动保存成功提示里带上图片成功/失败情况。

[个人中心的云端保存状态应尽量合并为单条自然文案]
- Date: 2026-04-22
- Context: Agent 在继续收口云端保存状态展示时发现
- Category: 代码模式
- Instructions:
  - 个人中心里“待保存变更”和“重试提醒”这类相近状态应尽量合并成一条更自然的“保存进度”文案，避免用户看到多个语义重叠的状态项。
  - 优先让用户直接理解当前是不是最新状态、是否仍有图片待补传，而不是暴露底层任务视角。

[缺少 S3 或 OCR/AI 接口信息时要及时引导用户补充]
- Date: 2026-04-22
- Context: 用户在继续推进核心功能时补充协作要求
- Instructions:
  - 如果后续实现需要用户补充 S3 存储、OCR API、AI API 或其他外部服务信息，应及时明确提示并引导用户提供。

[本轮核心任务完成后要做审查与复盘]
- Date: 2026-04-22
- Context: 用户在继续推进核心功能时补充交付要求
- Instructions:
  - 本轮任务完成后，需要额外执行一次审查和复盘，再向用户汇报结果。

[开发时优先推进核心功能]
- Date: 2026-04-22
- Context: 用户要求继续开发时补充优先级要求
- Instructions:
  - 开发过程中优先推进核心功能，不要优先投入在边缘文案或次要交互打磨上。

[OCR 与 AI 提供商优先通过后端环境变量切换]
- Date: 2026-04-22
- Context: 用户在继续推进任务 10 时补充外部服务接入偏好
- Instructions:
  - OCR 与 AI 的真实第三方提供商应优先通过 PocketBase 后端环境变量切换，不要求 Flutter 客户端跟随发版。
  - 若仅通过后端环境变量切换 provider 可以低成本实现，应优先保持这种实现；若代价过高，则先保证首版真实链路可用。

[任务 10 的 PocketBase OCR / AI 代理已改为 provider 驱动]
- Date: 2026-04-22
- Context: Agent 在继续推进任务 10 的真实第三方接入时发现
- Category: 代码模式
- Instructions:
  - `apps/pocketbase/pb_hooks/custom_ocr.js` 当前支持 `OCR_PROVIDER=xfyun|custom_http`；当使用 `xfyun` 时由服务端直接完成讯飞 OCR 签名、请求与结果解码。
  - `apps/pocketbase/pb_hooks/custom_ai.js` 当前支持 `AI_PROVIDER=xfyun_openai|openai_compatible|custom_http`；当使用 OpenAI 兼容 provider 时由服务端统一构造摘要 prompt 并解析 `choices[0].message.content`。
  - `.env.example`、`apps/pocketbase/README.md` 与 `apps/pocketbase/pb_hooks/README.md` 已补充 OCR / AI provider 切换所需环境变量模板和部署说明。

[任务 10 已新增独立 OCR / AI 联调文档]
- Date: 2026-04-22
- Context: Agent 在继续推进任务 10 的真实联调准备时发现
- Category: 构建方法
- Instructions:
  - `apps/pocketbase/OCR_AI_PROVIDER_SETUP.md` 当前整理了 OCR / AI provider 的环境变量、启动顺序、HTTP 联调示例、Flutter 回归检查项和常见失败定位方式。
  - 当后续开始真实第三方联调时，优先按该文档先验证 `/api/custom/ocr`，再验证 `/api/custom/ai/summarize`，最后再回到 Flutter 页面做端到端联调。

[任务 10 讯飞 OCR 已在真实环境联调通过]
- Date: 2026-04-22
- Context: Agent 在协助用户完成 PocketBase OCR provider 联调时发现
- Category: 构建方法
- Instructions:
  - 讯飞通用文字识别 WebAPI 当前要求把 `authorization`、`host`、`date` 作为 URL 查询参数拼到请求地址上，而不是放在请求头中。
  - PocketBase OCR hooks 当前需要区分 `XFYUN_OCR_API_NAME=sf8e6aca1` 和 `XFYUN_OCR_CATEGORY=ch_en_public_cloud`；前者用于路由名和 payload key，后者用于业务类别。
  - 当通过 `curl --data-binary @payload.json` 调用 `/api/custom/ocr` 且返回 `{"success":true,"provider":"xfyun"}` 时，说明服务端真实 OCR 链路已经打通；若报 `base64 decode error`，优先检查 `payload.json` 中的 `imageBase64` 是否为真实且无前缀的 Base64 字符串。

[任务 10 AI 已通过 openai_compatible provider 联调通过]
- Date: 2026-04-22
- Context: Agent 在协助用户完成 PocketBase AI provider 联调时发现
- Category: 构建方法
- Instructions:
  - 当 AI 服务商是 One API、New API 或其他 OpenAI 兼容聚合网关时，优先配置 `AI_PROVIDER=openai_compatible`，并把 `AI_OPENAI_URL` 设置为完整接口地址，例如 `/v1/chat/completions`。
  - 如果 AI 调用返回 `<!doctype html>` 或 `One API` 页面内容，说明当前 URL 指向的是管理页面或网页入口，而不是实际 JSON API。
  - 当 `/api/custom/ai/summarize` 返回 `{"success":true,"provider":"openai_compatible"}` 且包含摘要文本时，说明 AI provider 切换能力和服务端代理链路已经在真实环境联调通过。

[云端恢复当前依赖远端 metadata 聚合与本地图片缓存]
- Date: 2026-04-23
- Context: Agent 在继续收口任务 9 的云端恢复核心链路时发现
- Category: 代码模式
- Instructions:
  - `SyncService.collectRestoreImageCandidates()` 与 `buildRestoreInputSnapshot()` 当前都必须基于 `SyncApiClient.fetchLatestMetadataSnapshot()` 返回的远端聚合快照，而不能再依赖本地 `exportSyncTickets()` 结果。
  - PocketBase `custom_sync.js` 当前通过 `pullLatestMetadataSnapshot()` 从最近一次 `full` 快照开始回放后续 `incremental` 记录，聚合出完整的 tickets、tags 和 collections 供恢复链路使用。
  - `restoreMissingTicketsFromSnapshot()` 当前恢复策略是“仅插入本地不存在的票据”，并优先把已下载到恢复缓存目录的图片路径写回 `imageOriginalPath`。

[PocketBase hooks 当前用 node:test 做轻量回归验证]
- Date: 2026-04-23
- Context: Agent 在继续验证任务 9 的服务端 metadata 聚合逻辑时发现
- Category: 测试方法
- Instructions:
  - `apps/pocketbase/pb_hooks/custom_sync.test.js` 当前使用 Node 内置 `node:test` 直接覆盖 `pullLatestMetadataSnapshot()` 的空快照、`full + incremental` 回放、仅增量回放和坏 payload 报错场景。
  - 当后续继续修改 `apps/pocketbase/pb_hooks/custom_sync.js` 时，应优先运行 `node --test custom_sync.test.js` 做服务端聚合回归。

[恢复页当前已接入最小可用恢复动作]
- Date: 2026-04-23
- Context: Agent 在继续推进任务 9 的恢复入口时发现
- Category: 代码模式
- Instructions:
  - `cloud_restore_page.dart` 当前已把底部主按钮接到 `restoreMissingTicketsFromSnapshot()`，按钮文案为“恢复缺失票据”。
  - 当前页面执行的是最小恢复策略：只补回本地缺失的云端票据，不覆盖本地已有票据，也还没有接入“覆盖恢复/合并恢复”完整模式切换。

[需要 S3 配置时要立即向用户索取]
- Date: 2026-04-23
- Context: 用户要求继续推进任务 9 本地联调时再次强调协作方式
- Instructions:
  - 当下一步联调需要真实 S3 存储配置时，我应立即明确告知并引导用户补充相关环境变量，而不是等到多轮失败后再提。

[PocketBase custom_s3.js 不要再嵌套 require custom_sync.js]
- Date: 2026-04-23
- Context: Agent 在排查 `/api/custom/storage/ticket-images/presign` 返回 `Invalid module` 时发现
- Category: 代码模式
- Instructions:
  - `custom_s3.js` 当前不能依赖 `require(`${__hooks}/custom_sync.js`)` 做嵌套模块引用；在真实 PocketBase JSVM 运行环境下，这种写法会导致 `Invalid module`。
  - `custom_s3.js` 当前已内联 `ensureAuthenticatedUser()`、`parseDate()`、`isSuperAdminRecord()` 和 `hasMemberSyncAccess()`，后续若改鉴权逻辑，需要同步维护这部分实现。
  - `apps/pocketbase/pb_hooks/custom_s3.test.js` 当前用于覆盖 presign 的会员鉴权与 URL 生成回归。

[任务 9 图片云存储已切换到 PocketBase 原生文件方案]
- Date: 2026-04-23
- Context: Agent 在继续收口任务 9 的图片上传下载链路时发现
- Category: 代码模式
- Instructions:
  - 票据图片云存储当前应优先采用 PocketBase 原生文件字段和 `ticket_images` 集合，Flutter 客户端直接走 `records` 和 `/api/files/...`，不再继续扩展 `custom_s3.js` 自定义 presign 路线。
  - `imageOriginalRemoteObjectKey` 现在可复用为 PocketBase 图片记录 id；`imageOriginalRemoteDownloadUrl` 应保存 `/api/files/ticket_images/{recordId}/{fileName}` 这类相对路径。
  - 如果后端需要对象存储，应优先通过 PocketBase 自身的 S3 存储配置承接，而不是在 hooks 里自行调用 `$filesystem.newS3()`。

[当前票据云同步模型仅支持每票一张原图]
- Date: 2026-04-23
- Context: Agent 在核对 `ticket_images` 集合字段与当前 Flutter 数据模型时发现
- Category: 代码结构
- Instructions:
  - 当前 Flutter 本地库和同步模型只保存一组 `imageOriginalPath / imageOriginalRemoteObjectKey / imageOriginalRemoteDownloadUrl`，因此现阶段每张票据的云端图片同步仅支持 1 张原图。
  - `ticket_images.originalImage` 目前应保持单文件配置，与当前实现一致。
  - 如果后续产品需要一票多图，需同时调整本地数据库、同步快照结构和 PocketBase `ticket_images` 记录设计，不能只把文件字段改成多文件模式。

[正式后端地址固定且本地联调改动需可同步]
- Date: 2026-04-23
- Context: 用户在确认 `ticket_images` 集合已建好后补充联调约束
- Instructions:
  - App 正式环境的 PocketBase 后端地址固定，开发与测试时可以临时使用本地 PocketBase，但完成联调后必须明确告知哪些本地开发改动需要同步回正式环境。
  - 后续涉及 `POCKETBASE_URL`、集合结构、hooks 或配置差异时，需要同时区分“本地开发环境改动”和“正式环境需要同步的改动清单”。

[metadata_push 任务执行必须按类型和用户归属筛选]
- Date: 2026-04-23
- Context: Agent 在排查“当前登录账号与待同步任务归属不一致”时发现
- Category: 代码模式
- Instructions:
  - `SyncService.pushMetadataSnapshot()` 不能直接取最早 runnable task；必须限定 `type = metadata_push`，并优先选择 payload 中 `userId` 与当前账号一致的任务。
  - 本地 `sync_tasks` 队列可能残留旧账号或旧类型任务，如果不按类型和用户归属筛选，会误报账号不一致。
  - `custom_sync.js` 依赖 PocketBase 中存在 `sync_metadata_snapshots` 集合；没有该集合时 metadata push 会固定返回 400，不属于客户端 bug。

[本轮修复完成前不频繁构建 APK]
- Date: 2026-04-24
- Context: 用户在反馈试用会员云同步、账号隔离和云空间状态仍异常后补充执行要求
- Instructions:
  - 这轮修复应先集中审查和修复更多问题，不要每完成一个小改动就立即构建新的 APK。
  - 在问题成批收口、验证通过后，再统一构建新的 APK 交付测试。
