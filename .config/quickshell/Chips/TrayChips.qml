// live tray icons, items show up while their apps are running
import Quickshell.Services.SystemTray
import QtQuick
import qs

Row {
  id: trayRow

  // bar passes its window in, display() needs it for menu placement
  property var menuWindow: null

  spacing: 6

  Repeater {
    model: SystemTray.items

    StatusChip {
      id: trayChip

      imageSource: modelData.icon

      // some tray apps are menu-only, activate does nothing on those
      onClicked: {
        if (modelData.onlyMenu)
          trayChip.openMenu(0, trayChip.height)
        else
          modelData.activate()
      }

      onRightClicked: (mouse) => trayChip.openMenu(mouse.x, mouse.y)

      function openMenu(x, y) {
        if (!modelData.hasMenu) {
          modelData.secondaryActivate()
          return
        }
        // display wants coords relative to the bar window, not the chip
        var p = trayChip.mapToItem(trayRow.menuWindow.contentItem, x, y)
        modelData.display(trayRow.menuWindow, p.x, p.y)
      }
    }
  }
}
