# Fake Hack PvP

Это клиентский training/demo-интерфейс для собственной Roblox-игры. Исходником служит `docs/specifications/FakeHackPvP.client.lua`; в этой папке он разделён на модули без изменения названий функций и вкладок.

## Структура

- `Launcher.client.lua` — общий `LocalScript`-загрузчик всех функций.
- `FakeHackPvP.client.lua` — совместимый старый entry point; достаточно использовать один из двух.
- `FakeHackConfig.lua`, `FakeHackState.lua` — общие настройки и состояние.
- `Modules/UI.lua`, `Modules/Targeting.lua` — общие модули.
- `Features/*.lua` — отдельные ModuleScript-файлы функций: Aimbot, AntiRecoil, TriggerBot, ESP, FOV, Fly, Noclip, WalkSpeed, BunnyHop, SpinBot, RageBot, Connection, Settings и Input.

## Установка в Roblox Studio

Создай в `StarterPlayer > StarterPlayerScripts` папку/контейнер `Fake Hack`, помести туда файлы с сохранением папок `Features` и `Modules`, а `FakeHackPvP.client.lua` сделай `LocalScript`. Все остальные `.lua` должны быть `ModuleScript`.

Запускай только `Launcher.client.lua` (или старый `FakeHackPvP.client.lua`, но не оба одновременно). Для реального PvP сервер должен оставаться авторитетным и проверять действия игрока; этот код предназначен для собственной игры или демонстрации.
