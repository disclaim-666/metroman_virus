-- ShopClient.client.lua
-- Положить КАК LocalScript ВНУТРЬ ShopGUI (в StarterGui).
-- Открывает/закрывает GUI, обрабатывает кнопку покупки, обновляет LvlLabel.

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player    = Players.LocalPlayer
local screenGui = script.Parent      -- ShopGUI

-- по умолчанию закрыто; откроем по клику на Shop_Platform
screenGui.Enabled = false

-- Ищем элементы по имени (рекурсивно, чтобы было неважно, в каком фрейме они лежат)
local buyButton   = screenGui:FindFirstChild("BuyButton",   true)
local lvlLabel    = screenGui:FindFirstChild("LvlLabel",    true)
local coinsLabel  = screenGui:FindFirstChild("CoinsLabel",  true) -- необязательно
local closeButton = screenGui:FindFirstChild("CloseButton", true) -- необязательно

assert(buyButton, "В ShopGUI не найден TextButton с именем 'BuyButton'")
assert(lvlLabel,  "В ShopGUI не найден TextLabel с именем 'LvlLabel'")

-- Remote events (созданы серверным ShopHandler'ом)
local OpenShopEvent  = ReplicatedStorage:WaitForChild("OpenShopEvent")
local BuySpeedEvent  = ReplicatedStorage:WaitForChild("BuySpeedEvent")
local UpdateDataEvent = ReplicatedStorage:WaitForChild("UpdateShopData")

-- Состояние, чтобы блокировать кнопку при максимуме / нехватке монет
local currentCoins, currentLevel, maxLevel, price = 259, 0, 5, 259

local function refreshUI()
	lvlLabel.Text = "Lvl: " .. tostring(currentLevel)
	if coinsLabel and coinsLabel:IsA("TextLabel") then
		coinsLabel.Text = tostring(currentCoins)
	end

	if buyButton:IsA("TextButton") or buyButton:IsA("ImageButton") then
		if currentLevel >= maxLevel then
			buyButton.AutoButtonColor = false
			buyButton.Active = false
			if buyButton:IsA("TextButton") then
				buyButton.Text = "MAX"
			end
		elseif currentCoins < price then
			buyButton.AutoButtonColor = false
			buyButton.Active = false
			if buyButton:IsA("TextButton") then
				buyButton.Text = "Скорость (" .. price .. ")"
			end
		else
			buyButton.AutoButtonColor = true
			buyButton.Active = true
			if buyButton:IsA("TextButton") then
				buyButton.Text = "Скорость (" .. price .. ")"
			end
		end
	end
end

-- Открыть GUI по клику на Shop_Platform
OpenShopEvent.OnClientEvent:Connect(function()
	screenGui.Enabled = true
	-- попросим сервер прислать актуальные данные
	UpdateDataEvent:FireServer()
end)

-- Сервер прислал данные
UpdateDataEvent.OnClientEvent:Connect(function(coins, level, maxLvl, p)
	currentCoins = coins
	currentLevel = level
	maxLevel     = maxLvl
	price        = p
	refreshUI()
end)

-- Кнопка покупки
buyButton.MouseButton1Click:Connect(function()
	if currentLevel >= maxLevel then return end
	if currentCoins < price then return end
	BuySpeedEvent:FireServer()
end)

-- Кнопка закрытия (если есть)
if closeButton and (closeButton:IsA("TextButton") or closeButton:IsA("ImageButton")) then
	closeButton.MouseButton1Click:Connect(function()
		screenGui.Enabled = false
	end)
end

-- На случай, если LocalScript запустился после того, как сервер уже выдал данные
UpdateDataEvent:FireServer()
refreshUI()
