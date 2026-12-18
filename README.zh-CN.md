# EyeRest for Omarchy

[English](README.md)

一个安静的 Omarchy 顶栏护眼插件。默认每工作 20 分钟，所有屏幕同时显示 20 秒静音黑幕，提醒你眺望远处。插件直接运行在 Quickshell 中，不需要额外的常驻程序。

<p>
  <img src="docs/panel.png" width="32%" alt="EyeRest 顶栏面板">
  <img src="docs/break.png" width="62%" alt="休息遮罩与跳过、推迟操作">
</p>

## 安装

面向 Omarchy 4.6.1 的内置顶栏开发。插件在桌面 Shell 中运行，建议安装前先检查源码。

~~~sh
omarchy plugin add https://github.com/zhudatou630/eyerest-for-omarchy.git --enable
~~~

## 使用

悬停在顶栏眼睛图标上查看剩余时间。点击图标可立即休息、暂停 30 分钟、重新计时，或用 − / + 调整时间。设置自动保存在顶栏配置中。

| 设置 | 默认值 | 范围 |
| --- | --- | --- |
| 提醒间隔 | 20 分钟 | 1–240 分钟，每次调整 1 分钟 |
| 休息时长 | 20 秒 | 5–600 秒，每次调整 5 秒 |

调整间隔会重新开始工作计时，调整休息时长从下次休息生效。

- **Esc** 跳过本次休息，**Space** 推迟 2 分钟，每轮限一次。也可以点击屏幕底部的对应操作。
- 解锁或空闲 150 秒后返回会重新计时。遵循 Wayland 空闲抑制，手动暂停优先。
- 黑幕不是锁屏。插件不会暂停媒体，也不跟随勿扰模式。演示前可手动暂停提醒。休息期间系统屏保和锁屏仍会生效。
- Shell 重载会重置当前倒计时和暂停状态，不影响已保存的设置。

## 管理

~~~sh
omarchy plugin update eyerest
omarchy plugin disable eyerest
omarchy plugin remove eyerest
~~~

## 开发

在仓库根目录执行：

~~~sh
omarchy plugin validate .
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests
~~~

设计灵感来自 [Windows 版 EyeRest](https://github.com/AmyWANG2026/EyeRest)。本项目是面向 Omarchy 的独立实现。

## 许可证

[MIT](LICENSE)
