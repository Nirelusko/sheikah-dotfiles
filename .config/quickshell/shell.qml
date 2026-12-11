// entry point
//@ pragma IconTheme breeze
import Quickshell
import Quickshell.Hyprland
import QtQuick
import qs.Launcher
import qs.Bar
import qs.Panel

Scope {
  id: root

  // small guard so a key press is not handled twice in a row
  property var lastPress: ({})

  function debounce(key) {
    var now = Date.now()
    if (now - (root.lastPress[key] || 0) < 350) return false
    root.lastPress[key] = now
    return true
  }

  function screenName(s) {
    return s && s.name ? s.name : ""
  }

  function sameScreen(a, b) {
    return screenName(a) === screenName(b)
  }

  function focusedScreen() {
    var monitor = Hyprland.focusedMonitor
    var screens = Quickshell.screens
    var target = screens.length ? screens[0] : null

    for (var i = 0; i < screens.length; i++)
      if (monitor && screens[i].name === monitor.name) {
        target = screens[i]
        break
      }

    return target
  }

  // one slate for both. togglePanel/launcher swap the content
  // inside it, frame never closes in between, no stagger needed
  function togglePanel(name) {
    if (!root.debounce("panel:" + name)) return
    Launcher.togglePanel(name, root.focusedScreen())
  }

  GlobalShortcut {
    name: "launcher"
    description: "Open the app launcher"
    onPressed: {
      if (!root.debounce("launcher")) return
      Launcher.toggle()
    }
  }

  GlobalShortcut {
    name: "dashboard"
    description: "Open the dashboard"
    onPressed: root.togglePanel("overview")
  }

  GlobalShortcut {
    name: "session"
    description: "Open the power menu"
    onPressed: root.togglePanel("power")
  }

  Bar {}
}
