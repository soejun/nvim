-- VSCode/GitLens-style inline git blame.
-- gitsigns ships with LazyVim; this only layers the current-line blame on top
-- of LazyVim's defaults (signs + hunk keymaps via on_attach are left intact,
-- since opts tables are deep-merged).

-- Toggle diffing signs against the merge-base with main/master (whole-branch changes) instead of the index.
local function toggle_branch_base()
  local gs = require("gitsigns")
  if vim.g.gitsigns_branch_base then
    gs.reset_base(true)
    vim.g.gitsigns_branch_base = nil
    return vim.notify("Gitsigns: diffing against index")
  end
  for _, ref in ipairs({ "origin/main", "origin/master", "main", "master" }) do
    local mb = vim.fn.systemlist({ "git", "merge-base", "HEAD", ref })[1]
    if vim.v.shell_error == 0 and mb then
      gs.change_base(mb, true)
      vim.g.gitsigns_branch_base = mb
      return vim.notify("Gitsigns: diffing against merge-base with " .. ref)
    end
  end
  vim.notify("Gitsigns: no main/master found", vim.log.levels.WARN)
end

return {
  "lewis6991/gitsigns.nvim",
  init = function()
    vim.api.nvim_create_user_command("GitsignsBranchBase", toggle_branch_base, { desc = "Toggle Gitsigns base (branch vs main)" })
  end,
  opts = {
    -- Unobtrusive blame annotation at the end of the current line, à la GitLens.
    current_line_blame = true,
    current_line_blame_opts = {
      virt_text = true,
      virt_text_pos = "eol", -- end of line; "right_align" pins it to the window edge
      delay = 300, -- ms after the cursor settles before the blame shows
      ignore_whitespace = false,
    },
    -- "<author>, <relative time> · <commit summary>"
    current_line_blame_formatter = "  <author>, <author_time:%R> · <summary>",
    current_line_blame_formatter_nc = "  <author>", -- shows "Not Committed Yet"
  },
  keys = {
    { "<leader>uB", "<cmd>Gitsigns toggle_current_line_blame<cr>", desc = "Toggle Git Blame Line" },
    { "<leader>ghm", "<cmd>GitsignsBranchBase<cr>", desc = "Toggle Base (branch vs main)" },
  },
}
