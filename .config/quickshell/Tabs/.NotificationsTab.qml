// notifications tab, a short list plus the controls beside it
import QtQuick
import qs
import qs.Services

Item {
  id: root

  Row {
    id: layout
    anchors.fill: parent
    anchors.margins: 8
    spacing: 10

    PanelCard {
      width: (layout.width - layout.spacing) * 0.64
      height: parent.height
      title: "Recent"

      Column {
        anchors.fill: parent
        spacing: 6

        Repeater {
          model: NotificationService.server.trackedNotifications.values.slice(0, 3)

          Rectangle {
            width: parent.width
            height: 72
            radius: 8
            color: Theme.bg
            border.width: 1
            border.color: Theme.border

            MouseArea {
              anchors.fill: parent
              onClicked: NotificationService.markRead(modelData)
            }

            Column {
              anchors {
                fill: parent
                margins: 8
              }
              spacing: 2

              Text {
                width: parent.width
                text: modelData.appName || "Notification"
                color: Theme.accent
                font: Theme.titleFont
                elide: Text.ElideRight
              }

              Text {
                width: parent.width
                text: modelData.summary || ""
                color: modelData.urgency === 2 ? Theme.urgent : Theme.text
                font.family: Theme.barFont.family
                font.pixelSize: Theme.barFont.pixelSize
                font.bold: !NotificationService.isRead(modelData.id)
                elide: Text.ElideRight
              }

              Text {
                width: parent.width
                text: modelData.body && modelData.body !== modelData.summary
                      ? modelData.body : ""
                color: Theme.muted
                font: Theme.titleFont
                elide: Text.ElideRight
              }
            }
          }
        }

        Text {
          width: parent.width
          visible: NotificationService.notificationCount === 0
          text: "Nothing to show"
          color: Theme.muted
          font: Theme.titleFont
          horizontalAlignment: Text.AlignHCenter
        }
      }
    }

    Column {
      width: (layout.width - layout.spacing) * 0.36
      height: parent.height
      spacing: 10

      PanelCard {
        width: parent.width
        height: (parent.height - parent.spacing * 2) / 3
        title: "Summary"

        IllustrationWatermark {
          art: "illustration-rupee"
          tone: "cyan"
          strength: 0.08
        }

        Column {
          anchors.fill: parent
          spacing: 4

          InfoRow {
            label: "Total"
            value: String(NotificationService.notificationCount)
          }

          InfoRow {
            label: "Unread"
            value: String(NotificationService.unreadCount)
          }
        }
      }

      PanelCard {
        width: parent.width
        height: (parent.height - parent.spacing * 2) / 3
        title: "Do not disturb"

        Column {
          anchors.fill: parent
          spacing: 8

          TabButton {
            text: NotificationService.dnd ? "DND on" : "DND off"
            onClicked: NotificationService.toggleDnd()
          }

          Text {
            width: parent.width
            text: NotificationService.dnd
                  ? "New notices are dropped" : "New notices are tracked"
            color: Theme.muted
            font: Theme.titleFont
            wrapMode: Text.Wrap
          }
        }
      }

      PanelCard {
        width: parent.width
        height: (parent.height - parent.spacing * 2) / 3
        title: "Cleanup"

        Column {
          anchors.fill: parent
          spacing: 8

          TabButton {
            text: "Mark all read"
            canClick: NotificationService.unreadCount > 0
            onClicked: NotificationService.markAllRead()
          }

          TabButton {
            text: "Clear all"
            canClick: NotificationService.notificationCount > 0
            onClicked: NotificationService.clearAll()
          }
        }
      }
    }
  }
}
