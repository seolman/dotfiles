local config = {
  mode = "auto", -- "auto" (follow OS theme) | "dark" | "light"
  theme = { dark = "dark-2026", light = "light-2026" }, -- or a single name, e.g. "gruvbox"
}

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

local function detect_macos_theme()
  local res = vim.system({ "defaults", "read", "-g", "AppleInterfaceStyle" }, { text = true }):wait()
  if res.code == 0 and res.stdout and res.stdout:match("Dark") then
    return "dark"
  end
  return "light"
end

local function detect_linux_theme()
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

local function apply_theme(variant)
  local scheme = type(config.theme) == "table" and config.theme[variant] or config.theme
  if not scheme or scheme == "" then
    return
  end
  vim.o.background = variant
  pcall(vim.cmd.colorscheme, scheme)
end

if config.mode == "dark" or config.mode == "light" then
  apply_theme(config.mode)
  return
end

local detect_fn
if vim.fn.has("win32") == 1 then
  detect_fn = detect_windows_theme
elseif vim.fn.has("mac") == 1 then
  detect_fn = detect_macos_theme
elseif vim.env.DISPLAY or vim.env.WAYLAND_DISPLAY then
  detect_fn = detect_linux_theme
end

if not detect_fn then
  apply_theme("dark")
  return
end

local current = detect_fn()
apply_theme(current)

vim.api.nvim_create_autocmd("FocusGained", {
  group = vim.api.nvim_create_augroup("SystemColorschemeSync", { clear = true }),
  callback = function()
    local next_theme = detect_fn()
    if next_theme ~= current then
      current = next_theme
      apply_theme(current)
    end
  end,
})
