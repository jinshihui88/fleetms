import { createRouter, createWebHistory, type RouteRecordRaw } from 'vue-router';
import { useAuthStore } from '../stores/auth';
import { RESOURCES } from '../api/resources';

import SignInView from '../views/SignInView.vue';
import RegisterView from '../views/RegisterView.vue';
import WorkspacePicker from '../views/WorkspacePicker.vue';
import DashboardView from '../views/DashboardView.vue';
import ResourceListView from '../views/ResourceListView.vue';
import ResourceShowView from '../views/ResourceShowView.vue';
import ReportsView from '../views/ReportsView.vue';
import VehicleImportView from '../views/VehicleImportView.vue';
import InspectionFormBuilderView from '../views/InspectionFormBuilderView.vue';
import SettingsView from '../views/SettingsView.vue';
import CalendarView from '../views/CalendarView.vue';
import AdminView from '../views/AdminView.vue';
import KnowledgeBaseView from '../views/KnowledgeBaseView.vue';
import RagDocumentsView from '../views/RagDocumentsView.vue';
import RagChatView from '../views/RagChatView.vue';

const orgRoutes: RouteRecordRaw[] = [
  { path: '', name: 'dashboard', component: DashboardView },
  { path: 'knowledge-base', name: 'rag-bases', component: KnowledgeBaseView },
  { path: 'rag-documents', name: 'rag-documents', component: RagDocumentsView },
  { path: 'rag-chat', name: 'rag-chat', component: RagChatView },
  { path: 'calendar', name: 'calendar', component: CalendarView },
  { path: 'reports', name: 'reports', component: ReportsView },
  { path: 'reports/:kind', name: 'report-kind', component: ReportsView },
  { path: 'settings', name: 'settings', component: SettingsView, props: { tab: 'profile' } },
  { path: 'organization-settings', name: 'org-settings', component: SettingsView, props: { tab: 'organization' } },
  { path: 'profile', name: 'profile', component: SettingsView, props: { tab: 'profile' } },
  { path: 'billing', name: 'billing', component: SettingsView, props: { tab: 'billing' } },
  { path: 'users', name: 'users', component: SettingsView, props: { tab: 'users' } },
  { path: 'users/:userId', name: 'user-show', component: SettingsView, props: { tab: 'users' } },
  { path: 'vehicles/import', name: 'vehicle-import', component: VehicleImportView },
  { path: 'inspection-forms/:id/build', name: 'inspection-builder', component: InspectionFormBuilderView },
  { path: 'notifications', name: 'notifications', component: ResourceListView, props: { resourceType: 'notification' } }
];

const reserved = new Set(['', 'calendar', 'reports', 'settings', 'organization-settings', 'profile',
  'billing', 'users', 'notifications', 'vehicles/import']);

// Generate list / new / show / edit routes for every JSON:API resource, preserving
// the original /o/:org_id/<feature> URL structure from Phoenix Router.
Object.values(RESOURCES).forEach(res => {
  if (reserved.has(res.path)) return;
  if (res.path === 'inspection-forms') {
    orgRoutes.push({ path: res.path, name: `res-${res.type}`, component: ResourceListView, props: { resourceType: res.type } });
    orgRoutes.push({ path: `${res.path}/new`, name: `res-${res.type}-new`, component: ResourceListView, props: { resourceType: res.type, create: true } });
    return;
  }
  orgRoutes.push({ path: res.path, name: `res-${res.type}`, component: ResourceListView, props: { resourceType: res.type } });
  orgRoutes.push({ path: `${res.path}/new`, name: `res-${res.type}-new`, component: ResourceListView, props: { resourceType: res.type, create: true } });
  orgRoutes.push({ path: `${res.path}/:id`, name: `res-${res.type}-show`, component: ResourceShowView, props: { resourceType: res.type } });
  orgRoutes.push({ path: `${res.path}/:id/edit`, name: `res-${res.type}-edit`, component: ResourceListView, props: { resourceType: res.type, edit: true } });
});

const routes: RouteRecordRaw[] = [
  { path: '/sign-in', name: 'sign-in', component: SignInView },
  { path: '/register', name: 'register', component: RegisterView },
  { path: '/forgot-password', name: 'forgot-password', component: SignInView, props: { mode: 'forgot' } },
  { path: '/password-reset/:token', name: 'password-reset', component: SignInView, props: { mode: 'reset' } },
  { path: '/invitations/:token', name: 'invitation', component: SignInView, props: { mode: 'invitation' } },
  { path: '/orgs', name: 'orgs', component: WorkspacePicker },
  { path: '/orgs/new', name: 'orgs-new', component: WorkspacePicker, props: { create: true } },
  { path: '/admin', name: 'admin', component: AdminView },
  { path: '/admin/:section', name: 'admin-section', component: AdminView },
  { path: '/', redirect: '/o/kabwe-haulage' },
  {
    path: '/o/:orgId',
    name: 'org-root',
    component: DashboardView,
    children: [] // keep /o/:orgId exact via the route below
  },
  ...orgRoutes.map(r => ({ ...r, path: `/o/:orgId/${r.path}` })),
  // /o/:orgId exact route overrides the parent redirect behaviour
  { path: '/o/:orgId', name: 'org-dashboard', component: DashboardView },
  { path: '/:pathMatch(.*)*', redirect: '/' }
];

// Remove the placeholder parent with children to avoid nested rendering.
const cleaned = routes.filter(r => r.name !== 'org-root');

export const router = createRouter({
  history: createWebHistory(),
  routes: cleaned
});

router.beforeEach(async to => {
  const auth = useAuthStore();
  const publicPages = ['sign-in', 'register', 'forgot-password', 'password-reset', 'invitation'];
  if (publicPages.includes(String(to.name))) return true;
  if (!auth.token) return { name: 'sign-in' };
  if (!auth.organizations.length) await auth.loadSession();
  if (to.params.orgId && auth.organizations.length && !auth.currentOrg) {
    auth.selectOrg(String(to.params.orgId));
  }
  return true;
});
