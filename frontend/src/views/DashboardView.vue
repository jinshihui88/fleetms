<script setup lang="ts">
import { computed, onMounted, ref } from 'vue';
import { useRoute } from 'vue-router';
import { apiFetch } from '../api/client';
import AppShell from '../components/AppShell.vue';
import ChartPanel from '../components/ChartPanel.vue';

const route = useRoute();
const orgId = computed(() => String(route.params.orgId || ''));
const data = ref<any>(null);
const error = ref('');
const statusColors: Record<string, string> = {
  Active: '#059669', Maintenance: '#f59e0b', 'Out-of-Service': '#dc2626',
  Inactive: '#94a3b8', Sold: '#64748b', Unset: '#cbd5e1'
};

onMounted(async () => {
  try { data.value = await apiFetch('/api/v1/dashboard'); }
  catch (e: any) { error.value = e.message; }
});

const issuesChart = computed(() => ({
  xAxis: { type: 'category', data: data.value?.charts?.issues_trend?.categories || [] },
  yAxis: { type: 'value' },
  series: [{ type: 'line', smooth: true, name: 'Opened', data: data.value?.charts?.issues_trend?.series?.[0]?.data || [] }]
}));
const statusChart = computed(() => ({
  xAxis: { type: 'category', data: (data.value?.charts?.fleet_status || []).map((r: any) => r.status) },
  yAxis: { type: 'value' },
  series: [{ type: 'bar', data: (data.value?.charts?.fleet_status || []).map((r: any) => r.total) }]
}));
const totalFleet = computed(() => (data.value?.charts?.fleet_status || []).reduce((s: number, r: any) => s + Number(r.total), 0));
</script>

<template>
  <AppShell>
    <div class="page-head">
      <div><h1>Dashboard</h1><p>Fleet status, spend and what needs attention</p></div>
      <router-link :to="`/o/${orgId}/vehicles/new`" class="btn btn-primary">+ Add vehicle</router-link>
    </div>
    <div v-if="error" class="alert alert-error">{{ error }}</div>
    <div v-else-if="!data" class="card empty">Loading dashboard...</div>
    <template v-else>
      <div class="grid grid-4" style="margin-bottom:16px">
        <div class="card kpi"><span class="kpi-label">Total vehicles</span><span class="kpi-value">{{ data.summary.total_vehicles }}</span><span class="kpi-meta">{{ data.summary.active_vehicles }} active</span></div>
        <div class="card kpi"><span class="kpi-label">Open issues</span><span class="kpi-value">{{ data.summary.open_issues }}</span><span class="kpi-meta">Across the fleet</span></div>
        <div class="card kpi"><span class="kpi-label">Open work orders</span><span class="kpi-value">{{ data.summary.open_work_orders }}</span><span class="kpi-meta">Scheduled &amp; in progress</span></div>
        <div class="card kpi"><span class="kpi-label">Due soon</span><span class="kpi-value">{{ data.summary.due_reminders + data.summary.due_renewals }}</span><span class="kpi-meta">{{ data.summary.due_reminders }} service · {{ data.summary.due_renewals }} renewals</span></div>
      </div>

      <div class="status-bar">
        <div v-for="r in data.charts.fleet_status" :key="r.status" class="status-segment"
             :style="{ width: `${totalFleet ? (r.total / totalFleet) * 100 : 0}%`, background: statusColors[r.status] || '#64748b' }" />
      </div>
      <div class="legend" style="margin-bottom:16px">
        <span v-for="r in data.charts.fleet_status" :key="r.status"><i :style="{ background: statusColors[r.status] || '#64748b' }"></i>{{ r.status }} ({{ r.total }})</span>
      </div>

      <div class="grid grid-2" style="margin-bottom:16px">
        <div class="card"><div class="card-header"><h3>Issues trend (6 months)</h3></div><ChartPanel :options="issuesChart" /></div>
        <div class="card"><div class="card-header"><h3>Fleet status</h3></div><ChartPanel :options="statusChart" /></div>
      </div>

      <div class="grid grid-3">
        <div class="card">
          <div class="card-header"><h3>Recent issues</h3><router-link :to="`/o/${orgId}/issues`">View all</router-link></div>
          <div v-for="i in data.recent_issues" :key="i.id" class="list-row">
            <div><div class="list-title">{{ i.title }}</div><div class="list-sub">{{ i.vehicle_name || 'No vehicle' }} · {{ i.status }}</div></div>
            <span class="badge" :class="i.priority === 'High' || i.priority === 'Critical' ? 'badge-danger' : 'badge-warning'">{{ i.priority }}</span>
          </div>
          <div v-if="!data.recent_issues.length" class="empty">No issues reported.</div>
        </div>
        <div class="card">
          <div class="card-header"><h3>Due renewals &amp; reminders</h3></div>
          <div v-for="r in data.due_renewals" :key="r.id" class="list-row">
            <div><div class="list-title">{{ r.vehicle_name || 'Renewal' }}</div><div class="list-sub">Due {{ String(r.due_date).slice(0, 10) }}</div></div>
          </div>
          <div v-for="r in data.due_reminders" :key="r.id" class="list-row">
            <div><div class="list-title">{{ r.vehicle_name || 'Service reminder' }}</div><div class="list-sub">Due {{ String(r.next_due_date).slice(0, 10) }}</div></div>
          </div>
          <div v-if="!data.due_renewals.length && !data.due_reminders.length" class="empty">Nothing due in the next 30 days.</div>
        </div>
        <div class="card">
          <div class="card-header"><h3>Low stock &amp; getting started</h3></div>
          <div v-for="p in data.low_stock" :key="p.id" class="list-row">
            <div><div class="list-title">{{ p.name }}</div><div class="list-sub">{{ p.on_hand }} on hand / {{ p.quantity_threshold }} threshold</div></div>
            <span class="badge badge-warning">Low</span>
          </div>
          <div class="list-row" v-if="data.onboarding.vehicles === 0">
            <div><div class="list-title">Add your first vehicle</div><div class="list-sub">Build your fleet so everything else hangs off it.</div></div>
            <router-link :to="`/o/${orgId}/vehicles/new`" class="btn btn-primary btn-sm">Add</router-link>
          </div>
          <div class="list-row" v-if="data.onboarding.issues === 0">
            <div><div class="list-title">Report an issue</div><div class="list-sub">Capture a fault or defect against a vehicle.</div></div>
            <router-link :to="`/o/${orgId}/issues/new`" class="btn btn-primary btn-sm">Add</router-link>
          </div>
          <div class="list-row" v-if="data.onboarding.reminders === 0">
            <div><div class="list-title">Schedule a service reminder</div><div class="list-sub">Stay ahead of maintenance.</div></div>
            <router-link :to="`/o/${orgId}/service-reminders/new`" class="btn btn-primary btn-sm">Add</router-link>
          </div>
        </div>
      </div>
    </template>
  </AppShell>
</template>
