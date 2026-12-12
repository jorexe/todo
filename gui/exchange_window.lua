local common = require("gui.common")
local tasks = require("scripts.task_manager")
local exchange = require("scripts.exchange")
local M = {}
local window_name = "todo_manager_exchange"
local text_width = 460

function M.close(player)
  local frame = player.gui.screen[window_name]
  if frame then frame.destroy() end
end

function M.is_window(element)
  return element and element.valid and element.name == window_name
end

local function create(player, caption)
  M.close(player)
  local frame = player.gui.screen.add{type = "frame", name = window_name, direction = "vertical"}
  local header = common.header(frame, caption)
  common.sprite(header, "close_exchange", "close", nil, {"todo.close"})
  local body = frame.add{type = "frame", name = "todo_exchange_body", direction = "vertical", style = "inside_shallow_frame"}
  body.style.padding = 12
  frame.auto_center = true
  return frame, body
end

local function note(body, caption)
  local label = body.add{type = "label", caption = caption}
  label.style.single_line = false
  label.style.maximal_width = text_width
  return label
end

local function text_box(body, text)
  local box = body.add{type = "text-box", name = "todo_exchange_text", text = text or ""}
  box.word_wrap = true
  box.style.width = text_width
  box.style.height = 160
  return box
end

function M.refresh_export(player)
  local frame = player.gui.screen[window_name]
  local body = frame and frame.todo_exchange_body
  if not body or not body.todo_export_scope then return end
  local scope = body.todo_export_scope
  local text, count = exchange.export(scope.tags.values[scope.selected_index] or nil)
  body.todo_exchange_text.text = text
  body.todo_exchange_text.select_all()
  body.todo_exchange_text.focus()
  body.todo_exchange_count.caption = {"todo.export-count", count}
end

function M.open_export(player)
  local frame, body = create(player, {"todo.export-title"})
  local values, items = {false}, {{"todo.export-all"}}
  for _, root in ipairs(tasks.children(nil)) do
    values[#values + 1] = root.id
    items[#items + 1] = root.title
  end
  body.add{type = "drop-down", name = "todo_export_scope", items = items, selected_index = 1,
    tags = {todo_action = "export_scope", values = values}}.style.width = text_width
  text_box(body, "").read_only = true
  body.add{type = "label", name = "todo_exchange_count"}
  note(body, {"todo.export-help"})
  M.refresh_export(player)
  player.opened = frame
end

function M.open_import(player)
  local frame, body = create(player, {"todo.import-title"})
  note(body, {"todo.import-help"})
  text_box(body).focus()
  body.add{type = "checkbox", name = "todo_import_reset", caption = {"todo.import-reset"}, state = false,
    tooltip = {"todo.import-reset-help"}}
  local confirm = common.button(body, "confirm_import", {"todo.import"})
  confirm.style = "confirm_button"
  local error_label = note(body, "")
  error_label.name = "todo_exchange_error"
  error_label.style.font_color = {r = 1, g = 0.35, b = 0.25}
  player.opened = frame
end

function M.import(player)
  local frame = player.gui.screen[window_name]
  local body = frame and frame.todo_exchange_body
  if not body or not body.todo_import_reset then return nil end
  local result, err = exchange.import(body.todo_exchange_text.text, player, body.todo_import_reset.state)
  if not result then body.todo_exchange_error.caption = {"todo.error-" .. err} return nil end
  M.close(player)
  player.print({"todo.imported", result.created, result.skipped, result.dropped_goals})
  return result
end

return M
