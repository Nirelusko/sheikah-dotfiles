// shrine trim mark, kit shape with a faint metal base and an in-game colour pulse
import QtQuick

Item {
  id: root

  property string file: ""
  property string tone: "gold"
  property bool pulse: false
  property color tint: "#45caff"
  property real markWidth: 20
  property real markHeight: 20
  property real strength: 0.56
  property real tilt: 0

  // 0 is full cyan, 1 is full orange, same drift as the wall nodes
  readonly property real warm: Math.max(0, Math.min(1, (tint.r - tint.b + 0.73) / 1.56))

  width: markWidth
  height: markHeight
  rotation: tilt
  opacity: strength

  Image {
    anchors.fill: parent
    source: Qt.resolvedUrl("../assets/kit/deco/" + root.file + "-" + root.tone + ".svg")
    sourceSize.width: Math.round(parent.width * 3)
    sourceSize.height: Math.round(parent.height * 3)
    fillMode: Image.PreserveAspectFit
    smooth: true
    opacity: root.pulse ? 0.32 : 1
  }

  Image {
    anchors.fill: parent
    visible: root.pulse
    source: Qt.resolvedUrl("../assets/kit/deco/" + root.file + "-cyan.svg")
    sourceSize.width: Math.round(parent.width * 3)
    sourceSize.height: Math.round(parent.height * 3)
    fillMode: Image.PreserveAspectFit
    smooth: true
    opacity: (1 - root.warm) * 0.72
  }

  Image {
    anchors.fill: parent
    visible: root.pulse
    source: Qt.resolvedUrl("../assets/kit/deco/" + root.file + "-orange.svg")
    sourceSize.width: Math.round(parent.width * 3)
    sourceSize.height: Math.round(parent.height * 3)
    fillMode: Image.PreserveAspectFit
    smooth: true
    opacity: root.warm * 0.72
  }
}
