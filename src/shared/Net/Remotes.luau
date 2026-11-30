--!strict
-- Satu-satunya tempat mendefinisikan Remote (GDD Bagian 9).
-- Server (NetService) membuat instance-nya; client mengambilnya lewat waitForEvent / waitForFunction.
-- Batas kecepatan remote C->S ada di Config/Game.RATE_LIMITS.

export type RemoteKind = "Event" | "Function"
export type Direction = "ClientToServer" | "ServerToClient"

export type RemoteDefinition = {
	kind: RemoteKind,
	direction: Direction,
}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = {}

Remotes.FOLDER_NAME = "Remotes"

local function clientEvent(): RemoteDefinition
	return { kind = "Event", direction = "ClientToServer" }
end

local function clientFunction(): RemoteDefinition
	return { kind = "Function", direction = "ClientToServer" }
end

local function serverEvent(): RemoteDefinition
	return { kind = "Event", direction = "ServerToClient" }
end

Remotes.LIST = {
	DataSync = serverEvent(),
	Notify = serverEvent(),
	GetSnapshot = clientFunction(),
	OrderStock = clientEvent(),
	ClaimDelivery = clientEvent(),
	UnlockProduct = clientEvent(),
	ClickHeart = clientEvent(),
	ServeStart = clientEvent(),
	ServeStop = clientEvent(),
	ServePick = clientEvent(),
	ServeGive = clientEvent(),
	ServeState = serverEvent(),
	Craft = clientEvent(),
	UpgradeShop = clientEvent(),
	BuildShop = clientEvent(),
	ReplaceShop = clientEvent(),
	UnlockSlot = clientEvent(),
	BuyDecoration = clientEvent(),
	PlaceDecoration = clientEvent(),
	RemoveDecoration = clientEvent(),
	TradeRequest = clientEvent(),
	TradeRespond = clientEvent(),
	TradeAction = clientEvent(),
	TradeState = serverEvent(),
	MarketPost = clientEvent(),
	MarketRemove = clientEvent(),
	MarketState = serverEvent(),
	ClaimMission = clientEvent(),
	TutorialAdvance = clientEvent(),
} :: { [string]: RemoteDefinition }

local function waitForRemote(name: string, kind: RemoteKind): Instance
	local definition = Remotes.LIST[name]
	assert(definition ~= nil and definition.kind == kind, `Remote {kind} tidak dikenal: {name}`)
	return ReplicatedStorage:WaitForChild(Remotes.FOLDER_NAME):WaitForChild(name)
end

-- Untuk client.
function Remotes.waitForEvent(name: string): RemoteEvent
	return waitForRemote(name, "Event") :: RemoteEvent
end

-- Untuk client.
function Remotes.waitForFunction(name: string): RemoteFunction
	return waitForRemote(name, "Function") :: RemoteFunction
end

return Remotes
