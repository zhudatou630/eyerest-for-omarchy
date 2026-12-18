import QtQuick
import qs.Ui
import qs.Commons
import qs.Commons as Commons

BarWidget {
  id: root
  moduleName: "eyerest"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight
  readonly property var service: bar?.shell?.serviceFor(moduleName)
  readonly property bool locked: !!bar?.sessionLocked
  readonly property bool paused: !!service?.paused
  property bool popupOpen: false

  function close() { popupOpen = false }
  function syncLock() { if (service && bar) service.locked = locked }
  onServiceChanged: {
    syncLock()
    service?.configure(settings)
  }
  onSettingsChanged: service?.configure(settings)
  onLockedChanged: syncLock()
  Connections {
    target: root.service ?? null
    function onAwayChanged() { root.close() }
    function onRestingChanged() { root.close() }
  }

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }
  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.paused ? "󰈉" : "󰈈"
    active: !root.paused && root.service?.minutes === 1
    tooltipText: root.service ? strings.tn(root.paused ? "paused" : "remaining", root.service.minutes)
      .arg(Commons.I18n.formatNumber(root.service.minutes)) : "EyeRest"
    onPressed: root.popupOpen = !!root.service && !root.popupOpen
  }

  component Label: Text {
    textFormat: Text.PlainText
    color: Commons.Color.popups.text
    font.family: Style.font.family
    font.pixelSize: Style.font.body
  }

  component ActionButton: Button {
    iconSize: fontSize
  }

  component DurationRow: Row {
    id: row
    required property string label
    required property string unit
    required property string option
    required property int minimum
    required property int maximum
    required property int step
    readonly property int value: root.service?.[option] ?? 20
    width: parent.width
    function change(amount) {
      const next = Object.assign({}, root.settings)
      next[option] = Math.max(minimum, Math.min(maximum, value + amount))
      root.bar.shell.updateEntryInline(root.moduleName, next)
    }
    Label {
      width: row.width - minus.width - amount.width - plus.width
      anchors.verticalCenter: parent.verticalCenter
      text: row.label
    }
    Button {
      id: minus
      text: "−"
      bordered: true
      enabled: row.value > row.minimum
      onClicked: row.change(-row.step)
    }
    Label {
      id: amount
      width: Style.space(72)
      anchors.verticalCenter: parent.verticalCenter
      horizontalAlignment: Text.AlignHCenter
      text: row.unit.arg(Commons.I18n.formatNumber(row.value))
    }
    Button {
      id: plus
      text: "+"
      bordered: true
      enabled: row.value < row.maximum
      onClicked: row.change(row.step)
    }
  }

  PopupCard {
    id: popup
    anchorItem: root
    owner: root
    bar: root.bar
    open: root.popupOpen
    contentWidth: popup.fittedContentWidth(Style.space(252))
    contentHeight: popup.fittedContentHeight(column.implicitHeight)

    Column {
      id: column
      width: parent.width
      spacing: Style.space(8)
      Row {
        width: parent.width
        Label {
          width: parent.width - time.width
          anchors.verticalCenter: parent.verticalCenter
          text: strings.t(root.paused ? "pausedTitle" : "next")
          font.bold: true
        }
        Label {
          id: time
          text: strings.t("minutes").arg(Commons.I18n.formatNumber(root.service?.minutes ?? 20))
          font.pixelSize: Style.font.title
          font.bold: true
        }
      }
      Rectangle {
        width: parent.width
        height: 1
        color: Commons.Color.popups.text
        opacity: 0.18
      }
      DurationRow {
        label: strings.t("interval")
        unit: strings.t("minutes")
        option: "workMinutes"
        minimum: 1; maximum: 240; step: 1
      }
      DurationRow {
        label: strings.t("duration")
        unit: strings.t("seconds")
        option: "restSeconds"
        minimum: 5; maximum: 600; step: 5
      }
      ActionButton {
        width: parent.width
        iconText: "󰈈"
        text: strings.t("start")
        onClicked: { root.close(); root.service?.start() }
      }
      Row {
        width: parent.width
        spacing: Style.space(8)
        ActionButton {
          width: (parent.width - parent.spacing) / 2
          visible: !root.paused
          iconText: "󰏤"
          text: strings.t("pause")
          onClicked: { root.close(); root.service?.pause() }
        }
        ActionButton {
          width: root.paused ? parent.width : (parent.width - parent.spacing) / 2
          iconText: root.paused ? "󰐊" : "󰑐"
          text: strings.t(root.paused ? "resume" : "reset")
          onClicked: { root.close(); root.service?.reset() }
        }
      }
    }
  }
}
