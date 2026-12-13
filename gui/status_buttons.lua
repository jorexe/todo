local common = require("gui.common")
local M = {}
local sprites = {IN_PROGRESS = "utility/play", DONE = "utility/check_mark", IGNORED = "utility/close_black"}

M.all = {"IN_PROGRESS", "DONE", "IGNORED"}
M.active = {"IN_PROGRESS", "DONE"}

function M.add(parent, id, statuses, size, action)
  size = size or common.button_size
  local flow = parent.add{type = "flow", name = "todo_status", direction = "horizontal"}
  flow.style.horizontal_spacing = 0
  flow.style.width = #statuses * size
  for _, status in ipairs(statuses) do
    local button = flow.add{type = "sprite-button", name = "todo_status_" .. status, sprite = sprites[status],
      style = "tool_button", tags = {todo_action = action or "set_status", task_id = id, status = status}}
    button.style.size = {size, size}
    button.style.padding = 2
  end
  return flow
end

function M.refresh(flow, task)
  for _, button in ipairs(flow.children) do
    local status = button.tags.status
    button.toggled = task.status == status
    button.tooltip = task.status == status and {"todo.status-unset", {"todo.status-" .. status}}
      or {"todo.status-set-" .. status}
  end
end

return M
