# TaskFlow — On-Device Testing Checklist

Use this checklist to verify all features on your Samsung device after launching the app.

**Test Credentials (all use password `Password123!`):**

| Name | Role | Email |
| :--- | :--- | :--- |
| **Ava Thompson** | `org_admin` | `ava.admin@nimbusdigital.test` |
| **Marcus Lee** | `member` | `marcus.member@nimbusdigital.test` |
| **Daniel Osei** | `org_admin` | `daniel.admin@harborlightstudios.test` |
| **Elena Vargas** | `member` | `elena.member@harborlightstudios.test` |

---

## 1. Authentication

- [ ] App shows **Splash Screen** with animated logo on launch
- [ ] Auto-redirected to **Login Page**
- [ ] Login with **wrong password** shows an inline error message
- [ ] Login as `ava.admin@nimbusdigital.test` / `Password123!` → navigates to Projects
- [ ] Back button **cannot** return to Login after authentication

---

## 2. Dashboard

- [ ] Tap the 📊 dashboard icon in the top bar → opens **Dashboard**
- [ ] Dashboard shows summary stats (Projects, Total Tasks, My Tasks, Completed, Overdue)
- [ ] Notification bell shows **unread badge** count
- [ ] "View All" button navigates to the Projects page
- [ ] Tapping a project card navigates to Task List
- [ ] **Back arrow** in Dashboard App Bar returns to Projects *(fixed)*

---

## 3. Multi-Tenant Isolation

- [ ] Projects list shows **only Nimbus Digital projects** when logged in as Ava
- [ ] Logout and login as `daniel.admin@harborlightstudios.test` → sees **only Harborlight Studios** projects
- [ ] Zero cross-organisation data visible

---

## 4. Project Management

- [ ] Project list loads with **shimmer skeleton** loader briefly
- [ ] **Pull-to-refresh** (swipe down) reloads the project list
- [ ] **Create** a new project via the `+` FAB → appears in list
- [ ] **Edit** a project (long-press or details → Edit) → changes persist
- [ ] **Delete** project as Admin → confirmation dialog appears → project removed
- [ ] Login as **member** (`marcus.member@nimbusdigital.test`) → delete action is **blocked**

---

## 5. Task Management

- [ ] Open a project → Task list loads
- [ ] **Empty state** shown if no tasks exist
- [ ] Tap FAB `+` to **create** a task with title, description, priority, and due date
- [ ] **Edit** a task → changes reflect in list immediately
- [ ] **Delete** a task → removed from list
- [ ] **Change Status**: `todo` → `in_progress` → `done`
- [ ] **Change Priority**: `low` → `medium` → `high` → `urgent`

---

## 6. Task Filtering

- [ ] Filter icon opens the **filter panel**
- [ ] Filter by **Status** (e.g. `In Progress`) — list updates instantly
- [ ] Filter by **Priority** (e.g. `Urgent`)
- [ ] Filter by **Due Date Range**
- [ ] Filter by **Assignee**
- [ ] **Clear all filters** resets the full unfiltered list

---

## 7. Task Assignment

- [ ] Open a task → Assignee section visible
- [ ] Dropdown shows **only org members** (Nimbus Digital members for Ava)
- [ ] **Assign** a member → Avatar and name displayed on task card
- [ ] **Unassign** → reverts to unassigned state

---

## 8. Authorization Boundaries

- [ ] Login as `marcus.member` → attempt to **delete a project** → action blocked with error
- [ ] Login as `daniel.admin` → task assignment dropdown shows **no Nimbus members** (only Harborlight)

---

## 9. Notifications

- [ ] Tap the 🔔 bell icon → opens **Notifications screen**
- [ ] **Back arrow** returns to Projects *(fixed)*
- [ ] Unread notifications show a badge counter on the bell
- [ ] Tap **"Mark all read"** → badge clears

---

## 10. Profile

- [ ] Tap the 👤 profile icon → opens **Profile & Settings**
- [ ] **Back arrow** returns to Projects *(fixed)*
- [ ] User name, email, org, and role display correctly
- [ ] **Logout** button clears session and returns to Login
- [ ] After logout, navigating to `/projects` redirects to Login

---

## 11. Error Scenario Simulation (Debug Drawer)

> Open **Debug Drawer** via the 🐛 bug icon in the top bar

- [ ] Select **404 Not Found** → reload shows "not found" error view
- [ ] Select **Timeout** → loading times out → error card with **Try Again** button
- [ ] Select **Validation Error** → form shows field-level error prompts
- [ ] Select **500 Server Error** → generic server outage error card displayed
- [ ] Select **Normal** → app returns to regular mock behaviour

---

## 12. Offline Mode

> Open **Debug Drawer** → Connectivity → Offline

- [ ] Yellow **offline banner** appears: *"You are offline. Showing cached data where available."*
- [ ] Projects and Tasks from **last online session still visible** (Hive cache)
- [ ] Switch back to **Online** → banner disappears, live data resumes

---

## 13. Token Expiry & Auto-Refresh

> Open **Debug Drawer** → Token Controls

- [ ] Tap **Expire Access Token** → trigger an action → app **silently refreshes token** (no logout)
- [ ] Tap **Expire Refresh Token** → trigger an action → **redirected to Login** (full session expiry)

---

## 14. Theme & UI

- [ ] Tap 🌙/☀️ icon in app bar → switches **Light / Dark mode** instantly
- [ ] Close and reopen app → **theme preference persists**
- [ ] Page transitions are **smooth and animated**
- [ ] Skeleton / shimmer loaders visible during data fetches

---

## 15. Build Verification

- [ ] `flutter analyze` → exits with **0 errors**
- [ ] `flutter test` → **396/396 tests passing**
- [ ] `flutter test test/integration/app_integration_test.dart` → **6/6 suites passing**
