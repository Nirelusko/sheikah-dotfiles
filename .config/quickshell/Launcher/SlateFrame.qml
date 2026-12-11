// slate body and kit decorations, launcher.qml puts the app list on top
import QtQuick
import qs

Item {
  id: frame

  property real eyeOpacity: 0.22
  property real eyeOffsetY: 58
  property real artOpacity: 0.08
  property color bodyColor: Theme.bg
  property color screenColor: "#E61E1A15"
  property color edgeColor: "#8C6D3F"
  property color stripColor: Theme.gold

  // body, same stone gradient as the bar slab
  Rectangle {
    anchors.fill: parent
    radius: 22
    gradient: Gradient {
      GradientStop { position: 0; color: "#474133" }
      GradientStop { position: 0.55; color: "#332E25" }
      GradientStop { position: 1; color: "#26221B" }
    }
    border.width: 2
    border.color: frame.edgeColor
  }

  // inner screen, warm dark now instead of blue-black
  Rectangle {
    anchors.fill: parent
    anchors.margins: 16
    radius: 14
    color: frame.screenColor
    border.width: 1
    border.color: "#4D8C6D3F"
  }

  // second line inside the screen, slate containers all double up
  Rectangle {
    anchors.fill: parent
    anchors.margins: 20
    radius: 11
    color: "transparent"
    border.width: 1
    border.color: "#33C89D54"
  }

  // faint kit line art, cropped so the eye stays in the middle
  Image {
    anchors.fill: parent
    anchors.margins: 18
    source: Qt.resolvedUrl("../assets/kit/launcher-slate-art.svg")
    fillMode: Image.PreserveAspectCrop
    opacity: frame.artOpacity
    smooth: true
  }

  // middle eye, sits behind the app list, nudged down to clear the search bar
  Image {
    anchors.centerIn: parent
    anchors.verticalCenterOffset: frame.eyeOffsetY
    width: Math.min(parent.width * 0.34, 250)
    height: width * 0.92
    source: Qt.resolvedUrl("../assets/kit/launcher-sheikah-kit.svg")
    fillMode: Image.PreserveAspectFit
    opacity: frame.eyeOpacity
    smooth: true
  }

  // corner brackets, one svg turned four ways
  Repeater {
    model: 4

    Image {
      width: 42
      height: 42
      rotation: index * 90
      source: Qt.resolvedUrl("../assets/kit/slate-corner-kit.svg")
      fillMode: Image.PreserveAspectFit
      smooth: true

      x: index === 1 || index === 2 ? frame.width - width - 12 : 12
      y: index === 2 || index === 3 ? frame.height - height - 12 : 12
    }
  }

  // side ornaments, mirrored
  Repeater {
    model: 2

    Image {
      width: 14
      height: 64
      y: (frame.height - height) / 2
      x: index === 0 ? 8 : frame.width - width - 8
      rotation: index === 0 ? 0 : 180
      source: Qt.resolvedUrl("../assets/kit/slate-edge-kit.svg")
      fillMode: Image.PreserveAspectFit
      opacity: 0.7
      smooth: true
    }
  }

  // orange edge strips, kit has no strip svg so these are plain rects
  Repeater {
    model: 4

    Rectangle {
      width: 3
      height: 50
      radius: 1.5
      color: frame.stripColor
      opacity: 0.85

      x: index < 2 ? 4 : frame.width - width - 4
      y: index % 2 === 0 ? 38 : frame.height - height - 38
    }
  }
}
