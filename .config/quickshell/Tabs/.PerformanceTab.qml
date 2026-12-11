// performance tab, big numbers with a few facts underneath
import QtQuick
import qs
import qs.Services

Item {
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
      title: "Load"

      Column {
        anchors.fill: parent
        spacing: 2

        Text {
          width: parent.width
          text: SystemStats.load
          color: Theme.focus
          font.family: Theme.barFont.family
          font.pixelSize: 34
        }

        Text {
          width: parent.width
          text: "1 minute average"
          color: Theme.muted
          font: Theme.titleFont
        }
      }
    }

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Memory"

      Column {
        anchors.fill: parent
        spacing: 2

        Text {
          width: parent.width
          text: SystemStats.memory
          color: Theme.focus
          font.family: Theme.barFont.family
          font.pixelSize: 22
          elide: Text.ElideRight
        }

        Text {
          width: parent.width
          text: "RAM in use"
          color: Theme.muted
          font: Theme.titleFont
        }
      }
    }

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Graphics"

      Column {
        anchors.fill: parent
        spacing: 2

        Text {
          width: parent.width
          text: SystemStats.gpu
          color: Theme.focus
          font.family: Theme.barFont.family
          font.pixelSize: 28
          elide: Text.ElideRight
        }

        Text {
          width: parent.width
          text: "GPU use and temperature"
          color: Theme.muted
          font: Theme.titleFont
        }
      }
    }

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Cores"

      Column {
        anchors.fill: parent
        spacing: 2

        Text {
          width: parent.width
          text: SystemStats.cores
          color: Theme.focus
          font.family: Theme.barFont.family
          font.pixelSize: 34
        }

        Text {
          width: parent.width
          text: "Logical CPU threads"
          color: Theme.muted
          font: Theme.titleFont
        }
      }
    }

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Uptime"

      Column {
        anchors.fill: parent
        spacing: 2

        Text {
          width: parent.width
          text: SystemStats.uptime
          color: Theme.focus
          font.family: Theme.barFont.family
          font.pixelSize: 28
        }

        Text {
          width: parent.width
          text: "Since last boot"
          color: Theme.muted
          font: Theme.titleFont
        }
      }
    }

    PanelCard {
      width: cards.cellWidth
      height: cards.cellHeight
      title: "Polling"

      Column {
        anchors.fill: parent
        spacing: 4

        InfoRow {
          label: "Interval"
          value: "5 seconds"
        }

        InfoRow {
          label: "Source"
          value: "proc + nvidia-smi"
        }

        InfoRow {
          label: "Status"
          value: SystemStats.load === "…" ? "Starting" : "Live"
        }
      }
    }
  }
}
