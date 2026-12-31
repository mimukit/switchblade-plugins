# Plan: bladetick, a TickTick plugin for Switchblade

Grilled: 2026-12-31

## Context

The owner manages TickTick tasks from the Tinycast launcher with [tinytick](https://github.com/mimukit/tinycast-plugins/tree/main/plugins/tinytick), and now wants the same work in [Switchblade](https://github.com/anomalyco/switchblade). A Switchblade plugin cannot run the tinytick code, because tinytick is TypeScript and React and a Switchblade plugin is a sandboxed WebAssembly module. bladetick is a rewrite in Blood that keeps the tinytick behavior.

The goal is daily task work from Switchblade without the TickTick app or Tinycast. The first version is Phases 1 to 4. Its check has two parts, each done in Switchblade and confirmed in TickTick web:

- `call bank tomorrow 3pm !high #admin ~"bladetick test"` creates a task with that title, due time, priority, tag and list.
- A task in Today is completed from the keyboard, and undo brings it back.

Phases 5 and 6 are later work. They add date and priority changes, and checklist items.

## Design decisions (settled)

| Decision | Resolution |
|----------|-----------|
| Name | `bladetick`, for the folder, the slug, the package and the namespace. It swaps `tiny` for `blade`, from Switchblade, and keeps the TickTick hint. A later tinydrop port follows the same rule as `bladedrop`. The owner picked both names on 2026-12-31. |
| Plugin type | A `schema = 2` WebAssembly plugin. A `schema = 1` pack has no lists or forms. |
| Repo layout | `plugins/bladetick/` with `plugin.blood` at its root and subfolders for the rest. No `shared/` folder until a second plugin needs the same code. |
| Toolchain | `SWITCHBLADE_REF` pins a Switchblade commit. `scripts/setup.sh` clones it into the ignored `.toolchain/` and runs its `install-toolchain.sh`. It never runs `bootstrap.sh`, which can add a signing certificate to the Keychain. |
| Tests | Pure code: `*_tests.blood` files beside the source, run with `blood test`. The builder already leaves these files out of the plugin. Whole plugin: a harness that loads `plugin.wasm` in Switchblade's own `libs/plugin-host`, sends events, answers its HTTP requests from fixtures, and uses the real fuel limits. |
| API | The official TickTick Open API (`/open/v1`) only. The unofficial v2 API needs a browser cookie and can break, so it stays out. |
| Token | A personal API token in `plugin.Secrets`. The host adds it as `Authorization: Bearer` through `secret_header`, so plugin code never handles it after sign-in. Switchblade keeps it in a private `0600` file, not in the Keychain. The owner accepts this. |
| Capabilities | `http = ["api.ticktick.com"]`, `clipboard = "write"`, `store`, `secrets`, `notify`, `open = ["https://"]`. No clipboard read and no selected text. |
| Row actions | Only the selected row carries the full action set. The other rows carry one action. On `Event.Select`, the plugin draws the list again. See the measurement below. |
| List size | A list draws at most 50 rows and then a "Show more" row. |
| Time zone | A UTC offset field on the Account screen, required at sign-in, because the plugin sandbox has no time zone data and Switchblade 0.1.21 passes no zone. The owner's zone has no daylight saving time, so a fixed offset is correct. |
| Date parser | Adapt Switchblade's own parser: `src/calendar/calendar_create.blood` and the `dt_*` helpers in `src/calc/`. It is MIT, has tests, takes a UTC offset, and returns the text range of each match. The copied files keep the license notice. |
| Forms | Dates are typed text with the parsed result shown, because plugin forms have no date field. Tags use a pushed list, because forms have no multi-select. |
| Cache | One `plugin.Store` key per TickTick list, plus one for the lists, tags and sync time. A change rewrites one key, not the whole snapshot. Phase 4 measured about 30 fuel for each byte of a store write, so a list has a small head key and one key for each 40 KB of its tasks. |
| Failed write | The cache change reverts, the error shows, and the list syncs, because only TickTick knows the state of the task then. No offline queue. |
| First version | Phases 1 to 4, then the live check. The owner uses it, then decides on Phases 5 and 6. |
| Selected row | `State` holds the selected ID, and `draw` always sets it on the list. After a filter change the plugin selects the first row, because Switchblade moves to row 1 and sends no `Event.Select` (`app_refresh_results`). After a complete, it selects the next row. |
| `↵` on a task | Opens the task, as in tinytick. `⌘↵` completes. In the first version the task screen is a read-only `Detail` view. |
| Changed keys | Account is `⌘⇧U` and sort is `⌘⇧O`. Switchblade handles `⌘⇧A` (Audio) and `⌘⇧S` (Schedule) before a plugin sees them. It also takes `⌘⇧` with V, E, M, W, B and P, and `⌘` with Q, W, K and comma. |
| `⌘⌫` | Deletes only when the search box is empty. With text in the box, Switchblade clears the text. The `⌘K` menu always has Delete. |
| Hidden window | A write continues. Switchblade suspends the plugin but still delivers `HttpDone`. |
| Interrupted write | The start of any plugin command cancels the requests of the open one. The plugin stores a marker with the list ID before each write and removes it after a successful reply. After a failed write, the marker stays until a sync of that list succeeds. At the next open it syncs each marked list. |
| Add Task on `↵` | Waits for the TickTick reply, then closes the window. A failed write keeps the text and shows the error. |
| Add Task on `⌘↵` | Shows "Added" and ignores another add until the text changes, because a plugin cannot clear the search box. Esc clears it. |
| Root argument | The `add` command declares one optional argument. Its text is the draft while the search box is empty. |
| Default date | A task with no date words is due today. Same as tinytick. |
| Date words | The adapted parser gains `next week`, `in 3 days`, `every 2 weeks`, `monthly on 1`, a bare hour after a day (`tomorrow 9`), and `at 9` as the nearest future time. |
| Month name alone | Stays in the title, as in "plan the march". This changes one tinytick parser case. |
| Large list | The plugin checks the reply size before it decodes JSON. Above the measured safe size it keeps the old cache for that list and shows an error row. |
| Test runner | `blood test`, and the `libs/plugin-host` harness with fixture replies. Neither needs a token or a network. |
| CI | None in the first version. `scripts/test.sh` is the check before each merge. |
| Live checks | One attended session after Phase 4. The earlier phases use fixtures only. |
| Live test data | The owner creates a TickTick list named `bladetick test`. A live check creates, completes and reopens tasks in that list only. |
| Approved: install | An agent may run `scripts/install.sh bladetick` on the owner's Mac. It changes no other plugin and no setting. |
| Mockup | Skipped. The screens use Switchblade's stock list and form views, which give a plugin no layout control. |

### Why only the selected row carries the actions

Switchblade limits the work a plugin may do for one draw to 2,000,000 fuel units. A plugin over the limit stops with an error. A probe on 2026-12-31 ran in `libs/plugin-host` at commit `6a0637e`:

| Design | 25 rows | 50 rows |
|--------|---------|---------|
| 20 actions on every row | 3.6 million | 7.1 million |
| 7 actions on every row | 1.5 million | 2.9 million |
| 20 actions shared by the list | 0.6 million | 1.1 million |
| 20 actions on the selected row only | 0.6 million | 1.1 million |

The shared design costs the same but is less safe. The host sends a shared action with an empty item ID, so the plugin must guess the selected task, and a wrong guess edits the wrong task. An action on a row always carries that row's ID.

## Approach

The plugin is one state machine: `State`, `on(event)` and `draw(state)`. A stack of screens in `State` replaces the React navigation. HTTP replies arrive later as `HttpDone` events, so `State` holds a map from request ID to the work that waits for it.

```text
plugins/bladetick/
  switchblade.toml
  package.blood
  plugin.blood      State, init, on, draw
  api/              requests, JSON to types, errors
  dates/            the adapted Switchblade date code, TickTick time format
  parse/            quick-add grammar
  store/            cache keys, sync steps, write queue, undo stack
  views/            tasks, task, add, edit, account, pickers
```

What it reuses from tinytick, as the behavior to match rather than code to copy:

- `src/parse/quickadd.ts` and the cases in `test/quickadd.test.ts`.
- `src/views/select.ts`, `patches.ts` and `hold.ts`: view rules, edits, and holding an edited row in place.
- `src/store/snapshot.ts`, `actions.ts` and `src/undo/stack.ts`: sync, writes, revert and undo.
- `src/api/client.ts` and `types.ts`: endpoints and fields.
- `smoke/server.mjs`: the source of the HTTP fixtures.

Rejected alternatives:

- **Script Commands that reuse the TypeScript:** they show plain text only, with no list, row actions or undo.
- **A local Node server behind a thin plugin:** it reuses more code, but it needs a login item, a port and a second token.
- **Wait for TypeScript plugins:** [issue 629](https://github.com/anomalyco/switchblade/issues/629) is an open proposal with no date.

### Phase 1: toolchain and an empty plugin (#1) (built 2026-12-31)

- Add `SWITCHBLADE_REF`, `scripts/setup.sh`, `scripts/build.sh`, `scripts/install.sh` and `scripts/test.sh`.
- Add the plugin with a `tasks` command that draws one fixed row.
- Add the `libs/plugin-host` harness with one test: launch, draw, close.
- Write the real commands into `AGENTS.md` and `README.md`.

Done when: on a fresh clone, setup, build and test pass in that order. After `scripts/install.sh bladetick`, Switchblade shows "Tasks" and opens the fixed row.

### Phase 2: sign-in and the first request (#1) (built 2026-12-31)

- Build the Account screen: a masked token field and the UTC offset field.
- Check the token with `GET /open/v1/project` and show the list count.
- Add sign-out, which deletes the token and the cache.
- Show a 401 as "Token rejected", a 429 as a wait, and a network failure as its own message.

Done when: in the harness, a 200 fixture shows the list count, a 401 shows "Token rejected", and a new instance with the same stored secrets starts signed in. A harness test shows that the token is absent from the store and the log.

### Phase 3: Add Task (#1) (built 2026-12-31)

- Adapt the date code and add the TickTick time format with the offset.
- Port the quick-add grammar. Blood's standard library guide lists no regex support, so write it as a word scanner.
- Build the `add` command: the search text is the input, with a preview row and `~list` and `#tag` suggestions that Tab completes.
- Create the task on Enter. `⌘↵` creates it and keeps the window open. `⌘⇧D` keeps date words in the title.

Done when: every case in `test/quickadd.test.ts` passes, except "plan the march", which has no date. In the harness, the example line in Context sends the correct `POST /open/v1/task` body, a failed reply keeps the text, and a second `⌘↵` on the same text sends nothing.

### Phase 4: Tasks list, sync, complete and undo (#1) (built 2026-12-31)

- Sync the lists, then the tasks of each list with at most four requests in flight. Save each list as it arrives.
- Draw the cache at once on open, then sync when it is older than 10 minutes.
- Build the Overdue and Today sections, the text filter and the details panel.
- Add complete, undo (10 steps), open in TickTick web, and copy title.
- Refetch the list after a repeating task is completed. That complete has no undo, because a reopen does not remove the next occurrence.
- Build the read-only task screen: title, notes, date, priority, tags, list and checklist.
- Write and clear the interrupted-write markers, and sync the marked lists at open.

Done when, all in the harness:

- 500 synthetic tasks launch, filter and draw under the real fuel limits.
- `⌘↵` sends the complete request, and `⌘Z` sends the reopen request.
- A failed write puts the row back and shows the error.
- After a filter change, `⌘↵` completes the row that Switchblade shows as selected.
- An instance closed during a write syncs that list at the next launch.
- A reply above the safe size shows an error row and does not trap.

### Live check, after Phase 4 (#1)

Attended: the owner signs in with a TickTick API token and creates the `bladetick test` list.

- Sign in, then restart Switchblade. A wrong token shows "Token rejected".
- Add the example line in Context, and confirm each field in TickTick web.
- Complete a test task that is due today, confirm it in TickTick web, then undo.
- Press each first-version key once, including `⌘⇧U`.
- Check that the sync loads all lists and that the task count matches TickTick.

Done when: all five checks pass. Each failure becomes a fix before daily use.

### Phase 5: task edits (later work)

- Add the priority, date, move, tag and delete actions with the tinytick keys.
- Build the edit form, with typed dates and the parsed result.
- Hold an edited row in place until the next refresh.

Done when: a changed date and priority show in TickTick web, and two undo steps revert both. Delete asks for confirmation first. A harness test selects a row, changes the filter, sends an action, and shows that the edited task is the row that carried the action.

### Phase 6: checklists and the other views (later work)

- Extend the task screen with read-only subtasks.
- Add, check, rename, delete and reorder checklist items.
- Add the other views (Tomorrow, Next 7 Days, Inbox, All, each list, completed) through a picker on a shortcut, because a plugin has no search-bar dropdown.
- Add grouping, sorting and search on the server.

Done when: three checklist items are added, two are checked and one is moved, and TickTick web shows the same items, state and order. Every view opens in the harness under the real fuel limits.

## Open questions

None. The two questions of this plan have measured answers:

- (Phase 1) `switchblade ext validate` accepts an optional argument on a `schema = 2` command. It was checked with a scratch copy of the manifest, so the `add` command declares its argument.
- (Phase 4) The safe reply size is 2,500,000 bytes for one list. The plugin reads a reply over several events, and no event used more than 4,440,000 of its 5,000,000 fuel with 500 tasks, the conversion and the cache write included. Four replies of that size at one time fit into 24 MB of memory and not into 16 MB, so the manifest sets `memory_mb = 48`. One list can have 3,000 open tasks. One task can have about 110 KB of JSON, or 170 KB when its notes have no line breaks. Above any of these limits the old cache stays and an error row shows. One event writes about 100 KB to the store, so a list is saved in parts of 40 KB. A record keeps the first 20,000 bytes of the notes.

## Non-goals

- The unofficial TickTick v2 API, and with it Won't Do, pin and one-call sync.
- Pre-filling Add Task from the clipboard or the selected text.
- Offline writes, and an undo that survives a closed plugin.
- Daylight saving time. A zone name from Switchblade 0.1.22 can replace the offset field later.
- A root search widget, inline results and AI tools.
- Porting tinydrop or tinynoise.
- A GitHub release or a community plugin listing.
- Support for Linux and Windows. The module can run there, but nobody tests it.
