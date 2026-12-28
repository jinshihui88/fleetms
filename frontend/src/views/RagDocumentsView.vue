<script setup lang="ts">
import { onMounted, onUnmounted, ref, watch } from 'vue';
import { useRoute } from 'vue-router';
import { ragCall, ragStatusLabel, ragStatusClass, fmtRagDate } from '../api/rag';
import AppShell from '../components/AppShell.vue';
import RagPageHeader from '../components/RagPageHeader.vue';

const route = useRoute();
const bases = ref<any[]>([]);
const documents = ref<any[]>([]);
const status = ref<any>({});
const selectedBaseId = ref(String(route.query.kbId || ''));
const fileInput = ref<HTMLInputElement | null>(null);
const error = ref('');
const notice = ref('');
const busy = ref(false);
let pollTimer: number | undefined;

function showError(e: any) { error.value = e?.message || '操作失败。'; }
function clearMsgs() { error.value = ''; notice.value = ''; }

async function loadAll() {
  clearMsgs();
  try {
    const [b, s] = await Promise.all([ragCall<any[]>('/knowledge-bases'), ragCall<any>('/status')]);
    bases.value = b || [];
    status.value = s || {};
    if (!bases.value.some(x => x.id === selectedBaseId.value)) {
      selectedBaseId.value = bases.value[0]?.id || '';
    }
    await loadDocuments();
  } catch (e) { showError(e); }
}
onMounted(() => { loadAll(); pollTimer = window.setInterval(pollDocuments, 4000); });
onUnmounted(() => { if (pollTimer) window.clearInterval(pollTimer); });

async function loadDocuments() {
  if (!selectedBaseId.value) { documents.value = []; return; }
  try { documents.value = await ragCall<any[]>(`/knowledge-bases/${selectedBaseId.value}/documents`); }
  catch (e) { showError(e); }
}
async function pollDocuments() {
  if (!selectedBaseId.value) return;
  if (documents.value.some(d => d.status === 'pending' || d.status === 'processing')) await loadDocuments();
}
watch(selectedBaseId, () => { clearMsgs(); loadDocuments(); });

async function onUpload(event: Event) {
  const input = event.target as HTMLInputElement;
  const file = input.files?.[0];
  if (!file || !selectedBaseId.value) return;
  clearMsgs();
  busy.value = true;
  try {
    const form = new FormData();
    form.append('file', file);
    await ragCall(`/knowledge-bases/${selectedBaseId.value}/documents`, { method: 'POST', body: form });
    notice.value = `${file.name} 已上传，后台正在建立索引。`;
    await loadDocuments();
  } catch (e) { showError(e); }
  finally { busy.value = false; input.value = ''; }
}
async function reindex(id: string) {
  try { await ragCall(`/documents/${id}/reindex`, { method: 'POST' }); notice.value = '已重新提交索引任务。'; await loadDocuments(); }
  catch (e) { showError(e); }
}
async function deleteDoc(id: string) {
  if (!confirm('确定删除该文档及其向量索引？')) return;
  try { await ragCall(`/documents/${id}`, { method: 'DELETE' }); notice.value = '文档已删除。'; await loadDocuments(); }
  catch (e) { showError(e); }
}
</script>

<template>
  <AppShell>
    <RagPageHeader title="文档管理" subtitle="上传文档、解析切片、向量化入库与索引状态" :status="status">
      <div v-if="error" class="alert alert-error">{{ error }}</div>
      <div v-if="notice" class="alert alert-success">{{ notice }}</div>

      <div class="card">
        <div class="card-header">
          <div class="rag-toolbar">
            <label class="field">知识库
              <select v-model="selectedBaseId" class="auth-input">
                <option value="">— 请选择 —</option>
                <option v-for="b in bases" :key="b.id" :value="b.id">{{ b.name }}</option>
              </select>
            </label>
            <button class="btn btn-primary btn-sm" :disabled="!selectedBaseId || busy" @click="fileInput?.click()">+ 上传文档</button>
            <input ref="fileInput" type="file" accept=".pdf,.doc,.docx,.xls,.xlsx,.txt,.md,.html,.htm,.csv" hidden @change="onUpload" />
            <button class="btn btn-sm" @click="loadDocuments">刷新</button>
          </div>
        </div>
        <div v-if="!selectedBaseId" class="empty">请先创建并选择知识库。</div>
        <div v-else-if="!documents.length" class="empty">暂无文档，上传 PDF / Word / Excel / Markdown / 文本后进行索引。</div>
        <table v-else class="data-table">
          <thead><tr><th>文件名</th><th>状态</th><th>切片数</th><th>大小</th><th>错误信息</th><th>上传时间</th><th>操作</th></tr></thead>
          <tbody>
            <tr v-for="d in documents" :key="d.id">
              <td>{{ d.fileName }}</td>
              <td><span class="badge" :class="ragStatusClass(d.status)">{{ ragStatusLabel(d.status) }}</span></td>
              <td>{{ d.chunkCount }}</td>
              <td>{{ d.fileSize ? (d.fileSize / 1024).toFixed(1) + ' KB' : '—' }}</td>
              <td>{{ d.errorMessage || '—' }}</td>
              <td>{{ fmtRagDate(d.insertedAt) }}</td>
              <td>
                <button class="btn btn-sm" @click="reindex(d.id)">重新索引</button>
                <button class="btn btn-sm btn-danger" @click="deleteDoc(d.id)">删除</button>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </RagPageHeader>
  </AppShell>
</template>

<style scoped>
.rag-toolbar { display: flex; gap: 8px; align-items: center; flex-wrap: wrap; }
.rag-toolbar .field { display: flex; align-items: center; gap: 6px; margin: 0; }
.rag-toolbar .auth-input { min-width: 180px; }
</style>
