# Cash Client (desktop)

Desktop app for the credit union's office staff. One app serves both
administrators and agents, with a shared layout and role-specific content. It
sits alongside the collector mobile app
([cash_client](https://github.com/Benney-Walker/cash_client)) and talks to the
[bankingbackend](https://github.com/Benney-Walker/bankingbackend) API.

Requirements, decisions and progress live in the project doc "claude/Desktop App — Session Log"
(it replaced `CASH_CLIENT_DESKTOP.md` and the redesign docs on 24 December
2026). The backend is the authority on who can do what; anything this app hides or
disables is presentation only.

## Platforms

Windows and macOS. Linux is not a target, and its runner has been removed.
The first release is Windows only, packaged as an `.exe` installer with Inno Setup
(session log, "Windows release").

## Running

Requires Flutter (stable) with Windows or macOS desktop support enabled.

```sh
flutter pub get
flutter run -d windows   # or: -d macos
flutter test
```

**Build check.** Every push and pull request runs `flutter analyze` and
`flutter test` on GitHub (`.github/workflows/check.yml`), with Flutter
3.44.0, the version the app is built with. A change is ready to review when
the check is green. Tests load the bundled Inter font
(`test/flutter_test_config.dart`), so text is measured as in the app.

The build-time settings can also come from a file:
`flutter run -d windows --dart-define-from-file=dart_defines/local.json`.

**First-run setup (one app for many credit unions).** Each credit union has
its own backend. A release build carries the company (Bynex Labs) backend's
address and public key instead:
`--dart-define=COMPANY_BACKEND_URL=https://…` and
`--dart-define=CONFIG_PUBLIC_KEY=<publicKeyRawBase64>` (and `CONFIG_KEY_ID`
if not `bynex-config-1`). On first launch the computer asks for the credit
union's setup code, and the company backend answers with a signed config
holding the credit union's name and backend. The app checks the signature
with the shipped key at every start. Details: the session log ("First-run
setup") and the project doc "claude/Company Backend Session — Context"
(section 5).

**Developer builds** skip setup with `--dart-define=API_BASE_URL=…` (for a
local backend, `http://localhost:8080`) and
`--dart-define=CREDIT_UNION_NAME=…`. Setup itself runs on Windows only.

Settings > About shows the credit union and its server.

## Windows installer

The Windows installer is built with [Inno Setup](https://jrsoftware.org/isinfo.php) 6.5 or later, the same way as Eazy Manage. Two files in `installer/` do the work:
- `cash_client.iss` is the installer script.
- `build_installer.ps1` builds the app and the setup in one go.

```powershell
powershell -ExecutionPolicy Bypass -File installer\build_installer.ps1 -CompanyBackendUrl "https://company.example.com" -ConfigPublicKey "<publicKeyRawBase64>"
# options: -ConfigKeyId "..."   -MapTileUrl "..." -MapAttribution "..."   -AllowHttp
#          -OutputDir "D:\path\to\Setups"   -Iscc "<path>\ISCC.exe"   -SkipFlutterBuild
# developer build (skips setup): -ApiBaseUrl "http://..." -CreditUnionName "..." -AllowHttp
```

Ready-to-paste commands are in `commands.md`.

The script:
1. Reads the version from `pubspec.yaml`. `version: 1.0.0+1` becomes installer version `1.0.0`; Settings > About reads the same version from the installed app.
2. Runs `flutter build windows --release` with the company backend's address and public key (`-CompanyBackendUrl`, `-ConfigPublicKey`; optional `-ConfigKeyId` and map tiles). One installer serves every credit union: each computer gets its credit union at first-run setup. It refuses an `http://` address unless `-AllowHttp` is given, for test builds only, and a key that isn't the 32-byte raw Ed25519 key. `-ApiBaseUrl` (with `-CreditUnionName`) makes a developer build that skips setup instead.
3. Copies `msvcp140.dll`, `vcruntime140.dll` and `vcruntime140_1.dll` from `System32` next to `cash_client_desktop.exe`, so the app starts on PCs without the Visual C++ Redistributable. The build PC needs the x64 redistributable; Visual Studio installs it.
4. Compiles the setup to `build/installer/CashClientSetup-<version>.exe`, or to `-OutputDir`.

What the installer does:
- Installs to `Program Files\Cash Client` for all users. On a PC where the user isn't an administrator, it offers "Install for me only".
- Adds a Start menu shortcut and an optional desktop icon, with the app icon. Windows 10 or later, x64 only.
- **Upgrades in place:** run a newer setup over the old one. It closes the running app, replaces the program files and keeps the appearance settings. `AppId` in the script ties versions together; **never change it.**
- Makes `%ProgramData%\Bynex Labs\Cash Client` writable for every Windows user: this computer's app ID and signed config live there, so setup is once per computer.
- **Uninstall** removes the program files only. The appearance settings in `%APPDATA%` and this computer's setup stay (reinstalling and entering the same credit union's code gives a fresh config); sign-in tokens are memory-only.

To release a new version:
1. Bump `version:` in `pubspec.yaml`.
2. Run the script with the company backend's address and public key.
3. Test the setup on a clean PC before sending it out.

The setup isn't code-signed yet, so Windows SmartScreen shows "Windows protected your PC". Users click **More info > Run anyway**. Signing needs a code-signing certificate; see the `SignTool` lines in the script.

Inno Setup asks commercial users to buy a licence (since 6.5.0).

## Status

Built against the banking backend's `master` (`cc91298`: the `/api/v1`
paths, the create and change answers, and since PRs #34–#35 ID documents
reviewed by staff only) and the company backend's `master` (`1ac8c96`: the
approved device paths and error codes). The check (above) is green.

| Area | State |
|---|---|
| Look | ✅ Flat yellow, black and white (the redesign, all 19 screens); light, dark and follow-the-system; Inter bundled |
| Window | ✅ Opens maximised; minimum size 1280×720 |
| Windows installer | ✅ Inno Setup script and build script in `installer/`: version from `pubspec.yaml` (1.0.0), company backend address and public key in the build (one installer for every credit union), VC++ runtime bundled, `CashClientSetup-<version>.exe`; publisher Bynex Labs |
| First-run setup | ✅ Setup code, then which credit union this computer now belongs to (02 C); signed config (Ed25519) checked at every start; kept once per computer in `%ProgramData%`. Registers as "<computer name> (Windows)". Calls `/api/v1/device-registrations`, `/device-activations` and `/device-status-checks` and reads the company backend's error codes (its PR #1, not on its `master` yet). Developer builds skip it with `API_BASE_URL` |
| Suspension | ✅ Status check `SUSPENDED` or any `403 SERVICE_SUSPENDED`: staff signed out, suspended screen with Try again (03 A); setup kept. Checks at start, when the window comes back, after sleep and every 30 minutes (+0–5 min) |
| Sign-in and session | ✅ `POST /api/v1/auth/staff/login`; only Managers and Agents get in (both roles = Manager); tokens in memory only; refreshed with `/api/v1/auth/staff/refresh` (rotated refresh token kept); `/api/v1/auth/logout` on sign-out; a locked account (`ACCOUNT_LOCKED`) shows the backend's own message. "Forgot password?" opens the credit union's reset website, from the signed config's `passwordResetUrl` |
| Inactivity lock | ✅ After 20 idle minutes, the sign-in layout covers the app (04 B); unlocking signs in again with the same staff ID |
| Roles | ✅ The backend's `MANAGER` (was `ADMINISTRATOR`) is shown as Manager; Agents don't see Branches, and get Approvals with the ID documents tab only (since 24 December); a changed role signs the staff member out with an explanation |
| Dashboard | ✅ 06 C: deposits and withdrawals, the money table, "Waiting for you" and Loans now; today, this week or this month; Managers can narrow to one branch |
| Members | ✅ Members listed newest first with a search (name, phone or account number) beside the member (07 B); Managers pick a branch from a dropdown (default All branches), Agents see their own branch; Register member in steps with the ID document uploaded to `/api/v1/members/{id}/kyc-document`; the ID status from `/api/v1/members/{id}/kyc`, so a member saved without an ID gets Upload ID document; contact changes (Managers save, Agents request) |
| Transactions | ✅ Withdrawal, deposit, share purchase and transfer (09 A), one idempotency key per review, receipts |
| Approvals | ✅ ID documents and member updates one at a time (15 C), reviewed with `PATCH …/status`. Agents review their own branch's ID documents (banking backend PR #35); member updates stay with Managers |
| Collectors | ✅ A collector's day on the map with panels (11 B) |
| Daily submissions | ✅ Waiting, Approved and Not submitted (collectors' earlier days not handed in, 30 December), the day each submission covers, cash-count helper, approved with `PATCH /api/v1/collector-submissions/{id}/status` (10 B) |
| Loans | ✅ Applications and active loans (12 A); applying in steps (13 B); reviews with `PATCH …/status`. Products moved to Financial settings (28 December) |
| Reports | ✅ Report cards (14 C), the backend's PDFs to save or print, statements, audit log and trial balance for Managers |
| Staff | ✅ Cards by role with the person's panel (16 C), Add staff (17 C); edits, roles, `PATCH …/status`, unlock (`DELETE …/lock`), release phone (`DELETE /api/v1/collectors/{id}/device`) |
| Branches | ✅ Branch cards with an Add card (18 C), Managers only |
| Financial settings | ✅ Managers only, in the Office group: "Fees and limits" (withdrawal fee on or off, a fixed amount or a percentage; minimum balance; daily limit; share amount; minimum first deposit; months before a loan; one Save with the version last read) and "Loan products". Waits on the banking backend's `GET`/`PUT /api/v1/financial-settings` (requested 28 December); until then the tab says the server doesn't offer them yet |
| Settings | ✅ Account, Appearance (three theme tiles) and About (19 C) |
| Errors | ✅ The app branches on the backend's error `code` (`lib/api/error_codes.dart`), never on its wording; validation failures show the backend's field messages. Any 2xx answer is success (a create answers 201, a resend 200) |
| Names | ✅ Staff, branch and credit union names, saved in capitals, are shown in title case; member names as stored |

### Sidebar sections

Dashboard, Members, Transactions, Approvals, Collectors, Daily
submissions, Loans, Reports, Staff, Settings. The grouping and order are a first proposal.
Transactions (renamed from Withdrawals on 2026-11-24) holds the counter's
withdrawals, deposits, share purchases and transfers; collector
withdrawal requests were removed from the system on 2026-11-15. Settings,
Every section has its screen. Agents see every section except Branches, which
the backend keeps to Managers; in Approvals they get the ID documents tab only
(their own branch's members), as member updates stay with Managers.

## Design decisions

- **Palette (redesign, 2026-12-14):** flat yellow, black and white, the same
  as the mobile app's redesign (`lib/theme/app_colors.dart`). Brand surfaces
  (sign-in panel, sidebar) are yellow in light mode and black with a yellow
  line in dark mode. No gradients, glass or glows. The chosen screens are in
  the session log ("Look"); all seven stages of the build plan are built.
  Every text pairing meets WCAG AA (4.5:1); `test/theme/app_theme_test.dart`
  and `test/theme/app_brand_colors_test.dart` check it. Input outlines use
  #8A8A8A (3:1 for controls) rather than the design's #E0E0E0 border.
- **Rules carried over from mobile:** green only means success; statuses show
  an icon and a label, never colour alone; amounts are neutral, in GH₵ with 2
  decimals and fixed-width digits.
- **Names:** the redesign's tidy-up gave the flat pieces plain names:
  `MainButton`, `BrandSwitch`, `BrandSurface`, and `AppBrandColors` for the
  brand surfaces' colours (it replaced `AppGradients`).
- **Font:** Inter, bundled so Windows and macOS look the same. The files are
  static instances generated from the Google Fonts release of Inter (optical
  size 14). Licence: `assets/fonts/inter/OFL.txt` (SIL Open Font License 1.1).
- **Layout:** collapsible left sidebar, opening expanded (chosen 05 C):
  grouped sections, yellow with a white pill for the active item (black
  with a yellow edge and pill in dark mode), 248 px or 72 px wide.
- **Window:** opens maximised, and can't be made smaller than 1280×720.
  Restoring it on Windows gives 1280×720.
- **Backend address:** each computer gets its credit union's backend at
  first-run setup, from a config signed by the company backend; developer
  builds fix one with `--dart-define=API_BASE_URL=…`. Never editable in the
  app.
- **Sessions:** staff sign in each time the app opens; tokens live in
  memory only and are never written to disk. Staff who are neither Manager
  nor Agent are refused; someone with both is treated as a Manager. These
  checks only shape the app; the backend enforces permissions on every
  request.
- **Roles (2026-12-23):** the backend renamed `ADMINISTRATOR` to `MANAGER`;
  the app shows it as "Manager" everywhere (owner decision).
- **Names (2026-12-23/24):** staff, branch and credit union names come in
  capitals and are shown in title case; a word that already has small
  letters is left as typed. Display only: edit forms send back what was
  saved (owner decision).
- **Errors (2026-12-23):** the app reads the error body's `code` and
  branches on it; the English `message` is only shown (API Contract
  Changes, 2026-12-22). Setup does the same with the company backend's
  codes (2026-12-24, its Part D.5).
- **Success (2026-12-24):** any 2xx answer is success. The banking backend
  answers a create with 201 and the record (200 when a request with the
  same key is resent) and a change with 200 and the changed record
  ("Banking Backend — Create and Change Answers").
- **Idle lock:** after 20 minutes without mouse or keyboard activity (changed
  from 10 on 2026-11-13), the sign-in layout covers the app (chosen 04 B),
  showing the staff member's name, role, branch and staff ID, a password
  field, Unlock and "Not you? Sign out". The app stays mounted underneath,
  so nothing typed is lost.
- **Settings (chosen 19 C):** one column in the order Account, Password,
  Appearance, About (Password is left out for now), each part under a small
  capital heading. The theme is picked from three tiles with a picture of
  each. "Remember sidebar state" is on by default, following the usual
  desktop convention of reopening the layout as the user left it. About
  reads the version from the installed app (`package_info_plus`) and shows
  the build's backend address.
- **Sign-in screen (chosen 01 B):** the brand panel on the left (yellow,
  black in dark mode) with the "CC" mark and the credit union's name, the
  form on the right with labels above the fields, and the version small in
  the bottom-right corner.
- **Designing screens:** before any screen or interface is built, design
  options are presented to the owner to choose from.

## Project layout

```
lib/
  main.dart            app start-up
  members/             Members page, Register member steps, member API and models
  staff/               Staff page, Add staff steps, staff API and models
  approvals/           Approvals queues, ID picture viewer, review API
  dashboard/           Dashboard page and the figures it reads
  collectors/          Collectors page, map and timeline, location API
  loans/               Loans page, apply steps, products, loan API and arithmetic
  financial_settings/  Financial settings page: fees and limits, loan products tab
  reports/             Reports page, PDF save and print, audit log, trial balance
  branches/            branch list API, branch model and picker
  api/                 backend errors, the authenticated HTTP client, Apis bundle
  auth/                sign-in API, session, gate, sign-in screen
  common/              shared widgets (one per file), dates, UUIDs
  config/              build-time settings (--dart-define)
  shell/               sidebar, its remembered state, sections, page layout
  settings/            settings screen, light/dark choice, app info
  theme/               colours, status colours, ThemeData
assets/fonts/inter/    bundled font and licence
test/                  mirrors lib/
```

## Progress log

- **2026-11-12** Theme, Inter font, maximised window, sidebar shell with
  placeholder sections, Settings with the light/dark choice. Linux runner
  removed. Tests written but not yet run (see below).
- **2026-11-12** Minimum window size 1280×720 on Windows and macOS.
- **2026-11-12** Sidebar style A confirmed. Settings rebuilt as option A:
  Appearance card with the remember-sidebar switch, About card with version
  and server. Added `package_info_plus`.
- **2026-11-12** Sign-in screen (light A1) built, not yet connected. Lighter
  gradient tints and the gradient primary button added.
- **2026-11-12** Sidebar moved onto the light gradient panel (D3); Settings
  restyled as glass cards on gradient glows (S3); gradient switch and icon
  tiles. Dashboard body waits for its contents to be decided.
- **2026-11-13** Sign-in connected to the backend: login, role check,
  automatic token refresh with one retry, session ending, sign-in gate,
  Account card with Sign out. Same API layer as the collector app.
  "Forgot password?" removed. Added `http`.
- **2026-11-13** Inactivity lock (L1, 20 minutes).
- **2026-11-15** Sign-in follows the backend's renamed endpoints
  (`staff-login`, `refresh-staff-token`); a 403 from the office login
  explains that the app is for administrators and agents.
- **2026-11-15** Add staff (F3, four steps). API failure types for 404 and
  409, shared with the collector app.
- **2026-11-16** Register member (M1, five steps, ID step can be skipped).
  Step indicator, review section, notes and the branch picker moved to
  shared widgets; branch list moved to its own API (`{id, name}`); APIs
  passed down as one `Apis` bundle. macOS entitlements for outgoing network
  calls and the file dialog. Added `file_selector` and `http_parser`.
- **2026-11-16** Sessions follow the backend's rotating refresh tokens
  (the new refresh token is kept after every refresh; the old bare-token
  answer still works) and sign-out calls `POST /api/auth/v1/logout`.
  ID pictures can be dragged onto Register member. Added `desktop_drop`
  (0.8).
- **2026-11-16** Members page as P2: search and results beside the member's
  details; Upload ID document from the details; View member after
  registering. ID document fields shared between the two screens; danger
  and neutral status pills.
- **2026-11-24** Password reset (Phase 1, option R1): "Forgot password?" on
  the sign-in screen opens the backend's `/password-reset` page in the
  browser. Locked accounts get their own message instead of the
  collectors one, and the lock screen signs them out with it. Added
  `url_launcher`.
- **2026-11-24** Member search switched to the built
  `/api/member/v1/search-members` (Spring `PagedModel`, one shared parser).
- **2026-11-24** Transactions (Phase 2, T3): withdrawal, deposit, share
  purchase and transfer with review, idempotency and A4 receipts. Sidebar
  "Withdrawals" renamed "Transactions". Added `pdf` and `printing`; new
  build define `CREDIT_UNION_NAME` for the receipt heading.
- **2026-11-24** Daily submissions (Phase 3, S3): list, details, cash-count
  helper and approval against `/api/transaction/v1/collector-submissions`.
- **2026-11-24** Staff management (Phase 4, St2): staff list with search and
  filters beside the details; edit, roles, unlock, deactivate, reactivate
  and release phone, with Agents limited to release phone. Role tile
  shared with Add staff.
- **2026-11-24** Approvals (Phase 5, K2): ID document queue with the ID
  picture, member update requests, approve and reject with reasons;
  member contact details edited directly by Administrators or requested
  by Agents. New `ApprovalApi` in the `Apis` bundle.
- **2026-11-24** Roles in the app (Phase 6): profile from `/me` once per
  sign-in, branch on the Account and lock cards and on Agents' branch
  pages (B2), Approvals hidden from Agents, sign-out when roles change.
- **2026-11-24** Dashboard (Phase 7, D-C): figures from the report
  endpoints and list totals; period switch; Administrators' branch picker;
  cards open their pages. New `DashboardApi` in the `Apis` bundle.
- **2026-11-24** Collectors (Phase 8, C1): a collector's day on an
  OpenStreetMap map with payments pinned, and a timeline; 90 days back.
  Added `flutter_map` and `latlong2`; build defines `MAP_TILE_URL` and
  `MAP_ATTRIBUTION` for a keyed tile provider later.
- **2026-11-24** Loans (Phase 9, L1): applications with confirmed
  payouts, active loans, products, apply-for-a-loan steps, member Loans
  card. New `LoanApi`; the review list and reason dialog are shared with
  Approvals.
- **2026-11-24** Reports (Phase 10, R1): three reports, statements, audit
  log and trial balance; PDFs saved or printed. New `ReportApi`; macOS
  entitlement changed to read-write for files the user picks.
- **2026-12-03** Windows release (Phase 11) started: app icon (option A)
  in `assets/icon/` and `windows/runner/resources/app_icon.ico`; the
  `.exe`'s Product name and File description set to "Cash Client".
- **2026-12-03** Windows installer: `installer/cash_client.iss` and
  `installer/build_installer.ps1` (Inno Setup, version 1.0.0, server address
  per build), `commands.md`; the `.exe`'s company set to "Bynex Labs".
- **2026-12-04** One app for many credit unions (CASH_CLIENT_DESKTOP.md §31):
  first-run setup against the company backend's provisioning API, signed
  config verified with the shipped Ed25519 key (`cryptography`), machine-wide
  storage, status check at start, `ProvisioningGate` and `AppServices` per
  credit union backend; installer takes `-CompanyBackendUrl` and
  `-ConfigPublicKey`.
- **2026-12-04** Branches section (CASH_CLIENT_DESKTOP.md §32): list and
  Add branch for Administrators against `POST /api/admin/v1/branches`;
  audit labels for branch and first-administrator entries; the sidebar
  scrolls at the smallest window.
- **2026-12-05** Suspension and the status-check schedule (CASH_CLIENT_DESKTOP.md
  §33, Company Backend doc Part 3.4, 3.6, 3.7): suspended screen,
  `SERVICE_SUSPENDED` watcher on every credit union call, scheduler.
- **2026-12-15** Redesign, stage 1 of 7 (build plan): colour and type tokens.
  The Indigo Aurora values are replaced by the yellow, black and white
  tokens, light and dark; cards 12 px, controls 8 px, main buttons 52 px,
  fields 48 px; the design's type scale. No screen code changed.
- **2026-12-15** Redesign, stage 2: shared pieces made flat, same names and
  APIs. Notes are pale yellow, status pills smaller (icon and label kept),
  the "CC" mark and initials black with yellow letters (yellow with black in
  dark mode), switches black/yellow, page titles 30 px bold. One class per
  file: `step_flow.dart`, `gradient_backdrop.dart` and `branch_chip.dart`
  now re-export the pieces split out of them.
- **2026-12-15** Redesign, stage 3: sign-in, setup, suspended and lock
  screens on one brand-panel layout (`BrandPanelLayout`, `SignInPanel`):
  the yellow panel (black in dark mode) with the "CC" mark, a short rule,
  the credit union's name large and a line under it; the form on the right
  with labels above the fields, "Show" for the password and an underlined
  "Forgot password?". Setup adds the pale-yellow note about the tie to the
  credit union and a yellow tile on the "set up" step. The lock now hides
  the app behind the sign-in layout (chosen 04 B). The shield illustration
  is gone.
- **2026-12-15** Redesign, stage 4: the grouped sidebar (chosen 05 C)
  replaces the NavigationRail: Daily work (Dashboard, Members,
  Transactions, Daily submissions, Collectors), Lending (Loans), Office
  (Approvals, Reports, Staff, Branches), then Settings and the signed-in
  staff member. Yellow with a white pill for the active item; black with a
  yellow edge and a yellow pill in dark mode. Collapses to icons with
  tooltips, as before.
- **2026-12-15** Redesign, stage 5: shared patterns. The step indicator is
  now the progress bar ("Step 3 of 5 · Account", "Next: …", a yellow bar)
  used by Register member, Apply for a loan and Add staff; tabs have a
  yellow underline; switches (SegmentedButton) are black for the chosen
  option (yellow in dark mode); chosen list rows are pale yellow.
- **2026-12-15** Redesign, stage 6: every screen from 06 to 19 built as
  chosen, one commit each, keeping every test key:
  - 06 Dashboard (C): headline figures and "Money" on the left, "Waiting
    for you" and "Loans now" on the right.
  - 07 Members (B): a table of results with the member in a 440 px panel
    when one is chosen; the panel no longer has a Loans section (loans
    live on Loans).
  - 08 Register member, 13 Apply for a loan and 17 Add staff: the progress
    bar, then each step asked as a question with no card. Apply for a loan
    shows "What it would cost" beside the form; Add staff shows "Adding",
    what has been entered so far.
  - 09 Transactions (A): the account and its recent transactions beside
    the form, the kinds as one row of tabs.
  - 10 Daily submissions (B): a 280 px list beside the day, headline
    figures in a grey band, the cash count beside the payments.
  - 11 Collectors (B): the map fills the page with the collectors and the
    chosen day in panels over it.
  - 12 Loans (A): every tab is a list, a hairline, then the details.
  - 14 Reports (C): report cards instead of tabs; tables in bordered boxes.
  - 15 Approvals (C): one item at a time with Previous and Next.
  - 16 Staff (C): cards grouped by role with a 400 px panel.
  - 18 Branches (C): branch cards with a dashed Add card.
  - 19 Settings (C): parts under small capital headings; the theme as
    tiles with a picture of each.
  Files touched along the way were split to one class per file (Loans,
  Reports, Approvals, Staff, Submissions, Collectors, Settings).

- **2026-12-15** Redesign, stage 7: tidy-up. The flat pieces have plain
  names (`MainButton`, `BrandSwitch`, `BrandSurface`, `AppBrandColors` in
  place of `AppGradients`); the glass and glow widgets and every unused
  gradient value are gone. Every file in `lib/` now holds one class, enum
  or mixin (State classes included); old files re-export what moved out of
  them, so imports keep working. The models' private JSON helpers are
  shared in `lib/api/json_values.dart`, and the loan arithmetic helpers in
  `lib/loans/loan_math.dart`.

- **2026-12-21 – 24** Connecting the system (desktop PR #3):
  - The app runs on Windows (Ben, 21 Dec) after three imports the file
    split had dropped (`dart:async`, a private helper, `kyc_image_picker`).
  - **Build check:** `flutter analyze` and `flutter test` on every push,
    Flutter 3.44.0. Its first runs found 62 analyzer findings and 47
    failing tests, all fixed: most failures came from the test font (every
    letter a 1 em square), so the tests now load Inter; the rest were real
    (list tiles in decorated boxes, a tab controller made in `dispose()`)
    or outdated tests.
  - **Banking backend `/api/v1`:** every endpoint moved to the new paths,
    with `PATCH …/status` bodies for reviews, staff status and collector
    days, the ID upload's member in the path, `DELETE` for unlock and
    phone release.
  - **Role `MANAGER`**, shown as Manager.
  - **Error codes:** the app branches on `code`; validation failures read
    the field messages from `message`.
  - **Setup:** the company backend's approved device paths, `deviceName`
    ("<computer name> (Windows)") and the 10-minute registration token.
  - **Names** in title case (staff, branch, credit union).
  - **One type per file** in `test/` too (the fake backends) and in the
    two settings stores.
  - **24 December, backend changes:** the banking backend's PR #33 answers
    creates with 201 and the record and changes with 200 and the changed
    record, so any 2xx is now success, add-member reads `memberId`, and
    releasing a phone uses the record it answers with (no read-back).
    Setup reads the company backend's approved codes (its PR #1, Part
    D.5): only `DATA_CONFLICT` is tried once more, and a tie to another
    credit union is `DEVICE_ALREADY_TIED`.
  - **24 December, evening:** Ben merged both backends (banking `cc91298`,
    company `1ac8c96`) and cleared the project docs; the desktop's context
    is now the project doc "claude/Desktop App — Session Log". Banking
    PRs #34–#35 (ID documents reviewed by staff only; Agents review their
    own branch's) change no path or body the app uses.
  - **ID review wording (Ben, 24 December):** with no automatic check any
    more, Approvals no longer offers an "Automatic check" status, and
    member details say "ID under review". Older records the check verified
    still show "Reviewed by: Automatic check".
  - **Agents review ID documents (Ben, 24 December):** the backend lets
    Agents review their own branch's members' ID documents (PR #35), so
    Agents now get Approvals with the ID documents tab only, and the
    dashboard's "ID documents to review" card. Another branch's member is
    explained (`MEMBER_NOT_IN_YOUR_BRANCH`). The Agents' note on Approvals
    is gone.
  - **Staff added shows the staff ID (Ben, 24 December):** add-staff now
    answers with the new record, so the done screen shows "Staff ID …" as
    well as saying it was sent by SMS.
  - **Forgot password? (Ben, 24 December):** the company backend now puts
    each credit union's reset website in the signed config
    (`passwordResetUrl`, its PR #2). "Forgot password?" opens that address
    with `?staffId=` instead of the backend's removed `/password-reset`
    page. A config without a usable address (not `https://`) keeps working;
    the link then says there's no reset website (Ben: treat it as missing).
    Computers set up earlier get the address at their next status check.
- **2026-12-28** Members (Ben's decisions):
  - **Upload an ID document later:** member details read the ID status
    from `GET /api/v1/members/{id}/kyc`. No record yet (404
    `KYC_RECORD_NOT_FOUND`) offers Upload ID document to anyone; a rejected
    one offers it to the staff member who registered the member; an
    Agent looking at another branch's member is told why there's no ID
    status (`MEMBER_NOT_IN_YOUR_BRANCH`).
  - **Branch dropdown:** the list (`GET /api/v1/members`, newest first)
    opens on All branches for Managers, with a branch dropdown beside the
    search box; Agents get their own branch and no dropdown. With a branch
    picked, the search keeps only that branch's members: the backend's
    search has no branch filter yet (requested), so the app filters its
    pages, reading up to five per search.
- **2026-12-28** Financial settings (Ben's decisions): a Managers-only
  section in the Office group with two tabs. "Fees and limits" edits the
  withdrawal fee (on or off, fixed amount or percentage), minimum balance,
  daily limit, share amount, minimum first deposit and months before a
  loan, saved together with the version last read (someone else's save in
  between → "Reload"). "Loan products" is the products tab moved from
  Loans. The banking backend keeps these settings but has no endpoint yet,
  so the desktop asked for `GET`/`PUT /api/v1/financial-settings` (session
  log, "For the banking backend session"); the counter reads the same
  `GET` for its fee and first-deposit notes.
- **2026-12-28** Financial settings first (Ben's decisions): the banking
  backend starts the settings empty (`configured` false) and refuses other
  changes with 409 `FINANCIAL_SETTINGS_NOT_SET` until a Manager saves them.
  After sign-in, a Manager gets a pop-up, "Set the financial settings
  first", with Later and "Go to Financial settings"; after Later a yellow
  bar with "Set them now" stays on every page until they're saved. Agents
  get the bar without a button. Fees and limits starts blank with neither
  fee choice made; with "No fee" chosen and no type picked, a fixed fee of
  0 is sent (the backend needs a type). A refused change says a manager
  must set the financial settings first.
- **2026-12-28** Keeping the server awake (Ben): while someone is signed
  in (the inactivity lock included), the app calls the credit union's
  `GET /actuator/health` every 8 minutes, without a token, so the host
  doesn't put the backend to sleep. A failed call is let go; the next one
  tries again. It stops at sign-out.
- **2026-12-29** Ben's decisions: once set up, the sidebar leads with the
  credit union's name, with "Cash Client" small under it. Settings
  redesigned (option A): an Account card across the top with Sign out, the
  Theme and Sidebar cards side by side, and the credit union with "Cash
  Client 1.0.0" at the bottom; the build number and the server address are
  no longer shown there.
- **2026-12-30** Caught up with the banking backend's merged changes (Ben):
  member details read `limitedView` (an Agent opening another branch's
  member sees the limited view instead of blank details); a search
  limited to a branch sends `branchId` and the backend does the filtering
  (the app's page-by-page filter is gone); loan applications send an
  `idempotencyKey`, kept for retries of the same application, so a retry
  after a lost answer can't record it twice.
- **2026-12-30** Collectors' days (Ben's decisions; banking PRs #46 and
  #47, not merged yet): every submission covers one day, shown on its row
  ("Day of …") and in its details; approving an earlier day says it
  doesn't sign the collector out (only today's does). Daily submissions
  has a third tab, "Not submitted", listing collectors' earlier days not
  handed in yet (`GET /api/v1/unsubmitted-collections`; today is left
  out while it's still being collected), and the dashboard has a
  "Collector days not submitted" card that opens it. A backend without the
  list counts none and the tab says so.

## Known limitations

- **Not yet tried against running backends.** Both backends' `master`
  branches now hold what the app calls (24 December).
- **Developer builds** (`API_BASE_URL`) have no setup config, so no reset
  website: "Forgot password?" says so there (Ben: the reset address only
  comes in the signed config).
- The per-day submissions and the Not submitted list need the banking
  backend's PRs #46 and #47 merged; until then rows show no day and the
  tab says the server doesn't list days not submitted.
- macOS builds haven't been run; the first release is Windows only.
- The macOS menu bar still shows the project name `cash_client_desktop`.
  Changing the product name affects the bundle identifier and is left for
  packaging.
