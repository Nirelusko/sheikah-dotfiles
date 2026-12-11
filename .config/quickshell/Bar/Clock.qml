// clock in the middle of the bar, click it for the dashboard
import Quickshell
import QtQuick
import qs

Item {
  id: root

  property var screen: null
  signal clicked()

  implicitWidth: label.implicitWidth
  implicitHeight: label.implicitHeight

  SystemClock {
    id: clock
    precision: SystemClock.Seconds
  }

  Text {
    id: label
    anchors.centerIn: parent
    text: Qt.formatDateTime(clock.date, "HH:mm  ddd d MMM")
    // parchment not sheikah blue, the blue is what made it feel like a hoyo menu
    color: "#E9D9AE"
    font.family: Theme.barFont.family
    font.pixelSize: Theme.barFont.pixelSize
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
}
