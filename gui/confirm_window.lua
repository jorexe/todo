local common = require("gui.common")
local tasks = require("scripts.task_manager")
local M = {}
local window_name = "todo_manager_confirm"
local listed_subtasks = 8

function M.close(player)
  local frame = player.gui.screen[window_name]
  if frame then frame.destroy() end
end

function M.is_window(element)
  return element and element.valid and element.name == window_name
end

local function list_open(body, open)
  for index = 1, math.min(#open, listed_subtasks) do
    body.add{type = "label", caption = {"", "• ", open[index].title}}.style.maximal_width = 400
  end
  if #open > listed_subtasks then body.add{type = "label", caption = {"todo.finish-more", #open - listed_subtasks}} end
end

local function key(base, status)
  return status == "IGNORED" and base .. "-ignored" or base
end

function M.open(player, task, origin, status)
  M.close(player)
  local open = tasks.open_descendants(task.id)
  local frame = player.gui.screen.add{type = "frame", name = window_name, direction = "vertical",
    tags = {task_id = task.id, revision = task.revision, origin = origin or false, status = status}}
  local header = common.header(frame, {"todo.finish-title"})
  common.sprite(header, "cancel_finish", "close", nil, {"todo.cancel"})
  local body = frame.add{type = "frame", name = "todo_confirm_body", direction = "vertical", style = "inside_shallow_frame"}
  body.style.padding = 12
  local warning = body.add{type = "label", caption = {key("todo.finish-warning", status), task.title, #open}}
  warning.style.single_line = false
  warning.style.maximal_width = 400
  list_open(body, open)
  local actions = frame.add{type = "flow", name = "todo_confirm_actions", direction = "horizontal"}
  actions.style.top_margin = 8
  common.button(actions, "cancel_finish", {"todo.cancel"}).style = "back_button"
  actions.add{type = "empty-widget"}.style.horizontally_stretchable = true
  common.button(actions, "confirm_finish", {key("todo.finish-all", status), #open + 1}, task.id).style = "confirm_button"
  frame.auto_center = true
  player.opened = frame
end

function M.confirm(player)
  local frame = player.gui.screen[window_name]
  if not frame then return nil end
  local tags = frame.tags
  M.close(player)
  return tasks.finish_branch(tags.task_id, tags.status, tags.revision)
end

function M.task_id(player)
  local frame = player.gui.screen[window_name]
  return frame and frame.tags.task_id or nil
end

function M.origin(player)
  local frame = player.gui.screen[window_name]
  return frame and frame.tags.origin or nil
end

return M
