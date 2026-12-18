import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Commons

PanelWindow {
  id: root
  required property bool keyboardOwner
  required property bool canDefer
  signal skip()
  signal later()

  anchors { top: true; bottom: true; left: true; right: true }
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.namespace: "eyerest"
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: keyboardOwner ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
  color: "black"
  visible: true

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  Item {
    anchors.fill: parent
    focus: true
    Keys.onPressed: event => {
      event.accepted = true
      if (event.isAutoRepeat) return
      if (event.key === Qt.Key_Escape) root.skip()
      else if (event.key === Qt.Key_Space && root.canDefer) root.later()
    }

    Text {
      anchors.centerIn: parent
      textFormat: Text.PlainText
      text: strings.t("lookAway")
      color: "#b0b4ba"
      font.family: Style.font.family
      font.pixelSize: Style.font.title
    }
    component Action: Text {
      padding: Style.space(12)
      textFormat: Text.PlainText
      color: "#85888d"
      font.family: Style.font.family
      font.pixelSize: Style.font.body
      HoverHandler { cursorShape: Qt.PointingHandCursor }
    }
    Row {
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.bottom: parent.bottom
      anchors.bottomMargin: Style.space(24)
      Action {
        text: strings.t("skip")
        TapHandler { onTapped: root.skip() }
      }
      Action {
        visible: root.canDefer
        text: strings.t("later")
        TapHandler { onTapped: root.later() }
      }
    }
  }
}
