local common = require("gui.common")
local M = {}
local window_name = "todo_manager_toast"
local width = 520
local text_width = 330
local top_offset = 64
local icons = {DONE = "utility/check_mark_green", IGNORED = "utility/close"}

M.duration = 600

function M.close(player)
  local frame = player.gui.screen[window_name]
  if frame then frame.destroy() end
end

local function text(parent, caption, color)
  local label = parent.add{type = "label", caption = caption}
  label.style.maximal_width = text_width
  if color then label.style.font_color = color end
  return label
end

local function summary(task, finished_subtasks)
  local title = common.icon_title(task.title, common.target_sprite(task))
  local extra = finished_subtasks > 0 and {"", " ", {"todo.toast-subtasks", finished_subtasks}} or ""
  return {"", {"todo.toast-" .. task.status, title}, extra}
end

local function place(player, frame)
  local scale = player.display_scale
  frame.location = {x = math.max(0, (player.display_resolution.width - width * scale) / 2), y = top_offset * scale}
end

function M.show(player, task, finished_subtasks, next_task)
  M.close(player)
  local frame = player.gui.screen.add{type = "frame", name = window_name, direction = "horizontal"}
  frame.style.width = width
  local body = frame.add{type = "flow", name = "todo_toast_body", direction = "horizontal", tags = {todo_header = true}}
  body.style.vertical_align = "center"
  body.style.horizontal_spacing = 8
  body.add{type = "sprite", sprite = icons[task.status]}
  local lines = body.add{type = "flow", direction = "vertical"}
  lines.style.vertical_spacing = 0
  text(lines, summary(task, finished_subtasks)).style.font = "default-bold"
  text(lines, next_task and {"todo.toast-next", common.icon_title(next_task.title, common.target_sprite(next_task))}
    or {"todo.toast-nothing-next"}, {r = 0.7, g = 0.7, b = 0.7})
  body.add{type = "empty-widget"}.style.horizontally_stretchable = true
  common.button(body, "undo_finish", {"todo.undo"}, task.id, {"todo.undo-help"})
  common.sprite(body, "close_toast", "close", nil, {"todo.toast-dismiss"})
  place(player, frame)
end

return M
