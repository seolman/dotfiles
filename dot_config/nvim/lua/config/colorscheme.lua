-- ============================================================================
-- Colorscheme (code-2026)
-- ============================================================================
-- macOS: uses code-2026's built-in `background = "sync"`.
-- Windows: reads `AppsUseLightTheme` from the registry and syncs on FocusGained.
-- Linux:
--   - Headless (no DISPLAY/WAYLAND_DISPLAY): defaults to `"dark"`.
--   - GUI (GNOME, KDE, standalone WM/compositor): queries XDG Desktop Portal
--     (`gdbus`) first, then `gsettings` (`prefer-dark`/`prefer-light`), falling
--     back to `"dark"`, and syncs on FocusGained.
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

local function detect_linux_theme()
  -- 1. XDG Desktop Portal (GNOME, KDE Plasma, Hyprland, Sway, etc.)
  if vim.fn.executable("gdbus") == 1 then
    local res = vim.system({
      "gdbus",
      "call",
      "--session",
      "--dest",
      "org.freedesktop.portal.Desktop",
      "--object-path",
      "/org/freedesktop/portal/desktop",
      "--method",
      "org.freedesktop.portal.Settings.Read",
      "org.freedesktop.appearance",
      "color-scheme",
    }, { text = true }):wait()

    if res.code == 0 and res.stdout then
      if res.stdout:match("uint32%s+1") then
        return "dark"
      elseif res.stdout:match("uint32%s+2") then
        return "light"
      end
    end
  end

  -- 2. GNOME / GTK fallback via gsettings (only explicit prefer-dark/prefer-light)
  if vim.fn.executable("gsettings") == 1 then
    local res = vim.system({
      "gsettings",
      "get",
      "org.gnome.desktop.interface",
      "color-scheme",
    }, { text = true }):wait()

    if res.code == 0 and res.stdout then
      if res.stdout:match("prefer%-dark") then
        return "dark"
      elseif res.stdout:match("prefer%-light") then
        return "light"
      end
    end
  end

  return "dark"
end

local function setup_with_focus_sync(detect_fn)
  local current = detect_fn()
  code2026.setup({ background = current })
  code2026.load()

  vim.api.nvim_create_autocmd("FocusGained", {
    group = vim.api.nvim_create_augroup("Code2026ThemeSync", { clear = true }),
    callback = function()
      local next_theme = detect_fn()
      if next_theme ~= current then
        current = next_theme
        code2026.setup({ background = current })
      end
    end,
  })
end

if vim.fn.has("mac") == 1 then
  code2026.setup({ background = "sync" })
  code2026.load()
elseif vim.fn.has("win32") == 1 then
  setup_with_focus_sync(detect_windows_theme)
elseif not vim.env.DISPLAY and not vim.env.WAYLAND_DISPLAY then
  code2026.setup({ background = "dark" })
  code2026.load()
else
  setup_with_focus_sync(detect_linux_theme)
end
