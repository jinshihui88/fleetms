<script setup lang="ts">
import { ref } from 'vue';
import { useRouter } from 'vue-router';
import { useAuthStore } from '../stores/auth';

const auth = useAuthStore();
const router = useRouter();
const name = ref('');
const email = ref('');
const password = ref('');
const error = ref('');
const busy = ref(false);

async function onSubmit() {
  error.value = '';
  busy.value = true;
  try {
    await auth.register({ name: name.value, email: email.value, password: password.value });
    await auth.login({ email: email.value, password: password.value });
    router.push('/orgs/new');
  } catch (e: any) {
    error.value = e.message || 'Registration failed.';
  } finally {
    busy.value = false;
  }
}
</script>

<template>
  <div class="auth-page">
    <div class="card auth-card">
      <h1>Create account</h1>
      <p class="subtitle">Start managing your fleet</p>
      <div v-if="error" class="alert alert-error">{{ error }}</div>
      <form @submit.prevent="onSubmit">
        <div class="field"><label>Name</label><input v-model="name" required /></div>
        <div class="field"><label>Email</label><input v-model="email" type="email" required /></div>
        <div class="field"><label>Password</label><input v-model="password" type="password" required minlength="8" /></div>
        <button class="btn btn-primary" style="width:100%" :disabled="busy">Register</button>
      </form>
      <div class="auth-footer"><router-link to="/sign-in">Back to sign in</router-link></div>
    </div>
  </div>
</template>
