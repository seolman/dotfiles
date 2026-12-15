-- ============================================================================
-- Minimal Native Image Viewer (Neovim 0.13 `vim.ui.img`)
-- ============================================================================
-- Renders `.png` files directly in terminals supporting the Kitty Graphics
-- Protocol via Neovim's experimental `vim.ui.img` API.
-- ============================================================================

if not (vim.ui and vim.ui.img) then
  return
end

local group = vim.api.nvim_create_augroup("NativeImageViewer", { clear = true })
local active = {} ---@type table<integer, integer>

local function clear_image(buf)
  local id = active[buf]
  if id then
    pcall(vim.ui.img.del, id)
    active[buf] = nil
  end
end

local function render_image(buf)
  clear_image(buf)
  if not vim.api.nvim_buf_is_valid(buf) then
    return
  end

  local path = vim.api.nvim_buf_get_name(buf)
  if path == "" or vim.fn.filereadable(path) == 0 then
    return
  end

  local win = vim.fn.bufwinid(buf)
  if win == -1 then
    return
  end

  local pos = vim.fn.win_screenpos(win)
  local ok, id = pcall(vim.ui.img.set, vim.fn.readblob(path), {
    row = pos[1] - 1,
    col = pos[2] - 1,
    width = vim.api.nvim_win_get_width(win),
    height = vim.api.nvim_win_get_height(win),
    zindex = 50,
  })
  if ok and id then
    active[buf] = id
  end
end

vim.api.nvim_create_autocmd("BufReadCmd", {
  group = group,
  pattern = { "*.png", "*.PNG" },
  callback = function(ev)
    local buf = ev.buf
    vim.bo[buf].buftype = "nofile"
    vim.bo[buf].bufhidden = "wipe"
    vim.bo[buf].swapfile = false
    vim.bo[buf].modifiable = false

    vim.keymap.set("n", "q", "<Cmd>bd<CR>", { buffer = buf, silent = true, desc = "Close image viewer" })

    vim.api.nvim_create_autocmd({ "BufEnter", "VimResized" }, {
      group = group,
      buffer = buf,
      callback = function()
        render_image(buf)
      end,
    })

    vim.api.nvim_create_autocmd({ "BufLeave", "BufWinLeave", "BufWipeout" }, {
      group = group,
      buffer = buf,
      callback = function()
        clear_image(buf)
      end,
    })

    vim.schedule(function()
      render_image(buf)
    end)
  end,
})
