local common = require("gui.common")
local tree = require("gui.task_tree")
local store = require("scripts.storage")
local mod_gui = require("mod-gui")
local tasks = require("scripts.task_manager")
local filter = require("scripts.task_filter")
local locations = require("scripts.location_manager")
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

local function closest_sprite(chain, first)
  for index = #chain, first, -1 do
    local sprite = common.target_sprite(chain[index])
    if sprite then return sprite end
  end
end

local function breadcrumb(chain)
  local root = common.icon_title(chain[1].title, common.target_sprite(chain[1]))
  if #chain == 1 then return root end
  local leaf = common.icon_title(chain[#chain].title, closest_sprite(chain, 2))
  return root .. separator .. (#chain > 2 and "…" .. separator or "") .. leaf
end

local function button_caption(chain)
  local caption = breadcrumb(chain)
  if caption:find("^%s*%[") then return caption end
  return "[img=utility/list_view] " .. caption
end

local function full_path(chain)
  local titles = {}
  for index, task in ipairs(chain) do titles[index] = task.title end
  return table.concat(titles, separator)
end

local function show_task(button, chain)
  local task = chain[#chain]
  button.caption = button_caption(chain)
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
  local chain = store.player(player.index).top_button ~= "icon" and tasks.next_chain(filter.planet_hidden(player)) or {}
  local button = place_button(mod_gui.get_button_flow(player), #chain > 0 and "button" or "sprite-button")
  if #chain > 0 then show_task(button, chain) return end
  button.sprite, button.tooltip, button.tags = "utility/list_view", {"todo.open"}, common.tags("open")
end

function M.close(player)
  local frame = player.gui.screen[window_name]
  if frame then frame.destroy() end
  store.player(player.index).moving_id = nil
end

local function planet_options(player)
  local values = {"all", "current"}
  local items = {{"todo.planet-all"}, {"todo.planet-current", locations.surface_name(player.surface)}}
  for _, surface in ipairs(locations.planets()) do
    values[#values + 1] = surface.index
    items[#items + 1] = locations.surface_name(surface)
  end
  return values, items
end

local function refresh_toolbar(toolbar, player)
  local values, items = planet_options(player)
  local current, selected = store.player(player.index).planet_filter or "all", 1
  for index, value in ipairs(values) do if value == current then selected = index end end
  local planets = toolbar.todo_planet
  planets.items = items
  planets.selected_index = selected
  planets.tags = {todo_action = "planet_filter", values = values}
  planets.visible = #values > 3 or current ~= "all"
end

local function finished_count()
  local count = 0
  for _, task in pairs(store.get().tasks) do if tasks.finished(task) then count = count + 1 end end
  return count
end

local function refresh_archive_button(frame, player)
  local button = frame.children[1].todo_toggle_archive
  if not button then return end
  button.caption = store.player(player.index).archive_view and {"todo.back-to-list"}
    or {"todo.archive-button", finished_count()}
end

local function build_toolbar(frame, player)
  local toolbar = frame.add{type = "flow", name = "todo_toolbar", direction = "horizontal"}
  toolbar.style.vertical_align = "center"
  local icon = toolbar.add{type = "sprite", sprite = "utility/search", tooltip = {"todo.search-help"}}
  icon.style.size = {common.button_size, common.button_size}
  icon.style.stretch_image_to_widget_size = true
  local search = toolbar.add{type = "textfield", name = "todo_search", text = store.player(player.index).search or "",
    tooltip = {"todo.search-help"}, tags = {todo_action = "search"}}
  search.style.width = 240
  common.sprite(toolbar, "clear_search", "close", nil, {"todo.search-clear"})
  toolbar.add{type = "empty-widget"}.style.horizontally_stretchable = true
  toolbar.add{type = "drop-down", name = "todo_planet", tooltip = {"todo.planet-help"}}
end

function M.render(player)
  local frame = player.gui.screen[window_name]
  if frame then
    if not frame.todo_tree or not frame.todo_toolbar then
      M.close(player)
      M.open(player)
      return
    end
    refresh_toolbar(frame.todo_toolbar, player)
    refresh_archive_button(frame, player)
    M.resize(player)
  end
end

function M.focus_search(player)
  local frame = player.gui.screen[window_name]
  local search = frame and frame.todo_toolbar and frame.todo_toolbar.todo_search
  if not search then return false end
  search.focus()
  search.select_all()
  return true
end

function M.clear_search(player)
  store.player(player.index).search = nil
  local frame = player.gui.screen[window_name]
  if frame and frame.todo_toolbar then frame.todo_toolbar.todo_search.text = "" end
  M.render(player)
end

function M.open(player)
  local frame = player.gui.screen[window_name]
  if frame and not frame.todo_tree then M.close(player) frame = nil end
  if not frame then
    frame = player.gui.screen.add{type = "frame", name = window_name, direction = "vertical"}
    local archive = store.player(player.index).archive_view == true
    local header = common.header(frame, {archive and "todo.archive-title" or "todo.title"})
    common.sprite(header, "new", "add", nil, {"todo.new-help"})
    local archive_button = common.button(header, "toggle_archive", "", nil,
      {archive and "todo.show-active" or "todo.show-archive"})
    archive_button.style.height = common.button_size
    archive_button.style.padding = {0, 8}
    archive_button.style.font = "default-semibold"
    archive_button.toggled = archive
    common.sprite(header, "open_settings", "todo-planner-settings", nil, {"todo.settings"})
    common.sprite(header, "close", "close", nil, {"todo.close"})
    build_toolbar(frame, player)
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
