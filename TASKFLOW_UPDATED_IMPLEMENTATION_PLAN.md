# TaskFlow — Flutter Developer Technical Assignment
## Micro-Phase Implementation Plan for Claude Code

> **Source of truth:** TaskFlow assignment requirements + supplied `mock-data.json`.
>
> **Purpose:** Break the implementation into small, independently executable phases so each phase can be given to Claude Code without consuming excessive context or causing unrelated changes.
>
> **Core rule:** Implement one micro-phase at a time. After each phase, run the listed verification commands and commit the result before moving to the next phase.

---

# 0. Project Rules

## Non-negotiable requirements

- Flutter / Dart.
- Android required.
- Local mock JSON only.
- No real backend.
- No Firebase as primary data source.
- No direct JSON access from widgets.
- Proper data-source and repository layers.
- Riverpod state management.
- Secure token storage.
- Simulated JWT authentication.
- 15-minute access-token expiry.
- Simulated refresh flow.
- Logout/session protection.
- Organization-scoped projects/tasks.
- Project CRUD.
- Task CRUD.
- Task filtering.
- Task assignment/unassignment.
- Business-layer authorization.
- Loading/empty/error states.
- Simulated offline state.
- Cached project/task data.
- Simulated error scenarios.
- Unit/widget/integration tests.
- README + architecture documentation.
- Release APK.

## Implementation discipline

For every micro-phase:

1. Read the existing project before changing it.
2. Implement only the requested phase.
3. Do not implement future phases.
4. Do not rewrite unrelated files.
5. Keep business logic outside widgets.
6. Keep data access outside widgets.
7. Run `flutter analyze`.
8. Run relevant tests.
9. Fix errors introduced by the current phase.
10. Report changed files and verification result.
11. Commit the phase before continuing.

---

# 1. Technology Stack

| Area | Choice |
|---|---|
| Framework | Flutter |
| Language | Dart |
| State Management | Riverpod |
| Navigation | GoRouter |
| Models | Freezed + json_serializable |
| Secure Session | flutter_secure_storage |
| Local Cache | Hive |
| Testing | flutter_test + mocktail + integration_test |
| HTTP | Not required initially |

### Architecture principle

Do not add Dio merely for future API support.

The repository interface provides the required abstraction:

```text
Presentation
    ↓
Riverpod
    ↓
Use Case
    ↓
Domain Repository Interface
    ↓
Mock Repository Implementation
    ↓
Mock Data Source
    ↓
mock-data.json
```

A future implementation can replace the repository implementation with HTTP without changing presentation/business logic.

---

# 2. Folder Structure

```text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   ├── router/
│   │   ├── app_router.dart
│   │   └── route_guards.dart
│   └── theme/
│       ├── app_theme.dart
│       ├── light_theme.dart
│       └── dark_theme.dart
├── core/
│   ├── constants/
│   ├── errors/
│   ├── storage/
│   ├── utils/
│   └── widgets/
├── data/
│   ├── datasources/
│   │   ├── mock_data_source.dart
│   │   └── local_cache_data_source.dart
│   ├── models/
│   └── repositories/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
├── features/
│   ├── auth/
│   ├── home/
│   ├── projects/
│   ├── tasks/
│   ├── users/
│   ├── notifications/
│   └── profile/
└── debug/
    ├── debug_settings_page.dart
    ├── mock_scenario_controller.dart
    └── mock_scenario.dart
```

Repository interfaces belong in `domain/repositories`; implementations belong in `data/repositories`.

---

# 3. Supplied Mock Data

The supplied file is one JSON asset with these top-level keys:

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

The file explicitly requires it to be loaded as a Flutter asset and parsed through the data-source/repository layer rather than directly from UI. fileciteturn0file1L2-L8

The supplied organization membership is:

```text
Nimbus Digital
├── Ava Thompson      → org_admin
├── Marcus Lee        → member
└── Priya Nair        → member

Harborlight Studios
├── Daniel Osei       → org_admin
└── Elena Vargas      → member
```

This mapping is present in the supplied JSON. fileciteturn0file1L50-L55

The supplied authentication data contains four test credentials. The mock access token expires after 900 seconds and the refresh token after 604800 seconds. fileciteturn0file1L317-L348

---

# 4. Claude Code Prompt Template

Use this for every micro-phase:

```text
Implement TaskFlow micro-phase XX.XX only.

Before coding:
1. Inspect the existing project.
2. Inspect relevant existing files.
3. Follow IMPLEMENTATION_PLAN.md.

Rules:
- Implement only this micro-phase.
- Do not implement future phases.
- Do not modify unrelated files.
- Do not add unnecessary dependencies.
- Keep business logic outside widgets.
- Keep data access outside widgets.
- Preserve existing functionality.

After implementation:
1. Run flutter analyze.
2. Run relevant tests.
3. Fix issues caused by this phase.
4. Report files changed.
5. Report verification results.
6. Stop. Do not continue to another phase.
```

---

# PHASE 00 — REQUIREMENT AND DATA AUDIT

## 00.01 — Verify Flutter environment

Verify Flutter, Dart and Android tooling.

**DoD:** Flutter project can be created and Android tooling is usable.

## 00.02 — Audit mock JSON

Document:

- top-level collections
- relationships
- IDs
- nullable fields
- statuses
- priorities
- roles
- authentication fields

**DoD:** Data contract is understood.

## 00.03 — Define business rules

Document:

```text
Project visibility → current user's organization
Project deletion → org_admin
Member management → org_admin
Task assignment → user must belong to current organization
Logout → protected routes become inaccessible
Access token → 900 seconds
Refresh token → 604800 seconds
```

**DoD:** Authorization rules are explicit.

---

# PHASE 01 — FLUTTER FOUNDATION

## 01.01 — Create Flutter project

Create the TaskFlow Flutter application.

## 01.02 — Configure dependencies

Add only required dependencies:

```text
flutter_riverpod
riverpod_annotation
go_router
flutter_secure_storage
freezed_annotation
json_annotation
hive
hive_flutter
intl
```

Development dependencies:

```text
build_runner
freezed
json_serializable
riverpod_generator
mocktail
```

## 01.03 — Configure linting

Configure `analysis_options.yaml`.

## 01.04 — Create architecture folders

Create the structure from Section 2.

## 01.05 — Add mock-data asset

Place the supplied file at:

```text
assets/data/mock-data.json
```

and declare it in `pubspec.yaml`.

## 01.06 — Create application theme

Create basic `AppTheme`, light theme and dark theme.

## 01.07 — Configure ProviderScope

Add Riverpod `ProviderScope`.

## 01.08 — Create App widget

Create the application root.

## 01.09 — Foundation verification

Run:

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

**DoD:** All pass.

---

# PHASE 02 — CORE ERROR SYSTEM

## 02.01 — AppException

## 02.02 — AuthException

## 02.03 — AuthorizationException

## 02.04 — ValidationException

## 02.05 — NotFoundException

## 02.06 — TimeoutException

## 02.07 — OfflineException

## 02.08 — Error-to-message mapping

**DoD:** Exceptions compile and have unit tests.

---

# PHASE 03 — DOMAIN ENUMS

## 03.01 — TaskStatus

```text
todo
in_progress
review
done
```

## 03.02 — TaskPriority

```text
low
medium
high
urgent
```

## 03.03 — UserRole

```text
org_admin
member
```

## 03.04 — ProjectStatus

Match the supplied JSON.

## 03.05 — JSON enum conversion

**DoD:** Enum conversion tests pass.

---

# PHASE 04 — DOMAIN ENTITIES

Implement one entity per micro-phase:

## 04.01 — Organization

## 04.02 — User

## 04.03 — OrgMember

## 04.04 — Project

## 04.05 — Task

## 04.06 — Comment

## 04.07 — Notification

## 04.08 — Entity tests

**DoD:** Domain entities do not depend on Flutter or data-source code.

---

# PHASE 05 — JSON MODELS

Implement one model per micro-phase:

## 05.01 — OrganizationModel

## 05.02 — UserModel

## 05.03 — OrgMemberModel

## 05.04 — ProjectModel

## 05.05 — TaskModel

## 05.06 — CommentModel

## 05.07 — NotificationModel

## 05.08 — AuthCredentialModel

## 05.09 — AuthResponseModel

## 05.10 — Generate serialization

```bash
dart run build_runner build --delete-conflicting-outputs
```

## 05.11 — Model parsing tests

**DoD:** All supplied collections parse successfully.

---

# PHASE 06 — MOCK DATA SOURCE

## 06.01 — Data-source contract

Define business-facing data operations.

## 06.02 — Asset loader

Load `assets/data/mock-data.json`.

## 06.03 — Root JSON decoder

## 06.04 — Organizations collection

## 06.05 — Users collection

## 06.06 — Org members collection

## 06.07 — Projects collection

## 06.08 — Tasks collection

## 06.09 — Comments collection

## 06.10 — Notifications collection

## 06.11 — Auth collection

## 06.12 — In-memory working store

Mutations must affect an in-memory copy, not the asset.

## 06.13 — Artificial delay

Use configurable 300–800ms delay.

Tests must be able to disable the delay.

## 06.14 — Data-source tests

**DoD:** Mock data is available only through the data layer.

---

# PHASE 07 — REPOSITORY CONTRACTS

## 07.01 — AuthRepository

## 07.02 — ProjectRepository

## 07.03 — TaskRepository

## 07.04 — UserRepository

## 07.05 — NotificationRepository

Repository interfaces must not expose JSON maps or asset-loading operations.

**DoD:** Domain defines contracts; data implements them.

---

# PHASE 08 — AUTH REPOSITORY

## 08.01 — AuthRepositoryImpl

Connect repository to MockDataSource.

## 08.02 — Credential validation

Validate against `auth_mock.test_credentials`.

The supplied credentials must not be hardcoded into UI. fileciteturn0file1L317-L342

## 08.03 — Mock login response

Return the supplied access/refresh token information.

## 08.04 — Auth repository tests

Test valid and invalid credentials.

**DoD:** Authentication data access works without UI.

---

# PHASE 09 — PROJECT REPOSITORY

## 09.01 — Get projects

Scope by organization.

## 09.02 — Get project

## 09.03 — Create project

## 09.04 — Update project

## 09.05 — Delete project

## 09.06 — Repository tests

**DoD:** Project CRUD and organization scoping work.

---

# PHASE 10 — TASK REPOSITORY

## 10.01 — Get tasks by project

## 10.02 — Get task

## 10.03 — Create task

## 10.04 — Update task

## 10.05 — Delete task

## 10.06 — Update status

## 10.07 — Update priority

## 10.08 — Assign task

## 10.09 — Unassign task

## 10.10 — Repository tests

**DoD:** Complete in-memory task lifecycle works.

---

# PHASE 11 — USER REPOSITORY

## 11.01 — Get current user

## 11.02 — Join org_members + users

## 11.03 — Get member role

## 11.04 — User repository tests

**DoD:** Current-org members are correctly resolved.

---

# PHASE 12 — RIVERPOD DEPENDENCY INJECTION

Use Riverpod itself for DI.

## 12.01 — Data-source provider

## 12.02 — Cache provider

## 12.03 — Auth repository provider

## 12.04 — Project repository provider

## 12.05 — Task repository provider

## 12.06 — User repository provider

## 12.07 — Notification repository provider

## 12.08 — Test provider overrides

**DoD:** Tests can inject fake repositories.

---

# PHASE 13 — USE CASES

Implement one use case per micro-phase.

## Authentication

13.01 Login  
13.02 Logout  
13.03 CheckSession  
13.04 RefreshToken

## Projects

13.05 GetProjects  
13.06 GetProject  
13.07 CreateProject  
13.08 UpdateProject  
13.09 DeleteProject

## Tasks

13.10 GetTasks  
13.11 GetTask  
13.12 CreateTask  
13.13 UpdateTask  
13.14 DeleteTask  
13.15 AssignTask  
13.16 UnassignTask

## Users

13.17 GetOrganizationMembers

**DoD:** Use cases depend only on domain repository interfaces.

---

# PHASE 14 — SECURE SESSION STORAGE

## 14.01 — Secure storage wrapper

Use `flutter_secure_storage`.

## 14.02 — Save access token

## 14.03 — Save refresh token

## 14.04 — Save session metadata

Store:

```text
user_id
org_id
role
token timestamps
```

Never store password.

## 14.05 — Read session

## 14.06 — Clear session

## 14.07 — Storage tests

**DoD:** Session can be persisted and cleared securely.

---

# PHASE 15 — TOKEN EXPIRY AND REFRESH

## 15.01 — Injectable clock

Create a time abstraction so tests do not wait 15 minutes.

## 15.02 — Access-token expiry

Use the supplied 900-second lifetime. fileciteturn0file1L345-L348

## 15.03 — Refresh-token expiry

Use the supplied 604800-second lifetime.

## 15.04 — Simulated refresh

Generate/store a new mock access token.

## 15.05 — Refresh tests

Test:

```text
valid access token
expired access + valid refresh
expired access + expired refresh
```

**DoD:** Refresh is deterministic.

---

# PHASE 16 — AUTH STATE

## 16.01 — AuthState

```text
initial
loading
authenticated
unauthenticated
error
```

## 16.02 — AuthNotifier

## 16.03 — Login action

## 16.04 — Logout action

## 16.05 — Session restoration

## 16.06 — Refresh action

**DoD:** Auth state is controlled by Riverpod.

---

# PHASE 17 — ROUTING

## 17.01 — GoRouter foundation

## 17.02 — Splash route

## 17.03 — Login route

## 17.04 — Register route

## 17.05 — Authenticated shell

## 17.06 — Auth redirect

## 17.07 — Logout redirect

## 17.08 — Deep-link protection

**DoD:** Unauthenticated users cannot access protected screens.

---

# PHASE 18 — SPLASH

## 18.01 — Splash UI

## 18.02 — Session check

## 18.03 — Loading state

## 18.04 — Login redirect

## 18.05 — Home redirect

## 18.06 — Splash widget test

---

# PHASE 19 — LOGIN

## 19.01 — Login layout

## 19.02 — Email field

## 19.03 — Password field

## 19.04 — Client validation

## 19.05 — Login submission

## 19.06 — Loading state

## 19.07 — Error state

## 19.08 — Success navigation

## 19.09 — Login widget tests

**DoD:** Valid supplied credentials reach Home; invalid credentials show meaningful errors.

---

# PHASE 20 — REGISTER

## 20.01 — Register UI

## 20.02 — Form fields

## 20.03 — Validation

## 20.04 — Simulated success

## 20.05 — Navigation

## 20.06 — Widget tests

No persistent new users are required.

---

# PHASE 21 — AUTHORIZATION

## 21.01 — Current user context

Expose:

```text
userId
orgId
role
```

## 21.02 — Admin rule

## 21.03 — Project-delete rule

## 21.04 — Member-management rule

## 21.05 — Cross-org assignment rule

## 21.06 — Authorization tests

Test business-layer invocation directly.

**DoD:** UI hiding is never the only authorization mechanism.

---

# PHASE 22 — PROJECT STATE

## 22.01 — ProjectListState

```text
initial
loading
success
empty
error
refreshing
```

## 22.02 — ProjectNotifier

## 22.03 — Load projects

## 22.04 — Refresh projects

## 22.05 — Create project

## 22.06 — Update project

## 22.07 — Delete project

---

# PHASE 23 — PROJECT LIST UI

## 23.01 — ProjectCard

Display:

```text
name
description
task count
status
```

## 23.02 — ProjectListPage

## 23.03 — Loading state

## 23.04 — Empty state

## 23.05 — Error state

## 23.06 — Pull-to-refresh

## 23.07 — Widget tests

---

# PHASE 24 — PROJECT DETAILS

## 24.01 — Project detail route

## 24.02 — Header

## 24.03 — Task summary counts

Derive counts from current tasks.

## 24.04 — Project task list

## 24.05 — Loading/error/empty

## 24.06 — Admin actions

UI may hide actions, but business logic must still enforce authorization.

---

# PHASE 25 — PROJECT CREATE

## 25.01 — CreateProjectRequest

## 25.02 — Create form

## 25.03 — Name validation

## 25.04 — Description validation

## 25.05 — Submit state

## 25.06 — Success navigation

## 25.07 — Refresh project list

## 25.08 — Widget tests

---

# PHASE 26 — PROJECT EDIT

## 26.01 — UpdateProjectRequest

## 26.02 — Pre-filled form

## 26.03 — Validation

## 26.04 — Update action

## 26.05 — Refresh state

---

# PHASE 27 — PROJECT DELETE

## 27.01 — Delete integration

## 27.02 — Confirmation dialog

## 27.03 — Admin authorization

## 27.04 — Loading state

## 27.05 — Success state

## 27.06 — Error state

## 27.07 — Tests

---

# PHASE 28 — TASK FILTER DOMAIN

## 28.01 — TaskFilter model

Fields:

```text
status
priority
assigneeId
dueDateFrom
dueDateTo
```

## 28.02 — Status filter logic

## 28.03 — Priority filter logic

## 28.04 — Assignee filter logic

## 28.05 — Date-range logic

## 28.06 — Combined filtering

## 28.07 — Clear filters

## 28.08 — Unit tests

**DoD:** Filtering is pure business logic.

---

# PHASE 29 — TASK STATE

## 29.01 — TaskListState

## 29.02 — TaskNotifier

## 29.03 — Load tasks

## 29.04 — Refresh tasks

## 29.05 — Create task

## 29.06 — Update task

## 29.07 — Delete task

## 29.08 — Update status

## 29.09 — Update priority

## 29.10 — Assign task

## 29.11 — Unassign task

---

# PHASE 30 — TASK LIST

## 30.01 — TaskCard

Display:

```text
title
priority
status
assignee
due date
```

## 30.02 — TaskListPage

## 30.03 — Loading

## 30.04 — Empty

## 30.05 — Error

## 30.06 — Pull-to-refresh

## 30.07 — Widget tests

---

# PHASE 31 — TASK FILTER UI

## 31.01 — Status filter

## 31.02 — Priority filter

## 31.03 — Assignee filter

## 31.04 — Due-date range

## 31.05 — Combined filters

## 31.06 — Clear filters

## 31.07 — Filter UI tests

---

# PHASE 32 — TASK DETAILS

## 32.01 — Task detail route

## 32.02 — Task detail UI

## 32.03 — Description

## 32.04 — Status

## 32.05 — Priority

## 32.06 — Due date

## 32.07 — Assignee

## 32.08 — Comments

## 32.09 — Not-found handling

## 32.10 — Widget tests

---

# PHASE 33 — CREATE TASK

## 33.01 — CreateTaskRequest

## 33.02 — Form

## 33.03 — Title validation

## 33.04 — Description

## 33.05 — Status

## 33.06 — Priority

## 33.07 — Due date

## 33.08 — Assignee

## 33.09 — Submit

## 33.10 — Refresh

## 33.11 — Widget tests

---

# PHASE 34 — EDIT TASK

## 34.01 — UpdateTaskRequest

## 34.02 — Pre-filled form

## 34.03 — Title/description

## 34.04 — Status

## 34.05 — Priority

## 34.06 — Due date

## 34.07 — Assignee

## 34.08 — Refresh

---

# PHASE 35 — DELETE TASK

## 35.01 — Delete action

## 35.02 — Confirmation

## 35.03 — Delete state

## 35.04 — Success

## 35.05 — Error

## 35.06 — Tests

---

# PHASE 36 — USERS AND ASSIGNMENT

## 36.01 — Organization member provider

## 36.02 — User picker

## 36.03 — Current assignee

## 36.04 — Assign user

## 36.05 — Unassign user

## 36.06 — Cross-org rejection

## 36.07 — Assignment tests

**DoD:** Cross-organization assignment cannot succeed through direct business-layer invocation.

---

# PHASE 37 — LOCAL CACHE

## 37.01 — Cache abstraction

## 37.02 — Hive initialization

## 37.03 — Project cache

## 37.04 — Task cache

## 37.05 — Cache timestamp

## 37.06 — Save successful loads

## 37.07 — Read cache

## 37.08 — Cache tests

---

# PHASE 38 — OFFLINE MODE

## 38.01 — Connectivity state

```text
online
offline
```

## 38.02 — Debug toggle

## 38.03 — Offline repository behavior

## 38.04 — Cached project display

## 38.05 — Cached task display

## 38.06 — Stale-data banner

## 38.07 — Retry after reconnect

## 38.08 — Offline tests

Recommended required behavior:

```text
Offline read → cached data
Offline mutation → clear offline error
```

Pending-operation sync is bonus.

---

# PHASE 39 — SIMULATED ERRORS

The supplied JSON does not contain special error task IDs. Therefore use injected debug scenarios rather than pretending those IDs exist.

## 39.01 — MockScenario enum

```text
none
notFound
timeout
validation
```

## 39.02 — Scenario controller

## 39.03 — Debug settings screen

Controls:

```text
Connectivity
Error Scenario
Expire Access Token
Reset Mock Data
```

## 39.04 — 404 simulation

## 39.05 — Timeout simulation

## 39.06 — Validation simulation

## 39.07 — Error recovery

## 39.08 — Scenario tests

---

# PHASE 40 — DASHBOARD

## 40.01 — Dashboard state

## 40.02 — Project count

## 40.03 — Task count

## 40.04 — My task count

## 40.05 — Completed task count

## 40.06 — Overdue task count

## 40.07 — Dashboard UI

## 40.08 — Dashboard refresh

---

# PHASE 41 — NOTIFICATIONS

The supplied JSON contains task-assignment notifications. fileciteturn0file1L287-L313

## 41.01 — Notification repository

## 41.02 — Notification provider

## 41.03 — Current-user filtering

## 41.04 — Notification list

## 41.05 — Unread badge

## 41.06 — Notification → task navigation

## 41.07 — Missing-task handling

## 41.08 — Notification tests

Notifications are bonus and should not block core delivery.

---

# PHASE 42 — PROFILE / SETTINGS

## 42.01 — Profile page

Display:

```text
name
email
organization
role
```

## 42.02 — Logout

## 42.03 — Debug settings entry

## 42.04 — Theme setting

---

# PHASE 43 — COMMON UI COMPONENTS

Implement independently:

## 43.01 — AppButton

## 43.02 — AppTextField

## 43.03 — LoadingView

## 43.04 — ErrorView

## 43.05 — EmptyView

## 43.06 — ConfirmDeleteDialog

## 43.07 — StatusBadge

## 43.08 — PriorityBadge

## 43.09 — UserAvatar

## 43.10 — OfflineBanner

---

# PHASE 44 — RESPONSIVE UI

## 44.01 — Phone review

## 44.02 — Tablet review

## 44.03 — Responsive project list

## 44.04 — Responsive task list

## 44.05 — Responsive detail screens

## 44.06 — Accessibility labels

---

# PHASE 45 — DARK MODE

## 45.01 — Dark theme

## 45.02 — Theme state

## 45.03 — Theme persistence

## 45.04 — Theme tests

Bonus only.

---

# PHASE 46 — UI POLISH

## 46.01 — Loading skeletons

## 46.02 — Page transitions

## 46.03 — List animations

## 46.04 — Empty-state polish

## 46.05 — Error-state polish

## 46.06 — Form UX

## 46.07 — Keyboard handling

Bonus/polish only.

---

# PHASE 47 — AUTH UNIT TESTS

## 47.01 — Login validation

## 47.02 — Login repository

## 47.03 — Session storage

## 47.04 — Token expiry

## 47.05 — Token refresh

## 47.06 — Logout

## 47.07 — Auth state

---

# PHASE 48 — AUTH WIDGET TESTS

## 48.01 — Empty login

## 48.02 — Invalid email

## 48.03 — Invalid password

## 48.04 — Login error

## 48.05 — Login success

## 48.06 — Register validation

---

# PHASE 49 — PROJECT TESTS

## 49.01 — Repository

## 49.02 — Organization filtering

## 49.03 — CRUD

## 49.04 — Authorization

## 49.05 — List states

## 49.06 — Detail screen

---

# PHASE 50 — TASK UNIT TESTS

## 50.01 — Repository

## 50.02 — Filtering

## 50.03 — Validation

## 50.04 — CRUD

## 50.05 — Status

## 50.06 — Priority

## 50.07 — Assignment

## 50.08 — Cross-org assignment

---

# PHASE 51 — TASK WIDGET TESTS

## 51.01 — Loading

## 51.02 — Empty

## 51.03 — Error

## 51.04 — Success

## 51.05 — Status update

## 51.06 — Priority update

## 51.07 — Assignee display

---

# PHASE 52 — OFFLINE / ERROR TESTS

## 52.01 — Offline state

## 52.02 — Cached projects

## 52.03 — Cached tasks

## 52.04 — Stale indicator

## 52.05 — 404

## 52.06 — Timeout

## 52.07 — Validation

## 52.08 — Retry

---

# PHASE 53 — INTEGRATION TESTS

Each test must be independently runnable.

## 53.01 — Login flow

```text
Splash → Login → Home
```

## 53.02 — Project listing

```text
Login → Projects → Project Details
```

## 53.03 — Task listing

```text
Project → Tasks → Task Details
```

## 53.04 — Create task

## 53.05 — Update task

## 53.06 — Assignment

## 53.07 — Status/priority update

## 53.08 — Member authorization

## 53.09 — Offline flow

## 53.10 — Error recovery

## 53.11 — Logout

---

# PHASE 54 — TEST ISOLATION

## 54.01 — Reset mock data

## 54.02 — Reset cache

## 54.03 — Repository overrides

## 54.04 — Clock overrides

## 54.05 — Remove execution-order dependencies

**DoD:** Tests pass individually and as a full suite.

---

# PHASE 55 — README

Document:

- project overview
- architecture
- folder structure
- Riverpod approach
- mock data layer
- authentication
- token flow
- offline behavior
- simulated errors
- setup
- Flutter/Dart version
- run/test/build commands
- credentials
- known limitations
- technical decisions

---

# PHASE 56 — ARCHITECTURE DOCUMENT

Create `ARCHITECTURE.md`.

Include:

## 56.01 — Data flow

```text
UI
 ↓
Riverpod
 ↓
Use Case
 ↓
Repository Interface
 ↓
Mock Repository
 ↓
Mock Data Source
 ↓
JSON Asset
```

## 56.02 — Authentication flow

```text
Login
 ↓
AuthRepository
 ↓
auth_mock
 ↓
Secure Storage
 ↓
Session
```

## 56.03 — Refresh flow

```text
Access expired
 ↓
Refresh valid?
 ├── Yes → new access token
 └── No → Login
```

## 56.04 — Offline flow

```text
Online → MockDataSource → Cache
Offline → Cache → UI
```

## 56.05 — Authorization flow

```text
User + Org + Role + Resource
          ↓
    Authorization Rule
          ↓
      Allow / Reject
```

---

# PHASE 57 — REVIEWER INSTRUCTIONS

Document exact actions.

## Admin credentials

```text
ava.admin@nimbusdigital.test
Password123!
```

```text
daniel.admin@harborlightstudios.test
Password123!
```

## Member credentials

```text
marcus.member@nimbusdigital.test
Password123!
```

```text
elena.member@harborlightstudios.test
Password123!
```

These credentials come from the supplied auth mock. fileciteturn0file1L317-L342

## Error scenarios

```text
Debug Settings → Scenario → 404
Debug Settings → Scenario → Timeout
Debug Settings → Scenario → Validation
```

## Offline

```text
Debug Settings → Connectivity → Offline
```

## Token expiry

```text
Debug Settings → Expire Access Token
```

---

# PHASE 58 — RELEASE VERIFICATION

## 58.01 — Analyze

```bash
flutter analyze
```

## 58.02 — Tests

```bash
flutter test
```

## 58.03 — Integration tests

Run the integration suite.

## 58.04 — Debug APK

```bash
flutter build apk --debug
```

## 58.05 — Release APK

```bash
flutter build apk --release
```

## 58.06 — Manual smoke test

Verify:

```text
Launch
Login
Dashboard
Projects
Tasks
Create
Edit
Assignment
Status
Priority
Logout
```

---

# PHASE 59 — SECURITY REVIEW

Check:

- [ ] No passwords stored locally.
- [ ] No tokens logged.
- [ ] Credentials not hardcoded in UI.
- [ ] No secrets committed.
- [ ] Secure storage used for tokens.
- [ ] Logout clears session.
- [ ] Protected routes are guarded.
- [ ] Authorization is enforced in business logic.

---

# PHASE 60 — ARCHITECTURE REVIEW

Check:

- [ ] Widgets do not read JSON.
- [ ] Widgets do not access repositories directly.
- [ ] Widgets do not access Hive directly.
- [ ] Domain does not depend on Flutter.
- [ ] Repository interfaces are in domain.
- [ ] Repository implementations are in data.
- [ ] Data source is separate from repository.
- [ ] Business logic is outside widgets.
- [ ] Riverpod handles state/DI.
- [ ] Fake repositories can be injected in tests.

---

# PHASE 61 — SCREEN RECORDING

Target 5–10 minutes.

## 61.01 — Admin login

Login → Home.

## 61.02 — Projects

Projects → Project Details.

## 61.03 — Tasks

Task List → Filters → Task Details.

## 61.04 — Task CRUD

Create → Edit → Status → Priority.

## 61.05 — Assignment

Assign → Unassign.

## 61.06 — Authorization

Login as member and attempt an admin action.

## 61.07 — Offline

Enable offline and show cached data.

## 61.08 — Errors

Show simulated error state and retry.

## 61.09 — Token refresh

Expire access token and demonstrate refresh.

## 61.10 — Logout

Logout and attempt protected route.

---

# PHASE 62 — GIT HISTORY

Use small meaningful commits.

Recommended examples:

```text
chore: initialize TaskFlow project
chore: configure dependencies and linting
feat: add domain enums
feat: add domain entities
feat: add JSON models
feat: implement mock data source
feat: add repository contracts
feat: implement auth repository
feat: implement project repository
feat: implement task repository
feat: implement user repository
feat: configure Riverpod dependencies
feat: implement authentication
feat: implement session storage
feat: implement token refresh
feat: implement project management
feat: implement task management
feat: implement task filtering
feat: implement task assignment
feat: implement offline cache
feat: implement mock error scenarios
feat: implement dashboard
feat: implement notifications
test: add authentication tests
test: add project tests
test: add task tests
test: add widget tests
test: add integration tests
docs: add README
docs: add architecture documentation
chore: prepare release build
```

---

# PHASE 63 — FINAL SUBMISSION CHECKLIST

## Architecture

- [ ] Clean layered architecture.
- [ ] Data source separated from repository.
- [ ] Repository interfaces in domain.
- [ ] Business logic separated from UI.
- [ ] Riverpod used for state and dependency injection.

## Authentication

- [ ] Splash.
- [ ] Login.
- [ ] Register.
- [ ] Secure tokens.
- [ ] 15-minute expiry.
- [ ] Refresh.
- [ ] Logout.
- [ ] Route protection.
- [ ] No password storage.

## Projects

- [ ] Organization-scoped list.
- [ ] Details.
- [ ] Task counts.
- [ ] Create.
- [ ] Edit.
- [ ] Delete.
- [ ] Admin authorization.
- [ ] Confirmation dialog.
- [ ] Pull-to-refresh.

## Tasks

- [ ] List.
- [ ] Details.
- [ ] Create.
- [ ] Edit.
- [ ] Delete.
- [ ] Status.
- [ ] Priority.
- [ ] Assignee.
- [ ] Filters.
- [ ] Due-date range.
- [ ] Loading.
- [ ] Empty.
- [ ] Error.

## Assignment

- [ ] Organization members.
- [ ] Assign.
- [ ] Unassign.
- [ ] Current assignee.
- [ ] Cross-org protection.

## Offline

- [ ] Connectivity toggle.
- [ ] Cached project data.
- [ ] Cached task data.
- [ ] Stale indicator.
- [ ] Retry.

## Error simulation

- [ ] 404.
- [ ] Timeout.
- [ ] Validation.
- [ ] Reviewer instructions.

## Testing

- [ ] Auth unit tests.
- [ ] Token refresh tests.
- [ ] Validation tests.
- [ ] Authorization tests.
- [ ] Filter tests.
- [ ] Widget tests.
- [ ] Integration tests.
- [ ] Test isolation.

## Documentation

- [ ] README.
- [ ] ARCHITECTURE.md.
- [ ] Setup.
- [ ] Credentials.
- [ ] Error triggers.
- [ ] Offline instructions.
- [ ] Known limitations.
- [ ] Technical decisions.

## Build

- [ ] `flutter pub get`
- [ ] `flutter analyze`
- [ ] `flutter test`
- [ ] Integration tests.
- [ ] `flutter build apk --release`

---

# 64. Definition of Done

A reviewer must be able to:

```text
Clone repository
      ↓
flutter pub get
      ↓
flutter run
      ↓
Login
      ↓
See organization-scoped projects
      ↓
Open project
      ↓
View tasks
      ↓
Filter tasks
      ↓
Create/edit/delete permitted resources
      ↓
Assign/unassign organization member
      ↓
See authorization restrictions
      ↓
Refresh
      ↓
Go offline
      ↓
View cached/stale data
      ↓
Trigger simulated error
      ↓
Retry
      ↓
Expire access token
      ↓
Observe refresh
      ↓
Logout
      ↓
Attempt protected route
      ↓
Blocked
      ↓
flutter test
      ↓
flutter build apk --release
```

---

# 65. Priority System

## P0 — Required

```text
Foundation
Data source
Models
Repositories
DI
Authentication
Secure storage
Token refresh
Routing
Authorization
Projects
Tasks
Assignment
Filtering
Loading/empty/error
Offline cache
Simulated errors
Required tests
README
Architecture documentation
Release APK
```

## P1 — Strongly recommended

```text
Dashboard
Pull-to-refresh polish
Responsive layouts
Stale-data indicator
Notifications
```

## P2 — Bonus

```text
Dark mode
Skeleton loading
Animations
Biometric unlock
Pending-operation queue
Tablet-specific UI
Golden tests
```

Never sacrifice P0 requirements to implement P2 features.
