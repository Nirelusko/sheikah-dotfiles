// display tab, backlight if there is one, plus the screens we can see
import Quickshell
import QtQuick
import qs
import qs.Panel
import qs.Services

Item {
  id: root

  function setFromX(pos) {
    if (!BrightnessService.available) return
    BrightnessService.setPercent(pos / track.width * 100)
  }

  Grid {
    id: cards
    anchors.fill: parent
    anchors.margins: 8
    columns: 2
    spacing: 10

    readonly property real cellWidth: (width - spacing)
    readonly property real cellHeight: (height - spacing * 2) / 3

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Brightness"

      Column {
        anchors.fill: parent
        spacing: 6

        Text {
          width: parent.width
          text: BrightnessService.available ? BrightnessService.percent + "%" : "—"
          color: Theme.focus
          font.family: Theme.barFont.family
          font.pixelSize: 28
        }

        Rectangle {
          id: track
          width: parent.width
          height: 16
          radius: 8
          color: Theme.bg
          border.width: 1
          border.color: Theme.border
          opacity: BrightnessService.available ? 1 : 0.4

          Rectangle {
            width: BrightnessService.percent / 100 * parent.width
            height: parent.height
            radius: parent.radius
            color: Theme.focus
            opacity: 0.8
          }

          MouseArea {
            anchors.fill: parent
            enabled: BrightnessService.available
            onClicked: root.setFromX(mouse.x)
            onPositionChanged: { if (mouse.buttons) root.setFromX(mouse.x) }
          }
        }
      }
    }
  }
}
