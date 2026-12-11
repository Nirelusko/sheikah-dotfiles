// flat button for the tab controls
import QtQuick
import qs

Rectangle {
  id: root

  property string text: ""
  property bool canClick: true
  signal clicked()

  implicitWidth: buttonLabel.implicitWidth + 18
  implicitHeight: 30
  radius: 7
  clip: true
  color: root.canClick && buttonMouse.containsMouse ? Theme.surface : "transparent"
  border.width: root.canClick ? 1 : 0
  border.color: Theme.border
  opacity: root.canClick ? 1 : 0.45

  Text {
    id: buttonLabel
    anchors.centerIn: parent
    width: parent.width - 8
    text: root.text
    color: root.canClick ? Theme.text : Theme.muted
    font: Theme.titleFont
    elide: Text.ElideRight
  }

  MouseArea {
    id: buttonMouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: root.canClick ? Qt.PointingHandCursor : Qt.ArrowCursor
    onClicked: { if (root.canClick) root.clicked() }
  }
}
