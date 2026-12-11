// one card in the dashboard grid
import QtQuick
import qs

Rectangle {
  id: root

  property string title: ""
  property string value: ""
  property string detail: ""
  property string imageSource: ""

  width: 220
  height: 106
  radius: 7
  clip: true
  color: Theme.surface
  border.width: 1
  border.color: "#4D8C6D3F"

  Rectangle {
    x: 3
    y: 3
    width: parent.width - 6
    height: parent.height - 6
    radius: 4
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

  Image {
    visible: root.imageSource !== ""
    anchors {
      right: parent.right
      top: parent.top
      rightMargin: 10
      topMargin: 10
    }
    width: 42
    height: 42
    source: root.imageSource
    fillMode: Image.PreserveAspectCrop
    smooth: true
  }

  Text {
    anchors {
      left: parent.left
      top: parent.top
      leftMargin: 12
      topMargin: 10
    }
    text: root.title
    color: Theme.muted
    font: Theme.titleFont
  }

  Text {
    anchors {
      left: parent.left
      right: parent.right
      top: parent.top
      topMargin: 32
      leftMargin: 12
      rightMargin: root.imageSource !== "" ? 60 : 12
    }
    text: root.value
    color: Theme.focus
    font.family: Theme.barFont.family
    font.pixelSize: 20
    elide: Text.ElideRight
  }

  Text {
    anchors {
      left: parent.left
      right: parent.right
      bottom: parent.bottom
      leftMargin: 12
      rightMargin: root.imageSource !== "" ? 60 : 12
      bottomMargin: 10
    }
    text: root.detail
    color: Theme.text
    font: Theme.titleFont
    elide: Text.ElideRight
  }
}
