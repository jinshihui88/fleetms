<script setup lang="ts">
import { onMounted, ref, watch } from 'vue';
import { ensureLookups, lookupName } from '../api/lookups';

const props = defineProps<{
  rows: Record<string, any>[];
  columns: string[];
  basePath?: string;
  idKey?: string;
  emptyText?: string;
  showDelete?: boolean;
  canDelete?: (row: Record<string, any>) => boolean;
}>();
const emit = defineEmits<{
  (e: 'sort', key: string): void;
  (e: 'open', row: Record<string, any>): void;
  (e: 'delete', row: Record<string, any>): void;
}>();

/** 操作列删除按钮是否显示：showDelete 开启且未被 canDelete 拦截（如系统角色） */
function deleteVisible(row: Record<string, any>): boolean {
  return !!props.showDelete && (!props.canDelete || props.canDelete(row));
}

const tick = ref(0);
async function refreshLookups() {
  await ensureLookups(props.columns);
  tick.value++;
}
onMounted(refreshLookups);
watch(() => props.columns, refreshLookups, { deep: true });

const COLUMN_LABELS: Record<string, string> = {
  id: '编号', name: '名称', title: '标题', body: '内容', type: '类型', path: '路径',
  label: '名称', description: '说明', status: '状态', priority: '优先级', result: '结果',
  category: '类别', first_name: '姓', last_name: '名', email: '邮箱', username: '用户名',
  phone: '电话', phone_number: '电话', address: '地址', company: '公司', contact_name: '联系人',
  contact_type: '联系人类型', license_plate: '车牌号', license_number: '驾驶证号',
  license_class: '准驾车型', license_expiry: '驾驶证到期日', vin: '车架号',
  chassis_number: '底盘号', model_code: '型号代码', year: '年份', mileage: '里程',
  hours: '工时', color: '颜色', notes: '备注', comments: '备注',
  purchase_date: '购置日期', purchase_price: '购置价格',
  warranty_provider: '质保服务商', warranty_expiration_date: '质保到期日',
  vehicle_id: '车辆', vehicle_group_id: '车辆分组', assignee_id: '分配人', driver_id: '司机',
  start_datetime: '开始时间', end_datetime: '结束时间', start_mileage: '起始里程',
  end_mileage: '结束里程', due_date: '到期日期', due_on: '截止日期',
  recurrence_interval: '重复周期', notify_before: '提前通知天数',
  last_completed_date: '上次完成日期', last_completed_mileage: '上次完成里程',
  work_order_number: '工单编号', repair_category: '维修类别', issued_at: '派单时间',
  started_at: '开始时间', completed_at: '完工时间', issue_number: '故障编号',
  reported_at: '上报时间', closed_at: '关闭时间', resolved_at: '解决时间',
  inspection_form_id: '检查表单', inspection_form_version_id: '表单版本', schedule_id: '检查计划',
  assigned_to_id: '负责人', issued_by_id: '派单人', reported_by_id: '上报人',
  submitted_by_id: '提交人', published_by_id: '发布人', refueled_by_id: '加油人',
  recipient_id: '接收人', actor_id: '操作人', user_id: '用户', role_id: '角色',
  tag_id: '标签', inspection_id: '检查记录', version_number: '版本号', published_at: '发布时间',
  interval_days: '间隔天数', start_date: '开始日期', active: '启用', is_system: '系统角色',
  refueled_at: '加油时间', odometer: '里程表读数', quantity: '数量', cost: '费用',
  fuel_type: '燃油类型', payment_method: '支付方式', location: '地点',
  expense_date: '发生日期', amount: '金额', part_number: '备件编号',
  oem_part_number: '原厂编号', unit_cost: '单价', unit_measurement: '单位',
  manufacturer: '制造商', track_inventory: '库存管理', quantity_threshold: '库存阈值',
  part_id: '备件', inventory_location_id: '仓库', vendor_id: '供应商', renewal_type_id: '续期类型',
  public_id: '组织标识', currency: '币种', timezone: '时区', unit_system: '单位制', date_format: '日期格式',
  read_at: '阅读时间', inserted_at: '创建时间', updated_at: '更新时间',
  vehicle_name: '车辆名称', license: '车牌号', on_hand: '现有库存',
  month: '月份', total: '合计', fuel_cost: '燃油费用', expense_cost: '其他费用'
};
function label(key: string): string {
  return COLUMN_LABELS[key] || key.replace(/_/g, ' ');
}
const CODE_DISPLAY: Record<string, string> = {
  active: '正常', inactive: '停用', suspended: '已停用',
  due_digest: '保养到期汇总', renewal_digest: '证件到期汇总',
  issue_reported: '故障上报', low_stock: '低库存预警',
  work_order_completed: '工单完工', inspection_failed: '检查未通过'
};
function display(column: string, value: any): string {
  if (value === null || value === undefined || value === '') return '—';
  void tick.value;
  const name = lookupName(column, value);
  if (name) return name;
  if (column.endsWith('_id') && /^[0-9a-f]{8}-/i.test(String(value))) return '未关联';
  if (typeof value === 'boolean') return value ? '是' : '否';
  if (typeof value === 'number') return Number.isInteger(value) ? String(value) : value.toFixed(2);
  if (typeof value === 'string' && /^\d{4}-\d{2}-\d{2}T/.test(value)) return value.slice(0, 16).replace('T', ' ');
  return CODE_DISPLAY[String(value)] || String(value);
}
function badgeClass(value: any): string {
  const s = String(value || '');
  if (['在用', '在职', '正常', '启用', '有效', '已完成', '已解决', '已发布', '通过', '已关闭', '待处理'].includes(s)) return 'badge badge-success';
  if (['维保中', '处理中', '高', '中', '低', '带问题通过', '休假'].includes(s)) return 'badge badge-warning';
  if (['停运', '紧急', '未通过', '已取消', '已归档'].includes(s)) return 'badge badge-danger';
  if (['已售', '闲置', '停用'].includes(s)) return 'badge';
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
          <th style="text-align:right">操作</th>
        </tr>
      </thead>
      <tbody>
        <tr v-for="row in rows" :key="row[idKey || 'id']">
          <td v-for="col in columns" :key="col">
            <span v-if="['status', 'priority', 'result'].includes(col)" :class="badgeClass(row[col])">{{ display(col, row[col]) }}</span>
            <router-link v-else-if="col === 'name' && basePath" :to="`${basePath}/${row[idKey || 'id']}`">{{ display(col, row[col]) }}</router-link>
            <span v-else>{{ display(col, row[col]) }}</span>
          </td>
          <td class="actions">
            <button class="btn btn-sm btn-ghost" @click="emit('open', row)">查看</button>
            <router-link v-if="basePath" class="btn btn-sm btn-ghost" :to="`${basePath}/${row[idKey || 'id']}/edit`">编辑</router-link>
            <button v-if="deleteVisible(row)" class="btn btn-sm btn-ghost" style="color:var(--danger)" @click="emit('delete', row)">删除</button>
          </td>
        </tr>
        <tr v-if="!rows.length"><td :colspan="columns.length + 1" class="empty">{{ emptyText || '暂无记录' }}</td></tr>
      </tbody>
    </table>
  </div>
</template>
