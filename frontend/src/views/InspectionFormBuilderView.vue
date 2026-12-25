<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue';
import { useRoute } from 'vue-router';
import { getResource, updateResource } from '../api/client';
import AppShell from '../components/AppShell.vue';

const route = useRoute();
const orgId = String(route.params.orgId || '');
const id = String(route.params.id || '');
const title = ref('检查表单');
const status = ref('草稿');
const error = ref('');
const message = ref('');
const busy = ref(false);
const selected = ref<Record<string, any> | null>(null);
const palette = [
  { type: 'text', label: '文本', icon: 'T' },
  { type: 'number', label: '数字', icon: '#' },
  { type: 'checkbox', label: '复选框', icon: '☑' },
  { type: 'select', label: '下拉选择', icon: '▾' },
  { type: 'photo', label: '照片', icon: '▣' },
  { type: 'signature', label: '签名', icon: '✎' }
];

const FIELD_TYPE_LABELS: Record<string, string> = {
  text: '文本', number: '数字', checkbox: '复选框', select: '下拉选择', photo: '照片', signature: '签名'
};

const schema = reactive<{ sections: Array<{ id: string; title: string; items: any[] }>; settings: Record<string, any> }>({
  sections: [{ id: 'sec-1', title: '常规检查', items: [] }],
  settings: { require_all: false, allow_comments: true }
});

onMounted(async () => {
  try {
    const form = await getResource('inspection-form', id);
    title.value = form.title || title.value;
    status.value = form.status || status.value;
    const draft = typeof form.draft_schema === 'string' ? JSON.parse(form.draft_schema) : form.draft_schema;
    if (draft?.sections?.length) schema.sections = draft.sections;
    if (draft?.settings) schema.settings = draft.settings;
  } catch (e: any) { error.value = e.message; }
});

function addItem(type: string, sectionIndex = 0) {
  const item = {
    id: 'item-' + Math.random().toString(36).slice(2, 8),
    type, label: (FIELD_TYPE_LABELS[type] || type) + '字段',
    required: false, options: type === 'select' ? ['通过', '未通过'] : []
  };
  schema.sections[sectionIndex].items.push(item);
  selected.value = item;
}
function removeItem(sectionIndex: number, itemIndex: number) {
  schema.sections[sectionIndex].items.splice(itemIndex, 1);
  selected.value = null;
}
function addSection() {
  schema.sections.push({ id: 'sec-' + Math.random().toString(36).slice(2, 8), title: '分组 ' + (schema.sections.length + 1), items: [] });
}
function onDrop(e: DragEvent, sectionIndex: number) {
  e.preventDefault();
  const type = e.dataTransfer?.getData('text/plain');
  if (type) addItem(type, sectionIndex);
}
async function save(publish = false) {
  busy.value = true;
  error.value = '';
  message.value = '';
  try {
    await updateResource('inspection-form', id, {
      title: title.value,
      status: publish ? '已发布' : '草稿',
      draft_schema: JSON.stringify(schema)
    });
    status.value = publish ? '已发布' : '草稿';
    message.value = publish ? '表单已发布。' : '草稿已保存。';
  } catch (e: any) { error.value = e.message; }
  finally { busy.value = false; }
}
</script>

<template>
  <AppShell>
    <div class="page-head">
      <div><h1>{{ title }}</h1><p>表单设计器 · {{ status }}</p></div>
      <div style="display:flex;gap:8px">
        <button class="btn btn-ghost" :disabled="busy" @click="save(false)">保存草稿</button>
        <button class="btn btn-primary" :disabled="busy" @click="save(true)">发布</button>
      </div>
    </div>
    <div v-if="error" class="alert alert-error">{{ error }}</div>
    <div v-if="message" class="alert alert-success">{{ message }}</div>

    <div class="builder">
      <div class="card builder-palette">
        <h3>字段类型</h3>
        <div v-for="p in palette" :key="p.type" class="builder-item" draggable="true"
             @dragstart="(e: DragEvent) => e.dataTransfer?.setData('text/plain', p.type)"
             @click="addItem(p.type)">{{ p.icon }} {{ p.label }}</div>
      </div>

      <div class="builder-drop" @dragover.prevent @drop="onDrop($event, 0)">
        <div class="builder-section" v-for="(section, si) in schema.sections" :key="section.id"
             @dragover.prevent @drop.stop="onDrop($event, si)">
          <div class="builder-section-header">
            <input v-model="section.title" style="border:0;background:transparent;font-weight:700;font-size:14px;outline:none" />
            <div>
              <button class="btn btn-sm btn-ghost" @click="addItem('text', si)">+ 字段</button>
              <button class="btn btn-sm btn-ghost" v-if="schema.sections.length > 1" @click="schema.sections.splice(si, 1)">✕</button>
            </div>
          </div>
          <div v-for="(item, ii) in section.items" :key="item.id" class="builder-field" @click="selected = item">
            <span>{{ item.label }} <span class="badge">{{ FIELD_TYPE_LABELS[item.type] || item.type }}</span><span v-if="item.required" style="color:var(--danger)"> *</span></span>
            <button class="btn btn-sm btn-ghost" @click.stop="removeItem(si, ii)">✕</button>
          </div>
          <div v-if="!section.items.length" class="empty" style="padding:16px">拖拽字段到此处，或点击「+ 字段」</div>
        </div>
        <button class="btn btn-ghost" @click="addSection">+ 添加分组</button>
      </div>

      <div class="card builder-settings">
        <h3>设置</h3>
        <div class="field"><label>表单标题</label><input v-model="title" /></div>
        <label class="checkbox-row"><input type="checkbox" v-model="schema.settings.require_all" /> 所有字段必填</label>
        <label class="checkbox-row"><input type="checkbox" v-model="schema.settings.allow_comments" /> 允许填写备注</label>
        <div v-if="selected" style="border-top:1px solid var(--border);padding-top:12px">
          <h3 style="margin-bottom:8px">已选字段</h3>
          <div class="field"><label>字段标签</label><input v-model="selected.label" /></div>
          <div class="field"><label>字段类型</label><input :value="FIELD_TYPE_LABELS[selected.type] || selected.type" disabled /></div>
          <label class="checkbox-row"><input type="checkbox" v-model="selected.required" /> 必填</label>
          <div v-if="selected.type === 'select'" class="field">
            <label>选项（以逗号分隔）</label>
            <input :value="(selected.options || []).join(', ')" @input="selected.options = ($event.target as HTMLInputElement).value.split(',').map(s => s.trim())" />
          </div>
        </div>
      </div>
    </div>
  </AppShell>
</template>
