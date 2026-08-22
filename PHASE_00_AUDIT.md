# Phase 0 — Requirement & Data Audit

> **Status:** Complete
> **DoD:** Data contract verified, relationship map documented, auth verified, required vs bonus features classified, error/offline scenarios defined.

---

## 0.1 Top-Level JSON Collections

The mock data is a **single Flutter asset** (`assets/data/mock-data.json`). It must be loaded through the data-source/repository layer — never directly from UI widgets.

| Collection | Count | Notes |
|---|---|---|
| `organizations` | 2 | Org-scoping root; all projects belong to one org |
| `users` | 5 | Login identities; assignment targets; profile source |
| `org_members` | 5 | Role per user per org: `org_admin` / `member` |
| `projects` | 3 | Belong to one org; aggregate task count (stale after mutations) |
| `tasks` | 15 | Belong to one project; 4 statuses × 4 priorities; nullable assignee |
| `comments` | 4 | Belong to one task; read-only for this assignment |
| `notifications` | 3 | Belong to one user; task-assignment events |
| `auth_mock` | 4 credentials | Test credentials + mock token response |

### Verification: All collections parse cleanly

- Every entity has a stable `id` field (`org_a1b2c3`, `user_001`, `proj_1001`, `task_2001`, `cmt_3001`, `notif_4001`).
- Foreign keys reference parent IDs consistently (verified against user's provided JSON).
- `tasks.assignee_id` is nullable — handles `null` (e.g., `task_2005`, `task_2009`, `task_2014`). UI must handle no-assignee without crashing (assignment explicitly listed as a known bug to handle in task_2010's description).
- `projects.task_count` is a denormalized integer — stale after mutations; must be recalculated from task list in UI.
- `comments` and `notifications` are read-only for this assignment (no create/update/delete required).

---

## 0.2 Relationship Map

```
organizations (1) ──┐
 ├── (1:N) ──► projects (1) ──► (1:N) ──► tasks (1) ──► (1:N) ──► comments
 │
 └── (1:N) ──► org_members (N:1) ──► users (1) ──► (1:N) ──► notifications (via task_id)
 └── assignee on tasks
```

### Entity graph detail

| Relationship | Type | Key field |
|---|---|---|
| org → project | 1:N | `project.org_id` |
| org → org_member | 1:N | `org_member.org_id` |
| org → user (through org_member) | N:N via join | `org_member.user_id` + `org_member.role` |
| project → task | 1:N | `task.project_id` |
| task → comment | 1:N | `comment.task_id` |
| user → task (as assignee) | 1:N | `task.assignee_id` |
| user → notification | 1:N | `notif.user_id` |
| notification → task | N:1 | `notif.task_id` |

### Org membership for authorization

| Org | Users | Roles |
|---|---|---|
| `org_a1b2c3` — Nimbus Digital | user_001 (Ava), user_002 (Marcus), user_003 (Priya) | Ava = `org_admin`, Marcus/Priya = `member` |
| `org_d4e5f6` — Harborlight Studios | user_004 (Daniel), user_005 (Elena) | Daniel = `org_admin`, Elena = `member` |

Cross-org assignment must be blocked: e.g., assigning Daniel (Harborlight) to a Nimbus task must fail at the business-logic layer.

---

## 0.3 Auth Verification

### Test credentials

| Email | Password | Org | Role |
|---|---|---|---|
| `ava.admin@nimbusdigital.test` | `Password123!` | Nimbus Digital (`org_a1b2c3`) | `org_admin` |
| `marcus.member@nimbusdigital.test` | `Password123!` | Nimbus Digital | `member` |
| `daniel.admin@harborlightstudios.test` | `Password123!` | Harborlight Studios | `org_admin` |
| `elena.member@harborlightstudios.test` | `Password123!` | Harborlight Studios | `member` |

### Token lifetimes (from `auth_mock.mock_login_response`)

| Token | Expiry (seconds) | Expiry (human) |
|---|---|---|
| `access_token` | 900 | 15 minutes |
| `refresh_token` | 604800 | 7 days |

### Mock login response shape

```json
{
 "access_token": "mock.access.token.short_lived",
 "refresh_token": "mock.refresh.token.long_lived",
 "access_token_expires_in_seconds": 900,
 "refresh_token_expires_in_seconds": 604800
}
```

### Security rules (from assignment)

- Do **not** store passwords locally.
- Do **not** log tokens or passwords.
- Mock credentials must be loaded through the data layer — not hardcoded in widgets.
- On refresh, generate a **new** mock access token (don't reuse the expired one).

### Session state to persist

```text
access_token
refresh_token
access_token_created_at ← needed for expiry check
refresh_token_created_at ← needed for refresh validity
user_id
org_id
role
```

### Refresh flow

1. Access token expired → check refresh token age vs 7 days
2. Refresh valid → generate new access token in memory, persist, continue
3. Refresh invalid/expired → force logout → login screen

For testing, inject a shorter token lifetime or provide a debug "expire access token now" action so reviewers don't have to wait 15 minutes.

---

## 0.4 Required vs Bonus Feature Matrix

### Required (must pass)

| Feature | Assignment ref |
|---|---|
| Project Setup & Architecture | Task 01 |
| Clean folder structure, no god classes | Task 01 |
| Separate data source from repository | Task 01 |
| Dependency injection | Task 01 |
| Splash / Session Check screen | Task 02 |
| Login screen | Task 02 |
| Register screen | Task 02 |
| Client-side input validation | Task 02 |
| Validate against `auth_mock.test_credentials` | Task 02 |
| Store access/refresh token securely | Task 02 |
| Simulate access token expiry (15 min) | Task 02 |
| Simulated refresh flow | Task 02 |
| Logout clears session | Task 02 |
| No passwords stored, no tokens logged | Task 02 |
| Credentials loaded through data layer | Task 02 |
| Project List (name, desc, task count, pull-to-refresh) | Task 03 |
| Project Details (status summary, task list) | Task 03 |
| Project CRUD (create/edit/delete) | Task 03 |
| Confirm before destructive actions | Task 03 |
| Projects scoped to logged-in user's org_id | Task 03 |
| Only `org_admin` can delete (enforced in business logic) | Task 03 |
| Task List (title, priority, status, assignee, due date) | Task 04 |
| Task filters (status, priority, assignee, due-date range) | Task 04 |
| Task CRUD | Task 04 |
| Update task status and priority | Task 04 |
| Assign / unassign user | Task 04, Task 05 |
| Task Detail screen | Task 04 |
| Loading, empty, and error states | Task 04, Task 06 |
| Display org members filtered to current org | Task 05 |
| Prevent assigning user from different org (business logic) | Task 05 |
| Proper state management (initial → loading → success → empty → error) | Task 06 |
| Centralized data source classes | Task 07 |
| Repository interface (swappable for HTTP later) | Task 07 |
| JSON serialization/deserialization | Task 07 |
| Simulated 404, timeout, validation error states | Task 07 |
| Artificial network delay (300–800ms) | Task 07 (bonus, but makes loading states demonstrable — treat as near-required) |
| Persist last-loaded project/task data locally | Task 08 |
| Connectivity toggle (debug) | Task 08 |
| Offline message + preserve loaded data + retry | Task 08 |
| Stale-data indicator | Task 08 |
| Responsive layouts, reusable components | Task 09 |
| Form validation, loading/empty/error, confirmation dialogs | Task 09 |
| Pull-to-refresh, proper navigation | Task 09 |
| Required screens: Splash, Login, Register, Home/Dashboard, Projects, Project Details, Task List, Task Details, Create/Edit Task, Profile/Settings | Task 09 |
| Unit tests: auth logic, task filtering, validation | Task 11 |
| Widget tests: login form, task list states, status update | Task 11 |
| Integration tests: login, project listing, task listing, create/update, assignment | Task 11 |
| README with all required sections | Task 12 |
| Architecture document | Task 12 |
| `flutter pub get` works | Task 13 |
| App runs without manual source-code modifications | Task 13 |
| Debug build + Release APK | Task 13 |
| No committed secrets / no unnecessary debug logging | Task 13 |
| Clean/meaningful commit history | Submission |

### Bonus (polish, not required for passing)

| Feature | Assignment ref |
|---|---|
| Biometric unlock for existing session | Task 02 |
| Auto session timeout after inactivity | Task 02 |
| Notifications/inbox screen | Task 10 |
| Tap notification → navigate to task | Task 10 |
| Dark mode | Task 09 |
| Tablet layout | Task 09 |
| Animations | Task 09 |
| Skeleton loading | Task 09 |
| Accessibility labels | Task 09 |
| i18n | Task 09 |
| Offline-first pending-operations queue that syncs on reconnect | Task 08 |
| Golden tests | Task 11 |
| Code coverage report | Task 11 |
| Request cancellation | Task 07 |

---

## 0.5 Error / Offline Scenario Definitions

These scenarios are defined here so the implementation in Phase 8 has a concrete contract. Each must be triggerable deterministically by a reviewer.

### Scenarios

| ID | Scenario | Trigger | Expected UI |
|---|---|---|---|
| `normal` | Healthy online operation | Default state | Normal data display |
| `offline` | Connectivity lost | Debug drawer toggle → "Offline" | Cached data + "You're offline — showing last synced at HH:MM" banner |
| `error_404` | Task not found | Debug drawer → Force scenario: 404 | Error view: "Task not found" + Retry button |
| `error_timeout` | Network timeout | Debug drawer → Force scenario: Timeout | Error view: "Request timed out" + Retry button |
| `error_validation` | Validation failure | Debug drawer → Force scenario: Validation Error | Error view: "Invalid request" + Retry button |
| `token_expired` | Access token expired | Debug drawer → "Expire access token now" | Automatic refresh attempt → success continues session, failure → login |

### Implementation approach

A **Debug Scenario Controller** (in `debug/mock_scenario_controller.dart`) holds the current scenario as an enum. The `MockDataSource` reads this controller before every operation and throws the corresponding exception.

```text
debug/
├── debug_settings_page.dart ← UI toggle (visible in debug mode only)
├── mock_scenario_controller.dart ← holds current scenario + forced error target
└── mock_scenario.dart ← enum: normal | offline | error_404 | error_timeout | error_validation
```

### Cache behavior per scenario

| Scenario | Read behavior | Write behavior |
|---|---|---|
| `normal` | MockDataSource → update cache | Allow mutations → persist to cache |
| `offline` | Return cached data + stale indicator | Block mutations with message: "You're offline — changes will sync when you reconnect" |
| `error_*` | Throw exception → UI shows error | N/A (read-only scenarios) |

### Retry behavior

Every error/offline state must have a **Retry** affordance. Retry re-attempts the same operation; if the scenario has been toggled back to `normal`, the retry succeeds and cache is refreshed.

---

## 0.6 Missing or Ambiguous Requirements — Resolved

| Question | Resolution |
|---|---|
| Can members view projects they didn't create? | Yes — all org members see all org projects. Authorization only restricts delete/manage-members. |
| Is the `task_count` on project authoritative? | No — recalculate from tasks after mutations. JSON value is seed-only. |
| Can comments be created? | Not required — display read-only from JSON. |
| Can notifications be marked as read? | Not required for passing, but unread badge counts should reflect `read: false`. |
| Is offline queue (bonus) required? | No — simple "block mutations when offline" is sufficient. |
| Do we use `get_it` for DI? | No — Riverpod providers are sufficient. `get_it` adds complexity without benefit here. |
| Should Dio be added for "future API swap"? | No — the repository interface is the swap boundary. Adding Dio without an actual HTTP repo adds unused surface area. |
| Does "register" persist? | No — simulate success; no persistence needed. |

---

## 0.7 Data Completeness Check

| Requirement | Source present? | Notes |
|---|---|---|
| At least 2 orgs | ✅ | `org_a1b2c3`, `org_d4e5f6` |
| At least one admin + one member per org | ✅ | Nimbus: Ava(admin), Marcus/Priya(member); Harborlight: Daniel(admin), Elena(member) |
| At least one project per org | ✅ | 2 Nimbus, 1 Harborlight |
| Tasks across all 4 statuses | ✅ | `todo`, `in_progress`, `review`, `done` all present |
| Tasks across all 4 priorities | ✅ | `low`, `medium`, `high`, `urgent` all present |
| Tasks with null assignee | ✅ | `task_2005`, `task_2009`, `task_2014` |
| Comments on tasks | ✅ | 4 comments across 2 tasks |
| Notifications for current user | ✅ | 3 notifications across 2 users |
| 4 test credentials (2 per org) | ✅ | 2 Nimbus, 2 Harborlight |
| Token expiry values | ✅ | 900s access, 604800s refresh |

**Verdict:** Mock data is complete and consistent. No gaps that would block implementation.

---

## 0.8 Implementation Risks

| Risk | Likelihood | Mitigation |
|---|---|---|
| `task_count` staleness causes inconsistent UI | Medium | Recalculate from task list on project detail screen; document the JSON field as seed-only |
| Null assignee causes crash on task card | High (explicit bug in task_2010 description) | Always guard assignee display with null check |
| 15-min token expiry is hard to test | Medium | Inject a token-lifetime parameter or provide debug "expire now" action |
| Hive cache diverges from in-memory state after mutations | Medium | Cache writes only on successful MockDataSource round-trip; invalidate on mutations |
| Freezed + json_serializable build_runner issues | Low | Pin versions; document exact versions in README |
| Reviewer can't trigger offline/error scenarios | Medium | Provide explicit debug drawer with toggles; document in README |

---

## Next Step

Phase 0 is complete. Tell me **"start Phase 1"** and I'll scaffold the Flutter project with the full folder structure, dependencies, and buildable `main.dart`. Or tell me if you want changes to anything in this audit before we write code.
