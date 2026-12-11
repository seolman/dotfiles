-- Shortcuts from config.ini, written the way a configuration file spells them.
-- Paste them into your init.lua, then remove them from config.ini.

rex.mode("copy", { exclusive = true })

rex.unbind("ctrl+shift+o", "client.theme.adaptive_palette.toggle")
rex.unbind("f1", "client.about")
rex.unbind("f6", "client.controls.focus")
rex.unbind("ctrl+shift+,", "client.config.edit")
rex.unbind("ctrl+k", "session.switch")
rex.unbind("ctrl+g", "client.favorite.goto")
rex.unbind("ctrl+p", "pane.go_to")
rex.unbind("ctrl+shift+f", "client.tab.switch")
rex.unbind("ctrl+shift+t", "client.tab.new")
rex.unbind("ctrl+tab", "client.tab.next")
rex.unbind("ctrl+shift+]", "client.tab.next")
rex.unbind("ctrl+shift+tab", "client.tab.previous")
rex.unbind("ctrl+shift+[", "client.tab.previous")
rex.unbind("ctrl+shift+pageup", "client.tab.move.backward")
rex.unbind("ctrl+shift+pagedown", "client.tab.move.forward")
rex.unbind("ctrl+shift+1", "client.tab.goto")
rex.unbind("ctrl+shift+2", "client.tab.goto")
rex.unbind("ctrl+shift+3", "client.tab.goto")
rex.unbind("ctrl+shift+4", "client.tab.goto")
rex.unbind("ctrl+shift+5", "client.tab.goto")
rex.unbind("ctrl+shift+6", "client.tab.goto")
rex.unbind("ctrl+shift+7", "client.tab.goto")
rex.unbind("ctrl+shift+8", "client.tab.goto")
rex.unbind("ctrl+shift+9", "client.tab.goto")
rex.unbind("ctrl+d", "pane.split.right")
rex.unbind("ctrl+shift+d", "pane.split.down")
rex.unbind("ctrl+alt+enter", "pane.float")
rex.unbind("ctrl+alt+m", "pane.minimize_floating")
rex.unbind("ctrl+alt+shift+enter", "pane.minimize_all_floating")
rex.unbind("ctrl+]", "pane.focus_next")
rex.unbind("ctrl+[", "pane.focus_previous")
rex.unbind("ctrl+alt+shift+[", "client.navigate.back")
rex.unbind("ctrl+alt+shift+]", "client.navigate.forward")
rex.unbind("ctrl+alt+shift+up", "pane.move.up")
rex.unbind("ctrl+alt+shift+left", "pane.move.left")
rex.unbind("ctrl+alt+shift+down", "pane.move.down")
rex.unbind("ctrl+alt+shift+right", "pane.move.right")
rex.unbind("ctrl+shift+enter", "pane.zoom")
rex.unbind("ctrl+shift+w", "pane.close")
rex.unbind("ctrl+c", "pane.copy")
rex.unbind("ctrl+v", "pane.paste")
rex.unbind("shift+insert", "pane.paste")
rex.unbind("ctrl+shift+k", "pane.clear")
rex.unbind("ctrl+shift+a", "pane.select_all")
rex.unbind("shift+pageup", "client.scroll.page_up")
rex.unbind("ctrl+pageup", "client.scroll.page_up")
rex.unbind("shift+pagedown", "client.scroll.page_down")
rex.unbind("ctrl+pagedown", "client.scroll.page_down")
rex.unbind("ctrl+home", "client.scroll.top")
rex.unbind("ctrl+end", "client.scroll.bottom")
rex.unbind("ctrl+f", "client.find.open")
rex.unbind("f3", "client.find.next")
rex.unbind("shift+f3", "client.find.previous")
rex.unbind("ctrl+shift+i", "pane.insert_path")
rex.unbind("ctrl+shift+g", "pane.go_to_directory")
rex.unbind("ctrl+insert", "client.key.send_next")
rex.unbind("ctrl+shift+insert", "client.key.raw_input.toggle")
rex.unbind("ctrl+shift+m", "pane.copy_mode.enter")
rex.unbind("ctrl+n", "client.window.new")
rex.unbind("f11", "client.window.fullscreen.toggle")
rex.unbind("alt+enter", "client.window.fullscreen.toggle")
rex.unbind("ctrl+/", "client.sidebar.toggle")
rex.unbind("ctrl+.", "client.sidebar.activity.toggle")
rex.unbind("ctrl+shift+s", "client.tab_style.toggle")
rex.unbind("ctrl+=", "client.font.increase")
rex.unbind("ctrl+-", "client.font.decrease")
rex.unbind("ctrl+0", "client.font.reset")
rex.unbind("ctrl+shift+n", "session.new")
rex.unbind("ctrl+alt+t", "session.undo_close")

rex.bind("ctrl+g>c", "client.tab.new")
rex.bind("ctrl+g>n", "client.tab.next")
rex.bind("ctrl+g>p", "client.tab.previous")
for i = 1, 9 do
  rex.bind("ctrl+g>" .. tostring(i), "client.tab.goto", { index = i })
end
rex.bind("ctrl+g>v", "pane.split.right")
rex.bind("ctrl+g>s", "pane.split.down")
rex.bind("ctrl+g>h", "pane.focus.left")
rex.bind("ctrl+g>j", "pane.focus.down")
rex.bind("ctrl+g>k", "pane.focus.up")
rex.bind("ctrl+g>l", "pane.focus.right")
rex.bind("ctrl+g>shift+h", "pane.move.left")
rex.bind("ctrl+g>shift+j", "pane.move.down")
rex.bind("ctrl+g>shift+k", "pane.move.up")
rex.bind("ctrl+g>shift+l", "pane.move.right")
rex.bind("ctrl+g>z", "pane.zoom")
rex.bind("ctrl+g>x", "pane.close")
rex.bind("ctrl+g>w", "pane.go_to")
rex.bind("ctrl+g>[", "pane.copy_mode.enter")
rex.bind("ctrl+g>shift+s", "session.switch")
rex.bind("ctrl+g>shift+4", "session.rename")
rex.bind("ctrl+g>shift+9", "session.previous")
rex.bind("ctrl+g>shift+0", "session.next")

rex.action({
  name = "toggle_floating_pane",
  title = "Toggle Floating Pane",
  run = function()
    local view = rex.session.view()
    local has_floating = false

    if view and view.windows then
      for _, win in ipairs(view.windows) do
        if win.window_id == view.active_window_id then
          for _, layer in ipairs(win.layers or {}) do
            if layer.kind == "floating" then
              has_floating = true
              break
            end
          end
          break
        end
      end
    end

    if has_floating then
      rex.client.queue("pane.minimize_all_floating")
    else
      rex.client.queue("pane.new_floating")
    end
  end,
})

rex.bind("ctrl+g>f", "toggle_floating_pane")

rex.mode("resize", { exclusive = true })

rex.bind("ctrl+g>r", "client.mode.enter", { name = "resize" })
rex.bind("resize/h", "pane.resize", { direction = "left" })
rex.bind("resize/j", "pane.resize", { direction = "down" })
rex.bind("resize/k", "pane.resize", { direction = "up" })
rex.bind("resize/l", "pane.resize", { direction = "right" })
rex.bind("resize/=", "pane.balance")
rex.bind("resize/escape", "client.mode.exit")
rex.bind("resize/enter", "client.mode.exit")

rex.bind("ctrl+g>ctrl+g", "pane.send_key", { key = "ctrl+g" })

