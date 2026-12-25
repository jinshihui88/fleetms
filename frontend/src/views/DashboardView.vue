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
  在用: '#059669', 维保中: '#f59e0b', 停运: '#dc2626',
  闲置: '#94a3b8', 已售: '#64748b', 未设置: '#cbd5e1'
};

onMounted(async () => {
  try { data.value = await apiFetch('/api/v1/dashboard'); }
  catch (e: any) { error.value = e.message; }
});

const issuesChart = computed(() => ({
  xAxis: { type: 'category', data: data.value?.charts?.issues_trend?.categories || [] },
  yAxis: { type: 'value' },
  series: [{ type: 'line', smooth: true, name: '新增故障', data: data.value?.charts?.issues_trend?.series?.[0]?.data || [] }]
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
      <div><h1>仪表盘</h1><p>车队状态、费用支出与待办事项</p></div>
      <router-link :to="`/o/${orgId}/vehicles/new`" class="btn btn-primary">+ 新增车辆</router-link>
    </div>
    <div v-if="error" class="alert alert-error">{{ error }}</div>
    <div v-else-if="!data" class="card empty">仪表盘加载中...</div>
    <template v-else>
      <div class="grid grid-4" style="margin-bottom:16px">
        <div class="card kpi"><span class="kpi-label">车辆总数</span><span class="kpi-value">{{ data.summary.total_vehicles }}</span><span class="kpi-meta">其中 {{ data.summary.active_vehicles }} 辆在用</span></div>
        <div class="card kpi"><span class="kpi-label">待处理故障</span><span class="kpi-value">{{ data.summary.open_issues }}</span><span class="kpi-meta">全车队范围</span></div>
        <div class="card kpi"><span class="kpi-label">未完成工单</span><span class="kpi-value">{{ data.summary.open_work_orders }}</span><span class="kpi-meta">待处理与处理中</span></div>
        <div class="card kpi"><span class="kpi-label">即将到期</span><span class="kpi-value">{{ data.summary.due_reminders + data.summary.due_renewals }}</span><span class="kpi-meta">{{ data.summary.due_reminders }} 项保养 · {{ data.summary.due_renewals }} 项续期</span></div>
      </div>

      <div class="status-bar">
        <div v-for="r in data.charts.fleet_status" :key="r.status" class="status-segment"
             :style="{ width: `${totalFleet ? (r.total / totalFleet) * 100 : 0}%`, background: statusColors[r.status] || '#64748b' }" />
      </div>
      <div class="legend" style="margin-bottom:16px">
        <span v-for="r in data.charts.fleet_status" :key="r.status"><i :style="{ background: statusColors[r.status] || '#64748b' }"></i>{{ r.status }} ({{ r.total }})</span>
      </div>

      <div class="grid grid-2" style="margin-bottom:16px">
        <div class="card"><div class="card-header"><h3>故障趋势（近 6 个月）</h3></div><ChartPanel :options="issuesChart" /></div>
        <div class="card"><div class="card-header"><h3>车队状态分布</h3></div><ChartPanel :options="statusChart" /></div>
      </div>

      <div class="grid grid-3">
        <div class="card">
          <div class="card-header"><h3>近期故障</h3><router-link :to="`/o/${orgId}/issues`">查看全部</router-link></div>
          <div v-for="i in data.recent_issues" :key="i.id" class="list-row">
            <div><div class="list-title">{{ i.title }}</div><div class="list-sub">{{ i.vehicle_name || '未关联车辆' }} · {{ i.status }}</div></div>
            <span class="badge" :class="i.priority === '高' || i.priority === '紧急' ? 'badge-danger' : 'badge-warning'">{{ i.priority }}</span>
          </div>
          <div v-if="!data.recent_issues.length" class="empty">暂无故障上报。</div>
        </div>
        <div class="card">
          <div class="card-header"><h3>到期续期与保养提醒</h3></div>
          <div v-for="r in data.due_renewals" :key="r.id" class="list-row">
            <div><div class="list-title">{{ r.vehicle_name || '证件续期' }}</div><div class="list-sub">到期日 {{ String(r.due_date).slice(0, 10) }}</div></div>
          </div>
          <div v-for="r in data.due_reminders" :key="r.id" class="list-row">
            <div><div class="list-title">{{ r.vehicle_name || '保养提醒' }}</div><div class="list-sub">到期日 {{ String(r.next_due_date).slice(0, 10) }}</div></div>
          </div>
          <div v-if="!data.due_renewals.length && !data.due_reminders.length" class="empty">未来 30 天内无到期事项。</div>
        </div>
        <div class="card">
          <div class="card-header"><h3>低库存与快速开始</h3></div>
          <div v-for="p in data.low_stock" :key="p.id" class="list-row">
            <div><div class="list-title">{{ p.name }}</div><div class="list-sub">现有 {{ p.on_hand }} / 阈值 {{ p.quantity_threshold }}</div></div>
            <span class="badge badge-warning">库存不足</span>
          </div>
          <div class="list-row" v-if="data.onboarding.vehicles === 0">
            <div><div class="list-title">添加第一辆车</div><div class="list-sub">建立车辆档案后再开展其他业务。</div></div>
            <router-link :to="`/o/${orgId}/vehicles/new`" class="btn btn-primary btn-sm">添加</router-link>
          </div>
          <div class="list-row" v-if="data.onboarding.issues === 0">
            <div><div class="list-title">上报故障</div><div class="list-sub">登记车辆故障或缺陷。</div></div>
            <router-link :to="`/o/${orgId}/issues/new`" class="btn btn-primary btn-sm">添加</router-link>
          </div>
          <div class="list-row" v-if="data.onboarding.reminders === 0">
            <div><div class="list-title">设置保养提醒</div><div class="list-sub">提前安排维保计划。</div></div>
            <router-link :to="`/o/${orgId}/service-reminders/new`" class="btn btn-primary btn-sm">添加</router-link>
          </div>
        </div>
      </div>
    </template>
  </AppShell>
</template>
