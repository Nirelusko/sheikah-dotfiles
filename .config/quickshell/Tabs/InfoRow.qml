// label and value on one line, both slots keep room so nothing vanishes
import QtQuick
import qs

Item {
  id: root

  property string label: ""
  property string value: ""

  height: 24
  width: parent ? parent.width : 200

  Text {
    anchors {
      left: parent.left
      verticalCenter: parent.verticalCenter
    }
    width: root.width * 0.45
    text: root.label
    color: Theme.muted
    font: Theme.titleFont
    elide: Text.ElideRight
  }

  Text {
    anchors {
      right: parent.right
      verticalCenter: parent.verticalCenter
    }
    width: root.width * 0.5
    text: root.value
    color: Theme.text
    font: Theme.barFont
    horizontalAlignment: Text.AlignRight
    elide: Text.ElideRight
  }
}
