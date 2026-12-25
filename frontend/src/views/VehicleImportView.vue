<script setup lang="ts">
import { computed, ref } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { apiFetch } from '../api/client';
import AppShell from '../components/AppShell.vue';

const route = useRoute();
const router = useRouter();
const orgId = String(route.params.orgId || '');
const templateUrl = `/o/${orgId}/vehicles/import-template.csv`;
const picker = ref<HTMLInputElement | null>(null);
const file = ref<File | null>(null);
const result = ref<any>(null);
const error = ref('');
const busy = ref(false);
const dragover = ref(false);

const fileSize = computed(() => {
  if (!file.value) return '';
  const bytes = file.value.size;
  return bytes < 1024 ? `${bytes} B` : bytes < 1024 * 1024
    ? `${(bytes / 1024).toFixed(1)} KB` : `${(bytes / 1024 / 1024).toFixed(2)} MB`;
});

function pickFile(f: File | null) {
  file.value = f;
  result.value = null;
  error.value = '';
}

function onInput(e: Event) {
  pickFile((e.target as HTMLInputElement).files?.[0] || null);
  if (picker.value) picker.value.value = '';
}

function onDrop(e: DragEvent) {
  dragover.value = false;
  if (busy.value) return;
  pickFile(e.dataTransfer?.files?.[0] || null);
}

function onDragLeave(e: DragEvent) {
  const el = e.currentTarget as HTMLElement | null;
  if (!el?.contains(e.relatedTarget as Node | null)) dragover.value = false;
}

function openPicker() {
  if (!busy.value) picker.value?.click();
}

async function upload() {
  if (!file.value || busy.value) return;
  busy.value = true;
  error.value = '';
  result.value = null;
  const fd = new FormData();
  fd.append('file', file.value);
  try {
    result.value = await apiFetch('/api/v1/vehicles/import', { method: 'POST', body: fd });
    file.value = null;
  } catch (e: any) {
    error.value = e.message || '导入失败，请检查文件格式。';
  } finally {
    busy.value = false;
  }
}
</script>

<template>
  <AppShell>
    <div class="page-head">
      <div><h1>车辆批量导入</h1><p>通过 CSV 文件批量录入已有车队</p></div>
      <a class="btn btn-ghost" :href="templateUrl" download>↓ 下载 CSV 模板</a>
    </div>

    <div class="card import-steps">
      <div class="import-step">
        <span class="import-step-no">1</span>
        <div><div class="import-step-title">下载模板</div><div class="import-step-desc">使用标准 CSV 模板填写车辆信息，UTF-8 编码</div></div>
      </div>
      <div class="import-step">
        <span class="import-step-no">2</span>
        <div><div class="import-step-title">选择或拖入文件</div><div class="import-step-desc">支持点击选择，或将 .csv 文件拖拽到下方区域</div></div>
      </div>
      <div class="import-step">
        <span class="import-step-no">3</span>
        <div><div class="import-step-title">确认导入结果</div><div class="import-step-desc">查看成功数量及逐行错误提示，修正后可重新导入</div></div>
      </div>
    </div>

    <div class="import-layout">
      <div class="card import-main">
        <div class="card-header">
          <h3>上传 CSV 文件</h3>
          <span class="badge badge-info">仅支持 .csv</span>
        </div>
        <input ref="picker" type="file" accept=".csv,text/csv" hidden @change="onInput" />
        <div
          class="dropzone"
          :class="{ dragover, 'has-file': !!file }"
          role="button"
          tabindex="0"
          @click="openPicker"
          @keydown.enter.prevent="openPicker"
          @keydown.space.prevent="openPicker"
          @dragenter.prevent="dragover = true"
          @dragover.prevent="dragover = true"
          @dragleave.prevent="onDragLeave"
          @drop.prevent="onDrop"
        >
          <div class="dropzone-icon">{{ dragover ? '⬇' : file ? '📄' : '⬆' }}</div>
          <div class="dropzone-title">{{ dragover ? '松开即可选择文件' : file ? '已选择文件' : '点击选择文件，或将 CSV 拖拽到此处' }}</div>
          <div class="dropzone-hint">{{ busy ? '正在导入，请稍候…' : '文件需为 UTF-8 编码的 CSV，首行为列名' }}</div>
          <div v-if="file" class="dropzone-file">{{ file.name }} · {{ fileSize }}</div>
          <span v-else class="btn btn-ghost btn-sm" style="pointer-events:none;margin-top:6px">浏览文件</span>
        </div>
        <div class="import-actions">
          <button class="btn btn-primary" :disabled="busy || !file" @click="upload">
            {{ busy ? '导入中...' : '导入车辆' }}
          </button>
          <button class="btn btn-ghost" :disabled="busy" @click="router.push(`/o/${orgId}/vehicles`)">返回车辆列表</button>
        </div>
      </div>

      <div class="card import-aside">
        <h3>填写说明</h3>
        <p class="list-sub" style="margin:0">按模板列名填写，缺少的列可留空。</p>
        <ul class="import-field-list">
          <li><code>name</code> 车辆名称，<strong>必填</strong></li>
          <li><code>license_plate</code> 车牌号</li>
          <li><code>vin</code> / <code>chassis_number</code> 车架号</li>
          <li><code>model_code</code> 车型编码</li>
          <li><code>category</code> / <code>type</code> 分类、类型</li>
          <li><code>status</code> 状态，默认「在用」</li>
          <li><code>year</code> / <code>mileage</code> 年份、里程</li>
          <li><code>notes</code> 备注</li>
        </ul>
        <p class="list-sub" style="margin:4px 0 0">状态可填：在用、维保中、停用、闲置、已售。</p>
        <a class="btn btn-ghost btn-sm" :href="templateUrl" download style="align-self:flex-start">下载 CSV 模板</a>
      </div>
    </div>

    <div v-if="error || result" class="card import-result">
      <div class="alert alert-error" v-if="error">{{ error }}</div>
      <template v-if="result">
        <div class="alert alert-success">已导入 {{ result.created }} 辆车，{{ result.errors?.length || 0 }} 条错误。</div>
        <template v-if="result?.errors?.length">
          <h3 style="margin-bottom:8px">错误明细</h3>
          <ul class="import-errors"><li v-for="(e, i) in result.errors" :key="i">{{ e }}</li></ul>
        </template>
      </template>
    </div>
  </AppShell>
</template>
