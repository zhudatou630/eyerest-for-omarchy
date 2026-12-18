import QtQuick
import Quickshell
import Quickshell.Wayland
import "Schedule.js" as Schedule

Scope {
  id: root
  property bool locked: false
  readonly property bool away: Schedule.isAway(locked, idle.isIdle, resting)
  property var plan: Schedule.work(Date.now())
  readonly property bool resting: plan.phase === "rest"
  readonly property bool paused: plan.phase === "pause"
  property int minutes: 20

  property int workMinutes: 20
  property int restSeconds: 20

  function configure(settings) {
    restSeconds = Schedule.duration(settings.restSeconds, 5, 600)
    const interval = Schedule.duration(settings.workMinutes, 1, 240)
    if (interval === workMinutes) return
    workMinutes = interval
    if (!paused && !resting) reset()
  }

  function reset() { setPlan(Schedule.work(Date.now(), workMinutes)) }
  function pause() { setPlan(Schedule.pause(Date.now())) }
  function start() { if (!away) setPlan(Schedule.rest(Date.now(), false, restSeconds)) }
  function defer() { setPlan(Schedule.defer(plan, Date.now())) }

  function setPlan(next) {
    plan = next
    const now = Date.now()
    const left = Math.max(1, next.due - now)
    minutes = Math.ceil(left / 60000)
    wake.stop()
    if (away && !paused) return
    wake.interval = Math.min(left, 60000)
    wake.expected = now + wake.interval
    wake.start()
  }

  Component.onCompleted: reset()
  onAwayChanged: {
    if (!paused || Date.now() >= plan.due) reset()
  }

  IdleMonitor {
    id: idle
    timeout: 150
    respectInhibitors: true
  }

  Timer {
    id: wake
    property double expected
    onTriggered: root.setPlan(Schedule.advance(root.plan, Date.now(), expected, root.away, root.workMinutes, root.restSeconds))
  }

  Variants {
    model: root.resting ? Quickshell.screens : []
    RestOverlay {
      required property var modelData
      screen: modelData
      keyboardOwner: modelData === Quickshell.screens[0]
      canDefer: !root.plan.deferred
      onSkip: root.reset()
      onLater: root.defer()
    }
  }
}
