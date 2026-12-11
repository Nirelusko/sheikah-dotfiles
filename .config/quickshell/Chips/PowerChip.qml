// power chip, opens the full power panel
import QtQuick
import qs
import qs.Panel

Item {
  implicitWidth: powerButton.implicitWidth
  implicitHeight: powerButton.implicitHeight

  property var screen: null

  StatusChip {
    id: powerButton
    assetSource: Qt.resolvedUrl("../assets/kit/power-spur-kit.svg")
    onClicked: Panel.toggle("power", screen)
  }
}
