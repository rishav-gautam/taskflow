# Architecture & System Design — TaskFlow

This document outlines the software architecture, design patterns, data flows, security boundaries, and offline caching models implemented in **TaskFlow**.

---

## 1. System Overview & Layered Architecture

TaskFlow is engineered following **Clean Architecture** and **SOLID** design principles. The codebase is organized into four concentric layers with explicit unidirectional dependencies:

```text
┌──────────────────────────────────────────────────────────────┐
│                      Presentation Layer                      │
│   • Widgets (Screens, Cards, Modals, Skeleton Loaders)       │
│   • State Management (Riverpod StateNotifiers, Sealed States)│
│   • Navigation (GoRouter, Route Guards, Transition Pages)    │
└──────────────────────────────┬───────────────────────────────┘
                               │ (calls use cases)
┌──────────────────────────────▼───────────────────────────────┐
│                         Domain Layer                         │
│   • Entities (Project, Task, User, Org, TaskFilter, Enums)   │
│   • Repository Interfaces (Auth, Project, Task, User, Notif) │
│   • Use Cases (Single-responsibility business rules)         │
│   • Multi-Tenant Business Validations                        │
└──────────────────────────────▲───────────────────────────────┘
                               │ (implements interfaces)
┌──────────────────────────────┴───────────────────────────────┐
│                          Data Layer                          │
│   • Data Models (ProjectModel, TaskModel, DTOs, Serializers) │
│   • Repository Implementations                               │
│   • Mock Data Source & In-Memory Store                       │
│   • Hive Local Cache Data Source                             │
│   • Secure Storage (Token & Session Persistence)             │
└──────────────────────────────────────────────────────────────┘
```

---

## 2. Core Flows

### 56.01 — Data Flow
Requests originate in UI interactions, propagate through Riverpod notifiers and domain use cases, and resolve through repository implementations against the data layer:

```text
┌───────────┐
│    UI     │  (User clicks a button or loads a screen)
└─────┬─────┘
      │
┌─────▼─────┐
│ Riverpod  │  (StateNotifier initiates state transition: Loading)
└─────┬─────┘
      │
┌─────▼─────┐
│ Use Case  │  (Executes business logic, e.g., GetProjectsUseCase)
└─────┬─────┘
      │
┌─────▼───────────────┐
│ Repository Interface│  (Domain boundary abstraction)
└─────┬───────────────┘
      │
┌─────▼───────────────┐
│ Repository Impl     │  (ProjectRepositoryImpl calls ensureValidToken)
└─────┬───────────────┘
      │
┌─────▼───────────────┐
│  Mock Data Source   │  (Applies latency and scenario checks)
└─────┬───────────────┘
      │
┌─────▼───────────────┐
│   JSON / Memory     │  (Reads / mutates baseline dataset)
└─────────────────────┘
```

---

### 56.02 — Authentication Flow
User authentication verifies credentials, mints access/refresh JWT tokens, saves encrypted session metadata, and updates application state:

```text
┌───────────┐
│   Login   │  (User enters email & password on LoginScreen)
└─────┬─────┘
      │
┌─────▼───────────────┐
│ AuthRepository.login│  (Invokes mock authentication data source)
└─────┬───────────────┘
      │
┌─────▼───────────────┐
│  auth_mock Data     │  (Validates credentials against mock-data.json)
└─────┬───────────────┘
      │
┌─────▼───────────────┐
│   Secure Storage    │  (Stores access token, refresh token, & metadata)
└─────┬───────────────┘
      │
┌─────▼───────────────┐
│   Session Active    │  (AuthNotifier transitions to AuthState.authenticated)
└─────────────────────┘
```

---

### 56.03 — Refresh Token Rotation Flow
Every repository request proactively checks token validity before making network calls. If the token is near expiration or expired, the refresh token is rotated automatically:

```text
┌────────────────────────────────────────┐
│ Repository calls ensureValidToken()   │
└───────────────────┬────────────────────┘
                    │
┌───────────────────▼────────────────────┐
│      Is Access Token Expired?          │
└─────────┬────────────────────┬─────────┘
          │ (Yes)              │ (No)
┌─────────▼───────────┐        │
│  Is Refresh Valid?  │        │
└────┬─────────────┬──┘        │
     │ (Yes)       │ (No)      │
┌────▼────────┐ ┌──▼─────────┐ │
│ Rotate &    │ │ Evict &    │ │
│ Save Tokens │ │ Force Login│ │
└────┬────────┘ └──┬─────────┘ │
     │             │           │
     └─────────────┼───────────┘
                   │
┌──────────────────▼─────────────────────┐
│          Proceed with Request          │
└────────────────────────────────────────┘
```

---

### 56.04 — Offline & Caching Flow
The app uses a dual-path caching strategy backed by Hive. Read operations update local cache upon success and fall back to local storage when network errors occur:

```text
┌───────────────────────┐
│   Repository Query    │
└───────────┬───────────┘
            │
┌───────────▼───────────┐
│     Is Online?        │
└─────┬───────────┬─────┘
      │ (Online)  │ (Offline / Error)
┌─────▼──────┐ ┌──▼───────────────────┐
│ Fetch from │ │ Read LocalCache      │
│ DataSource │ │ (Hive Box Storage)   │
└─────┬──────┘ └──┬───────────────────┘
      │           │
┌─────▼──────┐    │
│ Update     │    │
│ Local Cache│    │
└─────┬──────┘    │
      │           │
┌─────▼───────────▼─────┐
│  Return Data to UI    │
│  (With Offline Banner)│
└───────────────────────┘
```

---

### 56.05 — Authorization & Multi-Tenancy Boundary Flow
Multi-tenancy and permissions are strictly enforced. Users can only access resources belonging to their organization, and destructive actions require `org_admin` permissions:

```text
┌────────────────────────────────────────────────────────┐
│ User Context: [UserId, OrgId, UserRole]               │
│ Requested Action: [Resource, TargetOrgId, ActionType]  │
└───────────────────────────┬────────────────────────────┘
                            │
┌───────────────────────────▼────────────────────────────┐
│         Does TargetOrgId == UserOrgId?                 │
└───────────────┬────────────────────────┬───────────────┘
                │ (Yes)                  │ (No)
┌───────────────▼──────────────┐ ┌───────▼───────────────┐
│ Is Action Admin-Restricted?  │ │ REJECT                │
└───────┬──────────────┬───────┘ │ (Throws AuthException)│
        │ (No)         │ (Yes)   └───────────────────────┘
┌───────▼──────┐ ┌─────▼───────┐
│ ALLOW        │ │ Is OrgAdmin?│
└──────────────┘ └──┬───────┬──┘
                    │(Yes)  │(No)
             ┌──────▼─┐   ┌─▼─────────┐
             │ ALLOW  │   │ REJECT    │
             └────────┘   └───────────┘
```

---

## 3. State Management Patterns

### Sealed State Hierarchies
All asynchronous UI states use typed sealed classes (or `freezed` models) to prevent inconsistent state rendering:
- `ProjectListState`: `Initial`, `Loading`, `Success(projects)`, `Refreshing(projects)`, `Empty`, `Error(message)`.
- `TaskState`: `Initial`, `Loading`, `Success(tasks, filter)`, `Error(message)`.
- `AuthState`: `initial`, `authenticated(user)`, `unauthenticated`, `loading`, `error(message)`.

### Test Hermeticity
- All Riverpod providers are registered as singletons in `lib/core/di/providers.dart`.
- Tests create independent `ProviderContainer(overrides: [...])` instances, ensuring zero shared state or test leakage.

---

## 4. Error Handling & Mappings

The application defines a unified `AppException` hierarchy in `lib/core/errors/app_exception.dart`:
- **`AuthException` (`AUTH_ERROR`)**: Invalid credentials or session token rejection.
- **`AuthorizationException` (`FORBIDDEN`)**: Cross-tenant or role-restricted operations.
- **`NotFoundException` (`NOT_FOUND`)**: Missing projects, tasks, or user records.
- **`ValidationException` (`VALIDATION_ERROR`)**: Form and entity constraint violations with field mappings.
- **`OfflineException` (`OFFLINE`)**: Network disconnected.
- **`AppTimeoutException` (`TIMEOUT`)**: Network operation timed out.
- **`ServerException` (`SERVER_ERROR`)**: Simulated 500 backend failure.

The `ErrorMapper` transforms arbitrary exceptions into localized, actionable user error messages with retry actions.
