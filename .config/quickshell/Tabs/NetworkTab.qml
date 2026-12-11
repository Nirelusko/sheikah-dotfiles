// network tab, 2x2 grid filling the full panel
import Quickshell.Networking
import QtQuick
import qs
import qs.Services

Item {
  Grid {
    id: cards
    anchors.fill: parent
    anchors.margins: 8
    columns: 2
    spacing: 10

    readonly property real cellWidth: (width - spacing) / 2
    readonly property real cellHeight: (height - spacing) / 2

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Link"

      Row {
        anchors.fill: parent
        spacing: 10

        Image {
          anchors.verticalCenter: parent.verticalCenter
          width: 48
          height: 48
          source: Qt.resolvedUrl(
            DashboardState.activeNetwork
            ? "../assets/kit/network-on-kit.svg"
            : "../assets/kit/network-off-kit.svg"
          )
          sourceSize.width: 96
          sourceSize.height: 96
          fillMode: Image.PreserveAspectFit
          smooth: true
        }

        Column {
          width: parent.width - 58
          anchors.verticalCenter: parent.verticalCenter
          spacing: 3

          Text {
            width: parent.width
            text: DashboardState.activeNetwork
                  ? DashboardState.activeNetwork.name : "No connection"
            color: Theme.focus
            font: Theme.barFont
            elide: Text.ElideRight
          }

          Text {
            width: parent.width
            text: DashboardState.connectivity()
            color: Theme.muted
            font: Theme.titleFont
          }
        }
      }
    }

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Signal"

      Column {
        anchors.fill: parent
        spacing: 4

        Text {
          width: parent.width
          text: DashboardState.activeNetwork
                ? Math.round((DashboardState.activeNetwork.signalStrength || 0) * 100) + "%"
                : "—"
          color: Theme.focus
          font.family: Theme.barFont.family
          font.pixelSize: 32
        }

        Text {
          width: parent.width
          text: "Link strength"
          color: Theme.muted
          font: Theme.titleFont
        }
      }
    }

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Wi-Fi"

      Column {
        anchors.fill: parent
        spacing: 8

        TabButton {
          width: parent.width
          text: Networking.wifiEnabled ? "Turn Wi-Fi off" : "Turn Wi-Fi on"
          onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
        }

        InfoRow {
          label: "Power"
          value: Networking.wifiEnabled ? "On" : "Off"
        }
      }
    }

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Connectivity"

      Column {
        anchors.fill: parent
        spacing: 4

        InfoRow {
          label: "State"
          value: DashboardState.connectivity()
        }

        InfoRow {
          label: "Active link"
          value: DashboardState.activeNetwork
                 ? DashboardState.activeNetwork.name : "none"
        }

        InfoRow {
          label: "Manager"
          value: "NetworkManager"
        }
      }
    }
  }
}
