import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons as Commons

// Les couleurs nommées du thème Omarchy actif (theme/colors.toml : red, yellow, green…),
// relues quand le thème change. Commons.Color ne donne que foreground, background,
// accent, urgent et muted : pour un état (ok, attention, silence…) on prend ici la
// couleur du thème plutôt qu'une valeur écrite en dur. Copie identique dans chaque
// outil de la suite Sésame.
Item {
  id: t
  visible: false
  property var v: ({})
  function c(nom, secours) { var x = t.v[nom]; return x ? x : secours }
  function a(col, alpha) { return Qt.rgba(col.r, col.g, col.b, alpha) }

  readonly property color red: c("red", Commons.Color.urgent)
  readonly property color orange: c("orange", c("bright_red", Commons.Color.accent))
  readonly property color yellow: c("yellow", Commons.Color.accent)
  readonly property color green: c("green", Commons.Color.accent)
  readonly property color cyan: c("cyan", Commons.Color.accent)
  readonly property color blue: c("blue", Commons.Color.accent)
  readonly property color magenta: c("magenta", Commons.Color.accent)
  readonly property color muted: Commons.Color.muted
  // pour colorer une série (applis, catégories) : toujours dans le même ordre
  readonly property var suite: [blue, magenta, yellow, green, orange, cyan, red,
    c("bright_blue", blue), c("bright_magenta", magenta), c("bright_green", green)]

  function lire(texte) {
    var o = {}
    String(texte || "").split("\n").forEach(function(l) {
      var m = l.match(/^\s*([a-z_]+)\s*=\s*"(#[0-9a-fA-F]{6,8})"/)
      if (m) o[m[1]] = m[2]
    })
    t.v = o
  }
  FileView {
    id: fichier
    path: Quickshell.env("HOME") + "/.local/state/omarchy/current/theme/colors.toml"
    printErrors: false
    watchChanges: true
    onFileChanged: reload()
    onLoaded: t.lire(typeof fichier.text === "function" ? fichier.text() : fichier.text)
  }
  // le dossier du thème est remplacé d'un bloc : on relit quand le shell change de couleurs
  Connections {
    target: Commons.Color
    function onAccentChanged() { fichier.reload() }
    function onBackgroundChanged() { fichier.reload() }
  }
}
