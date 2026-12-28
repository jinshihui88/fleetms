<script setup lang="ts">
defineProps<{ title: string; subtitle: string; status: Record<string, any> }>();
</script>

<template>
  <div class="content">
    <div class="card-header">
      <div>
        <h1 class="th">{{ title }}</h1>
        <p class="ts">{{ subtitle }}</p>
      </div>
      <div class="rag-status">
        <span class="badge" :class="status.milvus ? 'badge-success' : 'badge-danger'">Milvus {{ status.milvus ? '正常' : '不可用' }}</span>
        <span class="badge" :class="status.embeddingConfigured ? 'badge-success' : 'badge-warning'">Embedding {{ status.embeddingConfigured ? '已配置' : '未配置' }}</span>
        <span class="badge" :class="status.deepseekConfigured ? 'badge-success' : 'badge-warning'">DeepSeek {{ status.deepseekConfigured ? '已配置' : '未配置' }}</span>
      </div>
    </div>
    <slot />
  </div>
</template>

<style scoped>
.rag-status { display: flex; gap: 8px; align-items: center; flex-wrap: wrap; }
</style>
