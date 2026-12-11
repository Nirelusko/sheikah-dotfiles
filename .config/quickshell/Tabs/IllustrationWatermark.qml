// faint illustration behind card content, swap art or tone to change the picture
import QtQuick

Image {
  id: root

  property string art: "illustration-slate"
  property string tone: "gold"
  property real strength: 0.07

  anchors.fill: parent
  anchors.margins: 4
  source: Qt.resolvedUrl("../assets/kit/illustrations/" + root.art + "-" + root.tone + ".svg")
  fillMode: Image.PreserveAspectCrop
  opacity: root.strength
  smooth: true
}
