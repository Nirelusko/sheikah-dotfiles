// media chip with album art
import Quickshell.Services.Mpris
import QtQuick
import qs

StatusChip {
  // no track, no chip
  property var player: {
    var list = Mpris.players.values
    for (var i = 0; i < list.length; i++)
      if (list[i].isPlaying && (list[i].trackTitle || list[i].trackArtUrl))
        return list[i]
    for (var i = 0; i < list.length; i++)
      if (list[i].trackTitle || list[i].trackArtUrl)
        return list[i]
    return null
  }

  visible: player !== null
  imageSource: player && player.trackArtUrl ? player.trackArtUrl : ""
  // no art, sheikah eye instead of some generic music icon
  assetSource: player && player.trackArtUrl ? "" : Qt.resolvedUrl("../assets/kit/sheikah-eye-kit.svg")
  spinning: player && player.isPlaying

  label: {
    if (!player) return "MUS"
    var title = player.trackTitle || ""
    var artist = player.trackArtist || ""
    var first = artist ? artist.split(" ")[0] : ""
    var max = 26
    var titleMax = 56

    // keep the label short
    var options = []
    if (artist) options.push(title + " - " + artist)
    if (first && first !== artist) options.push(title + " - " + first)
    for (var i = 0; i < options.length; i++) {
      if (options[i].length <= max) return options[i]
    }

    var baseTitle = title.split(" - ")[0]
    if (baseTitle !== title && baseTitle.length <= titleMax) return baseTitle
    if (title.length <= titleMax) return title
    return title.slice(0, titleMax - 1) + "…"
  }

  onClicked: {
    if (player && player.canTogglePlaying) player.togglePlaying()
  }
}
