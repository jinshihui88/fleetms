# FleetMS

车队维护与管理系统（车辆、维保工单、检查、故障、库存、油耗、费用、报表与多组织权限）。本次架构调整将后端主体改为 **Java Spring Boot + MySQL + Redis**，前端主体改为 **Vue 3 + TypeScript/JavaScript + CSS**，原 Elixir/Phoenix + Ash + Svelte 实现完整归档在 `legacy/`，供迁移对照。

## 1、技术栈及版本

| 层 | 技术 | 版本 |
|---|---|---|
| 后端 | Java / Spring Boot | Java 21 / Spring Boot 3.4.5 |
| 持久化 | MyBatis-Plus（BaseMapper / LambdaQueryWrapper / XML Mapper / Provider Mapper）+ Flyway | MyBatis-Plus 3.5.12 / MyBatis 3.5.19 / Flyway 10.20 |
| 数据库 | MySQL | 8.0 |
| 缓存 | Spring Data Redis | Redis 7（本机验证 6.2.6.4） |
| 安全 | Spring Security + BCrypt(12) + JJWT | jjwt 0.12.6 |
| 接口文档 | springdoc-openapi | 2.8.6 |
| 前端 | Vue 3 + TypeScript + Vite + Pinia + Vue Router + ECharts | Vue 3.5 / Vite 6.4 |
| 样式 | 原生 CSS（沿用 FleetMS 深蓝/石板色设计令牌，支持浅色/深色与 3 套主题） | — |
| 移动端 | Flutter（保持原样，继续使用 `/api/v1` JSON:API） | — |

## 2、快速开始

### 2.1 Docker Compose（推荐）

```bash
docker compose up --build
```

- 前端：http://localhost:5173
- 后端：http://localhost:8080
- OpenAPI：http://localhost:8080/api/v1/open_api
- Swagger UI：http://localhost:8080/api/v1/docs

### 2.2 本地开发

```bash
# MySQL：创建数据库
mysql -uroot -p -e "CREATE DATABASE fleetms CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"

# 后端：Flyway 自动执行 V1__init_schema.sql 与 V2__seed.sql
cd backend
mvn spring-boot:run

# 前端
cd frontend
npm install
npm run dev
```

演示账号（与原 seeds 一致）：`manager@kabwehaulage.example` / `password1234`，组织 `kabwe-haulage`。

### 2.3 验证

```bash
cd backend && mvn test
cd frontend && npm run build
```

## 3、工程结构

```text
backend/                     Spring Boot 后端
  src/main/java/com/fleetms/
    accounts/                账号、组织、成员、角色权限、认证与成员管理
      entity/                MyBatis-Plus 实体（@TableName / @TableId / @TableField）
      mapper/                BaseMapper + LambdaQueryWrapper（用户、组织、成员、角色权限、Token、API Key）
    config/                  SecurityConfig、RedisConfig、TenantFilter、FeatureFlags、MybatisPlusConfig
    common/                  TenantContext、JsonApi、ApiResponse、GlobalExceptionHandler
    security/                JwtService、JwtAuthFilter（JWT / API Key 双认证）
    jsonapi/                 ResourceRegistry、DynamicRecordService、JsonApiController、ResourceHook
      mapper/                SchemaMapper、DynamicRecordMapper（Provider 动态 SQL）、ActionMapper
    maintenance/             WorkOrderHook（工单编号、完工联动里程与库存）+ mapper/WorkOrderMapper
    vehicle_issues/          IssueHook（故障编号、状态流转）+ mapper/IssueMapper
    inspections/             InspectionHook（提交与任务完成）+ mapper/InspectionMapper
    fuel_management/         FuelEntryHook（里程同步）+ mapper/FuelEntryMapper
    dashboard/               DashboardService（Redis 60s 缓存）+ mapper/DashboardMapper
    reports/                 报表 CSV 导出与车辆 CSV 批量导入 + mapper/ReportMapper
    notifications/           通知服务 + mapper/NotificationMapper
    jobs/                    到期服务提醒/证件续期每日扫描 + mapper/SchedulerMapper
    storage/                 本地附件存储与上传接口
    health/                  /health
  src/main/resources/
    resources.json           28 个 JSON:API 资源类型 → 表名、路径、关系、搜索字段
    mapper/*.xml             MyBatis XML 映射（仪表盘聚合、报表、钩子、通知、定时任务）
    db/migration/            V1__init_schema.sql（66 张表）、V2__seed.sql
frontend/                    Vue 3 前端
  src/api/                   client.ts（JSON:API 客户端）、resources.ts（28 个资源视图配置）
  src/stores/auth.ts         Pinia 会话与组织/权限状态
  src/router/index.ts        完整保留 /o/:orgId/<feature> 路由结构
  src/components/            AppShell、DataTable、ResourceForm、ChartPanel
  src/views/                 仪表盘、通用列表/详情、表单构建器、报表、CSV 导入、设置、日历、后台
  src/styles/                tokens.css + app.css
migrations/                  PostgreSQL → MySQL 迁移工具
  generate_mysql_schema.py   从 legacy/priv/repo/*_migrations 解析生成 MySQL DDL
  pg_to_mysql.py             按 schema 逐表迁移数据并补齐 organization_id
legacy/                      原 Phoenix/Ash/Svelte 实现（归档，不参与运行）
mobile/                      Flutter 移动端（未改动）
bruno/                       原 API 集合（用于兼容性回归）
```

## 4、关键配置说明

环境变量（见 `backend/src/main/resources/application.yml`）：

| 变量 | 默认值 | 说明 |
|---|---|---|
| `MYSQL_URL` / `MYSQL_USER` / `MYSQL_PASSWORD` | localhost:3306/fleetms、root、空 | MySQL 连接 |
| `REDIS_HOST` / `REDIS_PORT` / `REDIS_PASSWORD` | localhost、6379、空 | Redis 连接（缓存、权限、API Key、功能开关） |
| `JWT_SECRET` | 开发默认密钥 | 生产必须替换为 32 字节以上随机密钥 |
| `JWT_EXPIRATION_SECONDS` | 86400 | JWT 有效期 |
| `STORAGE_DIR` | ./storage | 上传附件目录 |
| `SCHEDULER_ENABLED` | true | 每日提醒扫描开关 |

多租户从 PostgreSQL **schema-per-tenant** 调整为 MySQL **单库 + `organization_id` 行级隔离**：`TenantFilter` 与 `JwtAuthFilter` 从 `x-organization` 请求头解析组织并写入 `TenantContext`，`DynamicRecordService` 在所有查询与写入中强制附加 `organization_id` 条件（经 `#{params.pN}` 参数绑定）。

持久化层完全使用 **MyBatis-Plus 3.5.12**，已移除 Spring Data JPA / Hibernate：
- 账号与组织等固定实体：`BaseMapper<T>` + `LambdaQueryWrapper`，实体使用 `@TableName` / `@TableId(ASSIGN_UUID)` / `@TableField`。
- JSON:API 动态资源：`DynamicRecordService` 生成白名单校验后的 SQL 与参数，交由 `DynamicRecordMapper` 的 `@SelectProvider/@InsertProvider/@UpdateProvider/@DeleteProvider` 执行。
- 仪表盘、报表、业务钩子、通知、每日扫描：`resources/mapper/*.xml` 中的 MyBatis XML 映射，全部使用 `#{}` 参数绑定。
- `mybatis-plus` 配置见 `application.yml`：`mapper-locations: classpath*:/mapper/**/*.xml`、`map-underscore-to-camel-case: true`、`id-type: assign_uuid`、`call-setters-on-nulls: true`。分页插件由 `MybatisPlusConfig` 注册（需额外引入 `mybatis-plus-jsqlparser`）。

Redis 职责：仪表盘汇总缓存（60s）、用户组织权限缓存、API Key 哈希缓存、功能开关（`platform_admin` / `billing` / `public_api` / `user_registration` / `maintenance_mode`）、每日提醒去重。

## 5、接口兼容处理

| 原接口 | 新实现 | 兼容性 |
|---|---|---|
| `POST /api/v1/sign-in` | `AuthController.signIn` | 返回 `{token, token_type, user_id, organizations:[{id, public_id, name, owner, permissions}]}` 完全一致 |
| `POST /api/v1/register`、`/request-password-reset`、`/reset-password` | `AuthController` | 报文与错误格式一致 |
| `/api/v1/{复数资源路径}` GET/POST/PATCH/DELETE | `JsonApiController` + `DynamicRecordService` | JSON:API 1.0 `{data:{type,id,attributes,relationships}}`、`filter[...]`、`q`、`sort`、`page[number]`、`page[size]`、`include`；28 个资源类型与 Bruno 集合路径一致 |
| 自定义动作（`/restore`、`/status`、`/complete`、`/start`、`/reopen`、`/resolve`、`/close`、`/read`、`/snooze`、`/reset`、`/mark-renewed`、`/adjust`、`/roles/{id}/permissions`） | `JsonApiController` | 路径与业务语义保留 |
| `/api/v1/members`、`/api/v1/uploads` | `MembersController`、`UploadController` | 保持 JSON:API / 统一响应格式 |
| `GET /api/v1/open_api`、`/api/v1/docs` | springdoc-openapi | 保留地址 |
| `GET /o/:org_id/reports/{kind}.csv`、`/vehicles/import-template.csv` | `ReportController` | 路径、CSV 文件名一致 |
| `GET /health` | `HealthController` | 统一响应 `{success,data,message,timestamp}` |
| 错误响应 | `GlobalExceptionHandler` | `{errors:[{status,code,detail}]}`，与 AshJsonApi / Flutter 一致 |

认证同时支持用户 JWT 与长期 API Key（SHA-256 哈希存储于 `api_keys`，Redis 缓存），与 `AshAuthentication.Strategy.ApiKey.Plug` 行为一致。

## 6、数据迁移内容

1. 表结构：`migrations/generate_mysql_schema.py` 解析 `legacy/priv/repo/migrations` 与 `tenant_migrations`，生成 66 张 MySQL 8 表（`V1__init_schema.sql`）；Ecto 类型映射为 `CHAR(36)` / `DATETIME(6)` / `DECIMAL(18,4)` / `JSON` / `TEXT`，所有租户表增加 `organization_id` 与索引。
2. 组织映射：原 PostgreSQL 每个租户 schema 映射为 `organizations` 表中的一行，通过 `public_id` 与 `x-organization` 对齐。
3. 数据搬迁：`migrations/pg_to_mysql.py` 先复制 public 全局表，再按租户 schema 复制业务表并写入 `organization_id`；支持 `--dry-run` 与 `--schema-org-map` 处理非标准 schema 名。
4. 种子数据：`V2__seed.sql` 与旧版 seeds 对齐（演示组织、用户、角色权限、车辆、司机、工单、故障、油耗、零件）。
5. 原 `individuals` 共享池的 `owner_id` 字段与审计版本表（`*_versions`）已保留在表结构中；细粒度授权策略由 Spring Security 方法级权限 + `TenantContext` 权限集承接。

## 7、验证结果

- 后端：`mvn test` 通过（JWT 生成/解析、JSON:API 租户过滤、字段白名单与 Mapper 更新单测）；依赖树确认无 `spring-boot-starter-data-jpa` / `hibernate-core`，由 `mybatis-plus-spring-boot3-starter 3.5.12` 承接持久化。
- 端到端（MyBatis-Plus 版）：本机 MySQL 8.0 + Redis 6.2.6.4 启动 Spring Boot 3.4.5，Flyway V1/V2 执行成功；29 个 JSON:API 资源路径、`/health`、`/api/v1/sign-in`、`/api/v1/members`、`/api/v1/dashboard`、`/api/v1/reports/*`、CSV 下载、车辆 CSV 批量导入均返回 200；POST/PATCH/DELETE、`/status`、`/start`、`/complete`、`/resolve`、`/restore` 等自定义动作通过；燃油写入同步车辆里程、工单完工写入完工时间与里程、故障解决写入解决时间等业务钩子实测生效；缺省 `x-organization` 返回 403、未认证 401、未知路径 404、错误方法 405。
- 前端：`npm run build`（`vue-tsc --noEmit && vite build`）通过（前端未改动，继续调用 `/api/v1`）。

## 8、范围说明与生产化建议

- 已迁移：28 个 JSON:API 资源类型、全部业务表结构、认证与成员管理、仪表盘与图表、4 类 CSV 报表与车辆 CSV 导入、通知与每日提醒、附件上传、功能开关、前端 28 个资源页面与所有原页面路由。
- 可选模块：`billing` 与 `platform_admin` 仅保留表结构与功能开关占位，商业支付回调（DPO/Lenco）与跨组织超管控制台未实现，与旧版默认关闭状态一致。
- 生产化：替换 `JWT_SECRET`；`STORAGE_DIR` 指向持久卷或接入 S3；后端服务与前端静态资源分离部署；为 `V1__init_schema.sql` 补齐外键约束；通过 `bruno/` 集合做全量接口回归。
