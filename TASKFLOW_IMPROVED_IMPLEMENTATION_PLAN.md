# TaskFlow — Flutter Technical Assignment
## Improved Implementation Plan

> **Source of truth:** TaskFlow assignment requirements + `mock-data.json`.
>
> **Goal:** Build a reviewer-friendly Flutter application that demonstrates clean architecture, Riverpod state management, a replaceable mock repository, simulated JWT authentication, role-based authorization, offline/cache behavior, robust UI states, and automated tests — without a real backend.

---

# 1. Implementation Strategy

The implementation should optimize for **assignment coverage, architectural clarity, testability, and reviewer experience** rather than adding unnecessary production infrastructure.

### Recommended stack

| Area | Choice | Reason |
|---|---|---|
| Framework | Flutter / Dart | Required |
| State | Riverpod | Clear async state + dependency injection |
| Navigation | GoRouter | Auth redirects + deep-link protection |
| Models | Freezed + json_serializable | Immutable models + reliable JSON parsing |
| Secure session | flutter_secure_storage | Required secure token storage |
| Local cache | Hive | Suitable for structured project/task cache |
| Validation | Small reusable validators | Easy unit testing |
| HTTP abstraction | Repository interfaces | Real API can replace mock implementation later |
| HTTP client | **Do not add initially** | No real network is required; add only if a future API adapter is actually implemented |
| Testing | flutter_test + mocktail + integration_test | Assignment coverage |

### Important principle

Do **not** make Dio, a network interceptor, or a fake HTTP server part of the core implementation just to satisfy "future API" readiness.

The correct abstraction is:

```text
Presentation
    ↓
Riverpod Providers / Notifiers
    ↓
Use Cases / Business Rules
    ↓
Repository Interface
    ↓
Mock Repository Implementation
    ↓
Mock Data Source + Local Cache
```

A future implementation can become:

```text
Repository Interface
    ↓
HTTP Repository Implementation
    ↓
REST API
```

No presentation or business-logic rewrite should be necessary.

---

# 2. Architecture

Use a **feature-oriented Clean Architecture** structure. It is easier to navigate than a large global `pages/`, `widgets/`, and `providers/` tree while still keeping layers separated.

```text
lib/
├── main.dart
│
├── app/
│   ├── app.dart
│   ├── router/
│   │   ├── app_router.dart
│   │   └── route_guards.dart
│   └── theme/
│       ├── app_theme.dart
│       ├── light_theme.dart
│       └── dark_theme.dart
│
├── core/
│   ├── constants/
│   │   ├── app_constants.dart
│   │   └── app_assets.dart
│   ├── errors/
│   │   ├── app_exception.dart
│   │   ├── auth_exception.dart
│   │   ├── authorization_exception.dart
│   │   ├── validation_exception.dart
│   │   ├── not_found_exception.dart
│   │   ├── timeout_exception.dart
│   │   └── offline_exception.dart
│   ├── storage/
│   │   ├── secure_storage_service.dart
│   │   └── cache_storage_service.dart
│   ├── utils/
│   │   ├── validators.dart
│   │   ├── date_utils.dart
│   │   └── result.dart
│   └── widgets/
│       ├── app_error_view.dart
│       ├── app_empty_view.dart
│       ├── app_loading_view.dart
│       ├── app_button.dart
│       └── stale_data_banner.dart
│
├── data/
│   ├── datasources/
│   │   ├── mock_data_source.dart
│   │   └── local_cache_data_source.dart
│   ├── models/
│   │   ├── organization_model.dart
│   │   ├── user_model.dart
│   │   ├── org_member_model.dart
│   │   ├── project_model.dart
│   │   ├── task_model.dart
│   │   ├── comment_model.dart
│   │   ├── notification_model.dart
│   │   ├── auth_credential_model.dart
│   │   └── auth_response_model.dart
│   └── repositories/
│       ├── auth_repository_impl.dart
│       ├── project_repository_impl.dart
│       ├── task_repository_impl.dart
│       ├── user_repository_impl.dart
│       └── notification_repository_impl.dart
│
├── domain/
│   ├── entities/
│   │   ├── organization.dart
│   │   ├── user.dart
│   │   ├── org_member.dart
│   │   ├── project.dart
│   │   ├── task.dart
│   │   ├── comment.dart
│   │   └── notification.dart
│   ├── repositories/
│   │   ├── auth_repository.dart
│   │   ├── project_repository.dart
│   │   ├── task_repository.dart
│   │   ├── user_repository.dart
│   │   └── notification_repository.dart
│   └── usecases/
│       ├── auth/
│       ├── projects/
│       ├── tasks/
│       └── users/
│
├── features/
│   ├── auth/
│   ├── home/
│   ├── projects/
│   ├── tasks/
│   ├── users/
│   ├── notifications/
│   └── profile/
│
└── debug/
    ├── debug_settings_page.dart
    ├── mock_scenario_controller.dart
    └── mock_scenario.dart
```

### Layer rules

- UI must never read JSON/assets directly.
- UI must never access Hive/Secure Storage directly.
- Domain must not depend on Flutter, Riverpod, Hive, or JSON.
- Repository interfaces belong to the domain layer.
- Repository implementations belong to the data layer.
- Mock scenario/error behavior belongs to the mock data infrastructure, not widgets.
- Authorization must be enforced in business logic even when the UI hides controls.

---

# 3. Mock Data Contract

The supplied file is a **single JSON asset**, not separate `auth_mock.json`, `users.json`, etc.

It contains these top-level collections:

```text
organizations
users
org_members
projects
tasks
comments
notifications
auth_mock
```

The JSON explicitly instructs the app to load it as a Flutter asset and parse each top-level key through the data-source/repository layer. fileciteturn0file1L2-L8

### Current dataset

- 2 organizations
- 5 users
- 5 organization memberships
- 3 projects
- 15 tasks
- 4 comments
- 3 notifications
- 4 authentication credentials

The organization/member mapping is important for authorization: Nimbus has Ava as `org_admin` and Marcus/Priya as members; Harborlight has Daniel as `org_admin` and Elena as member. fileciteturn0file1L50-L55

Projects and tasks are organization-scoped through project → org and task → project relationships. fileciteturn0file1L58-L84

---

# 4. Data Source Design

## 4.1 MockDataSource

Responsibilities:

1. Load `assets/data/mock-data.json`.
2. Parse JSON exactly once and keep the initial dataset in memory.
3. Expose typed collections.
4. Simulate latency.
5. Simulate errors.
6. Respect simulated offline mode.
7. Apply mutations to an in-memory working dataset.

Example conceptual API:

```dart
abstract interface class MockDataSource {
  Future<List<ProjectModel>> getProjects();
  Future<List<TaskModel>> getTasks();
  Future<AuthResponseModel> login(AuthCredentialModel credentials);

  Future<ProjectModel> createProject(...);
  Future<ProjectModel> updateProject(...);
  Future<void> deleteProject(String projectId);

  Future<TaskModel> createTask(...);
  Future<TaskModel> updateTask(...);
  Future<void> deleteTask(String taskId);
  Future<TaskModel> assignTask(String taskId, String? userId);
}
```

The repository should depend on this abstraction rather than Flutter asset APIs.

---

# 5. Repository Design

The repository interface should represent **business-facing operations**, not JSON implementation details.

Example:

```dart
abstract interface class TaskRepository {
  Future<List<Task>> getProjectTasks(String projectId);
  Future<Task> getTask(String taskId);
  Future<Task> createTask(CreateTaskRequest request);
  Future<Task> updateTask(UpdateTaskRequest request);
  Future<void> deleteTask(String taskId);
  Future<Task> assignTask(String taskId, String? userId);
}
```

Do not expose:

```dart
Future<Map<String, dynamic>> readJson();
```

That would leak the mock implementation into higher layers.

---

# 6. Request / Response Models

Even though there is no HTTP backend, use request objects for mutations.

Examples:

```text
LoginRequest
LoginResponse

CreateProjectRequest
UpdateProjectRequest

CreateTaskRequest
UpdateTaskRequest
AssignTaskRequest
```

This makes the repository API resemble a real backend without coupling the application to HTTP.

---

# 7. State Management

Use Riverpod `AsyncNotifier` / `Notifier` patterns rather than manually managing multiple booleans.

Preferred state concept:

```text
Initial
   ↓
Loading
   ↓
Success(data)
   ↓
Mutation
   ↓
Success(updated data)

Any stage → Error
```

For list screens, represent:

```text
initial
loading
success
empty
error
```

Do not create combinations such as:

```dart
isLoading
hasError
isEmpty
isOffline
isRefreshing
```

when a single state object can model the screen.

### Recommended separation

```text
Repository
   ↓
UseCase
   ↓
Notifier
   ↓
UI
```

The notifier should coordinate state and call use cases; it should not contain raw JSON parsing or authorization rules.

---

# 8. Authentication

The supplied `auth_mock` contains four test credentials and a mock response. The access token expiry is `900` seconds (15 minutes), while the refresh token expiry is `604800` seconds. fileciteturn0file1L317-L348

## Flow

```text
Splash
  ↓
Read secure storage
  ↓
Session exists?
 ├── No → Login
 └── Yes
       ↓
Access token valid?
 ├── Yes → Home
 └── No
       ↓
Refresh token valid?
 ├── Yes → Simulated refresh → Home
 └── No → Login
```

## Important implementation details

Store:

```text
access_token
refresh_token
access_token_created_at
refresh_token_created_at
user_id
org_id
role
```

Do not store:

```text
password
```

Do not log:

```text
access token
refresh token
password
```

### Simulated refresh

Do not simply reuse the same expired access token.

When refresh occurs:

1. Validate refresh token/session metadata.
2. Generate a new mock access token in memory.
3. Set a new access-token timestamp.
4. Persist the new access token securely.
5. Continue the session.

The refresh operation should be testable without waiting 15 minutes by injecting a clock/token lifetime or using a debug "expire access token now" action.

---

# 9. Authorization

Create a reusable authorization service/use case.

Examples:

```text
canDeleteProject(user, project)
canManageMembers(user, org)
canAssignTask(user, task)
canUpdateTask(user, task)
```

At minimum:

```text
org_admin:
  delete project
  manage members

member:
  cannot delete project
  cannot manage members
```

Every protected repository/use-case operation must validate:

```text
current user's org
+
current user's role
+
target resource's org
```

This prevents a direct route/deep-link from bypassing authorization.

---

# 10. Project Feature

## Project List

Display:

- project name
- description
- task count
- status
- pull-to-refresh

States:

```text
initial
loading
success
empty
error
refreshing
```

## Project Details

Display:

```text
Todo
In Progress
Review
Done
```

with counts derived from the actual task collection.

Do not blindly trust `project.task_count` after local mutations. Recalculate the visible task count from current task state when appropriate.

The supplied dataset contains project task counts of 6, 5, and 4. fileciteturn0file1L58-L84

## Project CRUD

Implement:

- create
- edit
- delete
- confirmation before delete
- authorization before delete
- refresh/update state after mutation

For this assignment, mutations can update the in-memory mock store. Project/task cache must additionally support the offline requirement.

---

# 11. Task Feature

## Task List

Display:

- title
- priority
- status
- assignee
- due date

The provided data includes `todo`, `in_progress`, `review`, and `done` statuses, and priorities including `low`, `medium`, `high`, and `urgent`. fileciteturn0file1L88-L108

## Filters

Implement a single immutable filter object:

```text
TaskFilter
├── status
├── priority
├── assigneeId
├── dueDateFrom
└── dueDateTo
```

Filtering should be pure business logic:

```text
List<Task> filterTasks(
  List<Task> tasks,
  TaskFilter filter,
)
```

This makes the filtering logic trivial to unit test.

## Task CRUD

Implement:

- view
- create
- edit
- delete
- status update
- priority update
- assign
- unassign

## Task Detail

Display:

- title
- description
- status
- priority
- due date
- assignee
- project
- comments
- created date

Comments are available in the supplied dataset and can be displayed read-only because comment creation is not a required feature. fileciteturn0file1L256-L284

---

# 12. Assignment Validation

The assignment flow must not rely only on the picker.

Before assigning:

```text
task exists?
project exists?
project belongs to current org?
user exists?
user is member of current org?
```

If any validation fails, return a domain-level exception.

Example:

```text
Cannot assign user_004 to a Nimbus Digital task.
User does not belong to the current organization.
```

This specifically demonstrates the requirement that authorization/validation happens in business logic.

---

# 13. Offline / Cache Strategy

Use Hive for:

```text
cached_projects
cached_tasks
cache_timestamp
```

Optional:

```text
pending_operations
```

## Online

```text
MockDataSource
    ↓
Repository
    ↓
Save successful response to cache
    ↓
UI
```

## Offline

```text
ConnectivityService = offline
        ↓
Repository
        ↓
Return cached data
        ↓
UI displays:
"You're offline — showing last synced data"
```

Display the last successful cache timestamp.

### Mutation behavior

For a simpler passing implementation:

- read operations use cache when offline
- mutations are blocked with a clear offline message
- user can retry after going online

For bonus implementation:

```text
offline mutation
    ↓
pending operation queue
    ↓
online
    ↓
sync queue
    ↓
refresh data
```

Do not implement the bonus queue until all required functionality is stable.

---

# 14. Simulated Error System

### Important correction

The provided JSON does **not** contain tasks named:

```text
task_ERROR_404
task_TIMEOUT
task_VALIDATION_ERROR
```

Those IDs should therefore **not** be presented as existing mock records.

Instead, implement a dedicated debug scenario controller.

## Debug scenarios

```text
Normal
Offline
404 - Task Not Found
Timeout
Validation Error
```

Example:

```text
Debug Settings
├── Connectivity: Online / Offline
├── Forced scenario: None / 404 / Timeout / Validation
├── Expire access token
└── Reset mock data
```

The repository/data source checks the selected scenario and throws the corresponding exception.

This is much more deterministic for reviewers and automated tests.

---

# 15. Dashboard

Dashboard should be based on current organization data.

Recommended cards:

```text
Total Projects
Total Tasks
My Tasks
Completed Tasks
Overdue Tasks
```

Recommended sections:

```text
My Tasks
Recent Projects
Overdue Tasks
Unread Notifications
```

All values should be calculated from repositories/providers rather than hardcoded.

---

# 16. Notifications

The notification collection contains task-assignment events. fileciteturn0file1L287-L313

Implement as bonus/polish after required functionality.

Features:

- current-user notifications only
- unread badge
- read/unread display
- tap notification → task detail
- gracefully handle missing task

---

# 17. Navigation

Recommended route tree:

```text
/
├── splash
├── login
├── register
│
└── authenticated shell
    ├── home
    ├── projects
    │   ├── :projectId
    │   └── :projectId/tasks
    ├── tasks
    │   └── :taskId
    ├── notifications
    └── profile
```

GoRouter redirect logic must depend on the authentication state.

Deep-link tests should include:

```text
Unauthenticated → /projects → /login
Member → protected admin action → authorization error
Authenticated → /projects → allowed
Logout → protected route → /login
```

---

# 18. UI State Requirements

Every major screen should support:

### Loading

Use a skeleton or progress indicator.

### Empty

Example:

```text
No projects yet
Create your first project to get started.
```

### Error

Example:

```text
Something went wrong
Unable to load projects.

[Retry]
```

### Offline

Example:

```text
You're offline
Showing data from 10:42 AM.
```

### Refreshing

Do not replace already visible data with a full-screen loader during pull-to-refresh.

---

# 19. UI Component Strategy

Create reusable components:

```text
AppScaffold
AppButton
AppTextField
AppLoadingView
AppErrorView
AppEmptyView
ConfirmDeleteDialog
StatusBadge
PriorityBadge
UserAvatar
TaskCard
ProjectCard
FilterChip
OfflineBanner
```

Avoid putting business logic into these widgets.

---

# 20. Testing Plan

## Unit tests

### Authentication

- valid login
- invalid email
- invalid password
- wrong credentials
- access token valid
- access token expired
- refresh token valid
- refresh token expired
- logout clears session
- password never stored

### Authorization

- admin can delete project
- member cannot delete project
- admin can manage members
- member cannot manage members
- cross-org task assignment rejected

### Task filtering

Test each filter individually and combinations:

```text
status
priority
assignee
date range
status + priority
status + assignee
all filters
no matching tasks
```

### Validation

- empty title
- title too long if a limit is defined
- invalid date
- invalid assignment
- invalid credentials

### Repository

- successful load
- cache fallback
- offline
- 404 scenario
- timeout scenario
- validation scenario
- mutation refresh

---

# 21. Widget Tests

Minimum:

```text
Login
├── empty form
├── invalid email
├── invalid password
└── successful submission

Task List
├── loading
├── empty
├── error
└── success

Task
├── status change
├── priority change
└── assignee display
```

Use fake repositories/providers rather than real asset I/O.

---

# 22. Integration Tests

Implement these as independent scenarios:

```text
1. Login
2. Login → Project list
3. Project → Task list
4. Create task
5. Edit task
6. Assign task
7. Update status/priority
8. Logout
9. Member cannot delete project
10. Offline → cached data
11. Simulated error → retry
```

Each test must reset application/mock state.

Do not depend on test execution order.

---

# 23. Dependency Injection

Prefer Riverpod itself as the dependency injection mechanism.

Example conceptual graph:

```text
ProviderScope
    │
    ├── MockDataSourceProvider
    ├── CacheDataSourceProvider
    ├── AuthRepositoryProvider
    ├── ProjectRepositoryProvider
    ├── TaskRepositoryProvider
    ├── UserRepositoryProvider
    │
    └── Feature Notifiers
```

This avoids introducing `get_it` unless there is a concrete need.

Tests can override:

```dart
ProviderScope(
  overrides: [
    taskRepositoryProvider.overrideWithValue(fakeTaskRepository),
  ],
)
```

This is simpler than mixing Riverpod and a separate service locator.

---

# 24. Suggested Implementation Phases

## Phase 0 — Requirement & Data Audit

- [ ] Verify every top-level JSON collection.
- [ ] Verify relationships between orgs, users, members, projects, tasks, comments, and notifications.
- [ ] Verify auth credentials and token lifetimes.
- [ ] Identify required vs bonus functionality.
- [ ] Define error/offline scenarios before implementation.

**DoD:** Data contract and assignment checklist documented.

---

## Phase 1 — Foundation

- [ ] Create Flutter project.
- [ ] Configure Android.
- [ ] Add asset.
- [ ] Configure Riverpod.
- [ ] Configure GoRouter.
- [ ] Configure Freezed/json_serializable.
- [ ] Configure secure storage.
- [ ] Configure Hive.
- [ ] Configure linting.
- [ ] Create architecture folders.
- [ ] Create base error types.

**DoD:** `flutter pub get`, `flutter analyze`, and a debug build succeed.

---

## Phase 2 — Models + Data Source

- [ ] Create domain entities.
- [ ] Create JSON models.
- [ ] Parse every top-level JSON key.
- [ ] Build mock data source.
- [ ] Add in-memory mutation support.
- [ ] Add artificial delay.
- [ ] Add deterministic debug scenarios.

**DoD:** Model parsing tests pass.

---

## Phase 3 — Repository + DI

- [ ] Define repository interfaces in domain.
- [ ] Implement mock repositories in data.
- [ ] Register repositories with Riverpod.
- [ ] Add cache data source.
- [ ] Add fake repository implementations for tests.

**DoD:** UI can retrieve data only through providers/use cases/repositories.

---

## Phase 4 — Authentication

- [ ] Splash.
- [ ] Login.
- [ ] Register simulation.
- [ ] Secure token storage.
- [ ] Session restoration.
- [ ] 15-minute expiry.
- [ ] Simulated refresh.
- [ ] Logout.
- [ ] GoRouter guards.
- [ ] Auth tests.

**DoD:** Full login → session → refresh → logout flow works.

---

## Phase 5 — Projects

- [ ] Project list.
- [ ] Organization scoping.
- [ ] Project details.
- [ ] Task summary.
- [ ] Create.
- [ ] Edit.
- [ ] Delete.
- [ ] Admin authorization.
- [ ] Refresh.
- [ ] Empty/error/loading states.

**DoD:** Admin and member behavior demonstrably differs.

---

## Phase 6 — Tasks

- [ ] Task list.
- [ ] Task details.
- [ ] Task creation.
- [ ] Task editing.
- [ ] Task deletion.
- [ ] Status.
- [ ] Priority.
- [ ] Filters.
- [ ] Due-date handling.
- [ ] Loading/error/empty states.

**DoD:** Complete task lifecycle works.

---

## Phase 7 — Assignment + Users

- [ ] Organization member lookup.
- [ ] User picker.
- [ ] Assign.
- [ ] Unassign.
- [ ] Current assignee.
- [ ] Cross-org validation.
- [ ] Assignment tests.

**DoD:** Cross-org assignment cannot succeed even through direct business-layer invocation.

---

## Phase 8 — Offline + Error Scenarios

- [ ] Connectivity toggle.
- [ ] Cache successful project/task loads.
- [ ] Offline cached reads.
- [ ] Stale-data indicator.
- [ ] Retry.
- [ ] 404 scenario.
- [ ] Timeout scenario.
- [ ] Validation scenario.
- [ ] Token-expiry debug action.

**DoD:** Every scenario can be demonstrated in under one minute.

---

## Phase 9 — Dashboard + Notifications

- [ ] Dashboard metrics.
- [ ] My tasks.
- [ ] Overdue tasks.
- [ ] Notification list.
- [ ] Unread count.
- [ ] Notification → task navigation.

**DoD:** Home screen provides useful current-org information.

---

## Phase 10 — UI Polish

- [ ] Consistent theme.
- [ ] Responsive layouts.
- [ ] Dark mode.
- [ ] Accessibility labels.
- [ ] Skeleton loading.
- [ ] Empty/error states.
- [ ] Animations.
- [ ] Tablet check.

**DoD:** No obvious visual inconsistencies.

---

## Phase 11 — Tests

- [ ] Unit tests.
- [ ] Widget tests.
- [ ] Integration tests.
- [ ] Provider overrides.
- [ ] Test reset/isolation.
- [ ] Coverage report.

**DoD:** Required test scenarios pass independently.

---

## Phase 12 — Documentation + Release

- [ ] README.
- [ ] ARCHITECTURE.md.
- [ ] Setup instructions.
- [ ] Test credentials.
- [ ] Debug scenario instructions.
- [ ] Known limitations.
- [ ] Architecture diagram.
- [ ] Screen recording.
- [ ] `flutter analyze`.
- [ ] `flutter test`.
- [ ] `flutter build apk --release`.

**DoD:** Reviewer can clone, run, test, and build without source-code modifications.

---

# 25. Reviewer Demo Flow

The screen recording should follow one coherent story instead of jumping randomly between screens.

## Demo A — Admin

Use:

```text
ava.admin@nimbusdigital.test
Password123!
```

Then demonstrate:

```text
Login
→ Dashboard
→ Projects
→ Project Details
→ Create/Edit Project
→ Task List
→ Filters
→ Create Task
→ Edit Task
→ Assign User
→ Change Status
→ Change Priority
→ Delete
```

The supplied auth data confirms Ava is the Nimbus `org_admin`. fileciteturn0file1L317-L342

## Demo B — Member Authorization

Use:

```text
marcus.member@nimbusdigital.test
Password123!
```

Demonstrate:

```text
Login
→ Project
→ Task
→ Attempt admin action
→ Authorization blocked
```

## Demo C — Reliability

Demonstrate:

```text
Offline
→ Cached projects/tasks
→ Stale banner
→ Retry

404 scenario
→ Error screen
→ Retry

Timeout scenario
→ Error screen
→ Retry

Expire token
→ Refresh
→ Continue session
```

---

# 26. README Requirements

README should contain:

1. Overview.
2. Screenshots.
3. Architecture.
4. Folder structure.
5. Dependency list.
6. Flutter/Dart version.
7. Setup.
8. Run instructions.
9. Test instructions.
10. Release APK command.
11. Test credentials.
12. Authentication flow.
13. Repository/data-source explanation.
14. Offline/cache behavior.
15. Debug scenarios.
16. Authorization rules.
17. Known limitations.
18. Technical decisions/trade-offs.

---

# 27. ARCHITECTURE.md

Include these diagrams:

## General data flow

```text
UI
 ↓
Riverpod Notifier
 ↓
Use Case
 ↓
Repository Interface
 ↓
Mock Repository
 ↓
MockDataSource
 ↓
mock-data.json
```

## Offline flow

```text
Repository
 ├── Online → MockDataSource → Cache
 │
 └── Offline → Cache → UI + Stale Indicator
```

## Auth flow

```text
Login
 ↓
AuthRepository
 ↓
auth_mock.test_credentials
 ↓
Mock tokens
 ↓
SecureStorage
 ↓
GoRouter
 ↓
Home
```

## Authorization

```text
Current User
   +
Current Org
   +
Current Role
   +
Target Resource
        ↓
Authorization Rule
        ↓
Allow / Reject
```

---

# 28. Production-Readiness Checklist

Before submission:

- [ ] `flutter pub get`
- [ ] `flutter analyze`
- [ ] `flutter test`
- [ ] Integration tests pass
- [ ] `flutter build apk --release`
- [ ] No passwords/tokens in logs
- [ ] No committed secrets
- [ ] No direct JSON access from widgets
- [ ] No direct Hive access from widgets
- [ ] No business authorization only in UI
- [ ] No unnecessary `setState`
- [ ] No hardcoded project/task data
- [ ] No real API calls
- [ ] No Firebase
- [ ] App handles empty data
- [ ] App handles errors
- [ ] App handles offline mode
- [ ] Logout blocks authenticated routes
- [ ] Admin/member behavior verified
- [ ] Screen recording complete
- [ ] README complete
- [ ] ARCHITECTURE.md complete
- [ ] Git history shows meaningful feature commits

---

# 29. Recommended Commit Strategy

Do not make one giant commit.

Suggested history:

```text
chore: initialize TaskFlow Flutter project
feat: add project architecture and dependencies
feat: implement mock data source and models
feat: implement repository interfaces and DI
feat: implement simulated authentication
feat: add session persistence and token refresh
feat: implement project management
feat: implement task management
feat: implement task filtering
feat: implement task assignment authorization
feat: add offline cache and debug scenarios
feat: add dashboard and notifications
test: add auth and task unit tests
test: add widget tests
test: add integration flows
docs: add README and architecture documentation
chore: prepare release build
```

---

# 30. Final Priority Order

If time becomes limited, implement in this order:

### P0 — Must pass

1. Architecture.
2. Mock data layer.
3. Repository abstraction.
4. Authentication.
5. Secure token storage.
6. Projects.
7. Tasks.
8. Assignment.
9. Authorization.
10. Loading/empty/error states.
11. Required tests.
12. README + architecture documentation.
13. Release APK.

### P1 — Strongly recommended

14. Offline cache.
15. Simulated errors.
16. Dashboard.
17. Pull-to-refresh.
18. Responsive UI.
19. Stale-data indicator.

### P2 — Polish / bonus

20. Notifications.
21. Dark mode.
22. Skeletons.
23. Animations.
24. Biometric unlock.
25. Pending-operation sync queue.
26. Tablet-specific layouts.
27. Golden tests.

**Do not sacrifice P0 functionality to implement P2 features.**

---

# 31. Definition of Complete

The assignment is complete when a reviewer can:

```text
Clone repository
    ↓
flutter pub get
    ↓
flutter run
    ↓
Login using supplied credentials
    ↓
See organization-scoped projects
    ↓
Open project and tasks
    ↓
Create/edit/delete permitted resources
    ↓
Assign/unassign valid organization members
    ↓
See member authorization restrictions
    ↓
Use filters
    ↓
Refresh
    ↓
Trigger offline mode
    ↓
See cached/stale data
    ↓
Trigger simulated errors
    ↓
Recover with retry
    ↓
Expire access token
    ↓
Observe refresh
    ↓
Logout
    ↓
Run tests
    ↓
flutter build apk --release
```

This is the target reviewer journey and should drive implementation decisions throughout the project.
