// shared readings for the overview
pragma Singleton

import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import QtQuick

Singleton {
  id: root

  SystemClock {
    id: clock
    precision: SystemClock.Minutes
  }

  // binding them all keeps volume and mute live for the device list too
  PwObjectTracker { objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource].concat(Pipewire.nodes.values) }

  readonly property var date: clock.date
  readonly property var nodes: Pipewire.nodes.values

  property var preferredPlayer: null

  function choosePlayer(player) {
    root.preferredPlayer = player
  }

  readonly property var player: {
    var list = Mpris.players.values
    if (root.preferredPlayer && list.indexOf(root.preferredPlayer) !== -1)
      return root.preferredPlayer
    for (var i = 0; i < list.length; i++)
      if (list[i].isPlaying && (list[i].trackTitle || list[i].trackArtUrl))
        return list[i]
    for (var i = 0; i < list.length; i++)
      if (list[i].trackTitle || list[i].trackArtUrl)
        return list[i]
    return list.length > 0 ? list[0] : null
  }

  readonly property var playerList: Mpris.players.values

  readonly property var sink: Pipewire.defaultAudioSink
  readonly property var source: Pipewire.defaultAudioSource
  readonly property int volumePct: sink && sink.audio
                                   ? Math.round(sink.audio.volume * 100) : 0
  readonly property int sourceVolumePct: source && source.audio
                                         ? Math.round(source.audio.volume * 100) : 0

  function nodeLabel(node) {
    if (!node) return "—"
    var props = node.properties || {}
    var name = node.nickname || props["node.nickname"] ||
               props["node.description"] || props["node.name"] ||
               props["application.name"] || props["media.name"] ||
               node.description || node.name
    if (name && String(name).length > 0) return String(name)
    if (node.id !== undefined && node.id !== null) return "Node " + node.id
    return "Audio device"
  }

  function nodeDirection(node) {
    return node && node.isSink ? "Output" : "Input"
  }

  readonly property var audioDevices: {
    var out = []
    for (var i = 0; i < root.nodes.length; i++) {
      var node = root.nodes[i]
      if (node && node.audio && !node.isStream &&
          !/monitor/i.test(node.name || "")) out.push(node)
    }
    return out
  }

  readonly property var audioStreams: {
    var out = []
    for (var i = 0; i < root.nodes.length; i++) {
      var node = root.nodes[i]
      if (node && node.audio && node.isStream) out.push(node)
    }
    return out
  }

  function setOutput(node) {
    if (node) Pipewire.preferredDefaultAudioSink = node
  }

  function setInput(node) {
    if (node) Pipewire.preferredDefaultAudioSource = node
  }

  readonly property var battery: UPower.displayDevice

  function batteryPercent() {
    if (!root.battery || !root.battery.isPresent) return -1
    var p = root.battery.percentage
    // upower reports 0..1 on some builds and 0..100 on others, so clamp both ways
    if (p <= 1) p = p * 100
    return Math.round(Math.max(0, Math.min(100, p)))
  }
  readonly property var adapter: Bluetooth.defaultAdapter
  readonly property int connectedDevices: {
    var devices = Bluetooth.devices.values
    var count = 0
    for (var i = 0; i < devices.length; i++)
      if (devices[i].connected) count++
    return count
  }

  readonly property var activeNetwork: {
    var devices = Networking.devices.values
    for (var i = 0; i < devices.length; i++) {
      var nets = devices[i].networks.values
      for (var j = 0; j < nets.length; j++)
        if (nets[j].connected) return nets[j]
    }
    return null
  }

  function connectivity() {
    switch (Networking.connectivity) {
      case NetworkConnectivity.Full: return "Full"
      case NetworkConnectivity.Limited: return "Limited"
      case NetworkConnectivity.Portal: return "Portal"
      case NetworkConnectivity.None: return "None"
      default: return "Unknown"
    }
  }

  function batteryState() {
    if (!root.battery) return "No battery"
    switch (root.battery.state) {
      case UPowerDeviceState.Charging: return "Charging"
      case UPowerDeviceState.Discharging: return "Discharging"
      case UPowerDeviceState.FullyCharged: return "Fully charged"
      case UPowerDeviceState.Empty: return "Empty"
      case UPowerDeviceState.PendingCharge: return "Pending charge"
      case UPowerDeviceState.PendingDischarge: return "Pending discharge"
      default: return "Idle"
    }
  }
}
