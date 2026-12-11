// battery tab, readings split into cards so nothing hides below the fold
import QtQuick
import qs
import qs.Services

Item {
  function timeText(seconds) {
    if (!seconds || seconds <= 0) return "—"
    var minutes = Math.round(seconds / 60)
    if (minutes < 60) return minutes + " min"
    return Math.floor(minutes / 60) + " h " + (minutes % 60) + " min"
  }

  Grid {
    id: cards
    anchors.fill: parent
    anchors.margins: 8
    columns: 2
    spacing: 10

    readonly property real cellWidth: (width - spacing) / 2
    readonly property real cellHeight: (height - spacing * 2) / 3

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Charge"

      Row {
        anchors.fill: parent
        spacing: 10

        Image {
          anchors.verticalCenter: parent.verticalCenter
          width: 48
          height: 48
          source: Qt.resolvedUrl("../assets/kit/power-spur-kit.svg")
          sourceSize.width: 96
          sourceSize.height: 96
          fillMode: Image.PreserveAspectFit
          smooth: true
        }

        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: DashboardState.batteryPercent() >= 0
                ? DashboardState.batteryPercent() + "%" : "—"
          color: Theme.focus
          font.family: Theme.barFont.family
          font.pixelSize: 32
        }
      }
    }

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "State"

      Column {
        anchors.fill: parent
        spacing: 4

        Text {
          width: parent.width
          text: DashboardState.batteryState()
          color: Theme.focus
          font: Theme.barFont
          elide: Text.ElideRight
        }

        InfoRow {
          label: "Present"
          value: DashboardState.battery && DashboardState.battery.isPresent
                 ? "Yes" : "No"
        }
      }
    }

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Rate"

      Column {
        anchors.fill: parent
        spacing: 4

        Text {
          width: parent.width
          text: DashboardState.battery && DashboardState.battery.ready
                ? DashboardState.battery.changeRate.toFixed(1) + " W" : "—"
          color: Theme.focus
          font.family: Theme.barFont.family
          font.pixelSize: 28
        }

        Text {
          width: parent.width
          text: "Current draw or charge"
          color: Theme.muted
          font: Theme.titleFont
        }
      }
    }

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Time left"

      Column {
        anchors.fill: parent
        spacing: 4

        Text {
          width: parent.width
          text: DashboardState.battery
                ? timeText(DashboardState.batteryState() === "Charging"
                  ? DashboardState.battery.timeToFull
                  : DashboardState.battery.timeToEmpty) : "—"
          color: Theme.focus
          font.family: Theme.barFont.family
          font.pixelSize: 24
        }

        Text {
          width: parent.width
          text: DashboardState.batteryState() === "Charging"
                ? "Until full" : "Until empty"
          color: Theme.muted
          font: Theme.titleFont
        }
      }
    }

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Health"

      Column {
        anchors.fill: parent
        spacing: 4

        Text {
          width: parent.width
          text: {
            if (!DashboardState.battery || !DashboardState.battery.healthSupported) return "—"
            var h = DashboardState.battery.healthPercentage
            if (h <= 1) h = h * 100
            return Math.round(h) + "%"
          }
          color: Theme.focus
          font.family: Theme.barFont.family
          font.pixelSize: 30
        }

        Text {
          width: parent.width
          text: DashboardState.battery && DashboardState.battery.healthSupported
                ? "Charge capacity" : "Not reported by this battery"
          color: Theme.muted
          font: Theme.titleFont
        }
      }
    }

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Profile"

      Column {
        anchors.fill: parent
        spacing: 4

        Text {
          width: parent.width
          text: PowerProfileService.active
          color: Theme.focus
          font: Theme.barFont
          elide: Text.ElideRight
        }

        InfoRow {
          label: "Profiles"
          value: String(PowerProfileService.profiles.length)
        }

        InfoRow {
          label: "Where"
          value: "Power tab"
        }
      }
    }
  }
}
