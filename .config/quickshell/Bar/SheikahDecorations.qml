// shrine wall for the bar. rails and studs, ornaments crowd around the
// clock, one glow doing all the pulsing
import QtQuick
import qs

Item {
  id: root

  clip: true
  z: -1

  readonly property color gold: "#c89d54"
  readonly property color bronze: "#8c6d3f"
  readonly property color cyan: "#45caff"
  readonly property color orange: "#ff9e2c"

  // one glow for everything, same breath
  property color glow: cyan
  property real lamp: 0.6

  // bar.qml tells me where the chips and clock actually end so the
  // ornaments dont wind up hidden underneath them
  property real leftEnd: 0
  property real clockL: 0
  property real clockR: 0
  property real rightStart: 0

  readonly property real leftGap: clockL - leftEnd
  readonly property real rightGap: rightStart - clockR

  SequentialAnimation on glow {
    loops: Animation.Infinite
    ColorAnimation { to: orange; duration: 6000; easing.type: Easing.InOutSine }
    ColorAnimation { to: cyan; duration: 6000; easing.type: Easing.InOutSine }
  }

  SequentialAnimation on lamp {
    loops: Animation.Infinite
    NumberAnimation { to: 0.95; duration: 3000; easing.type: Easing.InOutSine }
    NumberAnimation { to: 0.4; duration: 3000; easing.type: Easing.InOutSine }
  }

  // tint at the ends, nothing in the middle
  Rectangle {
    anchors.fill: parent

    gradient: Gradient {
      GradientStop { position: 0; color: "#0d45caff" }
      GradientStop { position: 0.5; color: "transparent" }
      GradientStop { position: 1; color: "#0dff9e2c" }
    }
  }

  // gold rail up top, bronze one underneath
  Rectangle {
    x: 4
    width: parent.width - 8
    y: 3
    height: 2
    color: root.gold
    opacity: 0.55
  }

  Rectangle {
    x: 4
    width: parent.width - 8
    y: 37
    height: 1
    color: root.bronze
    opacity: 0.52
  }

  // fingers off the top rail every 132px. long short long short
  Repeater {
    model: Math.max(2, Math.ceil(parent.width / 132))

    Rectangle {
      x: 70 + index * 132
      y: 5
      width: 1
      height: index % 2 === 0 ? 9 : 14
      color: root.bronze
      opacity: 0.62
    }

    Rectangle {
      x: 70 + index * 132
      y: index % 2 === 0 ? 13 : 18
      width: 10
      height: 1
      color: root.gold
      opacity: 0.5
    }

    // stud where the finger drops
    Rectangle {
      x: 70 + index * 132 - 2
      y: 1.5
      width: 5
      height: 5
      rotation: 45
      color: root.gold
      opacity: 0.75
    }
  }

  // little ticks carved in the bottom rail
  Repeater {
    model: Math.max(2, Math.ceil(parent.width / 96))

    Rectangle {
      x: 48 + index * 96
      y: 34
      width: 1
      height: 3
      color: root.bronze
      opacity: 0.5
    }
  }

  // charm hanging off every third finger
  Repeater {
    model: Math.max(1, Math.ceil(parent.width / 396))

    BronzeMark {
      x: 70 + index * 396 - 2
      y: 20
      file: "slate-edge-kit"
      markWidth: 14
      markHeight: 5
      tilt: 90
      tone: "bronze"
      pulse: true
      tint: root.glow
      strength: 0.65
    }
  }

  // dots along the middle, breathing with lamp
  Repeater {
    model: [0.15, 0.29, 0.40, 0.60, 0.71, 0.85]

    Rectangle {
      x: modelData * parent.width - 1.5
      y: 19.5
      width: 3
      height: 3
      radius: 1.5
      color: root.glow
      opacity: root.lamp * 0.8
    }
  }

  // fainter dots near the bottom rail
  Repeater {
    model: [0.22, 0.38, 0.62, 0.78]

    Rectangle {
      x: modelData * parent.width - 1
      y: 31.5
      width: 2
      height: 2
      radius: 1
      color: root.gold
      opacity: root.lamp * 0.45
    }
  }

  // the little divider under the clock
  BronzeMark {
    x: parent.width / 2 - width / 2
    y: 28
    file: "text-divider-kit"
    markWidth: 76
    markHeight: 9
    tone: "gold"
    pulse: true
    tint: root.glow
    strength: 0.65
  }

  // the two by the clock. they stick to the clock edges so the fat right
  // group cant eat them, if theres no room they just dont show
  BronzeMark {
    visible: root.leftGap > 104
    x: root.clockL - 70
    y: (parent.height - height) / 2
    file: "title-ornament-left-kit"
    markWidth: 48
    markHeight: 24
    tone: "gold"
    pulse: true
    tint: root.glow
    strength: 0.6
  }

  BronzeMark {
    visible: root.rightGap > 104
    x: root.clockR + 22
    y: (parent.height - height) / 2
    tilt: 180
    file: "title-ornament-right-kit"
    markWidth: 48
    markHeight: 24
    tone: "gold"
    pulse: true
    tint: root.glow
    strength: 0.6
  }

  // quieter ones further out, still and bronze. the left one shuts up
  // when the marching lot below shows up
  BronzeMark {
    visible: root.leftGap > 200 && march.model < 2
    x: root.leftEnd + ((root.clockL - 70) - root.leftEnd - width) / 2
    y: (parent.height - height) / 2
    file: "title-ornament-left-kit"
    markWidth: 34
    markHeight: 17
    tone: "bronze"
    strength: 0.42
  }

  BronzeMark {
    visible: root.rightGap > 200
    x: root.clockR + 70 + (root.rightStart - (root.clockR + 70) - width) / 2
    y: (parent.height - height) / 2
    tilt: 180
    file: "title-ornament-right-kit"
    markWidth: 34
    markHeight: 17
    tone: "bronze"
    strength: 0.42
  }

  // marching across the empty left bit, roughly every 150px
  Repeater {
    id: march
    model: Math.max(0, Math.floor((root.clockL - root.leftEnd - 142) / 150))

    BronzeMark {
      x: root.leftEnd + 64
         + (index + 0.5) * ((root.clockL - 78 - root.leftEnd - 64) / Math.max(1, march.model))
         - width / 2
      y: (parent.height - height) / 2
      file: index % 2 === 0 ? "title-ornament-left-kit" : "title-ornament-right-kit"
      tilt: index % 2 === 0 ? 0 : 180
      markWidth: 26
      markHeight: 13
      tone: "bronze"
      strength: 0.5
    }
  }

  // sentinels just outside the groups
  BronzeMark {
    visible: root.leftGap > 170
    x: root.leftEnd + 16
    y: (parent.height - height) / 2
    file: "title-ornament-left-kit"
    markWidth: 30
    markHeight: 15
    tone: "bronze"
    strength: 0.5
  }

  BronzeMark {
    visible: root.rightGap > 170
    x: root.clockR + root.rightGap * 0.78 - width / 2
    y: (parent.height - height) / 2
    tilt: 180
    file: "title-ornament-right-kit"
    markWidth: 30
    markHeight: 15
    tone: "bronze"
    strength: 0.5
  }

  // corner marks at the actual ends, steady
  BronzeMark {
    x: 0
    y: 0
    file: "slate-corner-kit"
    markWidth: 18
    markHeight: 18
    tone: "gold"
    strength: 0.62
  }

  BronzeMark {
    x: parent.width - 18
    y: 0
    file: "slate-corner-kit"
    markWidth: 18
    markHeight: 18
    tilt: 90
    tone: "gold"
    strength: 0.62
  }

  BronzeMark {
    x: 0
    y: parent.height - 18
    file: "slate-corner-kit"
    markWidth: 18
    markHeight: 18
    tilt: 270
    tone: "bronze"
    strength: 0.58
  }

  BronzeMark {
    x: parent.width - 18
    y: parent.height - 18
    file: "slate-corner-kit"
    markWidth: 18
    markHeight: 18
    tilt: 180
    tone: "bronze"
    strength: 0.58
  }
}
