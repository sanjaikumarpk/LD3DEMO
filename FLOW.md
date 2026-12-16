# RouteRide v1.0.0 - FLOW.md

## 1. Project Overview

**Project name:** RouteRide Online Bus Reservation & Service Reliability  
**Version:** v1.0.0  
**Purpose:** Demonstrate a responsive, browser-based bus reservation experience and the repeatable release, infrastructure, CI/CD, and observability practices needed to operate it.  
**Business problem:** Users need a clear way to find fictional bus services, select seats, enter passenger details, confirm a booking, review it, and cancel it. The project provides that workflow without a backend or real commercial ticket system.

**Main features:**
- Search by origin, destination, and future journey date.
- Dynamic bus directory sourced from JSON.
- Interactive seat maps and fare totals.
- Accessible passenger validation.
- Unique booking references and confirmations.
- My Bookings with confirmed cancellation and seat restoration.
- Browser localStorage persistence.
- Responsive mobile, tablet, and desktop layouts.
- Terraform, GitHub Actions, monitoring, load-testing, and documentation assets.

**Objectives:**
1. Build a maintainable HTML/CSS/Vanilla JavaScript baseline.
2. Keep schedule and seat layout data declarative in JSON.
3. Preserve bookings only in the current browser and device.
4. Make validation, status, and recovery behavior explicit.
5. Prepare reviewable infrastructure and deployment artifacts without executing infrastructure changes.

**Scope and limitations:**
- v1.0.0 contains only baseline booking functionality. CR-001, enhanced filters, service fees, incident simulations, hotfixes, and future versions are excluded.
- There is no backend, database, external booking API, or payment integration.
- localStorage inventory is isolated to a browser profile and is not a shared seat reservation system.
- The `Demo - Local Storage` status is not infrastructure health.
- AWS provisioning and GitHub deployments require explicit approval and credentials.

## 2. Complete Architecture

```mermaid
flowchart LR
  User[Browser User] --> HTML[HTML Interface]
  HTML --> JS[Vanilla JavaScript]
  JS --> JSON[data/buses.json]
  JS --> LS[(Browser localStorage)]
  JS --> Telemetry[Browser Telemetry]
  Telemetry --> Alloy[Grafana Alloy / Collector]
  Alloy --> Loki[Loki]
  Alloy --> Tempo[Tempo]

  Nginx[Nginx on EC2] --> HTML
  Prometheus[Prometheus] --> Node[Node Exporter]
  Prometheus --> Blackbox[Blackbox Exporter]
  Prometheus --> Nginx
  Grafana[Grafana] --> Prometheus
  Grafana --> Loki
  Grafana --> Tempo

  Terraform[Terraform] --> EC2[EC2]
  Terraform --> SG[Security Group]
  Terraform --> S3A[Private release-artifacts S3]
  Terraform --> S3B[Private recovery S3]
  Terraform --> S3C[Private evidence S3]
  Actions[GitHub Actions] --> S3A
  Actions --> EC2
  k6[k6] --> Nginx
```

- **HTML/CSS/JavaScript:** Static presentation and all browser-side application behavior.
- **JSON bus schedule:** Source of truth for routes, times, fares, seat layouts, and initial availability.
- **localStorage:** Persists validated bookings and the browser-local booked-seat state.
- **Playwright:** Executes functional, persistence, cancellation, responsive, and accessibility-oriented browser tests.
- **GitHub Actions:** Runs PR validation and the manual/configured main deployment workflow; it does not perform automatic Git operations.
- **AWS EC2:** Hosts one small Linux instance with Nginx.
- **Nginx:** Serves static files and Nginx access/error logs.
- **Three private S3 buckets:** Versioned release archives, verified recovery copies, and deployment evidence.
- **Terraform:** Uses `infrastructure/bootstrap/` for the exactly three private S3 buckets and `infrastructure/infra/` for EC2 and networking; neither root creates IAM or OIDC resources.
- **Prometheus:** Stores infrastructure and HTTP probe metrics.
- **Node Exporter:** Publishes EC2 CPU, memory, disk, and network metrics.
- **Blackbox Exporter:** Performs HTTP availability and latency probes.
- **Grafana Alloy:** Collects Nginx/browser or host logs and forwards them to Loki.
- **Loki:** Stores centralized log streams.
- **Tempo:** Stores configured browser trace data.
- **Grafana:** Connects to Prometheus, Loki, and Tempo for dashboards and alerts.
- **k6:** Runs an explicitly approved bounded load test against the deployed frontend URL.

## 3. Complete Folder Structure

```text
RouteRide/
├── index.html
├── FLOW.md
├── README.md
├── package.json
├── playwright.config.js
├── css/
│   └── styles.css
├── data/
│   └── buses.json
├── js/
│   ├── app.js
│   ├── booking.js
│   └── telemetry.js
├── tests/
│   └── smoke.spec.js
├── infra/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── user_data.sh
├── .github/
│   └── workflows/
│       ├── pr-check.yml
│       └── deploy.yml
├── monitoring/
│   ├── prometheus.yml
│   ├── alerts.yml
│   ├── grafana-dashboard.json
│   └── k6-loadtest.js
└── docs/
    └── INCIDENT_REPORT_TEMPLATE.md
```

## 4. Project Creation Sequence

1. Review requirements and existing files.
2. Inspect `projece.md` and copy/inspect `data/buses.json`.
3. Identify missing dependencies and validate the six supplied services.
4. Create this FLOW.md and keep it synchronized.
5. Create the project folders.
6. Implement HTML semantics and navigation.
7. Implement responsive CSS.
8. Load and validate JSON.
9. Implement search and dynamic bus cards.
10. Implement seat selection.
11. Implement passenger details and accessible validation.
12. Implement confirmation and reference generation.
13. Implement My Bookings.
14. Implement cancellation and seat restoration.
15. Implement localStorage persistence and corruption recovery.
16. Implement frontend telemetry without affecting booking behavior.
17. Configure Playwright and automated FR checks.
18. Run syntax, JSON, browser, responsive, and console checks.
19. Prepare separate Terraform roots for S3 bootstrap and EC2/network infrastructure.
20. Prepare Nginx and EC2 deployment configuration.
21. Configure exactly three private S3 bucket definitions in `infrastructure/bootstrap/`.
22. Create GitHub Actions PR and deployment workflows.
23. Configure Prometheus and exporters.
24. Configure Grafana, Loki, Tempo, and Alloy.
25. Configure bounded k6 load testing.
26. Complete README and incident documentation.
27. Run final local validation and prepare a defence, without provisioning or deploying.

## 5. File-by-File Implementation Guide

- **index.html:** Semantic application shell, navigation, search, bus directory, seat/booking views, and live-region containers. Depends on CSS and JavaScript. Produces the user-visible page. Test with HTTP 200, keyboard navigation, and Playwright at three viewport sizes.
- **css/styles.css:** Responsive visual system, layout, seat states, form errors, and overflow prevention. Depends on HTML selectors. Test at 375x667, 768x1024, and 1440x900.
- **data/buses.json:** Supplies cities and six baseline bus services. Produced unchanged from the supplied workspace file. Test JSON syntax and service fields.
- **js/app.js:** Initializes the app, fetches JSON, navigates views, validates search, renders bus cards, and coordinates booking. Depends on booking.js and telemetry.js. Test loads, searches, no-results, and navigation.
- **js/booking.js:** Owns seat state, passenger validation, booking creation, references, localStorage, confirmations, My Bookings, and cancellation. Depends on the selected bus data and localStorage. Test each booking/cancellation/persistence rule.
- **js/telemetry.js:** Adds non-blocking browser performance, event, error, and trace instrumentation. Depends on a reachable optional collector. Failures must be swallowed.
- **tests/smoke.spec.js:** Playwright checks for loads, FR-01 through FR-10, persistence, validation, cancellation, overflow, and console errors.
- **playwright.config.js:** Defines server startup and browser test settings. Test by running Playwright locally.
- **package.json:** Defines Playwright and local validation scripts/dependencies. Test `npm install` and scripts.
- **infrastructure/bootstrap/versions.tf, variables.tf, s3.tf, outputs.tf:** Define the AWS provider and exactly three private S3 buckets, with versioning, encryption, and public-access blocks. Test `terraform fmt`, `validate`, and `plan`; do not apply without approval.
- **infrastructure/infra/versions.tf, variables.tf, network.tf:** Define the AWS provider, networking, security group, and EC2 host. Test `terraform fmt`, `validate`, and `plan`; do not apply without approval.
- **infrastructure/infra/outputs.tf:** Outputs instance address, Nginx URL, and network identifiers.
- **infrastructure/infra/user_data.sh:** Installs Nginx and unzip and serves the static site from `/var/www/routeride`.
- **.github/workflows/pr-check.yml:** Pull request validation and Playwright tests. Test workflow syntax and PR execution only.
- **.github/workflows/deploy.yml:** Configured main-branch release, ZIP, S3, EC2, smoke, recovery, and evidence flow.
- **monitoring/prometheus.yml:** Scrape configuration for Node Exporter and Blackbox.
- **monitoring/alerts.yml:** Endpoint, 5xx, CPU, memory, and disk alert rules.
- **monitoring/grafana-dashboard.json:** Provisionable baseline dashboard structure.
- **monitoring/k6-loadtest.js:** Approved bounded frontend workload.
- **docs/INCIDENT_REPORT_TEMPLATE.md:** v1.0.0-ready incident evidence structure for future use; not an incident implementation.
- **README.md:** Human setup, run, validation, deployment prerequisites, limitations, and manual Git instructions.

## 6. Application Execution Flow

Home -> search form -> bus cards -> seat view -> passenger form -> validation -> confirmation -> My Bookings -> optional cancellation.

1. `app.js` loads and validates JSON, initializes localStorage, and renders Home.
2. Search validates future date and distinct cities, then filters exact origin/destination plus the journey date.
3. A bus card creates a selected bus context and opens seat selection.
4. `booking.js` calculates active booked seats from validated records and displays available, selected, and booked states.
5. The passenger form validates name, age, gender, and mobile; email is optional.
6. Confirmation creates a unique `RR-` reference, validates seats again, and writes a booking to `routeride_bookings_v1`.
7. `routeride_seat_state_v1` stores booked seat IDs by bus and date for the browser.
8. Confirmation data comes from the saved record, not directly from mutable form elements.
9. My Bookings reads and validates saved records and supports view/cancel actions.
10. Confirmed cancellation marks the record `Cancelled` and removes only that record's seats from active seat state.

## 7. Seat Availability and Booking Logic

- The seat map is generated from `seatLayout.rows`, `seatLayout.columns`, and `seatLayout.seats`.
- Initial availability starts from each bus's `initialAvailableSeats` and is filtered by active local bookings for the bus and date.
- Selected seats are stored as an in-memory array and rendered as selected.
- Booked seats are disabled and cannot enter or remain in selection.
- Confirmed cancellation restores only seats from active seats belonging to that booking.
- Cancelled records remain in the history with `status: "Cancelled"`.
- Stored bookings and seat state are reloaded after refresh.

## 8. CI/CD Workflow

The PR workflow installs dependencies, validates JavaScript and JSON, runs Playwright, and publishes test evidence. A pull request fails on validation or test failure.

The main/configured deployment workflow:
1. Checks out project sources as a normal GitHub activity.
2. Validates JavaScript, JSON, and Playwright tests.
3. Packages the required static files as a versioned ZIP.
4. Uploads it to the private release-artifacts bucket.
5. Uses approved SSH/SCP credentials to deploy to EC2.
6. Configures/updates Nginx and verifies the live HTTP response.
7. Copies the verified artifact only to recovery after smoke success.
8. Uploads sanitized logs and evidence to evidence.
9. Reports success or the precise failed stage.

No Git command is executed by the implementation agent. Git operations are manual. A failed transfer, smoke test, or verification must not be represented as a successful deployment or recovery promotion.

## 9. AWS Infrastructure Workflow

Terraform uses two roots under `infrastructure/`; see `infrastructure/README.md` for the commands. `infrastructure/bootstrap/` provisions exactly three private S3 buckets named `routeride-releases-${bucket_prefix}`, `routeride-recovery-${bucket_prefix}`, and `routeride-evidence-${bucket_prefix}`. `infrastructure/infra/` provisions the VPC, subnet, internet gateway, route table, security group, and EC2 host only. Keep the two states separate, protect state and credentials, and reconcile prior state backups with the live AWS inventory before planning or applying. Review plans and obtain approval before any apply or destroy. Neither root creates IAM or OIDC resources.

## 10. Monitoring and Observability

- **Infrastructure:** Node Exporter feeds CPU, memory, disk, and network metrics to Prometheus.
- **HTTP:** Blackbox probes the deployment. A probe result is not the same as a successful booking transaction.
- **Nginx:** Alloy ships access/error logs to Loki.
- **Browser telemetry:** The optional collector endpoint is environment-configurable. It reports page load timing and booking events. Telemetry failure never breaks booking.
- **Tempo:** Browser traces are exported only when a reachable collector and trace configuration exist.
- **Grafana:** Shows availability, status distribution, latency, infrastructure, logs, and configured traces.
- **Alerts:** HTTP failure, 5xx/high error rate, CPU, memory, disk, and service unavailability.
- **k6:** Runs only against an approved EC2 URL and must not claim results unless executed.

The frontend status label must always be `Demo - Local Storage` for v1.0.0. It describes the demo mode, not real health.

## 11A. Functional Requirement Traceability

| Requirement ID | Implementation file(s) | User-visible behaviour | Automated test or manual procedure | Verification status |
|---|---|---|---|---|
| FR-01 | index.html, js/app.js | RouteRide intro, Home/Search/My Bookings/About navigation, version/status | `fr01-home-navigation` + manual navigation check | Implemented and passed local Playwright |
| FR-02 | data/buses.json, js/app.js | Six JSON-loaded services across multiple routes with required fields | `fr02-bus-directory` | Implemented and passed local Playwright |
| FR-03 | js/app.js | Exact route/date search, past/identical-city rejection, no-results state | `fr03-search-validation` | Implemented and passed local Playwright |
| FR-04 | js/booking.js, js/app.js | Bus/seat selection, passenger fields, exact base-fare total | `fr04-seat-fare-booking` | Implemented and passed local Playwright |
| FR-05 | js/app.js, js/booking.js, index.html | Accessible missing-field, route, date, and unavailable-seat errors | `fr05-accessible-validation` | Implemented and passed local Playwright |
| FR-06 | js/booking.js | Unique reference and complete confirmation | `fr06-confirmation` | Implemented and passed local Playwright |
| FR-07 | js/booking.js | Confirmed cancellation and correct seat release | `fr07-cancellation` | Implemented and passed local Playwright |
| FR-08 | js/booking.js | Refresh persistence and malformed-storage recovery | `fr08-storage-persistence` | Implemented and passed local Playwright |
| FR-09 | index.html, js/app.js, css/styles.css | v1.0.0 and Demo - Local Storage status | `fr09-version-status` | Implemented and passed local Playwright |
| FR-10 | css/styles.css, tests/smoke.spec.js | Core screens fit at 375x667, 768x1024, and 1440x900 | `fr10-responsive-views` + Playwright overflow checks | Implemented and passed local Playwright; no horizontal overflow detected in tested screens |

## 11B. Responsive Verification

Test viewports:
- Mobile: 375x667.
- Tablet: 768x1024.
- Desktop: 1440x900.

For each viewport verify navigation, search form, bus cards, seat map, passenger form, confirmation, and My Bookings. Playwright checks `document.documentElement.scrollWidth <= innerWidth`. The local Playwright pass included the configured 375x667, 768x1024, and 1440x900 projects and detected no horizontal overflow in the tested Home, Bus Search, and My Bookings views.

## 11. Testing Strategy

- **HTML/CSS:** Semantic structure, labels, color-independent states, overflow checks, and three viewport tests.
- **JavaScript:** `node --check` for each source file.
- **JSON:** `JSON.parse` validation and required service/seat field checks.
- **Playwright:** Load, search, seats, passenger validation, booking, persistence, cancellation, console errors, and FR-01 through FR-10.
- **Deployment:** HTTP 200 smoke test and asset checks.
- **Monitoring:** Verify Prometheus targets, Blackbox probes, Nginx logs, Loki ingestion, optional Tempo traces, Grafana panels, and alerts. No result is claimed until observed.
- **Local Nginx:** Optional local static smoke test where applicable.

## 12. Troubleshooting Guide

| Issue | Possible cause | Practical solution |
|---|---|---|
| Page is blank or bus cards absent | JSON fetch blocked, path wrong, or page opened with `file://` | Serve over HTTP, verify `data/buses.json` returns HTTP 200, inspect Network and console; do not open the app directly with `file://` |
| Past-date error | Browser date differs or date string is invalid | Use ISO `YYYY-MM-DD` and compare local dates |
| Identical-city error | Origin and destination values match | Require different selected cities |
| Seat cannot be selected | Seat is booked or not in initial availability | Check active booking/seat state and clear only test browser data |
| Booking lost after refresh | Browser storage changed or key corrupted | Verify the same browser/profile and valid key structure |
| Corrupt localStorage | JSON parse failure or invalid record shape | Remove/replace only invalid stored data and show a recovery message |
| No Playwright browsers | Browser package missing | Run `npx playwright install chromium` |
| Terraform apply denied | Sandbox/credentials/network restrictions | Capture plan/error and obtain trainer approval; do not change IAM |
| Telemetry absent | Collector endpoint unreachable | Document configuration blocker and keep booking independent of telemetry |
| Nginx deployment fails | SSH/SCP permissions or Nginx path mismatch | Preserve logs, verify approved secrets and server path, do not promote recovery |
| Horizontal overflow | Fixed widths or unwrapped controls | Inspect offending element and apply responsive constraints |

## 13. Project Completion Checklist

- [x] Complete v1.0.0 frontend implemented
- [x] Search and bus directory verified locally
- [x] Seat and passenger flow verified locally
- [x] Confirmation, persistence, and cancellation verified locally
- [x] Three responsive viewports verified locally
- [x] Playwright tests created and pass locally (16 passed)
- [x] Terraform files prepared and formatting/validation passed
- [x] Exactly three private S3 buckets configured
- [x] GitHub Actions workflows prepared
- [x] Monitoring configurations prepared
- [x] README and incident template complete
- [ ] No AWS resources provisioned
- [ ] No Git commands executed
- [ ] No CR-001 or future-version features included

## 14. Version Control Instructions

Version control is managed manually by the project owner. This implementation agent must not initialize Git, inspect or execute Git commands, create commits or branches, push, pull, merge, stage, reset, tag, or trigger GitHub Actions. GitHub workflows may exist as project files, but they run only through manual/user-controlled GitHub activity.

## Local Storage Keys

- `routeride_bookings_v1`
- `routeride_seat_state_v1`
- `routeride_release_version`

The release key stores `1.0.0`; the UI displays `v1.0.0`.

## FLOW.md Maintenance Rule

Update this document whenever implementation changes architecture, responsibilities, execution steps, configuration, testing, or deployment. Never describe an unimplemented feature as complete.
