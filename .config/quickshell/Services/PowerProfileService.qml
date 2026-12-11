// power profile choices, read from powerprofilesctl
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: root

  property var profiles: []
  property string active: "…"

  Timer {
    interval: 30000
    running: true
    repeat: true
    onTriggered: root.refresh()
  }

  Component.onCompleted: root.refresh()

  function refresh() {
    if (!listProc.running) listProc.running = true
    if (!getProc.running) getProc.running = true
  }

  function setProfile(name) {
    if (!name || root.profiles.indexOf(name) === -1) return
    setProc.command = ["powerprofilesctl", "set", name]
    setProc.running = true
  }

  Process {
    id: listProc
    command: ["powerprofilesctl", "list"]

    stdout: StdioCollector {
      waitForEnd: true

      onStreamFinished: {
        var lines = text.trim().split("\n")
        var found = []
        for (var i = 0; i < lines.length; i++) {
          var match = lines[i].match(/^(?:\* |  )?([A-Za-z0-9_-]+):$/)
          if (match && found.indexOf(match[1]) === -1) found.push(match[1])
        }
        root.profiles = found
      }
    }
  }

  Process {
    id: getProc
    command: ["powerprofilesctl", "get"]

    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.active = text.trim()
    }
  }

  Process {
    id: setProc
    command: ["powerprofilesctl", "set", "balanced"]

    onExited: {
      if (!getProc.running) getProc.running = true
    }
  }
}
