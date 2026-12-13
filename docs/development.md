# Development and distribution

## Commands

```sh
./build.sh check
FACTORIO_BIN=/path/to/standalone-factorio/bin/x64/factorio ./build.sh test
./build.sh package
./build.sh clean
```

`check` compiles the Lua files with `liblua5.2.so.0` and checks the French and
English translations. No external Python package is required.
`test` runs the Python build tests and the scenarios in a standalone Factorio 2.1
engine. Steam engines are rejected.

`package` produces `dist/todo-planner_<version>.zip` from `info.json`.
The archive contains only the mod, its documentation, its license and its changelog;
the tests and their prototypes are not shipped. `clean` removes this mod's archives
from `dist/`. The folder stays ignored by Git.

## Development link

```sh
./build.sh devlink --mods-dir ~/.factorio/mods
./build.sh unlink --mods-dir ~/.factorio/mods
```

The link points to the sources. Existing archives of the same mod are moved to
`.todo-planner-backups` inside the mods folder. No real folder or link to another
project is overwritten. `unlink` only removes this project's link.
Restart the game after a prototype change; reloading scripts is not enough.

## Visual checks

```sh
FACTORIO_GUI_BIN=/path/to/standalone-factorio/bin/x64/factorio python3 tests/visual.py
FACTORIO_GUI_BIN=/path/to/standalone-factorio/bin/x64/factorio python3 tests/factopedia_native.py
```

The visual scenario uses off-screen rendering; the native gesture scenario uses
Xvfb and `xdotool`. Both use a temporary profile and the standalone engine, without
opening Steam or the player's saves. `XVFB_BIN` selects the Xvfb executable for the
native gesture test.
Screenshots and logs are written to `tests/visual-output/`, which is ignored by Git.
Set `TODO_VISUAL_LOCALE=en` to produce screenshots in English; the visual scenario
uses French by default. The portal screenshots in `docs/images/` (`management`,
`editor`, `undo`) come from `python -I tools/windows.py capture tests/captures/status_and_subtasks.lua`
(`status-list`, `status-editor`, `status-undo`), cropped to 1280 × 868 to drop the cutscene hint.

The engine tests cover save/reload, schema 1 and 2 migrations, deep trees, statuses,
per-player pins, edit conflicts, deleted surfaces, alternative recipes and test
prototypes. The native scenario exercises hovering and Ctrl + Shift + click in the
inventory and both Factoriopedia panels, as well as the Shift-only native gesture,
a click on a note title in the pinned tasks panel, and cancelling deletion with Escape without
losing the draft.
No pre-commit hook or coverage measurement is configured.
Multiplayer with several simultaneous clients is not covered by these scenarios.

## Architecture and persistence

`control.lua` registers events; `scripts/runtime.lua` dispatches them.
The `scripts/` modules handle tasks, production, recipes, locations and asynchronous
title translations. `gui/` builds the native windows.
`integrations/factopedia.lua` stays independent of the task model.

Data lives in `storage.todo_manager`, at schema 3. Tasks keep their `parent_id` and
`order`; relationships are rebuilt without Lua recursion. Pins and preferences are
indexed by player. Migrations never modify `storage` during `on_load`. A separate GUI
revision rebuilds outdated windows.

The Factoriopedia integration uses the hovered prototype passed to a `custom-input`.
It does not read the active page and injects no button into the game's interface.
The recipe is only known directly when the hovered prototype is a recipe.

## Preparing a release

1. Update the version in `info.json`, and the version and date of the top `changelog.txt` entry.
2. Run the checks and review the screenshots.
3. Build the archive with `./build.sh package` and check its contents. `docs/` stays out of the archive:
   the portal page loads its screenshots from GitHub.
4. Use `docs/mod-portal.md` as the English portal description. The screenshots use direct GitHub URLs on `main` of https://github.com/jorexe/todo-planner: check that they are reachable before publishing.

`thumbnail.png` is the 144 × 144 thumbnail included in the mod. Its original is
`docs/images/portal-icon.png` (1024 × 1024). It was generated with Gemini from
vanilla item icons as a style reference, then downscaled. Prompt: a dark riveted
metal planning board with three rows, each starting with an amber check button (two
lit, one dark) and a grey bar, an amber pin in the top-right corner, in the style of
Factorio item icons, readable at 144 × 144, no text or logo.

Building and merging in Git publish nothing to the portal.
