# Todo Planner

Based on [Todo Manager](https://mods.factorio.com/mod/todo-manager) by Kardorio, with status buttons, undo, an archive,
search, a next-task button, export/import and many smaller improvements.
Todo Planner cannot be enabled together with Todo Manager.

## Why another todo list?

Because planning your factory should be quick, even when you are browsing hundreds
of unfamiliar items and fluids.

**See a component you need? Turn its icon into a task.** Hover an item, fluid or
recipe icon and press **Ctrl + Shift + left-click**. It works wherever Factorio
exposes a hovered prototype, including either panel of Factoriopedia, your inventory
and mod interfaces. The task opens with the component already selected and its
localized name filled in. Add a note if needed, then save — no need to type the
component's name by hand. The shortcut is configurable in Factorio's controls.

**Need to remember something right here? Type `/todo Build a new station`.**
The task is created immediately with your current position and surface, and pinned
to your pinned tasks panel. Keep building and come back to that exact spot later.

From there, organize your goals into subtasks and explore their recipe ingredients
one step at a time, while you stay in charge of your factory.

## Plan while you play

- Create a task with `/todo Build a new station`. Your current position and surface are saved automatically.
- Organize goals into tasks and subtasks, with notes, priorities and statuses.
- Change a status in one click with the ▶ In progress, ✔ Done and ✖ Ignore buttons. Marked something done by mistake? The message that appears has an **Undo** button.
- The top bar button always shows your next unfinished task. Right-click it, or press **Ctrl + Shift + D**, when it is done.
- Finished tasks move to an **Archive**, where they can be reopened. Finishing a task with open subtasks asks before finishing them too.
- **Search** your tasks (Ctrl + F) and filter goals by planet or space platform.
- Pin individual tasks in the pinned tasks panel, with cards, hierarchy and progress. Pinning a parent does not pin its children.
- Click a pinned task's title or icon to open it, including plain notes without an associated item.
- The editor lists every subtask, finished ones included, and takes you back to the parent when you are done.
- Preview a saved location and jump to it on the map.
- When deleting a task, choose whether to keep its subtasks or remove the entire branch.

![Marking a task done, with the next task and an Undo button](https://raw.githubusercontent.com/jorexe/todo/chore/fork-main/docs/images/undo.png)

## Turn recipes into next steps

Choose an item, fluid or recipe using Factorio's native selector and search.
Inspect its ingredients and add only the components you need as subtasks.
Expand each branch when you are ready: no entire production chain is generated automatically.

Alternative recipes remain your choice. Unresearched recipes appear in red and can
be hidden. A book button opens the selected recipe in Factoriopedia.

Quantities are theoretical; machines, productivity bonuses and factory balancing
are not simulated. Parents can follow their subtasks automatically (In progress, and optionally Done) through the map-wide automation settings.

![Task editor with location preview and recipe ingredients](https://raw.githubusercontent.com/jorexe/todo/chore/fork-main/docs/images/editor.png)

## Your save keeps your plan

Tasks and preferences are stored inside the save and travel with it between computers.
Tasks are shared between players; pins and the panel settings are personal.
**Export** all tasks, or one goal, as a string to reuse a plan in another save.

![Task management with grouped goals and nested subtasks](https://raw.githubusercontent.com/jorexe/todo/chore/fork-main/docs/images/management.png)

- Requires **Factorio 2.1**.
- English and French interfaces.
- No required content mod, Todo List dependency or external service.
- Reads recipes and ingredients from the prototypes of installed mods.
- MIT license. Original mod by Kardorio, Todo Planner by jorexe.
