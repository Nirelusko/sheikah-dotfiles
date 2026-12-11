// overview tab, five cards arranged in two balanced columns
import Quickshell.Networking
import QtQuick
import qs
import qs.Services

Item {
  Row {
    id: columnsRow
    anchors.fill: parent
    anchors.margins: 8
    spacing: 6

    readonly property real colWidth: (width - spacing) / 2
    readonly property real unitHeight: (height - spacing * 2) / 3

    // left column, three cards same height
    Column {
      width: columnsRow.colWidth
      height: parent.height
      spacing: columnsRow.spacing

      PanelCard {
        width: parent.width
        height: columnsRow.unitHeight
        title: "Music"

        Row {
          anchors.fill: parent
          spacing: 10

          Image {
            anchors.verticalCenter: parent.verticalCenter
            width: 52
            height: 52
            source: DashboardState.player && DashboardState.player.trackArtUrl
                    ? DashboardState.player.trackArtUrl : ""
            fillMode: Image.PreserveAspectCrop
            smooth: true
          }

          Column {
            width: parent.width - 62
            anchors.verticalCenter: parent.verticalCenter
            spacing: 3

            Text {
              width: parent.width
              text: DashboardState.player
                    ? (DashboardState.player.trackTitle || "Track") : "Nothing playing"
              color: Theme.focus
              font: Theme.barFont
              elide: Text.ElideRight
            }

            Text {
              width: parent.width
              text: DashboardState.player
                    ? (DashboardState.player.trackArtist || "Unknown") : "No active player"
              color: Theme.text
              font: Theme.titleFont
              elide: Text.ElideRight
            }
          }
        }
      }

      PanelCard {
        width: parent.width
        height: columnsRow.unitHeight
        title: "Battery"

        Column {
          anchors.fill: parent
          spacing: 2

          Text {
            width: parent.width
            text: DashboardState.batteryPercent() >= 0
                  ? DashboardState.batteryPercent() + "%" : "—"
            color: Theme.focus
            font.family: Theme.barFont.family
            font.pixelSize: 30
          }

          InfoRow {
            label: "State"
            value: DashboardState.batteryState()
          }

          InfoRow {
            label: "Rate"
            value: DashboardState.battery && DashboardState.battery.ready
                   ? DashboardState.battery.changeRate.toFixed(1) + " W" : "—"
          }
        }
      }

      PanelCard {
        width: parent.width
        height: columnsRow.unitHeight
        title: "Today"

        Column {
          anchors.fill: parent
          spacing: 4

          InfoRow {
            label: "Date"
            value: Qt.formatDateTime(DashboardState.date, "ddd d MMM")
          }

          InfoRow {
            label: "Time"
            value: Qt.formatDateTime(DashboardState.date, "HH:mm")
          }

          InfoRow {
            label: "Unread"
            value: String(NotificationService.unreadCount)
          }
        }
      }
    }

    // right column, tall weather card and the system one under it
    Column {
      width: columnsRow.colWidth
      height: parent.height
      spacing: columnsRow.spacing

      PanelCard {
        width: parent.width
        height: columnsRow.unitHeight * 2 + columnsRow.spacing
        title: "Weather"

        Column {
          anchors.fill: parent
          spacing: 6

          Row {
            width: parent.width
            spacing: 10

            Image {
              anchors.verticalCenter: parent.verticalCenter
              width: 48
              height: 48
              source: Qt.resolvedUrl(
                "../assets/kit/weather-" + WeatherService.condition + "-kit.svg"
              )
              sourceSize.width: 144
              sourceSize.height: 144
              fillMode: Image.PreserveAspectFit
              smooth: true
            }

            Column {
              width: parent.width - 58
              anchors.verticalCenter: parent.verticalCenter
              spacing: 2

              Text {
                width: parent.width
                text: WeatherService.available
                      ? Math.round(WeatherService.temperature) + "°C" : "—"
                color: Theme.focus
                font.family: Theme.barFont.family
                font.pixelSize: 30
              }

              Text {
                width: parent.width
                text: WeatherService.available
                      ? "Feels " + Math.round(WeatherService.feelsLike) + "°C" : ""
                color: Theme.muted
                font: Theme.titleFont
                elide: Text.ElideRight
              }
            }
          }

          InfoRow {
            label: "Sky"
            value: WeatherService.available ? WeatherService.description : "No data"
          }

          InfoRow {
            label: "High / Low"
            value: WeatherService.available && WeatherService.high > -99
                   ? Math.round(WeatherService.high) + "° / " + Math.round(WeatherService.low) + "°"
                   : "—"
          }

          InfoRow {
            label: "Wind"
            value: WeatherService.available
                   ? Math.round(WeatherService.wind) + " km/h " + WeatherService.compass(WeatherService.windDir)
                   : "—"
          }

          InfoRow {
            label: "Humidity"
            value: WeatherService.available && WeatherService.humidity >= 0
                   ? Math.round(WeatherService.humidity) + "%" : "—"
          }

          InfoRow {
            label: "Precip"
            value: WeatherService.available && WeatherService.precipitation >= 0
                   ? Math.round(WeatherService.precipitation) + " mm" : "—"
          }
        }
      }

      PanelCard {
        width: parent.width
        height: columnsRow.unitHeight
        title: "System"

        IllustrationWatermark {
          art: "illustration-slate"
          tone: "gold"
          strength: 0.06
        }

        Column {
          anchors.fill: parent
          spacing: 4

          InfoRow {
            label: "Load"
            value: SystemStats.load
          }

          InfoRow {
            label: "Wi-Fi"
            value: Networking.wifiEnabled ? "On" : "Off"
          }

          InfoRow {
            label: "Bluetooth"
            value: DashboardState.connectedDevices + " connected"
          }
        }
      }
    }
  }
}
