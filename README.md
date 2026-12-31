# switchblade-plugins

Plugins for [Switchblade](https://github.com/anomalyco/switchblade), a keyboard launcher for macOS, Linux and Windows. Each plugin is a sandboxed WebAssembly module written in Blood and lives in its own folder under `plugins/`.

## Plugins

| Plugin | What it does |
|--------|--------------|
| `bladetick` | Shows the [TickTick](https://ticktick.com) tasks that are overdue or due today, completes them, and adds new ones. Date, priority and checklist changes come later. It is a port of [tinytick](https://github.com/mimukit/tinycast-plugins/tree/main/plugins/tinytick). |

## Tasks

Run "Tasks" in Switchblade. The list shows Overdue and Today from a cache on this machine, and it syncs when the cache is older than 10 minutes. Type to filter by title, notes, checklist, tag or list name. A task must have every word that you type.

| Key | Action |
|-----|--------|
| `↵` | Open the task: notes, checklist, date, priority, tags and list |
| `⌘↵` | Complete the task |
| `⌘Z` | Undo the last complete, up to 10 steps while the plugin is open |
| `⌘N` | Add a task and come back to the list |
| `⌘I` | Show or hide the details panel |
| `⌘O` | Open the task in TickTick web |
| `⌘⇧.` | Copy the title |
| `⌘R` | Refresh the list from the cache, for example on a new day |
| `⌘⇧R` | Sync with TickTick now |
| `⌘⇧U` | Open the TickTick account |
| `Esc` | Clear the filter, then go back or close |

A page has 50 tasks, and the "Show More" row opens the next page. With more than about 1,000 due tasks, the list shows a part of them and says so. A list that does not sync keeps its old tasks and shows a row at the end with the reason. Press `↵` on that row to try again. When TickTick refuses the Inbox request, the plugin asks for 14 days only, keeps the other cached Inbox tasks, and says so in such a row. When you complete a repeating task, the list loads its next date, and there is no undo for it.

After `⌘N`, the text of the new task stays in the search box, because a plugin cannot clear it. The list ignores that text. Press `Esc` to clear it.

## Add Task

Run "Add Task" in Switchblade and type the task in one line. Text typed after the command in the root search fills the line. The preview shows the result before you add it.

| Write | Example | Result |
|-------|---------|--------|
| A date | `today`, `tmr`, `fri`, `next week`, `oct 12`, `in 3 days`, `2026-10-12` | Due that day |
| A time | `3pm`, `at 15:30`, `tomorrow 9`, `in 2 hours` | Due at that time. An hour without am or pm, such as `at 9`, is the nearest one in the future. |
| A range | `2pm-4pm`, `mon 10-11am`, `oct 12-14` | Start and due time |
| A repeat | `every day`, `every mon and thu`, `weekdays`, `every 2 weeks`, `monthly on 1`, `yearly` | Repeats |
| A reminder | `remind 30m`, `remind 1d before` | A reminder before the due time. A task with a time and no reminder words reminds at that time. |
| A priority | `!high` `!med` `!low` `!none`, or `!3` `!2` `!1` `!0` | Priority |
| A list | `~Work`, `~"Side projects"` | That list. A part of the name is enough. |
| A tag | `#admin` | A tag, which can be new |
| A checklist | `:: milk; eggs; bread` at the end | Checklist items |
| Quotes | `"plan the march" fri` | Quoted text stays in the title |
| An escape | `\#1 fan` | A literal `#` |

A task without date words is due today. A month name alone stays in the title. The date and its time must be side by side.

| Key | Action |
|-----|--------|
| `↵` | Add the task and close the window, or go back to the list when you came from there |
| `⌘↵` | Add the task and keep the window open. Change the text to add another one. |
| `⇥` | Complete the `~list` or `#tag` at the end of the line |
| `⌘⇧D` | Keep the date words in the title of this task |
| `⌘⇧X` | Dismiss a task that was not added. On its row, `⇥` puts the text back and `↵` tries again. |
| `⌘R` | Get the lists and tags again |
| `⌘⇧U` | Open the TickTick account |

## Build and install

You need Git and `wasm-ld`, which `brew install lld` provides. `scripts/setup.sh` downloads the pinned Switchblade source and its compiler into the ignored `.toolchain/` folder.

```sh
scripts/setup.sh
scripts/build.sh bladetick
scripts/test.sh
scripts/install.sh bladetick
```

The last command needs Switchblade on the same machine. Open Switchblade and run "Tasks" or "Add Task". The first run asks for a TickTick API token (TickTick, Settings, Account, API Token) and your UTC offset, such as `+06:00`. Switchblade keeps the token in a private file, and only `api.ticktick.com` receives it.

## License

MIT. See [LICENSE](LICENSE). The date code of `bladetick` is adapted from Switchblade, which has its own MIT notice in [plugins/bladetick/dates/LICENSE](plugins/bladetick/dates/LICENSE).
