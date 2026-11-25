# Liah Academy SMS

Flutter mobile/web client + Supabase backend for **Liah Academy School Management System (LA-SMS)**.

## Where to Build UI Pages

- **Flutter Client:** Beginner-friendly feature-first layout under `lib/features/`, **Riverpod** state management + **go_router** navigation. Each feature uses `models/`, `services/`, `providers/`, `screens/`, and `widgets/`.
- **Theme:** Liah Academy brand palette (`AppColors.navy`, `AppColors.navyDeep`, `AppColors.gold`, `AppColors.onNavy`) defined in `lib/app/theme/`.
- **Supabase Backend:** PostgreSQL with strict Row-Level Security (default deny), `auth.users` → `public.profiles` trigger mapping, RBAC (`roles`, `permissions`, `profile_roles`), and Deno **Edge Functions** for all privileged mutations.

## Repository Layout

```text
liah_app/
├── README.md                          ← Project overview + quick start
├── .env.example                       ← Environment variables (public + Edge Function secrets)
├── pubspec.yaml                       ← Flutter dependencies & assets
├── docs/
│   ├── API_CONTRACTS.md               ← Contracts for Edge Functions
│   ├── DATA_MODEL.md                  ← Domain table map & conventions
│   ├── OPEN_POLICIES.md               ← Open decision register & privileged operations
│   └── RLS_MATRIX.md                  ← Row-Level Security policy matrix
├── supabase/
│   ├── config.toml                    ← Local Supabase config (project_id = "la-sms-dev", signup disabled)
│   ├── migrations/
│   │   ├── 20241013000000_initial_schema.sql
│   │   ├── 20241013000001_roles_permissions.sql
│   │   ├── 20241013000002_rls_policies.sql
│   │   ├── 20241013000003_edge_auth_helpers.sql
│   │   └── 20241013000004_auth_profile_and_academic_rls.sql
│   ├── functions/
│   │   ├── _shared/                   ← Auth, CORS, response, & Supabase client helpers
│   │   ├── admin-create-student/      ← Creates Auth user + profile + student + matricule
│   │   ├── get-semester-access/       ← Evaluates registration window & fee clearance
│   │   ├── register-course/           ← Enrolls student in a course offering
│   │   └── drop-course/               ← Drops a registered course offering
│   └── seed.sql                       ← Roles, permissions, fee categories & academic seed data
└── lib/
    ├── main.dart
    ├── app/                           ← AppTheme, AppColors, GoRouter, bootstrap
    ├── core/                          ← Env, EdgeFunctionClient, formatters, widgets
    └── features/
        ├── README.md                  ← What each feature folder is for
        ├── academics/
        ├── administration/
        ├── admissions/
        ├── announcements/
        ├── attendance/
        ├── auth/                      ← Sign-in, sessions, profiles, and roles
        ├── dashboard/                 ← Role-based workspace shell
        ├── documents/
        ├── fees/
        ├── registration/              ← Course registration and drop screen
        ├── reports/
        ├── results/
        ├── staff/
        └── students/                  ← Student directory and create-student screen
```
You do **not** need to understand every folder to add a page. For most UI work,
start in `lib/features/`.

```text
lib/
├── app/                 App startup, navigation, and shared colors/styles
├── core/                Shared widgets and helpers used by multiple features
└── features/            The actual parts of the school system
    ├── authentication/  Sign in and password reset
    ├── dashboard/       Main workspace after sign in
    ├── students/        Student list and create-student pages
    └── ...              Other school features
```

There are many feature folders because the app has many parts (academics,
attendance, finance, results, and more). Each feature keeps its own code
together. You usually only need to open the feature you are working on.

### The three folders inside a feature

Most features use the same three folders:

| Folder | What goes here | When you need it |
|--------|----------------|------------------|
| `presentation/` | Screens, widgets, and page state | Building or changing the UI |
| `domain/` | Feature rules and data definitions | Changing what the feature does |
| `data/` | Supabase and other data access | Connecting the feature to real data |

**To build a visual page, start in `presentation/`.** Existing examples:

- `lib/features/students/presentation/screens/student_list_screen.dart`
- `lib/features/students/presentation/screens/create_student_screen.dart`
- `lib/features/course_registration/presentation/screens/course_registration_screen.dart`

### Add a page in four steps

1. Choose the matching folder under `lib/features/`. For example, put a new
   student page in `lib/features/students/`.
2. Create the screen under that feature's `presentation/screens/` folder.
3. Build the layout with Flutter widgets. Use `lib/app/theme/` for app colors
   and `lib/core/widgets/` for reusable widgets.
4. If the page needs a URL or must be reachable from another page, add a route
   in `lib/app/router/app_router.dart`.

You do **not** need to change `data/`, `domain/`, or Supabase just to make a
static UI mockup. Add data integration later when the design is ready.

## Project Map

| Location | Purpose |
|----------|---------|
| `lib/` | Flutter app code |
| `lib/features/` | Screens and logic, grouped by school feature |
| `lib/app/router/` | Page navigation and routes |
| `lib/app/theme/` | Colors and app-wide styling |
| `lib/core/widgets/` | Widgets shared across features |
| `supabase/migrations/` | Database schema and security policy changes |
| `supabase/functions/` | Backend functions |
| `docs/` | Backend and data model documentation |
| `test/` | Automated tests |
| `pubspec.yaml` | Flutter packages and asset configuration |
| `.env` | Local app configuration; do not commit this file |

## Supabase Environments

| Environment | Project ID | Purpose |
|-------------|------------|---------|
| Local / Dev | `la-sms-dev` | Development & integration testing |
| Staging | `la-sms-staging` | Pre-release UAT & payment sandbox verification |
| Production | `la-sms-prod` | Live academic & financial records |

## Run the App

From the project folder in PowerShell:

```powershell
flutter pub get
flutter run -d web-server --web-port 8080
```

Open `http://localhost:8080` in a browser. If Flutter reports that `.env` is
missing, create it from `.env.example` and set the Supabase URL and publishable
key for your project. Avoid copying the template over an existing `.env`,
because that replaces its current settings.

To work on a UI mockup, Supabase does not need to be connected yet. You can
build the layout first and connect real data later.
