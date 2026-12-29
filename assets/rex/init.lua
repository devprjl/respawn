-- Migrated from Ghostty (~/.config/ghostty/config)

-- Pane navigation: cmd+shift+hjkl
rex.bind("shift+cmd+h", "pane.focus", { direction = "left" })
rex.bind("shift+cmd+l", "pane.focus", { direction = "right" })
rex.bind("shift+cmd+k", "pane.focus", { direction = "up" })
rex.bind("shift+cmd+j", "pane.focus", { direction = "down" })

-- Session navigation (plain cmd for easy one-hand reach)
rex.bind("cmd+\\", "session.switch") -- fuzzy session picker
rex.bind("cmd+]", "session.next")
rex.bind("cmd+[", "session.previous")
rex.bind("shift+cmd+r", "session.rename")

-- Resize mode: cmd+r, then hjkl to resize (shift = bigger), = balances, enter/esc exits
rex.mode("resize", { exclusive = true })
rex.bind("cmd+r", "client.mode.enter", { name = "resize" })
rex.bind("resize/h", "pane.resize", { direction = "left" })
rex.bind("resize/j", "pane.resize", { direction = "down" })
rex.bind("resize/k", "pane.resize", { direction = "up" })
rex.bind("resize/l", "pane.resize", { direction = "right" })
rex.bind("resize/shift+h", "pane.resize", { direction = "left", amount = 15 })
rex.bind("resize/shift+j", "pane.resize", { direction = "down", amount = 15 })
rex.bind("resize/shift+k", "pane.resize", { direction = "up", amount = 15 })
rex.bind("resize/shift+l", "pane.resize", { direction = "right", amount = 15 })
rex.bind("resize/=", "pane.balance")
rex.bind("resize/enter", "client.mode.exit")
