---

## Phase 22 — Project State
- **Status:** Completed ✅
- **Micro-phases:**
  - [x] 22.01 — `ProjectListState` (Sealed class: `initial`, `loading`, `success`, `empty`, `refreshing`, `error`)
  - [x] 22.02 — `ProjectNotifier` (StateNotifier class managing project list lifecycle)
  - [x] 22.03 — Load projects (Transitions `initial → loading → success | empty | error`)
  - [x] 22.04 — Refresh projects (Silent refresh: `success → refreshing → success | empty | error`)
  - [x] 22.05 — Create project (Optimistic prepend to current list after successful create)
  - [x] 22.06 — Update project (In-place list replacement of updated project)
  - [x] 22.07 — Delete project (Removes project from list; transitions to `empty` if last remaining)
- **Key Changes:**
  - Created [`lib/features/projects/state/project_list_state.dart`](file:///Users/rishavgautam/Documents/newPro/lib/features/projects/state/project_list_state.dart) — sealed class hierarchy with 6 named factory constructors.
  - Created [`lib/features/projects/state/project_notifier.dart`](file:///Users/rishavgautam/Documents/newPro/lib/features/projects/state/project_notifier.dart) — `StateNotifier<ProjectListState>` with load, refresh, create, update, delete methods.
  - Registered `projectNotifierProvider` as a `StateNotifierProvider.family<ProjectNotifier, ProjectListState, String>` in [`lib/core/di/providers.dart`](file:///Users/rishavgautam/Documents/newPro/lib/core/di/providers.dart), scoped per `orgId`.
  - Created [`test/features/projects/state/project_notifier_test.dart`](file:///Users/rishavgautam/Documents/newPro/test/features/projects/state/project_notifier_test.dart) — 14 unit tests covering all state transitions, CRUD behaviors, empty/error edge cases, and listener ordering with `fireImmediately: false`.
- **Verification Results:**
  - `flutter analyze`: Exit code 0 (No errors, info-only hints)
  - `flutter test`: Exit code 0 (141/141 tests passed)
  - Git commit: `feat(phase-22): project state notifier with load/refresh/create/update/delete and full unit tests`

---

## Phase 23 — Project List UI
- **Status:** Pending Review / Ready to Start
- **Micro-phases:**
  - [ ] 23.01 — `ProjectCard`
  - [ ] 23.02 — `ProjectListPage`
  - [ ] 23.03 — Loading state
  - [ ] 23.04 — Empty state
  - [ ] 23.05 — Error state
  - [ ] 23.06 — Pull-to-refresh
  - [ ] 23.07 — Widget tests


This document tracks the step-by-step implementation of the TaskFlow Flutter application following `TASKFLOW_UPDATED_IMPLEMENTATION_PLAN.md`.

---

## Phase 00 — Requirement & Data Audit
- **Status:** Completed ✅
- **Artifact:** `PHASE_00_AUDIT.md`
- **Summary:** Verified Flutter & Dart environment, audited `mock-data.json` schemas, relations, auth models, and defined business logic/authorization rules.

---

## Phase 01 — Flutter Foundation
- **Status:** Completed ✅
- **Micro-phases:**
  - [x] 01.01 — Create Flutter project (`flutter create --org com.taskflow --project-name taskflow .`)
  - [x] 01.02 — Configure dependencies (`pubspec.yaml` with Riverpod, GoRouter, Secure Storage, Freezed, Hive, etc.)
  - [x] 01.03 — Configure linting (`analysis_options.yaml` with strict rules and generated file exclusions)
  - [x] 01.04 — Create architecture folders (`app`, `core`, `data`, `domain`, `features`, `debug`)
  - [x] 01.05 — Add mock-data asset (`assets/data/mock-data.json` declared in `pubspec.yaml`)
  - [x] 01.06 — Create application theme (`lib/app/theme/app_theme.dart`, `light_theme.dart`, `dark_theme.dart`)
  - [x] 01.07 — Configure ProviderScope (`lib/main.dart`)
  - [x] 01.08 — Create App widget (`lib/app/app.dart`)
  - [x] 01.09 — Foundation verification (`flutter analyze` -> 0 issues, `flutter test` -> passed)
- **Verification Results:**
  - `flutter pub get`: Exit code 0 (87 packages resolved)
  - `flutter analyze`: Exit code 0 (No issues found)
  - `flutter test`: Exit code 0 (All tests passed)

---

## Phase 02 — Core Error System
- **Status:** Completed ✅
- **Micro-phases:**
  - [x] 02.01 — `AppException` (Base sealed class with Equatable, code, message, details)
  - [x] 02.02 — `AuthException` (Authentication failure handling)
  - [x] 02.03 — `AuthorizationException` (Permission/role enforcement errors)
  - [x] 02.04 — `ValidationException` (Form and payload validation errors with field errors map)
  - [x] 02.05 — `NotFoundException` (Resource lookup failures with resourceType and resourceId)
  - [x] 02.06 — `AppTimeoutException` (Network and async operation timeouts)
  - [x] 02.07 — `OfflineException` (Network unavailable error)
  - [x] 02.08 — Error-to-message mapping & unit tests (`ErrorMapper` and `test/core/errors/app_exception_test.dart`)
- **Key Changes:**
  - Created `lib/core/errors/app_exception.dart`.
  - Created `lib/core/errors/error_mapper.dart`.
  - Created `test/core/errors/app_exception_test.dart` (12 unit tests).
- **Verification Results:**
  - `flutter analyze`: Exit code 0 (No issues found)
  - `flutter test`: Exit code 0 (13/13 tests passed)

---

## Phase 03 — Domain Enums
- **Status:** Completed ✅
- **Micro-phases:**
  - [x] 03.01 — `TaskStatus` (`todo`, `in_progress`, `review`, `done` with values, labels, fromJson, toJson)
  - [x] 03.02 — `TaskPriority` (`low`, `medium`, `high`, `urgent` with values, labels, fromJson, toJson)
  - [x] 03.03 — `UserRole` (`org_admin`, `member` with isAdmin helper, fromJson, toJson)
  - [x] 03.04 — `ProjectStatus` (`active`, `completed`, `archived` with values, labels, fromJson, toJson)
  - [x] 03.05 — JSON enum conversion & unit tests (`lib/domain/entities/enums.dart`, `lib/core/utils/enum_ui_extensions.dart`, `test/domain/entities/enums_test.dart`)
- **Key Changes:**
  - Created `lib/domain/entities/enums.dart` (pure Dart domain layer).
  - Created `lib/core/utils/enum_ui_extensions.dart` (UI theme colors and icons mapping).
  - Created `test/domain/entities/enums_test.dart` (8 comprehensive enum tests).
- **Verification Results:**
  - `flutter analyze`: Exit code 0 (No issues found)
  - `flutter test`: Exit code 0 (21/21 tests passed)

---

## Phase 04 — Domain Entities
- **Status:** Completed ✅
- **Micro-phases:**
  - [x] 04.01 — `Organization` (Domain entity with Equatable support)
  - [x] 04.02 — `User` (Domain entity with Equatable support)
  - [x] 04.03 — `OrgMember` (Scoping relationship with UserRole support)
  - [x] 04.04 — `Project` (Scoped project entity with ProjectStatus support)
  - [x] 04.05 — `Task` (Task lifecycle entity with status/priority enums and nullable assignee)
  - [x] 04.06 — `Comment` (Read-only task comments - renamed fields to `authorId`/`body` to match JSON schema)
  - [x] 04.07 — `Notification` (Task assignment events)
  - [x] 04.08 — Entity tests (`test/domain/entities/entities_test.dart`)
- **Key Changes:**
  - Created separate files for each entity class under `lib/domain/entities/`.
  - Created `lib/domain/entities/entities.dart` (barrel file exporting all entities and enums).
  - Created `test/domain/entities/entities_test.dart` (7 unit tests checking values, copyWith, and equality).
- **Verification Results:**
  - `flutter analyze`: Exit code 0 (No issues found)
  - `flutter test`: Exit code 0 (28/28 tests passed)

---

## Phase 05 — JSON Models
- **Status:** Completed ✅
- **Micro-phases:**
  - [x] 05.01 — `OrganizationModel` (Freezed + json_serializable model)
  - [x] 05.02 — `UserModel` (Freezed + json_serializable model)
  - [x] 05.03 — `OrgMemberModel` (Freezed + json_serializable model)
  - [x] 05.04 — `ProjectModel` (Freezed + json_serializable model)
  - [x] 05.05 — `TaskModel` (Freezed + json_serializable model with custom due date format string serialization)
  - [x] 05.06 — `CommentModel` (Freezed + json_serializable model - renamed fields to `authorId`/`body` to match JSON schema)
  - [x] 05.07 — `NotificationModel` (Freezed + json_serializable model)
  - [x] 05.08 — `AuthCredentialModel` (Freezed + json_serializable model)
  - [x] 05.09 — `AuthResponseModel` (Freezed + json_serializable model)
  - [x] 05.10 — Generate serialization (`dart run build_runner build --delete-conflicting-outputs` -> wrote 27 outputs)
  - [x] 05.11 — Model parsing tests (`test/data/models/models_test.dart`)
- **Key Changes:**
  - Created Freezed model classes mapping JSON keys (e.g. snake_case keys like `avatar_url`, `created_at`, `due_date`) to camelCase Dart attributes.
  - Setup custom converters for domain enums (`UserRole`, `ProjectStatus`, `TaskStatus`, `TaskPriority`) to/from string values.
  - Setup custom date formatter for `due_date` to output exactly `"YYYY-MM-DD"`.
  - Added `toDomain()` and `fromDomain()` methods to all applicable model classes.
  - Configured `invalid_annotation_target` to be ignored in [`analysis_options.yaml`](file:///Users/rishavgautam/Documents/newPro/analysis_options.yaml).
  - Created [`test/data/models/models_test.dart`](file:///Users/rishavgautam/Documents/newPro/test/data/models/models_test.dart) with 9 serialization & mapping unit tests.
- **Verification Results:**
  - `flutter analyze`: Exit code 0 (No issues found)
  - `flutter test`: Exit code 0 (37/37 tests passed)

---

## Phase 06 — Mock Data Source
- **Status:** Completed ✅
- **Micro-phases:**
  - [x] 06.01 — Data-source contract (`MockDataSource` interface)
  - [x] 06.02 — Asset loader (Supports standard Flutter `AssetBundle` or VM file parsing injection)
  - [x] 06.03 — Root JSON decoder (Parses asset JSON data into collections)
  - [x] 06.04 — Organizations collection
  - [x] 06.05 — Users collection
  - [x] 06.06 — Org members collection
  - [x] 06.07 — Projects collection
  - [x] 06.08 — Tasks collection
  - [x] 06.09 — Comments collection
  - [x] 06.10 — Notifications collection
  - [x] 06.11 — Auth collection
  - [x] 06.12 — In-memory working store (Mutations are held in-memory, cascade deletes projects -> tasks)
  - [x] 06.13 — Artificial delay (Simulates 500ms network latency; can be toggled off in tests)
  - [x] 06.14 — Data-source tests (`test/data/datasources/mock_data_source_test.dart`)
- **Key Changes:**
  - Created `lib/debug/mock_scenario.dart` and `lib/debug/mock_scenario_controller.dart` to simulate `normal`, `offline`, `error404`, `errorTimeout`, and `errorValidation` states.
  - Implemented `MockDataSourceImpl` supporting in-memory CRUD operations, cascade deletes, error simulation throwing the correct `AppException` subclass.
  - Added [`test/data/datasources/mock_data_source_test.dart`](file:///Users/rishavgautam/Documents/newPro/test/data/datasources/mock_data_source_test.dart) covering mock data validation, project/task lifecycle, and all scenario-control exceptions.
- **Verification Results:**
  - `flutter analyze`: Exit code 0 (No issues found)
  - `flutter test`: Exit code 0 (44/44 tests passed)

---

## Phase 07 — Repository Contracts
- **Status:** Completed ✅
- **Micro-phases:**
  - [x] 07.01 — `AuthRepository` (Domain interface contract)
  - [x] 07.02 — `ProjectRepository` (Domain interface contract)
  - [x] 07.03 — `TaskRepository` (Domain interface contract)
  - [x] 07.04 — `UserRepository` (Domain interface contract)
  - [x] 07.05 — `NotificationRepository` (Domain interface contract)
- **Key Changes:**
  - Created individual interface repository contract files under `lib/domain/repositories/` using pure domain entities.
  - Created barrel export file [`lib/domain/repositories/repositories.dart`](file:///Users/rishavgautam/Documents/newPro/lib/domain/repositories/repositories.dart).
- **Verification Results:**
  - `flutter analyze`: Exit code 0 (No issues found)
  - `flutter test`: Exit code 0 (44/44 tests passed)

---

## Phase 08 — Auth Repository
- **Status:** Completed ✅
- **Micro-phases:**
  - [x] 08.01 — `AuthRepositoryImpl` (Implements login, logout, checkSession, and token refresh)
  - [x] 08.02 — Credential validation (Looks up credentials inside mock list and resolves matching User by email)
  - [x] 08.03 — Mock login response (Simulates session restoration and JWT token refresh)
  - [x] 08.04 — Auth repository tests (`test/data/repositories/auth_repository_test.dart`)
- **Key Changes:**
  - Implemented `AuthRepositoryImpl` mapping mock test credentials to domain `User` entities, throwing `AuthException` upon failed matches.
  - Added [`test/data/repositories/auth_repository_test.dart`](file:///Users/rishavgautam/Documents/newPro/test/data/repositories/auth_repository_test.dart) covering valid/invalid login validation, logout simulation, and simulated token refresh.
- **Verification Results:**
  - `flutter analyze`: Exit code 0 (No issues found)
  - `flutter test`: Exit code 0 (48/48 tests passed)

---

## Phase 09 — Project Repository
- **Status:** Completed ✅
- **Micro-phases:**
  - [x] 09.01 — Get projects (Scoped to organization)
  - [x] 09.02 — Get project (Lookup by project ID; throws `NotFoundException` if missing)
  - [x] 09.03 — Create project (Converts entity to model and saves to mock source)
  - [x] 09.04 — Update project (Updates matching project inside mock store)
  - [x] 09.05 — Delete project (Cascade deletes project and its associated tasks)
  - [x] 09.06 — Project repository tests (`test/data/repositories/project_repository_test.dart`)
- **Key Changes:**
  - Implemented `ProjectRepositoryImpl` within `lib/data/repositories/project_repository_impl.dart`.
  - Added [`test/data/repositories/project_repository_test.dart`](file:///Users/rishavgautam/Documents/newPro/test/data/repositories/project_repository_test.dart) covering organization scoping, lookup checks, and project CRUD lifetimes.
- **Verification Results:**
  - `flutter analyze`: Exit code 0 (No issues found)
  - `flutter test`: Exit code 0 (51/51 tests passed)

---

## Phase 10 — Task Repository
- **Status:** Completed ✅
- **Micro-phases:**
  - [x] 10.01 — Get tasks by project
  - [x] 10.02 — Get task (Lookup by ID; throws `NotFoundException` if missing)
  - [x] 10.03 — Create task (Converts entity to model and saves to mock store)
  - [x] 10.04 — Update task (Updates task inside mock store)
  - [x] 10.05 — Delete task (Removes task from mock store)
  - [x] 10.06 — Update status (Changes task lifecycle status)
  - [x] 10.07 — Update priority (Changes task importance level)
  - [x] 10.08 — Assign task (Binds assignee user to task)
  - [x] 10.09 — Unassign task (Removes assignee from task)
  - [x] 10.10 — Repository tests (`test/data/repositories/task_repository_test.dart`)
- **Key Changes:**
  - Implemented `TaskRepositoryImpl` in `lib/data/repositories/task_repository_impl.dart`.
  - Added [`test/data/repositories/task_repository_test.dart`](file:///Users/rishavgautam/Documents/newPro/test/data/repositories/task_repository_test.dart) covering project filtering, task CRUD operations, assignment toggles, and associated comments queries.
- **Verification Results:**
  - `flutter analyze`: Exit code 0 (No issues found)
  - `flutter test`: Exit code 0 (56/56 tests passed)

---

## Phase 11 — User Repository
- **Status:** Completed ✅
- **Micro-phases:**
  - [x] 11.01 — Get current user (Resolved via user profile lookup)
  - [x] 11.02 — Join org_members + users (Finds users associated with org_members matching specific orgId)
  - [x] 11.03 — Get member role (Looks up user role inside organization scope; throws `NotFoundException` if absent)
  - [x] 11.04 — User repository tests (`test/data/repositories/user_repository_test.dart`)
- **Key Changes:**
  - Implemented `UserRepositoryImpl` in `lib/data/repositories/user_repository_impl.dart`.
  - Added [`test/data/repositories/user_repository_test.dart`](file:///Users/rishavgautam/Documents/newPro/test/data/repositories/user_repository_test.dart) covering user lookup, org scoping members, and member roles validation.
- **Verification Results:**
  - `flutter analyze`: Exit code 0 (No issues found)
  - `flutter test`: Exit code 0 (59/59 tests passed)

---

## Phase 12 — Riverpod Dependency Injection
- **Status:** Completed ✅
- **Micro-phases:**
  - [x] 12.01 — Data-source provider (Returns `MockDataSource` instance)
  - [x] 12.02 — Cache provider (Returns placeholder `LocalCacheDataSource` instance)
  - [x] 12.03 — Auth repository provider (Returns `AuthRepositoryImpl` instance)
  - [x] 12.04 — Project repository provider (Returns `ProjectRepositoryImpl` instance)
  - [x] 12.05 — Task repository provider (Returns `TaskRepositoryImpl` instance)
  - [x] 12.06 — User repository provider (Returns `UserRepositoryImpl` instance)
  - [x] 12.07 — Notification repository provider (Returns `NotificationRepositoryImpl` instance)
  - [x] 12.08 — Test provider overrides (`test/core/di/providers_test.dart`)
- **Key Changes:**
  - Declared all Riverpod providers inside [`lib/core/di/providers.dart`](file:///Users/rishavgautam/Documents/newPro/lib/core/di/providers.dart).
  - Created [`test/core/di/providers_test.dart`](file:///Users/rishavgautam/Documents/newPro/test/core/di/providers_test.dart) verifying default implementations and testing provider overrides.
- **Verification Results:**
  - `flutter analyze`: Exit code 0 (No issues found)
  - `flutter test`: Exit code 0 (63/63 tests passed)

---

## Phase 13 — Use Cases
- **Status:** Completed ✅
- **Micro-phases:**
  - [x] 13.01 — LoginUseCase (Handles user authentication)
  - [x] 13.02 — LogoutUseCase (Clears user session)
  - [x] 13.03 — CheckSessionUseCase (Verifies active user session)
  - [x] 13.04 — RefreshTokenUseCase (Retrieves new access token)
  - [x] 13.05 — GetProjectsUseCase (Retrieves organization-scoped projects)
  - [x] 13.06 — GetProjectUseCase (Retrieves project by ID)
  - [x] 13.07 — CreateProjectUseCase (Creates a new project)
  - [x] 13.08 — UpdateProjectUseCase (Updates project details)
  - [x] 13.09 — DeleteProjectUseCase (Deletes project and cascade clears tasks)
  - [x] 13.10 — GetTasksUseCase (Retrieves tasks scoped by project)
  - [x] 13.11 — GetTaskUseCase (Retrieves task by ID)
  - [x] 13.12 — CreateTaskUseCase (Creates a new task)
  - [x] 13.13 — UpdateTaskUseCase (Updates task details)
  - [x] 13.14 — DeleteTaskUseCase (Deletes a task)
  - [x] 13.15 — AssignTaskUseCase (Assigns task to organization user)
  - [x] 13.16 — UnassignTaskUseCase (Removes assignee user from task)
  - [x] 13.17 — GetOrganizationMembersUseCase (Retrieves users inside organization)
  - [x] Use Cases tests (`test/domain/usecases/usecases_test.dart`)
- **Key Changes:**
  - Created 17 distinct clean architecture UseCase classes under [`lib/domain/usecases/`](file:///Users/rishavgautam/Documents/newPro/lib/domain/usecases/).
  - Created barrel export [`lib/domain/usecases/usecases.dart`](file:///Users/rishavgautam/Documents/newPro/lib/domain/usecases/usecases.dart).
  - Exposed all UseCase classes via Riverpod Providers in [`lib/core/di/providers.dart`](file:///Users/rishavgautam/Documents/newPro/lib/core/di/providers.dart).
  - Added [`test/domain/usecases/usecases_test.dart`](file:///Users/rishavgautam/Documents/newPro/test/domain/usecases/usecases_test.dart) mocking repositories using `mocktail` and verifying delegation behaviors.
- **Verification Results:**
  - `flutter analyze`: Exit code 0 (No issues found)
  - `flutter test`: Exit code 0 (80/80 tests passed)

---

## Phase 14 — Secure Session Storage
- **Status:** Completed ✅
- **Micro-phases:**
  - [x] 14.01 — Secure storage wrapper (Creates abstract interface SecureStorage)
  - [x] 14.02 — Save access token (Writes token and calculated expiry ISO timestamps securely)
  - [x] 14.03 — Save refresh token (Writes refresh token value securely)
  - [x] 14.04 — Save session metadata (Stores user ID, organization ID, and role mapping; never stores passwords)
  - [x] 14.05 — Read session (Fetches full stored token and metadata variables)
  - [x] 14.06 — Clear session (Wipes out all stored session credentials from hardware secure store)
  - [x] 14.07 — Storage tests (`test/data/datasources/secure_storage_test.dart`)
- **Key Changes:**
  - Implemented `SecureStorageImpl` wrapping `FlutterSecureStorage` in [`lib/data/datasources/secure_storage.dart`](file:///Users/rishavgautam/Documents/newPro/lib/data/datasources/secure_storage.dart).
  - Registered `secureStorageProvider` inside [`lib/core/di/providers.dart`](file:///Users/rishavgautam/Documents/newPro/lib/core/di/providers.dart).
  - Added [`test/data/datasources/secure_storage_test.dart`](file:///Users/rishavgautam/Documents/newPro/test/data/datasources/secure_storage_test.dart) verifying write/read and deletion calls.
- **Verification Results:**
  - `flutter analyze`: Exit code 0 (No issues found)
  - `flutter test`: Exit code 0 (90/90 tests passed)

---

## Phase 15 — Token Expiry and Refresh
- **Status:** Completed ✅
- **Micro-phases:**
  - [x] 15.01 — Injectable clock (Abstracts DateTime.now() calculations via injectable `Clock` model)
  - [x] 15.02 — Access-token expiry (Tracks and calculates 900-second token lifetime limits)
  - [x] 15.03 — Refresh-token expiry (Tracks and calculates 604800-second token lifetime limits)
  - [x] 15.04 — Simulated refresh (Triggers renewal interceptor automatically when token expires before API calls)
  - [x] 15.05 — Refresh tests (`test/data/repositories/auth_repository_test.dart`)
- **Key Changes:**
  - Created [`Clock`](file:///Users/rishavgautam/Documents/newPro/lib/core/utils/clock.dart) contract and `SystemClock` implementation.
  - Integrated `Clock` and `SecureStorage` into `AuthRepositoryImpl` to calculate expiry, check sessions, and handle auto-refreshes.
  - Bound `ensureValidToken()` to `ProjectRepositoryImpl`, `TaskRepositoryImpl`, `UserRepositoryImpl`, and `NotificationRepositoryImpl` to enforce auto-refreshes.
  - Rewrote [`test/data/repositories/auth_repository_test.dart`](file:///Users/rishavgautam/Documents/newPro/test/data/repositories/auth_repository_test.dart) to verify valid access token, expired access + valid refresh (auto-renew), and fully expired refresh token states.
- **Verification Results:**
  - `flutter analyze`: Exit code 0 (No issues found)
  - `flutter test`: Exit code 0 (93/93 tests passed)

---

## Phase 16 — Auth State
- **Status:** Completed ✅
- **Micro-phases:**
  - [x] 16.01 — AuthState models (Freezed union representing initial, loading, authenticated, unauthenticated, and error states)
  - [x] 16.02 — AuthNotifier notifier (Coordinates login, logout, and session restoration actions)
  - [x] 16.03 — Session boot logic (Restores credentials, retrieves user profiles, and updates auth state)
  - [x] 16.04 — Sign-in logic (Submits login requests, maps custom errors via ErrorMapper, and updates auth state)
  - [x] 16.05 — Sign-out logic (Clears secure storage session data and transitions state)
  - [x] 16.06 — Auth notifier tests (`test/features/auth/state/auth_notifier_test.dart`)
- **Key Changes:**
  - Created [`AuthState`](file:///Users/rishavgautam/Documents/newPro/lib/features/auth/state/auth_state.dart) and [`AuthNotifier`](file:///Users/rishavgautam/Documents/newPro/lib/features/auth/state/auth_notifier.dart).
  - Registered `authNotifierProvider` in [`lib/core/di/providers.dart`](file:///Users/rishavgautam/Documents/newPro/lib/core/di/providers.dart).
  - Created [`test/features/auth/state/auth_notifier_test.dart`](file:///Users/rishavgautam/Documents/newPro/test/features/auth/state/auth_notifier_test.dart) asserting state transitions.
- **Verification Results:**
  - `flutter analyze`: Exit code 0 (No issues found)
  - `flutter test`: Exit code 0 (100/100 tests passed)

---

## Phase 17 — Routing
- **Status:** Completed ✅
- **Micro-phases:**
  - [x] 17.01 — GoRouter foundation (Set up GoRouter routing paths structure)
  - [x] 17.02 — Splash route (Registers `/splash` pointing to placeholder screen)
  - [x] 17.03 — Login route (Registers `/login` pointing to placeholder screen)
  - [x] 17.04 — Deep links routes (Registers `/`, `/projects/:id`, `/projects/:id/tasks/:taskId`)
  - [x] 17.05 — Auth redirect guards (Redirects to `/splash` on boot, to `/login` when unauthenticated, and to `/` when authenticated)
  - [x] 17.06 — Router provider (Exposes GoRouter provider with refreshListenable referencing auth changes)
  - [x] 17.07 — Routing tests (`test/app/router/app_router_test.dart`)
- **Key Changes:**
  - Created simple stub presentation screens under features directories to make GoRouter definitions compile cleanly.
  - Implemented `handleRedirect` redirect logic in [`lib/app/router/app_router.dart`](file:///Users/rishavgautam/Documents/newPro/lib/app/router/app_router.dart).
  - Integrated `routerProvider` into the main application container [`lib/app/app.dart`](file:///Users/rishavgautam/Documents/newPro/lib/app/app.dart) using `MaterialApp.router`.
  - Added [`test/app/router/app_router_test.dart`](file:///Users/rishavgautam/Documents/newPro/test/app/router/app_router_test.dart) verifying redirects across all authentication states.
  - Corrected the initial MaterialApp smoke test inside [`test/widget_test.dart`](file:///Users/rishavgautam/Documents/newPro/test/widget_test.dart) to expect the splash screen location.
- **Verification Results:**
  - `flutter analyze`: Exit code 0 (No issues found)
  - `flutter test`: Exit code 0 (105/105 tests passed)

---

## Phase 18 — Splash
- **Status:** Completed ✅
- **Micro-phases:**
  - [x] 18.01 — Splash UI (Animated gradient theme showing brand icon, custom gradient title, and system theme adaptability)
  - [x] 18.02 — Session check (Triggers AuthNotifier's restoreSession() check automatically upon screen mounting)
  - [x] 18.03 — Loading state (Displays a clean, centered circular progress indicator while loading)
  - [x] 18.04 — Login redirect (Redirects automatically to /login if no valid credentials found in secure storage)
  - [x] 18.05 — Home redirect (Redirects automatically to / if valid access credentials found)
  - [x] 18.06 — Splash widget test (`test/features/splash/presentation/splash_screen_test.dart`)
- **Key Changes:**
  - Implemented beautiful animated brand UI for [`SplashScreen`](file:///Users/rishavgautam/Documents/newPro/lib/features/splash/presentation/splash_screen.dart).
  - Added [`test/features/splash/presentation/splash_screen_test.dart`](file:///Users/rishavgautam/Documents/newPro/test/features/splash/presentation/splash_screen_test.dart) asserting logo rendering, brand texts, and correct automatic invocation of session check.
- **Verification Results:**
  - `flutter analyze`: Exit code 0 (No issues found)
  - `flutter test`: Exit code 0 (106/106 tests passed)

---

## Phase 19 — Login
- **Status:** Completed ✅
- **Micro-phases:**
  - [x] 19.01 — Login layout (Centered brand logo + styled validation card supporting adaptive theme mode)
  - [x] 19.02 — Email field (Prefix envelope icon + error validation pattern checks)
  - [x] 19.03 — Password field (Prefix lock icon + visibility show/hide toggle + length validation checks)
  - [x] 19.04 — Client validation (Enforces non-empty values, valid email regex pattern, and at least 6-character length passwords)
  - [x] 19.05 — Login submission (Invokes AuthNotifier login requests on validation success)
  - [x] 19.06 — Loading state (Disables fields and embeds loading spinner inside elevated button during requests)
  - [x] 19.07 — Error state (Renders a styled error card warning with error icon on failed login attempts)
  - [x] 19.08 — Success navigation (Router state guard handles automatic redirect to dashboard upon successful login)
  - [x] 19.09 — Login widget tests (`test/features/auth/presentation/login_screen_test.dart`)
- **Key Changes:**
  - Re-implemented [`LoginScreen`](file:///Users/rishavgautam/Documents/newPro/lib/features/auth/presentation/login_screen.dart) with full interactable form and validation support.
  - Created [`test/features/auth/presentation/login_screen_test.dart`](file:///Users/rishavgautam/Documents/newPro/test/features/auth/presentation/login_screen_test.dart) covering all validation logic, visibility toggle clicks, notifier bindings, error warning presentation, and spinner overlays.
- **Verification Results:**
  - `flutter analyze`: Exit code 0 (No issues found)
  - `flutter test`: Exit code 0 (113/113 tests passed)

---

## Phase 20 — Register
- **Status:** Completed ✅
- **Micro-phases:**
  - [x] 20.01 — Register UI (Animated layout matching design tokens, custom lightning logo and team intro subtitles)
  - [x] 20.02 — Form fields (Full Name, Email, Password fields with descriptive prefix icons and inline validation helpers)
  - [x] 20.03 — Validation (Requires non-empty Name, valid Email regex pattern, and at least 6-character Password length)
  - [x] 20.04 — Simulated success (Register action simulates registration by saving session token, refresh token, and scoping metadata)
  - [x] 20.05 — Navigation (GoRouter configuration handles automatic navigation to dashboard upon successful account creation)
  - [x] 20.06 — Widget tests (`test/features/auth/presentation/register_screen_test.dart`)
- **Key Changes:**
  - Created interactive [`RegisterScreen`](file:///Users/rishavgautam/Documents/newPro/lib/features/auth/presentation/register_screen.dart).
  - Added simulated registration support to `AuthNotifier` in [`lib/features/auth/state/auth_notifier.dart`](file:///Users/rishavgautam/Documents/newPro/lib/features/auth/state/auth_notifier.dart) that sets authenticated states and writes session data to `SecureStorage`.
  - Configured redirect routes logic inside [`lib/app/router/app_router.dart`](file:///Users/rishavgautam/Documents/newPro/lib/app/router/app_router.dart) to allow `/register` for unauthenticated visitors.
  - Wrote [`test/features/auth/presentation/register_screen_test.dart`](file:///Users/rishavgautam/Documents/newPro/test/features/auth/presentation/register_screen_test.dart) asserting validation blocks, visibility toggle switches, notifier integrations, error banners, and progress loader spinners.
  - Updated router redirect tests inside [`test/app/router/app_router_test.dart`](file:///Users/rishavgautam/Documents/newPro/test/app/router/app_router_test.dart) to test `/register` paths behavior under unauthenticated and authenticated states.
  - Added `register` unit test in [`test/features/auth/state/auth_notifier_test.dart`](file:///Users/rishavgautam/Documents/newPro/test/features/auth/state/auth_notifier_test.dart).
- **Verification Results:**
  - `flutter analyze`: Exit code 0 (No issues found)
  - `flutter test`: Exit code 0 (121/121 tests passed)

---

## Phase 21 — Authorization
- **Status:** Completed ✅
- **Micro-phases:**
  - [x] 21.01 — Current user context (Created clean-architecture service exposing active user's secure metadata)
  - [x] 21.02 — Admin rule (Asserts current user has org_admin role, otherwise throws AuthorizationException)
  - [x] 21.03 — Project-delete rule (Requires org_admin role plus user orgId match project orgId)
  - [x] 21.04 — Member-management rule (Requires org_admin role plus user orgId match member management target orgId)
  - [x] 21.05 — Cross-org assignment rule (Asserts assignee's orgId matches task project's orgId)
  - [x] 21.06 — Authorization tests (`test/core/auth/authorization_service_test.dart`)
- **Key Changes:**
  - Created [`AuthorizationService`](file:///Users/rishavgautam/Documents/newPro/lib/core/auth/authorization_service.dart) holding core business rule checks and throwing `AuthorizationException` on failures.
  - Registered `authorizationServiceProvider` in [`lib/core/di/providers.dart`](file:///Users/rishavgautam/Documents/newPro/lib/core/di/providers.dart).
  - Updated `DeleteProjectUseCase` to assert `checkProjectDelete` before invoking the repository.
  - Updated `AssignTaskUseCase` to query project and target user's membership to assert cross-org assignment checks.
  - Created direct unit tests in [`test/core/auth/authorization_service_test.dart`](file:///Users/rishavgautam/Documents/newPro/test/core/auth/authorization_service_test.dart) testing metadata context retrieval, admin rule checks, project delete authorization, member management scope, and cross-org validation.
  - Updated unit tests in [`test/domain/usecases/usecases_test.dart`](file:///Users/rishavgautam/Documents/newPro/test/domain/usecases/usecases_test.dart) to mock `AuthorizationService` and mock dependencies correctly.
- **Verification Results:**
  - `flutter analyze`: Exit code 0 (No issues found)
  - `flutter test`: Exit code 0 (127/127 tests passed)

---

## Phase 22 — Project State
- **Status:** Pending Review / Ready to Start
- **Micro-phases:**
  - [ ] 22.01 — ProjectListState
  - [ ] 22.02 — ProjectNotifier
  - [ ] 22.03 — Load projects
  - [ ] 22.04 — Refresh projects
  - [ ] 22.05 — Create project
  - [ ] 22.06 — Update project
  - [ ] 22.07 — Delete project
