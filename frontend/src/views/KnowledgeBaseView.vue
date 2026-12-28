<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref, watch } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { ragCall, ragStatusLabel, fmtRagDate } from '../api/rag';
import AppShell from '../components/AppShell.vue';
import RagPageHeader from '../components/RagPageHeader.vue';

const route = useRoute();
const router = useRouter();
const orgId = () => String(route.params.orgId || '');
const bases = ref<any[]>([]);
const status = ref<any>({});
const error = ref('');
const notice = ref('');
const busy = ref(false);
const kbModal = ref(false);
const kbForm = ref<Record<string, any>>({ name: '', description: '', chunkSize: 800, chunkOverlap: 100 });

const formError = computed(() => {
  if (!String(kbForm.value.name || '').trim()) return '请填写知识库名称。';
  const size = Number(kbForm.value.chunkSize);
  const overlap = Number(kbForm.value.chunkOverlap);
  if (!Number.isInteger(size) || size < 200 || size > 4000) return '切片长度需为 200~4000 之间的整数。';
  if (!Number.isInteger(overlap) || overlap < 0 || overlap >= size / 2) return '切片重叠需为非负整数，且小于切片长度的一半。';
  return '';
});

function showError(e: any) { error.value = e?.message || '操作失败。'; }
function clearMsgs() { error.value = ''; notice.value = ''; }
function onKeydown(e: KeyboardEvent) { if (e.key === 'Escape' && kbModal.value) kbModal.value = false; }
watch(kbModal, open => {
  if (open) window.addEventListener('keydown', onKeydown);
  else window.removeEventListener('keydown', onKeydown);
});
onUnmounted(() => window.removeEventListener('keydown', onKeydown));

async function loadAll() {
  clearMsgs();
  try {
    const [b, s] = await Promise.all([ragCall<any[]>('/knowledge-bases'), ragCall<any>('/status')]);
    bases.value = b || [];
    status.value = s || {};
  } catch (e) { showError(e); }
}
onMounted(loadAll);

function openCreate() {
  kbForm.value = { name: '', description: '', chunkSize: 800, chunkOverlap: 100 };
  kbModal.value = true;
}
async function saveBase() {
  if (formError.value) return;
  clearMsgs();
  busy.value = true;
  try {
    await ragCall('/knowledge-bases', { method: 'POST', body: JSON.stringify(kbForm.value) });
    kbModal.value = false;
    notice.value = '知识库已创建，可前往「文档管理」上传文件。';
    await loadAll();
  } catch (e) { showError(e); }
  finally { busy.value = false; }
}
async function deleteBase(id: string) {
  if (!confirm('删除知识库会同时删除其全部文档与向量索引，确定继续？')) return;
  try { await ragCall(`/knowledge-bases/${id}`, { method: 'DELETE' }); notice.value = '知识库已删除。'; await loadAll(); }
  catch (e) { showError(e); }
}
function goto(kbId: string, page: 'rag-documents' | 'rag-chat') {
  router.push({ path: `/o/${orgId()}/${page}`, query: { kbId } });
}
</script>

<template>
  <AppShell>
    <RagPageHeader title="知识库管理" subtitle="创建与维护知识库、切片参数及向量模型配置" :status="status">
      <div v-if="error" class="alert alert-error">{{ error }}</div>
      <div v-if="notice" class="alert alert-success">{{ notice }}</div>

      <div class="card">
        <div class="card-header">
          <h2 class="th">知识库列表</h2>
          <button class="btn btn-primary btn-sm" @click="openCreate">+ 新建知识库</button>
        </div>
        <div v-if="!bases.length" class="empty">暂无知识库，点击右上角创建。</div>
        <table v-else class="data-table">
          <thead><tr><th>名称</th><th>说明</th><th>向量模型</th><th>维度</th><th>切片参数</th><th>状态</th><th>创建时间</th><th>操作</th></tr></thead>
          <tbody>
            <tr v-for="b in bases" :key="b.id">
              <td>{{ b.name }}</td>
              <td>{{ b.description || '—' }}</td>
              <td>{{ b.embeddingModel }}</td>
              <td>{{ b.embeddingDimension }}</td>
              <td>{{ b.chunkSize }} / {{ b.chunkOverlap }}</td>
              <td><span class="badge badge-success">{{ ragStatusLabel(b.status) }}</span></td>
              <td>{{ fmtRagDate(b.insertedAt) }}</td>
              <td>
                <button class="btn btn-sm" @click="goto(b.id, 'rag-documents')">文档</button>
                <button class="btn btn-sm" @click="goto(b.id, 'rag-chat')">问答</button>
                <button class="btn btn-sm btn-danger" @click="deleteBase(b.id)">删除</button>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </RagPageHeader>

    <div v-if="kbModal" class="modal-backdrop" @click.self="kbModal = false">
      <div class="modal kb-modal" role="dialog" aria-modal="true" aria-label="新建知识库">
        <div class="modal-header">
          <div>
            <h3>新建知识库</h3>
            <p class="kb-subtitle">创建后可在「文档管理」上传文件，按切片参数解析并向量化入库</p>
          </div>
          <button class="kb-close" aria-label="关闭" @click="kbModal = false">✕</button>
        </div>
        <div class="modal-body">
          <div class="form-grid">
            <div class="field full">
              <label>知识库名称 <span class="kb-req">*</span></label>
              <input v-model="kbForm.name" maxlength="255" placeholder="例如：车辆管理制度" />
            </div>
            <div class="field full">
              <label>说明</label>
              <textarea v-model="kbForm.description" rows="3" placeholder="选填，说明收录范围，便于后续维护与检索"></textarea>
            </div>
          </div>
          <div class="kb-section">
            <div class="kb-section-title">切片参数</div>
            <p class="kb-section-desc">文档按长度切分后向量化入库，重叠部分用于保留上下文连续性。</p>
            <div class="form-grid">
              <div class="field">
                <label>切片长度（字符）</label>
                <input v-model.number="kbForm.chunkSize" type="number" min="200" max="4000" step="100" />
                <span class="kb-hint">范围 200 ~ 4000，默认 800</span>
              </div>
              <div class="field">
                <label>切片重叠（字符）</label>
                <input v-model.number="kbForm.chunkOverlap" type="number" min="0" step="50" />
                <span class="kb-hint">须小于切片长度一半，默认 100</span>
              </div>
            </div>
          </div>
          <div v-if="formError" class="kb-error">{{ formError }}</div>
        </div>
        <div class="modal-footer">
          <button class="btn" @click="kbModal = false">取消</button>
          <button class="btn btn-primary" :disabled="busy || !!formError" @click="saveBase">{{ busy ? '创建中…' : '创建知识库' }}</button>
        </div>
      </div>
    </div>
  </AppShell>
</template>

<style scoped>
.kb-modal { max-width: 540px; }
.kb-modal .modal-header { align-items: flex-start; gap: 12px; }
.kb-modal .modal-header h3 { margin: 0; font-size: 16px; font-weight: 700; color: var(--text); }
.kb-subtitle { margin: 5px 0 0; font-size: 12px; color: var(--text-muted); }
.kb-close { border: 0; background: transparent; color: var(--text-muted); font-size: 15px; cursor: pointer; padding: 2px 6px; border-radius: 6px; }
.kb-close:hover { color: var(--text); background: var(--surface-alt); }
.kb-req { color: var(--danger); }
.kb-section { margin-top: 16px; padding-top: 14px; border-top: 1px solid var(--border); }
.kb-section-title { font-size: 13px; font-weight: 700; color: var(--text-soft); }
.kb-section-desc { margin: 4px 0 12px; font-size: 12px; color: var(--text-muted); }
.kb-hint { font-size: 11px; color: var(--text-muted); }
.kb-error { margin-top: 12px; font-size: 12px; color: var(--danger); }
</style>
