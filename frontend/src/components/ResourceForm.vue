<script setup lang="ts">
import { reactive, watch } from 'vue';
import type { FieldDef } from '../api/resources';

const props = defineProps<{ fields: FieldDef[]; modelValue: Record<string, any> }>();
const emit = defineEmits<{ (e: 'update:modelValue', value: Record<string, any>): void }>();

const form = reactive<Record<string, any>>({});

watch(() => props.modelValue, value => {
  Object.keys(form).forEach(k => delete form[k]);
  Object.assign(form, value);
}, { immediate: true, deep: true });

watch(form, value => emit('update:modelValue', { ...value }), { deep: true });

function onInput(key: string, e: Event) {
  const target = e.target as HTMLInputElement;
  form[key] = target.type === 'checkbox' ? target.checked : target.value;
}
</script>

<template>
  <div class="form-grid">
    <div v-for="field in fields" :key="field.key" class="field" :class="{ full: field.full || field.type === 'textarea' }">
      <label :for="`f-${field.key}`">{{ field.label }}<span v-if="field.required" style="color:var(--danger)"> *</span></label>
      <input
        v-if="field.type === 'checkbox'"
        :id="`f-${field.key}`"
        type="checkbox"
        :checked="!!form[field.key]"
        @change="onInput(field.key, $event)"
      />
      <select
        v-else-if="field.type === 'select'"
        :id="`f-${field.key}`"
        :value="form[field.key] ?? ''"
        @change="onInput(field.key, $event)"
      >
        <option value="">— Select —</option>
        <option v-for="opt in field.options" :key="opt" :value="opt">{{ opt }}</option>
      </select>
      <textarea
        v-else-if="field.type === 'textarea'"
        :id="`f-${field.key}`"
        rows="3"
        :value="form[field.key] ?? ''"
        @input="onInput(field.key, $event)"
      />
      <input
        v-else
        :id="`f-${field.key}`"
        :type="field.type === 'date' ? 'date' : field.type === 'datetime' ? 'datetime-local' : field.type === 'number' ? 'number' : 'text'"
        :step="field.type === 'number' ? 'any' : undefined"
        :value="form[field.key] ?? ''"
        @input="onInput(field.key, $event)"
      />
    </div>
  </div>
</template>
