# EyeRest for Omarchy

[简体中文](README.zh-CN.md)

A quiet eye-break reminder for the built-in Omarchy bar. Every 20 minutes, EyeRest covers all displays with a black overlay for 20 seconds. It runs inside Quickshell without a separate background app.

<p>
  <img src="docs/panel.png" width="32%" alt="EyeRest bar menu">
  <img src="docs/break.png" width="62%" alt="Break overlay with skip and postpone controls">
</p>

## Install

Developed for Omarchy 4.6.1 and its built-in bar. Review the source before installing: plugins run inside your desktop shell.

~~~sh
omarchy plugin add https://github.com/zhudatou630/eyerest-for-omarchy.git --enable
~~~

## Use

Hover over the eye icon to see the time remaining. Click it to rest now, pause for 30 minutes, restart the timer, or adjust the schedule. Changes are saved in the bar configuration.

| Setting | Default | Range |
| --- | --- | --- |
| Interval | 20 min | 1–240 min, in 1 min steps |
| Duration | 20 sec | 5–600 sec, in 5 sec steps |

Changing the interval restarts the work timer. A new duration applies to the next break.

- **Esc** skips the break. **Space** postpones it by 2 minutes, once per cycle. Both actions are also clickable.
- Unlocking or returning after 150 seconds of inactivity starts a fresh interval. Wayland idle inhibitors are respected. A manual pause takes priority.
- The overlay is not a screen lock. It does not pause media or follow Do Not Disturb. Pause reminders before presenting. Your screensaver and lock settings still apply during breaks.
- Reloading the shell resets the current countdown and any active pause, not your saved settings.

## Manage

~~~sh
omarchy plugin update eyerest
omarchy plugin disable eyerest
omarchy plugin remove eyerest
~~~

## Development

From the repository root:

~~~sh
omarchy plugin validate .
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests
~~~

Inspired by [EyeRest for Windows](https://github.com/AmyWANG2026/EyeRest). This is an independent implementation for Omarchy.

## License

[MIT](LICENSE)
