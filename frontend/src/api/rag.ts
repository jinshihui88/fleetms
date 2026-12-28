import { apiFetch } from './client';

export async function ragCall<T = any>(path: string, options: RequestInit = {}): Promise<T> {
  const res = await apiFetch<any>(`/api/v1/rag${path}`, options);
  return res.data as T;
}

export function ragStatusLabel(s: string): string {
  return ({
    pending: '等待索引', processing: '索引中', indexed: '已索引', failed: '索引失败',
    active: '正常', archived: '已归档'
  } as any)[s] || s;
}

export function ragStatusClass(s: string): string {
  return ({
    indexed: 'badge-success', failed: 'badge-danger', pending: 'badge-warning',
    processing: 'badge-info', active: 'badge-success'
  } as any)[s] || 'badge';
}

export function fmtRagDate(v: any): string {
  return v ? String(v).replace('T', ' ').slice(0, 19) : '';
}

export function citationsOf(msg: any): any[] {
  try {
    return typeof msg.citations === 'string' ? JSON.parse(msg.citations || '[]') : (msg.citations || []);
  } catch {
    return [];
  }
}
