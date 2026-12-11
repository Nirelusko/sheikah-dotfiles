// small polling service for the dashboard performance card
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: root

  property string load: "…"
  property string memory: "…"
  property string gpu: "…"
  property string cores: "…"
  property string uptime: "…"

  Timer {
    interval: 5000
    running: true
    repeat: true
    onTriggered: root.refresh()
  }

  Component.onCompleted: root.refresh()

  function refresh() {
    loadFetch.running = true
    memoryFetch.running = true
    gpuFetch.running = true
    coresFetch.running = true
    uptimeFetch.running = true
  }

  Process {
    id: loadFetch
    command: ["awk", "{print $1}", "/proc/loadavg"]

    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.load = text.trim()
    }
  }

  Process {
    id: memoryFetch
    command: ["bash", "-lc", "free -m | awk '/^Mem:/ {printf \"%.0f%% used / %.0f GB total\", $3/$2*100, $2/1024}'"]

    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.memory = text.trim()
    }
  }

  Process {
    id: gpuFetch
    command: ["nvidia-smi",
              "--query-gpu=utilization.gpu,memory.used,memory.total,temperature.gpu",
              "--format=csv,noheader,nounits"]

    stdout: StdioCollector {
      waitForEnd: true

      onStreamFinished: {
        var parts = text.trim().split(",")
        if (parts.length < 4) return

        var temp = Math.round(Number(parts[3]))
        root.gpu = parts[0].trim() + "% / " + temp + "°C"
      }
    }
  }

  Process {
    id: coresFetch
    command: ["nproc"]

    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.cores = text.trim()
    }
  }

  Process {
    id: uptimeFetch
    command: ["awk", "{printf \"%dh %dm\", int($1/3600), int(($1%3600)/60)}", "/proc/uptime"]

    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.uptime = text.trim()
    }
  }
}
