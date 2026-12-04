-- ============================================================================
-- Colorscheme (code-2026)
-- ============================================================================
-- Follow the OS appearance in real time (`'auto'` detects once at startup,
-- `'sync'` also re-applies on FocusGained when the OS color mode changes).
-- ============================================================================

local ok, code2026 = pcall(require, "code-2026")
if not ok then
  return
end

code2026.setup({
  background = "sync",
})
code2026.load()

-- Windows fallback (code-2026's built-in 'auto'/'sync' only checks macOS/GNOME):
-- local function detect_windows_theme()
--   local res = vim.system({
--     "reg",
--     "query",
--     [[HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize]],
--     "/v",
--     "AppsUseLightTheme",
--   }, { text = true }):wait()
--   if res.code == 0 and res.stdout and res.stdout:match("REG_DWORD%s+0x1") then
--     return "light"
--   end
--   return "dark"
-- end
