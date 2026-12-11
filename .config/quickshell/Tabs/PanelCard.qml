// one framed tile in the slate panel, drop any content into it
import QtQuick
import qs

Rectangle {
  id: root

  property string title: ""
  default property alias content: body.data

  radius: 8
  color: Theme.surface
  border.width: 1
  border.color: "#4D8C6D3F"
  clip: true

  // inner line + top edge, same compartment language as the bar
  Rectangle {
    x: 3
    y: 3
    width: parent.width - 6
    height: parent.height - 6
    radius: 5
    color: "transparent"
    border.width: 1
    border.color: "#2E8C6D3F"
  }

  Rectangle {
    x: 12
    width: parent.width - 24
    y: 2
    height: 1
    color: "#8C6D3F"
    opacity: 0.35
  }

  Item {
    anchors.fill: parent
    anchors.margins: 10

    Text {
      id: titleText
      anchors {
        left: parent.left
        right: parent.right
        top: parent.top
      }
      text: root.title
      color: Theme.muted
      font: Theme.titleFont
      elide: Text.ElideRight
    }

    Item {
      id: body
      clip: true
      anchors {
        left: parent.left
        right: parent.right
        top: titleText.bottom
        bottom: parent.bottom
        topMargin: 6
      }
    }
  }
}
