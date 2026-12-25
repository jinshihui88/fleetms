<script setup lang="ts">
import { onMounted, onUnmounted, ref, watch } from 'vue';
import * as echarts from 'echarts';

const props = defineProps<{ options: Record<string, any> }>();
const el = ref<HTMLDivElement | null>(null);
let chart: echarts.ECharts | null = null;
let resizeObserver: ResizeObserver | null = null;

function render() {
  if (!el.value) return;
  chart = chart || echarts.init(el.value);
  chart.setOption({
    backgroundColor: 'transparent',
    tooltip: { trigger: 'axis' },
    grid: { left: 36, right: 16, top: 24, bottom: 28 },
    ...props.options
  });
}
onMounted(() => {
  render();
  if (el.value && typeof ResizeObserver !== 'undefined') {
    resizeObserver = new ResizeObserver(() => chart?.resize());
    resizeObserver.observe(el.value);
  }
});
watch(() => props.options, render, { deep: true });
onUnmounted(() => {
  resizeObserver?.disconnect();
  chart?.dispose();
});
</script>

<template><div ref="el" class="chart"></div></template>
