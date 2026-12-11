// app launcher sheikah slate thing
pragma Singleton

import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Widgets
import QtQuick
import QtQuick.Controls
import qs
import qs.Panel
import qs.Tabs

Singleton {
  id: root

  // one slate, two contents. frame never unmaps on swap, only the
  // inside crossfades (contentMix 0 = launcher, 1 = panel)
  property string slateMode: ""
  property bool slateHeld: false
  property bool openPending: false
  property real contentMix: 0
  readonly property bool isOpen: slateMode !== ""
  readonly property bool launcherMode: slateMode === "launcher"
  readonly property bool panelMode: slateMode === "panel"
  property bool screenshotting: false
  property var screen: null
  property string query: ""
  property int selected: 0

  Connections {
    target: Hyprland

    function onRawEvent(event) {
      if (event.name === "screencast" || event.name === "screencastv2") {
        root.screenshotting = true
        shotGuard.restart()
      }
    }
  }

  // was 600, grim teardown click lands after that sometimes
  Timer {
    id: shotGuard
    interval: 1800
    onTriggered: root.screenshotting = false
  }

  // panel state lives in Panel.qml, this slate mirrors it so chip
  // clicks and the panel x button work without knowing about launcher.
  // mode is always set before Panel.isOpen in here, so no bounce back
  Connections {
    target: Panel

    function onIsOpenChanged() {
      if (Panel.isOpen && root.slateMode !== "panel")
        root.showPanel(Panel.tab, Panel.screen)
      else if (!Panel.isOpen && root.slateMode === "panel")
        root.hide()
    }
  }

  // favorites and launch counts, kept between sessions
  FileView {
    id: usageFile
    path: "/home/nirelusko/.local/state/quickshell/launcher-usage.json"
    blockLoading: true
    watchChanges: true
    onFileChanged: reload()
    onAdapterUpdated: writeAdapter()

    JsonAdapter {
      id: usageStore
      property var counts: ({})
      property list<string> favorites: []
    }
  }

  function isFavorite(id) {
    return (usageStore.favorites || []).indexOf(id) !== -1
  }

  // how well an app name matches the query, direct hits win
  function fuzzyScore(text, q) {
    if (q === "") return 0

    var s = (text || "").toLowerCase()
    var t = q.toLowerCase()
    var direct = s.indexOf(t)

    if (direct !== -1)
      return 1000 - direct * 2 - s.length * 0.1 + (direct === 0 ? 500 : 0)

    var ti = 0
    var score = 0
    var streak = 0
    var first = -1

    for (var i = 0; i < s.length && ti < t.length; i++) {
      if (s[i] === t[ti]) {
        if (first === -1) first = i
        streak += 1
        score += 10 + streak * 4
        var prev = i > 0 ? s[i - 1] : ""
        if (prev === " " || prev === "-" || prev === "_" || prev === ".") score += 8
        ti += 1
      } else {
        streak = 0
      }
    }

    if (ti < t.length) return -1
    return Math.max(1, score - first - s.length * 0.2)
  }

  function scoreApp(app, q) {
    if (q === "") return 0

    var nameScore = fuzzyScore(app.name, q)
    var genericScore = fuzzyScore(app.genericName, q)
    var commentScore = fuzzyScore(app.comment, q)

    var best = Math.max(
      nameScore,
      genericScore === -1 ? -1 : genericScore * 0.7,
      commentScore === -1 ? -1 : commentScore * 0.6
    )

    if (best < 0) return 0
    if (nameScore >= 0) best += 200
    return best
  }

  // filters and sorts the app list
  ScriptModel {
    id: filteredApps
    objectProp: "id"
    comparisonMode: ObjectComparison.Identity
    values: {
      var all = DesktopEntries.applications.values || []
      var q = root.query.trim().toLowerCase()
      var pinned = []
      var unpinned = []

      // pinned apps stay on top, the rest sort by name or fuzzy score
      for (var i = 0; i < all.length; i++) {
        var app = all[i]
        if (!app || app.noDisplay) continue

        var relevance = scoreApp(app, q)
        if (q !== "" && relevance === 0) continue

        var entry = {
          app: app,
          relevance: relevance,
          name: (app.name || "").toLowerCase()
        }

        if (root.isFavorite(app.id)) pinned.push(entry)
        else unpinned.push(entry)
      }

      pinned.sort(function(a, b) { return a.name.localeCompare(b.name) })

      if (q === "") {
        unpinned.sort(function(a, b) { return a.name.localeCompare(b.name) })
      } else {
        unpinned.sort(function(a, b) {
          if (b.relevance !== a.relevance) return b.relevance - a.relevance
          return a.name.localeCompare(b.name)
        })
      }

      return pinned.concat(unpinned).map(function(entry) { return entry.app })
    }
  }

  readonly property int matchCount: filteredApps.values.length

  function focusedScreen() {
    var focused = Hyprland.focusedMonitor
    for (var i = 0; i < Quickshell.screens.length; i++) {
      if (Hyprland.monitorFor(Quickshell.screens[i]) === focused)
        return Quickshell.screens[i]
    }
    return Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
  }

  // reset selection and scroll
  function resetList() {
    root.selected = 0
    Qt.callLater(function() {
      appList.currentIndex = 0
      appList.positionViewAtBeginning()
    })
  }

  // open the launcher content. cold boot from closed, crossfade
  // from the panel content. frame is already there either way
  function show() {
    var cold = root.slateMode === ""
    var wasHeld = root.slateHeld
    root.screen = focusedScreen()
    root.query = ""
    root.slateHeld = true
    root.slateMode = "launcher"
    Panel.isOpen = false
    root.resetList()
    closeAnim.stop()

    if (cold) {
      if (wasHeld) openAnim.restart()
      else root.openPending = true
    } else if (root.contentMix !== 0) {
      swapAnim.to = 0
      swapAnim.restart()
    }
  }

  // shell calls this on swap. show() sniffs the state anyway
  function showFast() { root.show() }

  // open panel content in the same slate
  function showPanel(name, targetScreen) {
    var cold = root.slateMode === ""
    var wasHeld = root.slateHeld
    root.screen = targetScreen || focusedScreen()
    root.slateHeld = true
    root.slateMode = "panel"
    root.query = ""
    Panel.tab = name
    Panel.screen = root.screen
    Panel.isOpen = true
    closeAnim.stop()

    if (cold) {
      if (wasHeld) slateOpenAnim.restart()
      else root.openPending = true
    } else if (root.contentMix !== 1) {
      swapAnim.to = 1
      swapAnim.restart()
    }
  }

  function togglePanel(name, targetScreen) {
    if (root.slateMode === "panel" && Panel.tab === name &&
        (!targetScreen || Panel.screen === targetScreen))
      root.hide()
    else
      root.showPanel(name, targetScreen)
  }

  // screenshots kick off stray input events, so ignore closes during them
  function hide() {
    if (root.screenshotting) return
    if (root.slateMode === "") return
    root.slateMode = ""
    Panel.isOpen = false
    root.query = ""
    openAnim.stop()
    slateOpenAnim.stop()
    swapAnim.stop()
    closeAnim.restart()
  }

  function toggle() {
    if (root.slateMode === "launcher") root.hide()
    else root.show()
  }

  function selectNext() {
    root.selected = Math.min(root.selected + 1, Math.max(root.matchCount - 1, 0))
  }

  function selectPrev() {
    root.selected = Math.max(root.selected - 1, 0)
  }

  function launch(index) {
    var app = filteredApps.values[index]
    if (!app) return

    var oldCounts = usageStore.counts || {}
    var counts = {}
    for (var key in oldCounts) counts[key] = oldCounts[key]
    counts[app.id] = (Number(counts[app.id]) || 0) + 1
    usageStore.counts = counts

    app.execute()
    root.hide()
  }

  function toggleFavorite(index) {
    var app = filteredApps.values[index]
    if (!app) return

    var favs = []
    var oldFavs = usageStore.favorites || []
    for (var i = 0; i < oldFavs.length; i++) favs.push(oldFavs[i])

    var pos = favs.indexOf(app.id)
    if (pos === -1) favs.push(app.id)
    else favs.splice(pos, 1)

    usageStore.favorites = favs
  }

  PanelWindow {
    id: window

    visible: root.slateHeld
    screen: root.screen
    anchors {
      top: true
      left: true
      right: true
      bottom: true
    }
    aboveWindows: true
    focusable: true
    exclusionMode: ExclusionMode.Ignore

    // no dim. panel doesnt dim either, one slate one behaviour
    color: "transparent"

    onBackingWindowVisibleChanged: {
      if (!backingWindowVisible) return
      Qt.callLater(function() {
        if (root.launcherMode) searchField.forceActiveFocus()
        appList.positionViewAtBeginning()
        if (root.openPending) {
          root.openPending = false
          if (root.launcherMode) openAnim.restart()
          else if (root.panelMode) slateOpenAnim.restart()
        }
      })
    }

    // grab only in launcher mode, panel never took keyboard before
    HyprlandFocusGrab {
      id: grab
      active: root.launcherMode
      windows: [window]
      onActiveChanged: {
        if (active) Qt.callLater(function() { searchField.forceActiveFocus() })
      }
    }

    // click outside to close it
    MouseArea {
      anchors.fill: parent
      onClicked: root.hide()

      // slate is horizontal
      Rectangle {
        id: card
        // fixed rect under the bar, same spot the panel popup had.
        // opens by dropping/fading, never grows from a point
        property real lift: -10
        width: 760
        height: 460
        anchors.top: parent.top
        anchors.topMargin: 56
        anchors.horizontalCenter: parent.horizontalCenter
        opacity: 0
        scale: 0.985
        transformOrigin: Item.Top
        transform: Translate { y: card.lift }
        radius: 22
        clip: true
        color: "transparent"

        SlateFrame {
          anchors.fill: parent
        }

        // clicking on card doesnt close launcher
        MouseArea {
          anchors.fill: parent
          onClicked: (mouse) => { mouse.accepted = true }
        }

        // launcher layer, drifts up and fades when panel takes over
        Item {
          id: launcherLayer
          anchors.fill: parent
          opacity: 1 - root.contentMix
          visible: root.contentMix < 0.99
          transform: Translate { y: -8 * root.contentMix }

        Column {
          anchors.fill: parent
          anchors.margins: 24
          spacing: 12

          // top runes, the eye in SlateFrame is the main mark now
          Item {
            id: slateHeader
            width: parent.width
            height: 28

            SlateRuneRow {
              anchors.centerIn: parent
            }
          }

          Image {
            id: slateDivider
            width: parent.width
            height: 12
            source: Qt.resolvedUrl("../assets/kit/text-divider-kit.svg")
            fillMode: Image.PreserveAspectFit
          }

          // search, boxy inset. pill was too phone
          Rectangle {
            id: searchBar
            width: parent.width
            height: 48
            radius: 10
            color: Theme.panel
            border.color: searchField.activeFocus ? Theme.accent : Theme.border
            border.width: searchField.activeFocus ? 2 : 1

            Behavior on border.color { ColorAnimation { duration: 120 } }
            Behavior on border.width { NumberAnimation { duration: 120 } }

            Row {
              anchors.fill: parent
              anchors.leftMargin: 16
              anchors.rightMargin: 16
              spacing: 10

              Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "⌕"
                color: Theme.muted
                font.pixelSize: 24
              }

              TextField {
                id: searchField
                width: parent.width - 34
                height: parent.height
                text: root.query
                placeholderText: "Search applications..."
                placeholderTextColor: Theme.muted
                color: Theme.text
                font.family: Theme.barFont.family
                font.pixelSize: 15
                background: Item {}

                onTextEdited: {
                  root.query = text
                  root.resetList()
                }

                Keys.onUpPressed: root.selectPrev()
                Keys.onDownPressed: root.selectNext()
                Keys.onEscapePressed: root.hide()
                Keys.onReturnPressed: root.launch(root.selected)
                Keys.onEnterPressed: root.launch(root.selected)
              }
            }
          }

          // app list, transparent so the middle eye shows through
          Rectangle {
            width: parent.width
            height: Math.max(0, parent.height - slateHeader.height - slateDivider.height -
                             searchBar.height - 3 * parent.spacing)
            radius: 16
            color: "transparent"
            border.width: 1
            border.color: Theme.border
            clip: true

            ListView {
              id: appList
              anchors.fill: parent
              anchors.margins: 8
              clip: true
              model: filteredApps
              currentIndex: root.selected

              delegate: Item {
                width: appList.width
                height: 48

                property bool hovered: rowMouse.containsMouse
                property bool pinned: root.isFavorite(modelData.id)
                property bool active: hovered || index === root.selected

                Rectangle {
                  anchors.fill: parent
                  anchors.margins: 1
                  radius: 10
                  color: active ? Theme.focus : (pinned ? Theme.surface : "transparent")

                  Row {
                    anchors.left: parent.left
                    anchors.margins: 10
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 10

                    IconImage {
                      source: Quickshell.iconPath(modelData.icon || "application-x-executable")
                      implicitSize: 28
                    }

                    Column {
                      width: appList.width - 116
                      spacing: 1

                      Text {
                        width: parent.width
                        text: modelData.name || ""
                        color: active ? Theme.bg : Theme.text
                        font.family: Theme.barFont.family
                        font.pixelSize: 14
                        elide: Text.ElideRight
                      }

                      Text {
                        width: parent.width
                        text: modelData.comment || "No description available"
                        color: active ? Theme.bg : Theme.muted
                        font.family: Theme.barFont.family
                        font.pixelSize: 11
                        elide: Text.ElideRight
                      }
                    }
                  }

                  // pin marker
                  Text {
                    anchors.right: parent.right
                    anchors.margins: 12
                    anchors.verticalCenter: parent.verticalCenter
                    text: "★"
                    visible: pinned
                    color: active ? Theme.bg : Theme.accent
                    font.pixelSize: 15
                  }

                  Text {
                    anchors.right: parent.right
                    anchors.margins: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: "›"
                    visible: hovered
                    color: active ? Theme.bg : Theme.muted
                    font.pixelSize: 20
                  }

                  MouseArea {
                    id: rowMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    z: 2

                    onClicked: (mouse) => {
                      mouse.accepted = true
                      root.selected = index
                      // right-click or the right edge favorites an app
                      if (mouse.button === Qt.RightButton || mouse.x > width - 40)
                        root.toggleFavorite(index)
                      else
                        root.launch(index)
                    }
                  }
                }
              }

              onCurrentIndexChanged: {
                if (currentIndex === 0) positionViewAtBeginning()
                else positionViewAtIndex(currentIndex, ListView.Contain)
              }
            }
          }
        }
        }

        // panel layer, rises from below as launcher drifts up.
        // tab switches inside still morph via PanelContent itself
        Item {
          id: panelLayer
          anchors.fill: parent
          opacity: root.contentMix
          visible: root.contentMix > 0.01
          transform: Translate { y: 12 * (1 - root.contentMix) }

          Image {
            anchors {
              fill: parent
              margins: 18
            }
            visible: Panel.backgroundImage !== ""
            source: Panel.backgroundImage
            fillMode: Image.PreserveAspectCrop
            opacity: Panel.backgroundOpacity
            smooth: true
          }

          PanelContent {
            anchors.fill: parent
            screen: root.screen
          }
        }
      }
    }

    // shared open motion for both contents: slate drops in from the
    // bar and fades, fixed size. no dim, so growing from a point
    // looked wrong. boot eye is gone, was too much ceremony every open
    SequentialAnimation {
      id: openAnim

      PropertyAction { target: root; property: "contentMix"; value: 0 }
      PropertyAction { target: card; property: "opacity"; value: 0 }
      PropertyAction { target: card; property: "lift"; value: -10 }
      PropertyAction { target: card; property: "scale"; value: 0.985 }
      ParallelAnimation {
        NumberAnimation { target: card; property: "opacity"; to: 1; duration: 180; easing.type: Easing.OutCubic }
        NumberAnimation { target: card; property: "lift"; to: 0; duration: 200; easing.type: Easing.OutCubic }
        NumberAnimation { target: card; property: "scale"; to: 1; duration: 200; easing.type: Easing.OutCubic }
      }
    }

    // panel cold open, same drop, no eye
    SequentialAnimation {
      id: slateOpenAnim

      PropertyAction { target: root; property: "contentMix"; value: 1 }
      PropertyAction { target: card; property: "opacity"; value: 0 }
      PropertyAction { target: card; property: "lift"; value: -10 }
      PropertyAction { target: card; property: "scale"; value: 0.985 }
      ParallelAnimation {
        NumberAnimation { target: card; property: "opacity"; to: 1; duration: 180; easing.type: Easing.OutCubic }
        NumberAnimation { target: card; property: "lift"; to: 0; duration: 200; easing.type: Easing.OutCubic }
        NumberAnimation { target: card; property: "scale"; to: 1; duration: 200; easing.type: Easing.OutCubic }
      }
    }

    // swap inside the frame. frame never moves, contentMix drives
    // both layers opacity/offset, direction comes from slateMode
    NumberAnimation {
      id: swapAnim
      target: root
      property: "contentMix"
      duration: 190
      easing.type: Easing.OutCubic
    }

    // close reverses the drop, same for both contents
    SequentialAnimation {
      id: closeAnim
      ParallelAnimation {
        NumberAnimation { target: card; property: "opacity"; to: 0; duration: 160; easing.type: Easing.InCubic }
        NumberAnimation { target: card; property: "lift"; to: -8; duration: 160; easing.type: Easing.InCubic }
        NumberAnimation { target: card; property: "scale"; to: 0.985; duration: 160; easing.type: Easing.InCubic }
      }
      onFinished: { if (root.slateMode === "") root.slateHeld = false }
    }
  }
}
