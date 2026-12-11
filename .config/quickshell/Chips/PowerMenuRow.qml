// row used by the power menu
import QtQuick
import qs

Rectangle {
  property string text: ""
  property string icon: ""
  signal clicked()

  width: parent ? parent.width : implicitWidth
  height: visible ? 34 : 0
  radius: 4
  color: rowMouse.containsMouse ? Theme.surface : "transparent"

  Image {
    id: rowIcon
    visible: icon !== ""
    anchors {
      left: parent.left
      leftMargin: 10
      verticalCenter: parent.verticalCenter
    }
    source: icon !== "" ? Qt.resolvedUrl(icon) : ""
    width: 18
    height: 18
    sourceSize.width: 36
    sourceSize.height: 36
    fillMode: Image.PreserveAspectFit
    smooth: true
  }

  Text {
    anchors {
      left: rowIcon.visible ? rowIcon.right : parent.left
      leftMargin: rowIcon.visible ? 8 : 12
      verticalCenter: parent.verticalCenter
    }
    text: parent.text
    color: Theme.text
    font: Theme.titleFont
  }

  MouseArea {
    id: rowMouse
    anchors.fill: parent
    hoverEnabled: true
    onClicked: parent.clicked()
  }
}
