// backlight readings
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: root

  property string device: "backlight"
  property int current: 0
  property int max: 0

  readonly property int percent: root.max > 0
                                 ? Math.round(root.current / root.max * 100) : 0
  readonly property bool available: root.max > 0

  Process {
    id: readProc
    command: ["brightnessctl", "-c", root.device, "-m"]

    stdout: StdioCollector {
      waitForEnd: true

      onStreamFinished: {
        var line = text.trim().split("\n")[0]
        var parts = line ? line.split(",") : []
        if (parts.length >= 5) {
          root.current = Number(parts[2]) || 0
          root.max = Number(parts[4]) || 0
        } else {
          root.current = 0
          root.max = 0
        }
      }
    }
  }

  Process {
    id: setProc
    command: ["brightnessctl", "-c", root.device, "set", "0%"]

    onExited: function(exitCode) {
      if (exitCode === 0) readProc.running = true
    }
  }

  function setPercent(value) {
    var pct = Math.min(100, Math.max(0, Math.round(value)))
    setProc.command = ["brightnessctl", "-c", root.device, "set", pct + "%"]
    setProc.running = true
  }

  function step(delta) {
    root.setPercent(root.percent + delta)
  }

  Component.onCompleted: readProc.running = true
}
