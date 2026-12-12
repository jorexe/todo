local common = require("gui.common")
local tree = require("gui.task_tree")
local store = require("scripts.storage")
local mod_gui = require("mod-gui")
local tasks = require("scripts.task_manager")
local M = {}
local window_name = "todo_manager_window"
local button_text_width = 320
local separator = " › "
M.button_modes = {"icon", "next"}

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

local function place_button(buttons, kind)
  local button, index = buttons.todo_manager_open, nil
  if button and button.type == kind then return button end
  if button then index = button.get_index_in_parent() button.destroy() end
  return buttons.add{type = kind, name = "todo_manager_open", style = mod_gui.button_style,
    index = index, tags = common.tags("open")}
end

local function breadcrumb(chain)
  local first, last = chain[1].title, chain[#chain].title
  if #chain == 1 then return first end
  return first .. separator .. (#chain > 2 and "…" .. separator or "") .. last
end

local function full_path(chain)
  local titles = {}
  for index, task in ipairs(chain) do titles[index] = task.title end
  return table.concat(titles, separator)
end

local function chain_icon(chain)
  for index = #chain, 1, -1 do
    local target = chain[index].production
    local sprite = target and target.type .. "/" .. target.name
    if sprite and helpers.is_valid_sprite_path(sprite) then return sprite end
  end
  return "utility/list_view"
end

local function show_task(button, chain)
  local task = chain[#chain]
  button.caption = "[img=" .. chain_icon(chain) .. "] " .. breadcrumb(chain)
  button.tooltip = {"todo.top-button-tooltip", full_path(chain), {"todo.status-" .. task.status}, task.title}
  button.tags = common.tags("open", task.id)
  button.style.maximal_width = button_text_width
  button.style.left_padding, button.style.right_padding = 8, 8
end

function M.ensure_button(player)
  for _, name in ipairs({"todo_manager_open", "todo_manager_toggle_panel"}) do
    local old = player.gui.top[name]
    if old then old.destroy() end
  end
  local chain = store.player(player.index).top_button ~= "icon" and tasks.next_chain() or {}
  local button = place_button(mod_gui.get_button_flow(player), #chain > 0 and "button" or "sprite-button")
  if #chain > 0 then show_task(button, chain) return end
  button.sprite, button.tooltip, button.tags = "utility/list_view", {"todo.open"}, common.tags("open")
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
    local archive = store.player(player.index).archive_view == true
    local header = common.header(frame, {archive and "todo.archive-title" or "todo.title"})
    common.sprite(header, "new", "add", nil, {"todo.new-help"})
    common.sprite(header, "toggle_archive", "check_mark_white", nil,
      {archive and "todo.show-active" or "todo.show-archive"}).toggled = archive
    common.sprite(header, "toggle_panel", "track_button", nil, {"todo.toggle-panel"})
    common.sprite(header, "open_settings", "side_menu_menu_icon", nil, {"todo.settings"})
    common.sprite(header, "close", "close", nil, {"todo.close"})
    frame.add{type = "scroll-pane", name = "todo_tree", direction = "vertical"}
    frame.auto_center = true
  end
  M.render(player)
  player.opened = frame
end

function M.toggle_archive(player)
  local prefs = store.player(player.index)
  prefs.archive_view = not prefs.archive_view or nil
  M.close(player)
  M.open(player)
end

function M.is_window(element)
  return element and element.valid and element.name == window_name
end

return M
