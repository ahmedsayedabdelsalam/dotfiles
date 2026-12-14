-- ctrl+h/j/k/l: move between nvim splits, and at the edge hand focus to the Rex pane.
-- Rex's `nav` action (~/.config/rex/init.lua) forwards the key to nvim; this closes the loop.
return {
  {
    name = "rex-navigator",
    dir = vim.fn.stdpath("config"),
    virtual = true,
    event = "VeryLazy",
    config = function()
      -- LazyVim sets its own <C-hjkl> on VeryLazy; run after it so ours win.
      vim.schedule(function()
      local dirs = { h = "left", j = "down", k = "up", l = "right" }
      for key, dir in pairs(dirs) do
        vim.keymap.set({ "n", "t" }, "<C-" .. key .. ">", function()
          local before = vim.api.nvim_get_current_win()
          vim.cmd("wincmd " .. key)
          if vim.api.nvim_get_current_win() == before and vim.env.REX_BLOCK then
            vim.system({ "rex", "focus", dir })
          end
        end, { silent = true, desc = "Navigate " .. dir .. " (Rex)" })
      end
      end)
    end,
  },
}
