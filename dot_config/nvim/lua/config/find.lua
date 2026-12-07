-- ============================================================================
-- Native Fuzzy File Finder (:h 'findfunc')
-- ============================================================================
-- Lists project files using `rg` (or `fd` / built-in `globpath` fallback) and
-- filters them with Neovim's built-in `vim.fn.matchfuzzy()`.
-- ============================================================================

local function list_files()
  if vim.fn.executable("rg") == 1 then
    local res = vim.system(
      { "rg", "--files", "--color=never", "--hidden", "--glob", "!.git" },
      { text = true }
    ):wait()
    if res.code == 0 and res.stdout then
      return vim.split(res.stdout, "\n", { trimempty = true })
    end
  elseif vim.fn.executable("fd") == 1 then
    local res = vim.system(
      { "fd", "--type", "f", "--color=never", "--hidden", "--exclude", ".git" },
      { text = true }
    ):wait()
    if res.code == 0 and res.stdout then
      return vim.split(res.stdout, "\n", { trimempty = true })
    end
  end

  local files = vim.fn.globpath(".", "**", false, true)
  return vim.tbl_filter(function(path)
    return vim.fn.isdirectory(path) == 0 and not path:match("^%.git[/\\]") and not path:match("[/\\]%.git[/\\]")
  end, files)
end

function _G.FindFiles(cmdarg, _cmdcomplete)
  local files = list_files()
  if cmdarg == "" then
    return files
  end
  return vim.fn.matchfuzzy(files, cmdarg)
end

-- Populate Quickfix list with fuzzy-matched files without leaving the current buffer
vim.api.nvim_create_user_command("Find", function(opts)
  local files = _G.FindFiles(opts.args, false)
  local items = vim.tbl_map(function(path)
    return { filename = path, lnum = 1, col = 1, text = path }
  end, files)
  vim.fn.setqflist({}, "r", { title = "Find " .. opts.args, items = items })
  if #items == 0 then
    vim.notify("No matching files", vim.log.levels.INFO)
  end
end, { nargs = "?", complete = "file", desc = "Fuzzy-find files into quickfix list" })
