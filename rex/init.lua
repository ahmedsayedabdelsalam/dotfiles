-- Rex config: tuios / tmux muscle memory (prefix ctrl+a).
-- The old zellij/kitty/iTerm migration is kept, unloaded, in legacy-init.lua.
-- Symlinked to ~/.config/rex by fresh.sh. Reload: `rex config reload`.

------------------------------------------------------------------
-- Helpers
------------------------------------------------------------------
-- ctrl+h/j/k/l move between panes, but pass through to nvim/vim so
-- vim-tmux-navigator style splits keep working (tuios nvim_navigation).
local passthrough = { nvim = true, vim = true, vi = true, vimdiff = true }

rex.action{
  name  = "nav",
  title = "Focus pane (nvim aware)",
  args  = { direction = "string", key = "string" },
  run   = function(ctx, args)
    local p = rex.block.call("com.superlogical.terminal", "process", {})
    local fg = p and p.foreground and p.foreground.name or ""
    if passthrough[fg] then
      rex.client.queue("pane.send_key", { key = args.key })
    else
      rex.client.queue("pane.focus", { direction = args.direction })
    end
  end,
}

------------------------------------------------------------------
-- Ghostty
------------------------------------------------------------------
-- shift+enter inserts a newline in Claude Code (ghostty: text:\x1b\r)
rex.bind("shift+enter", "com.superlogical.terminal.write", { data = "\27\r" })

------------------------------------------------------------------
-- Prefix: ctrl+a (tuios leader, tmux prefix)
------------------------------------------------------------------
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })  -- literal ctrl+a
rex.bind("ctrl+a>r", "client.config.reload")                   -- tmux: reload

-- panes (tuios "windows")
rex.bind("ctrl+a>c", "pane.split.auto")                         -- new pane
rex.bind("ctrl+a>shift+\\", "pane.split", { direction = "right" }) -- |
rex.bind("ctrl+a>\\", "pane.split", { direction = "right" })
rex.bind("ctrl+a>-", "pane.split", { direction = "down" })
rex.bind("ctrl+a>x", "pane.close")
rex.bind("ctrl+a>z", "pane.zoom")
rex.bind("ctrl+a>=", "pane.balance")
rex.bind("ctrl+a>n", "pane.focus_next")
rex.bind("ctrl+a>p", "pane.focus_previous")
rex.bind("ctrl+a>tab", "pane.focus_next")
rex.bind("ctrl+a>shift+tab", "pane.focus_previous")
rex.bind("ctrl+a>left", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>right", "pane.focus", { direction = "right" })
rex.bind("ctrl+a>up", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>down", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>f", "pane.new_floating")                       -- tmux floax
rex.bind("ctrl+a>[", "pane.copy_mode.enter")
rex.bind("ctrl+a>/", "pane.go_to")
rex.bind("ctrl+a>shift+o", "pane.go_to")                        -- Rex built-in picker (sesh: ctrl+a o)
rex.bind("ctrl+a>ctrl+o", "pane.go_to_directory")               -- tuios: open a project
rex.bind("ctrl+a>shift+p", "client.palette.toggle")
rex.bind("cmd+p", "client.palette.toggle")                      -- palette without shift

-- tabs (tmux windows) and sessions
for i = 1, 9 do
  rex.bind("ctrl+a>" .. i, "client.tab.goto", { index = i })
end
rex.bind("ctrl+a>,", "client.tab.rename")
rex.bind("ctrl+a>shift+s", "session.switch")
rex.bind("ctrl+a>shift+9", "session.previous")                  -- (
rex.bind("ctrl+a>shift+0", "session.next")                      -- )
rex.bind("ctrl+a>shift+l", "session.previous")
rex.bind("ctrl+a>shift+x", "session.close")
rex.bind("ctrl+a>g", "client.quick_terminal.toggle")           -- tuios scratch

-- ctrl+h/j/k/l focus panes (nvim aware)
rex.bind("ctrl+h", "nav", { direction = "left",  key = "ctrl+h" })
rex.bind("ctrl+j", "nav", { direction = "down",  key = "ctrl+j" })
rex.bind("ctrl+k", "nav", { direction = "up",    key = "ctrl+k" })
rex.bind("ctrl+l", "nav", { direction = "right", key = "ctrl+l" })

-- resize: ctrl+a then h/j/k/l, repeatable (tmux bind -r)
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+a>ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")
for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  rex.bind("ctrl+a>" .. key, "pane.resize", { amount = 5, direction = dir })
  rex.bind("repeat/" .. key, "pane.resize", { amount = 5, direction = dir })
end
rex.bind("repeat/m", "pane.zoom")

------------------------------------------------------------------
-- kitty / iTerm2 leftovers
------------------------------------------------------------------
rex.bind("cmd+9", "client.tab.goto", { index = 9 })
rex.bind("ctrl+2", "pane.send_key", { key = "ctrl+space" })
rex.bind("ctrl+3", "pane.send_key", { key = "esc" })
rex.bind("ctrl+4", "pane.send_key", { key = "ctrl+\\" })
rex.bind("ctrl+5", "pane.send_key", { key = "ctrl+]" })
rex.bind("ctrl+6", "pane.send_key", { key = "ctrl+shift+6" })
rex.bind("ctrl+7", "pane.send_key", { key = "ctrl+shift+-" })
rex.bind("ctrl+8", "pane.send_key", { key = "backspace" })
rex.bind("ctrl+-", "pane.send_key", { key = "ctrl+shift+-" })

-- toggle the sidebar
rex.bind("ctrl+a>b", "client.sidebar.toggle")
rex.bind("cmd+s", "client.sidebar.toggle")

------------------------------------------------------------------
-- URL picker (omerxx/devert rex-fzf-url submodule): ctrl+a then u
------------------------------------------------------------------
require("plugins.rex-fzf-url").setup({ key = "ctrl+a>u" })

------------------------------------------------------------------
-- Floating pane minimize / restore: ctrl+a then m
------------------------------------------------------------------
local function float_window(ctx)
  local view = assert(rex.session.view{ session_id = ctx.session_id })
  for _, window in ipairs(view.windows or {}) do
    if not ctx.block_id and window.window_id == view.active_window_id then return window end
    for _, layer in ipairs(window.layers or {}) do
      for _, block in ipairs(layer.blocks or {}) do
        if block.block_id == ctx.block_id then return window end
      end
    end
  end
  error("The source pane is no longer in a tab")
end

rex.action{
  name = "float_restore",
  title = "Restore Floating Pane",
  args = { layer_id = "string" },
  run = function(ctx, args)
    return assert(rex.call("session.set_layer_state", {
      session_id = ctx.session_id, layer_id = args.layer_id, state = "normal", focus = true,
    }))
  end,
}

rex.action{
  name = "float_minimize_restore",
  title = "Minimize or Restore Floating Pane",
  run = function(ctx)
    local window = float_window(ctx)
    local focused = ctx.block_id or window.focused_block_id
    local hidden = {}
    for _, layer in ipairs(window.layers or {}) do
      if layer.kind == "floating" then
        if layer.state == "minimized" then
          hidden[#hidden + 1] = layer
        else
          for _, block in ipairs(layer.blocks or {}) do
            if block.block_id == focused then
              return assert(rex.call("session.set_layer_state", {
                session_id = ctx.session_id, layer_id = layer.layer_id, state = "minimized",
              }))
            end
          end
        end
      end
    end
    if #hidden == 0 then return end
    if #hidden == 1 then
      return assert(rex.invoke("float_restore", { layer_id = hidden[1].layer_id }))
    end
    local rows = {}
    for index, layer in ipairs(hidden) do
      local labels = {}
      for _, block in ipairs(layer.blocks or {}) do
        labels[#labels + 1] = (block.label or block.block_id):gsub("[%c]", " ")
      end
      rows[#rows + 1] = layer.layer_id .. "\t" .. index .. ": " .. table.concat(labels, " | ")
    end
    return assert(rex.session.new_layer{
      session_id = ctx.session_id,
      window_id = window.window_id,
      bounds = { 0.1, 0.1, 0.8, 0.8 },
      focus = true,
      layout = rex.layout.block{
        flavor = "com.superlogical.terminal.shell",
        label = "Restore minimized pane",
        options = {
          exit = { on_completion = true },
          command = { "/bin/bash", "-c", [=[
set -e
if selected=$(printf '%s\n' "$2" | FZF_DEFAULT_OPTS= FZF_DEFAULT_OPTS_FILE=/dev/null \
  fzf --no-multi --delimiter=$'\t' --with-nth=2.. --layout=reverse \
    --prompt='Restore pane > ' --header='Enter: restore | Esc: cancel'); then
  rex do -s "$1" float_restore layer_id="${selected%%$'\t'*}"
else
  status=$?
  if [ "$status" -ne 1 ] && [ "$status" -ne 130 ]; then exit "$status"; fi
fi
]=], "rex-restore", ctx.session_id, table.concat(rows, "\n") },
        },
      },
    })
  end,
}
rex.bind("ctrl+a>m", "float_minimize_restore")

-- Toggle the focused pane between split and floating: ctrl+a then shift+f.
-- Split -> floating (80% centered); floating -> back into the split layout,
-- placed to the right of the first tiled pane. Minimize/restore: ctrl+a then m.
rex.action{
  name = "float_pane",
  title = "Toggle Float / Split Pane",
  run = function(ctx)
    local window = float_window(ctx)
    local block_id = ctx.block_id or window.focused_block_id
    local anchor
    local floating = false
    for _, layer in ipairs(window.layers or {}) do
      for _, block in ipairs(layer.blocks or {}) do
        if layer.kind == "floating" then
          if block.block_id == block_id then floating = true end
        elseif not anchor then
          anchor = block.block_id
        end
      end
    end
    if floating then
      if not anchor then error("No split pane to dock next to") end
      return assert(rex.call("session.move_block", {
        session_id = ctx.session_id,
        block_id = block_id,
        anchor_block_id = anchor,
        direction = "horizontal",
        side = "after",
      }))
    end
    return assert(rex.call("session.float_block", {
      session_id = ctx.session_id,
      block_id = block_id,
      bounds = { 0.1, 0.1, 0.8, 0.8 },
    }))
  end,
}
rex.bind("ctrl+a>shift+f", "float_pane")

------------------------------------------------------------------
-- sesh picker in a floating popup: ctrl+a then o
------------------------------------------------------------------
rex.action{
  name = "sesh_picker",
  title = "Sesh session picker",
  run = function(ctx)
    local window = float_window(ctx)
    return assert(rex.session.new_layer{
      session_id = ctx.session_id,
      window_id = window.window_id,
      bounds = { 0.1, 0.1, 0.8, 0.7 },
      focus = true,
      layout = rex.layout.block{
        flavor = "com.superlogical.terminal.shell",
        label = "sesh",
        options = {
          -- SESH_REX_CLIENT: lets sesh switch the Rex app that pressed the key (per sesh docs)
          command = { "/usr/bin/env", "SESH_REX_CLIENT=" .. (ctx.client_id or ""), "/bin/zsh", "-lc", "sesh picker -i" },
          exit = { on_completion = true },
        },
      },
    })
  end,
}
rex.bind("ctrl+a>o", "sesh_picker")
