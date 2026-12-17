local mainapi = {
	ArrayListToggles = {},
	Categories = {},
	GUIColor = {
		Hue = 0.46,
		Sat = 0.96,
		Value = 0.52
	},
	HeldKeybinds = {},
	Keybind = {'RightShift'},
	Loaded = true,
	Visible = false,
	Legit = {Modules = {}},
	Libraries = {},
	Modules = {},
	Notifications = {Enabled = true},
	Place = game.PlaceId,
	Profile = 'default',
	Profiles = {},
	RainbowSpeed = {Value = 1},
	RainbowUpdateSpeed = {Value = 60},
	RainbowTable = {},
	Scale = {Enabled = true, Value = 1},
	ToggleNotifications = {Enabled = true},
	ThreadFix = setthreadidentity and true or false,
	ScriptName = 'Rise',
	Version = 'SOFTWARE',
	Theme = 'Satin',
	PCOpenKeybind = 'RSHIFT',
	MobileButtonEnabled = true,
	OnlyMobile = false,
	Windows = {}
}

local GITHUB_RAW_BASE = 'https://raw.githubusercontent.com/ShadowBey01/RiseUILibrary/main/assets/'
local LUCIDE_JSON_URL = 'https://raw.githubusercontent.com/frappedevs/lucideblox/master/src/modules/util/icons.json'
local BASE_FOLDER = 'riseui'
local ASSETS_FOLDER = BASE_FOLDER .. '/assets'
local PROFILES_FOLDER = BASE_FOLDER .. '/profiles'
local CONFIGS_FOLDER = BASE_FOLDER .. '/configs'
local PLACE_CONFIG_FOLDER = CONFIGS_FOLDER .. '/' .. tostring(mainapi.Place)

local cloneref = cloneref or function(obj) return obj end
local tweenService = cloneref(game:GetService('TweenService'))
local inputService = cloneref(game:GetService('UserInputService'))
local textService = cloneref(game:GetService('TextService'))
local guiService = cloneref(game:GetService('GuiService'))
local httpService = cloneref(game:GetService('HttpService'))
local runService = cloneref(game:GetService('RunService'))
local playersService = cloneref(game:GetService('Players'))
local workspaceService = cloneref(game:GetService('Workspace'))

local fontsize = Instance.new('GetTextBoundsParams')
fontsize.Width = math.huge

local notifications
local assetfunction = getcustomasset or getsynasset
local getcustomasset
local clickgui
local scaledgui
local mainframe
local mainscale
local sidebar
local swatermark
local swatermarkversion
local watermark
local categoryholder
local categoryhighlight
local lastSelected
local guiTween
local scale
local gui
local customCategoryOrder = 0
local searchBoxRef
local refreshSearchFn
local activeSliderDrag = false
local textGuiVersion = 0

local failedAssets = {}
local fontBoundsCache = {}

local KeybindAliases = {
	RSHIFT = 'RightShift',
	RIGHTSHIFT = 'RightShift',
	LSHIFT = 'LeftShift',
	LEFTSHIFT = 'LeftShift',
	RCTRL = 'RightControl',
	RIGHTCTRL = 'RightControl',
	RIGHTCONTROL = 'RightControl',
	LCTRL = 'LeftControl',
	LEFTCTRL = 'LeftControl',
	LEFTCONTROL = 'LeftControl',
	RALT = 'RightAlt',
	RIGHTALT = 'RightAlt',
	LALT = 'LeftAlt',
	LEFTALT = 'LeftAlt',
	INS = 'Insert',
	DEL = 'Delete',
	ESC = 'Escape',
	ENTER = 'Return'
}

local function resolveKeybindName(keyInput)
	if not keyInput or keyInput == '' then return nil end
	if typeof(keyInput) == 'EnumItem' and keyInput.EnumType == Enum.KeyCode then
		return keyInput.Name
	end
	local raw = tostring(keyInput):gsub('^%s+', ''):gsub('%s+$', '')
	if raw == '' then return nil end
	local upper = raw:upper()
	if KeybindAliases[upper] then
		return KeybindAliases[upper]
	end
	for _, item in Enum.KeyCode:GetEnumItems() do
		if item.Name:upper() == upper then
			return item.Name
		end
	end
	return raw
end

local LucideIcons = {}
local PendingLucideImages = {}
local LucideFallback = {
	['bell-ring'] = 'rbxassetid://7733675275',
	['bell'] = 'rbxassetid://7733911828',
	['search'] = 'rbxassetid://7734052925',
	['settings'] = 'rbxassetid://7734053495',
	['sliders'] = 'rbxassetid://7734058803',
	['palette'] = 'rbxassetid://7734021315',
	['home'] = 'rbxassetid://7733960981',
	['user'] = 'rbxassetid://7743875962',
	['users'] = 'rbxassetid://7743876054',
	['shield'] = 'rbxassetid://7734056608',
	['zap'] = 'rbxassetid://7734084752',
	['eye'] = 'rbxassetid://7733774602',
	['star'] = 'rbxassetid://7734068321',
	['heart'] = 'rbxassetid://7733956134',
	['flame'] = 'rbxassetid://7733798747',
	['crosshair'] = 'rbxassetid://7733752630',
	['compass'] = 'rbxassetid://7733741741',
	['rocket'] = 'rbxassetid://7734051861',
	['gauge'] = 'rbxassetid://7733954246',
	['wrench'] = 'rbxassetid://7734084208',
	['terminal'] = 'rbxassetid://7743872929',
	['code'] = 'rbxassetid://7733749837',
	['layers'] = 'rbxassetid://7743868936',
	['box'] = 'rbxassetid://7733917120',
	['folder'] = 'rbxassetid://7733799185',
	['info'] = 'rbxassetid://7733964719',
	['alert-triangle'] = 'rbxassetid://7733658504',
	['check'] = 'rbxassetid://7733715400',
	['x'] = 'rbxassetid://7743878857',
	['play'] = 'rbxassetid://7743871480',
	['sparkles'] = 'rbxassetid://7734063416',
	['activity'] = 'rbxassetid://7733655755',
	['gamepad-2'] = 'rbxassetid://7733954058',
	['swords'] = 'rbxassetid://7734073688',
	['sword'] = 'rbxassetid://7734073580',
	['crown'] = 'rbxassetid://7733765398'
}

local color = {}
local tween = {
	tweens = {},
	tweenstwo = {}
}

local uipallet = {
	Main = Color3.fromRGB(23, 26, 33),
	MainColor = Color3.fromRGB(66, 134, 244),
	SecondaryColor = Color3.fromRGB(55, 59, 68),
	Text = Color3.new(1, 1, 1),
	Tween = TweenInfo.new(0.16, Enum.EasingStyle.Linear),
	Themes = {
		Aubergine = {{Color3.fromRGB(170, 7, 107), Color3.fromRGB(97, 4, 95)}, 1, 8},
		Aqua = {{Color3.fromRGB(185, 250, 255), Color3.fromRGB(79, 199, 200)}, 6},
		Banana = {{Color3.fromRGB(253, 236, 177), Color3.fromRGB(255, 255, 255)}, 3},
		Blends = {{Color3.fromRGB(71, 148, 253), Color3.fromRGB(71, 253, 160)}, 4, 6},
		Blossom = {{Color3.fromRGB(226, 208, 249), Color3.fromRGB(49, 119, 115)}, 9, 10},
		Bubblegum = {{Color3.fromRGB(243, 145, 216), Color3.fromRGB(152, 165, 243)}, 8, 9},
		['Candy Cane'] = {{Color3.fromRGB(255, 0, 0), Color3.fromRGB(255, 255, 255)}, 1},
		Cherry = {{Color3.fromRGB(187, 55, 125), Color3.fromRGB(251, 211, 233)}, 1, 8, 9},
		Christmas = {{Color3.fromRGB(255, 64, 64), Color3.fromRGB(255, 255, 255), Color3.fromRGB(64, 255, 64)}, 1, 4},
		Coral = {{Color3.fromRGB(244, 168, 150), Color3.fromRGB(52, 133, 151)}, 2, 7, 9},
		Creida = {{Color3.fromRGB(156, 164, 224), Color3.fromRGB(54, 57, 78)}, 10},
		['Creida Two'] = {{Color3.fromRGB(154, 202, 235), Color3.fromRGB(88, 130, 161)}, 10},
		['Digital Horizon'] = {{Color3.fromRGB(95, 195, 228), Color3.fromRGB(229, 93, 135)}, 1, 6, 9},
		Express = {{Color3.fromRGB(173, 83, 137), Color3.fromRGB(60, 16, 83)}, 8, 9},
		Gothic = {{Color3.fromRGB(31, 30, 30), Color3.fromRGB(196, 190, 190)}, 10},
		Halogen = {{Color3.fromRGB(255, 65, 108), Color3.fromRGB(255, 75, 43)}, 1, 2},
		Hyper = {{Color3.fromRGB(236, 110, 173), Color3.fromRGB(52, 148, 230)}, 6, 7, 9},
		Legacy = {{Color3.fromRGB(112, 206, 255), Color3.fromRGB(112, 206, 255)}, 6, 7},
		['Lime Water'] = {{Color3.fromRGB(18, 255, 247), Color3.fromRGB(179, 255, 171)}, 4, 6},
		Lush = {{Color3.fromRGB(168, 224, 99), Color3.fromRGB(86, 171, 47)}, 4, 5},
		Magic = {{Color3.fromRGB(74, 0, 224), Color3.fromRGB(142, 45, 226)}, 7, 8},
		May = {{Color3.fromRGB(170, 7, 107), Color3.fromRGB(238, 79, 238)}, 8, 9},
		['Orange Juice'] = {{Color3.fromRGB(252, 74, 26), Color3.fromRGB(247, 183, 51)}, 2, 3},
		Pastel = {{Color3.fromRGB(243, 155, 178), Color3.fromRGB(207, 196, 243)}, 9},
		Peony = {{Color3.fromRGB(226, 208, 249), Color3.fromRGB(207, 171, 255)}, 9, 10},
		Pumpkin = {{Color3.fromRGB(241, 166, 98), Color3.fromRGB(255, 216, 169), Color3.fromRGB(227, 139, 42)}, 2},
		Purple = {{Color3.fromRGB(82, 67, 145), Color3.fromRGB(117, 95, 207)}, 8},
		Rainbow = {{Color3.new(1, 1, 1), Color3.new(1, 1, 1)}, 10},
		Rue = {{Color3.fromRGB(234, 118, 176), Color3.fromRGB(31, 30, 30)}, 9},
		Satin = {{Color3.fromRGB(215, 60, 67), Color3.fromRGB(140, 23, 39)}, 1},
		Shadow = {{Color3.fromRGB(97, 131, 255), Color3.fromRGB(206, 212, 255)}, 6},
		['Snowy Sky'] = {{Color3.fromRGB(1, 171, 179), Color3.fromRGB(234, 234, 234), Color3.fromRGB(18, 232, 232)}, 6, 10},
		['Steel Fade'] = {{Color3.fromRGB(66, 134, 244), Color3.fromRGB(55, 59, 68)}, 7, 10},
		Sundae = {{Color3.fromRGB(206, 74, 126), Color3.fromRGB(122, 44, 77)}, 1, 8, 9},
		Sunkist = {{Color3.fromRGB(242, 201, 76), Color3.fromRGB(242, 153, 74)}, 2, 3},
		Water = {{Color3.fromRGB(12, 232, 199), Color3.fromRGB(12, 163, 232)}, 6, 7},
		Winter = {{Color3.new(1, 1, 1), Color3.new(1, 1, 1)}, 10},
		Wood = {{Color3.fromRGB(79, 109, 81), Color3.fromRGB(170, 139, 87), Color3.fromRGB(240, 235, 206)}, 5}
	},
	ThemeObjects = {}
}

local themecolors = {
	Color3.fromRGB(248, 57, 57),
	Color3.fromRGB(250, 128, 55),
	Color3.fromRGB(252, 255, 53),
	Color3.fromRGB(128, 255, 50),
	Color3.fromRGB(50, 128, 50),
	Color3.fromRGB(50, 200, 255),
	Color3.fromRGB(50, 105, 200),
	Color3.fromRGB(128, 52, 255),
	Color3.fromRGB(255, 128, 255),
	Color3.fromRGB(100, 100, 110)
}

local getcustomassets = {
	['slice.png'] = 'rbxasset://risesix/slice.png',
	['blur.png'] = 'rbxassetid://14898786664',
	['rise.png'] = ''
}

local function fixThread()
	if mainapi.ThreadFix and setthreadidentity then
		pcall(setthreadidentity, 8)
	end
end

local isfile = isfile or function(file)
	if not readfile then return false end
	local suc, res = pcall(readfile, file)
	return suc and res ~= nil and res ~= ''
end

local function ensureFolders()
	if isfolder and makefolder then
		for _, folder in {BASE_FOLDER, ASSETS_FOLDER, PROFILES_FOLDER, CONFIGS_FOLDER, PLACE_CONFIG_FOLDER} do
			if not isfolder(folder) then
				pcall(makefolder, folder)
			end
		end
	end
	if writefile then
		for _, nomedia in {BASE_FOLDER .. '/.nomedia', ASSETS_FOLDER .. '/.nomedia'} do
			if not isfile(nomedia) then
				pcall(writefile, nomedia, '')
			end
		end
	end
end
ensureFolders()

local safeWriteFile = function(path, data)
	if writefile then
		ensureFolders()
		pcall(writefile, path, data)
	end
end

local safeReadFile = function(path)
	if readfile then
		local suc, res = pcall(readfile, path)
		if suc then return res end
	end
	return nil
end

local function loadJson(path)
	local content = safeReadFile(path)
	if not content then return nil end
	local suc, res = pcall(function()
		return httpService:JSONDecode(content)
	end)
	return suc and type(res) == 'table' and res or nil
end

function mainapi:GetLucideIcon(iconInput)
	if not iconInput or iconInput == '' then return nil end
	if type(iconInput) == 'number' then
		return 'rbxassetid://' .. tostring(iconInput)
	end
	local str = tostring(iconInput):gsub('^%s+', ''):gsub('%s+$', '')
	if str:find('^rbxassetid://') or str:find('^rbxasset://') or str:find('^rbxthumb://') then
		return str
	end
	if tonumber(str) then
		return 'rbxassetid://' .. str
	end
	local cleanName = str:lower():gsub('^lucide:', ''):gsub('^lucide%-', '')
	return LucideIcons[cleanName] or LucideFallback[cleanName]
end

local function applyLucideToImage(imgObj, iconName)
	local resolved = mainapi:GetLucideIcon(iconName)
	if resolved then
		imgObj.Image = resolved
	else
		imgObj.Image = LucideFallback['bell-ring'] or ''
		table.insert(PendingLucideImages, {Image = imgObj, Name = iconName})
	end
end

do
	local lucideCachePath = ASSETS_FOLDER .. '/lucide_icons.json'
	if isfile(lucideCachePath) then
		local decoded = loadJson(lucideCachePath)
		if decoded then
			LucideIcons = decoded
		end
	else
		task.spawn(function()
			local suc, raw = pcall(function()
				return game:HttpGet(LUCIDE_JSON_URL, true)
			end)
			if suc and raw and raw ~= '' then
				local ok, decoded = pcall(function()
					return httpService:JSONDecode(raw)
				end)
				if ok and type(decoded) == 'table' then
					LucideIcons = decoded
					safeWriteFile(lucideCachePath, raw)
					for _, entry in PendingLucideImages do
						if entry.Image and entry.Image.Parent then
							local found = mainapi:GetLucideIcon(entry.Name)
							if found then
								entry.Image.Image = found
							end
						end
					end
					table.clear(PendingLucideImages)
				end
			end
		end)
	end
end

local function downloadSingleAsset(filename)
	if failedAssets[filename] then return false end
	ensureFolders()
	local localPath = ASSETS_FOLDER .. '/' .. filename
	if isfile(localPath) then return true end
	local suc, res = pcall(function()
		return game:HttpGet(GITHUB_RAW_BASE .. filename, true)
	end)
	if not suc or not res or res == '' or res:find('404: Not Found') then
		failedAssets[filename] = true
		warn('[RiseUILibrary] Asset failed: ' .. filename)
		return false
	end
	safeWriteFile(localPath, res)
	return true
end

local function preloadAssetsParallel(filenames)
	if not assetfunction or not writefile then return end
	ensureFolders()
	local pending = 0
	for _, name in filenames do
		if not isfile(ASSETS_FOLDER .. '/' .. name) and not failedAssets[name] then
			pending += 1
			task.spawn(function()
				downloadSingleAsset(name)
				pending -= 1
			end)
		end
	end
	local deadline = os.clock() + 4
	while pending > 0 and os.clock() < deadline do
		task.wait(0.02)
	end
end

local function downloadFile(filename, func)
	local localPath = ASSETS_FOLDER .. '/' .. filename
	if not isfile(localPath) then
		if failedAssets[filename] then return nil end
		if not downloadSingleAsset(filename) then
			return nil
		end
	end
	if func and isfile(localPath) then
		local suc, out = pcall(func, localPath)
		if suc and out then
			return out
		end
	end
	return safeReadFile(localPath)
end

getcustomasset = function(filename)
	if assetfunction and writefile then
		local res = downloadFile(filename, assetfunction)
		if res then return res end
	end
	return getcustomassets[filename] or ''
end

local getfontsize = function(text, size, font)
	local str = tostring(text or '')
	local cacheKey = str .. '|' .. tostring(size) .. '|' .. tostring(font)
	if fontBoundsCache[cacheKey] then
		return fontBoundsCache[cacheKey]
	end

	local execName = identifyexecutor and ({identifyexecutor()})[1] or 'Unknown'
	fontsize.Text = str
	fontsize.Size = size
	if execName ~= 'Krnl' and execName ~= 'Codex' then
		if typeof(font) == 'Font' then
			fontsize.Font = font
		end
	else
		if typeof(font) == 'EnumItem' and font.EnumType == Enum.Font then
			if font == Enum.Font.Arial then
				fontsize.Font = uipallet.Font or Font.fromEnum(Enum.Font.Gotham)
			else
				fontsize.Font = Font.fromEnum(font, Enum.FontWeight.Regular, Enum.FontStyle.Normal)
			end
		elseif typeof(font) == 'Font' then
			if not font.Family or font.Family == '' then
				fontsize.Font = uipallet.Font or Font.fromEnum(Enum.Font.Gotham)
			else
				fontsize.Font = font
			end
		else
			fontsize.Font = uipallet.Font or Font.fromEnum(Enum.Font.Gotham)
		end
		if not fontsize.Font or not fontsize.Font.Family or fontsize.Font.Family == '' then
			fontsize.Font = Font.fromEnum(Enum.Font.Gotham)
		end
	end
	local suc, bounds = pcall(function()
		return textService:GetTextBoundsAsync(fontsize)
	end)
	local result = suc and bounds or Vector2.new(#str * (size * 0.55), size)
	fontBoundsCache[cacheKey] = result
	return result
end

local function addCorner(parent, radius)
	local corner = Instance.new('UICorner')
	corner.CornerRadius = radius or UDim.new(0, 22)
	corner.Parent = parent
	return corner
end

local function addMaid(object)
	object.Connections = {}
	function object:Clean(callback)
		if typeof(callback) == 'Instance' then
			table.insert(self.Connections, {
				Disconnect = function()
					pcall(function()
						callback:ClearAllChildren()
						callback:Destroy()
					end)
				end
			})
		elseif type(callback) == 'function' then
			table.insert(self.Connections, {
				Disconnect = callback
			})
		else
			table.insert(self.Connections, callback)
		end
	end
end

local function checkKeybinds(compare, target, key)
	if table.find(target, key) then
		for _, v in target do
			if not table.find(compare, v) then
				return false
			end
		end
		return true
	end
	return false
end

local function getTableSize(tab)
	local ind = 0
	for _ in tab do ind += 1 end
	return ind
end

local function loopClean(tab)
	for i, v in tab do
		if type(v) == 'table' then
			loopClean(v)
		end
		tab[i] = nil
	end
end

local function randomString()
	local array = {}
	for i = 1, math.random(10, 100) do
		array[i] = string.char(math.random(32, 126))
	end
	return table.concat(array)
end

local function setParentScrolling(obj, enabled)
	local parent = obj.Parent
	while parent do
		if parent:IsA('ScrollingFrame') then
			parent.ScrollingEnabled = enabled
			break
		end
		parent = parent.Parent
	end
end

local function clampPositionToContainer(obj, targetX, targetY, currentScale)
	if not gui then return targetX, targetY end
	local s = currentScale or 1
	local screen = gui.AbsoluteSize / s
	local size
	if obj == mainframe then
		size = Vector2.new(800, 600)
	else
		size = obj.AbsoluteSize / s
	end
	local minX = (obj.AnchorPoint.X * size.X) + 4
	local maxX = screen.X - ((1 - obj.AnchorPoint.X) * size.X) - 4
	local minY = (obj.AnchorPoint.Y * size.Y) + 4
	local maxY = screen.Y - ((1 - obj.AnchorPoint.Y) * size.Y) - 4
	local clampedX = minX <= maxX and math.clamp(targetX, minX, maxX) or math.clamp(targetX, maxX, minX)
	local clampedY = minY <= maxY and math.clamp(targetY, minY, maxY) or math.clamp(targetY, maxY, minY)
	return clampedX, clampedY
end

local function makeDraggable(obj, window, canDragCheck, onDragState, clampToScreen)
	obj.InputBegan:Connect(function(inputObj)
		if activeSliderDrag then return end
		if window and not window.Visible then return end
		if canDragCheck and not canDragCheck() then return end
		if
			(inputObj.UserInputType == Enum.UserInputType.MouseButton1 or inputObj.UserInputType == Enum.UserInputType.Touch)
			and (inputObj.Position.Y - obj.AbsolutePosition.Y < 40 or window or clampToScreen)
		then
			local isScaled = scaledgui and obj:IsDescendantOf(scaledgui)
			local currentScale = (isScaled and scale and scale.Scale) or 1
			local startInput = inputObj.Position
			local startAnchorPos

			if not isScaled and clampToScreen then
				startAnchorPos = Vector2.new(obj.Position.X.Offset, obj.Position.Y.Offset)
			else
				local inset = (gui and gui.IgnoreGuiInset) and guiService:GetGuiInset() or Vector2.zero
				local objSize = obj == mainframe and Vector2.new(800 * currentScale, 600 * currentScale) or obj.AbsoluteSize
				startAnchorPos = (obj.AbsolutePosition + inset + (objSize * obj.AnchorPoint)) / currentScale
			end

			if onDragState then onDragState(false) end

			local changed = inputService.InputChanged:Connect(function(input)
				if activeSliderDrag then return end
				local isMatch = (inputObj.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
					or (inputObj.UserInputType == Enum.UserInputType.Touch and input == inputObj)
				if isMatch then
					local position = input.Position
					if onDragState and (position - startInput).Magnitude > 6 then
						onDragState(true)
					end
					local delta = Vector2.new(position.X - startInput.X, position.Y - startInput.Y) / currentScale
					local newX = startAnchorPos.X + delta.X
					local newY = startAnchorPos.Y + delta.Y
					if inputService:IsKeyDown(Enum.KeyCode.LeftShift) then
						newX = (newX // 3) * 3
						newY = (newY // 3) * 3
					end
					if clampToScreen then
						newX, newY = clampPositionToContainer(obj, newX, newY, currentScale)
					end
					obj.Position = UDim2.fromOffset(newX, newY)
				end
			end)

			local ended
			ended = inputObj.Changed:Connect(function()
				if inputObj.UserInputState == Enum.UserInputState.End then
					if changed then changed:Disconnect() end
					if ended then ended:Disconnect() end
				end
			end)
		end
	end)
end

local function createMobileButton(buttonapi, position)
	if not inputService.TouchEnabled and not mainapi.OnlyMobile then return end
	if buttonapi.Bind and buttonapi.Bind.Button then
		buttonapi.Bind.Button:Destroy()
	end
	local heldbutton = false
	local wasDragged = false
	local inset = (gui and gui.IgnoreGuiInset) and guiService:GetGuiInset() or Vector2.zero
	local button = Instance.new('TextButton')
	button.Size = UDim2.fromOffset(48, 48)
	button.AnchorPoint = Vector2.new(0.5, 0.5)
	button.BackgroundColor3 = buttonapi.Enabled and Color3.new(0, 0.7, 0) or Color3.new()
	button.BackgroundTransparency = 0.4
	button.Text = buttonapi.Name
	button.TextColor3 = Color3.new(1, 1, 1)
	button.TextScaled = true
	button.Font = Enum.Font.Gotham
	button.Parent = mainapi.gui
	local cx, cy = clampPositionToContainer(button, position.X, position.Y + inset.Y, 1)
	button.Position = UDim2.fromOffset(cx, cy)

	local buttonconstraint = Instance.new('UITextSizeConstraint')
	buttonconstraint.MaxTextSize = 14
	buttonconstraint.Parent = button
	addCorner(button, UDim.new(1, 0))
	makeDraggable(button, nil, nil, function(dragged)
		wasDragged = dragged
	end, true)

	button.MouseButton1Down:Connect(function()
		heldbutton = true
		local holdtime, holdpos = tick(), inputService:GetMouseLocation()
		repeat
			heldbutton = (inputService:GetMouseLocation() - holdpos).Magnitude < 8
			task.wait()
		until (tick() - holdtime) > 1 or not heldbutton
		if heldbutton then
			buttonapi.Bind = {}
			button:Destroy()
			mainapi:CreateNotification('Mobile Bind', buttonapi.Name .. ' removed', 2)
		end
	end)
	button.MouseButton1Up:Connect(function()
		heldbutton = false
	end)
	button.MouseButton1Click:Connect(function()
		if wasDragged then return end
		buttonapi:Toggle()
		button.BackgroundColor3 = buttonapi.Enabled and Color3.new(0, 0.7, 0) or Color3.new()
	end)
	buttonapi.Bind = {Button = button}
end

local function createHighlight(size, pos)
	local old = categoryhighlight
	local info = TweenInfo.new(0.25)
	if old then
		if old.Position == pos and old.Size == size then return end
		tween:Tween(old, info, {
			BackgroundTransparency = 1
		})
		task.delay(0.3, function()
			if old and old.Parent then
				old:Destroy()
			end
		end)
	end
	categoryhighlight = Instance.new('Frame')
	categoryhighlight.Size = size
	categoryhighlight.Position = pos
	categoryhighlight.BackgroundTransparency = old and 1 or 0
	categoryhighlight.BackgroundColor3 = uipallet.MainColor
	categoryhighlight.ZIndex = 1
	categoryhighlight.Parent = sidebar
	addCorner(categoryhighlight, UDim.new(0, 10))
	if old then
		tween:Tween(categoryhighlight, info, {
			BackgroundTransparency = 0
		})
	end
end

local function writeFont()
	if not assetfunction or not writefile then
		return nil
	end
	preloadAssetsParallel({
		'SF-Pro-Rounded-Light.otf',
		'SF-Pro-Rounded-Regular.otf',
		'SF-Pro-Rounded-Medium.otf',
		'Icon-1.ttf',
		'Icon-3.ttf',
		'rise.png',
		'slice.png'
	})

	local light = getcustomasset('SF-Pro-Rounded-Light.otf')
	local regular = getcustomasset('SF-Pro-Rounded-Regular.otf')
	local medium = getcustomasset('SF-Pro-Rounded-Medium.otf')
	local icon1 = getcustomasset('Icon-1.ttf')
	local icon3 = getcustomasset('Icon-3.ttf')

	if light == '' or regular == '' or medium == '' or icon1 == '' or icon3 == '' then
		return nil
	end

	safeWriteFile(ASSETS_FOLDER .. '/risefont.json', httpService:JSONEncode({
		name = 'ProductSans',
		faces = {
			{style = 'normal', assetId = regular, name = 'Regular', weight = 400},
			{style = 'normal', assetId = light, name = 'Light', weight = 300},
			{style = 'normal', assetId = medium, name = 'Medium', weight = 500},
			{style = 'normal', assetId = icon1, name = 'Icon1', weight = 600},
			{style = 'normal', assetId = icon3, name = 'Icon3', weight = 800}
		}
	}))
	local suc, jsonAsset = pcall(assetfunction, ASSETS_FOLDER .. '/risefont.json')
	return suc and jsonAsset or nil
end

do
	local risefont = writeFont()
	if risefont then
		local ok = pcall(function()
			uipallet.Font = Font.new(risefont, Enum.FontWeight.Regular)
			uipallet.FontSemiBold = Font.new(risefont, Enum.FontWeight.Medium)
			uipallet.FontLight = Font.new(risefont, Enum.FontWeight.Light)
			uipallet.FontIcon1 = Font.new(risefont, Enum.FontWeight.SemiBold)
			uipallet.FontIcon3 = Font.new(risefont, Enum.FontWeight.ExtraBold)
		end)
		if not ok then
			risefont = nil
		end
	end

	if not risefont then
		uipallet.Font = Font.fromEnum(Enum.Font.Gotham)
		uipallet.FontSemiBold = Font.fromEnum(Enum.Font.GothamBold)
		uipallet.FontLight = Font.fromEnum(Enum.Font.Gotham)
		uipallet.FontIcon1 = Font.fromEnum(Enum.Font.GothamBold)
		uipallet.FontIcon3 = Font.fromEnum(Enum.Font.GothamBold)
	end

	local res = isfile(PROFILES_FOLDER .. '/color.txt') and loadJson(PROFILES_FOLDER .. '/color.txt')
	if res then
		uipallet.Main = res.Main and Color3.fromRGB(unpack(res.Main)) or uipallet.Main
		uipallet.Text = res.Text and Color3.fromRGB(unpack(res.Text)) or uipallet.Text
	end

	fontsize.Font = uipallet.Font
end

do
	local function getBlendFactor(vec)
		return math.sin(DateTime.now().UnixTimestampMillis / 600 + vec.X * 0.005 + vec.Y * 0.06) * 0.5 + 0.5
	end

	function color.Dark(col, num)
		local h, s, v = col:ToHSV()
		return Color3.fromHSV(h, s, math.clamp(select(3, uipallet.Main:ToHSV()) > 0.5 and v + num or v - num, 0, 1))
	end

	function color.Light(col, num)
		local h, s, v = col:ToHSV()
		return Color3.fromHSV(h, s, math.clamp(select(3, uipallet.Main:ToHSV()) > 0.5 and v - num or v + num, 0, 1))
	end

	function mainapi:Color(h)
		local s = 0.75 + (0.15 * math.min(h / 0.03, 1))
		if h > 0.57 then
			s = 0.9 - (0.4 * math.min((h - 0.57) / 0.09, 1))
		end
		if h > 0.66 then
			s = 0.5 + (0.4 * math.min((h - 0.66) / 0.16, 1))
		end
		if h > 0.87 then
			s = 0.9 - (0.15 * math.min((h - 0.87) / 0.13, 1))
		end
		return h, s, 1
	end

	function mainapi:TextColor(h, s, v, col)
		if v < 0.7 then
			return Color3.new(1, 1, 1)
		end
		if s < 0.6 or h > 0.04 and h < 0.56 then
			return col or color.Light(uipallet.Main, 0.14)
		end
		return Color3.new(1, 1, 1)
	end

	function mainapi:RiseColor(vec)
		local blend = getBlendFactor(vec)
		if uipallet.ThirdColor then
			if blend <= 0.5 then
				return uipallet.MainColor:Lerp(uipallet.SecondaryColor, blend * 2)
			end
			return uipallet.SecondaryColor:Lerp(uipallet.ThirdColor, (blend - 0.5) * 2)
		end
		return uipallet.SecondaryColor:Lerp(uipallet.MainColor, blend)
	end

	function mainapi:RiseColorCustom(v, offset)
		local blend = getBlendFactor(Vector2.new(offset))
		if v[3] then
			if blend <= 0.5 then
				return v[1]:Lerp(v[2], blend * 2)
			end
			return v[2]:Lerp(v[3], (blend - 0.5) * 2)
		end
		return v[2]:Lerp(v[1], blend)
	end
end

do
	function tween:Tween(obj, tweeninfo, goal, tab, bypass)
		tab = tab or self.tweens
		if tab[obj] then
			tab[obj]:Cancel()
		end
		if bypass or (obj.Parent and obj.Visible) then
			tab[obj] = tweenService:Create(obj, tweeninfo, goal)
			tab[obj].Completed:Once(function()
				if tab then
					tab[obj] = nil
				end
			end)
			tab[obj]:Play()
		else
			for i, v in goal do
				obj[i] = v
			end
		end
	end

	function tween:Cancel(obj)
		if self.tweens[obj] then
			self.tweens[obj]:Cancel()
			self.tweens[obj] = nil
		end
	end
end

mainapi.Libraries = {
	color = color,
	getcustomasset = getcustomasset,
	getfontsize = getfontsize,
	tween = tween,
	uipallet = uipallet,
}

local components
components = {
	Button = function(optionsettings, children)
		local button = Instance.new('TextButton')
		button.Name = optionsettings.Name .. 'Button'
		button.Size = UDim2.new(1, 0, 0, 28)
		button.BackgroundTransparency = 1
		button.Text = ''
		button.Visible = optionsettings.Visible == nil or optionsettings.Visible
		button.Parent = children
		local title = Instance.new('TextLabel')
		title.Size = UDim2.new(1, -13, 1, 0)
		title.Position = UDim2.fromOffset(13 + (optionsettings.Darker and 20 or 0), 0)
		title.BackgroundTransparency = 1
		title.Text = optionsettings.Name
		title.TextColor3 = color.Dark(uipallet.Text, 0.21)
		title.TextSize = 18
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.FontFace = uipallet.Font
		title.Parent = button
		optionsettings.Function = optionsettings.Function or function() end

		button.MouseButton1Click:Connect(function()
			optionsettings.Function()
		end)

		return {Object = button}
	end,
	ColorSlider = function(optionsettings, children, api)
		local optionapi = {
			Type = 'ColorSlider',
			Hue = optionsettings.DefaultHue or 0.44,
			Sat = optionsettings.DefaultSat or 1,
			Value = optionsettings.DefaultValue or 1,
			Opacity = optionsettings.DefaultOpacity or 1,
			Rainbow = false,
			Index = 0
		}

		local startpos = getfontsize(optionsettings.Name, 18, uipallet.Font).X + (optionsettings.Darker and 20 or 0) + 26
		local slider = Instance.new('TextButton')
		slider.Name = optionsettings.Name .. 'Slider'
		slider.Size = UDim2.new(1, 0, 0, 28)
		slider.BackgroundTransparency = 1
		slider.Text = ''
		slider.Visible = optionsettings.Visible == nil or optionsettings.Visible
		slider.Parent = children
		local title = Instance.new('TextLabel')
		title.Size = UDim2.new(1, -13, 1, 0)
		title.Position = UDim2.fromOffset(13 + (optionsettings.Darker and 20 or 0), 0)
		title.BackgroundTransparency = 1
		title.Text = optionsettings.Name
		title.TextColor3 = color.Dark(uipallet.Text, 0.21)
		title.TextSize = 18
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.FontFace = uipallet.Font
		title.Parent = slider
		local valuebutton = Instance.new('TextButton')
		valuebutton.Name = 'Value'
		valuebutton.Size = UDim2.new(1, -13, 1, 0)
		valuebutton.Position = UDim2.fromOffset(startpos + 210, 0)
		valuebutton.BackgroundTransparency = 1
		valuebutton.Text = '0, 255, 60'
		valuebutton.TextColor3 = color.Dark(uipallet.Text, 0.21)
		valuebutton.TextSize = 18
		valuebutton.TextXAlignment = Enum.TextXAlignment.Left
		valuebutton.FontFace = uipallet.Font
		valuebutton.Parent = slider
		local valuebox = Instance.new('TextBox')
		valuebox.Name = 'Box'
		valuebox.Size = valuebutton.Size
		valuebox.Position = valuebutton.Position
		valuebox.BackgroundTransparency = 1
		valuebox.Text = valuebutton.Text
		valuebox.TextColor3 = color.Dark(uipallet.Text, 0.21)
		valuebox.TextSize = 18
		valuebox.TextXAlignment = Enum.TextXAlignment.Left
		valuebox.FontFace = uipallet.Font
		valuebox.ClearTextOnFocus = false
		valuebox.Visible = false
		valuebox.Parent = slider
		local bkg = Instance.new('Frame')
		bkg.Name = 'Slider'
		bkg.Size = UDim2.fromOffset(200, 4)
		bkg.Position = UDim2.fromOffset(startpos, 13)
		bkg.BackgroundColor3 = Color3.new(1, 1, 1)
		bkg.Parent = slider
		addCorner(bkg, UDim.new(1, 0))
		local fill = bkg:Clone()
		fill.Name = 'Fill'
		fill.Size = UDim2.fromScale(0.44, 1)
		fill.Position = UDim2.new()
		fill.BackgroundTransparency = 1
		fill.Parent = bkg
		local rainbowTable = {}
		for i = 0, 1, 0.1 do
			table.insert(rainbowTable, ColorSequenceKeypoint.new(i, Color3.fromHSV(i, 1, 1)))
		end
		local gradient = Instance.new('UIGradient')
		gradient.Color = ColorSequence.new(rainbowTable)
		gradient.Parent = bkg
		local knob = Instance.new('Frame')
		knob.Name = 'Knob'
		knob.Size = UDim2.fromOffset(10, 10)
		knob.Position = UDim2.new(1, -5, 0, -3)
		knob.BackgroundColor3 = Color3.new(1, 1, 1)
		knob.Parent = fill
		addCorner(knob, UDim.new(1, 0))
		optionsettings.Function = optionsettings.Function or function() end

		if not optionsettings.NoSave then
			function optionapi:Save(tab)
				tab[optionsettings.Name] = {
					Hue = self.Hue,
					Sat = self.Sat,
					Value = self.Value,
					Opacity = self.Opacity,
					Rainbow = self.Rainbow
				}
			end

			function optionapi:Load(tab)
				if tab.Rainbow ~= self.Rainbow then
					self:Toggle()
				end
				if self.Hue ~= tab.Hue or self.Sat ~= tab.Sat or self.Value ~= tab.Value or self.Opacity ~= tab.Opacity then
					self:SetValue(tab.Hue, tab.Sat, tab.Value, tab.Opacity)
				end
			end
		end

		function optionapi:SetValue(h, s, v, o)
			self.Hue = h or self.Hue
			self.Sat = s or self.Sat
			self.Value = v or self.Value
			self.Opacity = o or self.Opacity
			if self.Rainbow then
				fill.Size = UDim2.fromScale(math.clamp(self.Hue, 0, 0.99), 1)
				valuebutton.Text = 'Rainbow'
			else
				tween:Tween(fill, uipallet.Tween, {
					Size = UDim2.fromScale(math.clamp(self.Hue, 0, 0.99), 1)
				})
				local text = Color3.fromHSV(self.Hue, self.Sat, self.Value)
				valuebutton.Text = math.round(text.R * 255) .. ', ' .. math.round(text.G * 255) .. ', ' .. math.round(text.B * 255)
			end
			optionsettings.Function(self.Hue, self.Sat, self.Value, self.Opacity)
		end

		function optionapi:Toggle()
			self.Rainbow = not self.Rainbow
			if self.Rainbow then
				table.insert(mainapi.RainbowTable, self)
			else
				local ind = table.find(mainapi.RainbowTable, self)
				if ind then
					table.remove(mainapi.RainbowTable, ind)
				end
			end
		end

		local doubleClick = tick()
		slider.InputBegan:Connect(function(inputObj)
			if inputObj.UserInputType == Enum.UserInputType.MouseButton1 or inputObj.UserInputType == Enum.UserInputType.Touch then
				activeSliderDrag = true
				setParentScrolling(slider, false)
				if doubleClick > tick() then
					optionapi:Toggle()
				end
				doubleClick = tick() + 0.3
				optionapi:SetValue(math.clamp((inputObj.Position.X - bkg.AbsolutePosition.X) / math.max(bkg.AbsoluteSize.X, 1), 0, 1))

				local changed = inputService.InputChanged:Connect(function(input)
					local match = (inputObj.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
						or (inputObj.UserInputType == Enum.UserInputType.Touch and input == inputObj)
					if match then
						optionapi:SetValue(math.clamp((input.Position.X - bkg.AbsolutePosition.X) / math.max(bkg.AbsoluteSize.X, 1), 0, 1))
					end
				end)

				local ended
				ended = inputObj.Changed:Connect(function()
					if inputObj.UserInputState == Enum.UserInputState.End then
						activeSliderDrag = false
						setParentScrolling(slider, true)
						if changed then changed:Disconnect() end
						if ended then ended:Disconnect() end
					end
				end)
			end
		end)

		valuebutton.MouseButton1Click:Connect(function()
			valuebutton.Visible = false
			valuebox.Visible = true
			valuebox:CaptureFocus()
			local text = Color3.fromHSV(optionapi.Hue, optionapi.Sat, optionapi.Value)
			valuebox.Text = math.round(text.R * 255) .. ', ' .. math.round(text.G * 255) .. ', ' .. math.round(text.B * 255)
		end)

		valuebox.FocusLost:Connect(function(enter)
			valuebutton.Visible = true
			valuebox.Visible = false
			if enter then
				local commas = valuebox.Text:split(',')
				local suc, res = pcall(function()
					return tonumber(commas[1]) and Color3.fromRGB(tonumber(commas[1]), tonumber(commas[2]), tonumber(commas[3])) or Color3.fromHex(valuebox.Text)
				end)
				if suc and res then
					if optionapi.Rainbow then
						optionapi:Toggle()
					end
					optionapi:SetValue(res:ToHSV())
				end
			end
		end)

		optionapi.Object = slider
		api.Options[optionsettings.Name] = optionapi
		return optionapi
	end,
	Dropdown = function(optionsettings, children, api)
		local list = optionsettings.List or {}
		local defaultVal = optionsettings.Default and table.find(list, optionsettings.Default) and optionsettings.Default or list[1] or 'None'
		local optionapi = {
			Type = 'Dropdown',
			Value = defaultVal,
			Index = 0
		}

		local dropdown = Instance.new('TextButton')
		dropdown.Name = optionsettings.Name .. 'Dropdown'
		dropdown.Size = UDim2.new(1, 0, 0, 28)
		dropdown.BackgroundTransparency = 1
		dropdown.Text = ''
		dropdown.Visible = optionsettings.Visible == nil or optionsettings.Visible
		dropdown.Parent = children
		local title = Instance.new('TextLabel')
		title.Size = UDim2.new(1, -13, 1, 0)
		title.Position = UDim2.fromOffset(13 + (optionsettings.Darker and 20 or 0), 0)
		title.BackgroundTransparency = 1
		title.Text = optionsettings.Name .. ': ' .. optionapi.Value
		title.TextColor3 = color.Dark(uipallet.Text, 0.21)
		title.TextSize = 18
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.FontFace = uipallet.Font
		title.Parent = dropdown
		optionsettings.Function = optionsettings.Function or function() end

		if not optionsettings.NoSave then
			function optionapi:Save(tab)
				tab[optionsettings.Name] = {Value = self.Value}
			end

			function optionapi:Load(tab)
				if self.Value ~= tab.Value then
					self:SetValue(tab.Value)
				end
			end
		end

		function optionapi:Change(newlist)
			optionsettings.List = newlist or {}
			if not table.find(optionsettings.List, self.Value) then
				self:SetValue(optionsettings.List[1])
			end
		end

		function optionapi:SetValue(val, mouse)
			self.Value = table.find(optionsettings.List, val) and val or optionsettings.List[1] or 'None'
			title.Text = optionsettings.Name .. ': ' .. self.Value
			optionsettings.Function(self.Value, mouse)
		end

		dropdown.MouseButton1Click:Connect(function()
			if #optionsettings.List == 0 then return end
			local idx = table.find(optionsettings.List, optionapi.Value) or 0
			optionapi:SetValue(optionsettings.List[(idx % #optionsettings.List) + 1], true)
		end)
		dropdown.MouseButton2Click:Connect(function()
			if #optionsettings.List == 0 then return end
			local idx = (table.find(optionsettings.List, optionapi.Value) or 1) - 1
			optionapi:SetValue(optionsettings.List[idx < 1 and #optionsettings.List or idx], true)
		end)

		optionapi.Object = dropdown
		api.Options[optionsettings.Name] = optionapi
		return optionapi
	end,
	Font = function(optionsettings, children, api)
		local fonts = {'Custom'}
		if optionsettings.Blacklist then
			table.insert(fonts, 1, optionsettings.Blacklist)
		end
		for _, v in Enum.Font:GetEnumItems() do
			if not table.find(fonts, v.Name) then table.insert(fonts, v.Name) end
		end

		local optionapi = {Value = Font.fromEnum(Enum.Font[fonts[1]] or Enum.Font.Gotham)}
		local fontdropdown
		local fontbox
		optionsettings.Function = optionsettings.Function or function() end

		fontdropdown = components.Dropdown({
			Name = optionsettings.Name,
			List = fonts,
			Function = function(val)
				fontbox.Object.Visible = val == 'Custom' and fontdropdown.Object.Visible
				if val ~= 'Custom' then
					optionapi.Value = Font.fromEnum(Enum.Font[val])
					optionsettings.Function(optionapi.Value)
				else
					pcall(function()
						optionapi.Value = Font.fromId(tonumber(fontbox.Value))
					end)
					optionsettings.Function(optionapi.Value)
				end
			end,
			Darker = optionsettings.Darker,
			Visible = optionsettings.Visible
		}, children, api)
		optionapi.Object = fontdropdown.Object
		fontbox = components.TextBox({
			Name = optionsettings.Name .. ' Asset',
			Placeholder = 'font (rbxasset)',
			Function = function()
				if fontdropdown.Value == 'Custom' then
					pcall(function()
						optionapi.Value = Font.fromId(tonumber(fontbox.Value))
					end)
					optionsettings.Function(optionapi.Value)
				end
			end,
			Visible = false,
			Darker = true
		}, children, api)

		fontdropdown.Object:GetPropertyChangedSignal('Visible'):Connect(function()
			fontbox.Object.Visible = fontdropdown.Object.Visible and fontdropdown.Value == 'Custom'
		end)

		return optionapi
	end,
	Slider = function(optionsettings, children, api)
		local optionapi = {
			Type = 'Slider',
			Value = optionsettings.Default or optionsettings.Min,
			Max = optionsettings.Max,
			Index = getTableSize(api.Options)
		}

		local startpos = getfontsize(optionsettings.Name, 18, uipallet.Font).X + (optionsettings.Darker and 20 or 0) + 26
		local slider = Instance.new('TextButton')
		slider.Name = optionsettings.Name .. 'Slider'
		slider.Size = UDim2.new(1, 0, 0, 28)
		slider.BackgroundTransparency = 1
		slider.Text = ''
		slider.Visible = optionsettings.Visible == nil or optionsettings.Visible
		slider.Parent = children
		local title = Instance.new('TextLabel')
		title.Size = UDim2.new(1, -13, 1, 0)
		title.Position = UDim2.fromOffset(13 + (optionsettings.Darker and 20 or 0), 0)
		title.BackgroundTransparency = 1
		title.Text = optionsettings.Name
		title.TextColor3 = color.Dark(uipallet.Text, 0.21)
		title.TextSize = 18
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.FontFace = uipallet.Font
		title.Parent = slider
		local valuebutton = Instance.new('TextButton')
		valuebutton.Name = 'Value'
		valuebutton.Size = UDim2.new(1, -13, 1, 0)
		valuebutton.Position = UDim2.fromOffset(startpos + 210, 0)
		valuebutton.BackgroundTransparency = 1
		valuebutton.Text = optionapi.Value .. (optionsettings.Suffix and ' ' .. (type(optionsettings.Suffix) == 'function' and optionsettings.Suffix(optionapi.Value) or optionsettings.Suffix) or '')
		valuebutton.TextColor3 = color.Dark(uipallet.Text, 0.21)
		valuebutton.TextSize = 18
		valuebutton.TextXAlignment = Enum.TextXAlignment.Left
		valuebutton.FontFace = uipallet.Font
		valuebutton.Parent = slider
		local valuebox = Instance.new('TextBox')
		valuebox.Name = 'Box'
		valuebox.Size = valuebutton.Size
		valuebox.Position = valuebutton.Position
		valuebox.BackgroundTransparency = 1
		valuebox.Text = tostring(optionapi.Value)
		valuebox.TextColor3 = color.Dark(uipallet.Text, 0.21)
		valuebox.TextSize = 18
		valuebox.TextXAlignment = Enum.TextXAlignment.Left
		valuebox.FontFace = uipallet.Font
		valuebox.ClearTextOnFocus = false
		valuebox.Visible = false
		valuebox.Parent = slider
		local bkg = Instance.new('Frame')
		bkg.Name = 'Slider'
		bkg.Size = UDim2.fromOffset(200, 4)
		bkg.Position = UDim2.fromOffset(startpos, 13)
		bkg.BackgroundColor3 = uipallet.Main
		bkg.Parent = slider
		addCorner(bkg, UDim.new(1, 0))
		local fill = bkg:Clone()
		fill.Name = 'Fill'
		local span = math.max(optionsettings.Max - optionsettings.Min, 0.0001)
		fill.Size = UDim2.fromScale(math.clamp((optionapi.Value - optionsettings.Min) / span, 0, 1), 1)
		fill.Position = UDim2.new()
		fill.BackgroundColor3 = color.Dark(uipallet.MainColor, 0.5)
		fill.Parent = bkg
		local knob = Instance.new('Frame')
		knob.Name = 'Knob'
		knob.Size = UDim2.fromOffset(10, 10)
		knob.Position = UDim2.new(1, -5, 0, -3)
		knob.BackgroundColor3 = uipallet.MainColor
		knob.Parent = fill
		addCorner(knob, UDim.new(1, 0))
		optionsettings.Function = optionsettings.Function or function() end
		optionsettings.Decimal = optionsettings.Decimal or 1

		if not optionsettings.NoSave then
			function optionapi:Save(tab)
				tab[optionsettings.Name] = {
					Value = self.Value,
					Max = self.Max
				}
			end

			function optionapi:Load(tab)
				local newval = tab.Value == tab.Max and tab.Max ~= self.Max and self.Max or tab.Value
				if self.Value ~= newval then
					self:SetValue(newval, nil, true)
				end
			end
		end

		function optionapi:Color()
			fill.BackgroundColor3 = color.Dark(uipallet.MainColor, 0.5)
			knob.BackgroundColor3 = uipallet.MainColor
		end

		function optionapi:SetValue(value, pos, final)
			if tonumber(value) == math.huge or value ~= value then return end
			value = math.clamp(value, optionsettings.Min, optionsettings.Max)
			local check = self.Value ~= value
			self.Value = value
			local calcPos = pos or math.clamp((value - optionsettings.Min) / span, 0, 1)
			tween:Tween(fill, uipallet.Tween, {
				Size = UDim2.fromScale(math.clamp(calcPos, 0, 1), 1)
			})
			valuebutton.Text = self.Value .. (optionsettings.Suffix and ' ' .. (type(optionsettings.Suffix) == 'function' and optionsettings.Suffix(self.Value) or optionsettings.Suffix) or '')
			if check or final then
				optionsettings.Function(value, final)
			end
		end

		slider.InputBegan:Connect(function(inputObj)
			if inputObj.UserInputType == Enum.UserInputType.MouseButton1 or inputObj.UserInputType == Enum.UserInputType.Touch then
				activeSliderDrag = true
				setParentScrolling(slider, false)
				local newPosition = math.clamp((inputObj.Position.X - bkg.AbsolutePosition.X) / math.max(bkg.AbsoluteSize.X, 1), 0, 1)
				optionapi:SetValue(math.floor((optionsettings.Min + span * newPosition) * optionsettings.Decimal) / optionsettings.Decimal, newPosition)
				local lastValue = optionapi.Value
				local lastPosition = newPosition

				local changed = inputService.InputChanged:Connect(function(input)
					local match = (inputObj.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
						or (inputObj.UserInputType == Enum.UserInputType.Touch and input == inputObj)
					if match then
						local p = math.clamp((input.Position.X - bkg.AbsolutePosition.X) / math.max(bkg.AbsoluteSize.X, 1), 0, 1)
						optionapi:SetValue(math.floor((optionsettings.Min + span * p) * optionsettings.Decimal) / optionsettings.Decimal, p)
						lastValue = optionapi.Value
						lastPosition = p
					end
				end)

				local ended
				ended = inputObj.Changed:Connect(function()
					if inputObj.UserInputState == Enum.UserInputState.End then
						activeSliderDrag = false
						setParentScrolling(slider, true)
						if changed then changed:Disconnect() end
						if ended then ended:Disconnect() end
						optionapi:SetValue(lastValue, lastPosition, true)
					end
				end)
			end
		end)

		valuebutton.MouseButton1Click:Connect(function()
			valuebutton.Visible = false
			valuebox.Visible = true
			valuebox.Text = tostring(optionapi.Value)
			valuebox:CaptureFocus()
		end)

		valuebox.FocusLost:Connect(function(enter)
			valuebutton.Visible = true
			valuebox.Visible = false
			if enter and tonumber(valuebox.Text) then
				optionapi:SetValue(tonumber(valuebox.Text), nil, true)
			end
		end)

		optionapi.Object = slider
		api.Options[optionsettings.Name] = optionapi
		return optionapi
	end,
	TextBox = function(optionsettings, children, api)
		local optionapi = {
			Type = 'TextBox',
			Value = optionsettings.Default or '',
			Index = 0
		}

		local textbox = Instance.new('TextButton')
		textbox.Name = optionsettings.Name .. 'TextBox'
		textbox.Size = UDim2.new(1, 0, 0, 55)
		textbox.BackgroundTransparency = 1
		textbox.Text = ''
		textbox.Visible = optionsettings.Visible == nil or optionsettings.Visible
		textbox.Parent = children
		local title = Instance.new('TextLabel')
		title.Size = UDim2.new(1, -13, 1, -27)
		title.Position = UDim2.fromOffset(13 + (optionsettings.Darker and 20 or 0), 0)
		title.BackgroundTransparency = 1
		title.Text = optionsettings.Name
		title.TextColor3 = color.Dark(uipallet.Text, 0.21)
		title.TextSize = 18
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.FontFace = uipallet.Font
		title.Parent = textbox
		local box = Instance.new('TextBox')
		box.Size = UDim2.new(1, -13, 1, -28)
		box.Position = UDim2.fromOffset(13 + (optionsettings.Darker and 20 or 0), 28)
		box.BackgroundTransparency = 1
		box.Text = optionsettings.Default or ''
		box.PlaceholderText = optionsettings.Placeholder or 'Click to set'
		box.TextColor3 = color.Dark(uipallet.Text, 0.21)
		box.PlaceholderColor3 = color.Dark(uipallet.Text, 0.31)
		box.TextSize = 18
		box.TextXAlignment = Enum.TextXAlignment.Left
		box.FontFace = uipallet.Font
		box.ClearTextOnFocus = false
		box.Parent = textbox
		optionsettings.Function = optionsettings.Function or function() end

		if not optionsettings.NoSave then
			function optionapi:Save(tab)
				tab[optionsettings.Name] = {Value = self.Value}
			end

			function optionapi:Load(tab)
				if self.Value ~= tab.Value then
					self:SetValue(tab.Value)
				end
			end
		end

		function optionapi:SetValue(val, enter)
			self.Value = val
			if box.Text ~= val then
				box.Text = val
			end
			optionsettings.Function(val, enter)
		end

		textbox.MouseButton1Click:Connect(function()
			box:CaptureFocus()
		end)
		box.FocusLost:Connect(function(enter)
			optionapi:SetValue(box.Text, enter)
		end)
		box:GetPropertyChangedSignal('Text'):Connect(function()
			optionapi:SetValue(box.Text, false)
		end)

		optionapi.Object = textbox
		api.Options[optionsettings.Name] = optionapi
		return optionapi
	end,
	TextList = function(optionsettings, children, api)
		local optionapi = {
			Type = 'TextList',
			List = optionsettings.Default or {},
			ListEnabled = optionsettings.Default or {},
			Objects = {},
			Window = {Visible = false},
			Index = getTableSize(api.Options)
		}
		optionsettings.Color = optionsettings.Color or Color3.fromRGB(5, 134, 105)

		local textlist = Instance.new('TextButton')
		textlist.Name = optionsettings.Name .. 'TextList'
		textlist.Size = UDim2.new(1, 0, 0, 55)
		textlist.BackgroundTransparency = 1
		textlist.Text = ''
		textlist.Visible = optionsettings.Visible == nil or optionsettings.Visible
		textlist.Parent = children
		local title = Instance.new('TextLabel')
		title.Size = UDim2.new(1, -13, 0, 28)
		title.Position = UDim2.fromOffset(13 + (optionsettings.Darker and 20 or 0), 0)
		title.BackgroundTransparency = 1
		title.Text = optionsettings.Name
		title.TextColor3 = color.Dark(uipallet.Text, 0.21)
		title.TextSize = 18
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.FontFace = uipallet.Font
		title.Parent = textlist
		local box = Instance.new('TextBox')
		box.Size = UDim2.new(1, -13, 0, 28)
		box.Position = UDim2.fromOffset(13 + (optionsettings.Darker and 20 or 0), 28)
		box.BackgroundTransparency = 1
		box.Text = ''
		box.PlaceholderText = optionsettings.Placeholder or 'Add entry...'
		box.TextColor3 = color.Dark(uipallet.Text, 0.21)
		box.PlaceholderColor3 = color.Dark(uipallet.Text, 0.31)
		box.TextSize = 18
		box.TextXAlignment = Enum.TextXAlignment.Left
		box.FontFace = uipallet.Font
		box.ClearTextOnFocus = false
		box.Parent = textlist
		local listChildren = Instance.new('Frame')
		listChildren.Size = UDim2.new()
		listChildren.Position = UDim2.fromOffset(0, 55)
		listChildren.BackgroundTransparency = 1
		listChildren.Visible = false
		listChildren.Parent = textlist
		optionsettings.Function = optionsettings.Function or function() end

		if not optionsettings.NoSave then
			function optionapi:Save(tab)
				tab[optionsettings.Name] = {
					List = self.List,
					ListEnabled = self.ListEnabled
				}
			end

			function optionapi:Load(tab)
				self.List = tab.List or {}
				self.ListEnabled = tab.ListEnabled or {}
				self:ChangeValue()
			end
		end

		function optionapi:Color()
			if listChildren.Visible then
				if optionsettings.Profiles then
					if self.Selected and self.Selected:FindFirstChildOfClass('TextLabel') then
						self.Selected:FindFirstChildOfClass('TextLabel').TextColor3 = uipallet.MainColor
					end
				else
					for _, object in self.Objects do
						if object:FindFirstChild('Dot') and object.Dot:FindFirstChild('Dot') then
							object.Dot.Dot.BackgroundColor3 = uipallet.MainColor
						end
					end
				end
			end
		end

		function optionapi:ChangeValue(val)
			if val and val ~= '' then
				if optionsettings.Profiles then
					local ind = self:GetValue(val)
					if ind then
						if val ~= 'default' then
							table.remove(mainapi.Profiles, ind)
							if isfile(PROFILES_FOLDER .. '/' .. val .. mainapi.Place .. '.txt') and delfile then
								pcall(delfile, PROFILES_FOLDER .. '/' .. val .. mainapi.Place .. '.txt')
							end
						end
					else
						table.insert(mainapi.Profiles, {Name = val, Bind = {}})
					end
				else
					local ind = table.find(self.List, val)
					if ind then
						table.remove(self.List, ind)
						local enInd = table.find(self.ListEnabled, val)
						if enInd then
							table.remove(self.ListEnabled, enInd)
						end
					else
						table.insert(self.List, val)
						table.insert(self.ListEnabled, val)
					end
				end
			end

			optionsettings.Function(self.List)
			for _, v in self.Objects do
				v:Destroy()
			end
			table.clear(self.Objects)
			self.Selected = nil

			local list = (optionsettings.Profiles and mainapi.Profiles or self.List)
			for i, v in list do
				local enabled = table.find(self.ListEnabled, v)
				local object = Instance.new('TextButton')
				object.Size = UDim2.new(1, 0, 0, 28)
				object.Position = UDim2.fromOffset(title.Position.X.Offset + 7, -28 + (i * 28))
				object.BackgroundTransparency = 1
				object.Text = ''
				object.Parent = listChildren
				local objecttitle = Instance.new('TextLabel')
				objecttitle.Size = UDim2.new(1, -13, 1, 0)
				objecttitle.Position = UDim2.fromOffset(13, 0)
				objecttitle.BackgroundTransparency = 1
				objecttitle.Text = optionsettings.Profiles and v.Name or v
				objecttitle.TextColor3 = color.Dark(uipallet.Text, 0.21)
				objecttitle.TextSize = 18
				objecttitle.TextXAlignment = Enum.TextXAlignment.Left
				objecttitle.FontFace = uipallet.Font
				objecttitle.Parent = object

				if optionsettings.Profiles then
					object.MouseButton1Click:Connect(function()
						mainapi:Save(v.Name)
						mainapi:Load(true)
					end)
					object.MouseButton2Click:Connect(function()
						if v.Name ~= mainapi.Profile then
							optionapi:ChangeValue(v.Name)
						end
					end)
					if v.Name == mainapi.Profile then
						objecttitle.TextColor3 = uipallet.MainColor
						objecttitle.TextStrokeTransparency = 0.5
						self.Selected = object
					end
				else
					local objectdot = Instance.new('Frame')
					objectdot.Name = 'Dot'
					objectdot.Size = UDim2.fromOffset(10, 10)
					objectdot.Position = UDim2.fromOffset(getfontsize(v, 18, uipallet.Font).X + 22, 10)
					objectdot.BackgroundColor3 = uipallet.Main
					objectdot.Parent = object
					addCorner(objectdot, UDim.new(1, 0))
					local objectdotin = objectdot:Clone()
					objectdotin.Size = UDim2.fromOffset(enabled and 10 or 0, enabled and 10 or 0)
					objectdotin.Position = UDim2.fromScale(0.5, 0.5)
					objectdotin.AnchorPoint = Vector2.new(0.5, 0.5)
					objectdotin.BackgroundColor3 = uipallet.MainColor
					objectdotin.Parent = objectdot
					object.MouseButton1Click:Connect(function()
						local ind = table.find(self.ListEnabled, v)
						if ind then
							table.remove(self.ListEnabled, ind)
						else
							table.insert(self.ListEnabled, v)
						end
						objectdotin.Visible = true
						tween:Tween(objectdotin, TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
							Size = UDim2.fromOffset((not ind) and 10 or 0, (not ind) and 10 or 0)
						})
						task.delay(0.1, function()
							objectdotin.Visible = objectdotin.Size ~= UDim2.new()
						end)
						optionsettings.Function()
					end)
					object.MouseButton2Click:Connect(function()
						self:ChangeValue(v)
					end)
				end
				table.insert(self.Objects, object)
			end
			listChildren.Size = UDim2.new(1, 0, 0, (#list * 28))
			if listChildren.Visible then
				textlist.Size = UDim2.new(1, 0, 0, 55 + listChildren.Size.Y.Offset)
			end
		end

		if optionsettings.Profiles then
			function optionapi:GetValue(name)
				for i, v in mainapi.Profiles do
					if v.Name == name then
						return i
					end
				end
			end
		end

		box.FocusLost:Connect(function(enter)
			if enter and box.Text ~= '' and not table.find(optionapi.List, box.Text) then
				optionapi:ChangeValue(box.Text)
				box.Text = ''
			end
		end)
		textlist.MouseButton1Click:Connect(function()
			listChildren.Visible = not listChildren.Visible
			textlist.Size = UDim2.new(1, 0, 0, listChildren.Visible and (55 + listChildren.Size.Y.Offset) or 55)
		end)

		if optionsettings.Default then
			optionapi:ChangeValue()
		end
		optionapi.Object = textlist
		api.Options[optionsettings.Name] = optionapi
		return optionapi
	end,
	Toggle = function(optionsettings, children, api)
		local optionapi = {
			Type = 'Toggle',
			Enabled = false,
			Index = getTableSize(api.Options),
			ArrayName = optionsettings.ArrayListName or optionsettings.Name,
			ExtraText = optionsettings.ExtraText,
			Category = api.Category
		}

		local toggle = Instance.new('TextButton')
		toggle.Name = optionsettings.Name .. 'Toggle'
		toggle.Size = UDim2.new(1, 0, 0, 28)
		toggle.BackgroundTransparency = 1
		toggle.Text = ''
		toggle.Visible = optionsettings.Visible == nil or optionsettings.Visible
		toggle.Parent = children
		local title = Instance.new('TextLabel')
		title.Size = UDim2.new(1, -13, 1, 0)
		title.Position = UDim2.fromOffset(13 + (optionsettings.Darker and 20 or 0), 0)
		title.BackgroundTransparency = 1
		title.Text = optionsettings.Name
		title.TextColor3 = color.Dark(uipallet.Text, 0.21)
		title.TextSize = 18
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.FontFace = uipallet.Font
		title.Parent = toggle
		local knobholder = Instance.new('Frame')
		knobholder.Name = 'Knob'
		knobholder.Size = UDim2.fromOffset(10, 10)
		knobholder.Position = UDim2.fromOffset(getfontsize(optionsettings.Name, 18, uipallet.Font).X + (optionsettings.Darker and 20 or 0) + 22, 10)
		knobholder.BackgroundColor3 = uipallet.Main
		knobholder.Parent = toggle
		addCorner(knobholder, UDim.new(1, 0))
		local knob = knobholder:Clone()
		knob.Size = UDim2.new()
		knob.Position = UDim2.fromScale(0.5, 0.5)
		knob.AnchorPoint = Vector2.new(0.5, 0.5)
		knob.BackgroundColor3 = uipallet.MainColor
		knob.Parent = knobholder
		optionsettings.Function = optionsettings.Function or function() end

		if optionsettings.ArrayList then
			mainapi.ArrayListToggles[optionapi.ArrayName] = optionapi
		end

		if not optionsettings.NoSave then
			function optionapi:Save(tab)
				tab[optionsettings.Name] = {Enabled = self.Enabled}
			end

			function optionapi:Load(tab)
				if self.Enabled ~= tab.Enabled then
					self:Toggle()
				end
			end
		end

		function optionapi:Color()
			if self.Enabled then
				knob.BackgroundColor3 = uipallet.MainColor
			end
		end

		function optionapi:Toggle()
			self.Enabled = not self.Enabled
			knob.Visible = true
			tween:Tween(knob, TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
				Size = UDim2.fromOffset(self.Enabled and 10 or 0, self.Enabled and 10 or 0)
			})
			task.delay(0.1, function()
				knob.Visible = knob.Size ~= UDim2.new() or self.Enabled
			end)
			optionsettings.Function(self.Enabled)
			if optionsettings.ArrayList then
				mainapi:UpdateTextGUI()
			end
		end

		toggle.MouseButton1Click:Connect(function()
			optionapi:Toggle()
		end)

		if optionsettings.Default then
			optionapi:Toggle()
		end
		optionapi.Object = toggle
		if not optionsettings.Special then
			api.Options[optionsettings.Name] = optionapi
		end
		return optionapi
	end,
	TwoSlider = function(optionsettings, children, api)
		local optionapi = {
			Type = 'TwoSlider',
			ValueMin = optionsettings.DefaultMin or optionsettings.Min,
			ValueMax = optionsettings.DefaultMax or optionsettings.Max,
			Max = optionsettings.Max,
			Index = getTableSize(api.Options)
		}

		local startpos = getfontsize(optionsettings.Name, 18, uipallet.Font).X + (optionsettings.Darker and 20 or 0) + 26
		local slider = Instance.new('TextButton')
		slider.Name = optionsettings.Name .. 'Slider'
		slider.Size = UDim2.new(1, 0, 0, 28)
		slider.BackgroundTransparency = 1
		slider.Text = ''
		slider.Visible = optionsettings.Visible == nil or optionsettings.Visible
		slider.Parent = children
		local title = Instance.new('TextLabel')
		title.Size = UDim2.new(1, -13, 1, 0)
		title.Position = UDim2.fromOffset(13 + (optionsettings.Darker and 20 or 0), 0)
		title.BackgroundTransparency = 1
		title.Text = optionsettings.Name
		title.TextColor3 = color.Dark(uipallet.Text, 0.21)
		title.TextSize = 18
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.FontFace = uipallet.Font
		title.Parent = slider
		local valuebutton = Instance.new('TextButton')
		valuebutton.Name = 'Value'
		valuebutton.Size = UDim2.new(1, -13, 1, 0)
		valuebutton.Position = UDim2.fromOffset(startpos + 210, 0)
		valuebutton.BackgroundTransparency = 1
		valuebutton.Text = optionapi.ValueMin .. ' ' .. optionapi.ValueMax
		valuebutton.TextColor3 = color.Dark(uipallet.Text, 0.21)
		valuebutton.TextSize = 18
		valuebutton.TextXAlignment = Enum.TextXAlignment.Left
		valuebutton.FontFace = uipallet.Font
		valuebutton.Parent = slider
		local valuebox = Instance.new('TextBox')
		valuebox.Name = 'Box'
		valuebox.Size = valuebutton.Size
		valuebox.Position = valuebutton.Position
		valuebox.BackgroundTransparency = 1
		valuebox.Text = optionapi.ValueMin .. ' ' .. optionapi.ValueMax
		valuebox.TextColor3 = color.Dark(uipallet.Text, 0.21)
		valuebox.TextSize = 18
		valuebox.TextXAlignment = Enum.TextXAlignment.Left
		valuebox.FontFace = uipallet.Font
		valuebox.ClearTextOnFocus = false
		valuebox.Visible = false
		valuebox.Parent = slider
		local bkg = Instance.new('Frame')
		bkg.Name = 'Slider'
		bkg.Size = UDim2.fromOffset(200, 4)
		bkg.Position = UDim2.fromOffset(startpos, 13)
		bkg.BackgroundColor3 = uipallet.Main
		bkg.Parent = slider
		addCorner(bkg, UDim.new(1, 0))
		local fill = bkg:Clone()
		fill.Name = 'Fill'
		local span = math.max(optionsettings.Max - optionsettings.Min, 0.0001)
		fill.Position = UDim2.fromScale(math.clamp((optionapi.ValueMin - optionsettings.Min) / span, 0, 1), 0)
		fill.Size = UDim2.fromScale(math.max(math.clamp((optionapi.ValueMax - optionsettings.Min) / span, 0, 1) - fill.Position.X.Scale, 0), 1)
		fill.BackgroundColor3 = color.Dark(uipallet.MainColor, 0.5)
		fill.Parent = bkg
		local knob = Instance.new('Frame')
		knob.Name = 'Knob'
		knob.Size = UDim2.fromOffset(10, 10)
		knob.Position = UDim2.fromOffset(-5, -3)
		knob.BackgroundColor3 = uipallet.MainColor
		knob.Parent = fill
		addCorner(knob, UDim.new(1, 0))
		local knobmax = knob:Clone()
		knobmax.Name = 'KnobMax'
		knobmax.Position = UDim2.new(1, -5, 0, -3)
		knobmax.Parent = fill
		optionsettings.Function = optionsettings.Function or function() end
		optionsettings.Decimal = optionsettings.Decimal or 1
		local random = Random.new()

		if not optionsettings.NoSave then
			function optionapi:Save(tab)
				tab[optionsettings.Name] = {
					ValueMin = self.ValueMin,
					ValueMax = self.ValueMax
				}
			end

			function optionapi:Load(tab)
				if self.ValueMin ~= tab.ValueMin then
					self:SetValue(false, tab.ValueMin)
				end
				if self.ValueMax ~= tab.ValueMax then
					self:SetValue(true, tab.ValueMax)
				end
			end
		end

		function optionapi:Color()
			fill.BackgroundColor3 = color.Dark(uipallet.MainColor, 0.5)
			knob.BackgroundColor3 = uipallet.MainColor
			knobmax.BackgroundColor3 = uipallet.MainColor
		end

		function optionapi:GetRandomValue()
			return random:NextNumber(math.min(optionapi.ValueMin, optionapi.ValueMax), math.max(optionapi.ValueMin, optionapi.ValueMax))
		end

		function optionapi:SetValue(max, value, final)
			if tonumber(value) == math.huge or value ~= value then return end
			value = math.clamp(value, optionsettings.Min, optionsettings.Max)
			self[max and 'ValueMax' or 'ValueMin'] = value
			if self.ValueMin > self.ValueMax then
				self.ValueMin, self.ValueMax = self.ValueMax, self.ValueMin
			end
			valuebutton.Text = self.ValueMin .. ' ' .. self.ValueMax
			local minPos = math.clamp((self.ValueMin - optionsettings.Min) / span, 0, 1)
			local maxPos = math.clamp((self.ValueMax - optionsettings.Min) / span, 0, 1)
			tween:Tween(fill, TweenInfo.new(0.1), {
				Position = UDim2.fromScale(minPos, 0),
				Size = UDim2.fromScale(math.max(maxPos - minPos, 0.02), 1)
			})
			optionsettings.Function(self.ValueMin, self.ValueMax, final)
		end

		slider.InputBegan:Connect(function(inputObj)
			if inputObj.UserInputType == Enum.UserInputType.MouseButton1 or inputObj.UserInputType == Enum.UserInputType.Touch then
				activeSliderDrag = true
				setParentScrolling(slider, false)
				local maxCheck = math.abs(inputObj.Position.X - knobmax.AbsolutePosition.X) < math.abs(inputObj.Position.X - knob.AbsolutePosition.X)
				local newPosition = math.clamp((inputObj.Position.X - bkg.AbsolutePosition.X) / math.max(bkg.AbsoluteSize.X, 1), 0, 1)
				optionapi:SetValue(maxCheck, math.floor((optionsettings.Min + span * newPosition) * optionsettings.Decimal) / optionsettings.Decimal, false)

				local changed = inputService.InputChanged:Connect(function(input)
					local match = (inputObj.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
						or (inputObj.UserInputType == Enum.UserInputType.Touch and input == inputObj)
					if match then
						local p = math.clamp((input.Position.X - bkg.AbsolutePosition.X) / math.max(bkg.AbsoluteSize.X, 1), 0, 1)
						optionapi:SetValue(maxCheck, math.floor((optionsettings.Min + span * p) * optionsettings.Decimal) / optionsettings.Decimal, false)
					end
				end)

				local ended
				ended = inputObj.Changed:Connect(function()
					if inputObj.UserInputState == Enum.UserInputState.End then
						activeSliderDrag = false
						setParentScrolling(slider, true)
						if changed then changed:Disconnect() end
						if ended then ended:Disconnect() end
						optionapi:SetValue(true, optionapi.ValueMax, true)
					end
				end)
			end
		end)

		valuebutton.MouseButton1Click:Connect(function()
			valuebutton.Visible = false
			valuebox.Visible = true
			valuebox.Text = optionapi.ValueMin .. ' ' .. optionapi.ValueMax
			valuebox:CaptureFocus()
		end)

		valuebox.FocusLost:Connect(function(enter)
			valuebutton.Visible = true
			valuebox.Visible = false
			if enter then
				for i, v in valuebox.Text:split(' ') do
					if tonumber(v) then
						optionapi:SetValue(i == 2, tonumber(v), true)
					end
				end
			end
		end)

		optionapi.Object = slider
		api.Options[optionsettings.Name] = optionapi
		return optionapi
	end,
	Divider = function(children, text)
		local divider = Instance.new('Frame')
		divider.Name = 'Divider'
		divider.Size = UDim2.new(1, 0, 0, 1)
		divider.BackgroundColor3 = color.Light(uipallet.Main, 0.02)
		divider.BorderSizePixel = 0
		divider.Parent = children
		if text then
			local label = Instance.new('TextLabel')
			label.Name = 'DividerLabel'
			label.Size = UDim2.fromOffset(218, 27)
			label.BackgroundTransparency = 1
			label.Text = '          ' .. text:upper()
			label.TextXAlignment = Enum.TextXAlignment.Left
			label.TextColor3 = color.Dark(uipallet.Text, 0.43)
			label.TextSize = 9
			label.FontFace = uipallet.Font
			label.Parent = children
			divider.Position = UDim2.fromOffset(0, 26)
			divider.Parent = label
		end
	end
}

mainapi.Components = setmetatable(components, {
	__newindex = function(self, ind, func)
		for _, v in mainapi.Modules do
			rawset(v, 'Create' .. ind, function(_, settings)
				return func(settings, v.Children, v)
			end)
		end
		if mainapi.Legit then
			for _, v in mainapi.Legit.Modules do
				rawset(v, 'Create' .. ind, function(_, settings)
					return func(settings, v.Children, v)
				end)
			end
		end
		rawset(self, ind, func)
	end
})

function mainapi:UpdateTextGUI() end
function mainapi:UpdateGUI() end

task.spawn(function()
	repeat
		local hue = tick() * (0.2 * mainapi.RainbowSpeed.Value) % 1
		for _, v in mainapi.RainbowTable do
			v:SetValue(hue)
		end

		if mainapi.Categories.Themes and mainapi.Categories.Themes.Theme == 'Rainbow' then
			uipallet.MainColor = Color3.fromHSV(hue, 0.59, 1)
			uipallet.SecondaryColor = Color3.fromHSV((hue + 0.1) % 1, 0.59, 1)
		end

		mainapi:UpdateGUI(mainapi.GUIColor.Hue, mainapi.GUIColor.Sat, mainapi.GUIColor.Value, true)
		task.wait(1 / math.max(mainapi.RainbowUpdateSpeed.Value, 1))
	until mainapi.Loaded == nil
end)

addMaid(mainapi)

function mainapi:ToggleGUI(forceState)
	fixThread()
	if guiTween then
		guiTween:Cancel()
	end
	if forceState ~= nil then
		mainapi.Visible = forceState
	else
		mainapi.Visible = not mainapi.Visible
	end

	if mainapi.ToggleNotifications and mainapi.ToggleNotifications.Enabled then
		mainapi:CreateNotification('Toggled', 'Toggled Click GUI ' .. (mainapi.Visible and 'on' or 'off'), 1)
	end

	for _, mobileButton in mainapi.Modules do
		if mobileButton.Bind and mobileButton.Bind.Button then
			mobileButton.Bind.Button.Visible = not mainapi.Visible
		end
	end

	if mainapi.Visible then
		clickgui.Visible = true
		if refreshSearchFn then
			refreshSearchFn()
		end
	end

	guiTween = tweenService:Create(
		mainscale,
		TweenInfo.new(0.28, mainapi.Visible and Enum.EasingStyle.Exponential or Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{Scale = mainapi.Visible and 1 or 0}
	)
	guiTween:Play()
	guiTween.Completed:Once(function()
		if not mainapi.Visible and clickgui then
			clickgui.Visible = false
		end
	end)
end

function mainapi:CreateGUI()
	return self.Categories.Settings:CreateModule({
		Name = 'Settings',
		Tooltip = 'Miscellaneous options for the library.'
	})
end

function mainapi:CreateCategory(categorysettings)
	local realKey = categorysettings.RealName or categorysettings.Name
	if self.Categories[realKey] then
		return self.Categories[realKey]
	end
	if categorysettings.Name == 'Search' and self.Categories.Search then
		return self.Categories.Search
	end
	if categorysettings.Name == 'Themes' and self.Categories.Themes then
		return self.Categories.Themes
	end
	if categorysettings.Name == 'Settings' and self.Categories.Settings then
		return self.Categories.Settings
	end

	local categoryapi = {Type = 'Category', Name = categorysettings.Name}

	local buttonsize = getfontsize(categorysettings.Name, 18, uipallet.Font)
	local button = Instance.new('TextButton')
	button.Name = categorysettings.Name .. 'Tab'
	button.Size = UDim2.fromOffset(buttonsize.X + 42, 30)
	button.BackgroundTransparency = 1
	button.Text = ''
	button.ZIndex = 2
	button.Parent = categoryholder

	if categorysettings._MandatoryOrder then
		button.LayoutOrder = categorysettings._MandatoryOrder
	else
		customCategoryOrder += 1
		button.LayoutOrder = customCategoryOrder
	end

	local title = Instance.new('TextLabel')
	title.Name = 'Main'
	title.Size = UDim2.fromOffset(140, 30)
	title.Position = UDim2.fromOffset(28, 0)
	title.BackgroundTransparency = 1
	title.Text = categorysettings.Name
	title.TextColor3 = color.Dark(uipallet.Text, 0.21)
	title.TextSize = 18
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.FontFace = uipallet.Font
	title.ZIndex = 2
	title.Parent = button

	local lucideIconName = categorysettings.LucideIcon or categorysettings.Icon
	local iconObj
	local isImageIcon = lucideIconName ~= nil

	if isImageIcon then
		iconObj = Instance.new('ImageLabel')
		iconObj.Name = 'Icon'
		iconObj.Size = UDim2.fromOffset(18, 18)
		iconObj.Position = UDim2.fromOffset(3, 6)
		iconObj.BackgroundTransparency = 1
		iconObj.ImageColor3 = color.Dark(uipallet.Text, 0.21)
		iconObj.ScaleType = Enum.ScaleType.Fit
		iconObj.ZIndex = 2
		iconObj.Parent = button
		applyLucideToImage(iconObj, lucideIconName)
	else
		iconObj = Instance.new('TextLabel')
		iconObj.Name = 'Icon'
		iconObj.Size = UDim2.fromOffset(30, 30)
		iconObj.Position = UDim2.fromOffset(-3, 0)
		iconObj.BackgroundTransparency = 1
		iconObj.Text = categorysettings.RiseIcon or 'a'
		iconObj.TextColor3 = color.Dark(uipallet.Text, 0.21)
		iconObj.TextSize = 16
		iconObj.FontFace = uipallet['FontIcon' .. (categorysettings.Font or 1)]
		iconObj.ZIndex = 2
		iconObj.Parent = button
	end

	local children = Instance.new('ScrollingFrame')
	children.Name = categorysettings.Name .. 'Content'
	children.Visible = false
	children.Size = UDim2.new(1, -222, 1, -16)
	children.Position = UDim2.fromOffset(216, 14)
	children.BackgroundTransparency = 1
	children.BorderSizePixel = 0
	children.ScrollBarThickness = 3
	children.ScrollBarImageColor3 = color.Dark(uipallet.Text, 0.56)
	children.TopImage = 'rbxasset://textures/ui/Scroll/scroll-middle.png'
	children.BottomImage = 'rbxasset://textures/ui/Scroll/scroll-middle.png'
	children.Parent = mainframe

	local windowlist = Instance.new('UIListLayout')
	windowlist.SortOrder = Enum.SortOrder.LayoutOrder
	windowlist.FillDirection = Enum.FillDirection.Vertical
	windowlist.HorizontalAlignment = Enum.HorizontalAlignment.Left
	windowlist.VerticalAlignment = Enum.VerticalAlignment.Top
	windowlist.Padding = UDim.new(0, 14)
	windowlist.Parent = children

	local function updateHighlightToButton()
		local effScale = math.max((scale and scale.Scale or 1) * math.max(mainscale.Scale, 0.01), 0.01)
		local relY = (button.AbsolutePosition.Y - sidebar.AbsolutePosition.Y) / effScale
		if mainscale.Scale < 0.05 then
			relY = 80
		end
		createHighlight(UDim2.fromOffset(buttonsize.X + 49, 30), UDim2.fromOffset(20, relY))
	end

	local activeIconPos = isImageIcon and UDim2.fromOffset(8, 6) or UDim2.fromOffset(3, 0)

	function categoryapi:Select()
		local info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
		if lastSelected then
			local obj = lastSelected[1]
			local prevIcon = obj.Icon
			local prevIsImg = prevIcon:IsA('ImageLabel')
			tween:Tween(obj.Main, info, {
				Position = UDim2.fromOffset(28, 0)
			})
			tween:Tween(prevIcon, info, {
				Position = prevIsImg and UDim2.fromOffset(3, 6) or UDim2.fromOffset(-3, 0)
			})
			obj.Main.TextColor3 = color.Dark(uipallet.Text, 0.21)
			if prevIsImg then
				prevIcon.ImageColor3 = color.Dark(uipallet.Text, 0.21)
			else
				prevIcon.TextColor3 = color.Dark(uipallet.Text, 0.21)
			end
			lastSelected[2].Visible = false
		end
		lastSelected = {button, children}
		tween:Tween(title, info, {
			Position = UDim2.fromOffset(34, 0)
		})
		tween:Tween(iconObj, info, {
			Position = activeIconPos
		})
		updateHighlightToButton()
		title.TextColor3 = uipallet.Text
		if isImageIcon then
			iconObj.ImageColor3 = uipallet.Text
		else
			iconObj.TextColor3 = uipallet.Text
		end
		children.Visible = true
		if categorysettings.Name == 'Search' and refreshSearchFn then
			refreshSearchFn()
		end
	end

	if categorysettings.Name == 'Search' then
		createHighlight(UDim2.fromOffset(buttonsize.X + 49, 30), UDim2.fromOffset(20, 80))
		lastSelected = {button, children}
		title.Position = UDim2.fromOffset(34, 0)
		iconObj.Position = activeIconPos
		title.TextColor3 = uipallet.Text
		if isImageIcon then
			iconObj.ImageColor3 = uipallet.Text
		else
			iconObj.TextColor3 = uipallet.Text
		end
		children.Visible = true
		mainscale.Scale = 0
	end

	function categoryapi:CreateModule(modulesettings)
		local moduleapi = {
			Type = 'Module',
			Enabled = false,
			Options = {},
			Bind = {},
			Index = modulesettings.Index or getTableSize(mainapi.Modules),
			ExtraText = modulesettings.ExtraText,
			Name = modulesettings.Name,
			Tooltip = modulesettings.Tooltip or 'None',
			Category = categorysettings.Name,
			CategoryRealName = realKey,
			ExpandOnly = modulesettings.ExpandOnly == true
		}
		mainapi:Remove(modulesettings.Name)

		local OriginalTooltip = modulesettings.Tooltip or 'None'

		local modulebutton = Instance.new('TextButton')
		modulebutton.Name = modulesettings.Name .. 'Module'
		modulebutton.Size = UDim2.fromOffset(566, 76)
		modulebutton.BackgroundColor3 = color.Dark(uipallet.Main, 0.03)
		modulebutton.AutoButtonColor = false
		modulebutton.Text = ''
		modulebutton.ClipsDescendants = true
		modulebutton.Parent = children
		addCorner(modulebutton, UDim.new(0, 12))

		local mtitle = Instance.new('TextLabel')
		mtitle.Name = 'Title'
		mtitle.Size = UDim2.fromOffset(480, 24)
		mtitle.Position = UDim2.fromOffset(13, 11)
		mtitle.BackgroundTransparency = 1
		mtitle.Text = modulesettings.Name
		mtitle.TextColor3 = color.Dark(uipallet.Text, 0.21)
		mtitle.TextSize = 23
		mtitle.TextXAlignment = Enum.TextXAlignment.Left
		mtitle.TextYAlignment = Enum.TextYAlignment.Top
		mtitle.FontFace = uipallet.Font
		mtitle.Parent = modulebutton

		local desc = Instance.new('TextLabel')
		desc.Name = 'Tooltip'
		desc.Size = UDim2.fromOffset(480, 24)
		desc.Position = UDim2.fromOffset(13, 45 - (OriginalTooltip:find('\n') and 10 or 0))
		desc.BackgroundTransparency = 1
		desc.Text = OriginalTooltip
		desc.TextColor3 = color.Dark(uipallet.Text, 0.6)
		desc.TextSize = 17
		desc.TextXAlignment = Enum.TextXAlignment.Left
		desc.TextYAlignment = Enum.TextYAlignment.Top
		desc.FontFace = uipallet.Font
		desc.Parent = modulebutton

		local expandBtn = Instance.new('TextButton')
		expandBtn.Name = 'ExpandButton'
		expandBtn.Size = UDim2.fromOffset(34, 34)
		expandBtn.Position = UDim2.new(1, -46, 0, 21)
		expandBtn.BackgroundColor3 = color.Dark(uipallet.Main, 0.06)
		expandBtn.AutoButtonColor = false
		expandBtn.Text = '▸'
		expandBtn.TextColor3 = color.Dark(uipallet.Text, 0.3)
		expandBtn.TextSize = 20
		expandBtn.FontFace = uipallet.FontSemiBold
		expandBtn.Parent = modulebutton
		addCorner(expandBtn, UDim.new(0, 8))

		local modulechildren = Instance.new('Frame')
		modulechildren.Size = UDim2.fromOffset(570, 10)
		modulechildren.Position = UDim2.fromOffset(0, 74)
		modulechildren.BackgroundTransparency = 1
		modulechildren.BorderSizePixel = 0
		modulechildren.Visible = false
		modulechildren.Name = 'ModuleOptions'
		modulechildren.Parent = modulebutton

		local mwindowlist = Instance.new('UIListLayout')
		mwindowlist.SortOrder = Enum.SortOrder.LayoutOrder
		mwindowlist.FillDirection = Enum.FillDirection.Vertical
		mwindowlist.HorizontalAlignment = Enum.HorizontalAlignment.Left
		mwindowlist.VerticalAlignment = Enum.VerticalAlignment.Top
		mwindowlist.Parent = modulechildren

		modulesettings.Function = modulesettings.Function or function() end
		addMaid(moduleapi)

		function moduleapi:SetExpanded(state)
			local effScale = scale and scale.Scale or 1
			local newState = state ~= nil and state or not modulechildren.Visible
			modulechildren.Visible = newState
			expandBtn.Text = newState and '▾' or '▸'
			local height = newState and ((mwindowlist.AbsoluteContentSize.Y / math.max(effScale, 0.1)) + 84) or 76
			tween:Tween(modulebutton, TweenInfo.new(math.min(height * 3, 450) / 1000, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(566, height)
			})
		end

		function moduleapi:SetBind(tab)
			if not tab then return end
			if tab.Mobile then
				createMobileButton(moduleapi, Vector2.new(tab.X, tab.Y))
				return
			end

			if #self.Bind > 0 and #tab == 0 then
				self.Bind = {}
			else
				self.Bind = table.clone(tab)
			end
			if #self.Bind > 0 then
				local BindText = table.concat(self.Bind, ' + '):upper()
				desc.Text = 'Set to [' .. BindText .. '].  ' .. OriginalTooltip
			else
				desc.Text = OriginalTooltip
			end
		end

		function moduleapi:Toggle(multiple)
			if self.ExpandOnly then
				self:SetExpanded()
				return
			end
			fixThread()
			self.Enabled = not self.Enabled
			tween:Tween(mtitle, TweenInfo.new(0.1), {
				TextColor3 = self.Enabled and mainapi:RiseColor(mtitle.AbsolutePosition) or color.Dark(uipallet.Text, 0.21)
			})
			if self.Bind and self.Bind.Button then
				self.Bind.Button.BackgroundColor3 = self.Enabled and Color3.new(0, 0.7, 0) or Color3.new()
			end
			if not self.Enabled then
				for _, v in self.Connections do
					v:Disconnect()
				end
				table.clear(self.Connections)
			end
			if not multiple then
				mainapi:UpdateTextGUI()
			end
			if refreshSearchFn and searchBoxRef and children.Parent then
				if mainapi.Categories.Search and mainapi.Categories.Search.Children.Visible then
					refreshSearchFn()
				end
			end
			task.spawn(modulesettings.Function, self.Enabled)
		end

		for i, v in components do
			moduleapi['Create' .. i] = function(_, optionsettings)
				return v(optionsettings, modulechildren, moduleapi)
			end
		end

		function moduleapi:configsetup()
			return mainapi:configsetup(self)
		end
		moduleapi.ConfigSetup = moduleapi.configsetup

		mwindowlist:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
			fixThread()
			local effScale = scale and scale.Scale or 1
			modulechildren.Size = UDim2.fromOffset(570, (mwindowlist.AbsoluteContentSize.Y / math.max(effScale, 0.1)) + 10)
			if modulechildren.Visible then
				local height = (mwindowlist.AbsoluteContentSize.Y / math.max(effScale, 0.1)) + 84
				tween:Tween(modulebutton, TweenInfo.new(math.min(height * 3, 450) / 1000, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
					Size = UDim2.fromOffset(566, height)
				})
			end
		end)

		modulebutton.MouseEnter:Connect(function()
			tween:Tween(modulebutton, uipallet.Tween, {
				BackgroundColor3 = color.Dark(uipallet.Main, 0.05)
			})
		end)
		modulebutton.MouseLeave:Connect(function()
			tween:Tween(modulebutton, uipallet.Tween, {
				BackgroundColor3 = color.Dark(uipallet.Main, 0.03)
			})
		end)

		local holdStartTime = nil
		local holdTriggered = false
		local pressStartPos = nil

		local function isInHeader(pos)
			local effScale = (scale and scale.Scale or 1) * math.max(mainscale.Scale, 0.01)
			local inset = (gui and gui.IgnoreGuiInset) and guiService:GetGuiInset() or Vector2.zero
			local localY = (pos.Y - (modulebutton.AbsolutePosition.Y + inset.Y)) / math.max(effScale, 0.1)
			return localY <= 74
		end

		modulebutton.InputBegan:Connect(function(inputObj)
			if activeSliderDrag or moduleapi.ExpandOnly then return end
			if inputObj.UserInputType == Enum.UserInputType.MouseButton1 or inputObj.UserInputType == Enum.UserInputType.Touch then
				if not isInHeader(inputObj.Position) then return end
				holdStartTime = os.clock()
				holdTriggered = false
				pressStartPos = inputObj.Position
				local capturedStart = holdStartTime
				local isTouch = inputObj.UserInputType == Enum.UserInputType.Touch

				task.spawn(function()
					while holdStartTime == capturedStart do
						if activeSliderDrag then
							holdStartTime = nil
							break
						end
						if (os.clock() - capturedStart) >= 1.1 then
							holdTriggered = true
							holdStartTime = nil
							if isTouch or mainapi.OnlyMobile then
								local pos = pressStartPos or inputService:GetMouseLocation()
								createMobileButton(moduleapi, Vector2.new(pos.X, pos.Y))
								mainapi:CreateNotification('Mobile Button', moduleapi.Name .. ' pinned', 2)
							else
								if #moduleapi.Bind > 0 then
									moduleapi:SetBind({})
								else
									desc.Text = 'Set keybind...'
									mainapi.Binding = moduleapi
								end
							end
							break
						end
						task.wait(0.05)
					end
				end)
			end
		end)

		modulebutton.InputChanged:Connect(function(inputObj)
			if holdStartTime and pressStartPos and (inputObj.Position - pressStartPos).Magnitude > 12 then
				holdStartTime = nil
			end
		end)

		modulebutton.InputEnded:Connect(function(inputObj)
			if inputObj.UserInputType == Enum.UserInputType.MouseButton1 or inputObj.UserInputType == Enum.UserInputType.Touch then
				holdStartTime = nil
			end
		end)

		modulebutton.MouseButton1Click:Connect(function()
			if activeSliderDrag then return end
			if holdTriggered then
				holdTriggered = false
				return
			end
			if not mainapi.Binding then
				moduleapi:Toggle()
			end
		end)

		modulebutton.MouseButton2Click:Connect(function()
			moduleapi:SetExpanded()
		end)

		expandBtn.MouseButton1Click:Connect(function()
			moduleapi:SetExpanded()
		end)

		moduleapi.Object = modulebutton
		moduleapi.CategoryApi = categoryapi
		mainapi.Modules[modulesettings.Name] = moduleapi

		local sorting = {}
		for _, v in mainapi.Modules do
			sorting[v.Category] = sorting[v.Category] or {}
			table.insert(sorting[v.Category], v.Name)
		end

		for _, sortTab in sorting do
			table.sort(sortTab)
			for i, v in sortTab do
				mainapi.Modules[v].Index = i
				mainapi.Modules[v].Object.LayoutOrder = i
			end
		end

		if refreshSearchFn then
			refreshSearchFn()
		end

		return moduleapi
	end

	function categoryapi:configsetup()
		return mainapi:configsetup(self)
	end
	categoryapi.ConfigSetup = categoryapi.configsetup

	button.MouseButton1Click:Connect(function()
		categoryapi:Select()
	end)

	windowlist:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
		fixThread()
		local effScale = scale and scale.Scale or 1
		children.CanvasSize = UDim2.fromOffset(0, (windowlist.AbsoluteContentSize.Y / math.max(effScale, 0.1)) + 18)
	end)

	self.Categories[realKey] = categoryapi
	categoryapi.Object = button
	categoryapi.Children = children
	categoryapi.Sort = windowlist

	return categoryapi
end

function mainapi:CreateCategoryTheme(categorysettings)
	local colorsort
	local categoryapi = self:CreateCategory(categorysettings)
	categoryapi.Type = 'CategoryTheme'
	categoryapi.Theme = 'Satin'
	local scrollframe = categoryapi.Children
	local sortlabel = Instance.new('TextLabel')
	sortlabel.Size = UDim2.fromOffset(404, 15)
	sortlabel.Position = UDim2.new(1, -404, 0, 23)
	sortlabel.BackgroundTransparency = 1
	sortlabel.Text = 'You can click on a color to filter it. Click again to reset.'
	sortlabel.TextSize = 18
	sortlabel.TextColor3 = color.Dark(uipallet.Text, 0.56)
	sortlabel.TextXAlignment = Enum.TextXAlignment.Left
	sortlabel.FontFace = uipallet.Font
	sortlabel.Parent = scrollframe
	local sortholder = Instance.new('Frame')
	sortholder.Size = UDim2.fromOffset(570, 80)
	sortholder.Position = UDim2.fromOffset(0, 75)
	sortholder.BackgroundTransparency = 1
	sortholder.Parent = scrollframe
	local holder = Instance.new('Frame')
	holder.Size = UDim2.new(1, 0, 1, -194)
	holder.Position = UDim2.fromOffset(0, 194)
	holder.BackgroundTransparency = 1
	holder.Parent = scrollframe
	local windowlist = Instance.new('UIGridLayout')
	windowlist.SortOrder = Enum.SortOrder.LayoutOrder
	windowlist.FillDirection = Enum.FillDirection.Horizontal
	windowlist.FillDirectionMaxCells = 3
	windowlist.CellPadding = UDim2.fromOffset(14, 14)
	windowlist.CellSize = UDim2.fromOffset(180, 100)
	windowlist.Parent = holder
	local sortlist = windowlist:Clone()
	sortlist.FillDirectionMaxCells = 5
	sortlist.CellPadding = UDim2.fromOffset(16, 16)
	sortlist.CellSize = UDim2.fromOffset(101, 32)
	sortlist.Parent = sortholder
	windowlist:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
		fixThread()
		local effScale = scale and scale.Scale or 1
		scrollframe.CanvasSize = UDim2.fromOffset(0, (windowlist.AbsoluteContentSize.Y / math.max(effScale, 0.1)) + 210)
	end)
	categoryapi.Sort:Destroy()
	categoryapi.ThemeHolder = holder

	function categoryapi:SetTheme(val)
		if uipallet.SelectedTheme then
			uipallet.SelectedTheme.TextColor3 = uipallet.Text
		end
		val = uipallet.Themes[val] and val or 'Satin'
		self.Theme = val
		mainapi.Theme = val
		local obj
		for i, v in uipallet.ThemeObjects do
			if v == uipallet.Themes[val][1] then
				obj = i.Parent.Parent:FindFirstChildOfClass('TextLabel')
			end
		end
		local theme = uipallet.Themes[val][1]
		uipallet.SelectedTheme = obj
		uipallet.MainColor = theme[1]
		uipallet.SecondaryColor = theme[2]
		uipallet.ThirdColor = theme[3]
		mainapi:UpdateGUI(mainapi.GUIColor.Hue, mainapi.GUIColor.Sat, mainapi.GUIColor.Value, true)
	end

	local sortedthemes = {}
	for i in uipallet.Themes do
		table.insert(sortedthemes, i)
	end
	table.sort(sortedthemes)

	for i, v in themecolors do
		local button = Instance.new('TextButton')
		button.Name = tostring(i)
		button.BackgroundColor3 = v
		button.Text = ''
		button.AutoButtonColor = false
		button.Parent = sortholder
		addCorner(button, UDim.new(0, 8))

		button.MouseButton1Click:Connect(function()
			colorsort = (colorsort ~= i and i or nil)
			for ind, bv in themecolors do
				tween:Tween(sortholder[tostring(ind)], TweenInfo.new(0.4), {
					BackgroundColor3 = color.Dark(bv, colorsort ~= ind and colorsort and 0.25 or 0)
				})
			end
			for obj in uipallet.ThemeObjects do
				obj = obj.Parent.Parent
				if colorsort then
					local theme = uipallet.Themes[obj.Name] or {}
					obj.Visible = theme[2] == colorsort or theme[3] == colorsort or theme[4] == colorsort
				else
					obj.Visible = true
				end
			end
		end)
	end

	for _, title in sortedthemes do
		local v = uipallet.Themes[title][1]
		local button = Instance.new('TextButton')
		button.Name = title
		button.BackgroundColor3 = color.Dark(uipallet.Main, 0.03)
		button.Text = ''
		button.AutoButtonColor = false
		button.Parent = holder
		addCorner(button, UDim.new(0, 16))
		local themeshowcase = Instance.new('Frame')
		themeshowcase.Size = UDim2.fromOffset(180, 90)
		themeshowcase.BackgroundColor3 = Color3.new(1, 1, 1)
		themeshowcase.Parent = button
		addCorner(themeshowcase, UDim.new(0, 16))
		local gradient = Instance.new('UIGradient')
		gradient.Parent = themeshowcase
		uipallet.ThemeObjects[gradient] = v
		local line = Instance.new('Frame')
		line.Name = 'Line'
		line.Size = UDim2.new(1, 0, 0, 30)
		line.Position = UDim2.new(0, 0, 1, -30)
		line.BackgroundColor3 = button.BackgroundColor3
		line.BorderSizePixel = 0
		line.Parent = themeshowcase
		local namelabel = Instance.new('TextLabel')
		namelabel.Size = UDim2.fromOffset(179, 24)
		namelabel.Position = UDim2.fromOffset(0, 65)
		namelabel.BackgroundTransparency = 1
		namelabel.Text = title
		namelabel.TextColor3 = uipallet.Text
		namelabel.TextSize = 18
		namelabel.FontFace = uipallet.Font
		namelabel.ZIndex = 2
		namelabel.Parent = button
		if title == 'Satin' then
			uipallet.SelectedTheme = namelabel
		end

		button.MouseButton1Click:Connect(function()
			categoryapi:SetTheme(title)
		end)
	end

	return categoryapi
end

function mainapi:CreateOverlay(categorysettings)
	local customchildren
	local categoryapi
	categoryapi = {
		Type = 'Overlay',
		Expanded = false,
		Button = self.Categories.Settings:CreateModule({
			Name = categorysettings.Name,
			Function = function(callback)
				customchildren.Visible = callback
				if not callback then
					for _, v in categoryapi.Connections do
						v:Disconnect()
					end
					table.clear(categoryapi.Connections)
				end
				if categorysettings.Function then
					task.spawn(categorysettings.Function, callback)
				end
			end,
			Tooltip = categorysettings.Tooltip or 'None',
			ExtraText = categorysettings.ExtraText
		}),
		Options = {}
	}

	customchildren = Instance.new(categorysettings.NoDrag and 'Frame' or 'TextButton')
	customchildren.Name = categorysettings.Name .. 'Overlay'
	customchildren.Size = categorysettings.NoDrag and UDim2.fromScale(1, 1) or UDim2.fromOffset(220, 200)
	customchildren.Position = UDim2.new()
	customchildren.BackgroundTransparency = 1
	customchildren.Parent = scaledgui
	if not categorysettings.NoDrag then
		makeDraggable(customchildren, clickgui, nil, nil, true)
		customchildren.Text = ''
	end
	categoryapi.Button.Children = customchildren
	categoryapi.Button.Button = categoryapi.Button
	addMaid(categoryapi)

	function categoryapi:Update()
		customchildren.Visible = self.Button.Enabled
	end

	self:Clean(clickgui:GetPropertyChangedSignal('Visible'):Connect(function()
		categoryapi:Update()
	end))

	categoryapi:Update()
	categoryapi.Children = customchildren
	self.Categories[categorysettings.Name] = categoryapi

	return categoryapi.Button
end

local notifs = {}
local activeNotifKey = nil
local lastNotifKey = nil
local lastNotifTime = 0
local MAX_NOTIF_QUEUE = 2

function mainapi:CreateNotification(title, text, duration, iconName, continued)
	if self.Notifications and self.Notifications.Enabled == false then return end
	if not notifications or not notifications.Parent then return end

	local key = tostring(title) .. '|' .. tostring(text)
	if not continued then
		local now = os.clock()
		if key == activeNotifKey or (key == lastNotifKey and (now - lastNotifTime) < 1.0) then
			return
		end
		for _, item in notifs do
			if (tostring(item[1]) .. '|' .. tostring(item[2])) == key then
				return
			end
		end
		lastNotifKey = key
		lastNotifTime = now

		if #notifs > 0 then
			if #notifs >= MAX_NOTIF_QUEUE + 1 then
				table.remove(notifs, 2)
			end
			table.insert(notifs, {title, text, duration, iconName})
			return
		end
		table.insert(notifs, {title, text, duration, iconName})
	end

	activeNotifKey = key

	local notification = Instance.new('Frame')
	notification.Name = 'Notification'
	notification.Size = UDim2.fromOffset(280, 60)
	notification.Position = UDim2.fromOffset(150, guiService:GetGuiInset().Y + 84)
	notification.AnchorPoint = Vector2.new(0.5, 0.5)
	notification.BackgroundTransparency = 1
	notification.BackgroundColor3 = color.Dark(uipallet.Main, 0.4)
	notification.Parent = notifications
	addCorner(notification)

	local nscale = Instance.new('UIScale')
	nscale.Scale = 1.1
	nscale.Parent = notification

	local nicon = Instance.new('Frame')
	nicon.Size = UDim2.fromOffset(40, 40)
	nicon.Position = UDim2.fromOffset(10, 10)
	nicon.BackgroundColor3 = Color3.new(1, 1, 1)
	nicon.BackgroundTransparency = 1
	nicon.Parent = notification
	addCorner(nicon, UDim.new(0, 11))

	local niconImg = Instance.new('ImageLabel')
	niconImg.Name = 'LucideIcon'
	niconImg.Size = UDim2.fromOffset(24, 24)
	niconImg.Position = UDim2.fromScale(0.5, 0.5)
	niconImg.AnchorPoint = Vector2.new(0.5, 0.5)
	niconImg.BackgroundTransparency = 1
	niconImg.ImageColor3 = Color3.fromRGB(23, 26, 33)
	niconImg.ImageTransparency = 1
	niconImg.ScaleType = Enum.ScaleType.Fit
	niconImg.Parent = nicon
	applyLucideToImage(niconImg, iconName or 'bell-ring')

	local titlelabel = Instance.new('TextLabel')
	titlelabel.Name = 'Title'
	titlelabel.Size = UDim2.fromOffset(206, 26)
	titlelabel.Position = UDim2.fromOffset(61, 6)
	titlelabel.BackgroundTransparency = 1
	titlelabel.Text = title
	titlelabel.TextXAlignment = Enum.TextXAlignment.Left
	titlelabel.TextYAlignment = Enum.TextYAlignment.Center
	titlelabel.TextColor3 = uipallet.MainColor
	titlelabel.TextTransparency = 1
	titlelabel.TextSize = 18
	titlelabel.TextTruncate = Enum.TextTruncate.AtEnd
	titlelabel.RichText = true
	titlelabel.FontFace = uipallet.FontSemiBold
	titlelabel.Parent = notification

	local textlabel = Instance.new('TextLabel')
	textlabel.Size = UDim2.fromOffset(206, 26)
	textlabel.Position = UDim2.fromOffset(61, 27)
	textlabel.BackgroundTransparency = 1
	textlabel.Text = text
	textlabel.TextColor3 = uipallet.Text
	textlabel.TextTransparency = 1
	textlabel.TextSize = 16
	textlabel.TextTruncate = Enum.TextTruncate.AtEnd
	textlabel.TextXAlignment = Enum.TextXAlignment.Left
	textlabel.TextYAlignment = Enum.TextYAlignment.Center
	textlabel.FontFace = uipallet.FontLight
	textlabel.Parent = notification

	local info = TweenInfo.new(0.35, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	tween:Tween(nscale, info, {Scale = 1}, nil, true)
	tween:Tween(notification, info, {BackgroundTransparency = 0.5}, nil, true)
	tween:Tween(nicon, info, {BackgroundTransparency = 0}, nil, true)
	tween:Tween(niconImg, info, {ImageTransparency = 0}, nil, true)
	tween:Tween(titlelabel, info, {TextTransparency = 0}, nil, true)
	tween:Tween(textlabel, info, {TextTransparency = 0}, nil, true)

	task.delay(duration or 2, function()
		if notification.Parent then
			tween:Tween(nscale, info, {Scale = 1.1}, nil, true)
			tween:Tween(notification, info, {BackgroundTransparency = 1}, nil, true)
			tween:Tween(nicon, info, {BackgroundTransparency = 1}, nil, true)
			tween:Tween(niconImg, info, {ImageTransparency = 1}, nil, true)
			tween:Tween(titlelabel, info, {TextTransparency = 1}, nil, true)
			tween:Tween(textlabel, info, {TextTransparency = 1}, nil, true)
			task.delay(0.4, function()
				if notification then notification:Destroy() end
			end)
		end
		task.delay(0.2, function()
			activeNotifKey = nil
			table.remove(notifs, 1)
			if notifs[1] and mainapi.Loaded ~= nil then
				mainapi:CreateNotification(notifs[1][1], notifs[1][2], notifs[1][3], notifs[1][4], true)
			end
		end)
	end)
end

local function sanitizeConfigName(name)
	local cleaned = tostring(name or ''):gsub('^%s+', ''):gsub('%s+$', ''):gsub('[/\\:*?"<>|]', '')
	return cleaned
end

local CONFIG_INDEX_PATH = PROFILES_FOLDER .. '/configs_' .. tostring(mainapi.Place) .. '.json'
local AUTOLOAD_PATH = PROFILES_FOLDER .. '/autoload_' .. tostring(mainapi.Place) .. '.txt'
local configSetupInstance = nil
local autoLoadScheduled = false

local function getSavedConfigList()
	local names = {'default'}
	local seen = {default = true}

	local indexList = isfile(CONFIG_INDEX_PATH) and loadJson(CONFIG_INDEX_PATH)
	if type(indexList) == 'table' then
		for _, v in indexList do
			if type(v) == 'string' and v ~= '' and not seen[v] then
				seen[v] = true
				table.insert(names, v)
			end
		end
	end

	if listfiles and isfolder and isfolder(PLACE_CONFIG_FOLDER) then
		local ok, files = pcall(listfiles, PLACE_CONFIG_FOLDER)
		if ok and type(files) == 'table' then
			for _, f in files do
				local fname = tostring(f):match('([^/\\]+)%.json$')
				if fname and fname ~= '' and not seen[fname] then
					seen[fname] = true
					table.insert(names, fname)
				end
			end
		end
	end

	return names
end

local function writeConfigIndex(list)
	safeWriteFile(CONFIG_INDEX_PATH, httpService:JSONEncode(list))
end

local function getAutoLoadConfigName()
	if isfile(AUTOLOAD_PATH) then
		local name = sanitizeConfigName(safeReadFile(AUTOLOAD_PATH) or '')
		if name ~= '' then
			return name
		end
	end
	return ''
end

function mainapi:SaveConfig(configName)
	local clean = sanitizeConfigName(configName)
	if clean == '' then
		clean = 'default'
	end
	local data = {
		Modules = {},
		Theme = self.Categories.Themes and self.Categories.Themes.Theme or nil
	}
	for modName, mod in self.Modules do
		if modName == 'Settings' or modName == 'RiseInterface' or modName == 'Target Info' or mod.ExpandOnly then
			continue
		end
		data.Modules[modName] = {
			Enabled = mod.Enabled,
			Bind = (mod.Bind and mod.Bind.Button) and {Mobile = true, X = mod.Bind.Button.Position.X.Offset, Y = mod.Bind.Button.Position.Y.Offset} or mod.Bind,
			Options = self:SaveOptions(mod, true)
		}
	end

	safeWriteFile(PLACE_CONFIG_FOLDER .. '/' .. clean .. '.json', httpService:JSONEncode(data))
	local list = getSavedConfigList()
	if not table.find(list, clean) then
		table.insert(list, clean)
	end
	writeConfigIndex(list)
	return clean, list
end

function mainapi:LoadConfig(configName)
	local clean = sanitizeConfigName(configName)
	if clean == '' then
		clean = 'default'
	end
	local path = PLACE_CONFIG_FOLDER .. '/' .. clean .. '.json'
	if not isfile(path) then
		return false
	end
	local data = loadJson(path)
	if not data then
		return false
	end

	if data.Theme and self.Categories.Themes then
		self.Categories.Themes:SetTheme(data.Theme)
	end

	for modName, saved in data.Modules or {} do
		local mod = self.Modules[modName]
		if not mod then continue end
		if mod.Options and saved.Options then
			self:LoadOptions(mod, saved.Options)
		end
		if saved.Enabled ~= nil and saved.Enabled ~= mod.Enabled then
			mod:Toggle(true)
		end
		if saved.Bind then
			mod:SetBind(saved.Bind)
		end
	end

	self:UpdateTextGUI(true)
	if refreshSearchFn then
		refreshSearchFn()
	end
	return true
end

function mainapi:RemoveConfig(configName)
	local clean = sanitizeConfigName(configName)
	if clean == '' or clean == 'default' then
		return false, 'Cannot remove default config'
	end
	local path = PLACE_CONFIG_FOLDER .. '/' .. clean .. '.json'
	if isfile(path) and delfile then
		pcall(delfile, path)
	end
	local list = getSavedConfigList()
	local idx = table.find(list, clean)
	if idx then
		table.remove(list, idx)
	end
	writeConfigIndex(list)
	if getAutoLoadConfigName() == clean then
		if delfile and isfile(AUTOLOAD_PATH) then
			pcall(delfile, AUTOLOAD_PATH)
		else
			safeWriteFile(AUTOLOAD_PATH, '')
		end
	end
	return true, list
end

function mainapi.configsetup(arg1, arg2)
	local target = (arg1 == mainapi) and arg2 or arg1
	if configSetupInstance then
		return configSetupInstance
	end

	local configModule
	if type(target) == 'table' and target.Type == 'Module' then
		configModule = target
	else
		local targetCategory = (type(target) == 'table' and target.CreateModule) and target or mainapi.Categories.Settings
		configModule = targetCategory:CreateModule({
			Name = 'Config',
			Tooltip = 'Save, load, autoload and remove configurations.',
			ExpandOnly = true,
			ExtraText = function()
				local auto = getAutoLoadConfigName()
				return auto ~= '' and ('Auto: ' .. auto) or nil
			end
		})
	end

	local initialList = getSavedConfigList()
	local autoName = getAutoLoadConfigName()
	local defaultSelect = (autoName ~= '' and table.find(initialList, autoName)) and autoName or 'default'

	local nameInput = configModule:CreateTextBox({
		Name = 'Config Name',
		Default = '',
		Placeholder = 'Enter config name...',
		NoSave = true
	})

	local configDropdown = configModule:CreateDropdown({
		Name = 'Config',
		List = initialList,
		Default = defaultSelect,
		NoSave = true
	})

	configModule:CreateButton({
		Name = 'Save',
		Function = function()
			local typed = sanitizeConfigName(nameInput.Value)
			local targetName = typed ~= '' and typed or configDropdown.Value
			local savedName, updatedList = mainapi:SaveConfig(targetName)
			configDropdown:Change(updatedList)
			configDropdown:SetValue(savedName)
			nameInput:SetValue('')
			mainapi:CreateNotification('Config', 'Saved: ' .. savedName, 2)
		end
	})

	configModule:CreateButton({
		Name = 'Load',
		Function = function()
			local targetName = configDropdown.Value
			local ok = mainapi:LoadConfig(targetName)
			if ok then
				mainapi:CreateNotification('Config', 'Loaded: ' .. targetName, 2)
			else
				mainapi:CreateNotification('Config', 'Config not found: ' .. targetName, 2)
			end
		end
	})

	configModule:CreateButton({
		Name = 'AutoLoad',
		Function = function()
			local selected = configDropdown.Value
			local currentAuto = getAutoLoadConfigName()
			if currentAuto == selected then
				if delfile and isfile(AUTOLOAD_PATH) then
					pcall(delfile, AUTOLOAD_PATH)
				else
					safeWriteFile(AUTOLOAD_PATH, '')
				end
				mainapi:CreateNotification('Config', 'AutoLoad disabled', 2)
			else
				if not isfile(PLACE_CONFIG_FOLDER .. '/' .. selected .. '.json') then
					mainapi:SaveConfig(selected)
				end
				safeWriteFile(AUTOLOAD_PATH, selected)
				mainapi:CreateNotification('Config', 'AutoLoad set to: ' .. selected, 2)
			end
		end
	})

	configModule:CreateButton({
		Name = 'Remove',
		Function = function()
			local targetName = configDropdown.Value
			local ok, result = mainapi:RemoveConfig(targetName)
			if ok then
				configDropdown:Change(result)
				configDropdown:SetValue('default')
				mainapi:CreateNotification('Config', 'Removed: ' .. targetName, 2)
			else
				mainapi:CreateNotification('Config', tostring(result), 2)
			end
		end
	})

	configSetupInstance = {
		Module = configModule,
		Input = nameInput,
		Dropdown = configDropdown
	}

	if not autoLoadScheduled then
		autoLoadScheduled = true
		task.delay(0.6, function()
			if mainapi.Loaded == nil then return end
			local autoCfg = getAutoLoadConfigName()
			if autoCfg ~= '' and isfile(PLACE_CONFIG_FOLDER .. '/' .. autoCfg .. '.json') then
				if mainapi:LoadConfig(autoCfg) then
					configDropdown:SetValue(autoCfg)
					mainapi:CreateNotification('Config', 'AutoLoaded: ' .. autoCfg, 2.5)
				end
			end
		end)
	end

	return configSetupInstance
end

mainapi.ConfigSetup = mainapi.configsetup

function mainapi:Load(skipgui, profile)
	local guidata = {}
	local savecheck = true

	if isfile(PROFILES_FOLDER .. '/' .. game.GameId .. '.gui.txt') then
		guidata = loadJson(PROFILES_FOLDER .. '/' .. game.GameId .. '.gui.txt')
		if not guidata then
			guidata = {Categories = {}}
			self:CreateNotification('Rise', 'Failed to load GUI settings.', 6)
			savecheck = false
		end

		if not skipgui and guidata.Categories then
			self.Keybind = guidata.Keybind or self.Keybind
			for i, v in guidata.Categories do
				local object = self.Categories[i]
				if not object or object.Type ~= 'Overlay' and object.Type ~= 'CategoryTheme' then continue end
				if v.Theme and object.SetTheme then
					object:SetTheme(v.Theme)
				end
				if v.Position and object.Children then
					object.Children.Position = UDim2.fromOffset(v.Position.X, v.Position.Y)
				end
			end
		end
	end

	self.Profile = profile or guidata.Profile or 'default'
	self.Profiles = guidata.Profiles or {{Name = 'default', Bind = {}}}

	if isfile(PROFILES_FOLDER .. '/' .. self.Profile .. self.Place .. '.txt') then
		local savedata = loadJson(PROFILES_FOLDER .. '/' .. self.Profile .. self.Place .. '.txt')
		if savedata then
			for i, v in savedata.Modules or {} do
				local object = self.Modules[i]
				if not object then continue end
				if object.Options and v.Options then
					self:LoadOptions(object, v.Options)
				end
				if v.Enabled ~= object.Enabled then
					object:Toggle(true)
				end
				if v.Bind then
					object:SetBind(v.Bind)
				end
			end
			self:UpdateTextGUI(true)
		else
			savecheck = false
		end
	else
		self:Save()
	end

	self.Loaded = savecheck
end

function mainapi:LoadOptions(object, savedoptions)
	for i, v in savedoptions do
		local option = object.Options[i]
		if not option then continue end
		if option.Load then
			option:Load(v)
		end
	end
end

function mainapi:Remove(obj)
	if obj == 'Search' or obj == 'Themes' or obj == 'Settings' or obj == 'RiseInterface' or obj == 'Target Info' or obj == 'Config' then
		return
	end
	local tab = (self.Modules[obj] and self.Modules or self.Legit.Modules[obj] and self.Legit.Modules)
	if tab and tab[obj] then
		local newobj = tab[obj]
		fixThread()
		for _, v in {'Object', 'Children', 'Toggle', 'Button'} do
			local childobj = typeof(newobj[v]) == 'table' and newobj[v].Object or newobj[v]
			if typeof(childobj) == 'Instance' then
				childobj:ClearAllChildren()
				childobj:Destroy()
			end
		end
		loopClean(newobj)
		tab[obj] = nil
		if refreshSearchFn then
			refreshSearchFn()
		end
	end
end

function mainapi:Save(newprofile)
	if not self.Loaded then return end
	local guidata = {
		Categories = {},
		Profile = newprofile or self.Profile,
		Profiles = self.Profiles,
		Keybind = self.Keybind
	}
	local savedata = {
		Modules = {},
		Categories = {},
		Legit = {}
	}

	for i, v in self.Categories do
		if v.Type ~= 'Overlay' and v.Type ~= 'CategoryTheme' then continue end
		guidata.Categories[i] = {
			Position = v.Children and {X = v.Children.Position.X.Offset, Y = v.Children.Position.Y.Offset} or nil,
			Theme = v.Theme
		}
	end

	for i, v in self.Modules do
		savedata.Modules[i] = {
			Enabled = v.Enabled,
			Bind = (v.Bind and v.Bind.Button) and {Mobile = true, X = v.Bind.Button.Position.X.Offset, Y = v.Bind.Button.Position.Y.Offset} or v.Bind,
			Options = mainapi:SaveOptions(v, true)
		}
	end

	safeWriteFile(PROFILES_FOLDER .. '/' .. game.GameId .. '.gui.txt', httpService:JSONEncode(guidata))
	safeWriteFile(PROFILES_FOLDER .. '/' .. self.Profile .. self.Place .. '.txt', httpService:JSONEncode(savedata))
end

function mainapi:SaveOptions(object, savedoptions)
	if not savedoptions then return end
	savedoptions = {}
	for _, v in object.Options do
		if not v.Save then continue end
		v:Save(savedoptions)
	end
	return savedoptions
end

local stopTargetTracker

function mainapi:Uninject()
	mainapi:Save()
	mainapi.Loaded = nil
	if stopTargetTracker then
		stopTargetTracker()
	end
	for _, v in self.Modules do
		if v.Enabled then
			v:Toggle()
		end
		v.Button = nil
		v.Options = {}
	end
	for _, v in self.Categories do
		if v.Type == 'Overlay' and v.Button.Enabled then
			v.Button:Toggle()
		end
	end
	for _, v in mainapi.Connections do
		pcall(function()
			v:Disconnect()
		end)
	end
	fixThread()
	if mainapi.gui then
		mainapi.gui:ClearAllChildren()
		mainapi.gui:Destroy()
	end
	table.clear(mainapi.Libraries)
	loopClean(mainapi)
end

gui = Instance.new('ScreenGui')
gui.Name = randomString()
gui.DisplayOrder = 9999999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
gui.IgnoreGuiInset = true
gui.OnTopOfCoreBlur = true
local parented = false
if mainapi.ThreadFix then
	parented = pcall(function()
		gui.Parent = (gethui and gethui()) or cloneref(game:GetService('CoreGui'))
	end)
end
if not parented then
	gui.Parent = cloneref(game:GetService('Players')).LocalPlayer:WaitForChild('PlayerGui')
	gui.ResetOnSpawn = false
end
mainapi.gui = gui

scaledgui = Instance.new('Frame')
scaledgui.Name = 'ScaledGui'
scaledgui.Size = UDim2.fromScale(1, 1)
scaledgui.BackgroundTransparency = 1
scaledgui.Parent = gui

clickgui = Instance.new('Frame')
clickgui.Name = 'ClickGui'
clickgui.Size = UDim2.fromScale(1, 1)
clickgui.BackgroundTransparency = 1
clickgui.Visible = false
clickgui.Parent = scaledgui

local modal = Instance.new('TextButton')
modal.BackgroundTransparency = 1
modal.Modal = true
modal.Text = ''
modal.Parent = clickgui

local cursor = Instance.new('ImageLabel')
cursor.Size = UDim2.fromOffset(64, 64)
cursor.BackgroundTransparency = 1
cursor.Visible = false
cursor.Image = 'rbxasset://textures/Cursors/KeyboardMouse/ArrowFarCursor.png'
cursor.Parent = gui

notifications = Instance.new('Folder')
notifications.Name = 'Notifications'
notifications.Parent = scaledgui

scale = Instance.new('UIScale')
scale.Scale = 1
scale.Parent = scaledgui
mainapi.guiscale = scale
scaledgui.Size = UDim2.fromScale(1 / scale.Scale, 1 / scale.Scale)

mainframe = Instance.new('Frame')
mainframe.Size = UDim2.fromOffset(800, 600)
mainframe.Position = UDim2.fromScale(0.5, 0.5)
mainframe.AnchorPoint = Vector2.new(0.5, 0.5)
mainframe.BackgroundColor3 = uipallet.Main
mainframe.Parent = clickgui

local selected = Instance.new('TextButton')
selected.Text = ''
selected.BackgroundTransparency = 1
selected.Modal = true
selected.Parent = mainframe

mainscale = Instance.new('UIScale')
mainscale.Parent = mainframe
addCorner(mainframe)
makeDraggable(mainframe, clickgui, nil, nil, true)

sidebar = Instance.new('Frame')
sidebar.Size = UDim2.new(0, 200, 1, 0)
sidebar.BackgroundColor3 = color.Dark(uipallet.Main, 0.03)
sidebar.ClipsDescendants = true
sidebar.Parent = mainframe
addCorner(sidebar)

local scorner = Instance.new('Frame')
scorner.BorderSizePixel = 0
scorner.BackgroundColor3 = color.Dark(uipallet.Main, 0.03)
scorner.Position = UDim2.new(1, -20, 0, 0)
scorner.Size = UDim2.new(0, 20, 1, 0)
scorner.Parent = sidebar

swatermark = Instance.new('TextLabel')
swatermark.Size = UDim2.fromOffset(70, 40)
swatermark.Position = UDim2.fromOffset(28, 22)
swatermark.BackgroundTransparency = 1
swatermark.Text = mainapi.ScriptName
swatermark.TextColor3 = uipallet.Text
swatermark.TextSize = 38
swatermark.TextXAlignment = Enum.TextXAlignment.Left
swatermark.TextYAlignment = Enum.TextYAlignment.Top
swatermark.FontFace = uipallet.Font
swatermark.Parent = sidebar

swatermarkversion = Instance.new('TextLabel')
swatermarkversion.Size = UDim2.fromOffset(100, 40)
swatermarkversion.Position = UDim2.fromOffset(85, 22)
swatermarkversion.BackgroundTransparency = 1
swatermarkversion.Text = mainapi.Version
swatermarkversion.TextColor3 = uipallet.MainColor
swatermarkversion.TextSize = 14
swatermarkversion.TextXAlignment = Enum.TextXAlignment.Left
swatermarkversion.TextYAlignment = Enum.TextYAlignment.Top
swatermarkversion.FontFace = uipallet.Font
swatermarkversion.Parent = sidebar

categoryholder = Instance.new('ScrollingFrame')
categoryholder.Size = UDim2.new(1, -22, 1, -80)
categoryholder.Position = UDim2.fromOffset(22, 80)
categoryholder.ZIndex = 2
categoryholder.BackgroundTransparency = 1
categoryholder.BorderSizePixel = 0
categoryholder.ScrollBarThickness = 0
categoryholder.CanvasSize = UDim2.new()
categoryholder.AutomaticCanvasSize = Enum.AutomaticSize.Y
categoryholder.Parent = sidebar

local sort = Instance.new('UIListLayout')
sort.SortOrder = Enum.SortOrder.LayoutOrder
sort.FillDirection = Enum.FillDirection.Vertical
sort.HorizontalAlignment = Enum.HorizontalAlignment.Left
sort.VerticalAlignment = Enum.VerticalAlignment.Top
sort.Padding = UDim.new(0, 9)
sort.Parent = categoryholder

categoryholder:GetPropertyChangedSignal('CanvasPosition'):Connect(function()
	if categoryhighlight and lastSelected and lastSelected[1] and mainscale.Scale > 0.05 then
		local effScale = math.max(scale.Scale * mainscale.Scale, 0.01)
		local relY = (lastSelected[1].AbsolutePosition.Y - sidebar.AbsolutePosition.Y) / effScale
		categoryhighlight.Position = UDim2.fromOffset(20, relY)
	end
end)

local function clampMainframeInViewport()
	if mainframe and mainframe.Position.X.Scale == 0 and mainframe.Position.Y.Scale == 0 then
		local s = scale and scale.Scale or 1
		local cx, cy = clampPositionToContainer(mainframe, mainframe.Position.X.Offset, mainframe.Position.Y.Offset, s)
		mainframe.Position = UDim2.fromOffset(cx, cy)
	end
end

mainapi:Clean(gui:GetPropertyChangedSignal('AbsoluteSize'):Connect(function()
	if mainapi.Scale.Enabled then
		scale.Scale = math.max(gui.AbsoluteSize.X / 1920, 0.6)
	end
	clampMainframeInViewport()
	if mainapi.MobileToggleButton and mainapi.MobileToggleButton.Parent then
		local btn = mainapi.MobileToggleButton
		local cx, cy = clampPositionToContainer(btn, btn.Position.X.Offset, btn.Position.Y.Offset, 1)
		btn.Position = UDim2.fromOffset(cx, cy)
	end
end))

mainapi:Clean(scale:GetPropertyChangedSignal('Scale'):Connect(function()
	scaledgui.Size = UDim2.fromScale(1 / scale.Scale, 1 / scale.Scale)
	clampMainframeInViewport()
	if clickgui.Visible then
		for _, v in scaledgui:GetDescendants() do
			if v:IsA('GuiObject') and v.Visible then
				v.Visible = false
				v.Visible = true
			end
		end
	end
end))

mainapi:Clean(clickgui:GetPropertyChangedSignal('Visible'):Connect(function()
	mainapi:UpdateGUI(mainapi.GUIColor.Hue, mainapi.GUIColor.Sat, mainapi.GUIColor.Value, true)
	if clickgui.Visible and inputService.MouseEnabled and not mainapi.OnlyMobile then
		task.spawn(function()
			repeat
				local visibleCheck = clickgui.Visible
				for _, v in mainapi.Windows do
					visibleCheck = visibleCheck or v.Visible
				end
				if not visibleCheck then break end

				cursor.Visible = not inputService.MouseIconEnabled
				if cursor.Visible then
					local mouseLocation = inputService:GetMouseLocation()
					cursor.Position = UDim2.fromOffset(mouseLocation.X - 31, mouseLocation.Y - 32)
				end
				task.wait()
			until mainapi.Loaded == nil or not clickgui.Visible
			cursor.Visible = false
		end)
	end
end))

local searchCategory = mainapi:CreateCategory({
	Name = 'Search',
	RiseIcon = 'U',
	Font = 3,
	_MandatoryOrder = -1000
})

do
	local searchScroll = searchCategory.Children
	local searchBar = Instance.new('TextButton')
	searchBar.Name = 'SearchBar'
	searchBar.Size = UDim2.fromOffset(566, 46)
	searchBar.BackgroundColor3 = color.Dark(uipallet.Main, 0.03)
	searchBar.AutoButtonColor = false
	searchBar.Text = ''
	searchBar.LayoutOrder = 0
	searchBar.Parent = searchScroll
	addCorner(searchBar, UDim.new(0, 12))

	local searchIcon = Instance.new('TextLabel')
	searchIcon.Size = UDim2.fromOffset(30, 46)
	searchIcon.Position = UDim2.fromOffset(12, 0)
	searchIcon.BackgroundTransparency = 1
	searchIcon.Text = 'U'
	searchIcon.TextColor3 = color.Dark(uipallet.Text, 0.35)
	searchIcon.TextSize = 18
	searchIcon.FontFace = uipallet.FontIcon3
	searchIcon.Parent = searchBar

	local searchBox = Instance.new('TextBox')
	searchBox.Name = 'QueryBox'
	searchBox.Size = UDim2.new(1, -92, 1, 0)
	searchBox.Position = UDim2.fromOffset(44, 0)
	searchBox.BackgroundTransparency = 1
	searchBox.Text = ''
	searchBox.PlaceholderText = 'Search modules...'
	searchBox.TextColor3 = uipallet.Text
	searchBox.PlaceholderColor3 = color.Dark(uipallet.Text, 0.45)
	searchBox.TextSize = 18
	searchBox.TextXAlignment = Enum.TextXAlignment.Left
	searchBox.FontFace = uipallet.Font
	searchBox.ClearTextOnFocus = false
	searchBox.Parent = searchBar
	searchBoxRef = searchBox

	local clearBtn = Instance.new('TextButton')
	clearBtn.Name = 'ClearButton'
	clearBtn.Size = UDim2.fromOffset(34, 34)
	clearBtn.Position = UDim2.new(1, -42, 0.5, -17)
	clearBtn.BackgroundColor3 = color.Dark(uipallet.Main, 0.06)
	clearBtn.AutoButtonColor = false
	clearBtn.Text = '✕'
	clearBtn.TextColor3 = color.Dark(uipallet.Text, 0.25)
	clearBtn.TextSize = 16
	clearBtn.FontFace = uipallet.FontSemiBold
	clearBtn.Visible = false
	clearBtn.Parent = searchBar
	addCorner(clearBtn, UDim.new(0, 8))

	local resultsContainer = Instance.new('Frame')
	resultsContainer.Name = 'SearchResults'
	resultsContainer.Size = UDim2.fromOffset(566, 0)
	resultsContainer.AutomaticSize = Enum.AutomaticSize.Y
	resultsContainer.BackgroundTransparency = 1
	resultsContainer.LayoutOrder = 1
	resultsContainer.Parent = searchScroll

	local resultsLayout = Instance.new('UIListLayout')
	resultsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	resultsLayout.FillDirection = Enum.FillDirection.Vertical
	resultsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	resultsLayout.VerticalAlignment = Enum.VerticalAlignment.Top
	resultsLayout.Padding = UDim.new(0, 12)
	resultsLayout.Parent = resultsContainer

	searchBar.MouseButton1Click:Connect(function()
		searchBox:CaptureFocus()
	end)

	clearBtn.MouseButton1Click:Connect(function()
		searchBox.Text = ''
		searchBox:CaptureFocus()
	end)

	refreshSearchFn = function()
		if not resultsContainer or not resultsContainer.Parent then return end
		for _, child in resultsContainer:GetChildren() do
			if not child:IsA('UIListLayout') then
				child:Destroy()
			end
		end

		local query = (searchBox.Text or ''):lower():gsub('^%s+', ''):gsub('%s+$', '')
		clearBtn.Visible = query ~= ''

		local matches = {}
		for _, mod in mainapi.Modules do
			local nameMatch = mod.Name:lower():find(query, 1, true)
			local tipMatch = (mod.Tooltip or ''):lower():find(query, 1, true)
			local catMatch = (mod.Category or ''):lower():find(query, 1, true)
			if query == '' or nameMatch or tipMatch or catMatch then
				table.insert(matches, mod)
			end
		end

		table.sort(matches, function(a, b)
			return a.Name:lower() < b.Name:lower()
		end)

		if #matches == 0 then
			local emptyLabel = Instance.new('TextLabel')
			emptyLabel.Size = UDim2.fromOffset(566, 48)
			emptyLabel.BackgroundTransparency = 1
			emptyLabel.Text = 'No modules found for "' .. searchBox.Text .. '"'
			emptyLabel.TextColor3 = color.Dark(uipallet.Text, 0.45)
			emptyLabel.TextSize = 18
			emptyLabel.FontFace = uipallet.Font
			emptyLabel.Parent = resultsContainer
			return
		end

		for i, mod in matches do
			local card = Instance.new('TextButton')
			card.Name = mod.Name .. 'SearchResult'
			card.Size = UDim2.fromOffset(566, 76)
			card.BackgroundColor3 = color.Dark(uipallet.Main, 0.03)
			card.AutoButtonColor = false
			card.Text = ''
			card.LayoutOrder = i
			card.Parent = resultsContainer
			addCorner(card, UDim.new(0, 12))

			local ctitle = Instance.new('TextLabel')
			ctitle.Name = 'Title'
			ctitle.Size = UDim2.fromOffset(440, 24)
			ctitle.Position = UDim2.fromOffset(13, 11)
			ctitle.BackgroundTransparency = 1
			ctitle.Text = mod.Name
			ctitle.TextColor3 = mod.Enabled and mainapi:RiseColor(ctitle.AbsolutePosition) or color.Dark(uipallet.Text, 0.21)
			ctitle.TextSize = 22
			ctitle.TextXAlignment = Enum.TextXAlignment.Left
			ctitle.TextYAlignment = Enum.TextYAlignment.Top
			ctitle.FontFace = uipallet.Font
			ctitle.Parent = card

			local cdesc = Instance.new('TextLabel')
			cdesc.Size = UDim2.fromOffset(470, 22)
			cdesc.Position = UDim2.fromOffset(13, 44)
			cdesc.BackgroundTransparency = 1
			cdesc.Text = '[' .. mod.Category .. ']  ' .. (mod.Tooltip or 'None')
			cdesc.TextColor3 = color.Dark(uipallet.Text, 0.55)
			cdesc.TextSize = 16
			cdesc.TextXAlignment = Enum.TextXAlignment.Left
			cdesc.TextYAlignment = Enum.TextYAlignment.Top
			cdesc.FontFace = uipallet.Font
			cdesc.Parent = card

			local jumpBtn = Instance.new('TextButton')
			jumpBtn.Name = 'OpenInCategory'
			jumpBtn.Size = UDim2.fromOffset(36, 36)
			jumpBtn.Position = UDim2.new(1, -48, 0.5, -18)
			jumpBtn.BackgroundColor3 = color.Dark(uipallet.Main, 0.06)
			jumpBtn.AutoButtonColor = false
			jumpBtn.Text = '▸'
			jumpBtn.TextColor3 = color.Dark(uipallet.Text, 0.25)
			jumpBtn.TextSize = 20
			jumpBtn.FontFace = uipallet.FontSemiBold
			jumpBtn.Parent = card
			addCorner(jumpBtn, UDim.new(0, 8))

			card.MouseEnter:Connect(function()
				tween:Tween(card, uipallet.Tween, {
					BackgroundColor3 = color.Dark(uipallet.Main, 0.05)
				})
			end)
			card.MouseLeave:Connect(function()
				tween:Tween(card, uipallet.Tween, {
					BackgroundColor3 = color.Dark(uipallet.Main, 0.03)
				})
			end)

			card.MouseButton1Click:Connect(function()
				mod:Toggle()
				ctitle.TextColor3 = mod.Enabled and mainapi:RiseColor(ctitle.AbsolutePosition) or color.Dark(uipallet.Text, 0.21)
			end)

			local function jumpToModule()
				if mod.CategoryApi then
					mod.CategoryApi:Select()
					mod:SetExpanded(true)
					task.defer(function()
						local catScroll = mod.CategoryApi.Children
						if catScroll and mod.Object then
							local effScale = math.max(scale and scale.Scale or 1, 0.1)
							local targetY = (mod.Object.AbsolutePosition.Y - catScroll.AbsolutePosition.Y) / effScale + catScroll.CanvasPosition.Y - 10
							catScroll.CanvasPosition = Vector2.new(0, math.max(targetY, 0))
						end
					end)
				end
			end

			card.MouseButton2Click:Connect(jumpToModule)
			jumpBtn.MouseButton1Click:Connect(jumpToModule)
		end
	end

	searchBox:GetPropertyChangedSignal('Text'):Connect(refreshSearchFn)
end

local themesCategory = mainapi:CreateCategoryTheme({
	Name = 'Themes',
	RiseIcon = 'U',
	Font = 3,
	_MandatoryOrder = 9998
})

local settingsCategory = mainapi:CreateCategory({
	Name = 'Settings',
	RealName = 'Settings',
	RiseIcon = 'e',
	_MandatoryOrder = 9999
})

mainapi.Categories.Main = mainapi:CreateGUI()

for compName in components do
	settingsCategory['Create' .. compName] = function(_, optionsettings)
		return mainapi.Categories.Main['Create' .. compName](mainapi.Categories.Main, optionsettings)
	end
end

mainapi.Notifications = mainapi.Categories.Main:CreateToggle({
	Name = 'Notifications',
	Tooltip = 'Shows notifications',
	Default = true
})

local scaleslider = {Object = {}, Value = 1}
mainapi.Scale = mainapi.Categories.Main:CreateToggle({
	Name = 'Auto rescale',
	Default = true,
	Function = function(callback)
		if scaleslider.Object then
			scaleslider.Object.Visible = not callback
		end
		if callback then
			scale.Scale = math.max(gui.AbsoluteSize.X / 1920, 0.6)
		else
			scale.Scale = scaleslider.Value
		end
	end
})

scaleslider = mainapi.Categories.Main:CreateSlider({
	Name = 'Scale',
	Min = 0.1,
	Max = 2,
	Decimal = 10,
	Function = function(val, final)
		if final and not mainapi.Scale.Enabled then
			scale.Scale = val
		end
	end,
	Default = 0.9,
	Darker = true,
	Visible = false
})

local colors = {
	Dark = {Main = {23, 26, 33}, Text = {255, 255, 255}},
	Light = {Main = {220, 220, 220}, Text = {50, 50, 50}},
	Amoled = {Main = {0, 0, 0}, Text = {235, 235, 235}},
	Red = {Main = {120, 20, 20}, Text = {240, 240, 240}},
	Orange = {Main = {150, 75, 28}, Text = {240, 240, 240}},
	Yellow = {Main = {185, 165, 38}, Text = {50, 50, 50}},
	Green = {Main = {45, 120, 30}, Text = {240, 240, 240}},
	Blue = {Main = {26, 70, 125}, Text = {240, 240, 240}},
	Purple = {Main = {52, 26, 70}, Text = {240, 240, 240}}
}

local function applyUIColorLive()
	mainframe.BackgroundColor3 = uipallet.Main
	sidebar.BackgroundColor3 = color.Dark(uipallet.Main, 0.03)
	scorner.BackgroundColor3 = color.Dark(uipallet.Main, 0.03)
	swatermark.TextColor3 = uipallet.Text
	for _, cat in mainapi.Categories do
		if cat.Type == 'Category' or cat.Type == 'CategoryTheme' then
			if cat.Object and cat.Object:FindFirstChild('Main') then
				local isSel = lastSelected and lastSelected[1] == cat.Object
				local col = isSel and uipallet.Text or color.Dark(uipallet.Text, 0.21)
				cat.Object.Main.TextColor3 = col
				if cat.Object.Icon:IsA('ImageLabel') then
					cat.Object.Icon.ImageColor3 = col
				else
					cat.Object.Icon.TextColor3 = col
				end
			end
		end
	end
	for _, mod in mainapi.Modules do
		if mod.Object then
			mod.Object.BackgroundColor3 = color.Dark(uipallet.Main, 0.03)
			if mod.Object:FindFirstChild('Title') and not mod.Enabled then
				mod.Object.Title.TextColor3 = color.Dark(uipallet.Text, 0.21)
			end
			if mod.Object:FindFirstChild('Tooltip') then
				mod.Object.Tooltip.TextColor3 = color.Dark(uipallet.Text, 0.6)
			end
		end
	end
	local themesCat = mainapi.Categories.Themes
	if themesCat and themesCat.ThemeHolder then
		for _, btn in themesCat.ThemeHolder:GetChildren() do
			if btn:IsA('TextButton') then
				btn.BackgroundColor3 = color.Dark(uipallet.Main, 0.03)
				local lbl = btn:FindFirstChildOfClass('TextLabel')
				if lbl then lbl.TextColor3 = uipallet.Text end
				local showcase = btn:FindFirstChildOfClass('Frame')
				if showcase and showcase:FindFirstChild('Line') then
					showcase.Line.BackgroundColor3 = btn.BackgroundColor3
				end
			end
		end
	end
	if refreshSearchFn then
		refreshSearchFn()
	end
end

local colorList = {}
for k in colors do table.insert(colorList, k) end
table.sort(colorList)

mainapi.Categories.Main:CreateDropdown({
	Name = 'GUI Color',
	List = colorList,
	Default = 'Dark',
	Function = function(val, mouse)
		if mouse and colors[val] then
			uipallet.Main = Color3.fromRGB(unpack(colors[val].Main))
			uipallet.Text = Color3.fromRGB(unpack(colors[val].Text))
			safeWriteFile(PROFILES_FOLDER .. '/color.txt', httpService:JSONEncode(colors[val]))
			applyUIColorLive()
		end
	end
})

mainapi.RainbowSpeed = mainapi.Categories.Main:CreateSlider({
	Name = 'Color speed',
	Min = 0.1,
	Max = 10,
	Decimal = 10,
	Default = 1,
	Tooltip = 'Adjusts the speed of color values'
})

mainapi.RainbowUpdateSpeed = mainapi.Categories.Main:CreateSlider({
	Name = 'Color update rate',
	Min = 1,
	Max = 144,
	Default = 60,
	Tooltip = 'Adjusts the update rate of color values',
	Suffix = 'hz'
})

mainapi.Categories.Main:CreateButton({
	Name = 'Uninject',
	Function = function()
		mainapi:Uninject()
	end
})

local interface = mainapi:CreateOverlay({
	Name = 'RiseInterface',
	Function = function()
		mainapi:UpdateTextGUI()
	end,
	ExtraText = function()
		return 'Modern'
	end,
	Tooltip = 'The clients interface with all information',
	NoDrag = true
})
local interfaceshow = interface:CreateDropdown({
	Name = 'Modules to Show',
	List = {'All', 'Exclude render', 'Only bound'},
	Function = function() mainapi:UpdateTextGUI() end
})
local interfacearraycolor = interface:CreateDropdown({
	Name = 'ArrayList Color Mode',
	List = {'Fade', 'Breathe', 'Static'},
	Function = function() mainapi:UpdateTextGUI() end
})
local interfacebkg = interface:CreateDropdown({
	Name = 'BackGround',
	List = {'Normal', 'Off'},
	Function = function() mainapi:UpdateTextGUI() end
})
local interfacebar = interface:CreateToggle({
	Name = 'Sidebar',
	Function = function() mainapi:UpdateTextGUI() end,
	Default = true
})
local interfacesuffix = interface:CreateToggle({
	Name = 'Suffix',
	Function = function() mainapi:UpdateTextGUI() end,
	Default = true
})
local interfacelowercase = interface:CreateToggle({
	Name = 'Lowercase',
	Function = function() mainapi:UpdateTextGUI() end
})
mainapi.ToggleNotifications = interface:CreateToggle({
	Name = 'Toggle Notifications',
	Default = true
})
interface:Toggle()

local InterfaceLabels = {}
watermark = Instance.new('TextLabel')
watermark.Size = UDim2.fromOffset(120, 46)
watermark.Position = UDim2.fromOffset(12, guiService:GetGuiInset().Y + 5)
watermark.BackgroundTransparency = 1
watermark.Text = mainapi.ScriptName
watermark.TextColor3 = Color3.new(1, 1, 1)
watermark.TextSize = 43
watermark.TextXAlignment = Enum.TextXAlignment.Left
watermark.TextYAlignment = Enum.TextYAlignment.Top
watermark.FontFace = uipallet.FontSemiBold
watermark.Parent = interface.Children
local watermarkgradient = Instance.new('UIGradient')
watermarkgradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, uipallet.SecondaryColor:Lerp(uipallet.MainColor, 0.34)),
	ColorSequenceKeypoint.new(1, uipallet.SecondaryColor:Lerp(uipallet.MainColor, 0.64))
})
watermarkgradient.Parent = watermark

local arrayholder = Instance.new('Frame')
arrayholder.Size = UDim2.fromOffset(100, 100)
arrayholder.Position = UDim2.new(1, -15, 0, 50)
arrayholder.AnchorPoint = Vector2.new(1, 0)
arrayholder.BackgroundTransparency = 1
arrayholder.Parent = interface.Children
local arraylayout = Instance.new('UIListLayout')
arraylayout.SortOrder = Enum.SortOrder.LayoutOrder
arraylayout.FillDirection = Enum.FillDirection.Vertical
arraylayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
arraylayout.VerticalAlignment = Enum.VerticalAlignment.Top
arraylayout.Parent = arrayholder

local targetinfo
local targetinfoobj
local startTargetTracker
local trackerConnections = {}
local watchedModels = setmetatable({}, {__mode = 'k'})
local recentTargets = setmetatable({}, {__mode = 'k'})
local lastAttackTime = 0

stopTargetTracker = function()
	for _, conn in trackerConnections do
		pcall(function()
			conn:Disconnect()
		end)
	end
	table.clear(trackerConnections)
	table.clear(watchedModels)
end

targetinfoobj = mainapi:CreateOverlay({
	Name = 'Target Info',
	Tooltip = 'Shows target info automatically when you damage players or NPCs.',
	Function = function(callback)
		if callback then
			if startTargetTracker then
				startTargetTracker()
			end
			task.spawn(function()
				repeat
					targetinfo:UpdateInfo()
					task.wait()
				until not targetinfoobj or not targetinfoobj.Enabled or mainapi.Loaded == nil
			end)
		else
			stopTargetTracker()
		end
	end,
	NoDrag = true
})

local targetinfobkg = Instance.new('Frame')
targetinfobkg.Size = UDim2.fromOffset(295, 95)
targetinfobkg.Position = UDim2.new(0.5, 0, 0.5, 95)
targetinfobkg.AnchorPoint = Vector2.new(0.5, 0.5)
targetinfobkg.BackgroundTransparency = 0.5
targetinfobkg.Parent = targetinfoobj.Children
local targetinfoscale = Instance.new('UIScale')
targetinfoscale.Scale = 0
targetinfoscale.Parent = targetinfobkg
local targetinfogradient = Instance.new('UIGradient')
targetinfogradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, color.Dark(uipallet.MainColor, 0.5)),
	ColorSequenceKeypoint.new(1, color.Dark(uipallet.SecondaryColor, 0.5))
})
targetinfogradient.Rotation = 90
targetinfogradient.Parent = targetinfobkg
addCorner(targetinfobkg, UDim.new(0, 36))

local targetinfoshot = Instance.new('ImageLabel')
targetinfoshot.Size = UDim2.fromOffset(64, 64)
targetinfoshot.Position = UDim2.new(0, 48, 0.5, 1)
targetinfoshot.AnchorPoint = Vector2.new(0.5, 0.5)
targetinfoshot.BackgroundTransparency = 1
targetinfoshot.Image = 'rbxthumb://type=AvatarHeadShot&id=1&w=420&h=420'
targetinfoshot.Parent = targetinfobkg
addCorner(targetinfoshot, UDim.new(0, 14))

local targetinfoname = Instance.new('TextLabel')
targetinfoname.Size = UDim2.fromOffset(60, 30)
targetinfoname.Position = UDim2.fromOffset(158, 21)
targetinfoname.BackgroundTransparency = 1
targetinfoname.Text = 'Rise'
targetinfoname.TextSize = 26
targetinfoname.TextXAlignment = Enum.TextXAlignment.Left
targetinfoname.TextColor3 = uipallet.MainColor
targetinfoname.FontFace = uipallet.Font
targetinfoname.Parent = targetinfobkg
local targetinfoextra = targetinfoname:Clone()
targetinfoextra.Position = UDim2.fromOffset(94, 20)
targetinfoextra.Text = 'Name:'
targetinfoextra.TextColor3 = Color3.new(1, 1, 1)
targetinfoextra.FontFace = uipallet.FontLight
targetinfoextra.Parent = targetinfobkg
local targetinfohealthtext = targetinfoname:Clone()
targetinfohealthtext.Position = UDim2.fromOffset(232, 48)
targetinfohealthtext.Text = '20.0'
targetinfohealthtext.Parent = targetinfobkg

local targetinfohealthbkg = Instance.new('Frame')
targetinfohealthbkg.Name = 'HealthBKG'
targetinfohealthbkg.Size = UDim2.fromOffset(130, 12)
targetinfohealthbkg.Position = UDim2.fromOffset(94, 58)
targetinfohealthbkg.BackgroundColor3 = color.Dark(uipallet.MainColor, 0.5)
targetinfohealthbkg.BackgroundTransparency = 0.5
targetinfohealthbkg.BorderSizePixel = 0
targetinfohealthbkg.Parent = targetinfobkg
addCorner(targetinfohealthbkg, UDim.new(0, 10))

local targetinfohealth = targetinfohealthbkg:Clone()
targetinfohealth.Size = UDim2.fromScale(0.8, 1)
targetinfohealth.Position = UDim2.new()
targetinfohealth.BackgroundColor3 = Color3.new(1, 1, 1)
targetinfohealth.BackgroundTransparency = 0
targetinfohealth.Parent = targetinfohealthbkg
targetinfohealth:GetPropertyChangedSignal('Size'):Connect(function()
	targetinfohealth.Visible = targetinfohealth.Size.X.Scale > 0.01
end)
local targetinfohealthgradient = Instance.new('UIGradient')
targetinfohealthgradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, uipallet.MainColor),
	ColorSequenceKeypoint.new(1, uipallet.SecondaryColor)
})
targetinfohealthgradient.Rotation = 90
targetinfohealthgradient.Parent = targetinfohealth

local targetinfodisplay = targetinfoobj:CreateToggle({
	Name = 'Use Displayname',
	Default = true
})
local targetinfodragging = targetinfoobj:CreateToggle({
	Name = 'Allow Drag',
	Default = false
})
makeDraggable(targetinfobkg, clickgui, function()
	return targetinfodragging.Enabled
end, nil, true)

local lasthealth, lastmaxhealth, lastvisible = 0, 0, false
targetinfo = {
	Targets = {},
	Object = targetinfobkg,
	UpdateInfo = function(self)
		for i, v in self.Targets do
			if v < tick() then
				self.Targets[i] = nil
			end
		end
		local v, highest = nil, tick()
		for i, check in self.Targets do
			if check > highest then
				v = i
				highest = check
			end
		end
		local visible = v ~= nil or clickgui.Visible
		if v then
			targetinfoname.Text = v.Player and (targetinfodisplay.Enabled and v.Player.DisplayName or v.Player.Name) or v.Character and v.Character.Name or targetinfoname.Text
			targetinfoshot.Image = 'rbxthumb://type=AvatarHeadShot&id=' .. (v.Player and v.Player.UserId or 1) .. '&w=420&h=420'
			if not v.Character then
				v.Health = v.Health or 0
				v.MaxHealth = v.MaxHealth or 100
			end
			if self.LastTarget ~= v then
				local size = math.max(getfontsize(targetinfoname.Text, 26, uipallet.FontSemiBold).X + 180, 295)
				targetinfobkg.Size = UDim2.fromOffset(size, 95)
				targetinfohealthbkg.Size = UDim2.fromOffset(size - 165, 12)
				targetinfohealthtext.Position = UDim2.fromOffset(size - 63, 48)
			end
			if v.Health ~= lasthealth or v.MaxHealth ~= lastmaxhealth then
				local safeHp = math.max(v.Health, 0)
				targetinfohealthtext.Text = string.format('%.1f', safeHp / 5)
				tween:Tween(targetinfohealth, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
					Size = UDim2.fromScale(math.clamp(safeHp / math.max(v.MaxHealth, 1), 0, 1), 1)
				})
				if lasthealth > v.Health and self.LastTarget == v then
					tween:Cancel(targetinfoshot)
					targetinfoshot.Size = UDim2.fromOffset(56, 56)
					targetinfoshot.ImageColor3 = Color3.new(1, 0, 0)
					tween:Tween(targetinfoshot, TweenInfo.new(0.5, Enum.EasingStyle.Linear), {
						ImageColor3 = Color3.new(1, 1, 1),
						Size = UDim2.fromOffset(64, 64)
					})
				end
				lasthealth = v.Health
				lastmaxhealth = v.MaxHealth
			end
			if not v.Character then table.clear(v) end
			self.LastTarget = v
		end
		if visible ~= lastvisible then
			if visible then
				tween:Tween(targetinfoscale, TweenInfo.new(0.85, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {Scale = 1}, nil, true)
			else
				tween:Tween(targetinfoscale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Scale = 0}, nil, true)
			end
			lastvisible = visible
		end
		return v
	end
}
mainapi.Libraries.targetinfo = targetinfo

local function watchCharacterHealth(char, plr)
	if not char or watchedModels[char] then return end
	local localPlr = playersService.LocalPlayer
	if plr and plr == localPlr then return end
	if localPlr and char == localPlr.Character then return end

	local hum = char:FindFirstChildOfClass('Humanoid')
	if not hum then
		hum = char:WaitForChild('Humanoid', 3)
	end
	if not hum or not char.Parent then return end

	watchedModels[char] = true
	local lastHp = hum.Health
	local targetEntry = {
		Player = plr,
		Character = char,
		Health = math.max(hum.Health, 0),
		MaxHealth = math.max(hum.MaxHealth, 1)
	}

	local function handleHpChange(newHp, maxHp)
		if not targetinfoobj or not targetinfoobj.Enabled then return end
		if newHp < lastHp then
			local lp = playersService.LocalPlayer
			local creator = hum:FindFirstChild('creator')
			local isCreator = creator and creator:IsA('ObjectValue') and creator.Value == lp
			local isRecent = recentTargets[char] and recentTargets[char] > tick()
			local isCloseAttack = false

			if (tick() - lastAttackTime) <= 2.2 then
				local myRoot = lp and lp.Character and lp.Character:FindFirstChild('HumanoidRootPart')
				local targetRoot = char:FindFirstChild('HumanoidRootPart') or char.PrimaryPart
				if myRoot and targetRoot and (targetRoot.Position - myRoot.Position).Magnitude <= 30 then
					isCloseAttack = true
				end
			end

			if isCreator or isRecent or isCloseAttack then
				targetEntry.Health = math.max(newHp, 0)
				targetEntry.MaxHealth = math.max(maxHp, 1)
				targetinfo.Targets[targetEntry] = tick() + 2.5
			end
		elseif newHp > lastHp and targetinfo.Targets[targetEntry] then
			targetEntry.Health = math.max(newHp, 0)
			targetEntry.MaxHealth = math.max(maxHp, 1)
		end
		lastHp = newHp
	end

	local hpConn = hum.HealthChanged:Connect(function(newHp)
		handleHpChange(newHp, hum.MaxHealth)
	end)
	table.insert(trackerConnections, hpConn)

	if char:GetAttribute('Health') ~= nil then
		local attrConn = char:GetAttributeChangedSignal('Health'):Connect(function()
			local attrHp = char:GetAttribute('Health')
			if type(attrHp) == 'number' then
				local attrMax = char:GetAttribute('MaxHealth')
				handleHpChange(attrHp, type(attrMax) == 'number' and attrMax or hum.MaxHealth)
			end
		end)
		table.insert(trackerConnections, attrConn)
	end
end

local function markTargetFromRay(screenPos)
	local cam = workspaceService.CurrentCamera
	local lp = playersService.LocalPlayer
	if not cam then return end

	local ray = cam:ViewportPointToRay(screenPos.X, screenPos.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	if lp and lp.Character then
		params.FilterDescendantsInstances = {lp.Character}
	end

	local res = workspaceService:Raycast(ray.Origin, ray.Direction * 1000, params)
	if res and res.Instance then
		local model = res.Instance:FindFirstAncestorOfClass('Model')
		if model then
			local hum = model:FindFirstChildOfClass('Humanoid')
			if hum and hum.Health > 0 then
				local plr = playersService:GetPlayerFromCharacter(model)
				if not plr or plr ~= lp then
					recentTargets[model] = tick() + 2.5
					if not watchedModels[model] then
						task.spawn(watchCharacterHealth, model, plr)
					end
				end
			end
		end
	end
end

local function markNearbyTargets()
	local lp = playersService.LocalPlayer
	local myChar = lp and lp.Character
	local myRoot = myChar and myChar:FindFirstChild('HumanoidRootPart')
	local cam = workspaceService.CurrentCamera
	if not myRoot then return end

	for _, plr in playersService:GetPlayers() do
		if plr ~= lp and plr.Character then
			local root = plr.Character:FindFirstChild('HumanoidRootPart')
			local hum = plr.Character:FindFirstChildOfClass('Humanoid')
			if root and hum and hum.Health > 0 then
				local offset = root.Position - myRoot.Position
				if offset.Magnitude <= 25 then
					if not cam or offset.Unit:Dot(cam.CFrame.LookVector) > -0.25 or offset.Magnitude <= 12 then
						recentTargets[plr.Character] = tick() + 2.5
					end
				end
			end
		end
	end
end

local function recordAttackInteraction(screenPos, fromUIButton)
	lastAttackTime = tick()
	local cam = workspaceService.CurrentCamera
	if screenPos and not fromUIButton then
		markTargetFromRay(screenPos)
	elseif cam then
		markTargetFromRay(cam.ViewportSize / 2)
	end
	markNearbyTargets()
end

startTargetTracker = function()
	stopTargetTracker()

	local function hookPlayer(plr)
		if plr == playersService.LocalPlayer then return end
		if plr.Character then
			task.spawn(watchCharacterHealth, plr.Character, plr)
		end
		table.insert(trackerConnections, plr.CharacterAdded:Connect(function(char)
			watchCharacterHealth(char, plr)
		end))
	end

	for _, plr in playersService:GetPlayers() do
		hookPlayer(plr)
	end
	table.insert(trackerConnections, playersService.PlayerAdded:Connect(hookPlayer))

	local function hookTool(tool)
		if tool:IsA('Tool') then
			table.insert(trackerConnections, tool.Activated:Connect(function()
				local cam = workspaceService.CurrentCamera
				recordAttackInteraction(cam and (cam.ViewportSize / 2) or nil, true)
			end))
		end
	end

	local function hookLocalCharacter(char)
		if not char then return end
		for _, child in char:GetChildren() do
			hookTool(child)
		end
		table.insert(trackerConnections, char.ChildAdded:Connect(hookTool))
	end

	local lp = playersService.LocalPlayer
	if lp then
		if lp.Character then
			hookLocalCharacter(lp.Character)
		end
		table.insert(trackerConnections, lp.CharacterAdded:Connect(hookLocalCharacter))
	end

	table.insert(trackerConnections, inputService.InputBegan:Connect(function(inputObj, gameProcessed)
		if clickgui.Visible then return end
		if inputObj.UserInputType == Enum.UserInputType.MouseButton1 or inputObj.UserInputType == Enum.UserInputType.Touch then
			local cam = workspaceService.CurrentCamera
			if gameProcessed and inputObj.UserInputType == Enum.UserInputType.Touch and cam then
				local vp = cam.ViewportSize
				if inputObj.Position.X < vp.X * 0.38 and inputObj.Position.Y > vp.Y * 0.45 then
					return
				end
			end
			recordAttackInteraction(inputObj.Position, gameProcessed)
		end
	end))
end

targetinfoobj:Toggle()

function mainapi:UpdateTextGUI(afterload)
	if not afterload and not mainapi.Loaded then return end
	if interface.Enabled then
		textGuiVersion += 1
		local myVersion = textGuiVersion

		local found = {}
		for _, v in InterfaceLabels do
			if v.Enabled then
				table.insert(found, v.Object.Name)
			end
		end

		local entries = {}
		for i, v in mainapi.Modules do
			if i ~= 'RiseInterface' and i ~= 'Settings' and i ~= 'Target Info' and not v.ExpandOnly then
				table.insert(entries, {
					Name = i,
					Enabled = v.Enabled,
					ExtraText = v.ExtraText,
					Category = v.Category,
					HasBind = (#v.Bind > 0 or (v.Bind and v.Bind.Button) ~= nil)
				})
			end
		end
		for name, t in mainapi.ArrayListToggles do
			table.insert(entries, {
				Name = name,
				Enabled = t.Enabled,
				ExtraText = t.ExtraText,
				Category = t.Category,
				HasBind = false
			})
		end

		local prepared = {}
		for _, entry in entries do
			local i = entry.Name
			if entry.Enabled or table.find(found, i) then
				if interfaceshow.Value == 'Exclude render' and entry.Category == 'Render' then continue end
				if interfaceshow.Value == 'Only bound' and not entry.HasBind then continue end

				local extra = entry.ExtraText and interfacesuffix.Enabled and entry.ExtraText() or nil
				local moduletext = i .. (extra and (' ' .. extra) or '')
				if interfacelowercase.Enabled then
					moduletext = moduletext:lower()
				end
				local width = getfontsize(moduletext, 21, uipallet.Font).X + (extra and 10 or 8)
				if myVersion ~= textGuiVersion then
					return
				end

				table.insert(prepared, {
					Entry = entry,
					Extra = extra,
					Width = width
				})
			end
		end

		if myVersion ~= textGuiVersion then
			return
		end

		for _, child in arrayholder:GetChildren() do
			if not child:IsA('UIListLayout') then
				child:Destroy()
			end
		end
		table.clear(InterfaceLabels)

		local sliceAsset = interfacebar.Enabled and getcustomasset('slice.png') or ''
		if myVersion ~= textGuiVersion then
			return
		end

		local info = TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
		for _, item in prepared do
			local entry = item.Entry
			local i = entry.Name
			local extra = item.Extra

			local holder = Instance.new('Frame')
			holder.Name = i
			holder.Size = UDim2.fromOffset(0, 22)
			holder.BackgroundTransparency = 0.5
			holder.BackgroundColor3 = Color3.new()
			holder.BorderSizePixel = 0
			holder.Parent = arrayholder

			local holderbackground = Instance.new('Frame')
			holderbackground.Size = UDim2.fromOffset(item.Width, 22)
			holderbackground.Position = UDim2.fromOffset(-item.Width, 0)
			holderbackground.BackgroundColor3 = Color3.new()
			holderbackground.BackgroundTransparency = interfacebkg.Value == 'Normal' and 0.5 or 1
			holderbackground.BorderSizePixel = 0
			holderbackground.Parent = holder

			local holdertext = Instance.new('TextLabel')
			holdertext.Size = UDim2.fromScale(1, 1)
			holdertext.Position = UDim2.fromOffset(extra and -6 or -4, 0)
			holdertext.BackgroundColor3 = Color3.new()
			holdertext.BackgroundTransparency = 1
			holdertext.Text = i .. (extra and (" <font color='rgb(200, 200, 200)'>" .. extra .. '</font>') or '')
			if interfacelowercase.Enabled then
				holdertext.Text = holdertext.Text:lower()
			end
			holdertext.TextColor3 = uipallet.MainColor
			holdertext.TextSize = 21
			holdertext.TextXAlignment = Enum.TextXAlignment.Right
			holdertext.TextYAlignment = Enum.TextYAlignment.Top
			holdertext.RichText = true
			holdertext.FontFace = uipallet.Font
			holdertext.Parent = holderbackground

			local holderline
			if interfacebar.Enabled then
				holderline = Instance.new('ImageLabel')
				holderline.Size = UDim2.fromOffset(2, 18)
				holderline.Position = UDim2.new(1, 0, 0, 2)
				holderline.BackgroundTransparency = 1
				holderline.Image = sliceAsset
				holderline.ImageColor3 = uipallet.MainColor
				holderline.ZIndex = -1
				holderline.Parent = holderbackground
				addCorner(holderline, UDim.new(1, 0))
			end

			if not table.find(found, i) then
				holder.Size = UDim2.fromOffset(0, 0)
				holderbackground.Position = UDim2.fromOffset(15, 0)
				tween:Tween(holder, info, {Size = UDim2.fromOffset(0, 22)})
				tween:Tween(holderbackground, info, {Position = UDim2.fromOffset(-item.Width, 0)})
			else
				holder.Size = UDim2.fromOffset(0, 22)
				holderbackground.Position = UDim2.fromOffset(-item.Width, 0)
				if not entry.Enabled then
					tween:Tween(holder, info, {Size = UDim2.fromOffset(0, 0)})
					tween:Tween(holderbackground, info, {Position = UDim2.fromOffset(15, 0)})
				end
			end

			table.insert(InterfaceLabels, {
				Object = holder,
				Text = holdertext,
				Background = holderbackground,
				Color = holderline,
				Enabled = entry.Enabled
			})
		end

		table.sort(InterfaceLabels, function(a, b)
			return a.Background.Size.X.Offset > b.Background.Size.X.Offset
		end)
		for i, v in InterfaceLabels do
			v.Object.LayoutOrder = i
		end
	end

	mainapi:UpdateGUI(mainapi.GUIColor.Hue, mainapi.GUIColor.Sat, mainapi.GUIColor.Value, true)
end

function mainapi:UpdateGUI(_, _, _, default)
	if self.Loaded == nil then return end
	if not default and self.GUIColor.Rainbow then return end

	if interface.Enabled then
		watermarkgradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, uipallet.SecondaryColor:Lerp(uipallet.MainColor, 0.34)),
			ColorSequenceKeypoint.new(1, uipallet.SecondaryColor:Lerp(uipallet.MainColor, 0.64))
		})
		for _, v in InterfaceLabels do
			if interfacearraycolor.Value == 'Static' then
				v.Text.TextColor3 = uipallet.MainColor
			else
				v.Text.TextColor3 = self:RiseColor(interfacearraycolor.Value == 'Fade' and v.Text.AbsolutePosition / 2 or Vector2.new())
			end
			if v.Color then
				v.Color.ImageColor3 = v.Text.TextColor3
			end
		end
	end

	if targetinfoobj.Enabled then
		targetinfogradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, color.Dark(self:RiseColor(targetinfobkg.AbsolutePosition / 2), 0.5)),
			ColorSequenceKeypoint.new(1, color.Dark(self:RiseColor((targetinfobkg.AbsolutePosition + Vector2.new(0, 100)) / 2), 0.5))
		})
		targetinfohealthgradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, uipallet.MainColor),
			ColorSequenceKeypoint.new(1, uipallet.SecondaryColor)
		})
		targetinfohealthbkg.BackgroundColor3 = color.Dark(uipallet.MainColor, 0.5)
		targetinfohealthtext.TextColor3 = uipallet.MainColor
		targetinfoname.TextColor3 = uipallet.MainColor
	end

	if not clickgui.Visible then return end

	swatermarkversion.TextColor3 = uipallet.MainColor
	if categoryhighlight then
		categoryhighlight.BackgroundColor3 = color.Dark(self:RiseColor(categoryhighlight.AbsolutePosition), 0.2)
	end

	for _, button in self.Modules do
		if button.Enabled and button.Object and button.Object:FindFirstChild('Title') then
			button.Object.Title.TextColor3 = self:RiseColor(button.Object.Title.AbsolutePosition)
		end
		for _, option in button.Options do
			if option.Color then
				option:Color()
			end
		end
	end

	if uipallet.SelectedTheme then
		uipallet.SelectedTheme.TextColor3 = uipallet.MainColor
	end
	for i, v in uipallet.ThemeObjects do
		i.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, self:RiseColorCustom(v, 0)),
			ColorSequenceKeypoint.new(0.5, self:RiseColorCustom(v, 300)),
			ColorSequenceKeypoint.new(1, self:RiseColorCustom(v, 700))
		})
	end
end

local function updateBranding(scriptName, versionText)
	local cleanName = tostring(scriptName or ''):gsub('^%s+', ''):gsub('%s+$', '')
	if cleanName == '' then
		cleanName = 'Rise'
	end
	local cleanVer = tostring(versionText or ''):gsub('^%s+', ''):gsub('%s+$', '')
	if cleanVer == '' then
		cleanVer = 'SOFTWARE'
	end

	mainapi.ScriptName = cleanName
	mainapi.Version = cleanVer

	if watermark then
		watermark.Text = cleanName
		local hudBounds = getfontsize(cleanName, 43, uipallet.FontSemiBold)
		watermark.Size = UDim2.fromOffset(hudBounds.X + 20, 46)
	end

	if swatermark and swatermarkversion then
		local nameSize = 38
		local verSize = 14
		local nameBounds = getfontsize(cleanName, nameSize, uipallet.Font)
		local verBounds = getfontsize(cleanVer, verSize, uipallet.Font)
		while (nameBounds.X + 6 + verBounds.X) > 164 and nameSize > 20 do
			nameSize -= 2
			verSize = math.max(11, verSize - 1)
			nameBounds = getfontsize(cleanName, nameSize, uipallet.Font)
			verBounds = getfontsize(cleanVer, verSize, uipallet.Font)
		end

		swatermark.Text = cleanName
		swatermark.TextSize = nameSize
		swatermark.Size = UDim2.fromOffset(nameBounds.X + 4, 40)

		swatermarkversion.Text = cleanVer
		swatermarkversion.TextSize = verSize
		swatermarkversion.Position = UDim2.fromOffset(28 + nameBounds.X + 6, 22)
		swatermarkversion.Size = UDim2.fromOffset(math.max(verBounds.X + 10, 60), 30)
	end
end

local function syncMobileToggleButton()
	local shouldShow = mainapi.OnlyMobile or (inputService.TouchEnabled and mainapi.MobileButtonEnabled)
	if shouldShow then
		if not mainapi.MobileToggleButton or not mainapi.MobileToggleButton.Parent then
			local mobileDragged = false
			local mobileBtn = Instance.new('TextButton')
			mobileBtn.Name = 'RiseMobileToggle'
			mobileBtn.Size = UDim2.fromOffset(46, 46)
			mobileBtn.AnchorPoint = Vector2.new(0, 0)
			mobileBtn.BackgroundColor3 = color.Dark(uipallet.Main, 0.05)
			mobileBtn.BackgroundTransparency = 0.25
			mobileBtn.Text = ''
			mobileBtn.AutoButtonColor = false
			mobileBtn.Parent = gui

			local initX = math.max(gui.AbsoluteSize.X - 110, 4)
			local initY = guiService:GetGuiInset().Y + 10
			local cx, cy = clampPositionToContainer(mobileBtn, initX, initY, 1)
			mobileBtn.Position = UDim2.fromOffset(cx, cy)
			addCorner(mobileBtn, UDim.new(0, 12))

			local stroke = Instance.new('UIStroke')
			stroke.Color = uipallet.MainColor
			stroke.Thickness = 1.5
			stroke.Transparency = 0.35
			stroke.Parent = mobileBtn

			local riseAsset = getcustomasset('rise.png')
			if riseAsset ~= '' then
				local image = Instance.new('ImageLabel')
				image.Size = UDim2.fromOffset(34, 34)
				image.Position = UDim2.fromScale(0.5, 0.5)
				image.AnchorPoint = Vector2.new(0.5, 0.5)
				image.BackgroundTransparency = 1
				image.Image = riseAsset
				image.ScaleType = Enum.ScaleType.Fit
				image.Parent = mobileBtn
			else
				local fallback = Instance.new('TextLabel')
				fallback.Size = UDim2.fromScale(1, 1)
				fallback.BackgroundTransparency = 1
				fallback.Text = mainapi.ScriptName:sub(1, 1):upper()
				fallback.TextColor3 = uipallet.MainColor
				fallback.TextSize = 24
				fallback.FontFace = uipallet.FontSemiBold
				fallback.Parent = mobileBtn
			end

			makeDraggable(mobileBtn, nil, nil, function(dragged)
				mobileDragged = dragged
			end, true)

			mobileBtn.MouseButton1Click:Connect(function()
				if mobileDragged then return end
				mainapi:ToggleGUI()
			end)
			mainapi.MobileToggleButton = mobileBtn
		end
		mainapi.MobileToggleButton.Visible = true
	else
		if mainapi.MobileToggleButton then
			mainapi.MobileToggleButton:Destroy()
			mainapi.MobileToggleButton = nil
		end
	end
end

function mainapi:Setup(options)
	options = type(options) == 'table' and options or {}

	local name = options.Name or options.ScriptName or options.Title or self.ScriptName
	local ver = options.Version
	if ver == nil or tostring(ver):gsub('%s+', '') == '' then
		ver = 'SOFTWARE'
	end
	local themeName = options.Theme or self.Theme or 'Satin'
	local onlyMobile = options.OnlyMobile == true
	local mobileBtn = options.MobileButton ~= nil and options.MobileButton or true
	local pcKey = options.PCOpenKeybind or options.Keybind or self.PCOpenKeybind or 'RSHIFT'

	self.OnlyMobile = onlyMobile
	self.MobileButtonEnabled = mobileBtn
	self.PCOpenKeybind = pcKey

	if onlyMobile then
		self.Keybind = {}
	else
		local resolved = resolveKeybindName(pcKey)
		self.Keybind = resolved and {resolved} or {}
	end

	updateBranding(name, ver)
	if themesCategory then
		themesCategory:SetTheme(themeName)
	end
	syncMobileToggleButton()

	return self
end
mainapi.setup = mainapi.Setup

mainapi:Setup({
	Name = 'Rise',
	Version = 'SOFTWARE',
	Theme = 'Satin',
	PCOpenKeybind = 'RSHIFT',
	MobileButton = true,
	OnlyMobile = false
})

mainapi:Clean(inputService.InputBegan:Connect(function(inputObj)
	if not inputService:GetFocusedTextBox() and inputObj.KeyCode ~= Enum.KeyCode.Unknown then
		table.insert(mainapi.HeldKeybinds, inputObj.KeyCode.Name)
		if mainapi.Binding then return end

		if not mainapi.OnlyMobile and #mainapi.Keybind > 0 and checkKeybinds(mainapi.HeldKeybinds, mainapi.Keybind, inputObj.KeyCode.Name) then
			mainapi:ToggleGUI()
		end

		local toggled = false
		for i, v in mainapi.Modules do
			if type(v.Bind) == 'table' and #v.Bind > 0 and checkKeybinds(mainapi.HeldKeybinds, v.Bind, inputObj.KeyCode.Name) then
				toggled = true
				if mainapi.ToggleNotifications.Enabled then
					mainapi:CreateNotification('Toggled', 'Toggled ' .. i .. ' ' .. (not v.Enabled and 'on' or 'off'), 1)
				end
				v:Toggle(true)
			end
		end
		if toggled then
			mainapi:UpdateTextGUI()
		end
	end
end))

mainapi:Clean(inputService.InputEnded:Connect(function(inputObj)
	if not inputService:GetFocusedTextBox() and inputObj.KeyCode ~= Enum.KeyCode.Unknown then
		if mainapi.Binding and inputObj.KeyCode.Name ~= 'LeftShift' then
			mainapi.Binding:SetBind(checkKeybinds(mainapi.HeldKeybinds, mainapi.Binding.Bind, inputObj.KeyCode.Name) and {} or mainapi.HeldKeybinds)
			mainapi.Binding = nil
		end
	end

	local ind = table.find(mainapi.HeldKeybinds, inputObj.KeyCode.Name)
	if ind then
		table.remove(mainapi.HeldKeybinds, ind)
	end
end))

return mainapi
