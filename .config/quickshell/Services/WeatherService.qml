// weather data from open-meteo, position comes from geoclue
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: root

  property string latitude: "59.13118"
  property string longitude: "10.21665"
  property real locationAccuracy: 25000

  property string condition: "cloudy"
  property int code: 3
  property real temperature: 0
  property real feelsLike: 0
  property real humidity: 0
  property real wind: 0
  property real windDir: 0
  property real pressure: 0
  property real cloud: 0
  property real precipitation: 0
  property real visibility: 0
  property real uvIndex: -1
  property real high: 0
  property real low: 0
  property bool isDay: true
  property string sunrise: ""
  property string sunset: ""
  property string updated: ""
  property bool available: false
  property bool loading: true

  readonly property string apiUrl:
    "https://api.open-meteo.com/v1/forecast?latitude=" + root.latitude +
    "&longitude=" + root.longitude +
    "&current=temperature_2m,apparent_temperature,relative_humidity_2m," +
    "precipitation,cloud_cover,pressure_msl,wind_speed_10m," +
    "wind_direction_10m,visibility,uv_index,weather_code,is_day" +
    "&daily=temperature_2m_max,temperature_2m_min,sunrise,sunset&forecast_days=1" +
    "&temperature_unit=celsius&timezone=auto"

  readonly property string description: describe(root.code)
  readonly property string daylight: root.isDay ? "Day" : "Night"

  Process {
    id: locationFetch
    command: ["/home/nirelusko/.config/quickshell/scripts/weather-location.sh"]

    stdout: StdioCollector {
      waitForEnd: true

      onStreamFinished: {
        var parts = text.trim().split(/\s+/)

        if (parts.length >= 3) {
          root.latitude = parts[0]
          root.longitude = parts[1]
          root.locationAccuracy = Number(parts[2]) || 25000
        }

        weatherFetch.running = true
      }
    }

    onExited: function(exitCode, exitStatus) {
      if (exitCode !== 0)
        weatherFetch.running = true
    }
  }

  Process {
    id: weatherFetch
    command: ["curl", "-fsS", "--max-time", "8", root.apiUrl]

    stdout: StdioCollector {
      waitForEnd: true

      onStreamFinished: {
        try {
          var doc = JSON.parse(text)
          var cur = doc.current
          var day = doc.daily || {}

          root.code = cur.weather_code
          root.condition = conditionForCode(root.code)
          root.temperature = cur.temperature_2m
          root.feelsLike = cur.apparent_temperature
          root.humidity = cur.relative_humidity_2m
          root.wind = cur.wind_speed_10m
          root.windDir = cur.wind_direction_10m || 0
          root.pressure = cur.pressure_msl
          root.cloud = cur.cloud_cover
          root.precipitation = cur.precipitation || 0
          root.visibility = cur.visibility || 0
          root.uvIndex = cur.uv_index === null || cur.uv_index === undefined
                         ? -1 : cur.uv_index
          root.isDay = cur.is_day === 1
          root.high = day.temperature_2m_max && day.temperature_2m_max[0]
                      ? day.temperature_2m_max[0] : 0
          root.low = day.temperature_2m_min && day.temperature_2m_min[0]
                     ? day.temperature_2m_min[0] : 0
          root.sunrise = day.sunrise && day.sunrise[0]
                         ? day.sunrise[0].slice(11) : ""
          root.sunset = day.sunset && day.sunset[0]
                        ? day.sunset[0].slice(11) : ""
          root.updated = cur.time.slice(11)
          root.available = true
          root.loading = false
        } catch (e) {
          root.available = false
          root.loading = false
        }
      }
    }

    onExited: function(exitCode, exitStatus) {
      if (exitCode !== 0) {
        root.available = false
        root.loading = false
      }
    }
  }

  Timer {
    interval: 600000
    running: true
    repeat: true
    onTriggered: locationFetch.running = true
  }

  Component.onCompleted: locationFetch.running = true

  function conditionForCode(value) {
    if (value === 0) return "clear"
    if (value === 1 || value === 2 || value === 3) return "cloudy"
    if (value === 45 || value === 48) return "cloudy"
    if (value >= 51 && value <= 67) return "rain"
    if (value >= 71 && value <= 77) return "cloudy"
    if (value >= 80 && value <= 82) return "rain"
    if (value >= 85 && value <= 86) return "cloudy"
    if (value >= 95) return "storm"
    return "cloudy"
  }

  function describe(value) {
    if (value === 0) return "Clear"
    if (value === 1) return "Mostly clear"
    if (value === 2) return "Partly cloudy"
    if (value === 3) return "Overcast"
    if (value === 45 || value === 48) return "Fog"
    if (value >= 51 && value <= 57) return "Drizzle"
    if (value >= 61 && value <= 67) return "Rain"
    if (value >= 71 && value <= 77) return "Snow"
    if (value >= 80 && value <= 82) return "Rain showers"
    if (value >= 85 && value <= 86) return "Snow showers"
    if (value === 95) return "Thunderstorm"
    if (value === 96 || value === 99) return "Thunderstorm with hail"
    return "Cloudy"
  }

  function compass(value) {
    var points = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
    var index = Math.round((value || 0) / 45) % 8
    return points[index < 0 ? index + 8 : index]
  }
}
