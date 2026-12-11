// calendar tab, a big month grid and the clock beside it
import QtQuick
import qs
import qs.Services

Item {
  id: root

  readonly property var weekdays: ["M", "T", "W", "T", "F", "S", "S"]

  function buildCells(date) {
    if (!date) return []
    var year = date.getFullYear()
    var month = date.getMonth()
    var first = new Date(year, month, 1)
    var offset = (first.getDay() + 6) % 7
    var cells = []
    for (var i = 0; i < 42; i++) {
      var day = new Date(year, month, 1 - offset + i)
      cells.push({
        label: String(day.getDate()),
        inMonth: day.getMonth() === month,
        today: day.getFullYear() === year && day.getMonth() === month &&
               day.getDate() === date.getDate()
      })
    }
    return cells
  }

  readonly property var cells: root.buildCells(DashboardState.date)

  Row {
    id: layout
    anchors.fill: parent
    anchors.margins: 8
    spacing: 10

    PanelCard {
      width: (parent.width - parent.spacing) * 0.58
      height: parent.height
      title: "Month"

      Column {
        anchors.fill: parent
        spacing: 6

        Grid {
          id: weekRow
          width: parent.width
          height: 20
          columns: 7
          spacing: 4

          Repeater {
            model: root.weekdays

            Text {
              width: (weekRow.width - weekRow.spacing * 6) / 7
              height: weekRow.height
              text: modelData
              color: Theme.muted
              font: Theme.titleFont
              horizontalAlignment: Text.AlignHCenter
              verticalAlignment: Text.AlignVCenter
            }
          }
        }

        Grid {
          id: monthGrid
          width: parent.width
          height: parent.height - weekRow.height - 6
          columns: 7
          rows: 6
          spacing: 4

          Repeater {
            model: root.cells

            Rectangle {
              width: (monthGrid.width - monthGrid.spacing * 6) / 7
              height: (monthGrid.height - monthGrid.spacing * 5) / 6
              radius: 6
              color: modelData.today ? Theme.focus :
                     (modelData.inMonth ? Theme.surface : "transparent")
              opacity: modelData.today ? 0.9 : 1

              Text {
                anchors.centerIn: parent
                text: modelData.label
                color: modelData.today ? Theme.surface :
                       (modelData.inMonth ? Theme.text : Theme.muted)
                font.family: Theme.titleFont.family
                font.pixelSize: Theme.titleFont.pixelSize
                font.bold: modelData.today
              }
            }
          }
        }
      }
    }

    Column {
      width: (layout.width - layout.spacing) * 0.42
      height: parent.height
      spacing: 10

      PanelCard {
        width: parent.width
        height: (parent.height - parent.spacing * 2) / 3
        title: "Today"

        Column {
          anchors.fill: parent
          spacing: 2

          Text {
            width: parent.width
            text: Qt.formatDateTime(DashboardState.date, "dddd")
            color: Theme.focus
            font: Theme.barFont
            elide: Text.ElideRight
          }

          Text {
            width: parent.width
            text: Qt.formatDateTime(DashboardState.date, "d MMM")
            color: Theme.text
            font.family: Theme.barFont.family
            font.pixelSize: 22
          }

          Text {
            width: parent.width
            text: String(DashboardState.date.getFullYear())
            color: Theme.muted
            font: Theme.titleFont
          }
        }
      }

      PanelCard {
        width: parent.width
        height: (parent.height - parent.spacing * 2) / 3

        Column {
          anchors.fill: parent
          spacing: 2

          Text {
            width: parent.width
            height: parent.height
            text: Qt.formatDateTime(DashboardState.date, "HH:mm")
            color: Theme.focus
            font.family: Theme.barFont.family
            font.pixelSize: 64
          }
        }
      }

      PanelCard {
        width: parent.width
        height: (parent.height - parent.spacing * 2) / 3
        title: "Details"

        Column {
          anchors.fill: parent
          spacing: 4

          InfoRow {
            label: "Week"
            value: String(Qt.formatDateTime(DashboardState.date, "ww"))
          }

          InfoRow {
            label: "Month"
            value: Qt.formatDateTime(DashboardState.date, "MMMM")
          }

          InfoRow {
            label: "Year"
            value: String(DashboardState.date.getFullYear())
          }
        }
      }
    }
  }
}
