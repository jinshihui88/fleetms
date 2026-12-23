<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue';
import { useRoute } from 'vue-router';
import { getResource, updateResource } from '../api/client';
import AppShell from '../components/AppShell.vue';

const route = useRoute();
const orgId = String(route.params.orgId || '');
const id = String(route.params.id || '');
const title = ref('Inspection form');
const status = ref('Draft');
const error = ref('');
const message = ref('');
const busy = ref(false);
const selected = ref<Record<string, any> | null>(null);
const palette = [
  { type: 'text', label: 'Text', icon: 'T' },
  { type: 'number', label: 'Number', icon: '#' },
  { type: 'checkbox', label: 'Checkbox', icon: '☑' },
  { type: 'select', label: 'Dropdown', icon: '▾' },
  { type: 'photo', label: 'Photo', icon: '▣' },
  { type: 'signature', label: 'Signature', icon: '✎' }
];

const schema = reactive<{ sections: Array<{ id: string; title: string; items: any[] }>; settings: Record<string, any> }>({
  sections: [{ id: 'sec-1', title: 'General', items: [] }],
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
    type, label: type.charAt(0).toUpperCase() + type.slice(1) + ' field',
    required: false, options: type === 'select' ? ['Pass', 'Fail'] : []
  };
  schema.sections[sectionIndex].items.push(item);
  selected.value = item;
}
function removeItem(sectionIndex: number, itemIndex: number) {
  schema.sections[sectionIndex].items.splice(itemIndex, 1);
  selected.value = null;
}
function addSection() {
  schema.sections.push({ id: 'sec-' + Math.random().toString(36).slice(2, 8), title: 'Section ' + (schema.sections.length + 1), items: [] });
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
      status: publish ? 'Published' : 'Draft',
      draft_schema: JSON.stringify(schema)
    });
    status.value = publish ? 'Published' : 'Draft';
    message.value = publish ? 'Form published.' : 'Draft saved.';
  } catch (e: any) { error.value = e.message; }
  finally { busy.value = false; }
}
</script>

<template>
  <AppShell>
    <div class="page-head">
      <div><h1>{{ title }}</h1><p>Form builder · {{ status }}</p></div>
      <div style="display:flex;gap:8px">
        <button class="btn btn-ghost" :disabled="busy" @click="save(false)">Save draft</button>
        <button class="btn btn-primary" :disabled="busy" @click="save(true)">Publish</button>
      </div>
    </div>
    <div v-if="error" class="alert alert-error">{{ error }}</div>
    <div v-if="message" class="alert alert-success">{{ message }}</div>

    <div class="builder">
      <div class="card builder-palette">
        <h3>Field types</h3>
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
              <button class="btn btn-sm btn-ghost" @click="addItem('text', si)">+ Field</button>
              <button class="btn btn-sm btn-ghost" v-if="schema.sections.length > 1" @click="schema.sections.splice(si, 1)">✕</button>
            </div>
          </div>
          <div v-for="(item, ii) in section.items" :key="item.id" class="builder-field" @click="selected = item">
            <span>{{ item.label }} <span class="badge">{{ item.type }}</span><span v-if="item.required" style="color:var(--danger)"> *</span></span>
            <button class="btn btn-sm btn-ghost" @click.stop="removeItem(si, ii)">✕</button>
          </div>
          <div v-if="!section.items.length" class="empty" style="padding:16px">Drag fields here or click "+ Field"</div>
        </div>
        <button class="btn btn-ghost" @click="addSection">+ Add section</button>
      </div>

      <div class="card builder-settings">
        <h3>Settings</h3>
        <div class="field"><label>Form title</label><input v-model="title" /></div>
        <label class="checkbox-row"><input type="checkbox" v-model="schema.settings.require_all" /> Require all fields</label>
        <label class="checkbox-row"><input type="checkbox" v-model="schema.settings.allow_comments" /> Allow comments</label>
        <div v-if="selected" style="border-top:1px solid var(--border);padding-top:12px">
          <h3 style="margin-bottom:8px">Selected field</h3>
          <div class="field"><label>Label</label><input v-model="selected.label" /></div>
          <div class="field"><label>Type</label><input :value="selected.type" disabled /></div>
          <label class="checkbox-row"><input type="checkbox" v-model="selected.required" /> Required</label>
          <div v-if="selected.type === 'select'" class="field">
            <label>Options (comma separated)</label>
            <input :value="(selected.options || []).join(', ')" @input="selected.options = ($event.target as HTMLInputElement).value.split(',').map(s => s.trim())" />
          </div>
        </div>
      </div>
    </div>
  </AppShell>
</template>
