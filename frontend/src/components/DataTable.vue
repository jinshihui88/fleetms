<script setup lang="ts">
defineProps<{
  rows: Record<string, any>[];
  columns: string[];
  basePath?: string;
  idKey?: string;
  emptyText?: string;
}>();
const emit = defineEmits<{ (e: 'sort', key: string): void; (e: 'open', row: Record<string, any>): void }>();

function label(key: string): string {
  return key.replace(/_/g, ' ').replace(/\b\w/g, c => c.toUpperCase());
}
function display(value: any): string {
  if (value === null || value === undefined || value === '') return '—';
  if (typeof value === 'boolean') return value ? 'Yes' : 'No';
  if (typeof value === 'number') return Number.isInteger(value) ? String(value) : value.toFixed(2);
  if (typeof value === 'string' && /^\d{4}-\d{2}-\d{2}T/.test(value)) return value.slice(0, 16).replace('T', ' ');
  return String(value);
}
function badgeClass(value: any): string {
  const s = String(value || '').toLowerCase();
  if (['active', 'completed', 'pass', 'resolved', 'open'].includes(s)) return 'badge badge-success';
  if (['maintenance', 'in progress', 'warning', 'high', 'medium'].includes(s)) return 'badge badge-warning';
  if (['out-of-service', 'critical', 'failed', 'cancelled', 'closed'].includes(s)) return 'badge badge-danger';
  if (['sold', 'inactive'].includes(s)) return 'badge';
  return 'badge badge-info';
}
</script>

<template>
  <div class="table-wrap">
    <table class="data-table">
      <thead>
        <tr>
          <th v-for="col in columns" :key="col" class="sortable" @click="emit('sort', col)">
            {{ label(col) }} <span style="opacity:.4">↕</span>
          </th>
          <th style="text-align:right">Actions</th>
        </tr>
      </thead>
      <tbody>
        <tr v-for="row in rows" :key="row[idKey || 'id']">
          <td v-for="col in columns" :key="col">
            <span v-if="['status', 'priority', 'result'].includes(col)" :class="badgeClass(row[col])">{{ display(row[col]) }}</span>
            <router-link v-else-if="col === 'name' && basePath" :to="`${basePath}/${row[idKey || 'id']}`">{{ display(row[col]) }}</router-link>
            <span v-else>{{ display(row[col]) }}</span>
          </td>
          <td class="actions">
            <button class="btn btn-sm btn-ghost" @click="emit('open', row)">View</button>
            <router-link v-if="basePath" class="btn btn-sm btn-ghost" :to="`${basePath}/${row[idKey || 'id']}/edit`">Edit</router-link>
          </td>
        </tr>
        <tr v-if="!rows.length"><td :colspan="columns.length + 1" class="empty">{{ emptyText || 'No records found.' }}</td></tr>
      </tbody>
    </table>
  </div>
</template>
