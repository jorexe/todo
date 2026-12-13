data:extend{{
  type = "custom-input",
  name = "todo-planner-add-target",
  key_sequence = "CONTROL + SHIFT + mouse-button-1",
  consuming = "none",
  include_selected_prototype = true
}, {
  type = "custom-input",
  name = "todo-planner-focus-search",
  key_sequence = "",
  linked_game_control = "focus-search",
  consuming = "none"
}, {
  type = "custom-input",
  name = "todo-planner-finish-next",
  key_sequence = "CONTROL + SHIFT + D",
  consuming = "none"
}, {
  type = "shortcut",
  name = "todo-planner-new-task",
  action = "lua",
  associated_control_input = "todo-planner-add-target",
  localised_name = {"todo.new"},
  icon = "__core__/graphics/icons/mip/list-view.png",
  icon_size = 32,
  small_icon = "__core__/graphics/icons/mip/list-view.png",
  small_icon_size = 32
}, {
  type = "sprite",
  name = "todo-planner-reorder",
  flags = {"gui-icon"},
  filename = "__todo-planner__/graphics/reorder.png",
  size = 64,
  scale = 0.25
}}

-- The side menu glyphs fill only the middle of their 64 px tile and are drawn light for dark buttons:
-- crop them to the glyph so they read at button size, and darken the ones used on light tool buttons.
local dark = {r = 0.13, g = 0.13, b = 0.13}

local function side_menu_icon(name, row, tint)
  return {type = "sprite", name = name, filename = "__core__/graphics/side-menu-buttons.png", priority = "high",
    x = 14, y = row * 64 + 14, size = 36, scale = 0.5, tint = tint, flags = {"gui-icon"}}
end

data:extend{
  side_menu_icon("todo-planner-settings", 6),
  side_menu_icon("todo-planner-factoriopedia", 10, dark),
  side_menu_icon("todo-planner-locked-recipes", 11, dark)
}
