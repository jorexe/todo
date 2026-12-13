local common = require("gui.common")
local store = require("scripts.storage")
local panel = require("gui.compact_panel")
local window = require("gui.main_window")
local M = {}

function M.close(player)
  local frame = player.gui.screen.todo_manager_settings
  if frame then frame.destroy() end
end

function M.open(player)
  M.close(player)
  local prefs = store.player(player.index)
  local frame = player.gui.screen.add{type = "frame", name = "todo_manager_settings", direction = "vertical"}
  local header = common.header(frame, {"todo.settings"})
  common.sprite(header, "close_settings", "close", nil, {"todo.close"})
  local body = frame.add{type = "frame", name = "todo_settings_body", direction = "vertical", style = "inside_shallow_frame"}
  body.style.padding = 16
  body.add{type = "label", caption = {"todo.panel-settings"}, style = "heading_2_label"}
  body.add{type = "checkbox", name = "todo_panel_visible", caption = {"todo.toggle-panel"}, state = prefs.panel_visible,
    tags = {todo_action = "settings_panel_visible"}}
  body.add{type = "checkbox", name = "todo_panel_locked", caption = {"todo.lock-panel"}, state = prefs.panel_locked == true,
    tooltip = {"todo.lock-panel-help"}, tags = {todo_action = "settings_panel_locked"}}
  body.add{type = "label", caption = {"todo.panel-width"}}
  local maximum = math.max(300, math.floor(player.display_resolution.width / player.display_scale - 48))
  local width = math.max(300, math.min(prefs.panel_width or 380, maximum))
  local slider = body.add{type = "slider", name = "todo_panel_width", minimum_value = 300, maximum_value = math.max(301, maximum),
    value = width, value_step = 1, tags = {todo_action = "settings_panel_width"}}
  slider.style.width = 300
  slider.enabled = maximum > 300
  body.add{type = "label", name = "todo_width_value", caption = tostring(width)}
  body.add{type = "label", caption = {"todo.top-button"}, style = "heading_2_label", tooltip = {"todo.top-button-help"}}
  local items, selected, current = {}, 1, prefs.top_button == "icon" and "icon" or "next"
  for index, mode in ipairs(window.button_modes) do
    items[index] = {"todo.top-button-" .. mode}
    if mode == current then selected = index end
  end
  body.add{type = "drop-down", name = "todo_top_button", items = items, selected_index = selected,
    tooltip = {"todo.top-button-help"}, tags = {todo_action = "settings_top_button"}}
  local automation = store.get().automation
  body.add{type = "label", caption = {"todo.automation"}, style = "heading_2_label", tooltip = {"todo.automation-help"}}
  body.add{type = "checkbox", name = "todo_parents_progress", caption = {"todo.automation-progress"},
    tooltip = {"todo.automation-progress-help"}, state = automation.parents_progress == true,
    tags = {todo_action = "settings_parents_progress"}}
  body.add{type = "checkbox", name = "todo_parents_done", caption = {"todo.automation-done"},
    tooltip = {"todo.automation-done-help"}, state = automation.parents_done == true,
    tags = {todo_action = "settings_parents_done"}}
  body.add{type = "label", caption = {"todo.exchange"}, style = "heading_2_label"}
  local exchange = body.add{type = "flow", name = "todo_exchange_buttons", direction = "horizontal"}
  common.button(exchange, "open_export", {"todo.export-title"}, nil, {"todo.export-help"})
  common.button(exchange, "open_import", {"todo.import-title"}, nil, {"todo.import-help"})
  frame.auto_center = true
  player.opened = frame
end

function M.changed(player, element)
  local prefs = store.player(player.index)
  if element.tags.todo_action == "settings_panel_visible" then
    prefs.panel_visible = element.state
    panel.render(player)
  elseif element.tags.todo_action == "settings_panel_locked" then
    prefs.panel_locked = element.state or nil
    panel.render(player)
  elseif element.tags.todo_action == "settings_panel_width" then
    local value = math.floor(element.slider_value)
    local maximum = math.max(300, math.floor(player.display_resolution.width / player.display_scale - 48))
    prefs.panel_width = math.max(300, math.min(value, maximum))
    panel.resized(player)
    element.parent.todo_width_value.caption = tostring(prefs.panel_width)
  elseif element.tags.todo_action == "settings_parents_progress" then
    store.get().automation.parents_progress = element.state
  elseif element.tags.todo_action == "settings_parents_done" then
    store.get().automation.parents_done = element.state
  elseif element.tags.todo_action == "settings_top_button" then
    prefs.top_button = window.button_modes[element.selected_index]
    window.ensure_button(player)
  end
end

return M
