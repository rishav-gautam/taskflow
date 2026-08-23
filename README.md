# TaskFlow — Multi-Tenant Project & Task Management System

TaskFlow is a production-grade Flutter application built with Clean Architecture, Riverpod state management, persistent multi-tenancy, offline-first caching, JWT token lifecycle management, and a comprehensive scenario simulation system.

---

## Table of Contents
1. [Project Overview](#project-overview)
2. [Architecture](#architecture)
3. [Folder Structure](#folder-structure)
4. [Riverpod State Management](#riverpod-state-management)
5. [Mock Data Layer & Scenarios](#mock-data-layer--scenarios)
6. [Authentication & Token Lifecycle](#authentication--token-lifecycle)
7. [Offline Behavior & Caching](#offline-behavior--caching)
8. [Simulated Errors & Debug Drawer](#simulated-errors--debug-drawer)
9. [Setup & Prerequisites](#setup--prerequisites)
10. [Run, Test, & Build Commands](#run-test--build-commands)
11. [Test Credentials](#test-credentials)
12. [Known Limitations & Technical Decisions](#known-limitations--technical-decisions)

---

## 1. Project Overview

TaskFlow enables organizations to manage collaborative projects, assign tasks to members within organization boundaries, track priority/status lifecycles, view real-time statistics, and stay updated with notifications.

### Key Capabilities
- **Multi-Tenant Isolation**: Rigorous tenant isolation at both domain use-case and repository levels.
- **Role-Based Access Control**: Granular permissions distinguishing `org_admin` from standard `member` roles.
- **Robust Authentication**: JWT access token expiration tracking, automatic refresh rotation, and persistent secure session storage.
- **Offline Caching**: Local Hive cache fallback for projects and tasks with visual stale indicators.
- **Adaptive UI**: Responsive layouts tailored for mobile, tablet, and desktop viewports.
- **Persistent Theme System**: Light and dark mode with persistent user preferences.
- **Scenario Simulation**: Interactive debug drawer allowing real-time injection of 401, 403, 404, 500, timeouts, and network outages.

---

## 2. Architecture

The application adheres strictly to **Clean Architecture** principles, enforcing directional dependencies from Presentation -> Domain <- Data.

```text
┌─────────────────────────────────────────────────────────┐
│                   Presentation Layer                    │
│   (Screens, Widgets, StateNotifiers, Riverpod Providers)│
└────────────────────────────┬────────────────────────────┘
                             │ calls
┌────────────────────────────▼────────────────────────────┐
│                      Domain Layer                       │
│    (Entities, Repository Interfaces, Use Cases)         │
└────────────────────────────▲────────────────────────────┘
                             │ implements
┌────────────────────────────┴────────────────────────────┐
│                       Data Layer                        │
│   (Models, Repository Implementations, Local Cache,     │
│    Secure Storage, Mock Data Source)                    │
└─────────────────────────────────────────────────────────┘
```

- **Domain Layer (`lib/domain/`)**: Pure Dart with zero Flutter dependencies. Houses business rules, entities (`Project`, `Task`, `User`, `Organization`), use cases, and repository interfaces.
- **Data Layer (`lib/data/`)**: Implements domain repositories, data mapping (`toJson` / `fromJson` / `toDomain`), Hive local caching, and JWT token rotation.
- **Presentation Layer (`lib/features/`, `lib/core/widgets/`)**: Flutter UI widgets, Riverpod `StateNotifier`s, go_router navigation, and responsive layouts.
- **Core Layer (`lib/core/`)**: Cross-cutting utilities including error definitions (`AppException`), error mapper, theme definitions, responsive layout helpers, and dependency injection providers.

---

## 3. Folder Structure

```text
lib/
├── app/
│   ├── router/                   # GoRouter configuration & route guards
│   ├── theme/                    # Color schemes, typography, ThemeModeNotifier
│   └── app.dart                  # TaskFlowApp root widget
├── core/
│   ├── auth/                     # AuthorizationService & permission guards
│   ├── di/                       # Riverpod provider definitions & dependency injection
│   ├── errors/                   # AppException hierarchy, error mapper, error handling
│   ├── offline/                  # OfflineService & connectivity monitoring
│   ├── utils/                    # Clock abstraction, date formatters, validators
│   └── widgets/                  # Reusable UI components (AppScaffold, TaskCard, Badges, Skeleton)
├── data/
│   ├── datasources/              # MockDataSource, SecureStorage, LocalCacheDataSource
│   ├── models/                   # ProjectModel, TaskModel, UserModel, OrgMemberModel
│   └── repositories/             # Auth, Project, Task, User, Notification implementations
├── debug/
│   ├── debug_drawer.dart         # Interactive developer scenario injection drawer
│   ├── mock_scenario.dart        # MockScenario enum definitions
│   └── mock_scenario_controller.dart # Scenario state singleton
├── domain/
│   ├── entities/                 # Project, Task, User, Org, TaskFilter, Enums
│   ├── repositories/             # Repository abstract interfaces
│   └── usecases/                 # Login, GetProjects, AssignTask, DeleteProject, etc.
└── features/
    ├── auth/                     # Login & Registration screens and state
    ├── dashboard/                # Analytics & summary statistics
    ├── notifications/            # Notification center & badge updates
    ├── profile/                  # User profile & organization switcher
    ├── project/                  # Project details & metrics
    ├── projects/                 # Project listing & creation
    ├── splash/                   # App bootloader & session verification
    └── tasks/                    # Task list, search, filter, creation, & editing
```

---

## 4. Riverpod State Management

StateFlow uses **Riverpod 2.x** with structured `StateNotifier` and immutable state models:
- **`StateNotifier` & `freezed`/sealed classes**: Provides deterministic state transitions (e.g. `Initial`, `Loading`, `Success`, `Error`).
- **Granular Providers**: Separation of repositories, use cases, and presentation notifiers into dedicated providers in `lib/core/di/providers.dart`.
- **Hermetic Test Overrides**: Every test overrides providers with isolated mocks or in-memory test doubles via `ProviderContainer(overrides: [...])`.

---

## 5. Mock Data Layer & Scenarios

- **Asset-Driven Dataset**: Seeded with realistic organization, member, project, and task data loaded from `mock-data.json`.
- **In-Memory Mutability**: `MockDataSourceImpl` maintains state in-memory during app execution, supporting full CRUD operations.
- **Latency & Error Injection**: Configurable artificial network delay (default 500ms) with support for instant execution in unit/integration tests (`enableDelay: false`).

---

## 6. Authentication & Token Lifecycle

- **JWT Expiry Simulation**: Access tokens expire in 15 minutes; refresh tokens in 7 days.
- **Proactive Token Refresh**: All repository calls invoke `ensureValidToken()` before executing requests. If an access token is expired or within a 60-second buffer, the refresh token is rotated seamlessly.
- **Session Persistence**: Encrypted session metadata (`userId`, `orgId`, `role`, `accessToken`, `refreshToken`) persisted via `SecureStorage`.
- **Protected Routing**: `GoRouter` redirect guard automatically redirects unauthenticated requests to `/login`.

---

## 7. Offline Behavior & Caching

- **Local Cache Storage**: Built on `LocalCacheDataSource` using Hive boxes (`projects_cache`, `tasks_cache`).
- **Cache Fallback on Disconnect**: When an `OfflineException` or network failure occurs, repository layers automatically serve cached records.
- **Stale Data Indicators**: An `OfflineBanner` alerts users when viewing cached offline data.

---

## 8. Simulated Errors & Debug Drawer

An interactive developer debug drawer is accessible throughout the application to simulate production failure modes:

| Scenario | Behavior |
| :--- | :--- |
| **Normal** | Standard operation with realistic 500ms network latency. |
| **Offline** | Immediate simulated network disconnect; triggers local cache fallback. |
| **Timeout** | Network requests exceed threshold and throw `AppTimeoutException`. |
| **401 Unauthorized** | Session token rejection; triggers token refresh or redirect to login. |
| **403 Forbidden** | Access denied; throws `AuthorizationException`. |
| **404 Not Found** | Missing resource error; throws `NotFoundException`. |
| **500 Server Error** | Backend outage; throws `ServerException`. |

---

## 9. Setup & Prerequisites

### Requirements
- **Flutter SDK**: `>= 3.24.0`
- **Dart SDK**: `>= 3.5.0`

### Installation
```bash
# Clone the repository
git clone <repo-url>
cd newPro

# Fetch dependencies
flutter pub get
```

---

## 10. Run, Test, & Build Commands

### Running Locally
```bash
# Run on connected device / simulator / Chrome
flutter run
```

### Static Analysis
```bash
# Analyze Dart code for syntax, style, and lint compliance
flutter analyze
```

### Running Tests
```bash
# Run all 396+ unit, widget, and integration tests
flutter test

# Run specific test suites
flutter test test/features/auth/unit/auth_unit_test.dart
flutter test test/features/projects/project_test_suite.dart
flutter test test/features/tasks/task_unit_test.dart
flutter test test/features/tasks/presentation/task_widget_test_suite.dart
flutter test test/features/offline/offline_error_test_suite.dart
flutter test test/integration/app_integration_test.dart
flutter test test/core/isolation/test_isolation_test.dart
```

---

## 11. Test Credentials

The bundled `mock-data.json` includes the following pre-configured test accounts (password for all accounts is `Password123!`):

| Organization | Name | Email | Role |
| :--- | :--- | :--- | :--- |
| **Nimbus Digital** | Ava Thompson | `ava.admin@nimbusdigital.test` | `org_admin` |
| **Nimbus Digital** | Marcus Lee | `marcus.member@nimbusdigital.test` | `member` |
| **Nimbus Digital** | Priya Nair | `priya.member@nimbusdigital.test` | `member` |
| **Harborlight Studios** | Daniel Osei | `daniel.admin@harborlightstudios.test` | `org_admin` |
| **Harborlight Studios** | Elena Vargas | `elena.member@harborlightstudios.test` | `member` |

---

## 12. Known Limitations & Technical Decisions

- **In-Memory Mock Persistence**: App restarts reset data modifications back to `mock-data.json` baseline unless cached locally in Hive.
- **Clock Abstraction**: Time operations utilize the `Clock` interface, allowing virtual clock manipulation and deterministic testing of token expiration.
- **Vanilla Design Tokens**: Avoided third-party CSS/Tailwind utilities in favor of typed Dart `AppTheme` design tokens for consistent theming.
