# switchblade-plugins

Plugins for [Switchblade](https://github.com/anomalyco/switchblade), a keyboard launcher for macOS, Linux and Windows. Each plugin is a sandboxed WebAssembly module written in Blood and lives in its own folder under `plugins/`.

## Plugins

| Plugin | What it does |
|--------|--------------|
| `bladetick` | Manages [TickTick](https://ticktick.com) tasks. It is in development: sign-in works, and the task list comes next. It is a port of [tinytick](https://github.com/mimukit/tinycast-plugins/tree/main/plugins/tinytick). |

## Build and install

You need Git and `wasm-ld`, which `brew install lld` provides. `scripts/setup.sh` downloads the pinned Switchblade source and its compiler into the ignored `.toolchain/` folder.

```sh
scripts/setup.sh
scripts/build.sh bladetick
scripts/test.sh
scripts/install.sh bladetick
```

The last command needs Switchblade on the same machine. Open Switchblade and run "Tasks". The first run asks for a TickTick API token (TickTick, Settings, Account, API Token) and your UTC offset, such as `+06:00`. Switchblade keeps the token in a private file, and only `api.ticktick.com` receives it.

## License

MIT. See [LICENSE](LICENSE).
