# DeviceLayout

A WoW Forever addon that remembers one Edit Mode layout per device and selects it at login.

Use it when you play on more than one device, for example a PC and a Steam Deck, and each device needs its own HUD layout.

## How it works

- The setting is kept in the WoW install on each device. All characters on that device share it.
- It does not look at the screen size, so a Steam Deck connected to a TV still uses its Deck layout.
- The layout is stored by name.
- After a specialization change, the addon selects your layout again. In combat it waits until combat ends.

## Setup

Do this one time on each device:

1. Open Edit Mode.
2. Select the layout for this device. Chat shows: "This device now uses ...".

## Commands

- `/devicelayout` shows the layout for this device and the list of layouts.
- `/devicelayout <name or number>` sets the layout for this device.
- `/devicelayout save` saves the active layout for this device.
- `/devicelayout off` clears the setting.
