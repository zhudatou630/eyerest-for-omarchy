function duration(value, min, max) {
  const n = typeof value === "string" && /^\d+$/.test(value) ? Number(value) : value
  return Number.isInteger(n) && n >= min && n <= max ? n : 20
}

function isAway(locked, idle, resting) {
  // Looking away during a break is expected; locking still ends the overlay.
  return locked || (idle && !resting)
}

function work(now, minutes = 20) {
  return { phase: "work", due: now + minutes * 60000, deferred: false }
}

function rest(now, deferred, seconds = 20) {
  return { phase: "rest", due: now + seconds * 1000, deferred: deferred }
}

function pause(now) {
  return { phase: "pause", due: now + 30 * 60000 }
}

function defer(plan, now) {
  if (plan.phase !== "rest" || plan.deferred) return plan
  return { phase: "work", due: now + 120000, deferred: true }
}

function advance(plan, now, expected, away, minutes, seconds) {
  if (plan.phase === "pause") return now < plan.due ? plan : work(now, minutes)
  // Don't deliver an overdue break after suspend or a wall-clock jump.
  if (away || Math.abs(now - expected) > 5000) return work(now, minutes)
  if (now < plan.due) return plan
  return plan.phase === "work" ? rest(now, plan.deferred, seconds) : work(now, minutes)
}
