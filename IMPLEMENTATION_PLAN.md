# TaskFlow — Flutter Project Implementation Plan

> **Source:** `Flutter Assignment __ TaskFlow.pdf` + `mock-data.json`
> **Stack:** Flutter (Dart) | Riverpod (state management) | GoRouter (navigation) | Freezed (models) | Dio (HTTP client, for future API swap)

---

## Overview

TaskFlow is a lightweight project management system. Users belong to organizations, manage projects and tasks, assign work, and receive notifications. This app is built entirely against local mock JSON data — no live backend — but every layer is structured so a real API can be swapped in later.

---

## Architecture

```
lib/
├── main.dart # App entry, providers setup
├── app/
│ ├── app.dart # MaterialApp / GoRouter config
│ └── routes/
│ └── app_router.dart # Route definitions
├── core/
│ ├── constants/
│ │ ├── app_strings.dart
│ │ ├── app_assets.dart # asset paths (mock-data.json)
│ │ └── app_colors.dart
│ ├── theme/
│ │ └── app_theme.dart
│ ├── utils/
│ │ ├── extensions.dart
│ │ └── date_formatter.dart
│ └── errors/
│ ├── app_exception.dart # base exception class
│ ├── api_exception.dart
│ ├── auth_exception.dart
│ └── network_exception.dart
├── data/
│ ├── datasources/
│ │ ├── mock_datasource.dart # reads mock-data.json
│ │ ├── local_storage_datasource.dart # SecureStorage / Hive
│ │ └── network_datasource.dart # Dio-based (for future swap)
│ ├── models/
│ │ ├── organization_model.dart
│ │ ├── user_model.dart
│ │ ├── org_member_model.dart
│ │ ├── project_model.dart
│ │ ├── task_model.dart
│ │ ├── comment_model.dart
│ │ ├── notification_model.dart
│ │ ├── login_request_model.dart
│ │ ├── login_response_model.dart
│ │ └── auth_mock_model.dart
│ ├── repositories/
│ │ ├── auth_repository.dart
│ │ ├── organization_repository.dart
│ │ ├── project_repository.dart
│ │ ├── task_repository.dart
│ │ ├── user_repository.dart
│ │ ├── notification_repository.dart
│ │ └── impl/
│ │ ├── auth_repository_impl.dart
│ │ ├── project_repository_impl.dart
│ │ ├── task_repository_impl.dart
│ │ └── ...
│ └── services/
│ ├── auth_token_service.dart # JWT simulation, expiry, refresh
│ └── connectivity_service.dart # offline simulation
├── domain/
│ ├── entities/
│ │ ├── organization.dart
│ │ ├── user.dart
│ │ ├── org_member.dart
│ │ ├── project.dart
│ │ ├── task.dart
│ │ ├── comment.dart
│ │ └── notification.dart
│ └── usecases/
│ ├── login.dart
│ ├── logout.dart
│ ├── get_projects.dart
│ ├── create_project.dart
│ ├── get_tasks.dart
│ ├── create_task.dart
│ ├── update_task.dart
│ ├── delete_task.dart
│ ├── assign_task.dart
│ ├── get_org_members.dart
│ └── refresh_token.dart
├── presentation/
│ ├── providers/ # Riverpod providers
│ │ ├── auth_provider.dart
│ │ ├── project_provider.dart
│ │ ├── task_provider.dart
│ │ ├── user_provider.dart
│ │ └── notification_provider.dart
│ ├── pages/
│ │ ├── splash_page.dart
│ │ ├── login_page.dart
│ │ ├── register_page.dart
│ │ ├── home_page.dart # Dashboard
│ │ ├── projects/
│ │ │ ├── project_list_page.dart
│ │ │ ├── project_detail_page.dart
│ │ │ └── project_form_page.dart
│ │ ├── tasks/
│ │ │ ├── task_list_page.dart
│ │ │ ├── task_detail_page.dart
│ │ │ └── task_form_page.dart
│ │ ├── profile_page.dart
│ │ └── notifications/
│ │ └── notification_list_page.dart
│ ├── widgets/
│ │ ├── common/
│ │ │ ├── loading_indicator.dart
│ │ │ ├── error_display.dart
│ │ │ ├── empty_state.dart
│ │ │ └── app_button.dart
│ │ ├── task/
│ │ │ ├── task_card.dart
│ │ │ ├── task_status_badge.dart
│ │ │ ├── task_priority_badge.dart
│ │ │ └── task_filter_bar.dart
│ │ ├── project/
│ │ │ ├── project_card.dart
│ │ │ └── project_summary.dart
│ │ └── user/
│ │ └── user_avatar.dart
│ └── themes/
│ ├── light_theme.dart
│ └── dark_theme.dart
├── di/
│ └── service_locator.dart # get_it / Riverpod provider scope
├── generated/
│ └── (Freezed generated files)
├── assets/
│ └── data/
│ └── mock-data.json
└── l10n/ # i18n (optional)
 └── app_localizations.dart
```

### Layer Responsibilities

| Layer | Responsibility |
|---|---|
| **Presentation** | UI widgets, state management, user events |
| **Domain** | Business logic, use cases, entity definitions |
| **Data** | Models, data sources, repository implementations |
| **Core** | Shared constants, theme, utilities, error classes |

---

## Phases

### Phase 1 — Project Foundation

**Goal:** Create a clean, buildable Flutter project with proper folder structure.

| Step | Deliverable |
|---|---|
| 1.1 | Create Flutter project (`flutter create taskflow`) |
| 1.2 | Set up folder structure per architecture diagram above |
| 1.3 | Add `mock-data.json` to `assets/data/` and declare in `pubspec.yaml` |
| 1.4 | Add required dependencies to `pubspec.yaml`: |
| | ```yaml |
| | dependencies: |
| | flutter_riverpod: ^2.5.0 |
| | riverpod_annotation: ^2.3.0 |
| | go_router: ^14.0.0 |
| | flutter_secure_storage: ^9.0.0 |
| | freezed_annotation: ^2.4.0 |
| | json_annotation: ^4.9.0 |
| | dio: ^5.4.0 |
| | intl: ^0.19.0 |
| | google_fonts: ^6.2.0 |
| | flutter_screenutil: ^5.9.0 |
| | equatable: ^2.0.5 |
| | 
| | dev_dependencies: |
| | build_runner: ^2.4.0 |
| | freezed: ^2.5.0 |
| | json_serializable: ^6.8.0 |
| | riverpod_generator: ^2.4.0 |
| | flutter_test: sdk: flutter |
| | mocktail: ^1.0.0 |
| | ``` |
| 1.5 | Configure `analysis_options.yaml` and `l10n.yaml` |
| 1.6 | Set up `main.dart` with `ProviderScope` wrapper |

**Definition of Done:** `flutter pub get` succeeds, project builds, folder structure matches diagram.

---

### Phase 2 — Data Layer (Models + Mock Data Source)

**Goal:** Parse `mock-data.json` into typed Dart models through a dedicated data source.

| Step | Deliverable |
|---|---|
| 2.1 | Define entity classes in `domain/entities/` |
| 2.2 | Create Freezed + json_serializable models in `data/models/` for: `Organization`, `User`, `OrgMember`, `Project`, `Task`, `Comment`, `Notification` |
| 2.3 | Create `MockDataSource` class that reads `mock-data.json` as an asset, parses each top-level key into a list of models |
| 2.4 | Add artificial network delay (300–800ms) to simulate latency |
| 2.5 | Implement simulated error mechanism — e.g., specific IDs trigger errors: |
| | - `"task_ERROR_404"` → simulated 404 |
| | - `"task_TIMEOUT"` → simulated timeout |
| | - `"task_VALIDATION_ERROR"` → simulated validation error |
| 2.6 | Define repository interfaces (`AuthRepository`, `ProjectRepository`, `TaskRepository`, `UserRepository`, `NotificationRepository`) in `data/repositories/` |

**Definition of Done:** All models parse correctly from JSON, MockDataSource returns typed lists, simulated errors are triggerable.

---

### Phase 3 — Authentication

**Goal:** Full login/logout flow with simulated JWT tokens and secure storage.

| Step | Deliverable |
|---|---|
| 3.1 | Implement `AuthTokenService` — handles: token storage, expiry check (15 min), simulated refresh flow |
| 3.2 | Implement `AuthRepositoryImpl` — validates credentials against `auth_mock.test_credentials`, returns mock tokens |
| 3.3 | Create `AuthProvider` (Riverpod) — manages `AuthState` (authenticated / unauthenticated / loading) |
| 3.4 | Build **Splash Page** — checks stored tokens on launch, redirects to Home or Login |
| 3.5 | Build **Login Page** — email/password form with validation, calls auth provider, shows error messages |
| 3.6 | Build **Register Page** — simulates success (no persistence required) |
| 3.7 | Wire up GoRouter with auth guards — unauthenticated users redirected to login |
| 3.8 | Implement **Logout** — clears SecureStorage tokens, returns to login |
| 3.9 | Implement token refresh interceptor in Dio (future-ready) |
| **Bonus** | Biometric unlock (local_auth package) |
| **Bonus** | Auto session timeout after inactivity |

**Definition of Done:** Login works with mock credentials, tokens stored securely, token expiry simulated, logout works, deep-link guard blocks unauthenticated access.

---

### Phase 4 — Projects (Read + CRUD)

**Goal:** Project listing scoped to the user's org, with full create/edit/delete.

| Step | Deliverable |
|---|---|
| 4.1 | Implement `ProjectRepositoryImpl` — read projects filtered by `org_id` |
| 4.2 | Create `ProjectProvider` with state: `initial → loading → success → empty → error` |
| 4.3 | Build **Project List Page** — pull-to-refresh, cards showing name, description, task count, loading/empty/error states |
| 4.4 | Build **Project Detail Page** — task summary by status (todo/in_progress/review/done), list of tasks |
| 4.5 | Implement create/edit project — updates local in-memory state |
| 4.6 | Implement delete with confirmation dialog |
| 4.7 | Add authorization check in repository: only `org_admin` role can delete |
| 4.8 | Refresh view after any mutation |

**Definition of Done:** User sees only their org's projects, CRUD works, non-admin delete blocked at repo level, UI refreshes.

---

### Phase 5 — Tasks (Full CRUD + Status Management)

**Goal:** Complete task management — list, filter, create, edit, update status/priority.

| Step | Deliverable |
|---|---|
| 5.1 | Implement `TaskRepositoryImpl` — read/write tasks scoped to a project |
| 5.2 | Create `TaskProvider` with full state management |
| 5.3 | Build **Task List Page** — cards with title, priority badge, status badge, assignee, due date |
| 5.4 | Implement filters: status, priority, assignee, due-date range |
| 5.5 | Build **Task Detail Page** — full description, comments list, assignee info |
| 5.6 | Build **Task Create/Edit Form** — title, description, priority, status, due date, assignee |
| 5.7 | Implement status update (todo → in_progress → review → done) |
| 5.5 | Implement delete with confirmation |
| 5.6 | Loading, empty, and error states for all task screens |

**Definition of Done:** Tasks fully CRUD-able, filters work, status transitions visible, all states handled.

---

### Phase 6 — Task Assignment & Users

**Goal:** Assign/unassign users to tasks with org-scoped validation.

| Step | Deliverable |
|---|---|
| 6.1 | Implement `UserRepositoryImpl` — fetch users for current org from `org_members` + `users` |
| 6.2 | Build user picker for task assignment (dropdown / bottom sheet) |
| 6.3 | Implement assign/unassign logic in `TaskRepositoryImpl` |
| 6.4 | Add business-logic validation: reject assignment of user from a different org |
| 6.5 | Display current assignee with avatar in task card and detail |
| 6.6 | Refresh task state after assignment change |

**Definition of Done:** Users can be assigned/unassigned from tasks, org-boundary enforced in business logic, UI updates correctly.

---

### Phase 7 — State Management Polish

**Goal:** Ensure consistent, clean state management across all features.

| Step | Deliverable |
|---|---|
| 7.1 | Audit all providers for consistent `AsyncValue` patterns (loading, data, error) |
| 7.2 | Remove any `setState` usage in feature screens — move logic to providers |
| 7.3 | Ensure no widget reads data source directly (must go through repository → provider) |
| 7.4 | Implement optimistic updates for task status changes |
| 7.5 | Add pull-to-refresh on all list screens |

**Definition of Done:** All state flows through Riverpod providers, no direct data access in widgets, consistent error handling.

---

### Phase 8 — Offline Awareness & Error Handling

**Goal:** Simulate offline mode and demonstrate robust error UI.

| Step | Deliverable |
|---|---|
| 8.1 | Implement `ConnectivityService` with a debug toggle (airplane mode simulation) |
| 8.2 | Implement local persistence (Hive or SharedPreferences) for last-loaded project/task data |
| 8.3 | When offline: show cached data with "offline" indicator, queue mutations |
| 8.4 | Ensure app doesn't crash when offline — graceful degradation |
| 8.5 | Verify all three simulated error states work: |
| | - 404 (task not found) |
| | - Timeout |
| | - Validation error |
| 8.6 | Build reusable `ErrorDisplay` and `EmptyState` widgets |

**Definition of Done:** Offline toggle works, cached data visible, no crashes, all error states demonstrable.

---

### Phase 9 — Home/Dashboard + Notifications

**Goal:** Central dashboard and notification inbox.

| Step | Deliverable |
|---|---|
| 9.1 | Build **Home/Dashboard Page** — overview of assigned tasks, overdue items, project summary |
| 9.2 | Build **Notification List Page** — reads from `notifications` in mock data |
| 9.3 | Tapping a notification navigates to the relevant task |
| 9.4 | Add notification badge on app bar showing unread count |

**Definition of Done:** Dashboard gives useful project/task overview, notifications navigable.

---

### Phase 10 — UI Polish + Responsive Design

**Goal:** Consistent, polished UI across screen sizes.

| Step | Deliverable |
|---|---|
| 10.1 | Implement consistent color scheme and typography via `AppTheme` |
| 10.2 | Add dark mode support (ThemeData + provider toggle) |
| 10.3 | Add `flutter_screenutil` for responsive sizing |
| 10.4 | Add skeleton loading placeholders |
| 10.5 | Add subtle animations (page transitions, list item animations) |
| 10.6 | Tablet layout — wider cards, side-by-side project/task views |
| 10.7 | Accessibility labels on all interactive elements |

**Definition of Done:** App looks polished in both themes, responsive on phone and tablet.

---

### Phase 11 — Testing

**Goal:** Comprehensive test coverage per assignment requirements.

| Step | Deliverable |
|---|---|
| 11.1 | **Unit tests** for: |
| | - Auth logic (login validation, token expiry, refresh) |
| | - Task filtering logic |
| | - Input validation |
| 11.2 | **Widget tests** for: |
| | - Login form validation |
| | - Task list (loading / empty / error / success states) |
| | - Task status update UI |
| 11.3 | **Integration tests** for: |
| | - Full login flow (with mock credentials) |
| | - Project listing |
| | - Task listing |
| | - Create/update task |
| | - Task assignment |
| 11.4 | Mock data layer in all tests (no real file I/O dependency) |
| 11.5 | Run `flutter test --coverage` and review report |

**Definition of Done:** All 11 unit/widget/integration tests pass, coverage report generated, no tests depend on real network.

---

### Phase 12 — Documentation & Production Readiness

**Goal:** Complete documentation and a buildable release APK.

| Step | Deliverable |
|---|---|
| 12.1 | Write **README.md** with: |
| | - Project overview and architecture explanation |
| | - Folder structure |
| | - State management approach (Riverpod) |
| | - Mock data layer explanation |
| | - Auth/token flow (simulated) |
| | - Setup instructions (Flutter/Dart version, run, test, build APK) |
| | - How to trigger each simulated error/offline state |
| | - Known limitations and technical decisions |
| 12.2 | Write **ARCHITECTURE.md** — data flow diagram, layer communication, auth flow diagram |
| 12.3 | Verify `flutter pub get` works clean |
| 12.4 | Verify `flutter run` on Android (and iOS if applicable) |
| 12.5 | Generate release APK: `flutter build apk --release` |
| 12.6 | Clean up debug logging, ensure no tokens/secrets in committed code |
| 12.7 | Clean git history (squash WIP commits, feature branches merged) |

**Definition of Done:** README + ARCHITECTURE.md complete, release APK builds, repo has clean commit history.

---

## Mock Data Summary

| Collection | Count | Used For |
|---|---|---|
| `organizations` | 2 | Org-scoping, admin check |
| `users` | 5 | Login, assignment, profiles |
| `org_members` | 5 | Role-based access (org_admin / member) |
| `projects` | 3 | Project CRUD, task counts |
| `tasks` | 15 | Task CRUD, status/priority, assignment |
| `comments` | 4 | Task discussion display |
| `notifications` | 3 | Notification inbox |
| `auth_mock` | 4 | Login simulation + token response |

### Test Credentials

| Email | Role | Org |
|---|---|---|
| `ava.admin@nimbusdigital.test` | org_admin | Nimbus Digital |
| `marcus.member@nimbusdigital.test` | member | Nimbus Digital |
| `daniel.admin@harborlightstudios.test` | org_admin | Harborlight Studios |
| `elena.member@harborlightstudios.test` | member | Harborlight Studios |

*(Password for all: `Password123!`)*

---

## Simulated Error Triggers (for reviewer testing)

| Trigger | Behavior |
|---|---|
| Use task ID `"task_ERROR_404"` | Simulated 404 — task not found |
| Use task ID `"task_TIMEOUT"` | Simulated network timeout |
| Use task ID `"task_VALIDATION_ERROR"` | Simulated validation error |
| Toggle connectivity switch in debug drawer | App enters offline mode, shows cached data |
| Wait 15 minutes after login | Token expires, triggers refresh flow (or re-login) |

---

## Next Steps

Review these phases. Let me know:
1. Which phase to start with
2. Any changes to architecture, tech choices, or priorities
3. Any additions or removals from the plan

I will implement phase by phase based on your feedback.
