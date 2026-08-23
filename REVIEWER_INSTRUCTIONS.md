# Reviewer Instructions — TaskFlow

This document contains step-by-step instructions for verifying all features, multi-tenant boundaries, error scenarios, offline behavior, and token refresh mechanisms in **TaskFlow**.

---

## 1. Test Credentials

All accounts use the standard password: `Password123!`

### Organization A: Nimbus Digital (`org_a1b2c3`)
| Name | Role | Email | Password |
| :--- | :--- | :--- | :--- |
| **Ava Thompson** | `org_admin` | `ava.admin@nimbusdigital.test` | `Password123!` |
| **Marcus Lee** | `member` | `marcus.member@nimbusdigital.test` | `Password123!` |
| **Priya Nair** | `member` | `priya.member@nimbusdigital.test` | `Password123!` |

### Organization B: Harborlight Studios (`org_d4e5f6`)
| Name | Role | Email | Password |
| :--- | :--- | :--- | :--- |
| **Daniel Osei** | `org_admin` | `daniel.admin@harborlightstudios.test` | `Password123!` |
| **Elena Vargas** | `member` | `elena.member@harborlightstudios.test` | `Password123!` |

---

## 2. Multi-Tenant & Role Authorization Verification

1. **Sign In as Admin (`ava.admin@nimbusdigital.test`):**
   - Verify that only Nimbus Digital projects (e.g., *Website Relaunch*, *Mobile App Design*) are displayed.
   - Verify that delete and create actions are enabled.
   - Open a task (e.g., *Design Tokens*) and verify that only Nimbus Digital members (Ava, Marcus, Priya) appear in the assignment dropdown.

2. **Sign In as Member (`marcus.member@nimbusdigital.test`):**
   - Verify that projects can be viewed and task status/priority can be updated.
   - Verify that attempting to delete a project is blocked or hidden according to role permissions.

3. **Cross-Tenant Isolation:**
   - Sign in as `daniel.admin@harborlightstudios.test` and confirm zero visibility into Nimbus Digital projects or members.

---

## 3. Simulated Error Scenarios

Open the **Debug Drawer** (accessible from the top bar icon or right edge drawer):

```text
Debug Drawer → Scenario Selection
```

### Supported Scenarios:
- **404 Not Found:** Select `404 Not Found` in the Debug Drawer. Reloading or navigating displays the error banner with a "Resource not found" message.
- **Timeout:** Select `Timeout`. Operations exceed the latency threshold and trigger the `AppTimeoutException` error view with a **Try Again** button.
- **Validation Error:** Select `Validation Error`. Submitting forms displays field-level error prompts.
- **500 Server Error:** Select `500 Server Error`. Displays the generic server outage error card.
- **Reset:** Select `Normal` to restore standard 500ms latency behavior.

---

## 4. Offline Mode & Cache Fallback

```text
Debug Drawer → Connectivity Toggle → Set to "Offline"
```

1. Switch connectivity to **Offline**.
2. Notice the yellow `OfflineBanner` displaying:
   > *"You are offline. Showing cached data where available."*
3. Navigate between projects and task lists. Cached records loaded from Hive are served seamlessly.
4. Toggle connectivity back to **Online** to resume live mock data operations.

---

## 5. Token Expiry & Automatic Refresh

```text
Debug Drawer → "Expire Access Token"
```

1. Click **Expire Access Token** in the Debug Drawer.
2. Trigger any action (e.g., open project details or refresh task list).
3. Observe that `ensureValidToken()` automatically detects the expired token, rotates the refresh token, and succeeds without logging the user out.
4. Clicking **Expire Refresh Token** simulates full session expiration, redirecting the user to `/login`.

---

## 6. Theme & Responsive Viewports

- **Dark Mode:** Tap the sun/moon icon in the App Bar to switch between Light and Dark mode. Preferences persist across app launches.
- **Responsive Layout:**
  - **Mobile (<600px):** Single-column list layout with compact navigation.
  - **Tablet (600px–1024px):** 2-column grid layout with expanded metrics.
  - **Desktop (>1024px):** 3-column grid layout with persistent sidebar navigation.

---

## 7. Automated Test Execution

To run the complete automated test suite:

```bash
# Run all tests (Unit, Widget, Integration, Isolation)
flutter test

# Run static analysis
flutter analyze
```
