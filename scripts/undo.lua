local store = require("scripts.storage")
local tasks = require("scripts.task_manager")
local M = {}

local function pinned_by(id)
  local players = {}
  for index, prefs in pairs(store.get().players) do
    if prefs.pinned[id] then players[#players + 1] = index end
  end
  return players
end

local function entry(task)
  return {id = task.id, status = task.status, pinned_by = pinned_by(task.id)}
end

-- Ordered so that every task is restored after its subtasks and before its ancestors:
-- parent automation triggered by a restored subtask is then overwritten by the saved parent status.
function M.capture(id)
  local branch, snapshot = tasks.tree({}, {id}), {}
  for index = #branch, 1, -1 do snapshot[#snapshot + 1] = entry(branch[index].task) end
  local task = tasks.get(id)
  local parent = task and task.parent_id and tasks.get(task.parent_id)
  while parent do
    snapshot[#snapshot + 1] = entry(parent)
    parent = parent.parent_id and tasks.get(parent.parent_id)
  end
  return snapshot
end

local function restore_pins(saved)
  local task = tasks.get(saved.id)
  if not task or tasks.finished(task) then return end
  for _, index in ipairs(saved.pinned_by) do
    local prefs = store.get().players[index]
    if prefs then prefs.pinned[saved.id] = true end
  end
end

function M.restore(snapshot)
  for _, saved in ipairs(snapshot) do
    local task = tasks.get(saved.id)
    if task and task.status ~= saved.status then tasks.update(task.id, {status = saved.status}) end
  end
  for _, saved in ipairs(snapshot) do restore_pins(saved) end
end

return M
