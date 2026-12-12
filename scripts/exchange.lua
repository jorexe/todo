local tasks = require("scripts.task_manager")
local M = {}
local prefix = "TODO1"
local version = 1
local max_length = 4000000
local max_tasks = 5000
local max_title = 1000
local max_description = 20000
local statuses = {TODO = true, IN_PROGRESS = true, DONE = true, IGNORED = true}

local function finite(value)
  return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function surface_name(index)
  local surface = index and game.surfaces[index]
  return surface and surface.name or nil
end

local function serialize(task, exported)
  local value = task.production
  return {
    key = task.id, parent = exported[task.parent_id] and task.parent_id or nil,
    title = task.title, description = task.description, status = task.status, priority = task.priority,
    production = value and {type = value.type, name = value.name, recipe = value.recipe, quantity = value.quantity} or nil,
    location = task.position and surface_name(task.surface_index)
      and {surface = surface_name(task.surface_index), x = task.position.x, y = task.position.y} or nil,
    planet = surface_name(task.surface_scope)
  }
end

function M.export(root_id)
  local entries = tasks.tree({}, root_id and {root_id} or nil)
  local exported, list = {}, {}
  for _, entry in ipairs(entries) do exported[entry.task.id] = true end
  for _, entry in ipairs(entries) do list[#list + 1] = serialize(entry.task, exported) end
  return prefix .. helpers.encode_string(helpers.table_to_json{version = version, tasks = list}), #list
end

local function decode(text)
  if type(text) ~= "string" then return nil end
  text = text:gsub("%s", "")
  if #text > max_length or text:sub(1, #prefix) ~= prefix then return nil end
  local ok, data = pcall(function()
    local json = helpers.decode_string(text:sub(#prefix + 1))
    return json and helpers.json_to_table(json)
  end)
  if not ok or type(data) ~= "table" or data.version ~= version or type(data.tasks) ~= "table" then return nil end
  if #data.tasks == 0 or #data.tasks > max_tasks then return nil end
  return data.tasks
end

local function location_changes(entry, changes)
  local location = entry.location
  local surface = type(location) == "table" and type(location.surface) == "string" and game.get_surface(location.surface)
  if surface and finite(location.x) and finite(location.y) then
    changes.position, changes.surface_index = {x = location.x, y = location.y}, surface.index
  end
  local planet = type(entry.planet) == "string" and game.get_surface(entry.planet)
  changes.surface_scope = planet and planet.index or false
end

local function production_changes(entry, changes)
  local value = entry.production
  if type(value) ~= "table" then return end
  changes.production = {type = value.type, name = value.name, recipe = value.recipe, quantity = value.quantity}
end

local function entry_changes(entry, reset)
  if type(entry) ~= "table" or type(entry.title) ~= "string" then return nil end
  local priority = entry.priority
  local changes = {
    description = type(entry.description) == "string" and entry.description:sub(1, max_description) or "",
    status = not reset and statuses[entry.status] and entry.status or "TODO",
    priority = finite(priority) and priority % 1 == 0 and priority >= 0 and priority <= 3 and priority or 0
  }
  location_changes(entry, changes)
  production_changes(entry, changes)
  return changes
end

local function create(entry, changes, parent_id, player, result)
  local title = entry.title:sub(1, max_title)
  local task = tasks.create(title, player, game.tick, parent_id, false, changes)
  if task or not changes.production then return task end
  changes.production = nil
  task = tasks.create(title, player, game.tick, parent_id, false, changes)
  if task then result.dropped_goals = result.dropped_goals + 1 end
  return task
end

function M.import(text, player, reset)
  local entries = decode(text)
  if not entries then return nil, "import_invalid" end
  local ids, result = {}, {created = 0, skipped = 0, dropped_goals = 0}
  for _, entry in ipairs(entries) do
    local changes = entry_changes(entry, reset)
    local parent_id = changes and entry.parent ~= nil and ids[entry.parent] or nil
    local task = changes and (entry.parent == nil or parent_id) and create(entry, changes, parent_id, player, result)
    if task then
      if entry.key ~= nil then ids[entry.key] = task.id end
      result.created = result.created + 1
    else
      result.skipped = result.skipped + 1
    end
  end
  return result
end

return M
