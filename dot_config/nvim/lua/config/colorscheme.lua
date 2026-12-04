-- ============================================================================
-- Colorscheme (code-2026)
-- ============================================================================
-- macOS / Linux: uses code-2026's built-in `background = "sync"`.
-- Windows: code-2026 only detects macOS/GNOME, so read `AppsUseLightTheme`
-- from the registry and re-check on FocusGained to match `sync` behavior.
-- ============================================================================

local ok, code2026 = pcall(require, "code-2026")
if not ok then
  return
end

local function detect_windows_theme()
  local res = vim.system({
    "reg",
    "query",
    [[HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize]],
    "/v",
    "AppsUseLightTheme",
  }, { text = true }):wait()

  if res.code == 0 and res.stdout and res.stdout:match("REG_DWORD%s+0x1") then
    return "light"
  end
  return "dark"
end

if vim.fn.has("win32") == 1 then
  local current = detect_windows_theme()
  code2026.setup({ background = current })
  code2026.load()

  vim.api.nvim_create_autocmd("FocusGained", {
    group = vim.api.nvim_create_augroup("Code2026WindowsSync", { clear = true }),
    callback = function()
      local next_theme = detect_windows_theme()
      if next_theme ~= current then
        current = next_theme
        code2026.setup({ background = current })
      end
    end,
  })
else
  code2026.setup({ background = "sync" })
  code2026.load()
end
