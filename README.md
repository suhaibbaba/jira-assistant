# CodeSonix Desk — Jira tickets and pull requests (Mac & Windows)

A native desktop app that pulls your Jira tickets, groups them by your board's statuses,
orders them by priority (with manual drag-to-reorder), surfaces aging tickets every
morning, lets you watch teammates, opens any ticket in the browser by clicking its
key or link icon, and includes **Jarvis** — a voice/text assistant that organizes
your day, manages personal lists, and logs your time. **The only thing it
changes in Jira is a ticket's status, when you pick a new one. It never writes to GitHub.**

## Pull requests
The **Pull requests** tab shows the open GitHub pull requests that involve you: waiting
for your review, opened by you, or already reviewed by you. Each one says what it needs
(changes requested, open threads, new comments, failing checks, conflicts, ready to merge).

Connect in **Settings → GitHub** with one token per account (a classic token with the
`repo` scope). Tokens are kept in the Keychain / Credential Locker. Pull requests are linked
to tickets by the Jira key in the branch name or title.

## New comments on tickets
A ticket shows the comments other people wrote after your last one. Opening the ticket
marks them as seen. **Mine / Created / Team** in the sidebar picks whose tickets you see.

## Ask Claude
To ask about several pull requests at once, tick them in **Pull requests** and press
**Ask Claude** in the bar below the list. Claude opens once per project.

**Ask Claude** on a ticket or pull request opens Claude Code in a terminal, inside the right
project, with a prompt already typed in (test, review, fix comments, work on it, or explain).
You can edit the prompt first, and nothing runs until you press Enter in the terminal.

It uses Claude Code's `claude-cli://` links, so run `claude` once on the computer and send
a message to register them, and run it once inside each project so it can find your clone.
You can also type a full folder path as the project.

## Jarvis assistant (new)
- **Click the mic** to talk, click again to stop; or type commands.
- Works **fully offline** for structured commands — no AI, nothing leaves your machine:
  - "Organize my day" / "What did I forget?" → local rules rank your tickets
  - "Add XSD-1 for estimates" / "Dismiss XSD-2" / "Follow up XSD-3" / "Priority watch XSD-4"
  - "Show my Follow Up list"
  - "Log 2 hours on XSD-1 for development"
  - "What have I logged today?"
- **Optional AI** (Settings → Jarvis AI key): only open-ended questions call Claude,
  and only compact one-line ticket summaries are sent (key, priority, status, age,
  project) — never descriptions. Leave the key blank to stay 100% offline.

## Personal lists (local only)
Estimates Needed · Follow Up · Dismissed · Priority Watch. Managed by Jarvis or click.

## Time tracking
Manual entry (ticket + hours + work type) and voice logging. End-of-day summary with
per-ticket totals, copy/export as text. Logs older than 30 days auto-delete silently.

> ⚠️ Voice + AI need one-time platform permissions — see **PERMISSIONS.md**.

---

## What you need (one-time, ~15 min)

1. **Install Flutter** — https://docs.flutter.dev/get-started/install
   - On **Mac**: also install Xcode from the App Store.
   - On **Windows**: also install Visual Studio (Community edition) with the
     "Desktop development with C++" workload.
2. **Get a Jira API token** — https://id.atlassian.com/manage-profile/security/api-tokens
   Click "Create API token", copy it. You'll paste it on the app's login screen.

Verify Flutter is ready:

```bash
flutter doctor
```

Fix anything it flags with a ✗ before continuing.

---

## Run the app

From inside this `triage/` folder:

```bash
flutter pub get          # download dependencies (first time only)

# then run on your platform:
flutter run -d macos     # on a Mac
flutter run -d windows   # on Windows
```

The first build takes a few minutes. After that it's fast.

On first launch, enter:
- **Jira domain** — e.g. `yourcompany.atlassian.net`
- **Email** — your Atlassian login email
- **API token** — the one you created above
- **JQL filter** — optional; leave blank to see tickets assigned to or reported by you

---

## Build a standalone app (to share / keep)

```bash
flutter build macos      # → build/macos/Build/Products/Release/CodeSonix Desk.app
flutter build windows    # → build/windows/x64/runner/Release/  (triage.exe + dlls)
```

On Mac you can drag `CodeSonix Desk.app` into Applications.
On Windows, zip the whole `Release` folder and run `triage.exe`.

> Note: distributing to other Macs without security warnings needs an Apple Developer
> account ($99/yr) for code-signing. For your own machine it runs as-is.

---

## How it works (quick map of the code)

```
lib/
  main.dart                     app entry, routing (connect ↔ board)
  models/
    ticket.dart                 Jira issue + aging / business-day math
    settings.dart               all persisted settings + credentials
  services/
    jira_service.dart           Jira REST calls (typed success/error result)
    github_service.dart         open pull requests from GitHub (queries only)
    claude_launcher.dart        prompts and claude-cli:// links
    storage_service.dart        Keychain token + prefs + offline cache
    notification_service.dart   native Mac/Windows notifications
  state/
    app_state.dart              the brain: sync, retry backoff, grouping, actions
  theme/
    desk_theme.dart             every color, size and radius of the main window
    app_theme.dart              the theme, from the tokens and app_colors.dart
  widgets/
    desk_sidebar.dart           search, views, filters, who is signed in
    desk_toolbar.dart           sync, new ticket, other screens
    desk_page.dart              the title and list every view uses
    ticket_group.dart           a list that can be closed, with drag to reorder
    ticket_row.dart             one ticket on one line
    pull_request_row.dart       one pull request on one line
    status_pill.dart            shows and changes a ticket's status
    ticket_detail_dialog.dart   popup shown when a card is tapped
  screens/
    connect_screen.dart         login
    needs_you_view.dart         everything that waits for you
    board_screen.dart           the main window: sidebar + chosen view
    tickets_view.dart           tickets by status
    digest_screen.dart          morning digest (aging + new)
    settings_screen.dart        aging rules, team, intervals
```

### Key behaviors
- **Needs you**: new comments, pull requests, tickets sent to you and tickets that waited too
  long, in one list, whichever tickets the board shows.
- **Notifications**: only when something becomes your turn, once per event, while the app is open.
  Checked at every sync. Switch them off in Settings.
- **Changing a status**: click the status on a card to see the moves Jira's workflow allows.
  This is the app's only write. Moves that need more details open the ticket in Jira.
- **Statuses** come from each project's Jira board, in board order. Finished ones start hidden.
- **Reordering**: drag a row up or down within its status. Priority still comes first.
- **Search** narrows down whichever list is open.
- **List rows** (Settings → Appearance): compact or comfortable.
- **Theme**: follows the system, or pick light or dark in Settings or with the header button.
- **Sync button** (top-right) with "Synced Xm ago"; auto-polls every 5/15/30 min.
- **Offline / token errors**: keeps showing cached data, shows a bar, auto-retries
  with backoff (30s → 1m → 2m → 5m). Auth errors stop retrying and ask to reconnect.
- **Status grouping**, priority ordering, drag-to-reorder saved locally by ticket key.
- **Aging** is per-status (New alerts after 1 day; In Progress never), business-days
  by default.
- **Team** members added manually by name/email; toggle each on/off.
- **Open in browser**: click the ticket key OR the link icon on any card.
- **Estimate Requested**: add any ticket by key via the ＋ button in the toolbar.

---

## Customizing
- **Colors**: the light and dark palettes in `lib/theme/app_colors.dart`
- **Aging alerts**: per status, in Settings
