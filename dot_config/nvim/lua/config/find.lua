-- ============================================================================
-- Native Fuzzy File Finder (:h 'findfunc')
-- ============================================================================
-- Lists project files using `rg` (or `fd` / built-in `globpath` fallback) and
-- filters them with Neovim's built-in `vim.fn.matchfuzzy()`.
-- Normalizes path separators to `/` so `:find` works identically on Windows.
-- ============================================================================

local function normalize_paths(paths)
  return vim.tbl_map(function(path)
    return (path:gsub("\\", "/"))
  end, paths)
end

local function list_files()
  if vim.fn.executable("rg") == 1 then
    local res = vim.system(
      { "rg", "--files", "--color=never", "--hidden", "--glob", "!.git", "--path-separator", "/" },
      { text = true }
    ):wait()
    if res.code == 0 and res.stdout then
      return vim.split(res.stdout, "\n", { trimempty = true })
    end
  elseif vim.fn.executable("fd") == 1 then
    local res = vim.system(
      { "fd", "--type", "f", "--color=never", "--hidden", "--exclude", ".git", "--path-separator", "/" },
      { text = true }
    ):wait()
    if res.code == 0 and res.stdout then
      return vim.split(res.stdout, "\n", { trimempty = true })
    end
  end

  local files = vim.fn.globpath(".", "**", false, true)
  files = vim.tbl_filter(function(path)
    return vim.fn.isdirectory(path) == 0 and not path:match("^%.git[/\\]") and not path:match("[/\\]%.git[/\\]")
  end, files)
  return normalize_paths(files)
end

function _G.FindFiles(cmdarg, _cmdcomplete)
  local files = list_files()
  local query = (cmdarg:gsub("\\", "/"))
  if query == "" then
    return files
  end
  return vim.fn.matchfuzzy(files, query)
end
