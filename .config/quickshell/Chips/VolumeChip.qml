// volume chip, scroll to change it, click to mute
import Quickshell
import Quickshell.Services.Pipewire
import QtQuick
import qs
import qs.Panel

Item {
  id: root
  implicitWidth: volButton.implicitWidth
  implicitHeight: volButton.implicitHeight

  property var screen: null

  property var audioNode: Pipewire.defaultAudioSink

  // one percent per wheel notch
  property real volumeStep: 0.01

  property int volumePct: audioNode && audioNode.audio
                          ? Math.round(audioNode.audio.volume * 100) : 0
  property bool peakActive: false
  property real displayLevel: volumePct

  Behavior on displayLevel {
    NumberAnimation { duration: 80; easing.type: Easing.OutQuad }
  }

  onVolumePctChanged: {
    if (!root.peakActive) root.displayLevel = root.volumePct
  }

  PwObjectTracker { objects: [Pipewire.defaultAudioSink] }

  // waveform follows real pipewire peaks
  PwNodePeakMonitor {
    id: peakMonitor
    node: audioNode
    enabled: true

    onPeakChanged: {
      var p = peakMonitor.peak
      var active = p > 0.005 && audioNode && audioNode.audio && !audioNode.audio.muted
      root.peakActive = !!active
      root.displayLevel = active
        ? Math.min(100, Math.round(Math.sqrt(p) * 100))
        : root.volumePct
    }
  }

  StatusChip {
    id: volButton
    // one svg per percent, plus a flat muted one
    assetSource: {
      if (audioNode && audioNode.audio && audioNode.audio.muted)
        return Qt.resolvedUrl("../assets/kit/volume-muted-kit.svg")
      var pct = Math.round(root.displayLevel)
      return Qt.resolvedUrl("../assets/kit/volume-kit-" + (pct < 10 ? "0" : "") + pct + ".svg")
    }
    label: audioNode && audioNode.audio
           ? Math.round(audioNode.audio.volume * 100) + "%"
           : "VOL"
    onClicked: Panel.toggle("audio", screen)
    onWheel: function(event) {
      if (!audioNode || !audioNode.audio) return
      var v = audioNode.audio.volume + (event.angleDelta.y > 0 ? volumeStep : -volumeStep)
      audioNode.audio.volume = Math.min(1, Math.max(0, v))
    }
  }
}
