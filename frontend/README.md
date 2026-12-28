# FleetMS 前端（fleetms-frontend）

车队维护与管理系统前端：基于 Vue 3 + TypeScript + Vite 的单页应用，覆盖仪表盘、车辆与维保、检查表单设计器、故障/油耗/库存、报表、批量导入、成员与组织设置等页面。后端为 Spring Boot（`../backend`），前端通过 `/api/v1` JSON:API 接口交互，并在浏览器中保存登录令牌、组织上下文与主题偏好。

## 1、技术栈及版本

| 类别 | 选型 | 版本 |
|---|---|---|
| 框架 | Vue 3（`<script setup>` 单文件组件） | ^3.5.13 |
| 语言 | TypeScript（`strict: true`，`vue-tsc` 类型检查） | ~5.8.3 |
| 构建 | Vite + `@vitejs/plugin-vue` | ^6.3.5 / ^5.2.3 |
| 路由 | Vue Router（HTML5 History 模式） | ^4.5.0 |
| 状态管理 | Pinia | ^2.3.1 |
| 图表 | ECharts（按需封装 `ChartPanel`） | ^6.1.0 |
| 样式 | 原生 CSS + CSS 变量（无 UI 组件库） | — |
| 运行镜像 | `node:22-alpine` 构建 → `nginx:1.27-alpine` 托管 | — |

## 2、快速开始

### 2.1 环境要求

- Node.js 18+（Docker 构建使用 Node 22）与 npm
- 后端服务运行在 `http://localhost:8080`（开发代理默认指向该地址）

### 2.2 本地开发

```bash
cd frontend
npm install
npm run dev        # http://localhost:5173
```

Vite 开发服务器（端口 5173）将以下请求代理到 `http://localhost:8080`：

- `/api/**`
- `/health`
- `/o/{orgId}/reports/{kind}.csv`
- `/o/{orgId}/vehicles/import-template.csv`

演示账号：`manager@kabwehaulage.example` / `password1234`，登录后进入 `/o/kabwe-haulage`。

### 2.3 构建与本地预览

```bash
npm run build      # vue-tsc --noEmit && vite build，产物输出到 dist/
npm run preview    # 本地预览构建产物
```

### 2.4 Docker / Nginx 部署

- `Dockerfile`：`node:22-alpine` 执行 `npm ci && npm run build`，产物拷贝到 `nginx:1.27-alpine` 的 `/usr/share/nginx/html`，监听 80 端口。
- `nginx.conf`：
  - `location /api/`、`/health`、`/o/*/reports/*.csv`、`/o/*/vehicles/import-template.csv` 反向代理到 `http://backend:8080`，并透传 `Authorization` 与 `x-organization`；
  - 其余路径 `try_files $uri $uri/ /index.html` 支持 History 路由刷新。
- 项目根目录 `docker-compose.yml` 将其映射为 `http://localhost:5173`。

## 3、工程结构

```text
frontend/
├── index.html                   HTML 入口（标题、无 favicon、主题初始化脚本）
├── vite.config.ts               端口 5173、开发代理、构建输出 dist/
├── tsconfig.json                TS 严格模式与 Bundler 解析
├── package.json                 依赖与脚本（dev / build / preview）
├── Dockerfile                   Node 构建 + Nginx 运行的两阶段镜像
├── nginx.conf                   SPA 回退与后端接口反向代理
├── public/                      logo_dark.svg、logo_light.svg、favicon.svg（当前未引用）
└── src/
    ├── main.ts                  创建应用并挂载 Pinia、Router、全局样式
    ├── App.vue                  顶层 router-view（按 fullPath 重建）
    ├── api/
    │   ├── client.ts            apiFetch 与 JSON:API CRUD 封装、ApiError
    │   ├── resources.ts         29 个资源的列/字段/筛选/搜索配置 + NAV_GROUPS 导航
    │   └── lookups.ts           按列按需加载 ID→名称映射并缓存
    ├── stores/
    │   └── auth.ts              Pinia 会话：令牌、用户、组织列表、当前组织、权限
    ├── router/
    │   └── index.ts             公开路由 + 组织内路由 + 按资源自动生成列表/详情/编辑路由
    ├── components/
    │   ├── AppShell.vue         侧栏导航、组织切换、顶栏（通知/主题/账号/退出）
    │   ├── DataTable.vue        通用表格：列标签、关联名称解析、状态徽标、操作按钮
    │   ├── ResourceForm.vue     按字段配置渲染的表单控件
    │   └── ChartPanel.vue       ECharts 封装（自适应尺寸、组件卸载释放）
    ├── views/
    │   ├── SignInView.vue       登录 / 忘记密码 / 重置密码三种模式
    │   ├── RegisterView.vue     注册并自动登录后引导创建组织
    │   ├── WorkspacePicker.vue  组织选择 / 新建组织
    │   ├── DashboardView.vue    仪表盘
    │   ├── CalendarView.vue     日历（续期、保养提醒、检查任务）
    │   ├── ReportsView.vue      4 类报表标签页与 CSV 下载
    │   ├── VehicleImportView.vue 车辆 CSV 批量导入
    │   ├── InspectionFormBuilderView.vue 检查表单设计器
    │   ├── ResourceListView.vue 通用资源列表（搜索/筛选/排序/分页/弹窗新增编辑）
    │   ├── ResourceShowView.vue 资源详情（关联 Tab、快速状态操作）
    │   ├── SettingsView.vue     设置中心（个人资料/组织/成员/角色/标签/外观/账单）
    │   └── AdminView.vue        平台管理（组织概览）
    └── styles/
        ├── tokens.css           设计令牌、深色模式与 3 套主题配色
        └── app.css              布局、侧栏、表格、弹窗、表单、设置等样式
```

## 4、核心机制

### 4.1 路由与访问控制

- 公开路由：`/sign-in`、`/register`、`/forgot-password`、`/password-reset/:token`、`/invitations/:token`。
- 组织内路由统一为 `/o/:orgId/...`：
  - 固定页面：仪表盘（`/o/:orgId`）、日历 `calendar`、报表 `reports`、设置 `settings`、`profile`、`organization-settings`、`users`、`billing`、通知 `notifications`、车辆导入 `vehicles/import`、表单设计器 `inspection-forms/:id/build`；
  - 通用资源路由按 `RESOURCES` 自动生成：`{path}`、`{path}/new`、`{path}/:id`、`{path}/:id/edit`（`inspection-forms` 只生成列表与新增，编辑进入设计器）。
- 全局前置守卫（`router.beforeEach`）：非公开页要求 `auth.token`，否则跳转登录；组织列表为空时调用 `/api/v1/me` 恢复会话；根据 `:orgId` 自动切换当前组织。
- 根路径 `/` 重定向到 `/o/kabwe-haulage`，未知路径回退到 `/`。

### 4.2 会话与组织上下文（Pinia）

`stores/auth.ts` 维护 `token`、`userId`、`email`、`username`、`superAdmin`、`organizations`、`currentOrgPublicId`：

- 登录：`POST /api/v1/sign-in` → 保存 token 与组织列表 → 选中第一个组织 → 再调用 `/api/v1/me` 补全用户信息。
- 会话恢复：`loadSession()` 调用 `/api/v1/me`，失败时清空登录态。
- 切换组织：`selectOrg(publicId)` 同步写入 `localStorage`（`fleetms.org`），后续请求自动携带 `x-organization` 请求头。
- 权限：`hasPermission(name)` 判断 `superAdmin || 当前组织 permissions`，用于界面控制。
- 创建组织：`POST /api/v1/organizations` 后刷新会话并切换到新组织。
- 本地存储键：`fleetms.token`、`fleetms.org`、`app-theme`（配色主题）、`color-theme`（深浅色）、`fleetms.sidebar.collapsed`（侧栏折叠）、`fleetms.nav.groups`（导航分组展开状态）。

### 4.3 API 客户端

- `apiFetch`：自动附加 `Authorization: Bearer <token>`、`x-organization`、`Accept: application/json`；处理 `204`；解析 JSON:API 错误体 `errors[0].detail` 并抛出 `ApiError(status, code, message)`。
- 资源辅助：`listResources(type, params)` 将 `flatten` 后的行数组与 `meta` 返回；`getResource` / `createResource` / `updateResource` / `deleteResource` 封装 JSON:API 单条读写。
- 关联展示：`api/lookups.ts` 根据表格列名按需请求对应资源（`page[size]=100`），构建「ID → 名称」映射并缓存；用户类外键（`user_id`、`assignee_id` 等）走 `/api/v1/members` 取 `username`/`email`。

### 4.4 资源驱动页面

`api/resources.ts` 的 `RESOURCES` 定义了 29 个资源的元数据：路径、列、表单字段（文本/数字/日期/时间/下拉/多行/复选）、可搜索字段、筛选项及是否显示详情链接。`ResourceListView`、`ResourceShowView`、`DataTable`、`ResourceForm` 均基于这份配置渲染，因此新增资源通常只需补充配置与后端 `resources.json`。

- `DataTable`：支持排序事件、`查看` / `编辑` / `删除` 按钮、状态徽标配色、空状态文案。
- `ResourceForm`：按字段类型生成控件，`checkbox` 使用布尔值。
- 列表页支持 `q` 关键词、配置化下拉筛选、`sort` 升降序切换、`page[number]` / `page[size]=25` 分页以及弹窗内新增/编辑。

### 4.5 主题与样式

- `styles/tokens.css`：以 CSS 变量定义品牌色、表面色、边框、语义色、阴影与圆角；`.dark` 下切换深色令牌。
- 三套强调色主题通过 `<html data-theme="...">` 切换：`midnight`（默认午夜深蓝，文案展示为「午夜深蓝」）、`forest`（森林绿）、`enterprise`（商务石板），保存在 `localStorage.app-theme`，由设置页「外观」写入、`index.html` 首屏脚本提前应用。
- `AppShell` 顶栏「◐」按钮切换深浅模式（`<html class="dark">`，保存 `color-theme`，首次访问跟随系统 `prefers-color-scheme`）。
- `app.css` 提供外壳布局、可折叠侧栏、表格、弹窗、表单网格、仪表盘、报表、导入拖拽区与表单设计器等样式。
- 字体通过 Google Fonts 引入 `Inter`，离线环境会回退到系统无衬线字体。

## 5、功能清单

| 页面 | 路由 | 主要功能 | 后端接口 |
|---|---|---|---|
| 登录/忘记密码/重置密码 | `/sign-in`、`/forgot-password`、`/password-reset/:token` | 登录并进入工作区；发送重置请求；凭令牌设置新密码 | `POST /api/v1/sign-in`、`/request-password-reset`、`/reset-password` |
| 注册 | `/register` | 注册后自动登录并跳转新建组织 | `POST /api/v1/register`、`/sign-in` |
| 工作区选择/新建 | `/orgs`、`/orgs/new` | 展示可访问组织、创建组织 | `POST /api/v1/organizations` |
| 仪表盘 | `/o/:orgId` | KPI 卡片（车辆、待处理故障、未完成工单、到期提醒/续期）、车队状态条与图例、近 6 个月故障趋势、状态分布图、到期提醒/续期列表、近期故障、低库存、新手引导 | `GET /api/v1/dashboard` |
| 日历 | `/o/:orgId/calendar` | 聚合证件续期、保养提醒、检查任务并按日期分组展示 | `vehicle-renewals`、`service-reminders`、`inspection-assignments` |
| 报表 | `/o/:orgId/reports` | 维修保养、持有成本、燃油费用、司机花名册 4 类报表切换与 CSV 下载 | `GET /api/v1/reports/{kind}`、`GET /o/{orgId}/reports/{kind}.csv` |
| 车辆批量导入 | `/o/:orgId/vehicles/import` | 下载模板、点击/拖拽选择 CSV、上传并展示成功数量与逐行错误 | `GET /o/{orgId}/vehicles/import-template.csv`、`POST /api/v1/vehicles/import` |
| 通用资源列表/编辑 | `/o/:orgId/{path}`、`/new`、`/:id/edit` | 搜索、筛选、排序、分页、弹窗新增/编辑、删除确认 | 对应 JSON:API 资源 `/api/v1/{path}` |
| 通用资源详情 | `/o/:orgId/{path}/:id` | 字段详情展示、快速「标记完工/标记解决」、删除、关联记录 Tab（车辆→工单/故障/加油/续期/分配；工单/故障→关联记录） | `GET/PATCH/DELETE /api/v1/{path}/{id}`、关联资源列表 |
| 检查表单设计器 | `/o/:orgId/inspection-forms/:id/build` | 加载 `draft_schema`；字段面板拖拽或点击添加（文本/数字/复选框/下拉/照片/签名）；多分组、字段标签/必填/下拉选项编辑；表单标题与全局设置；保存草稿或发布 | `GET/PATCH /api/v1/inspection-form/{id}` |
| 通知 | `/o/:orgId/notifications` | 通知列表（复用通用列表页） | `GET /api/v1/notifications` |
| 设置 · 个人资料 | `/o/:orgId/settings`（`profile` 标签） | 账号概览卡片、基本资料/联系方式/居住地址编辑与重置 | `GET /api/v1/me`、`user-profiles` |
| 设置 · 组织 | `organization` 标签 / `organization-settings` | 组织概览（标识、类型、成员数、角色数等）与名称/币种/时区/单位制/日期格式设置 | `GET/PATCH /api/v1/organizations/{id}` |
| 设置 · 成员 | `users` 标签 / `users/:userId` | 成员列表（邮箱/用户名/状态）、点击「查看」弹出成员详情（账号信息、个人资料、已分配角色） | `GET /api/v1/members`、`GET /api/v1/members/{id}` |
| 设置 · 角色 | `roles` 标签 | 角色新增/编辑弹窗、删除（已分配成员时先确认并移除分配关系，系统角色不可删） | `role`、`user-role` 资源接口 |
| 设置 · 标签 | `tags` 标签 | 标签新增/编辑与删除 | `tag` 资源接口 |
| 设置 · 外观 | `appearance` 标签 | 三套配色主题卡片即时切换并持久化 | 仅浏览器本地存储 |
| 设置 · 账单 | `billing` 标签 / `/billing` | 可选模块占位说明 | — |
| 平台管理 | `/admin`、`/admin/:section` | 仅平台管理员可见，展示组织数量与组织列表 | `organization` 资源列表 |

### 5.1 侧栏导航分组（`NAV_GROUPS`）

- 总览：仪表盘、通知
- 知识库：知识库管理、文档管理、智能问答
- 车队管理：车辆档案、车辆批量导入、用车分配、证件续期、车辆分组
- 维修保养：维修工单、保养项目、保养分组、保养提醒、供应商
- 车辆检查：检查表单、检查记录、检查计划、任务分配
- 组织管理：设置（`settings` / `profile` / `organization-settings` / `billing` / `users` 等子路由统一高亮「设置」）

> 侧栏已精简：日历、报表、日常运营、备件库存分组未显示；对应页面路由与后端模块仍保留，可直接通过 URL 访问。

侧栏支持分组折叠/展开状态持久化、桌面端整体折叠（仅显示首字图标），以及窄屏抽屉模式；顶栏提供组织切换、通知入口、深浅色切换、账号入口与退出登录。

## 6、配置说明

| 配置 | 位置 | 说明 |
|---|---|---|
| 开发端口 | `vite.config.ts` | `server.port = 5173` |
| 开发代理 | `vite.config.ts` | `/api`、`/health` 及两类 CSV 路径 → `http://localhost:8080` |
| 构建输出 | `vite.config.ts` | `outDir = dist`，`sourcemap = false` |
| 代理目标（容器） | `nginx.conf` | `proxy_pass http://backend:8080`，透传 `Authorization`、`x-organization` |
| 页面标题 / favicon | `index.html` | 标题「车辆档案与资质管理系统」；`<link rel="icon" href="data:,">` 不显示标签页图标 |
| 环境变量 | — | 前端未使用 `import.meta.env` 变量，后端地址由开发代理或 Nginx 决定 |

## 7、测试与验证

- `npm run build`（`vue-tsc --noEmit && vite build`）通过：TypeScript 类型检查 + 生产构建，产物约 1.33 MB JS（gzip 约 451 KB）、24.6 KB CSS。
- 页面端到端验证需结合后端（`http://localhost:5173` + 后端 8080）手工进行；当前仓库未包含前端单元测试或 E2E 测试脚本。

## 8、已知限制与改进建议

1. **测试缺失**：无 Vitest / Playwright 用例，核心改动建议补充 `api/client.ts`、`stores/auth.ts` 与关键视图的测试。
2. **首屏包体**：ECharts 全量引入导致主包超过 500 KB，可按需引入 `echarts/core` 与具体图表类型。
3. **外部字体**：`Inter` 依赖 Google Fonts，内网/离线环境应改为本地托管或移除。
4. **关联下拉上限**：`lookups.ts` 与日历等页面固定按 `page[size]=100` 拉取，数据量超过 100 条时应改为带搜索的分页选择器。
5. **邀请页占位**：`/invitations/:token` 仅复用登录页展示，未实现邀请接受流程。
6. **表单设计器**：发布操作仅更新 `inspection-form.status` 与 `draft_schema`，未生成 `inspection-form-version` 版本快照；检查任务执行端页面未在本前端实现。
7. **权限控制粒度**：除平台管理页校验 `superAdmin` 外，其余页面主要依赖菜单展示与后端鉴权，路由层未按 `permissions` 做细粒度拦截。
8. **枚举硬编码**：车辆状态、工单状态、故障优先级等选项写死在 `api/resources.ts`，后端调整枚举时需同步修改。
9. **静态部署**：生产环境需保证 Nginx 对 `/api`、`/health` 与 CSV 路由的代理规则与 `nginx.conf` 一致，并开启 History 回退。

## 9、RAG 知识库页面

侧栏「知识库」分组的三项菜单各自对应独立页面，共用 `src/components/RagPageHeader.vue` 状态头与 `src/api/rag.ts` 请求工具：

- **知识库管理**（`knowledge-base` → `KnowledgeBaseView.vue`）：展示知识库列表（名称、说明、向量模型、维度、切片参数、状态、创建时间），支持新建（可配置切片长度与重叠）与删除（含向量与文档清理）；列表中的「文档」「问答」按钮跳转到对应独立页面并通过 `?kbId=` 预选知识库。
- **文档管理**（`rag-documents` → `RagDocumentsView.vue`）：选择知识库后上传 PDF/Word/Excel/HTML/Markdown/文本文件，展示索引状态、切片数、失败原因，支持重新索引与删除；处理中文档每 4 秒自动轮询状态。
- **智能问答**（`rag-chat` → `RagChatView.vue`）：选择知识库与会话，提交问题并展示回答及引用来源（文件名、相似度、内容片段），支持新建会话与历史消息回看。

页面顶部显示 Milvus、Embedding、DeepSeek 三项配置状态（`GET /api/v1/rag/status`）。所有请求经 `apiFetch` 自动携带 JWT 与 `x-organization` 组织头；`npm run build` 已通过。接口细节与环境变量见 `backend/README.md` 第 10 章。
