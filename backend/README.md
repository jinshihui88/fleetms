# FleetMS 后端（fleetms-backend）

车队维护与管理系统后端服务：面向「车辆档案与资质管理」场景，提供多组织（多租户）隔离下的车辆、维保、检查、故障、库存、油耗、费用、报表与账号权限接口。前端为 Vue 3（`../frontend`），后端统一以 `/api/v1` 提供 JSON:API 风格接口，并以少量 REST 接口提供仪表盘、报表导出、附件上传与健康检查。

## 1、技术栈及版本

| 类别 | 选型 | 版本 |
|---|---|---|
| 运行时 | Java | 21 |
| 框架 | Spring Boot（Web / Security / Validation / Cache） | 3.4.5 |
| 持久层 | MyBatis-Plus（BaseMapper / LambdaQueryWrapper / XML Mapper / Provider） | 3.5.12（MyBatis 3.5.19） |
| 数据库 | MySQL | 8.0（`mysql-connector-j` 9.1.0） |
| 数据库迁移 | Flyway（`flyway-core` + `flyway-mysql`） | 由 Spring Boot 3.4.5 管理 |
| 缓存 | Spring Data Redis（Lettuce） | — |
| 安全 | Spring Security + BCrypt(12) + JJWT | jjwt 0.12.6 |
| 接口文档 | springdoc-openapi（WebMVC UI） | 2.8.6 |
| 工具 | Lombok、Maven、Docker 多阶段构建 | — |
| 测试 | JUnit 5 + Mockito + spring-security-test | — |

## 2、快速开始

### 2.1 环境要求

- JDK 21、Maven 3.9+
- MySQL 8.0（数据库 `fleetms`，字符集 `utf8mb4`）
- Redis 6.x/7.x（缓存、权限、API Key、功能开关、每日去重）
- 可选：Node.js 18+（启动前端 `../frontend`）

### 2.2 本地启动

```bash
# 1) 创建数据库（Flyway 启动时自动执行 V1~V4 迁移）
mysql -uroot -p -e "CREATE DATABASE IF NOT EXISTS fleetms CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"

# 2) 启动后端（默认 8080，连接 localhost:3306/fleetms，root/123456，Redis localhost:6379）
cd backend
mvn spring-boot:run
# 或打包运行
mvn -DskipTests package
java -jar target/fleetms-backend-0.2.0.jar

# 3) 启动前端
cd ../frontend
npm install && npm run dev
```

### 2.3 Docker Compose

项目根目录 `docker-compose.yml` 编排了 `mysql`、`redis`、`backend`、`frontend` 四个服务：

```bash
docker compose up --build
```

- 后端：http://localhost:8080
- 前端：http://localhost:5173
- 后端镜像为两阶段构建（`maven:3.9-eclipse-temurin-21` 构建 → `eclipse-temurin:21-jre` 运行），入口 `java -jar /app/app.jar`，上传目录挂载到 `/app/storage`。

### 2.4 演示账号与验证

- 演示账号：`manager@kabwehaulage.example` / `password1234`
- 演示组织：`kabwe-haulage`（另有 3 个演示成员：调度、维修、库管）
- 健康检查：`GET http://localhost:8080/health`
- 接口文档：`GET /api/v1/open_api`、`GET /api/v1/docs`

```bash
# 登录示例
curl -X POST http://localhost:8080/api/v1/sign-in \
  -H "Content-Type: application/json" \
  -d '{"email":"manager@kabwehaulage.example","password":"password1234"}'

# 携带 JWT 与组织标识访问业务接口
curl http://localhost:8080/api/v1/members \
  -H "Authorization: Bearer <token>" -H "x-organization: kabwe-haulage"
```

## 3、工程结构

```text
backend/
├── Dockerfile                         两阶段构建镜像
├── pom.xml                            Maven 依赖与构建配置
├── db_backup/                         本机迁移前 MySQL 备份（非运行依赖）
└── src/
    ├── main/
    │   ├── java/com/fleetms/
    │   │   ├── FleetmsApplication.java   启动类（开启定时任务）
    │   │   ├── accounts/                 认证、组织、成员、角色/权限实体与 Mapper
    │   │   │   ├── AuthController.java   sign-in / register / 重置密码 / me / 建组织
    │   │   │   ├── AuthService.java      登录与注册、组织列表与权限集合计算
    │   │   │   ├── MembersController.java 成员列表/详情/新增/停用/恢复/移除
    │   │   │   ├── entity/ mapper/       User、Organization、Role、Permission、Token 等
    │   │   ├── config/                   SecurityConfig、RedisConfig、MybatisPlusConfig、
    │   │   │                             TenantFilter、FeatureFlags
    │   │   ├── common/                   TenantContext、JsonApi、ApiResponse、
    │   │   │                             ApiException、GlobalExceptionHandler
    │   │   ├── security/                 JwtService、JwtAuthFilter、SecurityUser
    │   │   ├── jsonapi/                  JSON:API 动态资源层
    │   │   │   ├── JsonApiController.java      /api/v1 通用 CRUD 与自定义动作
    │   │   │   ├── DynamicRecordService.java   多租户动态查询/写入引擎
    │   │   │   ├── ResourceRegistry.java       resources.json + INFORMATION_SCHEMA 列元数据
    │   │   │   ├── ResourceDefinition.java     资源定义记录
    │   │   │   ├── ResourceHook.java           写入钩子接口
    │   │   │   └── mapper/                  DynamicRecordMapper、DynamicSqlProvider、
    │   │   │                                SchemaMapper、ActionMapper
    │   │   ├── maintenance/              WorkOrderHook + WorkOrderMapper(XML)
    │   │   ├── vehicle_issues/           IssueHook + IssueMapper(XML)
    │   │   ├── inspections/              InspectionHook + InspectionMapper(XML)
    │   │   ├── fuel_management/          FuelEntryHook + FuelEntryMapper(XML)
    │   │   ├── dashboard/                DashboardController / Service（Redis 60s 缓存）
    │   │   ├── reports/                  ReportController / Service（报表与 CSV 导入导出）
    │   │   ├── notifications/            NotificationService + NotificationMapper(XML)
    │   │   ├── jobs/                     ReminderScheduler（每日 06:00 扫描）+ SchedulerMapper
    │   │   ├── storage/                  StorageService、UploadController（本地磁盘）
    │   │   └── health/                   HealthController（/health）
    │   └── resources/
    │       ├── application.yml           数据源、Redis、JWT、存储、调度、MyBatis-Plus 配置
    │       ├── resources.json            30 个 JSON:API 资源定义（表、路径、关系、搜索）
    │       ├── mapper/*.xml              8 个 MyBatis XML（仪表盘、报表、各钩子、通知、调度）
    │       └── db/migration/             Flyway 脚本 V1~V4
    └── test/java/com/fleetms/
        ├── jsonapi/DynamicRecordServiceTest.java  租户过滤、参数化、字段白名单单测
        └── security/JwtServiceTest.java           JWT 生成与解析单测
```

## 4、核心架构

### 4.1 请求链路与多租户

1. `TenantFilter` 读取 `x-organization`（支持组织 `public_id` 或 `id`），校验组织存在且 `status = active`，把 `orgId` / `orgPublicId` 写入 `TenantContext`（ThreadLocal）。
2. `JwtAuthFilter` 校验 `Authorization: Bearer <token>`：先按 JWT 解析用户，失败则回退为 API Key（`api_keys` 中存 SHA-256 哈希，Redis 缓存 `apikey:<hash>`），命中后查询用户在该组织的角色权限集合（Redis 缓存 `perms:<orgId>:<userId>`），写入 `TenantContext` 与 `SecurityContext`。
3. `SecurityConfig` 无状态会话，除 `/health`、`/actuator/**`、登录/注册/重置密码、报表与模板 CSV 外均要求认证；缺少组织或组织停用返回 403，未认证返回 401。
4. `GlobalExceptionHandler` 统一输出 JSON:API 错误体 `{"errors":[{"status","code","detail"}]}`，未知路径 404、方法不支持 405、数据冲突 409、兜底 500 不泄露堆栈与 SQL。
5. 请求结束后过滤器 `finally` 清理 `TenantContext` 与 `SecurityContext`，避免线程复用串租户。

租户隔离方式：MySQL 单库，所有业务表带 `organization_id`。`DynamicRecordService` 对 `orgScoped` 资源在查询、更新、删除、恢复时强制执行 `organization_id = ?`，创建时自动写入当前组织 ID。

### 4.2 认证与权限

- 密码使用 BCrypt（强度 12）散列；JWT 使用 HMAC-SHA 签名，默认有效期 86400 秒，claim 中包含用户 ID（subject）与首个组织 `public_id`。
- 登录与 `/api/v1/me` 返回用户所属组织列表，每个组织包含 `{id, public_id, name, owner, permissions}`；`permissions` 由 `user_roles → role_permissions → permissions` 聚合得到。
- 当前后端仅强制「已认证 + 组织隔离」，权限编码已计算并下发前端用于展示与菜单控制，但各业务接口未做方法级 `@PreAuthorize` 校验（见第 9 节）。

### 4.3 JSON:API 动态资源层

- `resources.json` 定义 30 个资源类型：`type`、表名、路径、是否按组织隔离、是否软删除（`archived_at`）、默认排序、可搜索字段、关系外键映射。
- `ResourceRegistry` 启动时加载定义，并通过 `INFORMATION_SCHEMA.COLUMNS` 获取每张表真实列集合，用作字段白名单。
- `DynamicRecordService` 支持：
  - 列表：`filter[字段]=值`（支持逗号多值与 `*` 模糊）、`q` 关键词（在定义的可搜索列上 OR LIKE）、`sort=-字段`、`page[number]` / `page[size]`（上限 100）/ `page[offset]`、`include=关系`（返回 `included`）。
  - 详情、创建、局部更新、删除（`softDelete` 资源写 `archived_at`）、恢复（清空 `archived_at`）。
  - 所有表名与列名在进入 SQL 前经白名单校验，所有值通过 `#{params.pN}` 绑定；未知字段返回 400，未知资源类型返回 404。
- `DynamicRecordMapper` + `DynamicSqlProvider` 负责参数化拼接 `SELECT/INSERT/UPDATE/DELETE`；`ActionMapper` 承载自定义动作中的定向 SQL（库存调整、角色权限查询、恢复）。

### 4.4 业务钩子（`ResourceHook`）

`DynamicRecordService` 在创建/更新/删除前后调用对应类型的钩子，实现跨表业务联动：

| 钩子 | 资源类型 | 行为 |
|---|---|---|
| `WorkOrderHook` | `work-order` | 自动生成工单编号、默认「待处理」与派单时间；状态变为「已完成」时回填 `completed_at`，用最大里程/工时抬升车辆当前里程与工时，并按工单服务任务扣减备件库存 |
| `IssueHook` | `issue` | 自动生成故障编号、默认「待处理」与上报时间；状态变为「已解决」/「已关闭」时回填 `resolved_at` / `closed_at` |
| `InspectionHook` | `inspection` | 默认「已提交」与提交时间；填写检查结果后，将对应的待办检查任务标记完成 |
| `FuelEntryHook` | `fuel-entry` | 新建/更新加油记录时，用里程表读数抬升车辆里程（只升不降） |

### 4.5 仪表盘与报表

- `GET /api/v1/dashboard`：汇总车辆总数/在用/维保中、待处理故障与工单、30 天内到期提醒、30 天内到期续期、低库存备件、近 30 天油费与其他费用，并附带近 6 个月故障趋势、故障优先级分布、车队状态分布、到期提醒/续期列表、近期故障、低库存列表；整体结果按组织在 Redis 缓存 60 秒。`GET /api/v1/dashboard/charts` 仅返回图表数据。
- 报表：`maintenance`（维修工单）、`cost-of-ownership`（车辆购置与油费/其他费用）、`fuel`（加油明细）、`roster`（车辆分配与司机）。
  - JSON：`GET /api/v1/reports/{kind}`
  - CSV：`GET /o/{orgId}/reports/{kind}.csv`（UTF-8 编码、`text/csv`、`Content-Disposition: attachment`）
  - 车辆导入模板：`GET /o/{orgId}/vehicles/import-template.csv`
  - 批量导入：`POST /api/v1/vehicles/import`（`multipart/form-data`，字段 `file`，逐行校验，空名称行记入 `errors`）

### 4.6 定时任务、通知与附件

- `ReminderScheduler`：每日 06:00 扫描所有启用组织，统计 14 天内到期的保养提醒与 30 天内到期的证件续期，向组织内启用状态成员写入通知；通过 Redis `fleetms:digest:<orgId>:<date>` 去重；可用 `fleetms.scheduler.enabled=false` 关闭。
- `NotificationService`：统一的站内通知写入（`due_digest` / `renewal_digest` 等类型）；`unreadCount` 查询方法已实现，暂未暴露 HTTP 接口。
- `StorageService` + `UploadController`：上传文件保存到 `fleetms.storage.dir`（默认 `./storage`），存储键为 `<orgId>/<uuid>_<安全文件名>`，删除时校验键归属当前组织。
- `FeatureFlags`：基于 Redis `fleetms:flag:<name>` 的开关读写（`platform_admin`、`billing`、`public_api`、`user_registration`、`maintenance_mode`），默认关闭；目前作为预留能力，业务接口尚未接入。

## 5、功能与接口清单（对应前端页面）

### 5.1 页面功能映射

| 前端页面 / 功能 | 后端支撑 |
|---|---|
| `/o/:orgId` 仪表盘 | `GET /api/v1/dashboard`（KPI 卡片、故障趋势/优先级/车队状态图表、到期列表、低库存、新手引导计数） |
| `/o/:orgId/calendar` 日历 | `GET /api/v1/vehicle-renewals`、`service-reminders`、`inspection-assignments` |
| `/o/:orgId/reports` 报表 | `GET /api/v1/reports/{kind}`、CSV 下载 `/o/:orgId/reports/{kind}.csv` |
| `/o/:orgId/vehicles/import` 批量导入 | `vehicles/import-template.csv` 下载、`POST /api/v1/vehicles/import` |
| 车辆 / 用车分配 / 证件续期 / 车辆分组 | `vehicles`、`vehicle-groups`、`assignments`、`renewals`、`renewal-types` 资源 CRUD |
| 维修工单 / 保养项目 / 分组 / 提醒 / 供应商 | `work-orders`、`service-tasks`、`service-groups`、`service-reminders`、`vendors`；工单开始/完成/重开动作；工单完成后自动同步里程、工时与备件库存 |
| 检查表单 / 表单构建器 / 检查记录 / 检查计划 / 任务分配 | `inspection-forms`、`inspection-form-versions`、`inspections`、`inspection-schedules`、`inspection-assignments` |
| 故障报修 / 加油记录 / 费用记录 / 司机 / 联系人 | `issues`（解决/关闭/重开）、`fuel-entries`、`expenses`、`drivers`、`contacts`；加油自动同步里程 |
| 备件 / 库存数量 / 仓库位置 | `parts`、`part-stocks`（`/adjust` 调整库存并保底 0）、`inventory-locations` |
| 通知 | `notifications` 列表与 `POST /api/v1/notifications/{id}/read` 标记已读 |
| 设置 · 个人资料 | `GET /api/v1/me`、`user-profiles`（按 `filter[user_id]` 查询与保存） |
| 设置 · 组织 | `GET/PATCH /api/v1/organizations/{id}` |
| 设置 · 成员 | `GET /api/v1/members`（列表）、`GET /api/v1/members/{id}`（详情：账号 + 个人资料 + 角色）、`POST /api/v1/members`、`/suspend`、`/reactivate`、`DELETE` |
| 设置 · 角色 | `roles` 资源 CRUD、`POST /api/v1/user-roles` 分配角色、`GET /api/v1/roles/{id}/permissions` |
| 设置 · 标签 | `tags` 资源 CRUD |
| 设置 · 外观 | 仅前端 `localStorage`，不涉及后端 |
| 设置 · 账单 / 后台管理 | 可选模块占位（表结构与页面占位），未启用业务接口 |
| 登录 / 注册 / 找回与重置密码 / 组织切换 | `POST /api/v1/sign-in`、`register`、`request-password-reset`、`reset-password`、`GET /api/v1/me`、`POST /api/v1/organizations` |

### 5.2 JSON:API 资源类型（30 个）

| 分组 | 资源类型（路径） |
|---|---|
| 车队管理 | `vehicle`（vehicles）、`vehicle-group`（vehicle-groups，软删）、`vehicle-assignment`（assignments）、`vehicle-renewal`（renewals，软删）、`renewal-type`（renewal-types） |
| 维修保养 | `work-order`（work-orders，软删）、`service-task`（service-tasks）、`service-group`（service-groups）、`service-reminder`（service-reminders，软删）、`vendor`（vendors，软删） |
| 车辆检查 | `inspection-form`（inspection-forms）、`inspection-form-version`（inspection-form-versions）、`inspection`（inspections，软删）、`inspection-assignment`（inspection-assignments）、`inspection-schedule`（inspection-schedules） |
| 日常运营 | `issue`（issues，软删）、`fuel-entry`（fuel-entries，软删）、`expense`（expenses，软删）、`driver`（drivers，软删）、`contact`（contacts，软删） |
| 备件库存 | `part`（parts，软删）、`part-stock`（part-stocks）、`inventory-location`（inventory-locations，软删） |
| 系统与组织 | `tag`（tags）、`notification`（notifications）、`role`（roles）、`permission`（permissions，全局）、`user-profile`（user-profiles）、`user-role`（user-roles）、`organization`（organizations，全局） |

通用接口（`{path}` 为上表路径）：

- `GET /api/v1/{path}`：列表，支持 `filter[...]`、`q`、`sort`、`page[...]`、`include`
- `GET /api/v1/{path}/{id}`：详情
- `POST /api/v1/{path}`：创建（`data.type` 必须与资源类型一致，否则 409；未知字段 400）
- `PATCH /api/v1/{path}/{id}`：局部更新
- `DELETE /api/v1/{path}/{id}`：删除（软删资源写 `archived_at`）

### 5.3 自定义动作（`JsonApiController`）

| 接口 | 说明 |
|---|---|
| `POST /api/v1/{path}/{id}/restore` | 恢复软删除记录 |
| `POST /api/v1/{path}/{id}/status` | 修改状态（body `status` 或 `data`） |
| `POST /api/v1/work-orders/{id}/start` | 工单开始：状态→处理中并记录 `started_at` |
| `POST /api/v1/work-orders/{id}/complete` | 工单完成：状态→已完成（触发完成联动） |
| `POST /api/v1/work-orders/{id}/reopen` | 工单重开：状态→待处理，清空 `completed_at` |
| `POST /api/v1/issues/{id}/resolve` | 故障解决：状态→已解决 |
| `POST /api/v1/issues/{id}/close` | 故障关闭：状态→已关闭 |
| `POST /api/v1/issues/{id}/reopen` | 故障重开：状态→待处理，清空 `resolved_at`、`closed_at` |
| `POST /api/v1/notifications/{id}/read` | 标记通知已读 |
| `POST /api/v1/renewals/{id}/mark-renewed` | 续期标记已完成（更新 `last_completed_date`） |
| `POST /api/v1/service-reminders/{id}/snooze` | 保养提醒延后（body `days`，默认 7 天） |
| `POST /api/v1/service-reminders/{id}/reset` | 保养提醒重置（上次完成=今天，下次到期=30 天后） |
| `POST /api/v1/part-stocks/{id}/adjust` | 库存调整（body `quantity` 或 `delta`，下限 0） |
| `GET /api/v1/roles/{id}/permissions` | 查询角色已分配权限 ID 列表 |

### 5.4 其他接口

| 方法与路径 | 说明 |
|---|---|
| `POST /api/v1/sign-in` | 登录，返回 `token`、`token_type`、`user_id`、`organizations` |
| `POST /api/v1/register` | 注册（邮箱唯一、密码 ≥ 8 位） |
| `POST /api/v1/request-password-reset` | 生成 2 小时有效的重置令牌（统一返回成功文案，避免账号枚举） |
| `POST /api/v1/reset-password` | 凭令牌重置密码 |
| `GET /api/v1/me` | 当前用户信息与组织/权限 |
| `POST /api/v1/organizations` | 创建组织并自动加入为成员 |
| `GET /api/v1/members` / `GET /api/v1/members/{id}` | 成员列表 / 成员详情 |
| `POST /api/v1/members` | 按邮箱添加已注册用户到当前组织 |
| `POST /api/v1/members/{id}/suspend` / `reactivate` | 停用 / 恢复成员 |
| `DELETE /api/v1/members/{id}` | 移除成员关系 |
| `GET /api/v1/dashboard`、`GET /api/v1/dashboard/charts` | 仪表盘数据 |
| `GET /api/v1/reports/{kind}`、`GET /o/{orgId}/reports/{kind}.csv` | 报表 JSON / CSV |
| `GET /o/{orgId}/vehicles/import-template.csv`、`POST /api/v1/vehicles/import` | 导入模板 / 批量导入 |
| `POST /api/v1/uploads`、`DELETE /api/v1/uploads?key=`、`POST /api/v1/uploads/delete` | 附件上传与删除（`ApiResponse` 包装） |
| `GET /health` | 健康检查 |

## 6、数据模型与迁移

Flyway 脚本位于 `src/main/resources/db/migration/`，启动时按版本顺序自动执行：

| 脚本 | 内容 |
|---|---|
| `V1__init_schema.sql` | 初始化 66 张表（组织、用户、角色权限、车辆、工单、检查、故障、油耗、费用、备件、通知等） |
| `V2__seed.sql` | 演示组织、管理员账号与基础角色权限种子 |
| `V3__zh_cn.sql` | 演示数据与业务枚举中文化（幂等 UPDATE） |
| `V4__zh_demo_data.sql` | 中文示例业务数据（固定 UUID、相对当前日期，可重复执行） |

注意：已执行过的迁移脚本不要修改内容（Flyway checksum 校验会失败，例如 V2 中密码说明注释）；新增变更请追加新版本脚本。

## 7、配置说明

`src/main/resources/application.yml`，全部支持环境变量覆盖：

| 环境变量 | 默认值 | 说明 |
|---|---|---|
| `SERVER_PORT` | `8080` | 服务端口 |
| `SERVER_CONTEXT_PATH` | `/` | 上下文路径 |
| `MYSQL_URL` | `jdbc:mysql://localhost:3306/fleetms?...` | MySQL JDBC 地址 |
| `MYSQL_USER` / `MYSQL_PASSWORD` | `root` / `123456` | 数据库账号（`docker-compose.yml` 默认口令为 `fleetms`，按需覆盖） |
| `REDIS_HOST` / `REDIS_PORT` / `REDIS_PASSWORD` / `REDIS_DB` | `localhost` / `6379` / 配置文件内默认值 / `0` | Redis 连接 |
| `JWT_SECRET` | 开发默认密钥 | 生产必须替换为 ≥ 32 字节随机值 |
| `JWT_EXPIRATION_SECONDS` | `86400` | JWT 有效期（秒） |
| `STORAGE_DIR` | `./storage` | 上传文件根目录 |
| `SCHEDULER_ENABLED` | `true` | 每日提醒扫描开关 |
| `spring.servlet.multipart.max-file-size` | `20MB`（单文件/单请求） | 上传大小限制 |

其他要点：

- MyBatis-Plus：`mapper-locations: classpath*:/mapper/**/*.xml`、`map-underscore-to-camel-case: true`、`call-setters-on-nulls: true`、`id-type: assign_uuid`；分页插件由 `MybatisPlusConfig` 注册。
- Redis：`RedisTemplate` 使用字符串 key + JSON value；Spring Cache 默认 TTL 60 秒；缓存键前缀 `fleetms:`。
- 数据库连接池 HikariCP：最大 20、最小空闲 4。

## 8、测试与验证

```bash
cd backend
mvn test                                # 单元测试：DynamicRecordServiceTest(3) + JwtServiceTest(1)
mvn -DskipTests package                 # 打包 target/fleetms-backend-0.2.0.jar
```

已完成的手工/接口验证（本机 MySQL 8.0 + Redis）：

- `mvn test` 通过；`mvn -DskipTests package` 通过。
- 登录、成员列表、成员详情（`GET /api/v1/members/{id}` 含个人资料与角色）、仪表盘、报表 JSON/CSV、资源 CRUD 与自定义动作返回 200；缺 `x-organization` 返回 403、未登录 401、不存在资源 404。
- 业务钩子：加油同步车辆里程、工单完成回填时间并抬升里程、故障解决/关闭回填时间均实测生效。

## 9、已知限制与生产化建议

1. **权限校验粒度**：权限集合已计算并下发，但接口层只校验登录与组织归属，未按权限编码做方法级鉴权；多角色精细控制需补充 `@PreAuthorize` 或拦截器。
2. **可选模块**：账单（`billing_*` 表）与平台后台（`platform_admin`）仅保留表结构/页面占位与功能开关服务，未实现业务接口。
3. **功能开关未接入**：`FeatureFlags` 仅提供读写方法，尚未在注册、公开 API、维护模式等链路中生效。
4. **成员管理接口**：`MembersController` 的停用/恢复/移除未做「组织所有者不可移除」「不可移除自己」等保护，也未校验操作人角色。
5. **数据完整性**：V1 脚本中业务外键约束较少，依赖应用层校验；建议在后续迁移中补齐外键或唯一索引。
6. **生产配置**：替换 `JWT_SECRET` 与数据库/Redis 口令；`STORAGE_DIR` 挂载持久卷或改用对象存储；关闭或保护 springdoc 端点；前端构建产物建议由 Nginx 托管并反向代理 `/api`。
7. **MySQL 保留字**：实体属性名避免使用 `system` 等保留字（MyBatis-Plus 生成的 `AS system` 别名会触发语法错误，`Role.isSystem` 已规避）。
8. **API Key 缓存**：`JwtAuthFilter` 中 API Key 解析结果写入 Redis 未设置过期时间，建议按 Key 过期时间设置 TTL。

## 10、RAG 知识库模块

### 10.1 新增依赖与技术栈

- `io.milvus:milvus-sdk-java:3.0.8`：与本机 Milvus v3.0.8 官方兼容版本匹配，向量库部署在 `milvus/`（Docker Compose，含 etcd 与 MinIO）。
- `org.apache.tika:tika-core` + `tika-parsers-standard-package:3.2.2`：PDF/DOCX/XLSX/HTML/纯文本解析；`tika-core` 在 3.x 为 provided scope，需显式引入。
- LLM：`DeepSeek API`（OpenAI 兼容 `/chat/completions`，默认模型 `deepseek-flash`）；Embedding：智谱 BigModel `embedding-3`（OpenAI 兼容 `/embeddings`，默认 2048 维；DeepSeek 不提供向量化接口）。
- 异步：`@Async` + `ragIndexExecutor` 线程池（2~4 线程）；不引入 Spring AI/LangChain4j，直接用 Spring `RestClient` 调用模型，减少依赖与版本冲突。

### 10.2 环境变量

| 变量 | 默认值 | 说明 |
| --- | --- | --- |
| `MILVUS_URI` | `http://127.0.0.1:19530` | Milvus gRPC 地址 |
| `MILVUS_TOKEN` | 空 | Milvus 鉴权令牌（本地未启用） |
| `MILVUS_COLLECTION` | `fleetms_rag_chunks` | 向量集合名 |
| `DEEPSEEK_API_KEY` | 空 | DeepSeek API Key，必填才能问答 |
| `DEEPSEEK_BASE_URL` | `https://api.deepseek.com` | DeepSeek 接口地址 |
| `DEEPSEEK_MODEL` | `deepseek-flash` | 对话模型 |
| `EMBEDDING_API_KEY` | 依次回退 `ZHIPU_API_KEY`、`OPENAI_API_KEY` | 智谱 API Key，必填才能建索引 |
| `EMBEDDING_BASE_URL` | `https://open.bigmodel.cn/api/paas/v4` | 向量化接口地址 |
| `EMBEDDING_MODEL` | `embedding-3` | 向量化模型 |
| `EMBEDDING_DIMENSION` | `2048` | 向量维度，须与模型一致；换模型须重建集合 |
| `RAG_TOP_K` / `RAG_MIN_SCORE` | `5` / `0.0` | 召回条数与最低相似度 |

### 10.3 智谱 API Key 获取与配置

1. 注册并登录智谱开放平台 `https://open.bigmodel.cn/`，进入「API Keys」页面 `https://open.bigmodel.cn/usercenter/apikeys` 创建密钥并复制。
2. 启动后端前设置环境变量（Windows PowerShell）：

```powershell
$env:DEEPSEEK_API_KEY="sk-你的DeepSeek密钥"
$env:EMBEDDING_API_KEY="你的智谱APIKey"
```

3. 默认使用 `embedding-3` 的 2048 维向量（该模型支持 256/512/1024/2048，`embedding-2` 固定 1024 维）。若改用其他维度或模型，需同步修改 `EMBEDDING_MODEL`、`EMBEDDING_DIMENSION` 并重建 Milvus 集合。
4. 官方接口文档：`https://docs.bigmodel.cn/api-reference/模型-api/文本嵌入`；OpenAI 兼容说明：`https://docs.bigmodel.cn/cn/guide/develop/openai/introduction`。

### 10.4 表结构与数据隔离

Flyway `V5__rag_knowledge_base.sql` 新增 5 表：`knowledge_bases`、`documents`、`document_chunks`、`qa_sessions`、`qa_messages`，全部带 `organization_id`。Milvus 集合以 `organization_id` 为 `partition_key`，检索表达式强制拼接 `organization_id == "<当前组织>" and knowledge_base_id == "<知识库>"`，避免跨组织与跨知识库召回。

### 10.5 接口清单（`/api/v1/rag`）

| 方法 | 路径 | 说明 |
| --- | --- | --- |
| GET | `/status` | Milvus 连通性与模型配置状态 |
| GET / POST | `/knowledge-bases` | 知识库列表 / 创建 |
| GET / PATCH / DELETE | `/knowledge-bases/{id}` | 详情 / 更新 / 删除（含向量与文档清理） |
| GET / POST | `/knowledge-bases/{id}/documents` | 文档列表 / 上传并异步建索引 |
| GET | `/documents/{id}` | 文档索引状态（pending/processing/indexed/failed） |
| POST / DELETE | `/documents/{id}/reindex`、`/documents/{id}` | 重新索引 / 删除文档与向量 |
| GET | `/knowledge-bases/{id}/sessions`、`/sessions/{id}/messages` | 问答会话与消息历史 |
| POST | `/ask` | 检索问答，返回答案、会话 ID 与引用来源 |

### 10.6 处理链路与验证

上传 → `StorageService` 落盘 → `DocumentParser`（Tika 解析 + 中文段落切片，默认 800 字符/重叠 100）→ `OpenAiEmbeddingClient` 批量向量化（32 条/批）→ `MilvusVectorStore` 写入 → `document_chunks` 落库；异常写入 `documents.error_message`。问答 → 问题向量化 → Milvus 检索 → 拼接带 `[n]` 编号的资料上下文 → DeepSeek 生成 → 持久化问答与引用。

`mvn test` 4 个用例通过。使用本地模型 Mock 服务在 8081 实例完成端到端验证：Flyway V5 迁移、Milvus 集合创建与 ping、知识库 CRUD、Tika 解析与切片、向量写入与检索、引用溯源、会话持久化、401/403/404 权限校验、知识库删除清理均通过。真实 DeepSeek 与 Embedding API 调用需配置对应 Key 后验证。

### 10.7 已知限制

- 扫描版 PDF 未接入 OCR，可能解析出空文本（文档仍标记 `indexed` 但切片数为 0）。
- 文档处理状态未通过通知中心推送，前端轮询刷新；大规模场景建议改用 Redis Stream/RabbitMQ 并接入 `NotificationService`。
- 模型 Key 与向量维度变更需删除并重建 Milvus 集合；`milvus/docker-compose.yml` 默认端口绑定 `0.0.0.0` 且无鉴权，公网暴露前须收紧绑定并启用鉴权。
