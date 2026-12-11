// a small row for one device, with one flat action button
import QtQuick
import qs

Rectangle {
  id: root

  property string title: ""
  property string detail: ""
  property string actionText: ""
  property bool canClick: true
  signal clicked()

  width: parent.width
  implicitHeight: 48
  radius: 8
  color: Theme.surface

  Text {
    anchors {
      left: parent.left
      right: action.left
      top: parent.top
      leftMargin: 10
      rightMargin: 8
      topMargin: 8
    }
    text: root.title
    color: Theme.text
    font: Theme.barFont
    elide: Text.ElideRight
  }

  Text {
    anchors {
      left: parent.left
      right: action.left
      bottom: parent.bottom
      leftMargin: 10
      rightMargin: 8
      bottomMargin: 6
    }
    text: root.detail
    color: Theme.muted
    font: Theme.titleFont
    elide: Text.ElideRight
  }

  TabButton {
    id: action
    anchors {
      right: parent.right
      verticalCenter: parent.verticalCenter
      rightMargin: 8
    }
    text: root.actionText
    canClick: root.canClick
    onClicked: root.clicked()
  }
}
