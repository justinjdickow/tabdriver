---
name: tabdriver
description: Drive iTerm2 terminal tabs and split panes — open tabs, split them, cd into directories, launch dev servers or watchers, read their output back, and close them. Use whenever the user asks to run something "in a new tab/terminal/pane", start a dev stack across multiple terminals, split the terminal, or check what a running terminal is doing.
---

# TabDriver — control iTerm2 tabs and panes

The CLI lives next to this file at `scripts/tabdriver` (resolve the path relative
to this SKILL.md). All examples below assume:

```sh
TD="$(dirname <path-to-this-SKILL.md>)/scripts/tabdriver"
```

macOS only, iTerm2 must be running. The first mutating call may trigger a one-time
macOS Automation permission prompt ("… wants to control iTerm2") — tell the user to
click Allow if a command seems to hang the first time.

## Commands

Every command that creates a session **prints its session UUID** — capture it, you
need it for everything else.

```sh
"$TD" list                                   # windows → tabs → sessions (id + title)
SID=$("$TD" new-tab --dir /some/path)        # new tab; prints session id
SID=$("$TD" new-window --dir /some/path)     # new window; prints session id
S2=$("$TD" split "$SID" --right --dir /p)    # pane beside; --below = pane underneath
"$TD" run  "$SID" echo hello                 # sends the command + Enter
"$TD" read "$SID" --lines 30                 # last 30 non-blank lines of the pane
"$TD" wait "$SID" --for 'listening on|ready' --timeout 90   # poll output for a regex
"$TD" name "$SID" "CoreAPI :5001"            # set the tab title
"$TD" close "$SID"                           # close the pane/tab
```

Notes:
- `--right`/`--v` = side-by-side split; `--below`/`--h` = stacked split.
- `run` takes the command as the remaining args; quote it if it contains shell
  metacharacters: `"$TD" run "$SID" 'FOO=1 yarn dev | tee log'`.
- `read` returns the visible scrollback snapshot — use it to verify a process
  actually started or to diagnose one that died.
- Non-zero exit + message on stderr for bad session ids, missing dirs, `wait` timeouts.

## Working pattern

1. Create the pane (`new-tab` / `split`), capturing the id.
2. `name` it immediately so the user can tell tabs apart.
3. `run` the command.
4. `wait --for` a readiness line (port number, "compiled", "ready in") instead of
   assuming success; on timeout, `read` the pane and report what it actually says.
5. Summarize for the user: what's running where, on which ports.

## Worked example — 4-terminal dev stack

"Start the dev stack in 4 tabs" (substitute the project's real paths/commands):

```sh
P=~/code/myapp

T1=$("$TD" new-tab --dir "$P"); "$TD" name "$T1" "api :5001"
"$TD" run "$T1" dotnet run --project Api/Api.Web

T2=$("$TD" new-tab --dir "$P"); "$TD" name "$T2" "compiler -w"
"$TD" run "$T2" yarn workspace web run build -w

T3=$("$TD" new-tab --dir "$P"); "$TD" name "$T3" "web :1234"
"$TD" run "$T3" yarn workspace web dev

T4=$("$TD" new-tab --dir "$P"); "$TD" name "$T4" "harness :9000"
"$TD" run "$T4" yarn workspace test-harness dev

"$TD" wait "$T1" --for 'Now listening on' --timeout 120
"$TD" wait "$T3" --for 'ready in|Local:'   --timeout 120
```

For "split horizontally into 4 panes" instead, use one `new-tab` then three
`split "$T1" --below` (or mix `--right`/`--below` for a 2×2 grid).

## Rules

- Never `close` a session you didn't open in this conversation unless the user
  explicitly asks.
- Always `name` tabs you create.
- Before declaring a process dead or hung, `read` its pane and quote the evidence.
- Long-running processes stay attached to their tab — don't also background them
  with `&`.
