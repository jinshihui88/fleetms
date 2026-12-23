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

export const RESOURCES: Record<string, ResourceConfig> = {
  vehicle: {
    type: 'vehicle', title: 'Vehicles', section: 'Fleet', path: 'vehicles',
    columns: ['name', 'license_plate', 'status', 'category', 'type', 'year', 'mileage'],
    search: ['name', 'license_plate', 'vin'],
    filters: [{ key: 'status', label: 'Status', options: ['Active', 'Maintenance', 'Out-of-Service', 'Inactive', 'Sold'] }],
    showLink: true,
    fields: [
      f('name', 'Name', 'text', { required: true }), f('license_plate', 'License plate'),
      f('status', 'Status', 'select', { options: ['Active', 'Maintenance', 'Out-of-Service', 'Inactive', 'Sold'] }),
      f('category', 'Category'), f('type', 'Type'), f('model_code', 'Model code'),
      f('year', 'Year', 'number'), f('mileage', 'Mileage', 'number'), f('hours', 'Hours', 'number'),
      f('color', 'Color'), f('vin', 'VIN'), f('chassis_number', 'Chassis number'),
      f('purchase_date', 'Purchase date', 'date'), f('purchase_price', 'Purchase price', 'number'),
      f('warranty_provider', 'Warranty provider'), f('warranty_expiration_date', 'Warranty expiry', 'date'),
      f('notes', 'Notes', 'textarea', { full: true })
    ]
  },
  'vehicle-group': {
    type: 'vehicle-group', title: 'Vehicle Groups', section: 'Fleet', path: 'vehicle-groups',
    columns: ['name', 'description'], search: ['name'],
    fields: [f('name', 'Name', 'text', { required: true }), f('description', 'Description', 'textarea', { full: true })]
  },
  'vehicle-assignment': {
    type: 'vehicle-assignment', title: 'Driver Assignments', section: 'Fleet', path: 'assignments',
    columns: ['vehicle_id', 'assignee_id', 'driver_id', 'start_datetime', 'end_datetime', 'start_mileage', 'end_mileage'],
    fields: [
      f('vehicle_id', 'Vehicle ID'), f('assignee_id', 'Assignee ID'), f('driver_id', 'Driver ID'),
      f('start_datetime', 'Start', 'datetime'), f('end_datetime', 'End', 'datetime'),
      f('start_mileage', 'Start mileage', 'number'), f('end_mileage', 'End mileage', 'number'),
      f('comments', 'Comments', 'textarea', { full: true })
    ]
  },
  'vehicle-renewal': {
    type: 'vehicle-renewal', title: 'Renewals', section: 'Fleet', path: 'renewals',
    columns: ['vehicle_id', 'renewal_type_id', 'due_date', 'recurrence_interval', 'notify_before', 'last_completed_date'],
    filters: [{ key: 'status', label: 'Status', options: ['Active', 'Completed'] }],
    fields: [
      f('vehicle_id', 'Vehicle ID'), f('renewal_type_id', 'Renewal type ID'),
      f('due_date', 'Due date', 'date', { required: true }),
      f('recurrence_interval', 'Recurrence interval', 'number'),
      f('recurrence_unit', 'Recurrence unit', 'select', { options: ['days', 'months', 'years'] }),
      f('notify_before', 'Notify before', 'number'),
      f('notify_before_unit', 'Notify before unit', 'select', { options: ['days', 'weeks', 'months'] }),
      f('last_completed_date', 'Last completed', 'date'),
      f('comments', 'Comments', 'textarea', { full: true })
    ]
  },
  'work-order': {
    type: 'work-order', title: 'Work Orders', section: 'Maintenance', path: 'work-orders',
    columns: ['work_order_number', 'vehicle_id', 'status', 'repair_category', 'mileage', 'issued_at', 'completed_at'],
    search: ['description', 'repair_category'],
    filters: [{ key: 'status', label: 'Status', options: ['Open', 'In Progress', 'Completed', 'Cancelled'] }],
    showLink: true,
    fields: [
      f('vehicle_id', 'Vehicle ID'), f('status', 'Status', 'select', { options: ['Open', 'In Progress', 'Completed', 'Cancelled'] }),
      f('repair_category', 'Repair category'), f('mileage', 'Mileage', 'number'), f('hours', 'Hours', 'number'),
      f('issued_at', 'Issued at', 'datetime'), f('started_at', 'Started at', 'datetime'),
      f('completed_at', 'Completed at', 'datetime'),
      f('description', 'Description', 'textarea', { full: true }),
      f('comments', 'Comments', 'textarea', { full: true })
    ]
  },
  'service-task': {
    type: 'service-task', title: 'Service Tasks', section: 'Maintenance', path: 'service-tasks',
    columns: ['name', 'description'], search: ['name'],
    fields: [f('name', 'Name', 'text', { required: true }), f('description', 'Description', 'textarea', { full: true })]
  },
  'service-group': {
    type: 'service-group', title: 'Service Groups', section: 'Maintenance', path: 'service-groups',
    columns: ['name', 'description'], search: ['name'],
    fields: [f('name', 'Name', 'text', { required: true }), f('description', 'Description', 'textarea', { full: true })]
  },
  'service-reminder': {
    type: 'service-reminder', title: 'Service Reminders', section: 'Maintenance', path: 'service-reminders',
    columns: ['vehicle_id', 'service_task_id', 'mileage_interval', 'time_interval', 'next_due_date', 'next_due_mileage'],
    fields: [
      f('vehicle_id', 'Vehicle ID'), f('service_task_id', 'Service task ID'),
      f('mileage_interval', 'Mileage interval', 'number'), f('time_interval', 'Time interval', 'number'),
      f('time_interval_unit', 'Time unit', 'select', { options: ['days', 'weeks', 'months', 'years'] }),
      f('next_due_date', 'Next due date', 'date'), f('next_due_mileage', 'Next due mileage', 'number'),
      f('last_completed_date', 'Last completed', 'date'), f('last_completed_mileage', 'Last completed mileage', 'number')
    ]
  },
  vendor: {
    type: 'vendor', title: 'Vendors', section: 'Maintenance', path: 'vendors',
    columns: ['name', 'contact_name', 'email', 'phone'], search: ['name', 'contact_name'],
    fields: [
      f('name', 'Name', 'text', { required: true }), f('contact_name', 'Contact name'),
      f('email', 'Email'), f('phone', 'Phone'), f('website', 'Website'),
      f('address', 'Address', 'textarea', { full: true }), f('notes', 'Notes', 'textarea', { full: true })
    ]
  },
  issue: {
    type: 'issue', title: 'Issues', section: 'Issues', path: 'issues',
    columns: ['issue_number', 'title', 'vehicle_id', 'priority', 'status', 'reported_at', 'due_date'],
    search: ['title', 'description'],
    filters: [
      { key: 'status', label: 'Status', options: ['Open', 'In Progress', 'Resolved', 'Closed'] },
      { key: 'priority', label: 'Priority', options: ['Low', 'Medium', 'High', 'Critical'] }
    ],
    showLink: true,
    fields: [
      f('title', 'Title', 'text', { required: true }), f('vehicle_id', 'Vehicle ID'),
      f('priority', 'Priority', 'select', { options: ['Low', 'Medium', 'High', 'Critical'] }),
      f('status', 'Status', 'select', { options: ['Open', 'In Progress', 'Resolved', 'Closed'] }),
      f('due_date', 'Due date', 'date'), f('mileage', 'Mileage', 'number'), f('hours', 'Hours', 'number'),
      f('description', 'Description', 'textarea', { full: true })
    ]
  },
  'inspection-form': {
    type: 'inspection-form', title: 'Inspection Forms', section: 'Inspections', path: 'inspection-forms',
    columns: ['title', 'status', 'description', 'inserted_at'], search: ['title'],
    showLink: true,
    fields: [
      f('title', 'Title', 'text', { required: true }),
      f('status', 'Status', 'select', { options: ['Draft', 'Published', 'Archived'] }),
      f('description', 'Description', 'textarea', { full: true })
    ]
  },
  'inspection-form-version': {
    type: 'inspection-form-version', title: 'Form Versions', section: 'Inspections', path: 'inspection-form-versions',
    columns: ['inspection_form_id', 'version_number', 'published_at'],
    fields: [f('inspection_form_id', 'Form ID'), f('version_number', 'Version', 'number'), f('published_at', 'Published at', 'datetime')]
  },
  inspection: {
    type: 'inspection', title: 'Inspections', section: 'Inspections', path: 'inspections',
    columns: ['vehicle_id', 'inspection_form_id', 'status', 'result', 'submitted_at'],
    filters: [{ key: 'status', label: 'Status', options: ['Submitted', 'Completed', 'Failed'] }],
    showLink: true,
    fields: [
      f('vehicle_id', 'Vehicle ID'), f('inspection_form_id', 'Inspection form ID'),
      f('result', 'Result', 'select', { options: ['Pass', 'Fail', 'Pass with issues'] }),
      f('status', 'Status', 'select', { options: ['Submitted', 'Completed', 'Failed'] }),
      f('submitted_at', 'Submitted at', 'datetime')
    ]
  },
  'inspection-assignment': {
    type: 'inspection-assignment', title: 'Inspection Assignments', section: 'Inspections', path: 'inspection-assignments',
    columns: ['inspection_form_id', 'vehicle_id', 'assigned_to_id', 'due_on', 'completed_at'],
    fields: [
      f('inspection_form_id', 'Form ID'), f('vehicle_id', 'Vehicle ID'), f('assigned_to_id', 'Assigned to ID'),
      f('schedule_id', 'Schedule ID'), f('due_on', 'Due on', 'date'), f('completed_at', 'Completed at', 'datetime')
    ]
  },
  'inspection-schedule': {
    type: 'inspection-schedule', title: 'Inspection Schedules', section: 'Inspections', path: 'inspection-schedules',
    columns: ['name', 'interval_days', 'start_date', 'active'], search: ['name'],
    fields: [
      f('name', 'Name', 'text', { required: true }), f('interval_days', 'Interval (days)', 'number'),
      f('start_date', 'Start date', 'date'), f('active', 'Active', 'checkbox'),
      f('inspection_form_id', 'Form ID'), f('vehicle_id', 'Vehicle ID'), f('assigned_to_id', 'Assigned to ID')
    ]
  },
  'fuel-entry': {
    type: 'fuel-entry', title: 'Fuel', section: 'Operations', path: 'fuel',
    columns: ['vehicle_id', 'refueled_at', 'odometer', 'quantity', 'cost', 'fuel_type', 'location'],
    search: ['location', 'notes'],
    fields: [
      f('vehicle_id', 'Vehicle ID'), f('refueled_at', 'Refueled at', 'datetime'),
      f('odometer', 'Odometer', 'number'), f('quantity', 'Quantity', 'number'), f('cost', 'Cost', 'number'),
      f('fuel_type', 'Fuel type', 'select', { options: ['Diesel', 'Petrol', 'Electric', 'Hybrid'] }),
      f('payment_method', 'Payment method'), f('location', 'Location'),
      f('notes', 'Notes', 'textarea', { full: true })
    ]
  },
  expense: {
    type: 'expense', title: 'Expenses', section: 'Operations', path: 'expenses',
    columns: ['expense_date', 'vehicle_id', 'category', 'amount', 'description'],
    search: ['description', 'category'],
    fields: [
      f('expense_date', 'Date', 'date', { required: true }), f('vehicle_id', 'Vehicle ID'),
      f('category', 'Category'), f('amount', 'Amount', 'number'), f('odometer', 'Odometer', 'number'),
      f('description', 'Description', 'textarea', { full: true })
    ]
  },
  driver: {
    type: 'driver', title: 'Drivers', section: 'Operations', path: 'drivers',
    columns: ['first_name', 'last_name', 'status', 'phone', 'license_number', 'license_expiry'],
    search: ['first_name', 'last_name', 'phone'],
    fields: [
      f('first_name', 'First name', 'text', { required: true }), f('last_name', 'Last name', 'text', { required: true }),
      f('status', 'Status', 'select', { options: ['Active', 'Inactive', 'On Leave'] }),
      f('phone', 'Phone'), f('email', 'Email'), f('license_number', 'License number'),
      f('license_class', 'License class'), f('license_expiry', 'License expiry', 'date'),
      f('notes', 'Notes', 'textarea', { full: true })
    ]
  },
  contact: {
    type: 'contact', title: 'Contacts', section: 'Operations', path: 'contacts',
    columns: ['name', 'company', 'contact_type', 'phone', 'email'], search: ['name', 'company'],
    fields: [
      f('name', 'Name', 'text', { required: true }), f('company', 'Company'), f('title', 'Title'),
      f('contact_type', 'Type'), f('phone', 'Phone'), f('email', 'Email'),
      f('notes', 'Notes', 'textarea', { full: true })
    ]
  },
  part: {
    type: 'part', title: 'Parts', section: 'Inventory', path: 'parts',
    columns: ['name', 'part_number', 'unit_cost', 'unit_measurement', 'quantity_threshold', 'track_inventory'],
    search: ['name', 'part_number'],
    fields: [
      f('name', 'Name', 'text', { required: true }), f('part_number', 'Part number'),
      f('oem_part_number', 'OEM number'), f('unit_cost', 'Unit cost', 'number'),
      f('unit_measurement', 'Unit'), f('manufacturer', 'Manufacturer'),
      f('track_inventory', 'Track inventory', 'checkbox'), f('quantity_threshold', 'Low-stock threshold', 'number'),
      f('description', 'Description', 'textarea', { full: true })
    ]
  },
  'part-stock': {
    type: 'part-stock', title: 'Part Stock', section: 'Inventory', path: 'part-stock',
    columns: ['part_id', 'inventory_location_id', 'quantity'],
    fields: [f('part_id', 'Part ID'), f('inventory_location_id', 'Location ID'), f('quantity', 'Quantity', 'number')]
  },
  'inventory-location': {
    type: 'inventory-location', title: 'Inventory Locations', section: 'Inventory', path: 'inventory-locations',
    columns: ['name', 'description'], search: ['name'],
    fields: [f('name', 'Name', 'text', { required: true }), f('description', 'Description', 'textarea', { full: true })]
  },
  tag: {
    type: 'tag', title: 'Tags', section: 'Settings', path: 'tags',
    columns: ['name', 'color'], search: ['name'],
    fields: [f('name', 'Name', 'text', { required: true }), f('color', 'Color')]
  },
  notification: {
    type: 'notification', title: 'Notifications', section: 'Workspace', path: 'notifications',
    columns: ['type', 'title', 'body', 'read_at', 'inserted_at'], search: ['title', 'body'],
    fields: [f('title', 'Title'), f('body', 'Body', 'textarea', { full: true }), f('path', 'Path')]
  },
  role: {
    type: 'role', title: 'Roles', section: 'Settings', path: 'roles',
    columns: ['name', 'description', 'is_system'], search: ['name'],
    fields: [f('name', 'Name', 'text', { required: true }), f('description', 'Description', 'textarea', { full: true }), f('is_system', 'System', 'checkbox')]
  },
  permission: {
    type: 'permission', title: 'Permissions', section: 'Settings', path: 'permissions',
    columns: ['name', 'label', 'active'], search: ['name', 'label'],
    fields: [f('name', 'Name'), f('label', 'Label'), f('active', 'Active', 'checkbox')]
  },
  'user-role': {
    type: 'user-role', title: 'User Roles', section: 'Settings', path: 'user-roles',
    columns: ['user_id', 'role_id'],
    fields: [f('user_id', 'User ID'), f('role_id', 'Role ID')]
  },
  'user-profile': {
    type: 'user-profile', title: 'User Profiles', section: 'Settings', path: 'user-profiles',
    columns: ['user_id', 'first_name', 'last_name', 'phone_number'],
    fields: [
      f('user_id', 'User ID'), f('first_name', 'First name'), f('last_name', 'Last name'),
      f('phone_number', 'Phone'), f('address', 'Address', 'textarea', { full: true })
    ]
  },
  organization: {
    type: 'organization', title: 'Organizations', section: 'Workspace', path: 'organizations',
    columns: ['name', 'public_id', 'currency', 'timezone', 'status'], search: ['name', 'public_id'],
    fields: [
      f('name', 'Name', 'text', { required: true }), f('public_id', 'Public ID'),
      f('currency', 'Currency'), f('unit_system', 'Unit system'), f('timezone', 'Timezone'),
      f('date_format', 'Date format')
    ]
  }
};

export const NAV_GROUPS: Array<{ title: string; items: Array<{ label: string; path: string }> }> = [
  { title: 'Overview', items: [
    { label: 'Dashboard', path: '' },
    { label: 'Calendar', path: 'calendar' },
    { label: 'Notifications', path: 'notifications' },
    { label: 'Reports', path: 'reports' }
  ]},
  { title: 'Fleet', items: [
    { label: 'Vehicles', path: 'vehicles' },
    { label: 'Bulk Import', path: 'vehicles/import' },
    { label: 'Assignments', path: 'assignments' },
    { label: 'Renewals', path: 'renewals' },
    { label: 'Vehicle Groups', path: 'vehicle-groups' }
  ]},
  { title: 'Maintenance', items: [
    { label: 'Work Orders', path: 'work-orders' },
    { label: 'Service Tasks', path: 'service-tasks' },
    { label: 'Service Groups', path: 'service-groups' },
    { label: 'Service Reminders', path: 'service-reminders' },
    { label: 'Vendors', path: 'vendors' }
  ]},
  { title: 'Inspections', items: [
    { label: 'Inspection Forms', path: 'inspection-forms' },
    { label: 'Inspections', path: 'inspections' },
    { label: 'Schedules', path: 'inspection-schedules' },
    { label: 'Assignments', path: 'inspection-assignments' }
  ]},
  { title: 'Operations', items: [
    { label: 'Issues', path: 'issues' },
    { label: 'Fuel', path: 'fuel' },
    { label: 'Expenses', path: 'expenses' },
    { label: 'Drivers', path: 'drivers' },
    { label: 'Contacts', path: 'contacts' }
  ]},
  { title: 'Inventory', items: [
    { label: 'Parts', path: 'parts' },
    { label: 'Part Stock', path: 'part-stock' },
    { label: 'Locations', path: 'inventory-locations' }
  ]},
  { title: 'Organization', items: [
    { label: 'Users & Roles', path: 'users' },
    { label: 'Roles', path: 'roles' },
    { label: 'Tags', path: 'tags' },
    { label: 'Settings', path: 'settings' },
    { label: 'Organization Settings', path: 'organization-settings' },
    { label: 'Billing', path: 'billing' }
  ]}
];
