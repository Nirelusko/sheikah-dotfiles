// one slate rune tile in the panel rail
import QtQuick
import qs

Rectangle {
  id: root

  property string text: ""
  property string icon: ""
  property string glyph: ""
  property bool selected: false
  signal clicked()

  width: 80
  height: 80
  radius: 10
  color: "transparent"
  border.width: !selected && rootMouse.containsMouse ? 1 : 0
  border.color: Theme.border

  // scale the glyph/icon/label to whatever size the tile ends up being
  readonly property real iconSize: Math.min(width, height) * 0.50
  readonly property int glyphSize: Math.max(16, Math.round(Math.min(width, height) * 0.34))
  readonly property int labelSize: Math.max(10, Math.round(width * 0.14))

  Image {
    anchors {
      horizontalCenter: parent.horizontalCenter
      verticalCenter: parent.verticalCenter
      verticalCenterOffset: -root.height * 0.08
    }
    visible: root.icon !== ""
    width: root.iconSize
    height: root.iconSize
    source: root.icon
    fillMode: Image.PreserveAspectFit
    smooth: true
  }

  Text {
    anchors {
      horizontalCenter: parent.horizontalCenter
      verticalCenter: parent.verticalCenter
      verticalCenterOffset: -root.height * 0.08
    }
    visible: root.icon === "" && root.glyph !== ""
    text: root.glyph
    color: root.selected ? Theme.focus : Theme.tan
    font.family: Theme.glyphFont
    font.pixelSize: root.glyphSize

    Behavior on color {
      ColorAnimation { duration: 220; easing.type: Easing.OutQuint }
    }
  }

  Text {
    anchors {
      horizontalCenter: parent.horizontalCenter
      bottom: parent.bottom
      bottomMargin: Math.max(6, Math.round(root.height * 0.09))
    }
    text: root.text
    color: root.selected ? Theme.focus : Theme.muted
    font.family: Theme.titleFont.family
    font.pixelSize: 20

    Behavior on color {
      ColorAnimation { duration: 220; easing.type: Easing.OutQuint }
    }
  }

  MouseArea {
    id: rootMouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
}
