// audio + display tab
import QtQuick
import qs
import qs.Services

Item {
  id: root

  function setBrightnessFromX(pos) {
    if (!BrightnessService.available) return
    BrightnessService.setPercent(pos / brightnessTrack.width * 100)
  }

  Column {
    id: cards
    anchors.fill: parent
    anchors.margins: 8
    spacing: 10

    readonly property real halfWidth: (width - spacing) / 2
    readonly property real rowHeight: (height - spacing * 2) / 3

    Row {
      width: parent.width
      height: cards.rowHeight
      spacing: 10

      PanelCard {
        width: cards.halfWidth
        height: parent.height
        title: "Output"

        VolumeSlider {
          width: parent.width
          title: "Volume"
          node: DashboardState.sink
        }
      }

      PanelCard {
        width: cards.halfWidth
        height: parent.height
        title: "Input"

        VolumeSlider {
          width: parent.width
          title: "Capture"
          node: DashboardState.source
        }
      }
    }

    PanelCard {
      width: parent.width
      height: cards.rowHeight
      title: "Brightness"

      Row {
        anchors.fill: parent
        spacing: 12

        Text {
          width: 64
          anchors.verticalCenter: parent.verticalCenter
          text: BrightnessService.available ? BrightnessService.percent + "%" : "—"
          color: Theme.focus
          font.family: Theme.barFont.family
          font.pixelSize: 24
        }

        Rectangle {
          id: brightnessTrack
          anchors.verticalCenter: parent.verticalCenter
          width: parent.width - 76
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
            onClicked: (mouse) => root.setBrightnessFromX(mouse.x)
            onPositionChanged: (mouse) => { if (mouse.buttons) root.setBrightnessFromX(mouse.x) }
          }
        }
      }
    }

    PanelCard {
      width: parent.width
      height: cards.rowHeight
      title: "Audio devices"

      Item {
        anchors.fill: parent

        Row {
          id: deviceRow
          anchors.fill: parent
          spacing: 6

          Repeater {
            id: deviceRepeater
            model: DashboardState.audioDevices || []

            Rectangle {
              width: (deviceRow.width - deviceRow.spacing * (Math.max(1, deviceRepeater.count) - 1)) / Math.max(1, deviceRepeater.count)
              height: deviceRow.height
              radius: 8
              color: (modelData === DashboardState.sink || modelData === DashboardState.source) ? Theme.bg : Theme.surface
              border.width: 1
              border.color: (modelData === DashboardState.sink || modelData === DashboardState.source) ? Theme.focus : Theme.border

              Column {
                anchors.fill: parent
                anchors.margins: 8
                spacing: 4

                Text {
                  width: parent.width
                  text: DashboardState.nodeLabel(modelData)
                  color: Theme.text
                  font: Theme.barFont
                  elide: Text.ElideRight
                  maximumLineCount: 2
                  wrapMode: Text.Wrap
                }

                Text {
                  width: parent.width
                  text: DashboardState.nodeDirection(modelData)
                        + ((modelData === DashboardState.sink || modelData === DashboardState.source) ? " • active" : "")
                  color: (modelData === DashboardState.sink || modelData === DashboardState.source) ? Theme.focus : Theme.muted
                  font: Theme.titleFont
                  elide: Text.ElideRight
                }
              }

              MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                  if (modelData.isSink) DashboardState.setOutput(modelData)
                  else DashboardState.setInput(modelData)
                }
              }
            }
          }
        }

        Text {
          visible: (DashboardState.audioDevices || []).length === 0
          anchors.centerIn: parent
          text: "No audio devices"
          color: Theme.muted
          font: Theme.titleFont
        }
      }
    }
  }
}
