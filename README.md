# switchblade-plugins

Plugins for [Switchblade](https://github.com/anomalyco/switchblade), a keyboard launcher for macOS, Linux and Windows. Each plugin is a sandboxed WebAssembly module written in Blood and lives in its own folder under `plugins/`.

## Plugins

| Plugin | What it does |
|--------|--------------|
| `bladetick` | Manages [TickTick](https://ticktick.com) tasks. It is in development: sign-in and Add Task work, and the task list comes next. It is a port of [tinytick](https://github.com/mimukit/tinycast-plugins/tree/main/plugins/tinytick). |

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
| `↵` | Add the task and close the window |
| `⌘↵` | Add the task and keep the window open. Change the text to add another one. |
| `⇥` | Complete the `~list` or `#tag` at the end of the line |
| `⌘⇧D` | Keep the date words in the title of this task |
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
