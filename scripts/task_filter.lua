local store = require("scripts.storage")
local tasks = require("scripts.task_manager")
local M = {}

function M.scope(task)
  local index = task.surface_scope or task.surface_index
  return index and game.surfaces[index] and index or nil
end

function M.surface(player)
  local filter = store.player(player.index).planet_filter
  if filter == "current" then return player.surface.index end
  if type(filter) == "number" and game.surfaces[filter] then return filter end
end

function M.query(player)
  local text = store.player(player.index).search or ""
  return text:match("^%s*(.-)%s*$"):lower()
end

local function root_of(task)
  local seen = {}
  while task.parent_id and not seen[task.id] do
    seen[task.id] = true
    local parent = tasks.get(task.parent_id)
    if not parent then break end
    task = parent
  end
  return task
end

local function matches(task, query)
  return task.title:lower():find(query, 1, true) ~= nil or task.description:lower():find(query, 1, true) ~= nil
end

local function with_ancestors(query)
  local shown = {}
  for _, task in pairs(store.get().tasks) do
    if matches(task, query) then
      local current = task
      while current and not shown[current.id] do
        shown[current.id] = true
        current = current.parent_id and tasks.get(current.parent_id)
      end
    end
  end
  return shown
end

function M.planet_hidden(player)
  local surface = M.surface(player)
  if not surface then return nil end
  return function(task)
    local scope = M.scope(root_of(task))
    return scope ~= nil and scope ~= surface
  end
end

function M.hidden(player)
  local query, off_planet = M.query(player), M.planet_hidden(player)
  local shown = query ~= "" and with_ancestors(query) or nil
  if not shown and not off_planet then return nil end
  return function(task)
    return (shown ~= nil and not shown[task.id]) or (off_planet ~= nil and off_planet(task))
  end
end

function M.searching(player)
  return M.query(player) ~= ""
end

return M
