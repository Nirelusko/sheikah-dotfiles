// shared chip used by most bar widgets
import Quickshell
import Quickshell.Widgets
import QtQuick
import qs

Rectangle {
  id: chip

  property string label: ""
  property string iconName: ""
  property string imageSource: ""
  property string assetSource: ""
  property real assetOpacity: 1
  property real assetScaleY: 1
  property string glyph: ""
  property var glyphs: []
  property color glyphColor: Theme.accent
  property int glyphSize: 28
  readonly property bool hasAsset: assetSource !== ""
  readonly property bool hasGlyph: glyph !== "" || glyphs.length > 0
  property bool highlighted: false
  property bool spinning: false
  property int textSize: 16
  signal clicked()
  signal rightClicked(var event)
  signal wheel(var event)

  implicitWidth: contentRow.implicitWidth + 16
  implicitHeight: 32
  radius: implicitHeight / 2

  color: highlighted ? Theme.focus : Theme.surface
  border.width: chipMouse.containsMouse ? 1 : 0
  border.color: Theme.accent

  Row {
    id: contentRow
    anchors.centerIn: parent
    spacing: 4

    Canvas {
      id: artCanvas
      visible: chip.imageSource !== "" && !chip.hasGlyph && !chip.hasAsset
      width: 28
      height: 28
      property string artUrl: chip.imageSource

      onArtUrlChanged: {
        if (artUrl !== "") loadImage(artUrl, Qt.size(28, 28))
      }
      Component.onCompleted: {
        if (artUrl !== "") loadImage(artUrl, Qt.size(28, 28))
      }
      onImageLoaded: requestPaint()

      onPaint: {
        var ctx = getContext("2d")
        ctx.reset()
        ctx.save()
        ctx.beginPath()
        ctx.arc(width / 2, height / 2, width / 2, 0, 2 * Math.PI)
        ctx.clip()
        if (isImageLoaded(artUrl))
          ctx.drawImage(artUrl, 0, 0, width, height)
        else {
          ctx.fillStyle = Theme.surface
          ctx.fillRect(0, 0, width, height)
        }
        ctx.restore()
      }

      NumberAnimation on rotation {
        running: chip.spinning
        from: 0
        to: 360
        duration: 2400
        loops: Animation.Infinite
      }
    }

    IconImage {
      id: chipIcon
      visible: chip.iconName !== "" && !chip.hasGlyph && !chip.hasAsset
      source: Quickshell.iconPath(chip.iconName !== "" ? chip.iconName : "audio-x-generic")
      implicitSize: 28

      NumberAnimation on rotation {
        running: chip.spinning
        from: 0
        to: 360
        duration: 2400
        loops: Animation.Infinite
      }
    }

    Item {
      id: chipAssetBox
      visible: chip.assetSource !== "" && !chip.hasGlyph
      width: 28
      height: 28

      Image {
        id: chipAsset
        anchors.centerIn: parent
        source: chip.assetSource
        width: 28
        height: 28 * chip.assetScaleY
        sourceSize.width: 56
        sourceSize.height: 56
        fillMode: Image.PreserveAspectFit
        smooth: true
        opacity: chip.assetOpacity
      }
    }

    Text {
      visible: chip.glyph !== ""
      text: chip.glyph
      width: 28
      height: 28
      horizontalAlignment: Text.AlignHCenter
      verticalAlignment: Text.AlignVCenter
      color: chip.highlighted ? Theme.bg : chip.glyphColor
      font.family: Theme.glyphFont
      font.pixelSize: chip.glyphSize
    }

    Row {
      visible: chip.glyphs.length > 0
      spacing: -2

      Repeater {
        model: chip.glyphs
        Text {
          text: modelData.text
          width: chip.glyphSize
          height: 28
          horizontalAlignment: Text.AlignHCenter
          verticalAlignment: Text.AlignVCenter
          color: chip.highlighted ? Theme.bg : (modelData.color || chip.glyphColor)
          font.family: Theme.glyphFont
          font.pixelSize: chip.glyphSize
        }
      }
    }

    Text {
      visible: chip.label !== ""
      text: chip.label
      color: chip.highlighted ? Theme.bg : Theme.text
      height: 28
      verticalAlignment: Text.AlignVCenter
      font.family: Theme.titleFont.family
      font.pixelSize: chip.textSize
    }
  }

  MouseArea {
    id: chipMouse
    anchors.fill: parent
    hoverEnabled: true
    // right button too so tray chips can do their menus, anyone else
    // just ignores the rightClicked signal
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: (mouse) => {
      if (mouse.button === Qt.RightButton)
        chip.rightClicked(mouse)
      else
        chip.clicked()
    }
    onWheel: (wheelEvent) => chip.wheel(wheelEvent)
  }
}
