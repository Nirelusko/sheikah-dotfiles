// workspace chips for the screen this bar lives on
import Quickshell
import Quickshell.Hyprland
import QtQuick
import qs

Item {
  property var screen
  property var monitor: Hyprland.monitorFor(screen)
  property var workspaces: Hyprland.workspaces.values.filter(function(ws) {
    return monitor && ws.monitor === monitor
  })

  implicitWidth: inner.implicitWidth
  implicitHeight: 32

  // 0 pieces, 1 triforce, 2 sheikah mix, 3 slate mix, 4 elements,
  // 5 eye, 6 plain, 7 beast runes, 8 beast images, default
  property int glyphStyle: 8
  property var beastIcons: ["medoh", "ruta", "rudania", "naboris"]
  property string gamingName: "Gaming"  // named workspace gets the Yiga crest

  function glyphCycle(style) {
    switch (style) {
      case 0: return ["l", "m", "n", "b"]
      case 1: return ["b"]
      case 2: return ["f", "d"]
      case 3: return ["a", "b", "c", "d", "f"]
      case 4: return ["l", "m", "n", "o", "p", "q", "r", "s"]
      case 5: return ["d"]
      case 7: return ["m", "i", "j", "g"]
      case 8: return [] // handled by Image below
      default: return []
    }
  }

  function workspaceGlyph(i) {
    var cycle = glyphCycle(glyphStyle)
    return cycle.length > 0 ? cycle[i % cycle.length] : ""
  }

  Row {
    id: inner
    anchors.verticalCenter: parent.verticalCenter
    spacing: 6

    Repeater {
      model: workspaces

      Rectangle {
        property bool isFocused: modelData.focused
        property bool isActive: modelData.active
        property bool isOccupied: modelData.toplevels &&
                                  modelData.toplevels.values.length > 0
        property string glyph: workspaceGlyph(index)
        property bool isGaming: modelData.name === gamingName
        property string beast: isGaming ? "yiga" : beastIcons[index % beastIcons.length]
        property bool beastDark: isFocused || isActive
        property bool showBeast: glyphStyle === 8

        width: 36
        height: 28
        radius: 9
        color: isFocused ? Theme.focus
             : isActive   ? Theme.gold
             : isOccupied ? Theme.occupied
             : Theme.surface
        border.width: modelData.urgent ? 2 : 0
        border.color: Theme.urgent

        Text {
          anchors.centerIn: parent
          visible: glyph !== ""
          text: glyph
          color: isFocused ? Theme.bg
               : isActive   ? Theme.bg
               : isOccupied ? Theme.text
               : Theme.muted
          font.family: Theme.glyphFont
          font.pixelSize: 18
        }

        Image {
          anchors.centerIn: parent
          visible: showBeast
          source: isGaming
                ? "../assets/kit/" + beast + (beastDark ? "-dark" : "") + ".png"
                : "../assets/beasts/" + beast + (beastDark ? "-dark" : "") + ".svg"
          width: 24
          height: 24
          sourceSize.width: 48
          sourceSize.height: 48
          fillMode: Image.PreserveAspectFit
          smooth: true
        }

        MouseArea {
          anchors.fill: parent
          onClicked: modelData.activate()
        }
      }
    }
  }
}
