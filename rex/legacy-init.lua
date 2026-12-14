-- Rex config migrated from tmux, zellij, kitty and iTerm2.

------------------------------------------------------------------
-- Helpers (zellij)
------------------------------------------------------------------
rex.action{
  name  = "then_normal",
  title = "Run an action and return to normal mode",
  args  = { action = "string", args = "object?" },
  run   = function(ctx, args)
    rex.client.queue(args.action, args.args or {})
    rex.client.queue("client.mode.exit_all")
  end,
}

rex.action{
  name  = "switch_mode",
  title = "Leave the current mode and enter another",
  args  = { name = "string" },
  run   = function(ctx, args)
    rex.client.queue("client.mode.exit_all")
    rex.client.queue("client.mode.enter", { name = args.name })
  end,
}

------------------------------------------------------------------
-- tmux (~/.tmux.conf): prefix ctrl+a
------------------------------------------------------------------
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+a>ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")

rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })
rex.bind("ctrl+a>r", "client.config.reload")
rex.bind("ctrl+a>shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+a>-", "pane.split", { direction = "down" })
rex.bind("ctrl+a>=", "pane.balance")
rex.bind("ctrl+a>j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("repeat/j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("ctrl+a>k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("repeat/k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("ctrl+a>l", "pane.resize", { amount = 5, direction = "right" })
rex.bind("repeat/l", "pane.resize", { amount = 5, direction = "right" })
rex.bind("ctrl+a>h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("repeat/h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("ctrl+a>m", "pane.zoom")
rex.bind("repeat/m", "pane.zoom")
rex.bind("ctrl+a>x", "pane.close")

------------------------------------------------------------------
-- kitty (~/.config/kitty/kitty.conf)
-- cmd+1 to cmd+8 are already Rex's defaults.
------------------------------------------------------------------
rex.bind("cmd+9", "client.tab.goto", { index = 9 })

------------------------------------------------------------------
-- iTerm2 (profile keyboard maps): hex codes of one key
------------------------------------------------------------------
rex.bind("ctrl+2", "pane.send_key", { key = "ctrl+space" })
rex.bind("ctrl+3", "pane.send_key", { key = "esc" })
rex.bind("ctrl+4", "pane.send_key", { key = "ctrl+\\" })
rex.bind("ctrl+5", "pane.send_key", { key = "ctrl+]" })
rex.bind("ctrl+6", "pane.send_key", { key = "ctrl+shift+6" })
rex.bind("ctrl+7", "pane.send_key", { key = "ctrl+shift+-" })
rex.bind("ctrl+8", "pane.send_key", { key = "backspace" })
rex.bind("ctrl+-", "pane.send_key", { key = "ctrl+shift+-" })

------------------------------------------------------------------
-- zellij (~/.config/zellij/config.kdl)
------------------------------------------------------------------
local modes = { "resize", "pane", "move", "tab", "scroll", "search", "session", "tmux" }
for _, m in ipairs(modes) do
  rex.mode(m, { exclusive = true })
end

-- shared_except "locked": keys that work in normal and in every mode
local shared = {
  { "alt+n",     "pane.split.auto" },
  { "alt+i",     "client.tab.move", { direction = "backward" } },
  { "alt+o",     "client.tab.move", { direction = "forward" } },
  { "alt+h",     "pane.focus", { direction = "left" } },
  { "alt+left",  "pane.focus", { direction = "left" } },
  { "alt+l",     "pane.focus", { direction = "right" } },
  { "alt+right", "pane.focus", { direction = "right" } },
  { "alt+j",     "pane.focus", { direction = "down" } },
  { "alt+down",  "pane.focus", { direction = "down" } },
  { "alt+k",     "pane.focus", { direction = "up" } },
  { "alt+up",    "pane.focus", { direction = "up" } },
}
for _, s in ipairs(shared) do
  rex.bind(s[1], s[2], s[3])
  for _, m in ipairs(modes) do
    rex.bind(m .. "/" .. s[1], s[2], s[3])
  end
end

-- shared_except "normal" "locked": Enter and Esc return to normal mode
for _, m in ipairs(modes) do
  rex.bind(m .. "/enter", "client.mode.exit_all")
  rex.bind(m .. "/esc", "client.mode.exit_all")
end

-- shared_except <mode> "locked": the keys that enter each mode
local switch = {
  { "ctrl+p", "pane" },
  { "ctrl+n", "resize" },
  { "ctrl+s", "scroll" },
  { "ctrl+o", "session" },
  { "ctrl+t", "tab" },
  { "ctrl+h", "move" },
  { "ctrl+b", "tmux" },
}
-- keys a mode binds itself, which win over the shared ones
local own = { ["scroll/ctrl+b"] = true, ["search/ctrl+b"] = true, ["search/ctrl+s"] = true }
for _, sw in ipairs(switch) do
  rex.bind(sw[1], "client.mode.enter", { name = sw[2] })
  for _, m in ipairs(modes) do
    if not own[m .. "/" .. sw[1]] then
      if m == sw[2] then
        rex.bind(m .. "/" .. sw[1], "client.mode.exit_all")
      else
        rex.bind(m .. "/" .. sw[1], "switch_mode", { name = sw[2] })
      end
    end
  end
end
rex.bind("search/ctrl+s", "client.mode.exit_all")

-- resize
rex.bind("resize/h", "pane.resize", { direction = "left" })
rex.bind("resize/left", "pane.resize", { direction = "left" })
rex.bind("resize/j", "pane.resize", { direction = "down" })
rex.bind("resize/down", "pane.resize", { direction = "down" })
rex.bind("resize/k", "pane.resize", { direction = "up" })
rex.bind("resize/up", "pane.resize", { direction = "up" })
rex.bind("resize/l", "pane.resize", { direction = "right" })
rex.bind("resize/right", "pane.resize", { direction = "right" })

-- pane
for key, dir in pairs({ h = "left", left = "left", l = "right", right = "right", j = "down", down = "down", k = "up", up = "up" }) do
  rex.bind("pane/" .. key, "pane.focus", { direction = dir })
  rex.bind("move/" .. key, "pane.move", { direction = dir })
  rex.bind("tmux/" .. key, "then_normal", { action = "pane.focus", args = { direction = dir } })
end
rex.bind("pane/p", "pane.focus_next")
rex.bind("pane/n", "then_normal", { action = "pane.split", args = { direction = "auto" } })
rex.bind("pane/d", "then_normal", { action = "pane.split", args = { direction = "down" } })
rex.bind("pane/r", "then_normal", { action = "pane.split", args = { direction = "right" } })
rex.bind("pane/x", "then_normal", { action = "pane.close" })
rex.bind("pane/f", "then_normal", { action = "pane.zoom" })
rex.bind("pane/c", "then_normal", { action = "pane.rename" })

-- tab
rex.bind("tab/r", "then_normal", { action = "client.tab.rename" })
for _, key in ipairs({ "h", "left", "up", "k" }) do
  rex.bind("tab/" .. key, "client.tab.previous")
end
for _, key in ipairs({ "l", "right", "down", "j" }) do
  rex.bind("tab/" .. key, "client.tab.next")
end
rex.bind("tab/n", "then_normal", { action = "client.tab.new" })
rex.bind("tab/x", "then_normal", { action = "client.tab.close" })
rex.bind("tab/b", "then_normal", { action = "pane.move_to_new_tab" })
for i = 1, 9 do
  rex.bind("tab/" .. i, "then_normal", { action = "client.tab.goto", args = { index = i } })
end

-- scroll and search share their scrolling keys
for _, m in ipairs({ "scroll", "search" }) do
  rex.bind(m .. "/ctrl+c", "then_normal", { action = "client.scroll.bottom" })
  rex.bind(m .. "/j", "client.scroll.lines", { count = 1 })
  rex.bind(m .. "/down", "client.scroll.lines", { count = 1 })
  rex.bind(m .. "/k", "client.scroll.lines", { count = -1 })
  rex.bind(m .. "/up", "client.scroll.lines", { count = -1 })
  for _, key in ipairs({ "ctrl+f", "pagedown", "right", "l" }) do
    rex.bind(m .. "/" .. key, "client.scroll.page_down")
  end
  for _, key in ipairs({ "ctrl+b", "pageup", "left", "h" }) do
    rex.bind(m .. "/" .. key, "client.scroll.page_up")
  end
  rex.bind(m .. "/d", "client.scroll.pages", { count = 0.5 })
  rex.bind(m .. "/u", "client.scroll.pages", { count = -0.5 })
end
rex.bind("search/n", "client.find.next")
rex.bind("search/p", "client.find.previous")

-- tmux mode
rex.bind("tmux/[", "switch_mode", { name = "scroll" })
rex.bind("tmux/ctrl+b", "then_normal", { action = "pane.send_key", args = { key = "ctrl+b" } })
rex.bind("tmux/shift+'", "then_normal", { action = "pane.split", args = { direction = "down" } })
rex.bind("tmux/shift+5", "then_normal", { action = "pane.split", args = { direction = "right" } })
rex.bind("tmux/z", "then_normal", { action = "pane.zoom" })
rex.bind("tmux/c", "then_normal", { action = "client.tab.new" })
rex.bind("tmux/,", "then_normal", { action = "client.tab.rename" })
rex.bind("tmux/p", "then_normal", { action = "client.tab.previous" })
rex.bind("tmux/n", "then_normal", { action = "client.tab.next" })
rex.bind("tmux/o", "pane.focus_next")
rex.bind("tmux/x", "then_normal", { action = "pane.close" })
