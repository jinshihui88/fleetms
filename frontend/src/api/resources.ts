export interface FieldDef {
  key: string;
  label: string;
  type?: 'text' | 'textarea' | 'number' | 'date' | 'datetime' | 'select' | 'checkbox';
  options?: string[];
  required?: boolean;
  full?: boolean;
}

export interface ResourceConfig {
  type: string;
  title: string;
  section: string;
  path: string;
  columns: string[];
  fields: FieldDef[];
  search?: string[];
  filters?: Array<{ key: string; label: string; options: string[] }>;
  showLink?: boolean;
}

const f = (key: string, label: string, type: FieldDef['type'] = 'text', extra: Partial<FieldDef> = {}): FieldDef =>
  ({ key, label, type, ...extra });

const VEHICLE_STATUS = ['在用', '维保中', '停运', '闲置', '已售'];
const WORK_ORDER_STATUS = ['待处理', '处理中', '已完成', '已取消'];
const ISSUE_STATUS = ['待处理', '处理中', '已解决', '已关闭'];
const ISSUE_PRIORITY = ['低', '中', '高', '紧急'];
const INSPECTION_STATUS = ['已提交', '已完成', '未通过'];
const INSPECTION_RESULT = ['通过', '未通过', '带问题通过'];
const FUEL_TYPES = ['柴油', '汽油', '纯电', '混合动力'];
const DRIVER_STATUS = ['在职', '停用', '休假'];

export const RESOURCES: Record<string, ResourceConfig> = {
  vehicle: {
    type: 'vehicle', title: '车辆', section: '车队管理', path: 'vehicles',
    columns: ['name', 'license_plate', 'status', 'category', 'type', 'year', 'mileage'],
    search: ['name', 'license_plate', 'vin'],
    filters: [{ key: 'status', label: '状态', options: VEHICLE_STATUS }],
    showLink: true,
    fields: [
      f('name', '车辆名称', 'text', { required: true }), f('license_plate', '车牌号'),
      f('status', '状态', 'select', { options: VEHICLE_STATUS }),
      f('category', '车辆类别'), f('type', '载重类型'), f('model_code', '型号代码'),
      f('year', '出厂年份', 'number'), f('mileage', '里程（公里）', 'number'), f('hours', '工时（小时）', 'number'),
      f('color', '颜色'), f('vin', '车架号 VIN'), f('chassis_number', '底盘号'),
      f('purchase_date', '购置日期', 'date'), f('purchase_price', '购置价格', 'number'),
      f('warranty_provider', '质保服务商'), f('warranty_expiration_date', '质保到期日', 'date'),
      f('notes', '备注', 'textarea', { full: true })
    ]
  },
  'vehicle-group': {
    type: 'vehicle-group', title: '车辆分组', section: '车队管理', path: 'vehicle-groups',
    columns: ['name', 'description'], search: ['name'],
    fields: [f('name', '分组名称', 'text', { required: true }), f('description', '说明', 'textarea', { full: true })]
  },
  'vehicle-assignment': {
    type: 'vehicle-assignment', title: '用车分配', section: '车队管理', path: 'assignments',
    columns: ['vehicle_id', 'assignee_id', 'driver_id', 'start_datetime', 'end_datetime', 'start_mileage', 'end_mileage'],
    fields: [
      f('vehicle_id', '车辆 ID'), f('assignee_id', '分配人 ID'), f('driver_id', '司机 ID'),
      f('start_datetime', '开始时间', 'datetime'), f('end_datetime', '结束时间', 'datetime'),
      f('start_mileage', '起始里程', 'number'), f('end_mileage', '结束里程', 'number'),
      f('comments', '备注', 'textarea', { full: true })
    ]
  },
  'vehicle-renewal': {
    type: 'vehicle-renewal', title: '证件续期', section: '车队管理', path: 'renewals',
    columns: ['vehicle_id', 'renewal_type_id', 'due_date', 'recurrence_interval', 'notify_before', 'last_completed_date'],
    filters: [{ key: 'status', label: '状态', options: ['有效', '已完成'] }],
    fields: [
      f('vehicle_id', '车辆 ID'), f('renewal_type_id', '续期类型 ID'),
      f('due_date', '到期日期', 'date', { required: true }),
      f('recurrence_interval', '重复周期', 'number'),
      f('recurrence_unit', '重复周期单位', 'select', { options: ['天', '月', '年'] }),
      f('notify_before', '提前通知', 'number'),
      f('notify_before_unit', '提前通知单位', 'select', { options: ['天', '周', '月'] }),
      f('last_completed_date', '上次完成日期', 'date'),
      f('comments', '备注', 'textarea', { full: true })
    ]
  },
  'work-order': {
    type: 'work-order', title: '维修工单', section: '维修保养', path: 'work-orders',
    columns: ['work_order_number', 'vehicle_id', 'status', 'repair_category', 'mileage', 'issued_at', 'completed_at'],
    search: ['description', 'repair_category'],
    filters: [{ key: 'status', label: '状态', options: WORK_ORDER_STATUS }],
    showLink: true,
    fields: [
      f('vehicle_id', '车辆 ID'), f('status', '状态', 'select', { options: WORK_ORDER_STATUS }),
      f('repair_category', '维修类别'), f('mileage', '里程（公里）', 'number'), f('hours', '工时（小时）', 'number'),
      f('issued_at', '派单时间', 'datetime'), f('started_at', '开始时间', 'datetime'),
      f('completed_at', '完工时间', 'datetime'),
      f('description', '维修说明', 'textarea', { full: true }),
      f('comments', '备注', 'textarea', { full: true })
    ]
  },
  'service-task': {
    type: 'service-task', title: '保养项目', section: '维修保养', path: 'service-tasks',
    columns: ['name', 'description'], search: ['name'],
    fields: [f('name', '项目名称', 'text', { required: true }), f('description', '说明', 'textarea', { full: true })]
  },
  'service-group': {
    type: 'service-group', title: '保养分组', section: '维修保养', path: 'service-groups',
    columns: ['name', 'description'], search: ['name'],
    fields: [f('name', '分组名称', 'text', { required: true }), f('description', '说明', 'textarea', { full: true })]
  },
  'service-reminder': {
    type: 'service-reminder', title: '保养提醒', section: '维修保养', path: 'service-reminders',
    columns: ['vehicle_id', 'service_task_id', 'mileage_interval', 'time_interval', 'next_due_date', 'next_due_mileage'],
    fields: [
      f('vehicle_id', '车辆 ID'), f('service_task_id', '保养项目 ID'),
      f('mileage_interval', '里程间隔', 'number'), f('time_interval', '时间间隔', 'number'),
      f('time_interval_unit', '时间单位', 'select', { options: ['天', '周', '月', '年'] }),
      f('next_due_date', '下次到期日', 'date'), f('next_due_mileage', '下次到期里程', 'number'),
      f('last_completed_date', '上次完成日期', 'date'), f('last_completed_mileage', '上次完成里程', 'number')
    ]
  },
  vendor: {
    type: 'vendor', title: '供应商', section: '维修保养', path: 'vendors',
    columns: ['name', 'contact_name', 'email', 'phone'], search: ['name', 'contact_name'],
    fields: [
      f('name', '供应商名称', 'text', { required: true }), f('contact_name', '联系人'),
      f('email', '邮箱'), f('phone', '电话'), f('website', '网址'),
      f('address', '地址', 'textarea', { full: true }), f('notes', '备注', 'textarea', { full: true })
    ]
  },
  issue: {
    type: 'issue', title: '故障报修', section: '故障管理', path: 'issues',
    columns: ['issue_number', 'title', 'vehicle_id', 'priority', 'status', 'reported_at', 'due_date'],
    search: ['title', 'description'],
    filters: [
      { key: 'status', label: '状态', options: ISSUE_STATUS },
      { key: 'priority', label: '优先级', options: ISSUE_PRIORITY }
    ],
    showLink: true,
    fields: [
      f('title', '故障标题', 'text', { required: true }), f('vehicle_id', '车辆 ID'),
      f('priority', '优先级', 'select', { options: ISSUE_PRIORITY }),
      f('status', '状态', 'select', { options: ISSUE_STATUS }),
      f('due_date', '截止日期', 'date'), f('mileage', '里程（公里）', 'number'), f('hours', '工时（小时）', 'number'),
      f('description', '故障描述', 'textarea', { full: true })
    ]
  },
  'inspection-form': {
    type: 'inspection-form', title: '检查表单', section: '车辆检查', path: 'inspection-forms',
    columns: ['title', 'status', 'description', 'inserted_at'], search: ['title'],
    showLink: true,
    fields: [
      f('title', '表单标题', 'text', { required: true }),
      f('status', '状态', 'select', { options: ['草稿', '已发布', '已归档'] }),
      f('description', '说明', 'textarea', { full: true })
    ]
  },
  'inspection-form-version': {
    type: 'inspection-form-version', title: '表单版本', section: '车辆检查', path: 'inspection-form-versions',
    columns: ['inspection_form_id', 'version_number', 'published_at'],
    fields: [f('inspection_form_id', '表单 ID'), f('version_number', '版本号', 'number'), f('published_at', '发布时间', 'datetime')]
  },
  inspection: {
    type: 'inspection', title: '检查记录', section: '车辆检查', path: 'inspections',
    columns: ['vehicle_id', 'inspection_form_id', 'status', 'result', 'submitted_at'],
    filters: [{ key: 'status', label: '状态', options: INSPECTION_STATUS }],
    showLink: true,
    fields: [
      f('vehicle_id', '车辆 ID'), f('inspection_form_id', '检查表单 ID'),
      f('result', '检查结果', 'select', { options: INSPECTION_RESULT }),
      f('status', '状态', 'select', { options: INSPECTION_STATUS }),
      f('submitted_at', '提交时间', 'datetime')
    ]
  },
  'inspection-assignment': {
    type: 'inspection-assignment', title: '检查任务分配', section: '车辆检查', path: 'inspection-assignments',
    columns: ['inspection_form_id', 'vehicle_id', 'assigned_to_id', 'due_on', 'completed_at'],
    fields: [
      f('inspection_form_id', '表单 ID'), f('vehicle_id', '车辆 ID'), f('assigned_to_id', '负责人 ID'),
      f('schedule_id', '计划 ID'), f('due_on', '截止日期', 'date'), f('completed_at', '完成时间', 'datetime')
    ]
  },
  'inspection-schedule': {
    type: 'inspection-schedule', title: '检查计划', section: '车辆检查', path: 'inspection-schedules',
    columns: ['name', 'interval_days', 'start_date', 'active'], search: ['name'],
    fields: [
      f('name', '计划名称', 'text', { required: true }), f('interval_days', '间隔天数', 'number'),
      f('start_date', '开始日期', 'date'), f('active', '启用', 'checkbox'),
      f('inspection_form_id', '表单 ID'), f('vehicle_id', '车辆 ID'), f('assigned_to_id', '负责人 ID')
    ]
  },
  'fuel-entry': {
    type: 'fuel-entry', title: '加油记录', section: '日常运营', path: 'fuel',
    columns: ['vehicle_id', 'refueled_at', 'odometer', 'quantity', 'cost', 'fuel_type', 'location'],
    search: ['location', 'notes'],
    fields: [
      f('vehicle_id', '车辆 ID'), f('refueled_at', '加油时间', 'datetime'),
      f('odometer', '里程表读数', 'number'), f('quantity', '加油量（升）', 'number'), f('cost', '费用', 'number'),
      f('fuel_type', '燃油类型', 'select', { options: FUEL_TYPES }),
      f('payment_method', '支付方式'), f('location', '加油地点'),
      f('notes', '备注', 'textarea', { full: true })
    ]
  },
  expense: {
    type: 'expense', title: '费用记录', section: '日常运营', path: 'expenses',
    columns: ['expense_date', 'vehicle_id', 'category', 'amount', 'description'],
    search: ['description', 'category'],
    fields: [
      f('expense_date', '发生日期', 'date', { required: true }), f('vehicle_id', '车辆 ID'),
      f('category', '费用类别'), f('amount', '金额', 'number'), f('odometer', '里程表读数', 'number'),
      f('description', '说明', 'textarea', { full: true })
    ]
  },
  driver: {
    type: 'driver', title: '司机', section: '日常运营', path: 'drivers',
    columns: ['first_name', 'last_name', 'status', 'phone', 'license_number', 'license_expiry'],
    search: ['first_name', 'last_name', 'phone'],
    fields: [
      f('first_name', '姓', 'text', { required: true }), f('last_name', '名', 'text', { required: true }),
      f('status', '状态', 'select', { options: DRIVER_STATUS }),
      f('phone', '电话'), f('email', '邮箱'), f('license_number', '驾驶证号'),
      f('license_class', '准驾车型'), f('license_expiry', '驾驶证到期日', 'date'),
      f('notes', '备注', 'textarea', { full: true })
    ]
  },
  contact: {
    type: 'contact', title: '联系人', section: '日常运营', path: 'contacts',
    columns: ['name', 'company', 'contact_type', 'phone', 'email'], search: ['name', 'company'],
    fields: [
      f('name', '姓名', 'text', { required: true }), f('company', '公司'), f('title', '职务'),
      f('contact_type', '类型'), f('phone', '电话'), f('email', '邮箱'),
      f('notes', '备注', 'textarea', { full: true })
    ]
  },
  part: {
    type: 'part', title: '备件', section: '备件库存', path: 'parts',
    columns: ['name', 'part_number', 'unit_cost', 'unit_measurement', 'quantity_threshold', 'track_inventory'],
    search: ['name', 'part_number'],
    fields: [
      f('name', '备件名称', 'text', { required: true }), f('part_number', '备件编号'),
      f('oem_part_number', '原厂编号'), f('unit_cost', '单价', 'number'),
      f('unit_measurement', '计量单位'), f('manufacturer', '制造商'),
      f('track_inventory', '启用库存管理', 'checkbox'), f('quantity_threshold', '低库存阈值', 'number'),
      f('description', '说明', 'textarea', { full: true })
    ]
  },
  'part-stock': {
    type: 'part-stock', title: '备件库存', section: '备件库存', path: 'part-stock',
    columns: ['part_id', 'inventory_location_id', 'quantity'],
    fields: [f('part_id', '备件 ID'), f('inventory_location_id', '仓库 ID'), f('quantity', '库存数量', 'number')]
  },
  'inventory-location': {
    type: 'inventory-location', title: '仓库位置', section: '备件库存', path: 'inventory-locations',
    columns: ['name', 'description'], search: ['name'],
    fields: [f('name', '仓库名称', 'text', { required: true }), f('description', '说明', 'textarea', { full: true })]
  },
  tag: {
    type: 'tag', title: '标签', section: '系统设置', path: 'tags',
    columns: ['name', 'color'], search: ['name'],
    fields: [f('name', '标签名称', 'text', { required: true }), f('color', '颜色')]
  },
  notification: {
    type: 'notification', title: '通知', section: '工作区', path: 'notifications',
    columns: ['type', 'title', 'body', 'read_at', 'inserted_at'], search: ['title', 'body'],
    fields: [f('title', '标题'), f('body', '内容', 'textarea', { full: true }), f('path', '跳转路径')]
  },
  role: {
    type: 'role', title: '角色', section: '系统设置', path: 'roles',
    columns: ['name', 'description', 'is_system'], search: ['name'],
    fields: [f('name', '角色名称', 'text', { required: true }), f('description', '说明', 'textarea', { full: true }), f('is_system', '系统角色', 'checkbox')]
  },
  permission: {
    type: 'permission', title: '权限', section: '系统设置', path: 'permissions',
    columns: ['name', 'label', 'active'], search: ['name', 'label'],
    fields: [f('name', '权限编码'), f('label', '权限名称'), f('active', '启用', 'checkbox')]
  },
  'user-role': {
    type: 'user-role', title: '用户角色', section: '系统设置', path: 'user-roles',
    columns: ['user_id', 'role_id'],
    fields: [f('user_id', '用户 ID'), f('role_id', '角色 ID')]
  },
  'user-profile': {
    type: 'user-profile', title: '用户资料', section: '系统设置', path: 'user-profiles',
    columns: ['user_id', 'first_name', 'last_name', 'phone_number'],
    fields: [
      f('user_id', '用户 ID'), f('first_name', '姓'), f('last_name', '名'),
      f('phone_number', '电话'), f('address', '地址', 'textarea', { full: true })
    ]
  },
  organization: {
    type: 'organization', title: '组织', section: '工作区', path: 'organizations',
    columns: ['name', 'public_id', 'currency', 'timezone', 'status'], search: ['name', 'public_id'],
    fields: [
      f('name', '组织名称', 'text', { required: true }), f('public_id', '组织标识'),
      f('currency', '币种'), f('unit_system', '单位制'), f('timezone', '时区'),
      f('date_format', '日期格式')
    ]
  }
};

export const NAV_GROUPS: Array<{ title: string; items: Array<{ label: string; path: string }> }> = [
  { title: '总览', items: [
    { label: '仪表盘', path: '' },
    { label: '日历', path: 'calendar' },
    { label: '通知', path: 'notifications' },
    { label: '报表', path: 'reports' }
  ]},
  { title: '车队管理', items: [
    { label: '车辆', path: 'vehicles' },
    { label: '批量导入', path: 'vehicles/import' },
    { label: '用车分配', path: 'assignments' },
    { label: '证件续期', path: 'renewals' },
    { label: '车辆分组', path: 'vehicle-groups' }
  ]},
  { title: '维修保养', items: [
    { label: '维修工单', path: 'work-orders' },
    { label: '保养项目', path: 'service-tasks' },
    { label: '保养分组', path: 'service-groups' },
    { label: '保养提醒', path: 'service-reminders' },
    { label: '供应商', path: 'vendors' }
  ]},
  { title: '车辆检查', items: [
    { label: '检查表单', path: 'inspection-forms' },
    { label: '检查记录', path: 'inspections' },
    { label: '检查计划', path: 'inspection-schedules' },
    { label: '任务分配', path: 'inspection-assignments' }
  ]},
  { title: '日常运营', items: [
    { label: '故障报修', path: 'issues' },
    { label: '加油记录', path: 'fuel' },
    { label: '费用记录', path: 'expenses' },
    { label: '司机', path: 'drivers' },
    { label: '联系人', path: 'contacts' }
  ]},
  { title: '备件库存', items: [
    { label: '备件', path: 'parts' },
    { label: '库存数量', path: 'part-stock' },
    { label: '仓库位置', path: 'inventory-locations' }
  ]},
  { title: '组织管理', items: [
    { label: '用户与角色', path: 'users' },
    { label: '角色', path: 'roles' },
    { label: '标签', path: 'tags' },
    { label: '设置', path: 'settings' },
    { label: '组织设置', path: 'organization-settings' },
    { label: '账单', path: 'billing' }
  ]}
];
