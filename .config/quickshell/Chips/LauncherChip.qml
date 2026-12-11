// app chip in the bar, opens the shared launcher
import Quickshell
import QtQuick
import qs
import qs.Launcher

Item {
  implicitWidth: launcherButton.implicitWidth
  implicitHeight: launcherButton.implicitHeight

  StatusChip {
    id: launcherButton
    assetSource: Qt.resolvedUrl("../assets/kit/launcher-sheikah-kit.svg")
    onClicked: Launcher.toggle()
  }
}
