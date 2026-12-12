local common = require("gui.common")
local tree = require("gui.task_tree")
local store = require("scripts.storage")
local mod_gui = require("mod-gui")
local tasks = require("scripts.task_manager")
local M = {}
local window_name = "todo_manager_window"
local button_text_width = 320
M.button_modes = {"icon", "current", "last"}

function M.resize(player)
  local frame = player.gui.screen[window_name]
  if not frame then return end
  local width = math.max(300, math.min(740, player.display_resolution.width / player.display_scale - 64))
  local height = math.max(100, math.min(440, player.display_resolution.height / player.display_scale - 150))
  local list = frame.todo_tree
  list.style.width = width
  list.style.maximal_height = height
  list.style.minimal_height = 64
  tree.render(list, player, false)
end

local function button_task(mode)
  if mode == "current" then return tasks.current() end
  if mode == "last" then return tasks.latest_open() end
end

local function place_button(buttons, kind)
  local button, index = buttons.todo_manager_open, nil
  if button and button.type == kind then return button end
  if button then index = button.get_index_in_parent() button.destroy() end
  return buttons.add{type = kind, name = "todo_manager_open", style = mod_gui.button_style,
    index = index, tags = common.tags("open")}
end

local function show_task(button, task)
  button.caption = "[img=utility/list_view] " .. task.title
  button.tooltip = {"", task.title, "\n", {"todo.status-" .. task.status}, "\n", {"todo.open"}}
  button.style.maximal_width = button_text_width
  button.style.left_padding, button.style.right_padding = 8, 8
end

function M.ensure_button(player)
  for _, name in ipairs({"todo_manager_open", "todo_manager_toggle_panel"}) do
    local old = player.gui.top[name]
    if old then old.destroy() end
  end
  local task = button_task(store.player(player.index).top_button)
  local button = place_button(mod_gui.get_button_flow(player), task and "button" or "sprite-button")
  if task then show_task(button, task) return end
  button.sprite, button.tooltip = "utility/list_view", {"todo.open"}
end

function M.close(player)
  local frame = player.gui.screen[window_name]
  if frame then frame.destroy() end
  store.player(player.index).moving_id = nil
end

function M.render(player)
  local frame = player.gui.screen[window_name]
  if frame then
    if not frame.todo_tree then
      M.close(player)
      M.open(player)
      return
    end
    M.resize(player)
  end
end

function M.open(player)
  local frame = player.gui.screen[window_name]
  if frame and not frame.todo_tree then M.close(player) frame = nil end
  if not frame then
    frame = player.gui.screen.add{type = "frame", name = window_name, direction = "vertical"}
    local header = common.header(frame, {"todo.title"})
    common.sprite(header, "new", "add", nil, {"todo.new-help"})
    common.sprite(header, "toggle_panel", "track_button", nil, {"todo.toggle-panel"})
    common.sprite(header, "open_settings", "side_menu_menu_icon", nil, {"todo.settings"})
    common.sprite(header, "close", "close", nil, {"todo.close"})
    frame.add{type = "scroll-pane", name = "todo_tree", direction = "vertical"}
    frame.auto_center = true
  end
  M.render(player)
  player.opened = frame
end

function M.is_window(element)
  return element and element.valid and element.name == window_name
end

return M
