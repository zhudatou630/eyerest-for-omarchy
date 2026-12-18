import QtTest
import "../Schedule.js" as Schedule

TestCase {
  name: "EyeRest"

  function test_cycle() {
    const work = Schedule.work(0)
    compare(work.due, 1200000)
    compare(Schedule.advance(work, 1199999, work.due, false), work)
    const rest = Schedule.advance(work, work.due, work.due, false)
    compare(rest.phase, "rest")
    compare(rest.due, 1220000)
    compare(Schedule.advance(rest, rest.due, rest.due, false), Schedule.work(rest.due))
  }

  function test_durations() {
    compare(Schedule.duration("45", 1, 240), 45)
    compare(Schedule.duration(-1, 1, 240), 20)
    compare(Schedule.duration(601, 5, 600), 20)
    compare(Schedule.duration(null, 5, 600), 20)
    const work = Schedule.work(0, 30)
    compare(work.due, 1800000)
    const rest = Schedule.advance(work, work.due, work.due, false, 30, 45)
    compare(rest.due, 1845000)
    compare(Schedule.advance(rest, rest.due, rest.due, false, 30, 45).due, 3645000)
  }

  function test_deferOnce() {
    const later = Schedule.defer(Schedule.rest(0, false), 1000)
    compare(later.due, 121000)
    const rest = Schedule.advance(later, later.due, later.due, false)
    compare(rest.phase, "rest")
    compare(Schedule.defer(rest, 122000), rest)
  }

  function test_idleDuringBreak() {
    const rest = Schedule.rest(0, false, 600)
    const away = Schedule.isAway(false, true, true)
    verify(!away)
    compare(Schedule.advance(rest, 180000, 180000, away), rest)
    verify(Schedule.isAway(true, false, true))
    verify(Schedule.isAway(false, true, false))
    verify(!Schedule.isAway(false, false, false))
  }

  function test_awayAndSleep() {
    const work = Schedule.work(0)
    compare(Schedule.advance(work, work.due, work.due, true), Schedule.work(work.due))
    compare(Schedule.advance(work, 1300000, work.due, false), Schedule.work(1300000))
    compare(Schedule.advance(work, 0, 60000, false), Schedule.work(0))
    const paused = Schedule.pause(0)
    compare(paused.due, 1800000)
    compare(Schedule.advance(paused, 100000, 60000, true), paused)
    compare(Schedule.advance(paused, paused.due, paused.due, false), Schedule.work(paused.due))
  }
}
