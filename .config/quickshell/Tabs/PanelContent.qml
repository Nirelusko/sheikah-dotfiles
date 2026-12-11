// slate tab rail and the tab bodies, with Caelestia/Noctalia-style morphing
import QtQuick
import qs
import qs.Panel
import Quickshell

Item {
  id: root

  property var screen: null

  readonly property var tabs: [
    { name: "overview", label: "Overview",
      icon: Qt.resolvedUrl("../assets/kit/sheikah-eye-gold.svg") },
    { name: "audio", label: "Audio",
      icon: Qt.resolvedUrl("../assets/kit/rune-cryonis-kit.svg") },
    { name: "weather", label: "Weather",
      icon: Qt.resolvedUrl("../assets/kit/rune-cube-kit.svg") },
    { name: "network", label: "Network",
      icon: Qt.resolvedUrl("../assets/kit/network-on-kit.svg") },
    { name: "power", label: "Power",
      icon: Qt.resolvedUrl("../assets/kit/illustrations/illustration-memories-cyan.svg") },
    { name: "calendar", label: "Calendar",
      icon: Qt.resolvedUrl("../assets/kit/illustrations/illustration-slate-cyan.svg") },
  ]

  property int activeIndex: 0
  property int previousIndex: 0
  property int direction: 1 

  function indexForTab(tabName) {
    for (let i = 0; i < tabs.length; i++) {
      if (tabs[i].name === tabName) return i
    }
    return 0
  }

  Component.onCompleted: {
    activeIndex = indexForTab(Panel.tab)
    previousIndex = activeIndex
  }

  Connections {
    target: Panel
    function onTabChanged() {
      const next = root.indexForTab(Panel.tab)
      if (next === root.activeIndex) return
      root.direction = next > root.activeIndex ? 1 : -1
      root.previousIndex = root.activeIndex
      root.activeIndex = next
      crossMorph.restart()
    }
  }

  Row {
    anchors.fill: parent
    anchors.margins: 16
    anchors.topMargin: 26
    spacing: 12
    clip: true

    Item {
      id: railContainer
      width: 96 * 2 + 6
      anchors.top: parent.top
      anchors.bottom: parent.bottom

      readonly property int columns: 2
      readonly property int spacing: 6
      readonly property int rows: Math.ceil(root.tabs.length / columns)
      readonly property real cellWidth: 96
      readonly property real cellHeight: (height - spacing * (rows - 1)) / rows

      Rectangle {
        id: activePill
        width: railContainer.cellWidth
        height: railContainer.cellHeight
        radius: 10
        color: Theme.surface
        border.width: 1
        border.color: Theme.focus

        x: (root.activeIndex % railContainer.columns) * (railContainer.cellWidth + railContainer.spacing)
        y: Math.floor(root.activeIndex / railContainer.columns) * (railContainer.cellHeight + railContainer.spacing)

        Behavior on x {
          NumberAnimation { duration: 320; easing.type: Easing.OutQuint }
        }
        Behavior on y {
          NumberAnimation { duration: 320; easing.type: Easing.OutQuint }
        }
      }

      Grid {
        id: rail
        anchors.fill: parent
        columns: railContainer.columns
        spacing: railContainer.spacing

        Repeater {
          model: root.tabs

          PanelTabButton {
            width: railContainer.cellWidth
            height: railContainer.cellHeight
            text: modelData.label
            icon: modelData.icon || ""
            glyph: modelData.glyph || ""
            selected: Panel.tab === modelData.name
            onClicked: Panel.open(modelData.name, root.screen)
          }
        }
      }
    }

    Item {
      id: tabViewport
      width: parent.width - railContainer.width - parent.spacing
      height: parent.height
      clip: true

      property real animProgress: 1.0

      NumberAnimation {
        id: crossMorph
        target: tabViewport
        property: "animProgress"
        from: 0.0
        to: 1.0
        duration: 340
        easing.type: Easing.OutQuint
      }

      Repeater {
        id: tabRepeater
        model: [
          dashboardComp,
          audioComp,
          weatherComp,
          networkComp,
          powerComp,
          calendarComp
        ]

        delegate: Item {
          id: tabWrapper
          anchors.fill: parent
          anchors.margins: 4

          readonly property bool isCurrent: index === root.activeIndex
          readonly property bool isOutgoing: index === root.previousIndex && root.previousIndex !== root.activeIndex
          readonly property real p: tabViewport.animProgress

          visible: isCurrent || (isOutgoing && p < 1.0)
          z: isCurrent ? 2 : 1

          transform: Translate {
            y: tabWrapper.isCurrent
               ? (1.0 - tabWrapper.p) * 28 * root.direction
               : -tabWrapper.p * 28 * root.direction
          }
          scale: tabWrapper.isCurrent
                 ? 0.94 + (0.06 * tabWrapper.p)
                 : 1.0 - (0.05 * tabWrapper.p)

          opacity: tabWrapper.isCurrent
                   ? Math.min(1.0, tabWrapper.p * 1.4)
                   : Math.max(0.0, 1.0 - (tabWrapper.p * 1.6))

          Loader {
            anchors.fill: parent
            sourceComponent: modelData
          }
        }
      }

      Component { id: dashboardComp; DashboardTab {} }
      Component { id: audioComp; AudioTab {} }
      Component { id: weatherComp; WeatherTab {} }
      Component { id: networkComp; NetworkTab {} }
      Component { id: powerComp; PowerTab {} }
      Component { id: calendarComp; CalendarTab {} }
    }
  }

  Text {
    anchors {
      top: parent.top
      right: parent.right
      margins: 12
    }
    text: "×"
    color: Theme.muted
    font.family: Theme.barFont.family
    font.pixelSize: 20

    MouseArea {
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      onClicked: Panel.close()
    }
  }
}
