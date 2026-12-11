// one pipewire volume track, used for both output and input
import QtQuick
import qs

Item {
  id: root

  property string title: "Volume"
  property var node: null

  readonly property var audio: root.node && root.node.audio ? root.node.audio : null
  readonly property int percent: root.audio ? Math.round(root.audio.volume * 100) : 0

  function setFromX(pos) {
    if (!root.audio) return
    root.audio.volume = Math.min(1, Math.max(0, pos / track.width))
  }

  function step(delta) {
    if (!root.audio) return
    root.audio.volume = Math.min(1, Math.max(0, root.audio.volume + delta))
  }

  implicitHeight: column.implicitHeight

  Column {
    id: column
    width: parent.width
    spacing: 6

    Item {
      width: parent.width
      height: 20

      Text {
        anchors {
          left: parent.left
          verticalCenter: parent.verticalCenter
        }
        text: root.title
        color: Theme.text
        font: Theme.barFont
      }

      Text {
        anchors {
          right: parent.right
          verticalCenter: parent.verticalCenter
        }
        text: root.audio && root.audio.muted ? "muted" : root.percent + "%"
        color: Theme.focus
        font: Theme.barFont
      }
    }

    Rectangle {
      id: track
      width: parent.width
      height: 16
      radius: 8
      color: Theme.surface
      border.width: 1
      border.color: Theme.border
      opacity: root.audio ? 1 : 0.4

      Rectangle {
        width: root.percent / 100 * parent.width
        height: parent.height
        radius: parent.radius
        color: Theme.focus
        opacity: 0.75
      }

      MouseArea {
        anchors.fill: parent
        enabled: !!root.audio
        onClicked: (mouse) => root.setFromX(mouse.x)
        onPositionChanged: (mouse) => { if (mouse.buttons) root.setFromX(mouse.x) }
      }
    }

    Row {
      spacing: 8

      TabButton {
        text: "− 5%"
        canClick: !!root.audio
        onClicked: root.step(-0.05)
      }

      TabButton {
        text: root.audio && root.audio.muted ? "Unmute" : "Mute"
        canClick: !!root.audio
        onClicked: { if (root.audio) root.audio.muted = !root.audio.muted }
      }

      TabButton {
        text: "+ 5%"
        canClick: !!root.audio
        onClicked: root.step(0.05)
      }
    }
  }
}
