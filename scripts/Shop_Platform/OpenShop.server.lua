-- OpenShop.server.lua
-- Положить КАК Script ВНУТРЬ Part'а с именем "Shop_Platform".
-- При клике по платформе откроет ShopGUI у того, кто кликнул.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local platform = script.Parent
assert(platform:IsA("BasePart"), "OpenShop.server.lua должен лежать внутри Part (Shop_Platform)")

-- Гарантируем наличие ClickDetector
local clickDetector = platform:FindFirstChildOfClass("ClickDetector")
if not clickDetector then
	clickDetector = Instance.new("ClickDetector")
	clickDetector.MaxActivationDistance = 16
	clickDetector.Parent = platform
end

-- Ждём, пока ShopHandler создаст RemoteEvent в ReplicatedStorage
local OpenShopEvent = ReplicatedStorage:WaitForChild("OpenShopEvent")

clickDetector.MouseClick:Connect(function(player)
	OpenShopEvent:FireClient(player)
end)
