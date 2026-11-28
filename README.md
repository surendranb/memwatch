# memwatch

memwatch shows you an alert shortly before your Mac runs out of memory, while
there's still time to quit an app yourself.

When macOS runs out of memory, it force-quits apps or restarts without
warning. memwatch checks memory every 60 seconds. It stays silent until memory
gets close to the level where macOS starts force-quitting apps. Then it shows one
alert with your three biggest apps and a **Quit** button for the top two.

memwatch never quits an app unless you click. It never offers to quit
Terminal, Finder, or other terminal apps.

## Requirements

- macOS 12 or later (tested on macOS 26)
- zsh, which ships with macOS

memwatch doesn't need Homebrew, Python, or admin rights.

## Installing memwatch

1. Clone the repository:

   ```sh
   git clone https://github.com/surendranb/memwatch.git
   cd memwatch
   ```

2. Run the installer:

   ```sh
   ./install.sh
   ```

   The installer copies memwatch to `~/Library/Application Support/memwatch/`
   and starts a launchd agent that runs it every 60 seconds. It also starts
   again after a restart.

   The installer prints the current reading:

   ```
   state:        ok
   compressor:   5.3 GB (alert at 9.6 GB, RAM 16.0 GB)
   free memory:  47%
   pressure:     2 (1 normal, 2 warning, 4 critical)
   biggest apps:
     5.3 GB  Firefox
     1.7 GB  Safari
   ```

3. Optional: add an alias so that you can run `memwatch` by name. The
   installer prints the exact command to copy.

## Setting the alert line from your own crashes

By default, memwatch alerts when the memory compressor holds 60% of your
RAM. To set the line from your Mac's own crash history, run:

```sh
memwatch calibrate
```

memwatch reads the out-of-memory reports in `/Library/Logs/DiagnosticReports`
and finds the lowest compressor size at which your Mac crashed. It suggests a
line 1 GB below that:

```
Found 6 crashes. The lowest happened at 9.8 GB.
Suggested alert line: 8.8 GB (1 GB below the lowest crash).
To save it, run: memwatch calibrate --apply
```

Run `memwatch calibrate --apply` to save the line. Run it again after any new
crash.

memwatch counts only crashes where the whole system ran out of memory
(`vm-compressor-space-shortage`). It skips reports where a single browser tab
hit its own limit (`per-process-limit`), because those don't affect your other
apps.

## How memwatch decides

macOS doesn't send memory to disk first. It compresses memory in RAM, and when
the compressor fills up, it starts to force-quit apps. The size of the
compressor is the best early sign of a crash, so memwatch watches that
number. "Free memory" isn't a good sign: macOS keeps it near zero on purpose.

memwatch shows the alert when either of these is true:

- The compressor holds more than your alert line.
- macOS reports critical memory pressure (level 4).

If memory stays high after you click **Not now**, memwatch alerts again
after 5 minutes.

## Commands

| Command | What it does |
|---|---|
| `memwatch status` | Prints the current reading, the alert line, and your five biggest apps. |
| `memwatch calibrate [--apply]` | Suggests an alert line from your crash reports. `--apply` saves it. |
| `memwatch check` | Reads memory once and alerts if needed. The launchd agent runs this. |
| `memwatch version` | Prints the version. |

## Changing settings

Add any of these lines to `~/Library/Application Support/memwatch/config`:

```sh
ALERT_COMPRESSOR_MB=9000   # alert line, in MB
COOLDOWN=300               # seconds between alerts
NEVER_QUIT="Terminal|Finder|iTerm2|Ghostty"   # apps memwatch never offers to quit
```

memwatch reads the file on every check, so you don't need to restart it.

## Files

| Path | Contents |
|---|---|
| `~/Library/Application Support/memwatch/readings.csv` | One reading per minute for about 7 days: time, compressor MB, free %, pressure level. |
| `~/Library/Application Support/memwatch/config` | Your settings. |
| `~/Library/Logs/memwatch.log` | Every alert and what you clicked. |
| `~/Library/LaunchAgents/local.memwatch.plist` | The launchd agent. |

After a crash, compare the time of the crash with `readings.csv` to see how
much warning memwatch gave you.

## Troubleshooting

**You never see the alert.** Check that the agent runs:

```sh
launchctl print gui/$UID/local.memwatch | grep -E "state|last exit"
```

A healthy agent shows `last exit code = 0`. Errors go to
`~/Library/Logs/memwatch.err`.

**The alert comes too late.** Lower `ALERT_COMPRESSOR_MB` in the config file.

**The alert comes too often.** Raise `ALERT_COMPRESSOR_MB`, or run
`memwatch calibrate --apply` once you have crash reports.

## Uninstalling memwatch

```sh
./uninstall.sh            # keeps your readings and config
./uninstall.sh --purge    # deletes everything
```

## Running the tests

```sh
zsh tests/run.sh
```

The tests read memory but never show an alert or quit an app.

## License

[MIT](LICENSE)
