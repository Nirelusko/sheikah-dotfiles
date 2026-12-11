// music tab, track, transport and player switching without scrolling
import QtQuick
import qs
import qs.Services

Item {
  id: root

  readonly property var player: DashboardState.player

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
      title: "Now playing"

      Row {
        anchors.fill: parent
        spacing: 10

        Image {
          anchors.verticalCenter: parent.verticalCenter
          width: 56
          height: 56
          source: root.player && root.player.trackArtUrl
                  ? root.player.trackArtUrl : ""
          fillMode: Image.PreserveAspectCrop
          smooth: true
        }

        Column {
          width: parent.width - 66
          anchors.verticalCenter: parent.verticalCenter
          spacing: 3

          Text {
            width: parent.width
            text: root.player ? (root.player.trackTitle || "Unknown track") : "Nothing playing"
            color: Theme.focus
            font: Theme.barFont
            elide: Text.ElideRight
          }

          Text {
            width: parent.width
            text: root.player ? (root.player.trackArtist || "Unknown artist") : "No active player"
            color: Theme.text
            font: Theme.titleFont
            elide: Text.ElideRight
          }
        }
      }
    }

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Status"

      Column {
        anchors.fill: parent
        spacing: 4

        Text {
          width: parent.width
          text: root.player ? (root.player.isPlaying ? "Playing" : "Paused") : "Stopped"
          color: Theme.focus
          font: Theme.barFont
          elide: Text.ElideRight
        }

        InfoRow {
          label: "Player"
          value: root.player ? (root.player.identity || "Unknown") : "—"
        }

        InfoRow {
          label: "Album"
          value: root.player && root.player.trackAlbum
                 ? root.player.trackAlbum : "—"
        }
      }
    }

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Transport"

      Row {
        anchors.centerIn: parent
        spacing: 8

        TabButton {
          text: "‹ Prev"
          canClick: root.player && root.player.canGoPrevious
          onClicked: root.player.previous()
        }

        TabButton {
          text: root.player && root.player.isPlaying ? "Pause" : "Play"
          canClick: root.player && root.player.canTogglePlaying
          onClicked: root.player.togglePlaying()
        }

        TabButton {
          text: "Next ›"
          canClick: root.player && root.player.canGoNext
          onClicked: root.player.next()
        }
      }
    }

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Sources"

      Column {
        anchors.fill: parent
        spacing: 4

        InfoRow {
          label: "Players"
          value: String(DashboardState.playerList.length)
        }

        InfoRow {
          label: "Selected"
          value: DashboardState.preferredPlayer ? "Pinned" : "Auto"
        }

        TabButton {
          text: "Back to auto"
          canClick: DashboardState.preferredPlayer !== null
          onClicked: DashboardState.choosePlayer(null)
        }
      }
    }

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Player list"

      Column {
        anchors.fill: parent
        spacing: 4

        Repeater {
          model: DashboardState.playerList.slice(0, 1)

          DeviceRow {
            title: modelData.identity || "Unknown player"
            detail: modelData.trackTitle || (modelData.isPlaying ? "Playing" : "Idle")
            actionText: modelData === DashboardState.player ? "Active" : "Use"
            canClick: modelData !== DashboardState.player
            onClicked: DashboardState.choosePlayer(modelData)
          }
        }

        Text {
          width: parent.width
          text: DashboardState.playerList.length > 1
                ? "+ " + (DashboardState.playerList.length - 1) + " more"
                : (DashboardState.playerList.length === 0 ? "No players found" : "")
          color: Theme.muted
          font: Theme.titleFont
        }
      }
    }

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Media keys"

      Column {
        anchors.fill: parent
        spacing: 4

        InfoRow {
          label: "Identity"
          value: root.player ? (root.player.identity || "—") : "—"
        }

        InfoRow {
          label: "Connection"
          value: root.player ? "Connected" : "Idle"
        }

        InfoRow {
          label: "Playback"
          value: root.player && root.player.isPlaying ? "Active" : "Ready"
        }
      }
    }
  }
}
