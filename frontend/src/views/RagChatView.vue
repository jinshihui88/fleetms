<script setup lang="ts">
import { onMounted, ref, watch } from 'vue';
import { useRoute } from 'vue-router';
import { ragCall, citationsOf } from '../api/rag';
import AppShell from '../components/AppShell.vue';
import RagPageHeader from '../components/RagPageHeader.vue';

const route = useRoute();
const bases = ref<any[]>([]);
const sessions = ref<any[]>([]);
const messages = ref<any[]>([]);
const status = ref<any>({});
const selectedBaseId = ref(String(route.query.kbId || ''));
const selectedSessionId = ref('');
const question = ref('');
const error = ref('');
const notice = ref('');
const busy = ref(false);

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
    await loadSessions();
  } catch (e) { showError(e); }
}
onMounted(loadAll);

async function loadSessions() {
  if (!selectedBaseId.value) { sessions.value = []; messages.value = []; return; }
  try {
    sessions.value = await ragCall<any[]>(`/knowledge-bases/${selectedBaseId.value}/sessions`);
    if (!selectedSessionId.value || !sessions.value.some(s => s.id === selectedSessionId.value)) {
      selectedSessionId.value = '';
      messages.value = [];
    }
  } catch (e) { showError(e); }
}
async function loadMessages() {
  if (!selectedSessionId.value) { messages.value = []; return; }
  try { messages.value = await ragCall<any[]>(`/sessions/${selectedSessionId.value}/messages`); }
  catch (e) { showError(e); }
}
watch(selectedBaseId, () => { selectedSessionId.value = ''; messages.value = []; loadSessions(); });

async function ask() {
  if (!question.value.trim() || !selectedBaseId.value) return;
  clearMsgs();
  busy.value = true;
  try {
    const payload: Record<string, any> = { knowledgeBaseId: selectedBaseId.value, question: question.value.trim() };
    if (selectedSessionId.value) payload.sessionId = selectedSessionId.value;
    const res = await ragCall<any>('/ask', { method: 'POST', body: JSON.stringify(payload) });
    selectedSessionId.value = res.sessionId;
    question.value = '';
    await Promise.all([loadSessions(), loadMessages()]);
  } catch (e) { showError(e); }
  finally { busy.value = false; }
}
function newSession() { selectedSessionId.value = ''; messages.value = []; }
</script>

<template>
  <AppShell>
    <RagPageHeader title="智能问答" subtitle="基于知识库检索与 DeepSeek 的引用溯源问答" :status="status">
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
            <label class="field">会话
              <select v-model="selectedSessionId" class="auth-input" @change="loadMessages">
                <option value="">+ 新会话</option>
                <option v-for="s in sessions" :key="s.id" :value="s.id">{{ s.title || s.id }}</option>
              </select>
            </label>
            <button class="btn btn-sm" @click="newSession">新建会话</button>
          </div>
        </div>
        <div v-if="!selectedBaseId" class="empty">请先创建并选择知识库。</div>
        <template v-else>
          <div class="rag-chat">
            <div v-if="!messages.length" class="empty">输入问题开始提问，回答会附带知识库引用来源。</div>
            <div v-for="m in messages" :key="m.id" class="rag-msg" :class="m.role === 'user' ? 'rag-msg-user' : 'rag-msg-a'">
              <div class="rag-role">{{ m.role === 'user' ? '我' : '助手' }}</div>
              <div class="rag-body">{{ m.content }}</div>
              <div v-if="citationsOf(m).length" class="rag-cites">
                <div v-for="c in citationsOf(m)" :key="c.chunkId" class="rag-cite">
                  <span class="badge badge-info">[{{ c.index }}]</span> {{ c.fileName }} · 相似度 {{ Number(c.score || 0).toFixed(3) }}
                  <div class="ts">{{ c.content }}</div>
                </div>
              </div>
            </div>
          </div>
          <div class="rag-ask">
            <input v-model="question" class="auth-input" placeholder="根据知识库内容提问，按 Enter 发送" @keydown.enter.prevent="ask" />
            <button class="btn btn-primary" :disabled="busy || !question.trim()" @click="ask">{{ busy ? '回答中…' : '发送' }}</button>
          </div>
        </template>
      </div>
    </RagPageHeader>
  </AppShell>
</template>

<style scoped>
.rag-toolbar { display: flex; gap: 8px; align-items: center; flex-wrap: wrap; }
.rag-toolbar .field { display: flex; align-items: center; gap: 6px; margin: 0; }
.rag-toolbar .auth-input { min-width: 180px; }
.rag-chat { max-height: 460px; overflow-y: auto; padding: 12px; display: flex; flex-direction: column; gap: 10px; }
.rag-msg { max-width: 82%; padding: 10px 12px; border-radius: 10px; border: 0.5px solid var(--border); background: var(--secondary); }
.rag-msg-user { align-self: flex-end; }
.rag-msg-a { align-self: flex-start; }
.rag-role { font-size: 12px; color: var(--muted-foreground); margin-bottom: 4px; }
.rag-body { white-space: pre-wrap; line-height: 1.6; }
.rag-cites { margin-top: 8px; display: flex; flex-direction: column; gap: 6px; font-size: 12px; }
.rag-cite { padding: 6px 8px; border-radius: 6px; border: 0.5px solid var(--border); }
.rag-ask { display: flex; gap: 8px; margin-top: 12px; }
.rag-ask .auth-input { flex: 1; }
</style>
