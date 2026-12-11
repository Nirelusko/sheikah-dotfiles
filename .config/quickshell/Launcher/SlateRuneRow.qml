// decorative rune row for the slate launcher
import QtQuick

Row {
  id: root

  spacing: 14

  property var runes: [
    "../assets/kit/rune-camera-kit.svg",
    "../assets/kit/rune-cryonis-kit.svg",
    "../assets/kit/rune-cube-kit.svg",
    "../assets/kit/rune-magnesis-kit.svg",
    "../assets/kit/rune-stasis-kit.svg"
  ]

  Repeater {
    model: root.runes

    Image {
      width: 28
      height: 28
      source: Qt.resolvedUrl(modelData)
      fillMode: Image.PreserveAspectFit
      opacity: 0.85
      smooth: true
    }
  }
}
