local Registry = {}

--// Helpers \\--
local function Check(...)
	for index = 1, select("#", ...) do
		if typeof((select(index, ...))) ~= "function" then return false end
	end
	return true
end

local AssetManager = {}
do
	local BASE_PATH = "molto-icons"

	AssetManager.Supported = Check(isfile, isfolder, makefolder, readfile, writefile, getcustomasset)
	AssetManager.CanDelete = AssetManager.Supported and Check(listfiles, delfolder)

	function AssetManager.Path(relative: string?): string
		return if relative then `{BASE_PATH}/{relative}` else BASE_PATH
	end

	function AssetManager.EnsureFolder(relative: string?)
		local current = ""
		for _, part in string.split(AssetManager.Path(relative), "/") do
			current = if current == "" then part else `{current}/{part}`
			if not isfolder(current) then
				makefolder(current)
			end
		end
	end

	function AssetManager.IsFile(relative: string): boolean
		local success, result = pcall(isfile, AssetManager.Path(relative))
		return success and result == true
	end

	function AssetManager.Read(relative: string): string?
		return if AssetManager.IsFile(relative) then readfile(AssetManager.Path(relative)) else nil
	end

	function AssetManager.Write(relative: string, data: string)
		writefile(AssetManager.Path(relative), data)
	end

	function AssetManager.Download(relative: string, url: string, validate: ((string) -> boolean)?)
		if AssetManager.IsFile(relative) then return end

		local data = game:HttpGet(url)
		assert(not validate or validate(data), `Invalid download for {relative}`)
		AssetManager.Write(relative, data)
	end

	function AssetManager.ListNames(): { string }
		local names = {}
		for _, entry in listfiles(BASE_PATH) do
			local name = entry:gsub("\\", "/"):gsub("/$", ""):match("([^/]+)$")
			if name then
				table.insert(names, name)
			end
		end
		return names
	end

	function AssetManager.GetAsset(relative: string): string
		return getcustomasset(AssetManager.Path(relative))
	end
end

--// Constants \\--
local ASSET_BASE_URL = "https://molto.pages.dev/"
local DEFAULT_PROVIDER = "lucide"
local PROVIDERS = {lucide={Hash="c2b0b737100c3350c59546cd9a246077cba86cf95a75d51a5bf824dc343b5e11",FontSources={"b801f59ba503c9f2abd49dd47cc39e551beeebd243f3e683ebf9a58bce3bbcfe","4efd80949b2c37685bc7cb7b7ef2c58d5c9403e950fc5485f8e56fde61a12f22"},Font=true,Name="Lucide",SourceHash="411ad95cad70291c5b534232beb968d09aa62f0e3696c9e3724f71d328e8a0cf",Sheets=2,License="ISC",Count=2322,FontParts=2},tabler={Hash="583cb34d41199f55d2c20ba8ba6cdaa78e2d8551cf9396152c8357a2de403d4b",FontSources={"0a96ba8960099c83ef81ede6bc60f6c6ccdc68844d0e245956c950dbc1d7f539","36bedc873842debc4aceab878244e9a23b56dad76a5b62cb80e44bd65ce12aa8","1a78de94b5f2218db396dcc6c356745e9b8bf764a451668c56ed6e468dbdc51a","3ad5a6086c1e8bb02d8d382a35d6d9186f0c24a6697d976e65dbd7def83067d0","88b192898d367eb980908781c3cd51e8b055c9641972bf5da18a0ee4169e8b6b","16dea0790d3051194e976ac594497e6add54e7642e6a593590dad497720f4425"},Font=true,Name="Tabler",SourceHash="7024022a6612180b7ce91c27948d25a0b1a180af1629bc61ea04b142ff0ab96e",Sheets=5,License="MIT",Count=7164,FontParts=6},heroicons={Hash="da3ef30e5bda1a0cf6586a6de9789a12537d550aec9598eccc85b4326be76615",FontSources={"da02a3a8e3f2b01840e735d0025f9c898a597fa3f22802b8cf61fba7ca4dd065","1a0ce866418752177d2393a48aede97f27ba5c52239eab5e3b7a9b0de15e6c44"},Font=true,Count=1288,SourceHash="6439652a852d969b2916cffd09efb0ab9a6f2127b7b7692b7b0e48315b4b8029",Sheets=1,License="MIT",Name="Heroicons",FontParts=2},solar={Hash="e857697418f9cd1f2afefb4eb6f9829e73905de6de8b8839ca40fb49bb3a05cf",FontSources={"5650bd1585cc518a78c279f8773e0cd27118f2d7fa8f32caae10175a915e16a0","3ba7118723c909b9815a08b22a61a80be94638e836b207ede29c04b0a7a7db2f","3fb6096110b416a1c98c200326211862beb9c1af4863db24ac2ac24e1a81461a","39a235dce087e0ab1eb827a16f484e96e2218a25d426378aae3b337753ac9774","e7a5bd255cb35e1d11f7562bfcb341eaa3c8fe55ad4857dba087db7c6cbc6315","442141005d7e315633548281bd00df4f622dca6e63d4fba205d347ab3f09180c","2cf6666132d38c453d21a0b650b39929d02910ff7c4545d7c4cb28c64455497f"},Font=true,Count=10401,SourceHash="32002f52611fb4e68e8ba6622cdb12748595455837eef91f68be86153ddf496c",Sheets=7,License="CC BY 4.0",Name="Solar",FontParts=7},material={Hash="d06616e93f9f5fb949c479cd175b668ea9e60d42acfd4a064b80222d913dbdcd",FontSources={"dd83690ad0040e99301039fdf4f57c2dfed211683d06c1d7a0741394cd75c971","33f68e4eee3dba9a6cc3b3352fa5de3bec232a08a89e993e3c56cb51748b4594","43bfc018faf9f1145455d0d309698e87b5098b5c2f6ca67f3b9b8352fb00f941","58260004c7d40eb87148f52a036d519943f87b524b83fc2d4ad1c4d851395dd0","a158c8078b6521214ebf234875792426d54b083636d81628e7cb403faaa08d82","a6d99fdf47bccdd2fa7dd9f12072a5ed53f4f3aeb7d59e31a6995a61ed3bc517","7ba6b9a66ebf61cc802610fba50b907f3bcfe1dece33e24273afbb8a99efc288","33ed457fb37c0d8981c0099157a39235f0786ad61e04f302520b1f7c1cd0b95b","802280038e2644bd294a3e54856e03441fd05e6b900903e3c7ec4553797c401c","d2269bb190fed89df976e2abc8afbe9657b44c310388ab8349c2841e54f7653c","a4319cb89e9bdd838fe0398b6144d14ee4e2a72c5b7aa91ed1b93e9cb8eeb429","f00002851964352b3f1d9143293c9b6ab3661fbd77617477ad44461d0fcbd8f0","ec813c89295b975f244dea05f26650f962690d16197984f5dd20ef45909a73bc","abffd771dcc029592f2a4ebb38b8428c8fd0979f6d8ffe7ca88f14b3ce792966","4f2a9ac53366430bbb00f9c3d76c5ade4d743dc9c3c26b9c80a28ff81e709c82","5f82adca7a2bdf20b99010c8dcfeb831735705bccf04113067627ce6321e84d7","52121a23fa43a58dbd4f3fbf04c5d2876900dff3e11a040002c94fb27748eea0"},Font=true,Count=16542,SourceHash="2f23eceea9ed0061f16efa5ce7db500e8de82d87e881323c6b55cc1572caf041",Sheets=11,License="Apache 2.0",Name="Material Symbols",FontParts=17},fluent={Hash="1dc7deb1cb2ae0f61bb5513ba81b7bcfd8c1463a03e2c2959c700c74c3bee372",FontSources={"7fd14205a6faaa19c95751a061680e38733c272f8710a8d686370f5de0ae6cd4","4e4f147a7a4709f79617341c2875c0f17c943de2f3a17d064f62dcc2ddd2e745","383e4c98740d866ccc10c330cad33bb6fb1ec0fa431105d5784fb256d61381e4","098dff0eb39c768aac98c772e819036c752cde101cfb70d87d46aa29aaae924f","f8fa9d87e923a8de0e3e867a3ae2284a8876c49d9cfdde9606124c103d9c1f9f","7ed43554740f8348bf979120dd8aa4efa2f9cedeb0e22c432f2a571e6f02e925","5893171050d0c79dbb543691122b850fe09b9dfbe2a176f110dd934a971450bc","378ef7f2e4f19f2bcf459548070fb6f3101dbda4a93a9225dbaddf12ca438541","468ce41bfd2129b2d15864b8a045c1c0030021deae465aecd431bf77e674be65","21f4ec81c55736d6291d6f3deeaa527a8768cdbca21bb75a9bd3dd46a5c6f039","9f1567961c29d9c5df095e456e2f0d5c41dd307087be1a24b0038fccb606d521","e7b1c36965f1ee0f58a4cf3987021e54b3434d0aa9c48553ba6a5d2cbb4395a6","81c791a78247180e14b860034b885e04bded015765754d60f7ddd6d0ba5c5cb6","a7bf4f5df28dc8a69f74f25ea9e5e62b1954023554540172257f18dcf67dedcd","69c2f301867d3a8c3d3ff67b2cc6da00ef4d4b1595df40266157fe88817a6708","7ea18c2eb08f37929a5945c1e92c57935c91a4240244d232bbd8777b05e36595","9a33eba1e0241c4a37b7d38b173d69e96096e7237ab0eef73a0cafe197b9bdec","e220d7fcbfcce9420cc61c7604f88c42573e73c55279168561b5cf13b9e41a3c","ed4b8e74fcb48954051fb7c3f0a8bf18abfedbf7a96aeccefb7f8074129a1c07","874977384a52e73bb87d8f9f6ba6240197a53e2ff01916481c9b7227de8edf88","4196e097c26f7158580ca27794c59f5f6865906aaa9cb56209a28993e4ead683","bf5b86af4c602d4eca5321e50ab330ca8cc4814d934df87a1d1119df2ee2f083","fc69cf4fdd5da78cfa46654b842c1d85feac73a537ffc3957d26ca39b4f17a5c","981060027c3c1181fb43d7d01f9f145efd35a44f6d61453e6cd9ba74c1f3c635","fa431e09d2965c8183ca4187ca701f68af8e8d79e93b5dbc29bc96c6535bc08e","cec1c3ccf2b59185aac5ef80f569bfe7843faa696e5ea63a5a1092ae69927f9d"},Font=true,Count=20700,SourceHash="c7f82c4b938f8982e54a1698c8049bb7197c673a333275892f75e39433e9a7e5",Sheets=13,License="MIT",Name="Fluent UI",FontParts=26},phosphor={Hash="3a5e9b8ed33e68efb30de3f96814cb55320b7d7579fa375e29cf2f9fcea4d371",FontSources={"e8c24227843917e3fc9290d8bf203705de7f4a59485d07f9401cea9d4fc3d1c9","616bc7cf12efd96cffe2ea91298d2a928e6e0a508a233ec887c97cbc9c4395bb","53f51b226944327ba01306717fe829cec5d638f4d1179b4f121af355330399d7","a4d996e7818c0514d1d1f5f068b33de5667c7c735b88414276686b29128cc829","a2c1f74720b1a04cb699b54cb3938fc81643bb7d036147753ea130ea70019bb4","32b4ec07d36dee3d04585246dbb3c82f3c178a1229cc6179827ca15fe3922776","e5c39571e65797199d631dd71df13f9ac935c784eb7f3c2abd8f3d0f58c2ff75"},Font=true,Count=9161,SourceHash="841b552595d27509a630dadd2bc5a04fc0b30e724e3b42f6f2807ef7628fd415",Sheets=6,License="MIT",Name="Phosphor",FontParts=7}}

local MAX_ALIAS_DEPTH = 8
local PRELOAD_WORKERS = 6

--// Providers \\--
type ProviderState = {
	Id: string,
	Icons: { string },
	Aliases: { [string]: string },
	Rects: { { any } },
	NoFont: { [string]: boolean },
	Index: { [string]: number },
	SheetUrls: { [number]: string },
	Folder: string,
	FontParts: number?,
	FontName: string,
	Fonts: { [number]: Font | false },
}

local loadedProviders: { [string]: ProviderState } = {}
local currentProvider = DEFAULT_PROVIDER

-- Keeps only the newest build of a provider on disk
local function PruneCache(id: string, currentFolder: string)
	if not AssetManager.CanDelete then return end

	for _, name in AssetManager.ListNames() do
		local hash = if name:sub(1, #id + 1) == `{id}-` then name:sub(#id + 2) else nil
		if hash and name ~= currentFolder and hash:match("^" .. string.rep("%x", 64) .. "$") then
			pcall(delfolder, AssetManager.Path(name))
		end
	end
end

local function LoadProvider(id: string): ProviderState
	local loaded = loadedProviders[id]
	if loaded then return loaded end

	local meta = PROVIDERS[id]
	assert(meta, `Unknown icon provider "{id}"`)

	local folder = `{id}-{meta.Hash}`
	local dataFile = `{folder}/data.lua`
	local dataUrl = `{ASSET_BASE_URL}providers/{id}.lua`

	local useCustomSprites = false
	local source: string? = nil

	if AssetManager.Supported then
		useCustomSprites = pcall(function()
			AssetManager.EnsureFolder(folder)
			for sheet = 1, meta.Sheets do
				AssetManager.Download(`{folder}/{sheet}.png`, `{ASSET_BASE_URL}spritesheets/{id}/{sheet}.png`, function(data)
					return data:sub(1, 8) == "\137PNG\r\n\26\n" -- PNG header
				end)
			end
			AssetManager.GetAsset(`{folder}/1.png`)
		end)

		pcall(function()
			AssetManager.EnsureFolder(folder)
			AssetManager.Download(dataFile, dataUrl, function(data)
				return data:sub(1, 6) == "return"
			end)
			source = AssetManager.Read(dataFile)
		end)

		if useCustomSprites then
			pcall(PruneCache, id, folder)
		end
	end

	local data = loadstring(source or game:HttpGet(dataUrl))()

	local sheetUrls = {}
	for sheet, fallback in data.Sheets do
		sheetUrls[sheet] = if useCustomSprites then AssetManager.GetAsset(`{folder}/{sheet}.png`) else fallback
	end

	local index = {}
	for position, name in data.Icons do
		index[name] = position
	end

	-- Icons with see-through layers cannot be drawn by a one color font, so they only exist as sprites
	local noFont = {}
	for _, name in data.NoFont or {} do
		noFont[name] = true
	end

	local state: ProviderState = {
		Id = id,
		Icons = data.Icons,
		Aliases = data.Aliases,
		Rects = data.Rects,
		NoFont = noFont,
		Index = index,
		SheetUrls = sheetUrls,
		Folder = folder,
		FontParts = if meta.Font then meta.FontParts else nil,
		FontName = meta.Name,
		Fonts = {},
	}

	loadedProviders[id] = state
	return state
end

-- Must match FontPartOf in scripts/build.luau
local function FontPartOf(name: string, parts: number): number
	local hash = 7
	for index = 1, #name do
		hash = (hash * 131 + string.byte(name, index)) % 2147483629
	end
	return hash % parts + 1
end

-- Roblox does not shape a ligature whose text starts with a digit, so the font stores those icons with a letter prefix.
-- Must match LigatureOf in scripts/build.luau
local function LigatureOf(name: string): string
	return if name:match("^%d") then `x-{name}` else name
end

-- Big sets are split into several fonts, so a font is downloaded when its first icon is looked up
local function GetFontFace(state: ProviderState, part: number): Font?
	local cached = state.Fonts[part]
	if cached ~= nil then return cached or nil end

	local face: Font? = nil
	if AssetManager.Supported then
		pcall(function()
			local ttfFile = `{state.Folder}/font-{part}.ttf`
			local familyFile = `{state.Folder}/font-{part}.json`

			AssetManager.EnsureFolder(state.Folder)
			AssetManager.Download(ttfFile, `{ASSET_BASE_URL}fonts/{state.Id}/{state.Id}-{part}.ttf`, function(data)
				return data:sub(1, 4) == "\0\1\0\0" -- TrueType header
			end)
			AssetManager.Write(familyFile, game:GetService("HttpService"):JSONEncode({
				name = `{state.FontName} {part}`,
				loadStrategy = "sameFamilyOnly",
				faces = {
					{ name = "Regular", weight = 400, style = "normal", assetId = AssetManager.GetAsset(ttfFile) },
				},
			}))

			face = Font.new(AssetManager.GetAsset(familyFile))
		end)
	end

	state.Fonts[part] = face or false
	return face
end

--// API \--
Registry.Providers = {}
for id in PROVIDERS do
	table.insert(Registry.Providers, id)
end
table.sort(Registry.Providers)

function Registry.GetProviderInfo(id: string?)
	local meta = PROVIDERS[id or currentProvider]
	if not meta then return nil end

	return { Id = id or currentProvider, Name = meta.Name, License = meta.License, Count = meta.Count }
end

function Registry.GetProvider(): string
	return currentProvider
end

function Registry.SetProvider(id: string)
	assert(PROVIDERS[id], `Unknown icon provider "{id}"`)

	LoadProvider(id)
	currentProvider = id
end

function Registry.GetIcons(provider: string?): { string }
	return LoadProvider(provider or currentProvider).Icons
end

function Registry.HasIcon(name: string, provider: string?): boolean
	return Registry.GetAsset(name, provider) ~= nil
end

local function Resolve(state: ProviderState, name: string): string
	local resolved = name
	for _ = 1, MAX_ALIAS_DEPTH do
		local target = state.Aliases[resolved]
		if not target then break end
		resolved = target
	end
	return resolved
end

-- Downloads everything up front so GetAsset never yields. Without names it fetches every font part of the provider.
-- Returns the number of font parts that are ready
function Registry.PreloadAsync(names: { string }?, provider: string?): number
	local state = LoadProvider(provider or currentProvider)
	if not state.FontParts then return 0 end

	local seen: { [number]: boolean } = {}
	local queue: { number } = {}
	local function Add(part: number)
		if not seen[part] then
			seen[part] = true
			table.insert(queue, part)
		end
	end

	if names then
		for _, name in names do
			local resolved = Resolve(state, name)
			if state.Index[resolved] and not state.NoFont[resolved] then
				Add(FontPartOf(resolved, state.FontParts))
			end
		end
	else
		for part = 1, state.FontParts do
			Add(part)
		end
	end

	local ready = 0
	local function Work()
		while true do
			local part = table.remove(queue)
			if not part then return end
			if GetFontFace(state, part) then
				ready += 1
			end
		end
	end

	-- Several parts download at once, the rest of the queue is picked up as workers finish
	local workers = math.min(PRELOAD_WORKERS, #queue)
	if typeof(task) ~= "table" or workers <= 1 then
		Work()
		return ready
	end

	local running = workers
	for _ = 1, workers do
		task.spawn(function()
			pcall(Work)
			running -= 1
		end)
	end
	while running > 0 do
		task.wait()
	end
	return ready
end

function Registry.GetAsset(name: string, provider: string?)
	local state = LoadProvider(provider or currentProvider)

	local resolved = Resolve(state, name)

	local position = state.Index[resolved]
	if not position then
		return nil
	end

	local rect = state.Rects[position]
	local fontPart = if state.FontParts and not state.NoFont[resolved] then FontPartOf(resolved, state.FontParts) else nil
	local fontFace = if fontPart then GetFontFace(state, fontPart) else nil

	return {
		IconName = name,
		Provider = state.Id,
		Url = state.SheetUrls[rect[1]],
		ImageRectSize = Vector2.new(rect[2][1], rect[2][2]),
		ImageRectOffset = Vector2.new(rect[3][1], rect[3][2]),

		-- Only present when the provider font loaded. The font shapes Text into one icon through a ligature
		FontFace = fontFace,
		FontPart = fontPart,
		Text = if fontFace then LigatureOf(resolved) else nil,
	}
end

function Registry.SetIcon(iconInstance: TextLabel | ImageLabel, name: string, provider: string?)
	assert(typeof(iconInstance) == "Instance" and (iconInstance:IsA("TextLabel") or iconInstance:IsA("ImageLabel")), "iconInstance must be a TextLabel or ImageLabel")
	
	local asset = Registry.GetAsset(name, provider)
	assert(asset, `Icon "{name}" not found in provider "{provider}"`)

	if iconInstance:IsA("TextLabel") then
		assert(asset.FontFace, "Environment does not support font icons. Try using an ImageLabel instead.")

		iconInstance.Text = asset.Text
		iconInstance.FontFace = asset.FontFace
	else
		iconInstance.Image = asset.Url
		iconInstance.ImageRectSize = asset.ImageRectSize
		iconInstance.ImageRectOffset = asset.ImageRectOffset
	end
end

return Registry
