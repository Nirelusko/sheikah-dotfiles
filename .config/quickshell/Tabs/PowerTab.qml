// power tab, profiles and the usual session actions
import Quickshell
import QtQuick
import qs
import qs.Services

Item {
  id: root

  readonly property real spacing: 10
  readonly property real cellWidth: (cards.width - spacing) / 2
  readonly property real smallHeight: (cards.height - spacing * 2) / 3

  Column {
    id: cards
    anchors.fill: parent
    anchors.margins: 8
    spacing: root.spacing

    PanelCard {
      width: parent.width
      height: root.smallHeight
      title: "Battery"

      Row {
        anchors.fill: parent
        spacing: 16

        Column {
          width: parent.width * 0.28
          spacing: 4

          Text {
            width: parent.width
            text: DashboardState.batteryPercent() >= 0
                  ? DashboardState.batteryPercent() + "%" : "—"
            color: Theme.focus
            font.family: Theme.barFont.family
            font.pixelSize: 30
          }

          
        }

        Column {
          width: parent.width - parent.spacing - (parent.width * 0.28)
          anchors.verticalCenter: parent.verticalCenter
          spacing: 8

          Rectangle {
            id: batteryTrack
            width: parent.width
            height: 18
            radius: 9
            color: Theme.bg
            border.width: 1
            border.color: Theme.border

            Rectangle {
              width: Math.max(0, DashboardState.batteryPercent()) / 100 * parent.width
              height: parent.height
              radius: parent.radius
              color: Theme.focus
              opacity: 0.85
            }
          }
        }
      }
    }

    Row {
      width: parent.width
      height: root.smallHeight
      spacing: root.spacing

      PanelCard {
        width: root.cellWidth
        height: parent.height
        title: "Profiles"

        Row {
          id: profileRow
          anchors.fill: parent
          spacing: 4

          Repeater {
            model: PowerProfileService.profiles

            TabButton {
              width: (profileRow.width - profileRow.spacing * (PowerProfileService.profiles.length - 1))
                     / Math.max(1, PowerProfileService.profiles.length)
              height: profileRow.height
              text: modelData
              canClick: PowerProfileService.active !== modelData
              onClicked: PowerProfileService.setProfile(modelData)
            }
          }
        }
      }

      PanelCard {
        width: root.cellWidth
        height: parent.height
        title: "Battery time"

        Column {
          anchors.fill: parent
          spacing: 4

          Text {
            width: parent.width
            text: {
              if (!DashboardState.battery) return "—"
              var s = DashboardState.batteryState() === "Charging"
                      ? DashboardState.battery.timeToFull
                      : DashboardState.battery.timeToEmpty
              if (!s || s <= 0) return "—"
              var minutes = Math.round(s / 60)
              if (minutes < 60) return minutes + " min"
              return Math.floor(minutes / 60) + " h " + (minutes % 60) + " min"
            }
            color: Theme.focus
            font.family: Theme.barFont.family
            font.pixelSize: 28
          }

          Text {
            width: parent.width
            text: DashboardState.batteryState() === "Charging" ? "Until full" : "Until empty"
            color: Theme.muted
            font: Theme.titleFont
          }
        }
      }
    }

    PanelCard {
      width: parent.width
      height: root.smallHeight
      title: "Actions"

      IllustrationWatermark {
        art: "illustration-sword"
        tone: "gold"
        strength: 0.06
      }

      Row {
        id: actionRow
        anchors.fill: parent
        spacing: 4

        Repeater {
          id: actionRepeater
          model: [
            { label: "Lock",        cmd: ["hyprlock"] },
            { label: "Suspend",     cmd: ["systemctl", "suspend"] },
            { label: "Logout",      cmd: ["bash", "-lc", "loginctl terminate-session $XDG_SESSION_ID"] },
            { label: "Soft reboot", cmd: ["systemctl", "soft-reboot"] },
            { label: "Reboot",      cmd: ["systemctl", "reboot"] },
            { label: "Shutdown",    cmd: ["systemctl", "poweroff"] }
          ]

          TabButton {
            width: (actionRow.width - actionRow.spacing * (actionRepeater.count - 1))
                   / Math.max(1, actionRepeater.count)
            height: actionRow.height
            text: modelData.label
            onClicked: Quickshell.execDetached(modelData.cmd)
          }
        }
      }
    }
  }
}
