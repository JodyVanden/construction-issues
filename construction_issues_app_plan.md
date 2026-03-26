# Construction Quality Issues App — Project Plan

> A Rails-based replacement for Excel-driven snag/punch list management on construction sites.

---

## 1. Problem Statement

Teams currently track building quality issues in Excel. Key pain points:

- Photos must be inserted manually and only one per cell is allowed
- Filtering and sorting is clunky and error-prone
- Collaboration is fragile — anyone can accidentally overwrite data
- No audit trail or accountability for changes

---

## 2. Goals

- Replace Excel with a purpose-built web app
- Support **multiple photos per issue**
- Provide fast, reliable **filtering and search**
- Enforce **role-based access** so only the right people can edit
- Work well on **mobile** (site workers are on phones)
- Be extensible for reporting and notifications in later phases

---

## 3. Confirmed Decisions

| Decision | Choice | Notes |
|---|---|---|
| Multi-tenancy | ❌ Single company | No `Organisation` table |
| Auth | Rails built-in auth + OmniAuth (Google only) | No Devise |
| Authorisation | action_policy | No Pundit/CanCanCan |
| Roles | `owner / manager / contractor` | 3 roles only |
| Audit history | `Event` model on `Issue` only | Written explicitly, never via callbacks |
| Contractor history access | Undecided | Feature-flagged in `EventPolicy`, defaults to ❌ |
| Invitations | ❌ Skip for now | Seed members manually |
| Background jobs | solid_queue | No Sidekiq/Redis |
| CSS | Tailwind (mobile-first) | Base at 375px |
| Filtering | Query objects + custom scopes | No Ransack |
| Photo annotation | ❌ Removed from Phase 1 | Too complex for MVP — Phase 2 |
| QR codes | ❌ Removed from Phase 1 | Phase 2 |
| PDF export | ❌ Removed from Phase 1 | Phase 3 |
| Offline support | ❌ Removed from Phase 1 | Phase 3 |

---

## 4. Data Model

### Hierarchy

```
Member (auth + roles)
  └── Project
        └── Location
              └── Issue
                    ├── Photo (many)
                    ├── Comment (many)
                    └── Event (many) ← audit trail
```

### Key Entities

#### Member
| Field | Type | Notes |
|---|---|---|
| name | string, null: false | |
| email | string, null: false | Unique globally (single company) |
| password_digest | string | `has_secure_password` |
| provider | string, nullable | "google" — set by OmniAuth |
| uid | string, nullable | OmniAuth provider UID |
| role | DB enum, null: false | owner / manager / contractor |
| company | string, nullable | Subcontractor company name |
| projects_count | integer, default: 0 | Counter cache |
| sessions_count | integer, default: 0 | Counter cache |

> Unique index on `[provider, uid]`. Members can sign in via email/password or Google OAuth.

#### Session
| Field | Type | Notes |
|---|---|---|
| member_id | FK, null: false | |
| ip_address | string | |
| user_agent | string | |

> Standard Rails built-in auth session model.

#### Project
| Field | Type | Notes |
|---|---|---|
| name | string, null: false | e.g. "123 Collins St Tower" |
| address | string, nullable | |
| status | DB enum, null: false | active / completed / archived |
| created_by_id | FK → Member, null: false | |
| locations_count | integer, default: 0 | Counter cache |
| issues_count | integer, default: 0 | Counter cache |

#### Location
| Field | Type | Notes |
|---|---|---|
| project_id | FK, null: false | on_delete: :cascade |
| name | string, null: false | e.g. "Level 3 — Unit 3B" |
| code | string, null: false | Short code, e.g. "L3-3B" |
| issues_count | integer, default: 0 | Counter cache |

> QR code generation removed from Phase 1.

#### Issue
| Field | Type | Notes |
|---|---|---|
| project_id | FK, null: false | on_delete: :cascade |
| location_id | FK, null: false | on_delete: :restrict |
| reference | string, null: false | Auto-generated: ISS-001, ISS-002… unique per project |
| title | string, null: false | |
| description | text, nullable | |
| category | DB enum, null: false | structural / electrical / plumbing / finishing / waterproofing / other |
| severity | DB enum, null: false | critical / major / minor |
| status | DB enum, null: false | open / in_progress / resolved / closed |
| assigned_to_id | FK → Member, nullable | |
| reported_by_id | FK → Member, null: false | |
| reported_at | datetime, null: false | Defaults to created_at |
| due_date | date, nullable | |
| resolved_at | datetime, nullable | Set by `Issue::StatusUpdater` on resolution |
| photos_count | integer, default: 0 | Counter cache |
| comments_count | integer, default: 0 | Counter cache |
| events_count | integer, default: 0 | Counter cache |

> **days_open** is derived, not stored. Model method: `(Date.today - reported_at.to_date).to_i` for open issues; `(resolved_at.to_date - reported_at.to_date).to_i` for resolved/closed. Sortable in SQL via `CURRENT_DATE - reported_at::date`.

#### Photo
| Field | Type | Notes |
|---|---|---|
| issue_id | FK, null: false | on_delete: :cascade |
| file | Active Storage attachment | Original always preserved |
| caption | string, nullable | |
| taken_at | datetime, nullable | Extracted from EXIF if available |

> `annotated_file` removed — photo annotation is Phase 2.

#### Comment
| Field | Type | Notes |
|---|---|---|
| issue_id | FK, null: false | on_delete: :cascade |
| member_id | FK, null: false | on_delete: :restrict |
| body | text, null: false | |

#### Event ← audit trail
| Field | Type | Notes |
|---|---|---|
| issue_id | FK, null: false | on_delete: :cascade |
| member_id | FK, null: false | on_delete: :restrict |
| action | DB enum, null: false | created / status_changed / severity_changed / assigned / photo_added / comment_added |
| from_value | string, nullable | Previous value e.g. "open" |
| to_value | string, nullable | New value e.g. "resolved" |

> Events are **write-once, never updated or deleted**. Written explicitly by `Issue::StatusUpdater` or the relevant controller — never via ActiveRecord callbacks.

---

## 5. Roles & Permissions

| Role | Can Do |
|---|---|
| **owner** | Full access; manage members and projects |
| **manager** | Create/edit/delete issues; assign; manage locations |
| **contractor** | View assigned issues; update status; add photos/comments |

### Audit Trail Visibility
| Role | Can See Events |
|---|---|
| owner | ✅ Full history |
| manager | ✅ Full history |
| contractor | ⚠️ Undecided — feature-flagged in `EventPolicy`, defaults to ❌ |

Implemented via **action_policy** — one policy class per resource.

---

## 6. Tech Stack

| Layer | Choice | Notes |
|---|---|---|
| Framework | Rails (latest stable) | |
| Database | PostgreSQL | DB-level enums, constraints |
| Asset pipeline | Propshaft | agents.md standard |
| JS bundling | Vite Rails + bundlebun | Hot reload, modern JS |
| Auth | Rails built-in auth generator | No Devise |
| OAuth | omniauth + omniauth-google-oauth2 | Google only |
| Authorisation | action_policy | No Pundit/CanCanCan |
| File uploads | Active Storage + S3 | Multi-file, original preserved |
| Image processing | libvips | Thumbnails |
| Frontend | Hotwire (Turbo + Stimulus) | No SPA framework |
| UI components | ViewComponent | agents.md standard |
| CSS | Tailwind CSS | Mobile-first, 375px base |
| Background jobs | solid_queue | No Sidekiq/Redis |
| Filtering | Query objects + custom scopes | No Ransack |
| Pagination | Pagy | Lightweight |
| IDs | nanoid | Short, URL-safe |
| Slugs | friendly_id | SEO-friendly URLs |
| Configuration | anyway_config | No ENV[] or credentials directly |
| Testing | rspec-rails + factory_bot + faker + test_prof | No minitest |
| Linting | standard (StandardRB) | No Rubocop |
| Admin | Avo | If needed later |
| Error tracking | sentry-rails | Optional |

**Explicitly not used (agents.md):**
- ~~Devise~~ → Rails built-in auth
- ~~Pundit / CanCanCan~~ → action_policy
- ~~Sidekiq / Redis~~ → solid_queue
- ~~Ransack~~ → Query objects + custom scopes
- ~~Service objects (`app/services/`)~~ → Namespaced model classes
- ~~Concerns for business logic~~ → Inheritance or delegation
- ~~Result objects~~ → Return values or raise
- ~~ActiveAdmin~~ → Avo
- ~~Fabric.js / photo annotation~~ → Phase 2
- ~~rqrcode~~ → Phase 2
- ~~Grover / PDF~~ → Phase 3

---

## 7. Architecture

### Naming (domain language, per agents.md)
- `Member` not `User`
- `Event` not `AuditLog`
- `Issue` — already domain language
- `Project`, `Location`, `Photo`, `Comment` — all domain-appropriate

### Model Organization Order (per agents.md)
Every model follows this strict order:
1. Gems / DSL extensions (friendly_id, etc.)
2. Associations
3. Enums
4. Normalizes
5. Validations
6. Scopes
7. Callbacks (simple only — no workflows)
8. Delegates
9. Public instance methods
10. Private methods

### Namespaced Model Classes (no service objects)
| Class | Responsibility |
|---|---|
| `Issue::ReferenceGenerator` | Auto-generate ISS-001, ISS-002… per project |
| `Issue::StatusUpdater` | Change status + write `Event` explicitly |
| `Issue::FilterQuery` | Filter by status / severity / category / location / assignee |
| `Issue::OverdueQuery` | Issues open longer than N days |
| `Member::OmniauthHandler` | Find or create member from Google OAuth payload |
| `Project::SummaryQuery` | Stats: counts by status / category / location (Phase 3) |

### `Issue::StatusUpdater` Pattern
```ruby
# app/models/issue/status_updater.rb
class Issue::StatusUpdater
  private attr_reader :issue, :member

  def initialize(issue, member:)
    @issue = issue
    @member = member
  end

  def call(new_status)
    from = issue.status
    issue.update!(status: new_status)
    issue.update!(resolved_at: Time.current) if new_status.to_s.in?(%w[resolved closed])
    issue.events.create!(
      member: member,
      action: :status_changed,
      from_value: from,
      to_value: new_status
    )
  end
end
```

### Query Objects (ApplicationQuery base class)
```ruby
# app/models/application_query.rb
class ApplicationQuery
  class << self
    def call(...)
      new.call(...)
    end
  end

  private attr_reader :relation

  def initialize(relation = self.class.query_model.all)
    @relation = relation
  end
end

# app/models/issue/filter_query.rb
class Issue::FilterQuery < ApplicationQuery
  def call(filters = {})
    result = relation
    result = result.where(status: filters[:status])       if filters[:status].present?
    result = result.where(severity: filters[:severity])   if filters[:severity].present?
    result = result.where(category: filters[:category])   if filters[:category].present?
    result = result.where(location_id: filters[:location_id]) if filters[:location_id].present?
    result = result.where(assigned_to_id: filters[:assigned_to_id]) if filters[:assigned_to_id].present?
    result
  end
end
```

### Auth Flow
1. **Email/password** → Rails built-in auth (`has_secure_password`, `Session` model)
2. **Google OAuth** → OmniAuth callback → `Member::OmniauthHandler` → find or create by `[provider, uid]`
3. Both flows set `Current.member` in `Member::ApplicationController`

### Controllers (thin, namespaced)
- All actions target 5–10 lines
- Guard clauses over nested conditionals
- No business logic — delegate to namespaced classes
- Scoped under `Member::` namespace

### Jobs (solid_queue + ActiveJob::Continuable)
| Job | Steps |
|---|---|
| `Issue::NotificationJob` | Notify assignee on assignment or status change (Phase 2) |
| `Photo::ProcessingJob` | Generate thumbnails, extract EXIF |

### Configuration (anyway_config)
```
config/configs/
  app_config.rb        ← host, port
  auth_config.rb       ← Google client ID/secret
  storage_config.rb    ← S3 bucket, region
  smtp_config.rb       ← mail settings
```
Never use `ENV[]` or Rails credentials directly.

---

## 8. File Structure

```
app/
├── models/
│   ├── application_record.rb
│   ├── application_query.rb
│   ├── current.rb                        ← Current.member
│   ├── member.rb
│   ├── member/
│   │   └── omniauth_handler.rb
│   ├── session.rb
│   ├── project.rb
│   ├── project/
│   │   └── summary_query.rb              ← Phase 3
│   ├── location.rb
│   ├── issue.rb
│   ├── issue/
│   │   ├── reference_generator.rb
│   │   ├── status_updater.rb
│   │   ├── filter_query.rb
│   │   └── overdue_query.rb
│   ├── photo.rb
│   ├── photo/
│   │   └── processing_job.rb             ← EXIF extraction
│   ├── comment.rb
│   └── event.rb
├── controllers/
│   ├── application_controller.rb
│   ├── sessions_controller.rb
│   ├── omniauth_controller.rb
│   └── member/
│       ├── application_controller.rb     ← sets Current.member
│       ├── projects_controller.rb
│       ├── locations_controller.rb
│       ├── issues_controller.rb
│       ├── photos_controller.rb
│       ├── comments_controller.rb
│       └── events_controller.rb
├── jobs/
│   ├── application_job.rb
│   ├── photo/
│   │   └── processing_job.rb
│   └── issue/
│       └── notification_job.rb           ← Phase 2
├── policies/
│   ├── application_policy.rb
│   ├── project_policy.rb
│   ├── issue_policy.rb
│   ├── photo_policy.rb
│   ├── comment_policy.rb
│   └── event_policy.rb                   ← contractor flag here
├── components/
│   ├── issue_card_component.rb
│   ├── issue_card_component.html.erb
│   ├── event_item_component.rb
│   ├── event_item_component.html.erb
│   ├── photo_grid_component.rb
│   └── photo_grid_component.html.erb
├── views/
│   └── member/
│       ├── projects/
│       ├── locations/
│       ├── issues/
│       ├── photos/
│       ├── comments/
│       └── events/
└── frontend/
    ├── entrypoints/
    ├── controllers/
    │   └── photo_upload_controller.js
    └── styles/
        └── application.css               ← Tailwind entry point

config/
└── configs/
    ├── app_config.rb
    ├── auth_config.rb
    ├── storage_config.rb
    └── smtp_config.rb

spec/
├── models/
├── requests/
├── system/
├── factories/
│   ├── members.rb
│   ├── projects.rb
│   ├── locations.rb
│   ├── issues.rb
│   ├── photos.rb
│   ├── comments.rb
│   └── events.rb
└── support/
```

---

## 9. Feature Plan by Phase

### Phase 1 — Core (MVP)

- [ ] Rails app setup: Propshaft, Vite, Tailwind, PostgreSQL, RSpec
- [ ] Member auth — Rails built-in (email/password) + Google OAuth (`Member::OmniauthHandler`)
- [ ] Role-based access — action_policy (`owner / manager / contractor`)
- [ ] Project CRUD
- [ ] Location CRUD (under projects)
- [ ] Issue CRUD with auto-reference (`Issue::ReferenceGenerator`)
- [ ] Issue status workflow via `Issue::StatusUpdater` (writes `Event` on every change)
- [ ] Audit trail — `Event` model; owner + manager only; contractor feature-flagged in `EventPolicy`
- [ ] Multiple photo uploads per issue — Active Storage, libvips thumbnails, camera input
- [ ] `Photo::ProcessingJob` — thumbnails + EXIF extraction
- [ ] Comments on issues
- [ ] Filter issues — `Issue::FilterQuery`
- [ ] Pagination — Pagy
- [ ] Mobile-responsive Tailwind UI (375px base, `sm:` / `md:` / `lg:` breakpoints)
- [ ] Camera input: `accept="image/*" capture="environment"`

### Phase 2 — Collaboration & Annotation

- [ ] Photo annotation (Fabric.js Stimulus controller) — original always preserved, exports flat PNG
- [ ] `Photo::AnnotationExporter`
- [ ] Email notifications — `Issue::NotificationJob` (solid_queue)
- [ ] Member invitations via email
- [ ] QR codes per location — `Location::QrCodeGenerator`
- [ ] `Location::QrCodeJob`
- [ ] Bulk status update (Turbo + checkbox select)
- [ ] Decide contractor audit trail visibility (flip flag in `EventPolicy`)

### Phase 3 — Reporting & Integrations

- [ ] PDF export per issue and per project (Grover + `Project::ReportBuilder`)
- [ ] `Project::ReportExportJob`
- [ ] Dashboard — `Project::SummaryQuery`, Turbo frames
- [ ] CSV export
- [ ] Progress chart: issues opened vs closed over time
- [ ] Offline support + service worker

---

## 10. UX Considerations

### Mobile First
All layouts use Tailwind mobile-first breakpoints. Base at 375px. No desktop-first overrides.

### Camera Input
```html
<input type="file" accept="image/*" capture="environment">
```
Triggers device camera directly on mobile.

### Audit Trail UI
- Timeline rendered under each issue via `EventItemComponent`
- Each row: avatar + name + action + timestamp
- e.g. *"Sarah Jones changed status from Open → Resolved · 2 hours ago"*
- Visible to owner + manager only (until contractor access resolved)

### Issue Reference Numbers
Auto-incremented per project (`ISS-001`, `ISS-002`…) via `Issue::ReferenceGenerator`. Displayed prominently in `IssueCardComponent`.

---

## 11. Open Questions

1. **Contractor audit trail** — Can contractors see event history on their assigned issues?
2. **Photo storage budget** — Per-project cap or threshold warning?
3. **Notifications** — Email only, or also SMS / push? (Phase 2)
4. **Integrations** — Procore, Aconex, Xero? (Phase 3)
5. **White-labelling** — Per-client branding needed?

---

## 12. Build Order

1. **Rails setup** — Propshaft, Vite, Tailwind, PostgreSQL, RSpec, StandardRB
2. **Auth** — built-in auth generator, `Member` model, `Session` model, Google OAuth, `Member::OmniauthHandler`
3. **action_policy** — `ApplicationPolicy`, `ProjectPolicy`, `IssuePolicy`, `EventPolicy`
4. **Projects + Locations** — migrations, models, controllers, views
5. **Issues** — migrations, model, `Issue::ReferenceGenerator`, status enum
6. **Events** — `Issue::StatusUpdater`, `Event` model, `EventItemComponent`, timeline view
7. **Photos** — Active Storage, multi-upload, `Photo::ProcessingJob`, libvips thumbnails, camera input
8. **Comments** — model, controller, views
9. **Filters + Pagination** — `Issue::FilterQuery`, `Issue::OverdueQuery`, Pagy
10. **Mobile polish** — Tailwind responsive pass, loading states
11. **Specs + Factories** — models, requests, factories for all of the above

---

## 13. agents.md Compliance Checklist

Before generating any code file:

- [ ] Named after business domain (`Member` not `User`, `Event` not `AuditLog`)
- [ ] Model ordered: gems → associations → enums → normalizes → validations → scopes → callbacks → delegates → methods
- [ ] States use DB-level PostgreSQL enums, never string columns
- [ ] Controller actions under 10 lines, guard clauses over nested conditionals
- [ ] Complex logic in namespaced model classes (`Issue::StatusUpdater`, not `app/services/`)
- [ ] No service objects, no concerns for business logic
- [ ] Database normalised — one concern per table
- [ ] Foreign keys + `null: false` on all required columns in every migration
- [ ] Counter caches on all `has_many` associations
- [ ] Events written explicitly — never via AR callbacks
- [ ] Jobs use `ActiveJob::Continuable` with isolated steps; orchestrate, don't execute
- [ ] Configuration via `anyway_config` — never `ENV[]` or credentials directly
- [ ] Return values or raise — never result objects or hashes
- [ ] Tests in RSpec + FactoryBot + Faker + test_prof
- [ ] ViewComponent for all reusable UI
- [ ] No Ransack — query objects and scopes only
- [ ] No Devise — Rails built-in auth
- [ ] No Pundit — action_policy
- [ ] No Sidekiq — solid_queue
- [ ] Tailwind CSS, mobile-first

---

*Last updated: March 2026*