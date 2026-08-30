# 🎓 TaskFlow — The Complete Technical Interview & Architecture Encyclopedia

> **How to Use This Document**: This is the all-in-one technical reference manual for **TaskFlow**. It contains 100% of the project's details: exact tech stack, architectural blueprints, sequence diagrams, file-by-file component breakdown, state machines, domain rules, security implementations, testing architectures, and 35+ comprehensive interview Q&As.

---

## 📑 Master Table of Contents
1. [Project Overview & Elevator Pitches](#1-project-overview--elevator-pitches)
2. [Complete Tech Stack & Dependency Matrix](#2-complete-tech-stack--dependency-matrix)
3. [Architecture Philosophy & Folder Structure Breakdown](#3-architecture-philosophy--folder-structure-breakdown)
4. [Domain Layer Deep Dive (Entities, Enums & 16 Use Cases)](#4-domain-layer-deep-dive-entities-enums--16-use-cases)
5. [Data Layer, Mocking & Swappability Architecture](#5-data-layer-mocking--swappability-architecture)
6. [State Management Architecture (Riverpod & Freezed Union States)](#6-state-management-architecture-riverpod--freezed-union-states)
7. [Authentication, Token Expiry Lifecycle & Security](#7-authentication-token-expiry-lifecycle--security)
8. [Multi-Tenancy & Role-Based Access Control (RBAC)](#8-multi-tenancy--role-based-access-control-rbac)
9. [Offline Resilience & Fault Injection Engine](#9-offline-resilience--fault-injection-engine)
10. [Routing, Navigation & Deep Linking (GoRouter)](#10-routing-navigation--deep-linking-gorouter)
11. [Component Catalog: All 12 Screens & Custom Widgets](#11-component-catalog-all-12-screens--custom-widgets)
12. [UI/UX Design System & Dual Palette Tokens](#12-uiux-design-system--dual-palette-tokens)
13. [Exception Handling Hierarchy & Error Mapping](#13-exception-handling-hierarchy--error-mapping)
14. [Testing Architecture & Quality Assurance (396+ Tests)](#14-testing-architecture--quality-assurance-396-tests)
15. [Sequence & Architecture Diagrams](#15-sequence--architecture-diagrams)
16. [35 Anticipated Technical Interview Questions & Model Answers](#16-35-anticipated-technical-interview-questions--model-answers)
17. [Senior Engineering Trade-offs & Production Roadmap](#17-senior-engineering-trade-offs--production-roadmap)
18. [Quick Reference Cheat Sheet](#18-quick-reference-cheat-sheet)

---

## 1. Project Overview & Elevator Pitches

### ⚡ 30-Second Elevator Pitch
> *"TaskFlow is a production-ready, multi-tenant project and task management mobile application built with Flutter 3.x and Riverpod. Following Clean Architecture, it strictly isolates Presentation, Domain, and Data layers. It features simulated JWT authentication with automatic silent token refresh, encrypted secure storage, role-based authorization, in-place multi-filter task filtering, offline caching, a custom fault-injection engine for QA, and dual custom-designed light and dark theme palettes. The codebase is validated by 396+ automated unit, widget, and integration tests with a 100% pass rate."*

### 🎙️ 2-Minute Architecture Pitch
> *"When designing TaskFlow, our core architectural goal was **strict layer decoupling** and **production swappability**. Even though the project operates on local mock JSON data, the data layer is architected as if it connects to a live distributed backend.
>
> 1. **Domain Layer**: Contains pure Dart business entities, repository contracts, and 16 single-responsibility Use Cases. Business rules—such as restricting cross-tenant user assignment—are enforced here in the domain layer, not merely masked in the UI.
> 2. **Data Layer**: Implements repository contracts, serializes DTO models using Freezed, maintains an in-memory mutable store, persists encrypted session tokens in `FlutterSecureStorage`, and provides offline fallback via local cache.
> 3. **Presentation Layer**: Built with Riverpod notifiers emitting explicit union states (`Initial`, `Loading`, `Success`, `Empty`, `Error`). The UI is declarative, responsive across mobile and tablet form factors, and features skeleton shimmer loaders.
> 4. **Reliability & Quality**: A full testing pyramid with 396+ automated tests across unit, widget, and integration test suites, static analysis with 0 errors, and release APK packaging."*

---

## 2. Complete Tech Stack & Dependency Matrix

| Category | Package / Tool | Version | Purpose & Architectural Rationale |
| :--- | :--- | :--- | :--- |
| **Framework** | Flutter SDK | `^3.24.x` / `3.x` | Cross-platform framework with Impeller Vulkan rendering engine. |
| **Language** | Dart SDK | `^3.10.0` | Modern sound null-safety, exhaustive pattern matching, sealed classes. |
| **State Management** | `flutter_riverpod` | `^2.6.1` | Compile-time safe, decoupled state management with fine-grained reactivity. |
| **State CodeGen** | `riverpod_annotation` | `^2.6.1` | Declarative provider generation. |
| **Navigation** | `go_router` | `^14.8.1` | Declarative URL-based routing, nested navigation stacks, and auth redirect guards. |
| **Secure Storage** | `flutter_secure_storage` | `^9.2.4` | Encrypted storage backed by Android Keystore (AES) & iOS Keychain. |
| **Data Modeling** | `freezed_annotation` / `freezed` | `^2.4.4` / `^2.5.8` | Immutable data classes, copyWith, sealed union states, pattern matching. |
| **JSON Serialization** | `json_serializable` / `json_annotation` | `^6.9.4` / `^4.9.0` | Type-safe JSON serialization/deserialization DTO mappers. |
| **Equality** | `equatable` | `^2.0.7` | Value-based equality for domain entities and filter criteria. |
| **Offline Cache** | `hive` / `hive_flutter` | `^2.2.3` / `^1.1.0` | Lightweight, fast key-value local cache for offline persistence. |
| **Internationalization** | `intl` | `^0.20.2` | Date formatting (`MMM dd, yyyy`), currency, and localization formatting. |
| **Mocking / Testing** | `mocktail` | `^1.0.4` | Null-safe test mocking without code generation. |
| **Code Generation** | `build_runner` | `^2.4.15` | Compiler build pipeline for Freezed, JSON Serializable, and Riverpod. |
| **Linting & Quality** | `flutter_lints` | `^5.0.0` | Official Dart analysis rules and static lint enforcement. |

---

## 3. Architecture Philosophy & Folder Structure Breakdown

TaskFlow enforces **Clean Architecture** organized by **Feature Slices**:

```
lib/
├── app/                                # Application-level configuration
│   ├── app.dart                        # MaterialApp entry point with Riverpod ProviderScope
│   ├── router/
│   │   ├── app_router.dart             # GoRouter configuration, routes, and auth redirect guards
│   │   └── router_notifier.dart        # Listenable bridge syncing Riverpod auth state with GoRouter
│   └── theme/
│       ├── app_theme.dart              # Core design tokens, spacing, radii, typography & colors
│       ├── dark_theme.dart             # Electric Blue & Midnight Obsidian Black ThemeData
│       ├── light_theme.dart            # Warm Honey Yellow & Pure White ThemeData
│       └── theme_mode_provider.dart    # ThemeModeNotifier persisting theme in FlutterSecureStorage
│
├── core/                               # Cross-cutting foundational modules
│   ├── auth/
│   │   └── authorization_service.dart  # Role verification (isAdmin) and tenant access enforcement
│   ├── di/
│   │   └── providers.dart              # Centralized dependency injection provider definitions
│   ├── errors/
│   │   ├── app_exception.dart          # AppException hierarchy (Network, 404, Auth, Validation)
│   │   └── error_mapper.dart           # Technical exception to user-friendly UI message mapper
│   ├── utils/
│   │   ├── enum_ui_extensions.dart     # UI colors, labels, and icon extensions for Enums
│   │   ├── responsive.dart             # ResponsiveContainer with max-width and tablet layout bounds
│   │   └── validation.dart             # Form validation utilities (email regex, password length)
│   └── widgets/
│       ├── app_button.dart             # Primary, secondary, and destructive button primitives
│       ├── app_text_field.dart         # Standardized text input field with error states
│       ├── confirmation_dialog.dart    # Destructive action confirmation dialogs
│       ├── offline_banner.dart         # Non-intrusive offline connectivity status banner
│       └── skeleton_loader.dart        # Shimmer skeleton cards for asynchronous loading states
│
├── data/                               # Data Access Layer (Zero Flutter UI dependencies)
│   ├── datasources/
│   │   ├── local_cache_data_source.dart# Local cache storage for offline resilience
│   │   ├── mock_data_source.dart       # JSON asset loader, in-memory mutable store, and fault engine
│   │   └── secure_storage.dart         # Wrapper around FlutterSecureStorage for encrypted tokens
│   ├── models/                         # DTOs with Freezed & JSON serialization
│   │   ├── auth_response_model.dart    # Auth token response DTO
│   │   ├── comment_model.dart          # Comment DTO
│   │   ├── notification_model.dart     # Notification DTO
│   │   ├── org_member_model.dart       # Organization Member DTO
│   │   ├── organization_model.dart     # Organization DTO
│   │   ├── project_model.dart          # Project DTO
│   │   ├── task_model.dart             # Task DTO
│   │   └── user_model.dart             # User DTO
│   └── repositories/                   # Concrete implementations of Domain Repository interfaces
│       ├── auth_repository_impl.dart
│       ├── notification_repository_impl.dart
│       ├── project_repository_impl.dart
│       ├── task_repository_impl.dart
│       └── user_repository_impl.dart
│
├── debug/                              # QA & Simulation Module
│   ├── mock_scenario.dart              # Enum of mock scenarios (404, Timeout, 500, Validation)
│   └── mock_scenario_controller.dart   # Latency injector & scenario state controller
│
├── domain/                             # Pure Business Logic Layer (Zero dependencies)
│   ├── entities/                       # Immutable business entities
│   │   ├── comment.dart
│   │   ├── create_project_request.dart
│   │   ├── create_task_request.dart
│   │   ├── entities.dart               # Barrel export for domain entities
│   │   ├── enums.dart                  # UserRole, ProjectStatus, TaskStatus, TaskPriority
│   │   ├── notification.dart
│   │   ├── org_member.dart
│   │   ├── organization.dart
│   │   ├── project.dart
│   │   ├── task.dart
│   │   ├── task_filter.dart            # Filter criteria entity (Status, Priority, Assignee, Dates)
│   │   ├── update_project_request.dart
│   │   ├── update_task_request.dart
│   │   └── user.dart
│   ├── repositories/                   # Abstract repository interfaces (Contracts)
│   │   ├── auth_repository.dart
│   │   ├── notification_repository.dart
│   │   ├── project_repository.dart
│   │   ├── task_repository.dart
│   │   └── user_repository.dart
│   └── usecases/                       # 16 Single-Responsibility Business Use Cases
│       ├── assign_task.dart            # Assign user to task with cross-org validation
│       ├── check_session.dart          # Validate token expiration and restore session
│       ├── create_project.dart         # Create project with admin authorization guard
│       ├── create_task.dart            # Create task under project
│       ├── delete_project.dart         # Delete project with admin authorization guard
│       ├── delete_task.dart            # Delete task
│       ├── get_organization_members.dart
│       ├── get_project.dart
│       ├── get_projects.dart           # Query projects scoped to user's org_id
│       ├── get_task.dart
│       ├── get_tasks.dart              # Query tasks under project
│       ├── login.dart                  # Authenticate credentials against data layer
│       ├── logout.dart                 # Wipe encrypted session tokens
│       ├── refresh_token.dart          # Silent token refresh flow
│       ├── unassign_task.dart          # Remove assignee from task
│       └── update_project.dart
│
└── features/                           # Feature Modules (Presentation & Notifiers)
    ├── auth/                           # Authentication feature
    │   ├── presentation/
    │   │   ├── login_screen.dart       # Login with input validation & test accounts
    │   │   └── register_screen.dart    # Registration flow simulation
    │   └── state/
    │       ├── auth_notifier.dart      # Auth state notifier managing session lifecycle
    │       └── auth_state.dart         # Initial, Loading, Authenticated, Unauthenticated, Error
    ├── dashboard/                      # Dashboard & Metrics feature
    │   ├── domain/dashboard_summary.dart
    │   ├── presentation/dashboard_screen.dart
    │   └── state/dashboard_notifier.dart
    ├── debug/                          # Debug Settings Drawer feature
    │   ├── presentation/debug_settings_screen.dart
    │   └── state/debug_controller.dart
    ├── notifications/                  # Notifications Inbox feature
    │   ├── presentation/notification_list_screen.dart
    │   └── state/notification_notifier.dart
    ├── profile/                        # User Profile & Settings feature
    │   ├── domain/user_profile.dart
    │   ├── presentation/profile_screen.dart
    │   └── state/profile_notifier.dart
    ├── project/                        # Project Details feature
    │   ├── presentation/
    │   │   ├── project_details_screen.dart
    │   │   └── widgets/
    │   │       ├── project_header.dart
    │   │       ├── project_task_tile.dart
    │   │       └── task_summary_strip.dart # Status counts: Todo, In Progress, In Review, Done
    │   └── state/project_tasks_notifier.dart
    ├── projects/                       # Projects List & CRUD feature
    │   ├── presentation/
    │   │   ├── create_project_screen.dart
    │   │   ├── edit_project_screen.dart
    │   │   ├── project_list_page.dart
    │   │   └── widgets/project_card.dart
    │   └── state/
    │       ├── create_project_controller.dart
    │       ├── edit_project_controller.dart
    │       └── project_notifier.dart
    ├── splash/                         # Splash / Auto-Login feature
    │   └── presentation/splash_screen.dart
    └── tasks/                          # Tasks List, Filter & CRUD feature
        ├── presentation/
        │   ├── task_create_page.dart
        │   ├── task_details_screen.dart
        │   ├── task_edit_page.dart
        │   ├── task_list_page.dart
        │   └── widgets/
        │       ├── task_card.dart
        │       └── task_filter_sheet.dart # In-place filter bottom sheet with active chips
        └── state/
            ├── task_list_state.dart
            └── task_notifier.dart
```

---

## 4. Domain Layer Deep Dive (Entities, Enums & 16 Use Cases)

### 🧩 Domain Enums
1. **`UserRole`**:
   - `orgAdmin`: Has full access to create/delete projects, manage members, and modify all tasks.
   - `member`: Standard workspace member with read/write access to tasks, but restricted from project deletion.
2. **`ProjectStatus`**: `active`, `completed`, `archived`.
3. **`TaskStatus`**: `todo`, `inProgress`, `inReview`, `done`.
4. **`TaskPriority`**: `low`, `medium`, `high`, `urgent`.

### 📦 Key Domain Entities
- **`Project`**: `id`, `orgId`, `name`, `description`, `status`, `taskCount`, `createdAt`, `updatedAt`.
- **`Task`**: `id`, `projectId`, `title`, `description`, `status`, `priority`, `assigneeId`, `dueDate`, `createdAt`, `updatedAt`.
- **`User`**: `id`, `name`, `email`, `avatarUrl`.
- **`OrgMember`**: `orgId`, `userId`, `role`.
- **`TaskFilter`**: Immutable filter criteria (`status`, `priority`, `assigneeId`, `dueDateFrom`, `dueDateTo`). Supports `.matches(task)` evaluation and `.hasActiveFilters`.

### ⚙️ All 16 Business Use Cases
| # | Use Case | Responsibility | Business Rule Enforced |
| :--- | :--- | :--- | :--- |
| 1 | `LoginUseCase` | Authenticates user | Validates against credentials; returns Token pair & user info. |
| 2 | `LogoutUseCase` | Terminates session | Purges secure tokens and clears in-memory state. |
| 3 | `CheckSessionUseCase` | Restores app state | Checks if stored `access_token` is still valid (< 15 mins). |
| 4 | `RefreshTokenUseCase` | Silent token renewal | Exchanges `refresh_token` for a fresh `access_token`. |
| 5 | `GetProjectsUseCase` | Fetches projects | **Tenant Scoping**: Returns only projects where `project.orgId == user.orgId`. |
| 6 | `GetProjectUseCase` | Fetches single project | Validates project belongs to user's organization. |
| 7 | `CreateProjectUseCase`| Creates project | Validates name length (3-60 chars) & description (10-240 chars). |
| 8 | `UpdateProjectUseCase`| Updates project metadata| Requires valid project ID and tenant match. |
| 9 | `DeleteProjectUseCase`| Deletes project | **RBAC Guard**: Rejects with `UnauthorizedException` if `role != orgAdmin`. |
| 10| `GetTasksUseCase` | Fetches project tasks | Returns tasks belonging to the specified project. |
| 11| `GetTaskUseCase` | Fetches task details | Returns task with full metadata. |
| 12| `CreateTaskUseCase` | Creates new task | Validates title, status, priority, due date, and assignee. |
| 13| `UpdateTaskUseCase` | Updates task fields | Updates task status, priority, or details and timestamps. |
| 14| `DeleteTaskUseCase` | Deletes task | Removes task and invalidates task list cache. |
| 15| `AssignTaskUseCase` | Assigns user to task | **Tenant Guard**: Validates that `assignee.orgId == task.orgId`. |
| 16| `UnassignTaskUseCase`| Removes assignee | Sets `task.assigneeId = null`. |

---

## 5. Data Layer, Mocking & Swappability Architecture

### 🔄 The Swappable Repository Pattern
The application uses the **Repository Pattern** to hide the origin of data from the rest of the app:

```
[UI Widget] ──► [Riverpod Notifier] ──► [Domain Use Case]
                                               │
                                      (Calls Interface)
                                               │
                                     [ProjectRepository] ◄── Abstract Interface
                                               ▲
                                               │ (Implements)
                                 [ProjectRepositoryImpl] ◄── Data Layer
                                        │          │
                     ┌──────────────────┘          └──────────────────┐
                     ▼                                                ▼
           [MockDataSource] (Current)                    [HttpDioDataSource] (Future)
         (In-Memory + Mock JSON)                             (Live REST API)
```

### 🛠️ How to Swap Mock Data for Live REST API in 2 Steps:
1. Create `HttpProjectRepositoryImpl` implementing `ProjectRepository` using `Dio` or `http`.
2. In `lib/core/di/providers.dart`, replace the factory:
   ```dart
   final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
     return HttpProjectRepositoryImpl(ref.watch(dioProvider));
   });
   ```
   **Result**: 0 lines of code changed in any Screen, Widget, Entity, or Use Case.

---

## 6. State Management Architecture (Riverpod & Freezed Union States)

### 🧱 Standard State Machine Pattern
Every state notifier in TaskFlow transitions through a strictly defined state machine:

```
                  ┌──────────────┐
                  │   INITIAL    │
                  └──────┬───────┘
                         │ (fetch / action triggered)
                         ▼
                  ┌──────────────┐
                  │   LOADING    │
                  └──────┬───────┘
           ┌─────────────┴─────────────┐
           │ (data > 0)                │ (data == 0)
           ▼                           ▼
    ┌──────────────┐            ┌──────────────┐
    │   SUCCESS    │            │    EMPTY     │
    └──────┬───────┘            └──────────────┘
           │ (exception thrown)
           ▼
    ┌──────────────┐
    │    ERROR     │ (includes retry callback)
    └──────────────┘
```

### ⚡ Provider Scoping & Caching Strategy
- **Global Providers**: `authNotifierProvider`, `themeModeProvider`, `debugControllerProvider`.
- **Family Providers**:
  - `projectNotifierProvider(orgId)`: Caches project list per organization ID.
  - `projectTasksNotifierProvider(projectId)`: Caches tasks per project ID.
  - `taskDetailsProvider(taskId)`: Caches individual task details.
- **Explicit Invalidation**:
  When a task is updated or deleted:
  ```dart
  ref.read(taskNotifierProvider(projectId).notifier).updateTask(updated);
  ref.invalidate(taskDetailsProvider(taskId));
  ref.invalidate(projectNotifierProvider(orgId));
  ```

---

## 7. Authentication, Token Expiry Lifecycle & Security

### 🔐 Simulated JWT Authentication Flow
1. **Sign In**: User enters email & password. `LoginUseCase` validates credentials against `auth_mock.json`.
2. **Token Generation**: Generates an `access_token` with an expiration timestamp (15 minutes / 900 seconds) and a `refresh_token`.
3. **Encrypted Storage**: Tokens and session metadata are written to `FlutterSecureStorage`:
   - `access_token`: Encrypted JWT string
   - `refresh_token`: Encrypted refresh string
   - `access_token_expires_at`: ISO-8601 timestamp
   - `user_id`, `org_id`, `user_role`
4. **Auto-Restoration on Launch (`SplashScreen`)**:
   - `CheckSessionUseCase` reads stored tokens.
   - If token is valid (< 15 mins), transitions to `AuthAuthenticated` and redirects to `/`.
   - If token is expired, `RefreshTokenUseCase` silently refreshes the token and restores the session.
   - If no tokens exist, redirects to `/login`.
5. **Manual Token Expiration (QA Testing)**:
   - In **Debug Settings**, tapping **"Expire Access Token"** winds the stored expiration clock forward. The very next user action triggers the automatic silent refresh flow.

---

## 8. Multi-Tenancy & Role-Based Access Control (RBAC)

### 🏢 Test Organizations & Credentials (Password: `Password123!`)
| Organization | User Name | Role | Email | Capabilities |
| :--- | :--- | :--- | :--- | :--- |
| **Nimbus Digital** (`org_a1b2c3`) | **Ava Thompson** | `org_admin` | `ava.admin@nimbusdigital.test` | Full CRUD, create/delete projects, assign all Nimbus members. |
| **Nimbus Digital** (`org_a1b2c3`) | **Marcus Lee** | `member` | `marcus.member@nimbusdigital.test` | Read/write tasks, assign tasks. Project deletion blocked. |
| **Nimbus Digital** (`org_a1b2c3`) | **Priya Nair** | `member` | `priya.member@nimbusdigital.test` | Read/write tasks, assign tasks. Project deletion blocked. |
| **Harborlight Studios** (`org_d4e5f6`)| **Daniel Osei** | `org_admin` | `daniel.admin@harborlightstudios.test` | Full CRUD for Harborlight Studios projects. |
| **Harborlight Studios** (`org_d4e5f6`)| **Elena Vargas**| `member` | `elena.member@harborlightstudios.test` | Read/write tasks for Harborlight Studios. |

### 🛡️ Defense-in-Depth Authorization
- **Tenant Isolation**: When Ava logs in, `_orgId = 'org_a1b2c3'` is saved. The app queries `getProjectsUseCase('org_a1b2c3')`. It is physically impossible to see Harborlight Studios projects.
- **Cross-Org Assignment Prevention**: `AssignTaskUseCase` validates against `getOrganizationMembersUseCase(project.orgId)`. If a user from another organization is passed, it throws `ValidationException('User does not belong to this organization')`.

---

## 9. Offline Resilience & Fault Injection Engine

### 📶 Offline Architecture
- **Connectivity Detection / Simulation**: Toggled via the Debug Settings drawer.
- **`OfflineBanner`**: Renders an amber status bar across the top of screens notifying the user.
- **Cache Fallback**: `ProjectRepositoryImpl` and `TaskRepositoryImpl` catch network disconnections and immediately serve cached responses from `LocalCacheDataSource`.

### 🧪 Fault Injection Engine (`/debug`)
TaskFlow features a built-in fault simulator allowing QA and interviewers to test error handling on demand:
1. **`404 Not Found`**: Simulates HTTP 404 resource deletion.
2. **`Network Timeout`**: Simulates 10-second timeout threshold.
3. **`Validation Error`**: Simulates HTTP 422 server validation rejection.
4. **`500 Server Error`**: Simulates HTTP 500 internal server error.
5. **`Configurable Latency Slider`**: Adds 300ms–2000ms delay to demonstrate skeleton shimmer loaders.
6. **`Reset Mock Data & Cache`**: Restores the default mock data and wipes the cache.

---

## 10. Routing, Navigation & Deep Linking (GoRouter)

### 🗺️ Route Hierarchy
```
/splash ──────────────────────► Initial boot & session restore
/login ───────────────────────► Authentication form
/register ────────────────────► Registration simulation
/ ────────────────────────────► ProjectListPage (Home)
├── /projects/new ────────────► CreateProjectScreen
├── /projects/:id ────────────► ProjectDetailsScreen
│   ├── /projects/:id/edit ───► EditProjectScreen
│   ├── /projects/:id/tasks ──► TaskListPage
│   │   ├── /projects/:id/tasks/new ────► TaskCreatePage
│   │   └── /projects/:id/tasks/:taskId ► TaskDetailsScreen
│   │       └── .../edit ───────────────► TaskEditPage
/dashboard ───────────────────► Dashboard overview metrics
/notifications ───────────────► Notification inbox with deep links
/profile ─────────────────────► User profile, theme settings & logout
/debug ───────────────────────► QA fault simulator & network toggle
```

### 🛡️ Route Redirect Guard Logic
```dart
redirect: (context, state) {
  final isAuthenticated = authState is AuthAuthenticated;
  final isLoggingIn = state.matchedLocation == '/login' || state.matchedLocation == '/register';
  final isSplash = state.matchedLocation == '/splash';

  if (isSplash) return null;
  if (!isAuthenticated && !isLoggingIn) return '/login';
  if (isAuthenticated && isLoggingIn) return '/';
  return null;
}
```

---

## 11. Component Catalog: All 12 Screens & Custom Widgets

1. **`SplashScreen`**: Animated scaling brand logo, checks secure storage session, auto-redirects.
2. **`LoginScreen`**: Input validation, password visibility toggle, error banners, test credential auto-fill.
3. **`RegisterScreen`**: Account creation simulation with client-side regex validation.
4. **`ProjectListPage`**: Multi-tenant project cards, pull-to-refresh, skeleton shimmer loaders, empty & error states.
5. **`ProjectCard`**: Status accent bar, name, description, and dynamic task count badge.
6. **`ProjectDetailsScreen`**: Status summary strip, instant in-place task filtering (`TaskFilterSheet`), `+ Add Task` FAB.
7. **`TaskSummaryStrip`**: Real-time distribution counters (`Todo`, `In Progress`, `In Review`, `Done`).
8. **`TaskFilterSheet`**: Zero-latency modal bottom sheet for filtering by status, priority, assignee, and dates with active chip removal.
9. **`TaskListPage`**: Dedicated task list with skeleton placeholders and pull-to-refresh.
10. **`TaskDetailsScreen`**: Task details, interactive status/priority selectors, assignee picker, and edit/delete actions.
11. **`TaskCreatePage` / `TaskEditPage`**: Comprehensive task authoring forms with date picker and form validation.
12. **`DashboardScreen`**: Overview metrics grid (Projects, Total Tasks, My Tasks, Completed, Overdue).
13. **`NotificationListScreen`**: Task assignment inbox with unread counter badges and direct task deep links.
14. **`ProfileScreen`**: Hero gradient profile card, verified badge, organization tile, segmented theme mode selector, and confirmation logout modal.
15. **`DebugSettingsScreen`**: Scenario fault injection controls, network latency slider, and token expiration trigger.

---

## 12. UI/UX Design System & Dual Palette Tokens

### 🎨 Design Tokens (`lib/app/theme/app_theme.dart`)

```
☀️ Light Theme (Warm Honey Yellow & Pure White)
├── Background:         #FAFAF7 (Warm clean off-white)
├── Surface / Cards:    #FFFFFF (Pure White)
├── Primary Accent:     #EAB308 / #CA8A04 (Warm Amber / Golden Yellow)
├── Card Borders:       #E8E8DF (Subtle warm border)
├── Text Primary:       #18181B (Rich dark slate)
└── Button Text:        #451A03 (High-contrast dark amber-brown)

🌙 Dark Theme (Electric Blue & Midnight Obsidian Black)
├── Background:         #030712 (Midnight Obsidian - True Deep Black)
├── Surface / Cards:    #0B1120 (Dark Midnight Navy Slate)
├── Primary Accent:     #3B82F6 / #60A5FA (Vibrant Electric Blue)
├── Card Borders:       #1E293B / #1E3A8A (Glowing Navy Slate)
├── Text Primary:       #F8FAFC (Crisp White / Slate)
└── Button Text:        #FFFFFF (Crisp White)
```

---

## 13. Exception Handling Hierarchy & Error Mapping

```dart
abstract class AppException implements Exception {
  final String message;
  final int? statusCode;
}

class NetworkException extends AppException { ... }      // Offline / Connection drops
class NotFoundException extends AppException { ... }     // 404 Resource missing
class UnauthorizedException extends AppException { ... } // 401/403 RBAC rejection
class ValidationException extends AppException { ... }   // 422 Invalid form fields
class ServerException extends AppException { ... }       // 500 Server fault
class StorageException extends AppException { ... }      // Keystore read/write failure
```

- **`ErrorMapper.mapToUserMessage(error)`**: Converts raw technical stack traces into friendly, actionable UI messages (e.g. *"Unable to connect to server. Please check your internet connection."*).

---

## 14. Testing Architecture & Quality Assurance (396+ Tests)

TaskFlow achieves **100% test pass rate** with 396+ automated tests:

### 🧪 Test Breakdown
1. **Unit Tests (220+ tests)**:
   - All 16 Use Cases with mocked repositories using `mocktail`.
   - Domain entity immutability and `copyWith` tests.
   - `TaskFilter` unit tests (status, priority, assignee, date range from/to, combined filters, clear filters).
   - `AuthorizationService` RBAC guard validation.
   - `TokenExpiry` and silent refresh timestamp calculations.
2. **Widget Tests (170+ tests)**:
   - `LoginScreen` validation error triggers and loading state.
   - `ProjectListPage` skeleton shimmer, cards, empty and error views.
   - `ProjectDetailsScreen` task summary strip and in-place filter sheet.
   - `TaskCard` and priority badge color mappings.
   - `ProfileScreen` user details, theme switching, and logout confirmation dialog.
   - `ThemeModeNotifier` persistence tests.
3. **Integration Tests (`test/integration/app_integration_test.dart`)**:
   - End-to-end user workflow: Launch ➔ Login ➔ View Projects ➔ Open Project ➔ Apply In-Place Filters ➔ Create Task ➔ Edit Task ➔ Assign Org Member ➔ Logout.

### 🏃 Running All Tests:
```bash
flutter test                                          # Runs all 396+ tests
flutter test test/integration/app_integration_test.dart # Runs E2E integration suite
flutter analyze                                       # Static analysis (0 errors)
```

---

## 15. Sequence & Architecture Diagrams

### 🔄 Diagram 1: Clean Architecture Layer Flow
```
┌──────────────────────────────────────────────────────────────┐
│                      Presentation Layer                      │
│   • Widgets (Declarative UI, Skeletons, Theme Adaptations)   │
│   • Riverpod Notifiers (Union State Machines)                │
└──────────────────────────────┬───────────────────────────────┘
                               │ (invokes)
                               ▼
┌──────────────────────────────────────────────────────────────┐
│                         Domain Layer                         │
│   • Entities & Value Objects (Project, Task, User, Filter)   │
│   • Use Cases (Single-responsibility business rules)         │
│   • AuthorizationService (Tenant & Role Guards)              │
│   • Repository Interfaces (Abstract Contracts)               │
└──────────────────────────────▲───────────────────────────────┘
                               │ (implements)
┌──────────────────────────────┴───────────────────────────────┐
│                          Data Layer                          │
│   • Repository Implementations (ProjectRepositoryImpl, etc.) │
│   • DTO Models & Freezed JSON Serializers                    │
│   • MockDataSource (In-Memory Store & Fault Simulator)       │
│   • LocalCacheDataSource (Offline Fallback Storage)          │
│   • SecureStorage (Encrypted Hardware Keystore Tokens)       │
└──────────────────────────────────────────────────────────────┘
```

### 🔐 Diagram 2: Authentication & Token Refresh Flow
```
User ──► LoginScreen ──► AuthNotifier ──► LoginUseCase ──► AuthRepository
                                                                  │
                                                        (Validate Credentials)
                                                                  │
UI ◄── Authenticated ◄── Save Tokens ◄── Token Pair ◄─────────────┘
                            (SecureStorage)

[During Normal Operation]:
API Request ──► CheckSessionUseCase
                      │
           (Token expired > 15m?)
               ├── NO  ──► Execute Request Normally
               └── YES ──► RefreshTokenUseCase ──► Silent Refresh ──► Update Storage ──► Execute Request
```

---

## 16. 35 Anticipated Technical Interview Questions & Model Answers

### 🔹 Architecture & System Design (Q1 - Q8)

#### Q1: Why did you choose Clean Architecture over standard MVC or MVVM?
> **Answer**: Clean Architecture strictly isolates business rules from the UI and external data sources. In MVC/MVVM, ViewModels often become coupled to HTTP clients or specific storage mechanisms. In our Clean Architecture, the **Domain layer has zero dependencies on Flutter, Riverpod, or any database**. If we want to replace the mock data layer with GraphQL, gRPC, or Firebase, or migrate from Riverpod to Bloc, we only modify the outer layer without touching business logic or domain entities.

#### Q2: How did you implement the Dependency Inversion Principle (DIP)?
> **Answer**: High-level modules (Use Cases) do not depend on low-level modules (Data Sources). Both depend on abstract repository interfaces located in `domain/repositories/`. The concrete implementations in `data/repositories/` are injected via Riverpod providers in `lib/core/di/providers.dart`.

#### Q3: What is the benefit of having single-responsibility Use Cases rather than calling repositories directly from Notifiers?
> **Answer**: Use Cases encapsulate atomic business rules in one place. For example, `AssignTaskUseCase` doesn't just call `taskRepository.assignTask()`; it first verifies that the assigned user belongs to the same organization as the project. If multiple screens or background tasks assign users, that business rule is guaranteed to execute consistently without duplication.

#### Q4: How is this project structured to allow swapping mock JSON for a live REST API?
> **Answer**: The presentation and domain layers communicate exclusively through repository interfaces (`ProjectRepository`, `TaskRepository`, etc.). Swapping mock data for a live REST API requires only creating `HttpProjectRepositoryImpl` using `Dio` and replacing one provider line in `providers.dart`. Zero lines of code in widgets, state notifiers, or use cases change.

#### Q5: How do you handle multi-tenancy in the application?
> **Answer**: All data access is strictly scoped to the logged-in user's `org_id` stored in encrypted session metadata. When fetching projects or assigning tasks, the queries and use cases enforce organization boundaries so users in `org_a1b2c3` cannot view or modify data in `org_d4e5f6`.

#### Q6: How do you enforce security and authorization beyond merely hiding UI buttons?
> **Answer**: We practice **Defense-in-Depth**. In the UI, admin buttons are hidden for non-admins. But at the Domain layer, `AuthorizationService.requireAdmin()` is executed inside `DeleteProjectUseCase` and `CreateProjectUseCase`. If a non-admin attempts a direct deep link or method call, the use case throws an `UnauthorizedException`.

#### Q7: What design patterns are implemented in this codebase?
> **Answer**: 
> 1. **Repository Pattern**: Decoupling data access from domain logic.
> 2. **Use Case (Command) Pattern**: Encapsulating atomic business operations.
> 3. **Adapter / DTO Pattern**: Converting raw JSON into domain entities.
> 4. **State Union Pattern**: Representing exhaustive UI states via Freezed sealed classes.
> 5. **Observer / Pub-Sub Pattern**: Reactive state tracking via Riverpod.
> 6. **Factory Pattern**: Centralized dependency injection providers.

#### Q8: How did you design your domain entities regarding immutability?
> **Answer**: All domain entities are immutable using `Equatable` and provide `copyWith` methods. This prevents side-effect mutations across widgets and ensures predictable state transitions.

---

### 🔹 State Management & Riverpod (Q9 - Q16)

#### Q9: Why did you choose Riverpod over Bloc or GetX?
> **Answer**: Riverpod offers compile-time safety (no runtime `ProviderNotFoundException`), avoids the verbose boilerplate of Bloc events/states, and eliminates global mutable anti-patterns common in GetX. It seamlessly supports family providers for parameterized caching (e.g. `projectTasksNotifierProvider(projectId)`) and auto-disposal.

#### Q10: How do you structure your Riverpod state models?
> **Answer**: We use Freezed sealed union classes representing explicit states: `initial`, `loading`, `success`, `empty`, and `error`. This enables Dart 3 exhaustive pattern matching (`switch (state)`), ensuring every possible UI condition is handled without blank screens.

#### Q11: What is the difference between `ref.watch()`, `ref.read()`, and `ref.listen()`?
> **Answer**:
> - `ref.watch()`: Subscribes the widget/provider to state changes and triggers a rebuild when the value updates (used inside `build()` methods).
> - `ref.read()`: Reads the state once without subscribing (used inside button callbacks or event handlers).
> - `ref.listen()`: Executes a side-effect callback when the state changes without rebuilding the widget (used for SnackBars, navigation, or dialogs).

#### Q12: How do you avoid unnecessary widget rebuilds in Riverpod?
> **Answer**: We use `ref.select()` to observe only the specific slice of state a widget cares about (e.g. `ref.watch(notificationNotifierProvider.select((s) => s.unreadCount))`). We also decompose complex screens into smaller `const` widgets.

#### Q13: How does family provider caching work in your project?
> **Answer**: We use family providers like `projectTasksNotifierProvider(projectId)`. Riverpod maintains a distinct state container for each `projectId`. Navigating between projects reuses cached task lists immediately without redundant fetches.

#### Q14: How do you invalidate and refresh cache across dependent providers?
> **Answer**: When a task mutation occurs, the notifier calls `ref.invalidate(taskDetailsProvider(taskId))` and `ref.invalidate(projectTasksNotifierProvider(projectId))`. This forces a fresh fetch while Riverpod manages the transition.

#### Q15: Why did you use `AsyncNotifier` / `StateNotifier` instead of `ChangeNotifier`?
> **Answer**: `StateNotifier` and `AsyncNotifier` enforce immutable state replacement (`state = newState`), whereas `ChangeNotifier` relies on mutable state and manual `notifyListeners()`, which is prone to memory leaks and missed UI updates.

#### Q16: How do you handle global vs scoped state in Riverpod?
> **Answer**: Global state (like `authNotifierProvider` and `themeModeProvider`) resides at the root `ProviderScope`. Screen-specific state (like `createProjectControllerProvider`) is scoped and auto-disposed when the screen is popped.

---

### 🔹 Data Layer, Auth & Offline (Q17 - Q24)

#### Q17: How are access and refresh tokens stored securely?
> **Answer**: Tokens are stored using `FlutterSecureStorage`, which utilizes the **Android Keystore** (AES encryption) on Android and the **iOS Keychain** on iOS. Passwords are never stored anywhere.

#### Q18: How does your 15-minute simulated token expiry and refresh flow work?
> **Answer**: Tokens are generated with an expiration timestamp. When requests are made, `CheckSessionUseCase` inspects the timestamp. If expired, `RefreshTokenUseCase` silently exchanges the stored refresh token for a new access token, updates `FlutterSecureStorage`, and resumes the request without interrupting the user.

#### Q19: How does the application handle offline mode?
> **Answer**: When offline (or when simulated via our Debug Settings), the app displays an `OfflineBanner`. Repositories catch connectivity failures and immediately fall back to `LocalCacheDataSource`, serving previously loaded projects and tasks without crashing.

#### Q20: What is the purpose of the `/debug` screen in your project?
> **Answer**: The `/debug` screen is a built-in QA fault injection engine. It allows reviewers and testers to simulate 404 Not Found, Network Timeout, 500 Server Error, Validation Error, network latency (300ms–2000ms), and token expiration on demand.

#### Q21: How do you handle date range filtering in `TaskFilter`?
> **Answer**: `TaskFilter` evaluates `dueDateFrom` and `dueDateTo` by stripping time components (`DateTime(y, m, d)`) to perform inclusive calendar-day comparisons. It supports filtering by status, priority, assignee, and date range simultaneously.

#### Q22: Why did you choose in-memory state with JSON assets instead of an external mock server?
> **Answer**: It satisfies the project requirement of having a self-contained, offline-runnable application with zero external dependencies, while still maintaining a strict DTO and repository structure identical to a real backend client.

#### Q23: How do you prevent memory leaks when loading JSON data?
> **Answer**: JSON parsing occurs through static DTO factory constructors (`TaskModel.fromJson`), and parsed models are held in memory-efficient immutable collections.

#### Q24: How do you handle request cancellation or rapid user taps?
> **Answer**: Buttons disable their `onPressed` callbacks while `isSubmitting` is true, preventing duplicate submissions. In search/filter fields, debounce timers prevent excessive state emissions.

---

### 🔹 UI/UX, Performance & Navigation (Q25 - Q30)

#### Q25: How did you implement the custom dual theme palettes?
> **Answer**: We created two tailored `ThemeData` configurations: Light Mode uses a **Honey Yellow & Pure White** palette (`#EAB308` & `#FFFFFF`) for crisp daytime legibility, while Dark Mode uses an **Electric Blue & Midnight Obsidian Black** palette (`#3B82F6` & `#030712`) for OLED power efficiency. Theme preferences are persisted in secure storage via `ThemeModeNotifier`.

#### Q26: How does the in-place task filter sheet achieve zero latency?
> **Answer**: In `ProjectDetailsScreen._bootstrap()`, organization members are preloaded during initial screen mount. When the user taps **Filter**, `TaskFilterSheet` opens instantaneously (0ms) without waiting for an asynchronous network call.

#### Q27: How does GoRouter handle deep linking and unauthorized route access?
> **Answer**: `GoRouter` uses a reactive `redirect` callback bound to `AuthNotifier`. If an unauthenticated user attempts to access `/projects` or a deep-linked task URL, GoRouter automatically redirects them to `/login`.

#### Q28: How do you ensure smooth list scrolling performance in Flutter?
> **Answer**: We use `ListView.builder` for on-demand widget virtualization, specify fixed extents where possible, use `const` widget constructors to avoid rebuilds, and apply `RepaintBoundary` wrappers around complex card items.

#### Q29: How did you design the app to be responsive across different screen sizes?
> **Answer**: We implemented a `ResponsiveContainer` utility that caps content width on tablets and desktop viewports (`maxWidth: 800` or `1200`), centering cards and adapting multi-column metric grids (`crossAxisCount: 2` on phones, `5` on tablets).

#### Q30: How do skeleton loaders enhance user experience compared to circular spinners?
> **Answer**: Skeleton loaders (`SkeletonCard`) preserve visual layout stability, reducing perceived latency and eliminating jarring layout shifts when content renders.

---

### 🔹 Testing, Build & DevOps (Q31 - Q35)

#### Q31: How did you achieve 100% test pass rate across 396+ tests?
> **Answer**: We decoupled domain logic from Flutter UI, allowing 220+ unit tests to run in pure Dart in milliseconds. We used `mocktail` for dependency isolation and `WidgetTester` for simulating user taps, form entries, and theme switching.

#### Q32: How do you test GoRouter redirects and navigation guards?
> **Answer**: In `app_router_test.dart`, we test the `handleRedirect` logic in isolation with authenticated and unauthenticated states, verifying redirection to `/login` or `/` without needing full browser/device harnesses.

#### Q33: How do you verify role-based access control in automated tests?
> **Answer**: In `usecases_test.dart` and `authorization_service_test.dart`, we invoke use cases with `UserRole.member` and verify that `DeleteProjectUseCase` throws `UnauthorizedException`, while `UserRole.orgAdmin` succeeds.

#### Q34: What steps did you take to generate a clean, release-ready APK?
> **Answer**: We configured ProGuard rules, enabled icon font tree-shaking (reducing icon asset size by 99%), ensured zero static analysis errors (`flutter analyze`), and compiled with `flutter build apk --release`.

#### Q35: How did you ensure `.gitignore` excludes temporary documentation while keeping asset mock data intact?
> **Answer**: We used root-scoped ignore rules (e.g. `/mock-data.json`) to ignore root development files while ensuring `assets/data/mock-data.json` remains tracked for Flutter bundle packaging.

---

## 17. Senior Engineering Trade-offs & Production Roadmap

Demonstrating awareness of trade-offs and future scaling strategies shows senior architectural maturity:

### ⚖️ Architectural Trade-offs Made
1. **In-Memory Mock Store vs Embedded SQLite/Drift**:
   - *Current Decision*: In-memory store initialized from JSON asset was chosen to satisfy the zero-backend assignment requirement.
   - *Production Evolution*: Implement `Drift` (type-safe SQLite) for local relational caching with migration support and ACID compliance.
2. **Pessimistic vs Optimistic Mutations**:
   - *Current Decision*: Mutations await data layer confirmation before refreshing state to ensure data consistency.
   - *Production Evolution*: Implement an optimistic update queue with automatic rollback on network failure.
3. **HTTP Polling vs WebSockets for Notifications**:
   - *Current Decision*: Notifications refresh on pull-to-refresh and route entry.
   - *Production Evolution*: Integrate WebSockets or Server-Sent Events (SSE) combined with Firebase Cloud Messaging (FCM) for real-time push alerts.

---

## 18. Quick Reference Cheat Sheet

```
🔑 Test Credentials (All accounts use Password: Password123!):
┌────────────────────┬──────────────┬────────────────────────────────────────┬─────────────────────┐
│ Name               │ Role         │ Email                                  │ Organization        │
├────────────────────┼──────────────┼────────────────────────────────────────┼─────────────────────┤
│ Ava Thompson       │ org_admin    │ ava.admin@nimbusdigital.test           │ Nimbus Digital      │
│ Marcus Lee         │ member       │ marcus.member@nimbusdigital.test       │ Nimbus Digital      │
│ Priya Nair         │ member       │ priya.member@nimbusdigital.test        │ Nimbus Digital      │
│ Daniel Osei        │ org_admin    │ daniel.admin@harborlightstudios.test   │ Harborlight Studios │
│ Elena Vargas       │ member       │ elena.member@harborlightstudios.test   │ Harborlight Studios │
└────────────────────┴──────────────┴────────────────────────────────────────┴─────────────────────┘

🚀 Essential CLI Commands:
• flutter test                                          # Run full test suite (396+ tests)
• flutter test test/integration/app_integration_test.dart # Run E2E integration test suite
• flutter analyze                                       # Run static analyzer (0 issues)
• flutter build apk --release                           # Generate production release APK

🌐 Repository & Asset Links:
• GitHub Repository : https://github.com/rishav-gautam/taskflow
• Release APK       : https://github.com/rishav-gautam/taskflow/releases/download/v1.0.0/app-release.apk
• Release Page      : https://github.com/rishav-gautam/taskflow/releases/tag/v1.0.0
```
