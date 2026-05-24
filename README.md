# Shop GUI Scripts (Roblox)

Скрипты для магазина скорости.

## Что куда кидать

1. **`scripts/ServerScriptService/ShopHandler.server.lua`** → положить в `ServerScriptService`.
   Создаёт `RemoteEvent`'ы, хранит данные игрока (монеты, уровень скорости), меняет `WalkSpeed`.

2. **`scripts/Shop_Platform/OpenShop.server.lua`** → положить **внутрь** Part'а `Shop_Platform` как `Script`.
   Требует `ClickDetector` внутри `Shop_Platform` (если его нет — скрипт создаст сам).

3. **`scripts/StarterGui/ShopGUI/ShopClient.client.lua`** → положить **внутрь** `ShopGUI` (в `StarterGui`) как `LocalScript`.
   Управляет интерфейсом: открытие/закрытие, кнопка покупки, обновление `LvlLabel`.

## Ожидаемая структура GUI

```
StarterGui
└── ShopGUI (ScreenGui, Enabled = false)
    └── MainFrame (Frame)
        ├── BuySpeedButton (TextButton)  -- кнопка покупки скорости
        ├── CloseButton    (TextButton)  -- закрыть окно
        ├── LvlLabel       (TextLabel)   -- показывает уровень (0..5)
        └── SpeedTitle     (TextLabel)   -- статичная надпись (скрипт её не трогает)
```

Имена `BuySpeedButton` / `CloseButton` / `LvlLabel` ищутся рекурсивно
через `FindFirstChild(..., true)`, поэтому неважно, в каком фрейме лежат.

## Параметры (можно поменять вверху `ShopHandler.server.lua`)
- `START_COINS = 259`
- `PRICE = 259`
- `SPEED_PER_LEVEL = 2`
- `MAX_LEVEL = 5`
- `BASE_WALK_SPEED = 16`
