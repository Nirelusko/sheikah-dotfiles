// shared state for the tabbed panel
pragma Singleton

import Quickshell
import Quickshell.Hyprland
import QtQuick

Singleton {
  id: root

  property bool isOpen: false
  property string tab: "overview"
  property var screen: null
  property bool screenshotting: false

  // optional panel wallpaper, empty means plain dark panel
  property string backgroundImage: ""
  property real backgroundOpacity: 0.18

  // screenshots kick off stray input events, so ignore closes during them
  Connections {
    target: Hyprland

    function onRawEvent(event) {
      if (event.name === "screencast" || event.name === "screencastv2") {
        root.screenshotting = true
        shotGuard.restart()
      }
    }
  }

  // was 600 to match launcher, stray post-grim clicks outlast it
  Timer {
    id: shotGuard
    interval: 1800
    onTriggered: root.screenshotting = false
  }

  function open(name, targetScreen) {
    root.tab = name
    root.screen = targetScreen
    root.isOpen = true
  }

  function close() {
    if (root.screenshotting) return
    root.isOpen = false
  }

  function toggle(name, targetScreen) {
    if (root.isOpen && root.tab === name && root.screen === targetScreen)
      root.close()
    else
      root.open(name, targetScreen)
  }
}
