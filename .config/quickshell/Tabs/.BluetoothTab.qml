// bluetooth tab, adapter, counts and the first known devices
import Quickshell.Bluetooth
import QtQuick
import qs
import qs.Services

Item {
  id: root

  function pairedCount() {
    var list = Bluetooth.devices.values
    var n = 0
    for (var i = 0; i < list.length; i++)
      if (list[i].paired) n++
    return n
  }

  Grid {
    id: cards
    anchors.fill: parent
    anchors.margins: 8
    columns: 2
    spacing: 10

    readonly property real cellWidth: (width - spacing) / 2
    readonly property real cellHeight: (height - spacing * 2) / 3

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Adapter"

      Column {
        anchors.fill: parent
        spacing: 4

        Text {
          width: parent.width
          text: DashboardState.adapter
                ? (DashboardState.adapter.enabled ? "On" : "Off") : "None"
          color: Theme.focus
          font: Theme.barFont
        }

        InfoRow {
          label: "Devices"
          value: String(Bluetooth.devices.values.length)
        }
      }
    }

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Switch"

      Column {
        anchors.fill: parent
        spacing: 8

        TabButton {
          text: DashboardState.adapter && DashboardState.adapter.enabled
                ? "Turn Bluetooth off" : "Turn Bluetooth on"
          canClick: !!DashboardState.adapter
          onClicked: DashboardState.adapter.enabled = !DashboardState.adapter.enabled
        }

        InfoRow {
          label: "Power"
          value: DashboardState.adapter && DashboardState.adapter.enabled ? "On" : "Off"
        }
      }
    }

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Connections"

      Column {
        anchors.fill: parent
        spacing: 4

        InfoRow {
          label: "Connected"
          value: String(DashboardState.connectedDevices)
        }

        InfoRow {
          label: "Paired"
          value: String(root.pairedCount())
        }

        InfoRow {
          label: "Known"
          value: String(Bluetooth.devices.values.length)
        }
      }
    }

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Devices"

      Column {
        anchors.fill: parent
        spacing: 4

        Repeater {
          model: Bluetooth.devices.values.slice(0, 1)

          DeviceRow {
            title: modelData.name || modelData.deviceName || "Unknown device"
            detail: modelData.connected ? "Connected" : (modelData.paired ? "Paired" : "New")
            actionText: modelData.connected ? "Disconnect" : "Connect"
            canClick: DashboardState.adapter && DashboardState.adapter.enabled &&
                      modelData.paired
            onClicked: modelData.connected = !modelData.connected
          }
        }

        Text {
          width: parent.width
          text: Bluetooth.devices.values.length > 1
                ? "+ " + (Bluetooth.devices.values.length - 1) + " more"
                : (Bluetooth.devices.values.length === 0 ? "No known devices" : "")
          color: Theme.muted
          font: Theme.titleFont
        }
      }
    }

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Audio link"

      Column {
        anchors.fill: parent
        spacing: 4

        InfoRow {
          label: "Headset"
          value: DashboardState.connectedDevices > 0 ? "Linked" : "None"
        }

        InfoRow {
          label: "Source"
          value: DashboardState.nodeLabel(DashboardState.source)
        }

        InfoRow {
          label: "Sink"
          value: DashboardState.nodeLabel(DashboardState.sink)
        }
      }
    }

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Hardware"

      Column {
        anchors.fill: parent
        spacing: 4

        InfoRow {
          label: "Backend"
          value: "BlueZ"
        }

        InfoRow {
          label: "Adapter"
          value: DashboardState.adapter ? "Present" : "None"
        }

        InfoRow {
          label: "Auto connect"
          value: "On"
        }
      }
    }
  }
}
