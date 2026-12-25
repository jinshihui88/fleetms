export interface JsonApiResource {
  type: string;
  id: string;
  attributes: Record<string, any>;
  relationships?: Record<string, { data: { type: string; id: string } | null }>;
}

export interface JsonApiDocument {
  data: JsonApiResource | JsonApiResource[] | null;
  meta?: Record<string, any>;
  included?: JsonApiResource[];
  errors?: Array<{ status: string; code?: string; detail: string }>;
}

export class ApiError extends Error {
  constructor(public status: number, public code: string, message: string) {
    super(message);
  }
}

const TOKEN_KEY = 'fleetms.token';
const ORG_KEY = 'fleetms.org';

export function getToken(): string | null { return localStorage.getItem(TOKEN_KEY); }
export function setToken(token: string | null): void {
  if (token) localStorage.setItem(TOKEN_KEY, token); else localStorage.removeItem(TOKEN_KEY);
}
export function getOrg(): string | null { return localStorage.getItem(ORG_KEY); }
export function setOrg(publicId: string | null): void {
  if (publicId) localStorage.setItem(ORG_KEY, publicId); else localStorage.removeItem(ORG_KEY);
}

export async function apiFetch<T = any>(path: string, options: RequestInit = {}): Promise<T> {
  const headers = new Headers(options.headers || {});
  const token = getToken();
  const org = getOrg();
  if (token) headers.set('Authorization', `Bearer ${token}`);
  if (org) headers.set('x-organization', org);
  if (options.body && !(options.body instanceof FormData) && !headers.has('Content-Type')) {
    headers.set('Content-Type', 'application/json');
  }
  headers.set('Accept', 'application/json');

  const res = await fetch(path, { ...options, headers });
  if (res.status === 204) return undefined as T;
  const contentType = res.headers.get('content-type') || '';
  const body = contentType.includes('json') ? await res.json() : await res.text();
  if (!res.ok) {
    const err = body?.errors?.[0];
    throw new ApiError(res.status, err?.code || 'HTTP_ERROR', err?.detail || `请求失败（${res.status}）`);
  }
  return body as T;
}

export function flatten(record: JsonApiResource): Record<string, any> {
  const row: Record<string, any> = { id: record.id, ...record.attributes };
  if (record.relationships) {
    for (const [name, rel] of Object.entries(record.relationships)) {
      const refId = rel?.data?.id ?? null;
      row[name] = refId;
      if (!name.endsWith('_id')) row[`${name}_id`] = refId;
    }
  }
  return row;
}

export async function listResources(
  type: string,
  params: Record<string, string | number | undefined> = {}
): Promise<{ rows: Record<string, any>[]; meta: Record<string, any> }> {
  const query = new URLSearchParams();
  Object.entries(params).forEach(([k, v]) => {
    if (v !== undefined && v !== null && String(v) !== '') query.set(k, String(v));
  });
  const qs = query.toString();
  const doc = await apiFetch<JsonApiDocument>(`/api/v1/${type}${qs ? '?' + qs : ''}`);
  const data = Array.isArray(doc.data) ? doc.data : [];
  return { rows: data.map(flatten), meta: doc.meta || {} };
}

export async function getResource(type: string, id: string): Promise<Record<string, any>> {
  const doc = await apiFetch<JsonApiDocument>(`/api/v1/${type}/${encodeURIComponent(id)}`);
  return flatten(doc.data as JsonApiResource);
}

export async function createResource(
  type: string,
  attributes: Record<string, any>,
  relationships: Record<string, any> = {}
): Promise<Record<string, any>> {
  const doc = await apiFetch<JsonApiDocument>(`/api/v1/${type}`, {
    method: 'POST',
    body: JSON.stringify({ data: { type, attributes, relationships } })
  });
  return flatten(doc.data as JsonApiResource);
}

export async function updateResource(
  type: string,
  id: string,
  attributes: Record<string, any>,
  relationships: Record<string, any> = {}
): Promise<Record<string, any>> {
  const doc = await apiFetch<JsonApiDocument>(`/api/v1/${type}/${encodeURIComponent(id)}`, {
    method: 'PATCH',
    body: JSON.stringify({ data: { type, id, attributes, relationships } })
  });
  return flatten(doc.data as JsonApiResource);
}

export async function deleteResource(type: string, id: string): Promise<void> {
  await apiFetch(`/api/v1/${type}/${encodeURIComponent(id)}`, { method: 'DELETE' });
}
