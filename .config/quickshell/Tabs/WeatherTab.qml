// weather tab, hero card on top + 2x2 detail grid below
import QtQuick
import qs
import qs.Services

Item {
  id: root

  function accuracyText() {
    if (WeatherService.locationAccuracy >= 1000)
      return "±" + Math.round(WeatherService.locationAccuracy / 1000) + " km"
    return "±" + Math.round(WeatherService.locationAccuracy) + " m"
  }

  function valueText(value, suffix) {
    if (!WeatherService.available || value === undefined ||
        value === null || value === -1)
      return "—"
    return Math.round(value) + suffix
  }

  function visibilityText() {
    if (!WeatherService.available || WeatherService.visibility <= 0) return "—"
    return (WeatherService.visibility / 1000).toFixed(1) + " km"
  }

  Column {
    id: layout
    anchors.fill: parent
    anchors.margins: 8
    spacing: 8

    readonly property real heroHeight: (height - spacing * 2) * 0.36
    readonly property real gridHeight: height - heroHeight - spacing

    // big weather card up top, full width
    PanelCard {
      width: parent.width
      height: layout.heroHeight
      title: "Current Conditions"

      IllustrationWatermark {
        art: "illustration-slate"
        tone: "cyan"
        strength: 0.06
      }

      Row {
        anchors.fill: parent
        spacing: 14

        // left side, big icon and the temperature
        Image {
          anchors.verticalCenter: parent.verticalCenter
          width: 72
          height: 72
          source: Qt.resolvedUrl(
            "../assets/kit/weather-" + WeatherService.condition + "-kit.svg"
          )
          sourceSize.width: 216
          sourceSize.height: 216
          fillMode: Image.PreserveAspectFit
          smooth: true
        }

        Column {
          anchors.verticalCenter: parent.verticalCenter
          width: parent.width * 0.40
          spacing: 2

          Text {
            width: parent.width
            text: WeatherService.available
                  ? Math.round(WeatherService.temperature) + "°C" : "—"
            color: Theme.focus
            font.family: Theme.barFont.family
            font.pixelSize: 38
          }

          Text {
            width: parent.width
            text: WeatherService.available
                  ? WeatherService.description
                  : (WeatherService.loading ? "Loading…" : "No weather data")
            color: Theme.text
            font: Theme.barFont
            elide: Text.ElideRight
          }
        }

        // thin divider between the two halves
        Rectangle {
          anchors.verticalCenter: parent.verticalCenter
          width: 1
          height: parent.height * 0.72
          color: Theme.border
        }

        // right side, range and feels like
        Column {
          anchors.verticalCenter: parent.verticalCenter
          width: parent.width - (parent.width * 0.40) - 115
          spacing: 5

          InfoRow {
            label: "Feels"
            value: root.valueText(WeatherService.feelsLike, "°C")
          }

          InfoRow {
            label: "High / Low"
            value: WeatherService.available && WeatherService.high > -99
                   ? Math.round(WeatherService.high) + "° / " + Math.round(WeatherService.low) + "°"
                   : "—"
          }

          InfoRow {
            label: "UV Index"
            value: WeatherService.uvIndex < 0 ? "—"
                   : String(Math.round(WeatherService.uvIndex))
          }
        }
      }
    }

    // the 2x2 detail boxes underneath
    Grid {
      id: cards
      width: parent.width
      height: layout.gridHeight
      columns: 2
      spacing: 8

      readonly property real cellWidth: (width - spacing) / 2
      readonly property real cellHeight: (height - spacing) / 2

      PanelCard {
        width: cards.cellWidth
        height: cards.cellHeight
        title: "Air"

        Column {
          anchors.fill: parent
          spacing: 4

          InfoRow {
            label: "Humidity"
            value: root.valueText(WeatherService.humidity, "%")
          }

          InfoRow {
            label: "Cloud"
            value: root.valueText(WeatherService.cloud, "%")
          }

          InfoRow {
            label: "Precip"
            value: root.valueText(WeatherService.precipitation, " mm")
          }
        }
      }

      PanelCard {
        width: cards.cellWidth
        height: cards.cellHeight
        title: "Wind"

        Column {
          anchors.fill: parent
          spacing: 4

          InfoRow {
            label: "Speed"
            value: WeatherService.available
                   ? Math.round(WeatherService.wind) + " km/h" : "—"
          }

          InfoRow {
            label: "Direction"
            value: WeatherService.compass(WeatherService.windDir)
          }

          InfoRow {
            label: "Visibility"
            value: root.visibilityText()
          }
        }
      }

      PanelCard {
        width: cards.cellWidth
        height: cards.cellHeight
        title: "Sun"

        Column {
          anchors.fill: parent
          spacing: 4

          InfoRow {
            label: "Sunrise"
            value: WeatherService.sunrise || "—"
          }

          InfoRow {
            label: "Sunset"
            value: WeatherService.sunset || "—"
          }

          InfoRow {
            label: "Daylight"
            value: WeatherService.daylight
          }
        }
      }

      PanelCard {
        width: cards.cellWidth
        height: cards.cellHeight
        title: "Place"

        Column {
          anchors.fill: parent
          spacing: 4

          InfoRow {
            label: "Updated"
            value: WeatherService.updated || "—"
          }

          InfoRow {
            label: "Accuracy"
            value: root.accuracyText()
          }

          InfoRow {
            label: "Coords"
            value: Number(WeatherService.latitude).toFixed(1) + ", " +
                   Number(WeatherService.longitude).toFixed(1)
          }
        }
      }
    }
  }
}
