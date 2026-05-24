-- ShopClient.client.lua
-- Положить КАК LocalScript ВНУТРЬ ShopGUI (в StarterGui).
--
-- Ожидаемая структура:
-- ShopGUI (ScreenGui)
-- └── MainFrame (Frame)
--     ├── BuySpeedButton (TextButton)  -- купить скорость
--     ├── CloseButton    (TextButton)  -- закрыть
--     ├── LvlLabel       (TextLabel)   -- уровень (0..5)
--     └── SpeedTitle     (TextLabel)   -- статичная надпись "Скорость" (не трогаем)

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player    = Players.LocalPlayer
local screenGui = script.Parent      -- ShopGUI

-- по умолчанию закрыто, откроется по клику на Shop_Platform
screenGui.Enabled = false

-- Ищем элементы по имени (рекурсивно, чтобы было неважно в какой ветке они лежат)
local buyButton   = screenGui:FindFirstChild("BuySpeedButton", true)
local closeButton = screenGui:FindFirstChild("CloseButton",    true)
local lvlLabel    = screenGui:FindFirstChild("LvlLabel",       true)

assert(buyButton,   "В ShopGUI не найден TextButton с именем 'BuySpeedButton'")
assert(closeButton, "В ShopGUI не найден TextButton с именем 'CloseButton'")
assert(lvlLabel,    "В ShopGUI не найден TextLabel с именем 'LvlLabel'")

-- Remote events (созданы серверным ShopHandler'ом в ReplicatedStorage)
local OpenShopEvent   = ReplicatedStorage:WaitForChild("OpenShopEvent")
local BuySpeedEvent   = ReplicatedStorage:WaitForChild("BuySpeedEvent")
local UpdateDataEvent = ReplicatedStorage:WaitForChild("UpdateShopData")

-- Состояние от сервера (значения по умолчанию до первого апдейта)
local currentCoins, currentLevel, maxLevel, price = 259, 0, 5, 259

-- Сохраняем оригинальный текст кнопки, чтобы вернуть его после "MAX"
local originalBuyText = buyButton:IsA("TextButton") and buyButton.Text or ""

local function refreshUI()
	-- Показываем уровень
	lvlLabel.Text = "Lvl: " .. tostring(currentLevel)

	-- Блокируем кнопку, если максимум или не хватает монет
	local canBuy = (currentLevel < maxLevel) and (currentCoins >= price)

	if buyButton:IsA("TextButton") or buyButton:IsA("ImageButton") then
		buyButton.Active = canBuy
		buyButton.AutoButtonColor = canBuy
	end

	if buyButton:IsA("TextButton") then
		if currentLevel >= maxLevel then
			buyButton.Text = "MAX"
		else
			-- если ты хочешь свой текст на кнопке — просто закомментируй эту строку
			buyButton.Text = originalBuyText ~= "" and originalBuyText or ("Скорость " .. price)
		end
	end
end

-- Сервер открывает GUI (после клика по Shop_Platform)
OpenShopEvent.OnClientEvent:Connect(function()
	screenGui.Enabled = true
	UpdateDataEvent:FireServer() -- попросим актуальные данные
end)

-- Сервер прислал свежие данные
UpdateDataEvent.OnClientEvent:Connect(function(coins, level, maxLvl, p)
	currentCoins = coins
	currentLevel = level
	maxLevel     = maxLvl
	price        = p
	refreshUI()
end)

-- Покупка скорости
buyButton.MouseButton1Click:Connect(function()
	if currentLevel >= maxLevel then return end
	if currentCoins < price then return end
	BuySpeedEvent:FireServer()
end)

-- Закрытие окна
closeButton.MouseButton1Click:Connect(function()
	screenGui.Enabled = false
end)

-- На случай, если LocalScript стартовал позже, чем сервер выдал данные
UpdateDataEvent:FireServer()
refreshUI()
