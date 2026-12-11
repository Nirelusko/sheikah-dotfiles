// bar layout, widgets are in their own files, this file puts them where theyre supposed to be
import Quickshell
import QtQuick
import qs
import qs.Launcher
import qs.Panel
import qs.Chips

Scope {
  // a compartment on the slab. widgets go in, it sizes itself around them.
  // double border like every container on the slate screen
  component Island: Item {
    default property alias content: inner.data
    implicitWidth: inner.implicitWidth + 24
    implicitHeight: 38

    Rectangle {
      anchors.fill: parent
      radius: 7
      color: "#FF322C22"
      border.width: 1
      border.color: "#66c89d54"
    }

    // inner border, second line inside the first
    Rectangle {
      x: 3
      y: 3
      width: parent.width - 6
      height: parent.height - 6
      radius: 4
      color: "transparent"
      border.width: 1
      border.color: "#4D8C6D3F"
    }

    // chiseled bottom edge, stone slabs catch light on top and shade below
    Rectangle {
      x: 10
      width: parent.width - 20
      y: parent.height - 3
      height: 1
      color: "#33000000"
    }

    // hairline along the top edge, same idea as the slate frame
    Rectangle {
      x: 14
      width: parent.width - 28
      y: 2
      height: 1
      color: "#8c6d3f"
      opacity: 0.65
    }

    // corner marks squeezed into the corners
    BronzeMark {
      x: 3
      y: 3
      file: "slate-corner-kit"
      markWidth: 12
      markHeight: 12
      tone: "gold"
      strength: 0.55
    }

    BronzeMark {
      x: parent.width - 15
      y: 3
      file: "slate-corner-kit"
      markWidth: 12
      markHeight: 12
      tilt: 90
      tone: "gold"
      strength: 0.55
    }

    BronzeMark {
      x: 3
      y: parent.height - 15
      file: "slate-corner-kit"
      markWidth: 12
      markHeight: 12
      tilt: 270
      tone: "bronze"
      strength: 0.5
    }

    BronzeMark {
      x: parent.width - 15
      y: parent.height - 15
      file: "slate-corner-kit"
      markWidth: 12
      markHeight: 12
      tilt: 180
      tone: "bronze"
      strength: 0.5
    }

    Row {
      id: inner
      anchors.centerIn: parent
      spacing: 8
    }
  }

  // thin bronze rule between groups
  component Divider: Item {
    implicitWidth: 9
    implicitHeight: 32

    Rectangle {
      anchors.centerIn: parent
      width: 1
      height: 18
      color: "#8c6d3f"
      opacity: 0.6
    }
  }

  Variants {
    model: Quickshell.screens

    PanelWindow {
      id: barWindow
      required property var modelData
      screen: modelData

      anchors {
        top: true
        left: true
        right: true
      }
      // one long slab again, compartments sit on top of it
      implicitHeight: 50
      color: "transparent"

      Item {
        id: barInner
        anchors.fill: parent

        // tried floating it inset from the edges, square ends just look
        // chopped off. back to near edge to edge, slab was better full width
        anchors.leftMargin: 10
        anchors.rightMargin: 10

        // the slab itself, dark stone with the light falling from above.
        // seams every 260px so it reads as joined blocks, not one flat ui bar
        Rectangle {
          anchors.fill: parent
          gradient: Gradient {
            GradientStop { position: 0; color: "#474133" }
            GradientStop { position: 0.55; color: "#332E25" }
            GradientStop { position: 1; color: "#26221B" }
          }
        }

        Repeater {
          model: Math.floor(parent.width / 260)

          Rectangle {
            x: 150 + index * 260
            y: 4
            width: 1
            height: parent.height - 8
            color: "#000000"
            opacity: 0.22
          }
        }

        Repeater {
          model: Math.floor(parent.width / 260)

          Rectangle {
            x: 151 + index * 260
            y: 4
            width: 1
            height: parent.height - 8
            color: "#ffffff"
            opacity: 0.035
          }
        }

        // slab edges, gold line up top and bronze underneath.
        // second line just inside it, same double frame as the compartments
        Rectangle {
          x: 12
          width: parent.width - 24
          y: 2
          height: 1
          color: "#c89d54"
          opacity: 0.5
        }

        Rectangle {
          x: 12
          width: parent.width - 24
          y: 5
          height: 1
          color: "#8c6d3f"
          opacity: 0.28
        }

        Rectangle {
          x: 12
          width: parent.width - 24
          y: parent.height - 6
          height: 1
          color: "#8c6d3f"
          opacity: 0.28
        }

        Rectangle {
          x: 12
          width: parent.width - 24
          y: parent.height - 3
          height: 1
          color: "#8c6d3f"
          opacity: 0.5
        }

        // circuit traces in the gaps, like the glowing lines etched
        // into shrine walls. one line, node rings on it, little jogs
        // up and down every third node. runs slab to slab now
        Item {
          id: gaps
          anchors.fill: parent

          property real lamp: 0.6

          // orange only. the cyan stuff is what makes it look like a
          // hoyoverse menu, shrine traces burn orange or blue, not both
          property color glow: "#FF9E2C"

          SequentialAnimation on lamp {
            loops: Animation.Infinite
            NumberAnimation { to: 0.9; duration: 4200; easing.type: Easing.InOutSine }
            NumberAnimation { to: 0.55; duration: 4200; easing.type: Easing.InOutSine }
          }

          Rectangle {
            id: gapL
            x: leftIsland.x + leftIsland.width + 10
            y: parent.height / 2
            width: Math.max(0, clockIsland.x - 10 - x)
            height: 1
            color: "#8c6d3f"
            opacity: 0.45
          }

          // dark groove under the trace so it looks cut into the stone
          Rectangle {
            z: -1
            x: gapL.x
            y: gapL.y - 1
            width: gapL.width
            height: 3
            color: "#171410"
            opacity: 0.35
          }

          // node rings on the line, with hylian glyphs taking their
          // turn every other station like writing etched into the trace
          Repeater {
            id: nodeL
            model: Math.floor(gapL.width / 92)

            Item {
              Text {
                visible: index % 2 === 0
                x: gapL.x + (index + 0.5) * (gapL.width / Math.max(1, nodeL.model)) - 10
                y: gapL.y - 7
                width: 20
                horizontalAlignment: Text.AlignHCenter
                text: ["a", "l", "m", "f", "d", "b"][index % 6]
                color: "#D8B36A"
                opacity: gaps.lamp * 0.85
                font.family: Theme.glyphFont
                font.pixelSize: 15
              }

              Rectangle {
                visible: index % 2 === 1
                x: gapL.x + (index + 0.5) * (gapL.width / Math.max(1, nodeL.model)) - 3.5
                y: gapL.y - 3.5
                width: 7
                height: 7
                radius: 3.5
                color: "#2C2820"
                border.width: 1
                border.color: gaps.glow
                opacity: gaps.lamp
              }
            }
          }

          // jogs: a little step off the line every third node, like the
          // traces on the slate bending around with a node at the corner
          Repeater {
            id: jogL
            model: Math.ceil(nodeL.model / 3)

            Item {
              id: jogLItem
              visible: index * 3 + 1 < nodeL.model
              property real cx: gapL.x + (index * 3 + 1.5) * (gapL.width / Math.max(1, nodeL.model))
              property bool up: index % 2 === 0

              Rectangle {
                x: jogLItem.cx - 0.5
                y: jogLItem.up ? gapL.y - 7 : gapL.y
                width: 1
                height: 7
                color: "#8c6d3f"
                opacity: 0.45
              }

              // short run off the corner, traces on the slate dont just stop
              Rectangle {
                x: jogLItem.cx
                y: jogLItem.up ? gapL.y - 7.5 : gapL.y + 6.5
                width: 11
                height: 1
                color: "#8c6d3f"
                opacity: 0.45
              }

              Rectangle {
                x: jogLItem.cx + 10
                y: jogLItem.up ? gapL.y - 9 : gapL.y + 6
                width: 3
                height: 3
                radius: 1.5
                color: "#c89d54"
                opacity: gaps.lamp * 0.7
              }
            }
          }

          // end nodes where the trace plugs into the compartments
          Rectangle {
            x: gapL.x - 2
            y: gapL.y - 2
            width: 5
            height: 5
            rotation: 45
            color: "#c89d54"
            opacity: gaps.lamp
          }

          Rectangle {
            x: gapL.x + gapL.width - 3
            y: gapL.y - 2
            width: 5
            height: 5
            rotation: 45
            color: "#c89d54"
            opacity: gaps.lamp
          }

          Rectangle {
            id: gapR
            x: clockIsland.x + clockIsland.width + 10
            y: parent.height / 2
            width: Math.max(0, rightIsland.x - 10 - x)
            height: 1
            color: "#8c6d3f"
            opacity: 0.45
          }

          Rectangle {
            z: -1
            x: gapR.x
            y: gapR.y - 1
            width: gapR.width
            height: 3
            color: "#171410"
            opacity: 0.35
          }

          Repeater {
            id: nodeR
            model: Math.floor(gapR.width / 92)

            Item {
              Text {
                visible: index % 2 === 0
                x: gapR.x + (index + 0.5) * (gapR.width / Math.max(1, nodeR.model)) - 10
                y: gapR.y - 7
                width: 20
                horizontalAlignment: Text.AlignHCenter
                text: ["a", "l", "m", "f", "d", "b"][index % 6]
                color: "#D8B36A"
                opacity: gaps.lamp * 0.85
                font.family: Theme.glyphFont
                font.pixelSize: 15
              }

              Rectangle {
                visible: index % 2 === 1
                x: gapR.x + (index + 0.5) * (gapR.width / Math.max(1, nodeR.model)) - 3.5
                y: gapR.y - 3.5
                width: 7
                height: 7
                radius: 3.5
                color: "#2C2820"
                border.width: 1
                border.color: gaps.glow
                opacity: gaps.lamp
              }
            }
          }

          Repeater {
            id: jogR
            model: Math.ceil(nodeR.model / 3)

            Item {
              id: jogRItem
              visible: index * 3 + 1 < nodeR.model
              property real cx: gapR.x + (index * 3 + 1.5) * (gapR.width / Math.max(1, nodeR.model))
              property bool up: index % 2 === 0

              Rectangle {
                x: jogRItem.cx - 0.5
                y: jogRItem.up ? gapR.y - 7 : gapR.y
                width: 1
                height: 7
                color: "#8c6d3f"
                opacity: 0.45
              }

              Rectangle {
                x: jogRItem.cx
                y: jogRItem.up ? gapR.y - 7.5 : gapR.y + 6.5
                width: 11
                height: 1
                color: "#8c6d3f"
                opacity: 0.45
              }

              Rectangle {
                x: jogRItem.cx + 10
                y: jogRItem.up ? gapR.y - 9 : gapR.y + 6
                width: 3
                height: 3
                radius: 1.5
                color: "#c89d54"
                opacity: gaps.lamp * 0.7
              }
            }
          }

          Rectangle {
            x: gapR.x - 2
            y: gapR.y - 2
            width: 5
            height: 5
            rotation: 45
            color: "#c89d54"
            opacity: gaps.lamp
          }

          Rectangle {
            x: gapR.x + gapR.width - 3
            y: gapR.y - 2
            width: 5
            height: 5
            rotation: 45
            color: "#c89d54"
            opacity: gaps.lamp
          }
        }

        // left island, launcher and workspaces
        Island {
          id: leftIsland
          anchors.left: parent.left
          anchors.verticalCenter: parent.verticalCenter

          LauncherChip {}
          Divider {}
          Workspaces { screen: modelData }
        }

        // clock island, click it for the dashboard
        Island {
          id: clockIsland
          anchors.centerIn: parent

          // the eye, like the one staring out of the slate itself.
          // gold copy with no bg rect so it sits in the stone, not on it
          Image {
            source: Qt.resolvedUrl("../assets/kit/sheikah-eye-gold.svg")
            width: 22
            height: 22
            fillMode: Image.PreserveAspectFit
            smooth: true
            opacity: 0.92
          }

          Clock {
            id: clock
            screen: modelData
            onClicked: Panel.toggle("overview", modelData)
          }
        }

        // right island, grouped: info | connectivity | power
        Island {
          id: rightIsland
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter

          WeatherChip { screen: modelData }
          MediaChip {}
          Divider {}
          NetworkChip { screen: modelData }
          VolumeChip { screen: modelData }
          TrayChips { menuWindow: barWindow }
          Divider {}
          PowerChip { screen: modelData }
        }
      }

      // panel content lives in the launcher slate now, same frame.
      // Panel.isOpen drives it, see Launcher.qml slateMode nonsense
    }
  }
}
