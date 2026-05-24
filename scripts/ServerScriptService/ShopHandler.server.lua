--!strict
-- ShopHandler.server.lua
-- Положить в ServerScriptService.
-- Серверная логика магазина: монеты, уровень скорости, изменение WalkSpeed.

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

--==[ НАСТРОЙКИ ]==--
local START_COINS      = 259   -- сколько монет даётся в начале
local PRICE            = 259   -- цена одной покупки скорости
local SPEED_PER_LEVEL  = 2     -- +2 к WalkSpeed за уровень
local MAX_LEVEL        = 5     -- максимум 5 покупок
local BASE_WALK_SPEED  = 16    -- стандартная скорость Roblox

--==[ REMOTE EVENTS ]==--
local function getOrCreate(name: string, class: string): Instance
	local existing = ReplicatedStorage:FindFirstChild(name)
	if existing then return existing end
	local inst = Instance.new(class)
	inst.Name = name
	inst.Parent = ReplicatedStorage
	return inst
end

local OpenShopEvent : RemoteEvent = getOrCreate("OpenShopEvent", "RemoteEvent") :: RemoteEvent
local BuySpeedEvent : RemoteEvent = getOrCreate("BuySpeedEvent", "RemoteEvent") :: RemoteEvent
local UpdateDataEvent: RemoteEvent = getOrCreate("UpdateShopData",  "RemoteEvent") :: RemoteEvent

--==[ ДАННЫЕ ИГРОКОВ ]==--
type PlayerData = { coins: number, level: number }
local data: { [Player]: PlayerData } = {}

local function sendUpdate(player: Player)
	local d = data[player]
	if not d then return end
	UpdateDataEvent:FireClient(player, d.coins, d.level, MAX_LEVEL, PRICE)
end

local function applySpeed(player: Player)
	local d = data[player]
	if not d then return end
	local character = player.Character
	if not character then return end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = BASE_WALK_SPEED + d.level * SPEED_PER_LEVEL
	end
end

--==[ ВХОД / ПЕРЕРОЖДЕНИЕ ИГРОКА ]==--
Players.PlayerAdded:Connect(function(player)
	data[player] = { coins = START_COINS, level = 0 }

	player.CharacterAdded:Connect(function(character)
		-- ждём Humanoid и применяем сохранённую скорость
		local humanoid = character:WaitForChild("Humanoid", 10)
		if humanoid then
			applySpeed(player)
		end
		sendUpdate(player)
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	data[player] = nil
end)

--==[ КЛИК ПО ПЛАТФОРМЕ -> ОТКРЫТЬ ГУИ У КЛИЕНТА ]==--
-- Сервер вызывается из скрипта в Shop_Platform через BindableEvent? Нет, проще:
-- скрипт в Shop_Platform сам шлёт OpenShopEvent:FireClient(player).
-- Но если хочется, чтобы сервер пересылал — можно слушать здесь. Оставляем как есть.

--==[ ПОКУПКА СКОРОСТИ ]==--
BuySpeedEvent.OnServerEvent:Connect(function(player)
	local d = data[player]
	if not d then return end

	if d.level >= MAX_LEVEL then
		sendUpdate(player)
		return -- максимум достигнут
	end
	if d.coins < PRICE then
		sendUpdate(player)
		return -- не хватает монет
	end

	d.coins -= PRICE
	d.level += 1
	applySpeed(player)
	sendUpdate(player)
end)

-- Когда клиент только что показал GUI — может попросить актуальные данные.
UpdateDataEvent.OnServerEvent:Connect(function(player)
	sendUpdate(player)
end)
