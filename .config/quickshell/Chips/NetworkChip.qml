// wi-fi chip, opens the network panel
import Quickshell
import Quickshell.Networking
import QtQuick
import qs
import qs.Panel

Item {
  implicitWidth: netButton.implicitWidth
  implicitHeight: netButton.implicitHeight

  property var screen: null

  property var activeNetwork: {
    var devices = Networking.devices.values
    for (var i = 0; i < devices.length; i++) {
      var nets = devices[i].networks.values
      for (var j = 0; j < nets.length; j++)
        if (nets[j].connected) return nets[j]
    }
    return null
  }

  function networkText() {
    switch (Networking.connectivity) {
      case NetworkConnectivity.Full: return "Full"
      case NetworkConnectivity.Limited: return "Limited"
      case NetworkConnectivity.Portal: return "Portal"
      case NetworkConnectivity.None: return "None"
      default: return "Unknown"
    }
  }

  StatusChip {
    id: netButton

    // kit sensor icon, cyan online, gray offline
    assetSource: Qt.resolvedUrl(activeNetwork
                ? "../assets/kit/network-on-kit.svg"
                : "../assets/kit/network-off-kit.svg")
    label: activeNetwork ? activeNetwork.name : networkText()
    onClicked: Panel.toggle("network", screen)
  }
}
