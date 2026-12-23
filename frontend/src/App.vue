<script setup lang="ts">
import { onMounted } from 'vue';
import { useRoute } from 'vue-router';
import { useAuthStore } from './stores/auth';

const route = useRoute();
const auth = useAuthStore();
onMounted(() => { if (auth.token && !auth.organizations.length) auth.loadSession(); });
</script>

<template>
  <router-view :key="route.fullPath" />
</template>
