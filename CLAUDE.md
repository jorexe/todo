# Todo Manager (fork)

Factorio 2.1 mod: a task list with subtasks, production goals, locations, a pinned tasks panel and a top-bar
"next task" button. This repository is a fork of Todo Manager (MIT, upstream https://github.com/Kardorio/todo,
mod portal `todo-manager` by `kardagan`). The fork lives at https://github.com/jorexe/todo; the integration
branch is `chore/fork-main`.

The mod name stays `todo-manager` on purpose: Factorio stores mod data per mod name, so renaming would drop
the tasks of existing saves. `info.json` keeps upstream's version number so the mod manager still flags new
upstream releases (never let the game "update" it; merge the release instead, see below).

## Stack

- Lua 5.2 control-stage mod, Factorio 2.1 API (`storage`, `helpers`, `prototypes`), `mod-gui`. No mod dependencies.
- Python 3 tooling in `tools/`, no third-party packages.

## Commands

Windows with the Steam copy of Factorio (Factorio must be closed):

```sh
python -I tools/windows.py test                                   # full engine suite, must end with ALL ENGINE TESTS PASSED
python -I tools/windows.py capture tests/captures/ux_dialogs.lua  # GUI screenshots -> tmp/captures/
python -I tools/windows.py install                                # back up and install the working tree into %APPDATA%/Factorio/mods
```

`FACTORIO_DIR` overrides the Factorio install folder. Upstream's own tooling (`./build.sh test|check|package`,
`tools/build.py`) targets Linux with a standalone (non-Steam) binary; `check` needs `liblua5.2.so.0`.

## Architecture

- `control.lua` only wires events to `scripts/runtime.lua`, which dispatches GUI events by the element's
  `tags.todo_action` (and `tags.task_id`). `clicked`, `checked`, `confirmed` (Enter in textfields) and
  `production_changed` (selection, text and elem changes, also routes search, planet filter, settings and
  export scope) are the main entry points.
- `scripts/storage.lua`: `storage.todo_manager` (schema 3): `tasks`, `players` (per-player prefs: pins,
  collapsed, panel, search, planet filter, top button mode...) and map-wide `automation`.
- `scripts/task_manager.lua`: the model. `create`, `update` (validates through `apply_changes`, then
  propagates parent automation), `tree`, `archived`, `next_chain`, `open_descendants`, `finish_branch`,
  `move`, `delete`. Change statuses through `update`/`finish_branch`, never by writing fields.
- `scripts/task_filter.lua` (search + planet filter), `scripts/exchange.lua` (export/import strings
  `TODO1` + `helpers.encode_string(json)`), `location_manager`, `production_manager`, `recipe_resolver`,
  `task_titles` (async translation of goal names).
- `gui/`: `main_window` (list window, toolbar, top-bar button), `task_tree` (list rows), `task_editor`
  (+ `production_fields`, `location_preview`), `compact_panel` (the pinned tasks panel; call it that in user-facing text), `settings_window`,
  `exchange_window`, `confirm_window` (finish a branch as done or ignored), `status_buttons` (the ▶ ✔ ✖ toggles
  used by list rows, panel rows, the editor's subtask list (action `set_status`, clicking the active one resets
  to To do) and the editor form's own status (action `editor_status`, applied on save)), `common` (tags, buttons, headers, ownership, title/icon helpers, status colours).
- `scripts/undo.lua` snapshots a branch (subtasks, task, ancestors, pins) before a finish and restores it;
  `gui/toast.lua` is the transient "Done: X · Next: Y · Undo" message (`prefs.toast`, expired by `runtime.toast_tick`).
- `data.lua` also defines the `todo-manager-reorder` sprite (`graphics/reorder.png`, drawn for this fork) and
  cropped side-menu glyphs (`todo-manager-settings`, `-factoriopedia`, `-locked-recipes`); `common.sprite` accepts
  `todo-manager-*` names. Small icon buttons are `common.button_size` (24, the vanilla size) everywhere except the
  pinned tasks panel, which sizes rows by depth.
- The editor tracks unsaved edits in `pane.tags.dirty` and refuses to navigate to another task while dirty;
  `editor.rebase` adopts automation changes to the edited task after a subtask action. `pane.tags.back` is the
  stack of editor pages to return to on save/close (`runtime.leave_page`).
- `integrations/factopedia.lua`: Ctrl+Shift+click task creation from hovered prototypes.

## Conventions

- New top-level windows must be added to `common.owns`, handled in `runtime.closed`, and destroyed in
  `runtime.initialize`.
- Bump `gui_revision` in `scripts/runtime.lua` when a change needs existing saves to rebuild their GUI or
  migrate state; the tests assert its value (`tests/engine_smoke.lua`, `tests/v1_upgrade_checks.lua`).
  Bump `todo_tree_layout` (task_tree) or `reminder_layout` (compact_panel) when row structure changes.
- Every `todo.*` locale key exists in both `locale/en` and `locale/fr` (French is a maintained translation).
- Working-tree files use CRLF (`core.autocrlf`). `sed -i` rewrites files as LF; prefer the editor tools or
  scripts that write `\r\n`.
- Match the surrounding Lua: short local functions, few comments, no globals.
- Commits: `type(scope): description` in English (history before 2026-12-13 is in French, like upstream).

## Tests

- `tests/model_checks.lua` (model), `tests/engine_smoke.lua` (GUI flows, save/reload, migrations),
  `tests/production_*.lua`, `tests/factopedia_checks.lua`, upgrade checks from legacy/V1 saves. They log
  `TODO_*_OK` markers that the runners check.
- Add tests for new behaviour. Fixtures set `store.get().automation = {}` so older expectations about manual
  parent statuses still hold; automation is tested explicitly.
- `tests/captures/*.lua` are screenshot scenarios for `tools/windows.py capture`; use them to check layout
  changes visually.

## Factorio API notes learned here

- No drag or mouse-down events; `on_gui_click` carries `button`, `shift`, `control`, `alt`.
- An empty tooltip reads back as `nil`; numeric parameters of localised strings read back as strings.
- Frame styles have no `vertical_spacing` (flows do).
- The mod's `on_load` replaces the `on_tick` handler; scenarios use `script.on_nth_tick`.
- Launching the Steam binary with a GUI needs `SteamAppId=427520` in the environment, otherwise Steam
  restarts the game without the command-line arguments.

## Upstream releases

Upstream sometimes publishes on the portal before pushing to GitHub. To merge a release: download it from
`https://mods.factorio.com/api/mods/todo-manager/full` (the download URL needs the player's
`service-username`/`service-token` from `%APPDATA%/Factorio/player-data.json` and a non-Python User-Agent;
never print or commit the token), verify its `sha1`, overlay the zip on a branch, commit it as
`chore(upstream): import <version>`, rebase or merge the fork work, run the tests. Upstream PRs from this
fork: Kardorio/todo#5 (icon picker) and #6 (reordering).
