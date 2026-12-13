data:extend{{
  type = "custom-input",
  name = "todo-manager-add-target",
  key_sequence = "CONTROL + SHIFT + mouse-button-1",
  consuming = "none",
  include_selected_prototype = true
}, {
  type = "custom-input",
  name = "todo-manager-focus-search",
  key_sequence = "",
  linked_game_control = "focus-search",
  consuming = "none"
}, {
  type = "custom-input",
  name = "todo-manager-finish-next",
  key_sequence = "CONTROL + SHIFT + D",
  consuming = "none"
}, {
  type = "shortcut",
  name = "todo-manager-new-task",
  action = "lua",
  associated_control_input = "todo-manager-add-target",
  localised_name = {"todo.new"},
  icon = "__core__/graphics/icons/mip/list-view.png",
  icon_size = 32,
  small_icon = "__core__/graphics/icons/mip/list-view.png",
  small_icon_size = 32
}, {
  type = "sprite",
  name = "todo-manager-reorder",
  flags = {"gui-icon"},
  filename = "__todo-manager__/graphics/reorder.png",
  size = 32,
  scale = 0.5
}}
