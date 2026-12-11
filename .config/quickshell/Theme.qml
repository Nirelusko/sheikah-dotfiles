// colors and fonts that every file pulls from so changing colors is easier
pragma Singleton

import Quickshell
import QtQuick

Singleton {
  id: theme

  // surfaces
  readonly property color bg: "#24221E"           // slight warm dark base
  readonly property color surface: "#2B2823"     // solid warm chip surface
  readonly property color panel: "#CC332E25"     // stone panel, navy was too phone
  readonly property color overlay: "#99000000"   // this is the dimming when i open sheikah slate among other things

  // text and borders
  readonly property color text: "#E9E1D1"        // warm white looks like paper 
  readonly property color muted: "#B8B3A8"       // warm muted text 
  readonly property color green: "#6FD49C"       // item highlight
  readonly property color tan: "#E2DED3"
  readonly property color border: "#4DE2DED3"    // tan at 30% transparang

  // accents so its not boring
  readonly property color accent: "#D8B36A"      // bronze, cyan was the hoyo tell
  readonly property color glow: "#FF9E2C"        // shrine orange
  readonly property color focus: "#C89D54"       // dull gold, neon yellow was too much
  readonly property color gold: "#D8A94E"        // brighter bronze for active bits
  readonly property color occupied: "#948E7E"    // warm gray
  readonly property color urgent: "#F15050"      // danger red

  // fonts
  FontLoader {
    id: hylianSymbolsFont
    source: "assets/HylianSymbols.ttf"
  }

  readonly property font titleFont: ({ family: "Hylia Serif Beta", pixelSize: 13 })
  readonly property font barFont: ({ family: "Hylia Serif Beta", pixelSize: 15 })

  // runes for the system chips, false uses normal icons
  readonly property bool useGameGlyphs: true
  readonly property string glyphFont: "Hylian Symbols"

}
