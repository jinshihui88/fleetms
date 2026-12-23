<script setup lang="ts">
import { computed, onMounted, ref } from 'vue';
import { listResources } from '../api/client';
import AppShell from '../components/AppShell.vue';

const events = ref<Array<{ date: string; title: string; type: string; path: string }>>([]);
const error = ref('');
onMounted(async () => {
  try {
    const [renewals, reminders, assignments] = await Promise.all([
      listResources('vehicle-renewal', { 'page[size]': 100 }),
      listResources('service-reminder', { 'page[size]': 100 }),
      listResources('inspection-assignment', { 'page[size]': 100 })
    ]);
    events.value = [
      ...renewals.rows.filter(r => r.due_date).map(r => ({ date: String(r.due_date), title: `Renewal · ${r.vehicle_id || ''}`, type: 'Renewal', path: 'renewals' })),
      ...reminders.rows.filter(r => r.next_due_date).map(r => ({ date: String(r.next_due_date), title: `Service reminder · ${r.vehicle_id || ''}`, type: 'Service', path: 'service-reminders' })),
      ...assignments.rows.filter(r => r.due_on).map(r => ({ date: String(r.due_on), title: `Inspection assignment · ${r.vehicle_id || ''}`, type: 'Inspection', path: 'inspection-assignments' }))
    ].sort((a, b) => a.date.localeCompare(b.date));
  } catch (e: any) { error.value = e.message; }
});
const grouped = computed(() => events.value.reduce<Record<string, typeof events.value>>((acc, ev) => {
  (acc[ev.date] ||= []).push(ev);
  return acc;
}, {}));
</script>

<template>
  <AppShell>
    <div class="page-head"><div><h1>Calendar</h1><p>Upcoming renewals, service reminders and inspections</p></div></div>
    <div v-if="error" class="alert alert-error">{{ error }}</div>
    <div v-for="(items, date) in grouped" :key="date" class="card" style="margin-bottom:12px">
      <div class="card-header"><h3>{{ date }}</h3></div>
      <div v-for="(ev, i) in items" :key="i" class="list-row">
        <span>{{ ev.title }}</span><span class="badge badge-brand">{{ ev.type }}</span>
      </div>
    </div>
    <div v-if="!Object.keys(grouped).length && !error" class="card empty">No scheduled events.</div>
  </AppShell>
</template>
