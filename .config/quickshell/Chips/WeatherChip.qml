// weather chip, click it to open the weather tab
import Quickshell
import QtQuick
import qs
import qs.Panel
import qs.Services

StatusChip {
  id: weatherButton

  property var screen: null

  assetSource: Qt.resolvedUrl(
    "../assets/kit/weather-" + WeatherService.condition + "-kit.svg"
  )
  label: WeatherService.available
         ? Math.round(WeatherService.temperature) + "°"
         : (WeatherService.loading ? "···" : "N/A")

  onClicked: Panel.toggle("weather", screen)
}
