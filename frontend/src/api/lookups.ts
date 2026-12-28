import { apiFetch } from './client';

interface LookupSource {
  path: string;
  label: (attrs: Record<string, any>) => string;
  key?: (attrs: Record<string, any>) => string;
}

const USER_SOURCE: LookupSource = {
  path: '/api/v1/members',
  key: a => a.user_id || '',
  label: a => a.username || a.email || ''
};

const SOURCES: Record<string, LookupSource> = {
  vehicle_id: { path: '/api/v1/vehicles', label: a => a.name || a.license_plate || '' },
  driver_id: { path: '/api/v1/drivers', label: a => [a.first_name, a.last_name].filter(Boolean).join('') },
  vehicle_group_id: { path: '/api/v1/vehicle-groups', label: a => a.name || '' },
  renewal_type_id: { path: '/api/v1/renewal-types', label: a => a.name || '' },
  service_task_id: { path: '/api/v1/service-tasks', label: a => a.name || '' },
  service_group_id: { path: '/api/v1/service-groups', label: a => a.name || '' },
  vendor_id: { path: '/api/v1/vendors', label: a => a.name || '' },
  part_id: { path: '/api/v1/parts', label: a => a.name || '' },
  inventory_location_id: { path: '/api/v1/inventory-locations', label: a => a.name || '' },
  inspection_form_id: { path: '/api/v1/inspection-forms', label: a => a.title || a.name || '' },
  inspection_id: { path: '/api/v1/inspections', label: a => a.result || a.status || '' },
  schedule_id: { path: '/api/v1/inspection-schedules', label: a => a.name || '' },
  role_id: { path: '/api/v1/roles', label: a => a.name || '' },
  tag_id: { path: '/api/v1/tags', label: a => a.name || '' },
  user_id: USER_SOURCE,
  assignee_id: USER_SOURCE,
  assigned_to_id: USER_SOURCE,
  issued_by_id: USER_SOURCE,
  reported_by_id: USER_SOURCE,
  submitted_by_id: USER_SOURCE,
  published_by_id: USER_SOURCE,
  refueled_by_id: USER_SOURCE,
  recipient_id: USER_SOURCE,
  actor_id: USER_SOURCE
};

const pending = new Map<string, Promise<Map<string, string>>>();
const resolved = new Map<string, Map<string, string>>();

function loadByPath(path: string, source: LookupSource): Promise<Map<string, string>> {
  const existing = pending.get(path);
  if (existing) return existing;
  const query = new URLSearchParams({ 'page[size]': '100' }).toString();
  const promise = apiFetch<any>(`${path}?${query}`)
    .then((doc: any) => {
      const map = new Map<string, string>();
      const data = Array.isArray(doc?.data) ? doc.data : [];
      for (const item of data) {
        const attrs = item.attributes || {};
        const text = source.label(attrs);
        const key = source.key ? source.key(attrs) : String(item.id);
        if (key && text) map.set(key, text);
      }
      resolved.set(path, map);
      return map;
    })
    .catch(() => {
      pending.delete(path);
      return new Map<string, string>();
    });
  pending.set(path, promise);
  return promise;
}

/** 按列按需加载 ID→名称映射，供列表与关联展示使用。 */
export async function ensureLookups(columns: string[]): Promise<void> {
  const byPath = new Map<string, LookupSource>();
  for (const col of columns) {
    const src = SOURCES[col];
    if (src) byPath.set(src.path, src);
  }
  await Promise.all([...byPath].map(([path, source]) => loadByPath(path, source)));
}

export function lookupName(column: string, value: any): string | undefined {
  const src = SOURCES[column];
  if (!src || value === null || value === undefined || value === '') return undefined;
  return resolved.get(src.path)?.get(String(value));
}


export interface LookupOption {
  id: string;
  label: string;
}

const optionCache = new Map<string, LookupOption[]>();

/** 按外键列加载下拉选项（ID + 名称），供表单选择关联记录使用。 */
export async function loadLookupOptions(column: string): Promise<LookupOption[]> {
  const src = SOURCES[column];
  if (!src) return [];
  const cached = optionCache.get(src.path);
  if (cached) return cached;
  const query = new URLSearchParams({ 'page[size]': '100' }).toString();
  try {
    const doc = await apiFetch<any>(`${src.path}?${query}`);
    const data = Array.isArray(doc?.data) ? doc.data : [];
    const options: LookupOption[] = [];
    for (const item of data) {
      const attrs = item.attributes || {};
      const label = src.label(attrs);
      const key = src.key ? src.key(attrs) : String(item.id);
      if (key && label) options.push({ id: String(key), label });
    }
    optionCache.set(src.path, options);
    return options;
  } catch {
    return [];
  }
}
