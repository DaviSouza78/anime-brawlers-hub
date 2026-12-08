-- Public standalone entry; rerunning replaces the previous hub.
local STATE: any = nil
-- Anime Brawlers Simulator | Real MCP | Rayfield Gen2
-- Place 117337409758030, observed version 3865.
-- Run through Real. Re-running replaces the previous instance.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
assert(game.PlaceId == 117337409758030, "Este menu foi feito para Anime Brawlers Simulator.")
local env = getgenv()
if env.AnimeBrawlersHub then env.AnimeBrawlersHub.Cleanup() end
local remotes: any = RS:WaitForChild("GameRemotes", 10)
assert(remotes, "GameRemotes indisponivel")
local action = remotes:WaitForChild("Action")
local function module(name)
    local item: any = RS:WaitForChild(name, 10)
    assert(item, "Modulo indisponivel: " .. name)
    return require(item)
end
local config = module("GameConfig")
local range = module("CombatTargetRange")
local policy = module("GachaOpenPolicy")
local quests = module("QuestPresentation")
local reveal = module("GachaRollVisual")
local trialConfig = module("TrialConfig")
local trialState: any = RS:WaitForChild("TrialState", 10)
local trialRemote: any = remotes:WaitForChild("TrialAction", 10)
local riftConfig = module("RiftConfig")
local riftStarReveal = module("RiftStarReveal")
local riftState: any = RS:WaitForChild("RiftState", 10)
local riftRemote: any = remotes:WaitForChild("RiftAction", 10)
local riftResultRemote: any = remotes:WaitForChild("RiftResult", 10)
local castleConfig = module("CastleConfig")
local castleEntranceConfig = module("CastleEntranceConfig")
local castleEntranceState: any = RS:WaitForChild("CastleEntranceState", 10)
local castleRemote: any = remotes:WaitForChild("CastleAction", 10)
local islandPortals = module("IslandPortals")
local snapshot: any = remotes.GetSnapshot:InvokeServer()
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()
local window = Rayfield:CreateWindow({
    name = "Anime Brawlers | Real",
    subtitle = "Autofarm • Estrelas • Missoes",
    sidebarLayout = true,
    theme = "cobalt",
    ToggleUIKeybind = Enum.KeyCode.RightShift,
    configuration = {autoSave = true, autoLoad = true, fileName = "AnimeBrawlersReal_v1"},
})
local hub: any = {Alive = true, Window = window, Controls = {}, Connections = {},
    Status = "Pronto", FarmStatus = "Desligado", AttackStatus = "Desligado", OpenStatus = "Desligado", Opens = 0,
    Started = os.clock(), InitialYen = snapshot.Yen or 0, Errors = 0, TrialStatus = "Desligado", RiftStatus = "Desligado", CastleStatus = "Desligado"}
env.AnimeBrawlersHub = hub
local options: any = {
    farm = false, autoAttack = false, click = false, cps = 5, mode = "Menor vida", enemy = "Todos",
    bosses = "Todos", approach = true, radius = 750, distance = 7,
    questPriority = true, autoQuest = false, autoEquip = false, autoClaim = false,
    autoOpen = false, star = "Warrior Star", approachStar = true, reserve = 0,
    maxOpens = 0, stopRare = "Nao parar", pauseFull = true, openDelay = 5,
    walk = 20, customWalk = false,
    autoTrial = false, trialLead = 5, trialClick = true,
    autoRift = false, riftClick = true, riftPriority = "Minions primeiro", riftWorlds = {},
    autoCastle = false, castleLead = 60, castleClick = true, castlePriority = "Menor vida",
    castleCardMode = "Foco em Dano", castleMaxWave = 0, castleAutoReturn = true,
    autoFuse = false, fuseTarget = nil, fuseRarities = {}, fuseShinyRarities = {},
    fuseBatch = 20, fuseInterval = 5,
}
hub.Options = options
local connections = hub.Connections
local function connect(signal, callback)
    local c = signal:Connect(function(...)
        setthreadidentity(8)
        callback(...)
    end)
    table.insert(connections, c)
    return c
end
local camera = workspace.CurrentCamera
local oldFov = camera and camera.FieldOfView
local oldWalk: {[Instance]: number} = {}
local function send(command, ...)
    if hub.Alive then action:FireServer(command, ...) end
end
local function notify(message)
    setthreadidentity(8)
    if hub.Alive and not window.unloaded then
        window:Notify({title = "Anime Brawlers", content = tostring(message), duration = 4})
    end
end
local function root()
    local c = player.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end
local function humanoid()
    local c = player.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end
local function stopMovement()
    local h, r = humanoid(), root()
    if h and r then h:MoveTo(r.Position) end
end
local function stopAll()
    setthreadidentity(8)
    for _, key in ipairs({"farm", "autoAttack", "click", "autoOpen", "autoQuest", "autoEquip", "autoClaim", "autoTrial", "autoRift", "autoCastle", "autoFuse"}) do
        options[key] = false
        if hub.Controls[key] then hub.Controls[key]:Set(false, true) end
    end
    if hub.Trial then hub.Trial:Cancel(false) end
    if hub.Rift then hub.Rift:Cancel(false) end
    if hub.Castle then hub.Castle:Cancel(false) end
    hub.ManualFuse = false
    hub.Target = nil
    hub.FarmStatus, hub.OpenStatus = "Desligado", "Desligado"
    hub.AttackStatus = "Desligado"
    send("Retreat")
    stopMovement()
end
hub.StopAll = stopAll
function hub.Cleanup()
    if not hub.Alive then return end
    stopAll()
    if hub.Trial then hub.Trial:Shutdown() end
    if hub.Rift then hub.Rift:Shutdown() end
    if hub.Castle then hub.Castle:Shutdown() end
    if hub.EndTrialTouch then hub.EndTrialTouch() end
    if hub.AntiAFK then hub.AntiAFK.Close(); hub.AntiAFK = nil end
    hub.Alive = false
    for _, c in ipairs(connections) do c:Disconnect() end
    for h, speed in pairs(oldWalk) do if h.Parent then (h :: any).WalkSpeed = speed end end
    if camera and camera.Parent and oldFov then camera.FieldOfView = oldFov end
    if not window.unloaded then window:Unload() end
    if env.AnimeBrawlersHub == hub then env.AnimeBrawlersHub = nil end
end
-- STATE is supplied by Real live-reload; ordinary executor runs use global cleanup above.
if STATE then STATE.onCleanup(hub.Cleanup) end
local function toggle(tab, name, key, description)
    local control = tab:CreateToggle({name = name, description = description,
        value = options[key] == true, flag = "ABR_" .. key, forgetState = true,
        callback = function(value)
            options[key] = value
            if key == "farm" or key == "autoAttack" then
                setthreadidentity(8)
                hub.Target = nil
                local busy = (hub.Trial and hub.Trial:IsBusy()) or (hub.Rift and hub.Rift:IsBusy()) or (hub.Castle and hub.Castle:IsBusy())
                if not busy then send("Retreat"); stopMovement() end
                if value then
                    local other = if key == "farm" then "autoAttack" else "farm"
                    options[other] = false
                    if hub.Controls[other] then hub.Controls[other]:Set(false, true) end
                end
                if not options.farm then hub.FarmStatus = "Desligado" end
                if not options.autoAttack then hub.AttackStatus = "Desligado" end
            end
            if key == "autoOpen" and value then hub.OpenStart = hub.Opens end
            if key == "autoTrial" and not value and hub.Trial then hub.Trial:Cancel(true) end
            if key == "autoRift" and not value and hub.Rift then hub.Rift:Cancel(true) end
            if key == "autoCastle" and not value and hub.Castle then hub.Castle:Cancel(true) end
        end})
    hub.Controls[key] = control
    return control
end
local function slider(tab, name, key, min, max, step)
    local control=tab:CreateSlider({name = name, range = {min, max}, increment = step or 1,
        value = options[key], flag = "ABR_" .. key,
        callback = function(value) options[key] = value end})
    hub.Controls[key]=control
    return control
end
local function dropdown(tab, name, key, values)
    local control=tab:CreateDropdown({name = name, options = values, value = options[key],
        flag = "ABR_" .. key, callback = function(value)
            options[key] = value
            if key == "enemy" or key == "bosses" then hub.Target = nil end
        end})
    hub.Controls[key]=control
    return control
end
local function button(tab, name, callback, description)
    return tab:CreateButton({name = name, callback = callback, description = description})
end
local function nativeSetting(tab, name, key, description)
    return tab:CreateToggle({name = name, description = description,
        value = snapshot.Settings and snapshot.Settings[key] == true, forgetState = true,
        callback = function(v) send("SetSetting", key, v) end})
end
local stars, starNames, worldNames, worldIds = {}, {}, {}, {}
local starParts = {
    "NamePlanetStarPart", "PlantTownStarPart", "WestwallStarPart", "VacuumWorldStarPart",
    "DistrictofFunStarPart", "TrackerAdviceStarPart", "GhoulMetropolisStarPart", "NoisyCityStarPart",
}
for wi, w in ipairs(config.Worlds) do
    local label = tostring(wi) .. " - " .. w.Name
    table.insert(worldNames, label)
    worldIds[label] = wi
    for _, g in ipairs(w.Gachas or {}) do
        -- DripStar uses a premium purchase flow, so it is not an auto-open destination.
        if g.Id ~= "DripStar" then
            stars[g.Name] = {world = wi, id = g.Id, cost = g.Cost, map = w.MapName, triggerName = g.TriggerName}
            table.insert(starNames, g.Name)
        end
    end
end
local function starPart(star)
    if not star then return nil end
    local cached = star.part
    if cached and cached.Parent then return cached end
    local name = star.triggerName or starParts[star.world]
    local v = name and workspace:FindFirstChild(name, true)
    if v and v:IsA("BasePart") then star.part = v; return v end
    return nil
end
local function moveNear(position, teleport)
    local r, h = root(), humanoid()
    if not r or not h or h.Health <= 0 then return false end
    if teleport then
        r.CFrame = CFrame.new(position)
        r.AssemblyLinearVelocity = Vector3.zero
    else
        h:MoveTo(position)
    end
    return true
end
local function travelTo(worldId)
    local currentWorld = player:GetAttribute("CurrentWorld") or 1
    local inCastleShop = player:GetAttribute("VisibleIslandWorld") == (castleConfig and castleConfig.Region or 600)
    if currentWorld ~= worldId or inCastleShop then
        local portal = nil
        if inCastleShop then
            local castleMap = workspace:FindFirstChild(castleConfig and castleConfig.MapName or "Infinity Castle [MAP]")
            portal = castleMap and castleMap:FindFirstChild("PortalLojaInfinityCastle", true)
        end
        if not portal then
            local def = islandPortals and islandPortals.Get and islandPortals.Get(currentWorld)
            portal = def and islandPortals.Portal and islandPortals.Portal(def)
        end
        if not portal then
            local folder = workspace:FindFirstChild("PortaisEntreIlhas")
            local r = root()
            if folder and r then
                local bestDist = math.huge
                for _, p in ipairs(folder:GetChildren()) do
                    if p:IsA("BasePart") then
                        local d = (r.Position - p.Position).Magnitude
                        if d < bestDist then portal, bestDist = p, d end
                    end
                end
            end
        end
        if portal and portal:IsA("BasePart") then
            local r = root()
            local maxDist = math.max(4, (tonumber(islandPortals and islandPortals.OpenDistance) or 9) - 1)
            if r and (r.Position - portal.Position).Magnitude > maxDist then
                moveNear(portal.Position + Vector3.new(0, 3, 0), true)
                task.delay(0.35, function()
                    if hub.Alive then send("Travel", worldId) end
                end)
                return
            end
        end
    end
    send("Travel", worldId)
end
local function isStarRolling()
    return player:GetAttribute("StarDropAutoOpen") == true
        or player:GetAttribute("StarDropInProgress") == true
        or reveal.IsPlaying()
end
local function isNearStar(world, pos)
    if not pos then return false end
    local maxDist = (tonumber(config.Game and config.Game.StarOpenDistance) or 18) + 4
    for _, s in pairs(stars) do
        if s.world == world then
            local p = starPart(s)
            if p and (pos - p.Position).Magnitude <= maxDist then
                return true
            end
        end
    end
    return false
end
local function stepAwayFromStar()
    local r = root()
    if not r then return end
    local minClear = math.max(36, (tonumber(config.Game and config.Game.StarCloseDistance) or 23) + 12)
    local world = player:GetAttribute("CurrentWorld") or 1
    local nearestPart, nearestDist = nil, math.huge
    for _, s in pairs(stars) do
        if s.world == world then
            local p = starPart(s)
            if p then
                local d = (r.Position - p.Position).Magnitude
                if d < nearestDist then
                    nearestPart, nearestDist = p, d
                end
            end
        end
    end
    if nearestPart and nearestDist < minClear then
        local offset = Vector3.new(r.Position.X - nearestPart.Position.X, 0, r.Position.Z - nearestPart.Position.Z)
        local dir = offset.Magnitude > 1 and offset.Unit or Vector3.new(1, 0, 0)
        moveNear(Vector3.new(nearestPart.Position.X + dir.X * minClear, r.Position.Y + 2, nearestPart.Position.Z + dir.Z * minClear), true)
    elseif isStarRolling() then
        moveNear(r.Position + Vector3.new(minClear, 2, 0), true)
    end
end
local function invokeActivated(button)
    if not button or typeof(getconnections) ~= "function" then return false end
    local fired = false
    for _, conn in ipairs(getconnections(button.Activated)) do
        if type(conn.Function) == "function" then
            pcall(conn.Function)
            fired = true
        end
    end
    return fired
end
local function resumeNativeStarAuto(context)
    if not context or not context.Position then return end
    if options.autoOpen then return end
    local shouldResume = context.WasNativeStarAuto
        or (player:GetAttribute("Setting_ProximityRoll") == true and isNearStar(context.World, context.Position.Position))
    if not shouldResume then return end
    task.spawn(function()
        setthreadidentity(8)
        task.wait(0.6)
        for attempt = 1, 4 do
            if not hub.Alive or (hub.Trial and hub.Trial:IsBusy()) or (hub.Rift and hub.Rift:IsBusy()) or (hub.Castle and hub.Castle:IsBusy()) then return end
            if (player:GetAttribute("CurrentWorld") or 1) ~= context.World then return end
            if player:GetAttribute("StarDropAutoOpen") == true then return end
            if player:GetAttribute("GameMenuOpen") == true or player:GetAttribute("InitialLoading") == true then
                task.wait(0.6)
                continue
            end
            local pg = player:FindFirstChild("PlayerGui")
            local starUI = pg and pg:FindFirstChild("StarDropUI")
            local qBtn = starUI and starUI:FindFirstChild("QButton", true)
            if qBtn and qBtn:IsA("GuiButton") then
                invokeActivated(qBtn)
                task.wait(0.6)
                if player:GetAttribute("StarDropAutoOpen") == true then
                    if hub.Log then hub.Log:Append("Auto-open nativo da estrela retomado.") end
                    return
                end
            end
            stepAwayFromStar()
            task.wait(0.4)
            local r = root()
            if not hub.Alive or not r then return end
            r.CFrame = context.Position
            r.AssemblyLinearVelocity = Vector3.zero
            task.wait(0.8)
            if player:GetAttribute("StarDropAutoOpen") == true then
                if hub.Log then hub.Log:Append("Auto-open nativo da estrela retomado.") end
                return
            end
        end
    end)
end
-- BEGIN TRIAL CONTROLLER: pure lifecycle, exercised by tests/trial-controller.spec.luau.
local function createTrialController(io)
    local c: any = {Phase="Idle", Status="Desligado", Context=nil, Data=nil, Result=nil,
        Attempted=nil, PendingCycle=nil, RetryAt=0, NextRequest=0, Requested=false, Resume=true, RunId=nil, Closed=false}
    function c:IsBusy() return self.Phase~="Idle" end
    function c:Request() self.Requested=true end
    function c:OnEvent(kind,payload)
        if not self.Context then return end
        if kind=="State" and type(payload)=="table" then
            if not self.RunId or payload.Id==self.RunId then self.Data=payload end
        elseif kind=="Result" and type(payload)=="table" then
            if not self.RunId or not payload.Id or payload.Id==self.RunId then self.Result=payload end
        elseif kind=="Notice" or kind=="ReturnFailed" then
            io.log("Trial: "..tostring(payload or kind))
        end
    end
    function c:Cancel(resume)
        self.Requested=false
        if not self.Context then return end
        self.Resume=resume==true
        if self.Phase~="Returning" and self.Phase~="Restoring" then
            self.Phase="Returning"; self.Deadline=nil; self.NextRequest=0
            io.pause()
        end
    end
    function c:Shutdown()
        if self.Context then io.exit(self.Context,self.Result~=nil) end
        self.Closed=true
    end
    function c:Step(v)
        if self.Closed then return end
        local now=v.Clock
        local inside=v.Active~=nil or v.InLobby==true
        if self.Phase=="Idle" then
            if not v.Enabled and not self.Requested then self.Status="Desligado";return end
            if v.OtherEvent or v.Loading or v.Dead then self.Status="Aguardando personagem / outro evento";return end
            local last=v.LastStarted
            local recent=last and v.Time>=last and v.Time-last<v.Grace
            local nextAt=v.NextAt
            local due=nextAt and v.Time>=nextAt-v.Lead and v.Time<=nextAt+v.Grace
            local cycle=recent and last or nextAt
            if not inside and not self.Requested and (not (recent or due) or cycle==self.Attempted or now<(self.RetryAt or 0)) then
                self.Status="Proxima trial em "..tostring(math.max(0,math.ceil((nextAt or v.Time)-v.Time))).."s"
                return
            end
            local context=io.capture()
            if not context then self.Status="Aguardando posicao de retorno";return end
            self.Context=context; self.Result=nil; self.Data=nil; self.RunId=v.Active
            self.PendingCycle=cycle; self.Resume=true; self.Requested=false
            if inside then self.Attempted=cycle end
            self.Phase=inside and (v.Active and "Running" or "Lobby") or "Joining"
            self.Deadline=now+45; self.NextRequest=0; self.EmptySince=nil; self.WaitingStar=false
            io.pause();io.log("Trial: farm pausado; retorno salvo na ilha "..tostring(context.World))
        end
        if self.Phase=="Joining" then
            if inside then
                self.Attempted=self.PendingCycle or self.Attempted
                self.Phase=v.Active and "Running" or "Lobby";self.EmptySince=nil;self.WaitingStar=false
            elseif now>=self.Deadline then
                io.log("Trial: entrada nao confirmada; restaurando farm")
                self.RetryAt=now+5
                self.Phase="Returning";self.Deadline=nil;self.NextRequest=0;self.WaitingStar=false
            elseif v.StarRolling then
                self.Status="Finalizando abertura de estrela antes da trial"
                self.WaitingStar=true
                if now>=self.NextRequest then
                    self.NextRequest=now+1
                    if io.clearStar then io.clearStar() end
                end
            else
                self.Status="Entrando na trial"
                if self.WaitingStar then self.WaitingStar=false; self.NextRequest=0 end
                if now>=self.NextRequest then self.NextRequest=now+2;io.enter() end
            end
        end
        if self.Phase=="Lobby" then
            self.Status="No lobby, aguardando inicio"
            if v.Active then
                self.RunId=v.Active;self.Phase="Running";self.Attempted=v.LastStarted or self.Attempted
                io.log("Trial iniciada: "..tostring(v.Active))
            elseif not inside then
                self.EmptySince=self.EmptySince or now
                if now-self.EmptySince>=2 then self.Phase="Returning";self.Deadline=nil;self.NextRequest=0 end
            else self.EmptySince=nil end
        end
        if self.Phase=="Running" then
            self.RunId=self.RunId or v.Active
            if self.Result or not inside then
                self.Phase="Returning";self.Deadline=nil;self.NextRequest=0
                self.ResultAt=now
                io.pause()
                io.log("Trial encerrada"..(self.Result and (self.Result.Success and ": vitoria" or ": derrota")or ""))
            elseif v.Dead or v.Loading then self.Status="Trial: aguardando personagem"
            else
                local room=v.Room or (self.Data and self.Data.Room) or 0
                self.Status=io.combat(v,self.Data) or ("Trial, sala "..tostring(room))
            end
        end
        if self.Phase=="Returning" then
            self.Status="Voltando ao farm anterior"
            self.Deadline=self.Deadline or now+60
            if not inside and v.World==self.Context.World and not v.Loading then
                self.Phase="Restoring";self.RestoreAt=now+1;self.StableAt=nil;self.NextRequest=0
            elseif now>=self.NextRequest and (not self.ResultAt or now-self.ResultAt>=2) then
                self.NextRequest=now+4;io.exit(self.Context,self.Result~=nil)
            end
            if now>=self.Deadline and self.Phase=="Returning" then
                self.Status="Retorno nao confirmado; farm permanece pausado"
                if not self.ReturnWarning then self.ReturnWarning=true;io.log(self.Status) end
            end
        end
        if self.Phase=="Restoring" then
            self.Status="Restaurando posicao e farm"
            if inside or v.World~=self.Context.World then
                self.Phase="Returning";self.NextRequest=0;self.Deadline=nil;return
            end
            if v.Dead or v.Loading or now<self.RestoreAt then return end
            if io.atOrigin(self.Context) then
                self.StableAt=self.StableAt or now
                if now-self.StableAt>=1 then
                    local context=self.Context
                    self.Context=nil;self.Phase="Idle";self.RunId=nil;self.Data=nil;self.Result=nil
                    self.ReturnWarning=nil;self.ResultAt=nil;self.EmptySince=nil
                    io.resume(context,self.Resume)
                    self.Status=self.Resume and "Farm anterior retomado" or "Parado pelo usuario"
                end
            elseif now>=self.NextRequest then
                self.StableAt=nil;self.NextRequest=now+1;io.restore(self.Context)
            end
        end
    end
    return c
end
-- END TRIAL CONTROLLER

-- BEGIN RIFT CONTROLLER
local function formatDuration(seconds)
    local s = math.max(0, math.ceil(tonumber(seconds) or 0))
    local h = math.floor(s / 3600)
    local m = math.floor((s % 3600) / 60)
    local r = s % 60
    if h > 0 then
        return string.format("%dh %02dm %02ds", h, m, r)
    elseif m > 0 then
        return string.format("%dm %02ds", m, r)
    end
    return tostring(r) .. "s"
end

local function createRiftController(io)
    local c: any = {Phase="Idle", Status="Desligado", Context=nil, Result=nil,
        Attempted=nil, NextRequest=0, Requested=false, Resume=true, RunId=nil,
        RiftWorld=nil, Closed=false, JoinError=nil}
    function c:IsBusy() return self.Phase~="Idle" end
    function c:Request() self.Requested=true end
    function c:OnAction(kind, ok, message, id)
        if not self.Context then return end
        if kind == "JoinResult" and (not id or not self.RunId or id == self.RunId) then
            if ok then
                self.JoinError = nil
                io.log("Rift: entrada confirmada.")
            else
                self.JoinError = tostring(message or "Entrada recusada")
                io.log("Rift: " .. self.JoinError)
            end
        elseif kind == "LeaveResult" and (not id or not self.RunId or id == self.RunId) then
            if ok then io.log("Rift: saida confirmada.") end
        end
    end
    function c:OnResult(payload)
        if type(payload) ~= "table" then return end
        if not self.Context then return end
        if self.RunId and payload.Id and payload.Id ~= self.RunId then return end
        self.Result = payload
    end
    function c:Cancel(resume)
        self.Requested = false
        if not self.Context then return end
        self.Resume = resume == true
        if self.Phase ~= "Returning" and self.Phase ~= "Restoring" then
            self.Phase = "Returning"; self.Deadline = nil; self.NextRequest = 0
            io.pause()
        end
    end
    function c:Shutdown()
        if self.Context then io.exit(self.Context, self.RiftWorld, self.RunId, self.Result ~= nil) end
        self.Closed = true
    end
    function c:Step(v)
        if self.Closed then return end
        local now = v.Clock
        local inside = v.Active ~= nil and v.Active ~= ""
        local portalOpen = v.ServerState == "FORMING" and type(v.RiftId) == "string" and v.RiftId ~= ""
            and v.Time < (v.PortalClosesAt or 0)
        if self.Phase == "Idle" then
            if not v.Enabled and not self.Requested then self.Status = "Desligado"; return end
            if v.OtherEvent or v.Loading or v.Dead or v.RewardInProgress then
                if v.RewardInProgress and io.dismissReward then io.dismissReward(now) end
                self.Status = v.RewardInProgress and "Fechando recompensa do Rift" or "Aguardando personagem / outro evento"
                return
            end
            if not inside then
                if not portalOpen then
                    if self.Requested then
                        self.Requested = false
                        io.log("Rift: nenhum portal aberto no momento.")
                    end
                    local nextIn = (v.NextAt or v.Time) - v.Time
                    local worldLabel = v.RiftWorldName and (" (" .. tostring(v.RiftWorldName) .. ")") or ""
                    self.Status = "Proximo Rift em " .. formatDuration(nextIn) .. worldLabel
                    return
                end
                if not self.Requested and v.RiftId == self.Attempted then
                    self.Status = "Rift atual ja finalizado; aguardando proximo"
                    return
                end
                if not self.Requested and not v.WorldAllowed then
                    self.Status = "Rift em " .. tostring(v.RiftWorldName or v.RiftWorld) .. " (filtrado)"
                    return
                end
                if (v.UnlockedWorld or 1) < (v.RiftWorld or 1) then
                    if self.Requested then
                        self.Requested = false
                        io.log("Rift: ilha " .. tostring(v.RiftWorldName or v.RiftWorld) .. " ainda bloqueada.")
                    end
                    self.Status = "Ilha do Rift bloqueada (" .. tostring(v.RiftWorldName or v.RiftWorld) .. ")"
                    return
                end
            end
            local context = io.capture()
            if not context then self.Status = "Aguardando posicao de retorno"; return end
            self.Context = context; self.Result = nil; self.JoinError = nil
            self.RunId = inside and v.Active or v.RiftId
            self.RiftWorld = v.RiftWorld or context.World
            self.Attempted = self.RunId; self.Resume = true; self.Requested = false
            self.Deadline = now + 30; self.NextRequest = 0; self.EmptySince = nil
            self.ReturnWarning = nil; self.ResultAt = nil
            if inside then
                if v.ServerState == "FORMING" then self.Phase = "Lobby"
                elseif v.ServerState == "PREPARING" then self.Phase = "Preparing"
                else self.Phase = "Running" end
            elseif v.World ~= self.RiftWorld then
                self.Phase = "Traveling"
            else
                self.Phase = "Joining"
            end
            io.pause()
            io.log("Rift: farm pausado; retorno salvo na ilha " .. tostring(context.World))
        end
        if self.Phase == "Traveling" then
            self.Status = "Viajando para " .. tostring(v.RiftWorldName or ("Ilha " .. tostring(self.RiftWorld)))
            if inside then
                self.Phase = v.ServerState == "FORMING" and "Lobby" or "Running"; self.EmptySince = nil
            elseif not portalOpen then
                io.log("Rift: portal fechou durante a viagem; restaurando farm")
                self.Phase = "Returning"; self.Deadline = nil; self.NextRequest = 0
            elseif v.World == self.RiftWorld and not v.Loading then
                self.Phase = "Joining"; self.Deadline = now + 25; self.NextRequest = 0
            elseif now >= self.Deadline then
                io.log("Rift: viagem nao confirmada; restaurando farm")
                self.Phase = "Returning"; self.Deadline = nil; self.NextRequest = 0
            elseif now >= self.NextRequest then
                self.NextRequest = now + 4
                io.travel(self.RiftWorld)
            end
        end
        if self.Phase == "Joining" then
            self.Status = "Entrando no portal do Rift"
            if inside then
                self.RunId = v.Active
                self.Phase = v.ServerState == "FORMING" and "Lobby" or "Running"
                self.EmptySince = nil
                io.log("Rift: dentro da arena (" .. tostring(v.RiftWorldName or self.RiftWorld) .. ")")
            elseif not portalOpen then
                io.log("Rift: portal fechou antes da entrada; restaurando farm")
                self.Phase = "Returning"; self.Deadline = nil; self.NextRequest = 0
            elseif v.World ~= self.RiftWorld then
                self.Phase = "Traveling"; self.Deadline = now + 25; self.NextRequest = 0
            elseif now >= self.Deadline then
                io.log("Rift: entrada nao confirmada; restaurando farm")
                self.Phase = "Returning"; self.Deadline = nil; self.NextRequest = 0
            elseif now >= self.NextRequest then
                self.NextRequest = now + 3
                io.enter(self.RiftWorld, self.RunId)
            end
        end
        if self.Phase == "Lobby" then
            local rem = math.max(0, math.ceil((v.PortalClosesAt or v.Time) - v.Time))
            self.Status = "No Rift, aguardando inicio (" .. formatDuration(rem) .. ")"
            if v.ServerState == "ACTIVE" then
                self.Phase = "Running"
                io.log("Rift iniciado: " .. tostring(v.BossName or self.RunId))
            elseif v.ServerState == "PREPARING" then
                self.Phase = "Preparing"
            elseif not inside then
                self.EmptySince = self.EmptySince or now
                if now - self.EmptySince >= 2 then
                    self.Phase = "Returning"; self.Deadline = nil; self.NextRequest = 0
                end
            else
                self.EmptySince = nil
            end
        end
        if self.Phase == "Preparing" then
            self.Status = "Rift preparando inimigos..."
            if self.Result or (not inside and v.ServerState == "WAITING") then
                self.Phase = "Returning"; self.Deadline = nil; self.NextRequest = 0; self.ResultAt = now
                io.pause()
            elseif v.ServerState == "ACTIVE" then
                self.Phase = "Running"
                io.log("Rift ativo: combatendo " .. tostring(v.BossName or "Boss"))
            elseif not inside then
                self.EmptySince = self.EmptySince or now
                if now - self.EmptySince >= 2 then
                    self.Phase = "Returning"; self.Deadline = nil; self.NextRequest = 0
                end
            else
                self.EmptySince = nil
            end
        end
        if self.Phase == "Running" then
            self.RunId = self.RunId or v.Active
            if self.Result or not inside or v.ServerState == "WAITING" then
                self.Phase = "Returning"; self.Deadline = nil; self.NextRequest = 0
                self.ResultAt = now
                io.pause()
                if self.Result then
                    local summary = self.Result.Success and "vitoria" or "derrota"
                    if self.Result.Success and self.Result.Amount then
                        summary = summary .. " (+" .. tostring(self.Result.Amount) .. " " .. tostring(self.Result.Item or "crystals") .. ")"
                    end
                    if self.Result.Fighter and self.Result.Fighter.Name then
                        summary = summary .. " | Drop: " .. tostring(self.Result.Fighter.Name) .. (self.Result.Fighter.Shiny and " SHINY" or "")
                    end
                    io.log("Rift encerrado: " .. summary)
                else
                    io.log("Rift encerrado")
                end
            elseif v.Dead or v.Loading then
                self.Status = "Rift: aguardando personagem"
            else
                self.Status = io.combat(v) or ("Rift: " .. tostring(v.BossName or "combatendo"))
            end
        end
        if self.Phase == "Returning" then
            self.Deadline = self.Deadline or now + 60
            if v.RewardInProgress then
                self.Status = "Fechando tela de recompensa do Rift"
                if io.dismissReward then io.dismissReward(now) end
                return
            end
            self.Status = "Voltando ao farm anterior"
            if not inside and v.World == self.Context.World and not v.Loading then
                self.Phase = "Restoring"; self.RestoreAt = now + 1; self.StableAt = nil; self.NextRequest = 0
            elseif now >= self.NextRequest and (not self.ResultAt or now - self.ResultAt >= 2) then
                self.NextRequest = now + 4
                io.exit(self.Context, self.RiftWorld, self.RunId, self.Result ~= nil)
            end
            if now >= self.Deadline and self.Phase == "Returning" then
                self.Status = "Retorno nao confirmado; farm permanece pausado"
                if not self.ReturnWarning then self.ReturnWarning = true; io.log(self.Status) end
            end
        end
        if self.Phase == "Restoring" then
            self.Status = "Restaurando posicao e farm"
            if inside or v.World ~= self.Context.World then
                self.Phase = "Returning"; self.NextRequest = 0; self.Deadline = nil; return
            end
            if v.Dead or v.Loading or v.RewardInProgress or now < self.RestoreAt then return end
            if io.atOrigin(self.Context) then
                self.StableAt = self.StableAt or now
                if now - self.StableAt >= 1 then
                    local context = self.Context
                    self.Context = nil; self.Phase = "Idle"; self.RunId = nil; self.RiftWorld = nil
                    self.Result = nil; self.ReturnWarning = nil; self.ResultAt = nil
                    self.EmptySince = nil; self.JoinError = nil
                    io.resume(context, self.Resume)
                    self.Status = self.Resume and "Farm anterior retomado" or "Parado pelo usuario"
                end
            elseif now >= self.NextRequest then
                self.StableAt = nil; self.NextRequest = now + 1; io.restore(self.Context)
            end
        end
    end
    return c
end
-- END RIFT CONTROLLER

-- BEGIN CASTLE CONTROLLER
local function createCastleController(io)
    local c: any = {Phase = "Idle", Status = "Desligado", Context = nil, Data = nil,
        Attempted = nil, PendingCycle = nil, RetryAt = 0, NextRequest = 0, Requested = false,
        Resume = true, RunId = nil, Closed = false, LastCardSerial = nil, WaitingStar = false,
        PositionedInRing = false, RingGraceEnd = nil}
    function c:IsBusy() return self.Phase ~= "Idle" end
    function c:Request() self.Requested = true end
    function c:OnEvent(kind, payload)
        if kind == "Hide" then
            self.Data = nil
            return
        elseif kind == "Notice" and type(payload) == "table" and payload.Reason then
            io.log("Castle: " .. tostring(payload.Reason))
            return
        elseif kind == "TapeDemonRoll" and type(payload) == "table" then
            if payload.Fighter and payload.Fighter.Name then
                io.log("Castle Drop: " .. tostring(payload.Fighter.Name) .. (payload.Fighter.Shiny and " SHINY" or ""))
            end
            return
        end
        if type(payload) == "table" and payload.Id then
            if not self.RunId or payload.Id == self.RunId then
                self.Data = payload
            end
        end
    end
    function c:Cancel(resume)
        self.Requested = false
        if not self.Context then return end
        self.Resume = resume == true
        if self.Phase ~= "Returning" and self.Phase ~= "Restoring" then
            self.Phase = "Returning"; self.Deadline = nil; self.NextRequest = 0
            io.pause()
        end
    end
    function c:Shutdown()
        if self.Context then io.exit(self.Context, self.RunId) end
        self.Closed = true
    end
    function c:Step(v)
        if self.Closed then return end
        local now = v.Clock
        local inside = v.Active ~= nil and v.Active ~= ""
        local startsAt = tonumber(v.StartsAt) or 0
        local countdownOpen = startsAt > 0 and v.Time < startsAt + 12
        local due = countdownOpen and v.Time >= startsAt - v.Lead
        if self.Phase == "Idle" then
            if not v.Enabled and not self.Requested then self.Status = "Desligado"; return end
            if v.OtherEvent or v.Loading or v.Dead then
                self.Status = "Aguardando personagem / outro evento"
                return
            end
            if not inside then
                if not countdownOpen then
                    if self.Requested then
                        self.Requested = false
                        io.log("Castle: entrada do Castelo Infinito nao esta aberta agora (abre toda hora no minuto :20).")
                    end
                    self.Status = "Aguardando abertura (minuto :" .. string.format("%02d", v.StartMinute or 20) .. ")"
                    return
                end
                if not self.Requested and (not due or startsAt == self.Attempted or now < (self.RetryAt or 0)) then
                    local rem = math.max(0, math.ceil(startsAt - v.Time))
                    self.Status = startsAt == self.Attempted and "Castelo atual ja finalizado; aguardando proximo"
                        or ("Entrada do Castelo aberta (" .. formatDuration(rem) .. ")")
                    return
                end
                if (v.UnlockedWorld or 1) < (v.IslandWorld or 5) then
                    if self.Requested then
                        self.Requested = false
                        io.log("Castle: desbloqueie a ilha " .. tostring(v.IslandWorld or 5) .. " (Fun District) primeiro.")
                    end
                    self.Status = "Requer Ilha " .. tostring(v.IslandWorld or 5) .. " desbloqueada"
                    return
                end
            end
            local context = io.capture()
            if not context then self.Status = "Aguardando posicao de retorno"; return end
            self.Context = context; self.Data = nil; self.LastCardSerial = nil
            self.RunId = inside and v.Active or nil
            self.PendingCycle = startsAt > 0 and startsAt or nil
            if inside then self.Attempted = self.PendingCycle or self.Attempted end
            self.Resume = true; self.Requested = false; self.WaitingStar = false
            self.PositionedInRing = false; self.RingGraceEnd = nil
            self.Deadline = now + 45; self.NextRequest = 0; self.EmptySince = nil
            self.ReturnWarning = nil; self.ResultAt = nil
            if io.resetArena then io.resetArena() end
            if inside then
                self.Phase = "Running"
                io.sync()
            elseif v.World ~= (v.IslandWorld or 5) or v.InShop then
                self.Phase = "Traveling"
            else
                self.Phase = "WaitingRing"
                self.Deadline = math.max(now + 45, now + math.max(0, startsAt - v.Time) + 35)
            end
            io.pause()
            io.log("Castle: farm pausado; retorno salvo na ilha " .. tostring(context.World))
        end
        if self.Phase == "Traveling" then
            if inside then
                self.RunId = v.Active
                self.Attempted = self.PendingCycle or self.Attempted
                self.Phase = "Running"; self.EmptySince = nil; self.WaitingStar = false
                if io.resetArena then io.resetArena() end
                io.sync()
                io.log("Castle iniciado: " .. tostring(v.Active))
            elseif not countdownOpen and not v.Blackout then
                io.log("Castle: contagem encerrou durante a viagem; restaurando farm")
                self.Phase = "Returning"; self.Deadline = nil; self.NextRequest = 0
            elseif v.StarRolling then
                self.Status = "Finalizando estrela antes do Castelo"
                self.WaitingStar = true
                if now >= self.NextRequest then
                    self.NextRequest = now + 1
                    if io.clearStar then io.clearStar() end
                end
            elseif v.World == (v.IslandWorld or 5) and not v.InShop and not v.Loading then
                self.Phase = "WaitingRing"; self.NextRequest = 0; self.WaitingStar = false
                self.PositionedInRing = false; self.RingGraceEnd = nil
                self.Deadline = math.max(now + 45, now + math.max(0, startsAt - v.Time) + 35)
            elseif now >= self.Deadline then
                io.log("Castle: viagem nao confirmada; restaurando farm")
                self.RetryAt = now + 5
                self.Phase = "Returning"; self.Deadline = nil; self.NextRequest = 0
            else
                self.Status = "Viajando para Ilha " .. tostring(v.IslandWorld or 5) .. " (Castelo)"
                if self.WaitingStar then self.WaitingStar = false; self.NextRequest = 0 end
                if now >= self.NextRequest then
                    self.NextRequest = now + 3
                    io.travel(v.IslandWorld or 5)
                end
            end
        end
        if self.Phase == "WaitingRing" then
            local rem = math.max(0, math.ceil(startsAt - v.Time))
            self.Status = v.Blackout and "Teleportando para o Castelo Infinito..."
                or ("No circulo do Castelo (" .. formatDuration(rem) .. ")")
            if inside then
                self.RunId = v.Active
                self.Attempted = self.PendingCycle or self.Attempted
                self.Phase = "Running"; self.EmptySince = nil; self.RingGraceEnd = nil
                if io.resetArena then io.resetArena() end
                io.sync()
                io.log("Castle iniciado: " .. tostring(v.Active))
            elseif v.Blackout or v.InShop then
                -- Server is playing the chord / teleporting into Infinity Castle; never touch CFrame here.
                self.RingGraceEnd = self.RingGraceEnd or (now + 30)
                if now >= self.RingGraceEnd then
                    io.log("Castle: carregamento excedeu o limite; restaurando farm")
                    self.RetryAt = now + 5
                    self.Phase = "Returning"; self.Deadline = nil; self.NextRequest = 0
                end
            elseif v.World ~= (v.IslandWorld or 5) then
                self.Phase = "Traveling"; self.Deadline = now + 30; self.NextRequest = 0
            elseif not countdownOpen then
                self.RingGraceEnd = self.RingGraceEnd or (now + 15)
                if now >= self.RingGraceEnd then
                    io.log("Castle: entrada nao confirmada; restaurando farm")
                    self.RetryAt = now + 5
                    self.Phase = "Returning"; self.Deadline = nil; self.NextRequest = 0
                end
            elseif now >= self.Deadline then
                io.log("Castle: tempo limite no circulo atingido; restaurando farm")
                self.RetryAt = now + 5
                self.Phase = "Returning"; self.Deadline = nil; self.NextRequest = 0
            else
                self.RingGraceEnd = nil
                -- Only position inside the ring while safely before the chord (> 3s left), never during teleport.
                if (startsAt - v.Time) > 3 and now >= self.NextRequest then
                    self.NextRequest = now + 2
                    if not self.PositionedInRing or not io.inRing() then
                        io.standInRing()
                        self.PositionedInRing = true
                    end
                end
            end
        end
        if self.Phase == "Running" then
            self.RunId = self.RunId or v.Active
            local data = self.Data
            local serverPhase = (data and data.Phase) or v.CastlePhase
            local completed = (data and tonumber(data.Completed)) or 0
            local runOver = serverPhase == "OVER"
            if not inside and not runOver then
                self.EmptySince = self.EmptySince or now
            else
                self.EmptySince = nil
            end
            local leftCastle = runOver or (self.EmptySince ~= nil and now - self.EmptySince >= 2)
            local reachedGoal = v.MaxWave > 0 and completed >= v.MaxWave and serverPhase ~= "ACTIVE"
            if leftCastle or reachedGoal then
                self.Deadline = nil; self.NextRequest = 0; self.ResultAt = now
                io.pause()
                if reachedGoal then
                    io.log("Castle: meta de " .. tostring(v.MaxWave) .. " waves atingida; saindo.")
                elseif data then
                    io.log("Castle encerrado: Wave " .. tostring(data.Wave or 0)
                        .. " | Completas: " .. tostring(completed)
                        .. " | Coins: " .. tostring(data.Coins or 0))
                else
                    io.log("Castle encerrado")
                end
                self.Phase = v.AutoReturn and "Returning" or "ToShop"
            elseif v.Dead or v.Loading or v.Blackout then
                self.Status = "Castle: aguardando arena / personagem"
            elseif serverPhase == "CHOOSING" and data and type(data.Offer) == "table" then
                self.Status = "Wave " .. tostring(data.Wave or 0) .. ": escolhendo carta"
                if data.Serial ~= self.LastCardSerial then
                    local picked = io.pickCard(data)
                    if picked then
                        self.LastCardSerial = data.Serial
                        self.Status = "Carta escolhida: " .. tostring(picked)
                    end
                end
            elseif serverPhase == "ACTIVE" then
                self.Status = io.combat(v, data) or ("Castle Wave " .. tostring(data and data.Wave or 1))
            else
                self.Status = "Castle: aguardando wave (" .. tostring(serverPhase or "inicio") .. ")"
            end
        end
        if self.Phase == "ToShop" then
            self.Status = "Indo para a Loja do Castelo"
            self.Deadline = self.Deadline or now + 30
            if not inside then
                local context = self.Context
                self.Context = nil; self.Phase = "Idle"; self.RunId = nil; self.Data = nil
                self.ReturnWarning = nil; self.ResultAt = nil; self.EmptySince = nil
                self.LastCardSerial = nil; self.RingGraceEnd = nil; self.PositionedInRing = false
                if io.stayInShop then io.stayInShop(context) end
                self.Status = "Na Loja do Castelo (retorno automatico desligado)"
            elseif now >= self.NextRequest and (not self.ResultAt or now - self.ResultAt >= 1.5) then
                self.NextRequest = now + 2.5
                if io.leaveToShop then io.leaveToShop(self.RunId) end
            end
            if now >= self.Deadline and self.Phase == "ToShop" then
                self.Phase = "Idle"; self.Context = nil
                self.Status = "Saida para loja nao confirmada"
            end
        end
        if self.Phase == "Returning" then
            self.Status = "Voltando do Castelo ao farm anterior"
            self.Deadline = self.Deadline or now + 60
            if not inside and not v.InShop and v.World == self.Context.World and not v.Loading then
                self.Phase = "Restoring"; self.RestoreAt = now + 1; self.StableAt = nil; self.NextRequest = 0
            elseif now >= self.NextRequest and (not self.ResultAt or now - self.ResultAt >= 1.5) then
                self.NextRequest = now + 3
                io.exit(self.Context, self.RunId)
            end
            if now >= self.Deadline and self.Phase == "Returning" then
                self.Status = "Retorno do Castelo nao confirmado; farm pausado"
                if not self.ReturnWarning then self.ReturnWarning = true; io.log(self.Status) end
            end
        end
        if self.Phase == "Restoring" then
            self.Status = "Restaurando posicao e farm"
            if inside or v.InShop or v.World ~= self.Context.World then
                self.Phase = "Returning"; self.NextRequest = 0; self.Deadline = nil; return
            end
            if v.Dead or v.Loading or now < self.RestoreAt then return end
            if io.atOrigin(self.Context) then
                self.StableAt = self.StableAt or now
                if now - self.StableAt >= 1 then
                    local context = self.Context
                    self.Context = nil; self.Phase = "Idle"; self.RunId = nil; self.Data = nil
                    self.ReturnWarning = nil; self.ResultAt = nil; self.EmptySince = nil
                    self.LastCardSerial = nil; self.RingGraceEnd = nil; self.PositionedInRing = false
                    io.resume(context, self.Resume)
                    self.Status = self.Resume and "Farm anterior retomado" or "Parado pelo usuario"
                end
            elseif now >= self.NextRequest then
                self.StableAt = nil; self.NextRequest = now + 1; io.restore(self.Context)
            end
        end
    end
    return c
end
-- END CASTLE CONTROLLER

local home = window:CreateTab({name = "Inicio"})
local status = home:CreateText({name = "Sessao ao vivo", text = "Carregando..."})
local activity = home:CreateText({name = "Atividade", text = ""})
local logLines = {}
local log = {}
function log:Append(line)
    setthreadidentity(8)
    table.insert(logLines, tostring(line))
    if #logLines > 12 then table.remove(logLines, 1) end
    activity:Set(table.concat(logLines, "\n"))
end
function log:Get() return table.concat(logLines, "\n") end
hub.Log = log
button(home, "PARAR TODAS AS AUTOMACOES", stopAll)
button(home, "Atualizar dados", function()
    task.spawn(function()
        local ok, data = pcall(function() return remotes.GetSnapshot:InvokeServer() end)
        if ok and hub.Alive then snapshot = data; hub.Snapshot = data; notify("Dados atualizados") end
    end)
end)
home:CreateKeybind({name = "Parada de emergencia", value = Enum.KeyCode.F8, callback = stopAll})
home:CreateKeybind({name = "Mostrar / esconder menu", value = Enum.KeyCode.RightControl,
    callback = function() window:ToggleHide() end})

local farmTab = window:CreateTab({name = "Autofarm"})
toggle(farmTab, "Auto Attack", "autoAttack", "Ataca qualquer inimigo vivo ao alcance, sem mover voce. Troca de alvo apos a derrota; substitui o autofarm.")
toggle(farmTab, "Ativar autofarm", "farm", "Seleciona inimigos vivos da ilha atual e envia seus brawlers.")
toggle(farmTab, "Clique de dano automatico", "click", "Ate 6 cliques/s; funciona com o alvo de combate selecionado.")
slider(farmTab, "Cliques por segundo", "cps", 1, 6)
dropdown(farmTab, "Escolha de alvo", "mode", {"Menor vida", "Mais proximo", "Melhor Yen por vida"})
local enemyDropdown = dropdown(farmTab, "Inimigo especifico", "enemy", {"Todos"})
dropdown(farmTab, "Filtro de chefes", "bosses", {"Todos", "Sem chefes", "Apenas chefes"})
toggle(farmTab, "Aproximar automaticamente", "approach", "Posiciona perto do alvo quando fora do alcance.")
slider(farmTab, "Raio de busca (studs)", "radius", 50, 1500, 25)
slider(farmTab, "Distancia do inimigo", "distance", 5, 30)
toggle(farmTab, "Priorizar objetivos da missao", "questPriority", "Escolhe a categoria que ainda falta na missao atual.")
nativeSetting(farmTab, "Enviar todos os brawlers", "SendAllFighters")
nativeSetting(farmTab, "Desativar retirada ao clicar no alvo", "DisableCursorRetreat")
button(farmTab, "Recuar brawlers", function() hub.Target = nil; send("Retreat") end)
local function refreshEnemies()
    local names, seen = {"Todos"}, {}
    local folder = workspace:FindFirstChild("LiveNPCs")
    if folder then
        for _, n in ipairs(folder:GetChildren()) do
            if n:GetAttribute("WorldIndex") == (player:GetAttribute("CurrentWorld") or 1) and not seen[n.Name] then
                seen[n.Name] = true; table.insert(names, n.Name)
            end
        end
    end
    table.sort(names, function(a, b) if a == "Todos" then return true elseif b == "Todos" then return false else return a < b end end)
    enemyDropdown:Refresh(names)
end
button(farmTab, "Atualizar lista de inimigos", refreshEnemies)
refreshEnemies()

local trialTab = window:CreateTab({name = "Auto Trial"})
toggle(trialTab, "Entrar e fazer trial automaticamente", "autoTrial", "Pausa o farm perto da abertura, combate e avanca nas salas; depois volta a ilha e posicao anteriores.")
slider(trialTab, "Antecedencia para entrar no lobby (s)", "trialLead", 3, 60, 1)
toggle(trialTab, "Cliques de dano durante a trial", "trialClick", "Usa o limite de cliques por segundo da aba Autofarm.")
local trialText = trialTab:CreateText({name = "Trial ao vivo", text = "Desligado"})
button(trialTab, "Entrar no lobby agora", function() if hub.Trial then hub.Trial:Request() end end,
    "Entra imediatamente e aguarda a proxima abertura. O farm fica pausado enquanto estiver no lobby.")
button(trialTab, "Sair da trial e retomar farm", function()
    options.autoTrial=false;hub.Controls.autoTrial:Set(false,true)
    if hub.Trial then hub.Trial:Cancel(true) end
end)
trialTab:CreateText({name = "Retorno automatico", text = "As opcoes do farm e auto open ficam preservadas. Ao terminar ou perder, a automacao confirma a saida, volta a ilha e a posicao salvas e retoma o que estava ligado. F8 cancela a retomada. A vitoria depende do dano da equipe."})

local riftTab = window:CreateTab({name = "Auto Rift"})
local riftWorldOptions, riftWorldIdByLabel = {}, {}
for _, def in ipairs(riftConfig.Definitions or {}) do
    if type(def) == "table" and def.World then
        local label = tostring(def.World) .. " - " .. tostring(def.WorldName or ("Ilha " .. tostring(def.World)))
        table.insert(riftWorldOptions, label)
        riftWorldIdByLabel[label] = def.World
    end
end
options.riftWorlds = table.clone(riftWorldOptions)
toggle(riftTab, "Entrar e fazer rift automaticamente", "autoRift", "Pausa o farm quando um Rift abre, viaja ate a ilha, entra pelo portal, combate e retorna a ilha e posicao anteriores.")
hub.Controls.riftWorlds = riftTab:CreateDropdown({name = "Ilhas de Rift permitidas",
    options = riftWorldOptions, multiSelect = true, value = table.clone(riftWorldOptions),
    flag = "ABR_riftWorlds", callback = function(values)
        options.riftWorlds = table.clone(values)
    end})
dropdown(riftTab, "Prioridade de alvo no Rift", "riftPriority", {"Minions primeiro", "Boss primeiro", "Menor vida"})
toggle(riftTab, "Cliques de dano durante o Rift", "riftClick", "Usa o limite de cliques por segundo da aba Autofarm.")
local riftText = riftTab:CreateText({name = "Rift ao vivo", text = "Desligado"})
button(riftTab, "Entrar no Rift agora", function() if hub.Rift then hub.Rift:Request() end end,
    "Se houver um portal de Rift aberto, pausa o farm, viaja ate a ilha e entra imediatamente.")
button(riftTab, "Sair do Rift e retomar farm", function()
    options.autoRift = false; hub.Controls.autoRift:Set(false, true)
    if hub.Rift then hub.Rift:Cancel(true) end
end)
riftTab:CreateText({name = "Retorno automatico", text = "As opcoes do farm e auto open ficam preservadas. A automacao aguarda a tela de recompensa do Rift, volta a ilha e a posicao salvas e retoma o que estava ligado. Requer a ilha do Rift desbloqueada. F8 cancela a retomada."})

local castleTab = window:CreateTab({name = "Auto Inf Castle"})
toggle(castleTab, "Entrar e farmar Castelo Infinito automaticamente", "autoCastle", "Viaja para a Ilha 5 quando o circulo da Nanimi abre (minuto :20), combate na arena, escolhe cartas e gerencia o retorno.")
toggle(castleTab, "Retornar automaticamente ao farm apos o Castelo", "castleAutoReturn", "Desligue para permanecer na Loja do Castelo ao terminar a run e comprar itens livremente.")
slider(castleTab, "Antecedencia para ir ao circulo (s)", "castleLead", 10, 120, 5)
dropdown(castleTab, "Prioridade de alvo no Castelo", "castlePriority", {"Menor vida", "Mais proximo", "Boss primeiro", "Shield/Tank primeiro"})
dropdown(castleTab, "Escolha automatica de cartas", "castleCardMode", {"Foco em Dano", "Foco em Moedas", "Equilibrado", "Manual (nao escolher)"})
slider(castleTab, "Sair ao completar wave (0 = infinito)", "castleMaxWave", 0, 200, 5)
toggle(castleTab, "Cliques de dano durante o Castelo", "castleClick", "Usa o limite de cliques por segundo da aba Autofarm.")
local castleText = castleTab:CreateText({name = "Castelo ao vivo", text = "Desligado"})
button(castleTab, "Ir para o circulo do Castelo agora", function() if hub.Castle then hub.Castle:Request() end end,
    "Se a contagem do Castelo estiver ativa, pausa o farm, vai para a Ilha 5 e fica no circulo da Nanimi.")
button(castleTab, "Sair do Castelo / Loja e voltar ao farm", function()
    if hub.Castle and hub.Castle:IsBusy() then
        options.autoCastle = false; hub.Controls.autoCastle:Set(false, true)
        hub.Castle:Cancel(true)
    elseif hub.LastCastleReturn then
        local ctx = hub.LastCastleReturn
        hub.Castle.Context = ctx
        hub.Castle.Resume = true
        hub.Castle.Phase = "Returning"
        hub.Castle.Deadline = nil
        hub.Castle.NextRequest = 0
        log:Append("Castle: voltando da Loja para a ilha " .. tostring(ctx.World) .. "...")
    else
        notify("Nenhum farm anterior salvo. Use a aba Ilhas para viajar.")
    end
end, "Sai do Castelo ou da Loja do Castelo (pelo portal da loja) e volta para sua ilha e posicao salvas.")
castleTab:CreateText({name = "Dicas do Castelo Infinito", text = "Abre toda hora no minuto :20 na Ilha 5 (Fun District). Desligue 'Retornar automaticamente' se quiser ficar na Loja do Castelo ao terminar a run para comprar itens, e clique em 'Sair do Castelo / Loja e voltar ao farm' quando terminar."})

local openTab = window:CreateTab({name = "Auto Open"})
toggle(openTab, "Abrir estrelas automaticamente", "autoOpen", "Aguarda saldo, espaco e o fim da animacao antes da proxima abertura.")
dropdown(openTab, "Estrela", "star", starNames)
toggle(openTab, "Ir ate a estrela", "approachStar", "Mantem o personagem junto a estrela da ilha atual.")
slider(openTab, "Intervalo minimo entre aberturas (s)", "openDelay", 4, 12, 0.5)
slider(openTab, "Reserva de Yen", "reserve", 0, 100000, 100)
slider(openTab, "Limite de brawlers nesta execucao (0 = livre)", "maxOpens", 0, 1000, 1)
dropdown(openTab, "Parar ao obter", "stopRare", {"Nao parar", "Shiny", "Legendary+", "Mythical+", "Secret"})
toggle(openTab, "Pausar com inventario cheio", "pauseFull", "A opcao desligada encerra o auto open quando o inventario enche.")
button(openTab, "Ir para a estrela selecionada", function()
    local s = stars[options.star]
    local p = starPart(s)
    if not s or s.world ~= (player:GetAttribute("CurrentWorld") or 1) then notify("Viaje para a ilha da estrela primeiro."); return end
    if p then moveNear(p.Position + Vector3.new(0, 0, 7), true) else notify("Estrela nao encontrada nesta ilha.") end
end)
button(openTab, "Abrir uma vez", function() hub.ManualOpen = true end)
nativeSetting(openTab, "Ocultar flash das estrelas", "HideStarFlash")

local invTab = window:CreateTab({name = "Brawlers"})
button(invTab, "Equipar melhores agora", function() send("EquipBest") end)
toggle(invTab, "Equipar melhores automaticamente", "autoEquip", "Verifica a equipe a cada 10 segundos.")
button(invTab, "Desequipar todos", function() send("UnequipAll") end)
-- These switches use the game's native policies; they affect future rolls.
for _, rarity in ipairs({"Common", "Rare", "Epic", "Legendary", "Mythical", "Secret"}) do
    invTab:CreateToggle({name = "Travar novos " .. rarity .. " (normal)", forgetState = true,
        value = snapshot.AutoLock and snapshot.AutoLock[rarity] and snapshot.AutoLock[rarity].Normal == true,
        callback = function(v) send("SetFighterAutomation", "AutoLock", {Rarity = rarity, Variant = "Normal"}, v) end})
end
for _, rarity in ipairs({"Common", "Rare", "Epic"}) do
    invTab:CreateToggle({name = "Vender novos " .. rarity .. " (normal)", forgetState = true,
        description = "Vende automaticamente os proximos sorteados desta categoria.",
        value = snapshot.AutoSell and snapshot.AutoSell[rarity] and snapshot.AutoSell[rarity].Normal == true,
        callback = function(v) send("SetFighterAutomation", "AutoSell", {Rarity = rarity, Variant = "Normal"}, v) end})
end
button(invTab, "Travar novos shinies de todas as raridades", function()
    for _, rarity in ipairs({"Common", "Rare", "Epic", "Legendary", "Mythical", "Secret"}) do
        send("SetFighterAutomation", "AutoLock", {Rarity = rarity, Variant = "Shiny"}, true)
    end
    notify("Auto-lock de shinies solicitado.")
end)
local invConsole = invTab:CreateText({name = "Resumo da equipe", text = "Carregando..."})

-- BEGIN AUTO FUSE CONTROLLER
local function createFuseController(adapters)
    local c: any = {Pending = nil, Blocked = false, NextAt = 0, Batches = 0,
        MaterialsUsed = 0, Status = "Desligado", SyncSerial = 0, SyncInFlight = false,
        SyncOK = true, NextSyncAt = 0, RecoveryCount = 0, SyncFailures = 0}
    function c:Plan(v)
        local plan: any = {Target = nil, UIDs = {}, Materials = {}, XP = 0, Eligible = 0,
            Status = "Selecione o boneco que recebera XP"}
        if type(v.Inventory) ~= "table" then plan.Status = "Aguardando inventario"; return plan end
        local seen = {}
        for _, f in ipairs(v.Inventory) do
            if f.UID == v.TargetUID then
                if plan.Target then plan.Target = nil; plan.Status = "ID de destino ambiguo"; return plan end
                plan.Target = f
            end
        end
        if not plan.Target then return plan end
        if (tonumber(plan.Target.Level) or 1) >= v.MaxLevel then
            plan.Status = "Destino no nivel maximo"; plan.Stop = true; return plan
        end
        local rarities, shinyRarities = {}, {}
        for _, rarity in ipairs(v.Rarities or {}) do rarities[rarity] = true end
        for _, rarity in ipairs(v.ShinyRarities or {}) do shinyRarities[rarity] = true end
        if next(rarities) == nil and next(shinyRarities) == nil then
            plan.Status = "Selecione as raridades (normais ou shinies) dos materiais"
            return plan
        end
        local limit = math.clamp(math.floor(tonumber(v.BatchSize) or 20), 1, 50)
        for _, f in ipairs(v.Inventory) do
            local xp = tonumber(f.FeedXP) or 0
            local allowed = if f.Shiny then shinyRarities[f.Rarity] else rarities[f.Rarity]
            if type(f.UID) == "string" and f.UID ~= v.TargetUID and not seen[f.UID]
                and allowed and not f.Locked and not f.Equipped and not f.Starter
                and xp > 0 then
                seen[f.UID] = true
                plan.Eligible += 1
                if #plan.UIDs < limit then
                    table.insert(plan.UIDs, f.UID)
                    table.insert(plan.Materials, f)
                    plan.XP += xp
                end
            end
        end
        plan.Status = if #plan.UIDs > 0 then "Pronto para fundir" else "Aguardando materiais das raridades escolhidas"
        return plan
    end
    function c:Fail(message)
        self.Blocked = true
        self.Status = message
        adapters.pause(message)
    end
    function c:ResetAfterSync()
        self.SyncSerial += 1
        self.SyncOK = true
        self.RecoveryCount, self.SyncFailures = 0, 0
        if self.Blocked then self.Pending = nil; self.Blocked = false end
    end
    function c:RequestSync(now)
        if self.SyncInFlight or now < self.NextSyncAt then return end
        self.SyncInFlight = true
        self.NextSyncAt = now + 3
        adapters.sync(function(ok)
            self.SyncInFlight = false
            self.SyncSerial += 1
            self.SyncOK = ok == true
        end)
    end
    function c:OnResult(ok, message, data, tag)
        local pending = self.Pending
        if not pending or tag ~= "FighterFeed" then return end
        if type(data) == "table" and data.TargetUID and data.TargetUID ~= pending.TargetUID then return end
        pending.ResultSeen = true
        pending.ResultOK = ok == true
        pending.Message = tostring(message or "Fusao recusada pelo servidor")
    end
    function c:Step(v)
        if self.Pending then
            local present, target = {}, nil
            for _, f in ipairs(v.Inventory or {}) do
                present[f.UID] = true
                if f.UID == self.Pending.TargetUID then target = f end
            end
            if not target then
                if self.SyncSerial > self.Pending.SyncSerial and self.SyncOK then
                    if not self.Blocked then self:Fail("Destino ausente; selecione outro boneco") end
                else self:RequestSync(v.Clock) end
                return
            end
            local remaining = 0
            for _, uid in ipairs(self.Pending.UIDs) do if present[uid] then remaining += 1 end end
            if remaining == 0 then
                self.Batches += 1
                self.MaterialsUsed += #self.Pending.UIDs
                adapters.log("Fuse confirmado: " .. #self.Pending.UIDs .. " materiais -> " .. tostring(target.Name))
                self.Pending = nil
                self.RecoveryCount, self.SyncFailures = 0, 0
            else
                if self.Blocked then return end
                self.Status = "Aguardando confirmacao do servidor"
                if self.SyncSerial > self.Pending.SyncSerial then
                    if self.SyncOK then
                        local removed = #self.Pending.UIDs - remaining
                        if removed > 0 then
                            self.MaterialsUsed += removed
                            adapters.log("Fuse: inventario sincronizado; " .. removed .. " materiais removidos")
                        end
                        local message = self.Pending.Message
                        self.Pending = nil
                        self.RecoveryCount = if removed > 0 then 0 else self.RecoveryCount + 1
                        self.NextAt = v.Clock + math.min(8, self.RecoveryCount + 1)
                        self.Status = "Inventario sincronizado; aguardando proxima tentativa"
                        if self.RecoveryCount >= 5 then self:Fail(message or "O servidor nao aplicou a fusao apos 5 tentativas") end
                    else
                        self.Pending.SyncSerial = self.SyncSerial
                        self.SyncFailures += 1
                        if self.SyncFailures >= 3 then self:Fail("Falha de conexao ao consultar o inventario") end
                    end
                    return
                end
                if self.Pending.ResultSeen or v.Clock - self.Pending.SentAt >= 3 then
                    self.Status = "Sincronizando inventario automaticamente"
                    self:RequestSync(v.Clock)
                end
                return
            end
        end
        if self.Blocked then return end
        if not v.Enabled and not v.Manual then self.Status = "Desligado"; return end
        if v.Paused then self.Status = "Pausado durante trial / carregamento"; return end
        if v.Rolling then self.Status = "Aguardando intervalo entre as aberturas"; return end
        local plan = self:Plan(v)
        self.Status = plan.Status
        if not plan.Target then
            if v.TargetUID then adapters.pause("O destino nao esta mais no inventario") end
            return
        end
        if plan.Stop then adapters.pause(plan.Status); return end
        if #plan.UIDs == 0 or v.Clock < self.NextAt then return end
        self.Pending = {TargetUID = plan.Target.UID, UIDs = plan.UIDs, SentAt = v.Clock, SyncSerial = self.SyncSerial}
        self.NextAt = v.Clock + math.max(3, tonumber(v.Interval) or 5)
        self.Status = "Enviando " .. #plan.UIDs .. " materiais para " .. tostring(plan.Target.Name)
        adapters.send(plan.Target.UID, plan.UIDs)
    end
    return c
end
-- END AUTO FUSE CONTROLLER

local fuseTab = window:CreateTab({name = "Auto Fuse"})
local function pauseFuse(message)
    setthreadidentity(8)
    options.autoFuse = false
    hub.ManualFuse = false
    if hub.Controls.autoFuse then hub.Controls.autoFuse:Set(false, true) end
    if message then notify(message) end
end
hub.Fuse = createFuseController({
    send = function(targetUID, materialUIDs) send("Fuse", targetUID, materialUIDs) end,
    sync = function(done)
        task.spawn(function()
            local ok, data = pcall(function() return remotes.GetSnapshot:InvokeServer() end)
            if not hub.Alive then return end
            local valid = ok and type(data) == "table" and type(data.Inventory) == "table"
            if valid and (not snapshot.SnapshotVersion or not data.SnapshotVersion or data.SnapshotVersion >= snapshot.SnapshotVersion) then
                snapshot = data; hub.Snapshot = data
            end
            done(valid)
        end)
    end,
    pause = pauseFuse,
    log = function(message) log:Append(message) end,
})
local function fuseView(now, paused)
    return {Clock = now, Inventory = snapshot.Inventory, TargetUID = options.fuseTarget,
        Rarities = options.fuseRarities, ShinyRarities = options.fuseShinyRarities,
        BatchSize = options.fuseBatch, MaxLevel = config.Game.MaxFighterLevel or 70,
        Interval = options.fuseInterval, Enabled = options.autoFuse,
        Manual = hub.ManualFuse == true, Paused = paused == true,
        Rolling = player:GetAttribute("StarDropInProgress") == true or reveal.IsPlaying()}
end
hub.FuseView = fuseView
local targetUIDByLabel, targetLabelByUID = {}, {}
local syncingFuseTargets = false
local fuseTargetDropdown = fuseTab:CreateDropdown({name = "Boneco que recebera o XP",
    options = {}, placeholder = "Escolha no inventario", forgetState = true,
    callback = function(label)
        if syncingFuseTargets then return end
        local uid = targetUIDByLabel[label]
        if uid ~= options.fuseTarget then pauseFuse() end
        options.fuseTarget = uid
    end})
hub.Controls.fuseTarget = fuseTargetDropdown
hub.Controls.fuseRarities = fuseTab:CreateDropdown({name = "Raridades NORMAIS usadas como material",
    options = {"Common", "Rare", "Epic", "Legendary", "Mythical", "Secret"},
    multiSelect = true, value = {}, forgetState = true,
    callback = function(values)
        pauseFuse()
        options.fuseRarities = table.clone(values)
    end})
hub.Controls.fuseShinyRarities = fuseTab:CreateDropdown({name = "Raridades SHINY usadas como material",
    options = {"Common", "Rare", "Epic", "Legendary", "Mythical", "Secret"},
    multiSelect = true, value = {}, forgetState = true,
    callback = function(values)
        pauseFuse()
        options.fuseShinyRarities = table.clone(values)
    end})
slider(fuseTab, "Materiais por lote", "fuseBatch", 1, 50, 1)
slider(fuseTab, "Intervalo entre lotes (s)", "fuseInterval", 3, 30, 1)
toggle(fuseTab, "Ativar Auto Fuse", "autoFuse", "Consome os materiais elegiveis e transfere o XP ao destino escolhido, incluindo novos rolls.")
local fuseSummary = fuseTab:CreateText({name = "Previa da fusao", text = "Escolha o destino e as raridades."})
local fuseSignature = nil
local function refreshFuseTargets()
    local labels, byLabel, byUID = {}, {}, {}
    for _, f in ipairs(snapshot.Inventory or {}) do
        if type(f.UID) == "string" then
            local label = tostring(f.Name) .. " | " .. tostring(f.Rarity)
                .. (f.Shiny and " | SHINY" or "") .. " | " .. f.UID
            table.insert(labels, label)
            byLabel[label], byUID[f.UID] = f.UID, label
        end
    end
    table.sort(labels)
    local signature = table.concat(labels, "\n")
    if signature ~= fuseSignature then
        setthreadidentity(8)
        fuseSignature = signature
        targetUIDByLabel, targetLabelByUID = byLabel, byUID
        syncingFuseTargets = true
        fuseTargetDropdown:Refresh(labels)
        local selected = options.fuseTarget and targetLabelByUID[options.fuseTarget]
        fuseTargetDropdown:Set(selected or {}, true)
        syncingFuseTargets = false
        if options.fuseTarget and not selected then
            options.fuseTarget = nil
            pauseFuse("O destino saiu do inventario; selecione outro boneco")
        end
    end
end
local function refreshFuseSummary()
    refreshFuseTargets()
    local plan = hub.Fuse:Plan(fuseView(os.clock(), false))
    local target = plan.Target
    local lines = {"Estado: " .. hub.Fuse.Status}
    if target then
        table.insert(lines, "Destino: " .. tostring(target.Name) .. " | Lv." .. tostring(target.Level)
            .. " | XP " .. tostring(target.XP or 0) .. "/" .. tostring(target.XPNeeded or 0))
        table.insert(lines, "UID: " .. target.UID)
    end
    table.insert(lines, plan.Status)
    table.insert(lines, "Elegiveis: " .. plan.Eligible .. " | Proximo lote: " .. #plan.UIDs .. " | XP base estimado: " .. plan.XP)
    local names = {}
    for i, f in ipairs(plan.Materials) do
        if i > 8 then table.insert(names, "..."); break end
        table.insert(names, tostring(f.Name) .. " [" .. tostring(f.Rarity) .. "]" .. (f.Shiny and " SHINY" or ""))
    end
    if #names > 0 then table.insert(lines, "Materiais: " .. table.concat(names, ", ")) end
    table.insert(lines, "Lotes confirmados: " .. hub.Fuse.Batches .. " | Materiais consumidos: " .. hub.Fuse.MaterialsUsed)
    setthreadidentity(8)
    fuseSummary:Set(table.concat(lines, "\n"))
end
hub.RefreshFuse = refreshFuseSummary
button(fuseTab, "Atualizar inventario", function()
    task.spawn(function()
        local ok, data = pcall(function() return remotes.GetSnapshot:InvokeServer() end)
        if not hub.Alive then return end
        if ok and type(data) == "table" then
            if not snapshot.SnapshotVersion or not data.SnapshotVersion or data.SnapshotVersion >= snapshot.SnapshotVersion then
                snapshot = data; hub.Snapshot = data
            end
            hub.Fuse:ResetAfterSync()
            refreshFuseSummary()
        else notify("Nao foi possivel atualizar o inventario") end
    end)
end)
button(fuseTab, "Fundir um lote agora", function()
    if (hub.Trial and hub.Trial:IsBusy()) or (hub.Rift and hub.Rift:IsBusy()) or (hub.Castle and hub.Castle:IsBusy()) then notify("Aguarde a saida da trial/rift/castelo"); return end
    local plan = hub.Fuse:Plan(fuseView(os.clock(), false))
    if not plan.Target or #plan.UIDs == 0 then notify(plan.Status); return end
    hub.ManualFuse = true
end, "Consome o lote exibido na previa. O destino nunca e usado como material.")
fuseTab:CreateText({name = "Materiais protegidos", text = "Equipados, travados, o inicial e o destino nunca sao consumidos. Voce pode escolher separadamente quais raridades NORMAIS e quais raridades SHINY usar como XP (ex: shinies ate Legendary, mantendo Mythical/Secret no inventario). F8 interrompe os proximos lotes."})
refreshFuseSummary()

local questTab = window:CreateTab({name = "Missoes"})
toggle(questTab, "Aceitar missoes automaticamente", "autoQuest", "Solicita a proxima missao da ilha atual quando disponivel.")
toggle(questTab, "Coletar upgrades prontos", "autoClaim", "Resgata apenas marcos marcados como Ready pelo servidor.")
button(questTab, "Aceitar missao desta ilha", function() send("AcceptIslandQuest", player:GetAttribute("CurrentWorld") or 1) end)
button(questTab, "Ir ate o NPC de missoes", function()
    local names = {"Savior of the Universe", "The Professor", "Division Commander", "Iyou", "Fireslayer", "Dad", "Renmo", "Velocity Carriage"}
    local folder = workspace:FindFirstChild("NPC Quests")
    local npc = folder and folder:FindFirstChild(names[player:GetAttribute("CurrentWorld") or 1])
    if npc and npc:IsA("Model") then moveNear(npc:GetPivot().Position + Vector3.new(0, 0, 7), true) end
end)
local function claimReady()
    local m = snapshot.Milestones
    for id, ready in pairs(m and m.Ready or {}) do
        if ready and not (m.Unlocked and m.Unlocked[id]) then send("ClaimUpgrade", id) end
    end
end
button(questTab, "Resgatar upgrades disponiveis agora", claimReady)
local questConsole = questTab:CreateText({name = "Objetivos atuais", text = "Carregando..."})

local travelTab = window:CreateTab({name = "Ilhas"})
options.destination = worldNames[1]
dropdown(travelTab, "Destino", "destination", worldNames)
button(travelTab, "Viajar para ilha desbloqueada", function()
    local id = worldIds[options.destination]
    if id and id <= (snapshot.World or 1) then travelTo(id) else notify("Esta ilha ainda esta bloqueada.") end
end, "Usa a viagem do jogo (aproxima do portal da ilha se necessario).")
button(travelTab, "Comprar desbloqueio da ilha selecionada", function()
    local id = worldIds[options.destination]
    if not id or id <= (snapshot.World or 1) then notify("A ilha ja esta desbloqueada."); return end
    local def = islandPortals.Get(id)
    if id ~= (snapshot.World or 1) + 1 then notify("Desbloqueie a ilha anterior primeiro."); return end
    if not def or (snapshot.Yen or 0) < (def.UnlockCost or math.huge) then notify("Yen insuficiente."); return end
    send("BuyIsland", id)
end, "Ao clicar, gasta Yen do jogo pelo preco do portal. Sem compra automatica.")
button(travelTab, "Voltar a primeira ilha", function() travelTo(1) end)

local visualTab = window:CreateTab({name = "Desempenho"})
for _, spec in ipairs({
    {"Modo de desempenho", "UltraPerformanceMode"},
    {"Ocultar brawlers de outros jogadores", "HideOtherPlayersFighters"},
    {"Ocultar efeitos de outros brawlers", "HideOtherBrawlerEffects"},
    {"Ocultar meus brawlers", "HideMyFighters"},
    {"Efeitos dos meus brawlers", "MyFighterEffects"},
    {"Efeitos em HD", "HDEffects"},
    {"Ocultar numeros de dano", "HideDamageIndicator"},
    {"Musica", "Music"},
    {"Acertos criticos", "CriticalHits"},
}) do nativeSetting(visualTab, spec[1], spec[2]) end
visualTab:CreateSlider({name = "Campo de visao", range = {50, 110}, value = oldFov or 70,
    increment = 1, flag = "ABR_fov", callback = function(v)
        local c = workspace.CurrentCamera
        if c then c.FieldOfView = v end
    end})
toggle(visualTab, "Velocidade personalizada", "customWalk", "Ajuste local; o servidor pode limitar a movimentacao.")
slider(visualTab, "Velocidade", "walk", 20, 60)

local function startAntiAFK(onClosed)
    local CoreGui = game:GetService("CoreGui")
    local UserInputService = game:GetService("UserInputService")
    local VirtualUser = game:GetService("VirtualUser")
    local Config = {
        HeartbeatInterval = 120,
        ThemeColor = Color3.fromRGB(0, 170, 255),
        SuccessColor = Color3.fromRGB(75, 255, 130),
    }
    local enabled = true
    local minimized = false
    local startedAt = os.time()
    local afkConnections = {}

    local function getGuiContainer()
        if typeof(gethui) == "function" then
            return gethui()
        end
        local ok, container = pcall(function() return CoreGui end)
        return ok and container or player:WaitForChild("PlayerGui")
    end

    local function preventAFK()
        if not enabled then return end
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.zero)
        end)
    end

    local parent = getGuiContainer()
    local existing = parent:FindFirstChild("AntiAFKHUD")
    if existing then existing:Destroy() end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "AntiAFKHUD"
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.Parent = parent

    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.fromOffset(260, 82)
    mainFrame.Position = UDim2.new(1, -275, 0, 20)
    mainFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
    mainFrame.BackgroundTransparency = 0.15
    mainFrame.BorderSizePixel = 0
    mainFrame.ClipsDescendants = true
    mainFrame.Parent = screenGui

    local mainCorner = Instance.new("UICorner")
    mainCorner.CornerRadius = UDim.new(0, 10)
    mainCorner.Parent = mainFrame

    local mainStroke = Instance.new("UIStroke")
    mainStroke.Thickness = 1.2
    mainStroke.Color = Color3.fromRGB(50, 55, 70)
    mainStroke.Transparency = 0.3
    mainStroke.Parent = mainFrame

    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 28)
    header.BackgroundColor3 = Color3.fromRGB(28, 31, 40)
    header.BackgroundTransparency = 0.2
    header.BorderSizePixel = 0
    header.Active = true
    header.Parent = mainFrame

    local headerCorner = Instance.new("UICorner")
    headerCorner.CornerRadius = UDim.new(0, 10)
    headerCorner.Parent = header

    local indicator = Instance.new("Frame")
    indicator.Size = UDim2.fromOffset(8, 8)
    indicator.Position = UDim2.new(0, 12, 0.5, -4)
    indicator.BackgroundColor3 = Config.SuccessColor
    indicator.BorderSizePixel = 0
    indicator.Parent = header

    local indicatorCorner = Instance.new("UICorner")
    indicatorCorner.CornerRadius = UDim.new(1, 0)
    indicatorCorner.Parent = indicator

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -82, 1, 0)
    title.Position = UDim2.fromOffset(28, 0)
    title.BackgroundTransparency = 1
    title.Text = "Anti-AFK"
    title.Font = Enum.Font.GothamBold
    title.TextSize = 11
    title.TextColor3 = Color3.fromRGB(240, 240, 245)
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = header

    local function createHeaderButton(name, text, offset)
        local btn = Instance.new("TextButton")
        btn.Name = name
        btn.Size = UDim2.fromOffset(20, 20)
        btn.Position = UDim2.new(1, offset, 0.5, -10)
        btn.BackgroundColor3 = Color3.fromRGB(40, 45, 58)
        btn.BorderSizePixel = 0
        btn.Text = text
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 12
        btn.TextColor3 = Color3.fromRGB(235, 235, 240)
        btn.AutoButtonColor = true
        btn.Parent = header

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 4)
        corner.Parent = btn
        return btn
    end

    local minimizeButton = createHeaderButton("MinimizeButton", "-", -50)
    local closeButton = createHeaderButton("CloseButton", "X", -26)
    closeButton.TextSize = 10

    local statusLabel = Instance.new("TextLabel")
    statusLabel.Name = "Status"
    statusLabel.Size = UDim2.new(1, -20, 0, 20)
    statusLabel.Position = UDim2.fromOffset(10, 34)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Text = "Status: Ativo"
    statusLabel.Font = Enum.Font.GothamMedium
    statusLabel.TextSize = 11
    statusLabel.TextColor3 = Color3.fromRGB(210, 215, 225)
    statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    statusLabel.Parent = mainFrame

    local timeLabel = Instance.new("TextLabel")
    timeLabel.Name = "AFKTime"
    timeLabel.Size = UDim2.new(1, -20, 0, 20)
    timeLabel.Position = UDim2.fromOffset(10, 56)
    timeLabel.BackgroundTransparency = 1
    timeLabel.Text = "Tempo AFK: 00:00:00"
    timeLabel.Font = Enum.Font.Gotham
    timeLabel.TextSize = 10
    timeLabel.TextColor3 = Color3.fromRGB(150, 155, 170)
    timeLabel.TextXAlignment = Enum.TextXAlignment.Left
    timeLabel.Parent = mainFrame

    local dragging = false
    local dragStart, frameStart

    local function close(fromUI)
        if not enabled then return end
        enabled = false
        for _, connection in ipairs(afkConnections) do
            connection:Disconnect()
        end
        table.clear(afkConnections)
        if screenGui and screenGui.Parent then
            screenGui:Destroy()
        end
        if fromUI and onClosed then
            onClosed()
        end
    end

    table.insert(afkConnections, header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            frameStart = mainFrame.Position
        end
    end))

    table.insert(afkConnections, UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            mainFrame.Position = UDim2.new(
                frameStart.X.Scale,
                frameStart.X.Offset + delta.X,
                frameStart.Y.Scale,
                frameStart.Y.Offset + delta.Y
            )
        end
    end))

    table.insert(afkConnections, UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))

    table.insert(afkConnections, minimizeButton.MouseButton1Click:Connect(function()
        minimized = not minimized
        statusLabel.Visible = not minimized
        timeLabel.Visible = not minimized
        minimizeButton.Text = minimized and "+" or "-"
        mainFrame:TweenSize(
            minimized and UDim2.fromOffset(260, 28) or UDim2.fromOffset(260, 82),
            Enum.EasingDirection.Out,
            Enum.EasingStyle.Quad,
            0.2,
            true
        )
    end))

    table.insert(afkConnections, closeButton.MouseButton1Click:Connect(function()
        close(true)
    end))

    table.insert(afkConnections, player.Idled:Connect(preventAFK))

    task.spawn(function()
        while enabled and hub.Alive do
            task.wait(Config.HeartbeatInterval)
            if enabled and hub.Alive then preventAFK() end
        end
    end)

    task.spawn(function()
        while enabled and hub.Alive and screenGui.Parent do
            local elapsed = os.time() - startedAt
            local hours = math.floor(elapsed / 3600)
            local minutes = math.floor((elapsed % 3600) / 60)
            local seconds = elapsed % 60
            timeLabel.Text = string.format("Tempo AFK: %02d:%02d:%02d", hours, minutes, seconds)
            task.wait(1)
        end
    end)

    return {
        Close = function() close(false) end,
        IsRunning = function() return enabled end,
    }
end

local utilTab = window:CreateTab({name = "Utilitarios"})
local antiAfkControl: any = nil
local function setAntiAfk(enabled)
    if enabled then
        if not hub.AntiAFK or not hub.AntiAFK.IsRunning() then
            hub.AntiAFK = startAntiAFK(function()
                setthreadidentity(8)
                if antiAfkControl then antiAfkControl:Set(false, true) end
            end)
        end
    else
        if hub.AntiAFK then
            hub.AntiAFK.Close()
            hub.AntiAFK = nil
        end
    end
end
antiAfkControl = utilTab:CreateToggle({name = "Anti-AFK (HUD)", description = "Inicia automaticamente com o menu e evita desconexao por inatividade.",
    value = true, flag = "ABR_antiAfk", forgetState = true, callback = setAntiAfk})
hub.Controls.antiAfk = antiAfkControl
setAntiAfk(true)
local redeemCode = ""
utilTab:CreateInput({name = "Codigo de recompensa", value = "", forgetState = true,
    callback = function(v) redeemCode = v end})
button(utilTab, "Resgatar codigo informado", function()
    local code = redeemCode:match("^%s*(.-)%s*$")
    if code and code ~= "" then send("RedeemCode", code) end
end)
button(utilTab, "Salvar posicao atual", function()
    local r = root()
    if r then hub.SavedPosition = r.CFrame; hub.SavedWorld = player:GetAttribute("CurrentWorld"); notify("Posicao salva nesta sessao.") end
end)
button(utilTab, "Voltar a posicao salva", function()
    local r = root()
    if r and hub.SavedPosition and hub.SavedWorld == player:GetAttribute("CurrentWorld") then
        r.CFrame = hub.SavedPosition
    else notify("Salve uma posicao nesta ilha primeiro.") end
end)
button(utilTab, "Restaurar campo de visao e velocidade", function()
    options.customWalk = false
    if hub.Controls.customWalk then hub.Controls.customWalk:Set(false, true) end
    local h = humanoid()
    if h then h.WalkSpeed = oldWalk[h] or config.Game.PlayerWalkSpeed or 20 end
    if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView = oldFov or 70 end
end)
button(utilTab, "Esconder menu (Right Ctrl para voltar)", function() window:Hide() end)
button(utilTab, "Fechar menu e encerrar automacoes", hub.Cleanup)

local function acceptSnapshot(data)
    if type(data) == "table" and (not snapshot.SnapshotVersion or not data.SnapshotVersion or data.SnapshotVersion >= snapshot.SnapshotVersion) then
        snapshot = data
        hub.Snapshot = data
    end
end
hub.Snapshot = snapshot
connect(remotes.SnapshotChanged.OnClientEvent, acceptSnapshot)
local pending, lastOpen, retryAfter = false, -math.huge, 0
local rarityRank = {Common = 1, Rare = 2, Epic = 3, Legendary = 4, Mythical = 5, Secret = 6}
connect(remotes.ActionResult.OnClientEvent, function(ok, message, data, tag)
    hub.Fuse:OnResult(ok, message, data, tag)
    if tag == "StarOpen" then
        pending = false
        if ok and type(data) == "table" then
            for _, fighter in ipairs(data) do
                hub.Opens += 1
                log:Append("Obtido: " .. tostring(fighter.Name) .. " [" .. tostring(fighter.Rarity) .. "]" .. (fighter.Shiny and " SHINY" or ""))
                local rank = rarityRank[fighter.Rarity] or 0
                if (options.stopRare == "Shiny" and fighter.Shiny)
                    or (options.stopRare == "Legendary+" and rank >= 4)
                    or (options.stopRare == "Mythical+" and rank >= 5)
                    or (options.stopRare == "Secret" and rank >= 6) then
                    options.autoOpen = false
                    hub.Controls.autoOpen:Set(false, true)
                    notify("Auto open parou: " .. tostring(fighter.Name))
                end
            end
            -- GameClient owns the normal reveal and sends StarRollFinished when done.
        elseif not ok then
            retryAfter = os.clock() + 8
            hub.OpenStatus = tostring(message or "Abertura recusada")
            log:Append(hub.OpenStatus)
        end
    elseif message and message ~= "" and (not ok or tag == "UpgradeClaim" or tag == "Code") then
        log:Append(tostring(tag or "Jogo") .. ": " .. tostring(message))
    end
end)

local function currentQuestRoles()
    local roles = {}
    local world = player:GetAttribute("CurrentWorld") or 1
    local progress = quests.Progress(snapshot, world)
    local island = config.IslandQuests and config.IslandQuests[world]
    local mission = island and island.Missions[(progress.Completed or 0) + 1]
    if progress.Active and mission then
        for _, objective in ipairs(quests.Objectives(config, world, mission, progress.Current)) do
            if objective.Count < objective.Required then roles[objective.Role] = true end
        end
    end
    return roles
end
local function validEnemy(n)
    return n and n.Parent and n:IsA("Model") and n:GetAttribute("IsGameNPC") == true
        and (n:GetAttribute("Health") or 0) > 0 and not n:GetAttribute("Defeated")
        and n:GetAttribute("WorldIndex") == (player:GetAttribute("CurrentWorld") or 1)
        and not n:GetAttribute("RaidInvulnerable") and range.Compatible(player, n)
end
local lastAttack, lastMove, lastClick = 0, 0, 0
local trialNextAttack,trialNextMove,trialNextClick,trialNextInteract = 0,0,0,0
local trialTarget: any = nil
local trialTouched: any = {}
local lastTrialTouch: any = nil
local function insideTrial()
    return player:GetAttribute("ActiveTrialId")~=nil or player:GetAttribute("InTrialLobby")==true
end
local function trialView(now)
    return {Clock=now,Time=workspace:GetServerTimeNow(),Enabled=options.autoTrial,
        Lead=options.trialLead,Grace=trialConfig.LobbyGraceSeconds or 60,
        NextAt=trialState:GetAttribute("NextAt"),LastStarted=trialState:GetAttribute("LastStartedAt"),
        Active=player:GetAttribute("ActiveTrialId"),InLobby=player:GetAttribute("InTrialLobby")==true,
        Room=player:GetAttribute("TrialRoom"),World=player:GetAttribute("CurrentWorld") or 1,
        Loading=player:GetAttribute("InitialLoading")==true,
        StarRolling=isStarRolling(),
        Dead=not humanoid() or humanoid().Health<=0,
        OtherEvent=player:GetAttribute("ActiveCastleId")~=nil or player:GetAttribute("ActiveRiftId")~=nil
            or player:GetAttribute("ActiveRaidId")~=nil or (hub.Rift~=nil and hub.Rift:IsBusy())
            or (hub.Castle~=nil and hub.Castle:IsBusy())}
end
local function trialAlive(n,run,room)
    return n:IsA("Model") and n:GetAttribute("IsGameNPC")==true and n:GetAttribute("TrialId")==run
        and (n:GetAttribute("Health") or 0)>0 and n:GetAttribute("Defeated")~=true
        and n:GetAttribute("TrialRoomActive")==true and not n:GetAttribute("RaidInvulnerable")
        and (not room or room==0 or n:GetAttribute("TrialRoom")==room)
end
local function trialTouch(part,now)
    local r=root()
    if not part or not part:IsA("BasePart") or not r or now<trialNextInteract then return end
    trialNextInteract=now+2
    moveNear(part.Position+Vector3.new(0,part.Size.Y*0.5+2,0),true)
    local prompt=part:FindFirstChildWhichIsA("ProximityPrompt",true)
    if prompt and prompt.Enabled then fireproximityprompt(prompt) end
    firetouchinterest(r,part,1)
    lastTrialTouch={Root=r,Part=part,Until=now+0.2}
end
local function trialCombat(v,state)
    local run=v.Active
    local room=tonumber(v.Room) or (state and tonumber(state.Room)) or 0
    local r=root()
    if not r then return "Trial: aguardando personagem" end
    local rt=workspace:FindFirstChild("TrialRuntime")
    local container=rt and rt:FindFirstChild(run)
    local current=container and container:FindFirstChild(room==0 and "Lobby" or "Room"..room)
    local geo=current and current:FindFirstChild("CriticalGeometry")
    local floor=geo and geo:FindFirstChild("Floor")
    local floorReady=floor and floor:IsA("BasePart") and floor.CanCollide
    local folder=workspace:FindFirstChild("LiveNPCs")
    local hasAliveEnemy=false
    if room>0 then
        if not trialTarget or not trialTarget.Parent or not trialAlive(trialTarget,run,room) or not range.CanSelect(player,trialTarget) then
            trialTarget=nil
            local nearest=math.huge
            if folder then for _,n in ipairs(folder:GetChildren()) do
                if trialAlive(n,run,room) then
                    hasAliveEnemy=true
                    if range.CanSelect(player,n) then
                        local dist=range.Distance(player,n)
                        if dist<nearest then trialTarget=n;nearest=dist end
                    end
                end
            end end
        else
            hasAliveEnemy=true
        end
    else
        trialTarget=nil
    end
    if hasAliveEnemy then
        if floorReady then
            local centerPos=floor.Position+Vector3.new(0,floor.Size.Y*0.5+4,0)
            if v.Clock>=trialNextMove and (r.Position-centerPos).Magnitude>6 then
                trialNextMove=v.Clock+0.75
                moveNear(centerPos,true)
            end
        end
        if trialTarget and range.CanSelect(player,trialTarget) then
            local combat=player:FindFirstChild("CombatTarget")
            if v.Clock>=trialNextAttack and (not combat or (combat :: any).Value~=trialTarget) then
                trialNextAttack=v.Clock+0.75;send("AttackTarget",trialTarget)
            end
            if options.trialClick and v.Clock>=trialNextClick then
                trialNextClick=v.Clock+1/math.clamp(options.cps,1,6);send("DPC")
            end
            return "Sala "..tostring(room)..": "..trialTarget.Name.." | HP "..math.floor(trialTarget:GetAttribute("Health") or 0)
        end
        return "Sala "..tostring(room)..": no centro, aguardando inimigo ao alcance"
    end
    if not geo then return "Sala "..tostring(room)..": aguardando cenario" end
    if not floorReady then return "Aguardando piso da trial" end
    local buttonPart=geo:FindFirstChild("TrialButton")
    if buttonPart and buttonPart:IsA("Model") then buttonPart=buttonPart.PrimaryPart or buttonPart:FindFirstChildWhichIsA("BasePart",true) end
    if buttonPart and buttonPart:IsA("BasePart") and not trialTouched[buttonPart] then
        trialTouched[buttonPart]=v.Clock
        trialTouch(buttonPart,v.Clock)
        return "Sala "..tostring(room)..": ativando botao"
    end
    if buttonPart and trialTouched[buttonPart] and v.Clock-trialTouched[buttonPart]>4 then
        trialTouched[buttonPart]=nil
    end
    local gate=geo:FindFirstChild("Portão")
    if not gate then for _,i in ipairs(geo:GetChildren())do if i:IsA("BasePart") and i:GetAttribute("TrialGateClosed") then gate=i;break end end end
    local nextNumber=room==0 and (tonumber(container and container:GetAttribute("TrialStartRoom")) or 1) or room+1
    local nextRoom=container and container:FindFirstChild("Room"..nextNumber)
    local nextGeo=nextRoom and nextRoom:FindFirstChild("CriticalGeometry")
    local nextFloor=nextGeo and nextGeo:FindFirstChild("Floor")
    local gateOpen=false
    if gate and gate:IsA("BasePart") then
        local closed=gate:GetAttribute("TrialGateClosed")
        gateOpen=not gate.CanCollide or (typeof(closed)=="CFrame"
            and gate.Position.Y-closed.Position.Y>math.max(5,gate.Size.Y*0.75))
    end
    if gateOpen and nextFloor and nextFloor:IsA("BasePart")
        and nextFloor.CanCollide and v.Clock>=trialNextMove then
        trialNextMove=v.Clock+1
        moveNear(nextFloor.Position+Vector3.new(0,nextFloor.Size.Y*0.5+4,0),true)
        return "Avancando para sala "..tostring(nextNumber)
    end
    return "Sala "..tostring(room)..": aguardando inimigos / abertura do portao"
end
local function pauseForTrial()
    hub.Target=nil;trialTarget=nil;hub.OpenReady=false;hub.ManualOpen=false
    send("Retreat");stopMovement();stepAwayFromStar()
end
hub.Trial=createTrialController({
    capture=function()
        local r=root()
        if insideTrial() then return hub.LastOverworld end
        if not r then return nil end
        return {World=player:GetAttribute("CurrentWorld") or 1,Position=r.CFrame,Options=table.clone(options),
            WasNativeStarAuto=player:GetAttribute("StarDropAutoOpen")==true}
    end,
    pause=pauseForTrial,
    clearStar=stepAwayFromStar,
    enter=function()trialRemote:FireServer("MenuEnter")end,
    exit=function(context,result)
        if result then trialRemote:FireServer("Return") end
        if insideTrial() then
            local rt=workspace:FindFirstChild("TrialRuntime")
            local id=player:GetAttribute("ActiveTrialId") or player:GetAttribute("TrialWaitingLobbyId")
            local run=rt and id and rt:FindFirstChild(id)
            local exit=run and run:FindFirstChild("LobbyReturnPortal",true)
            if exit and exit:GetAttribute("TrialLobbyExitEnabled")~=true then exit=nil end
            if not exit and player:GetAttribute("ActiveTrialId") then
                for _,part in ipairs(game:GetService("CollectionService"):GetTagged("TrialButtonExitPortal"))do
                    if part:IsA("BasePart") and part:GetAttribute("TrialId")==id
                        and part:GetAttribute("TrialButtonPortalEnabled")==true then exit=part;break end
                end
            end
            if exit and exit:IsA("BasePart") then moveNear(exit.Position+Vector3.new(0,3,0),true)
            elseif not result then return end
        end
        travelTo(context.World)
    end,
    restore=function(context)
        local r=root()
        if r then r.CFrame=context.Position;r.AssemblyLinearVelocity=Vector3.zero end
    end,
    atOrigin=function(context)
        local r=root()
        return r and (r.Position-context.Position.Position).Magnitude<8
    end,
    resume=function(context,resume)
        trialTarget=nil;table.clear(trialTouched);hub.Target=nil;hub.LastTrialReturn=context
        if not resume then
            for _,key in ipairs({"farm","autoAttack","click","autoOpen","autoQuest","autoEquip","autoClaim","autoFuse"})do
                options[key]=false;if hub.Controls[key]then hub.Controls[key]:Set(false,true)end
            end
        else
            resumeNativeStarAuto(context)
        end
        log:Append(resume and "Trial: ilha e posicao restauradas; farm retomado." or "Trial: retorno concluido, automacoes paradas.")
    end,
    combat=trialCombat,
    log=function(message)log:Append(message)end,
})
connect(trialRemote.OnClientEvent,function(kind,payload)hub.Trial:OnEvent(kind,payload)end)
hub.TrialView=trialView
hub.EndTrialTouch=function()
    if lastTrialTouch and lastTrialTouch.Root.Parent and lastTrialTouch.Part.Parent then
        firetouchinterest(lastTrialTouch.Root,lastTrialTouch.Part,0)
    end
    lastTrialTouch=nil
end
local function insideRift()
    local id = player:GetAttribute("ActiveRiftId")
    return type(id) == "string" and id ~= ""
end
local riftNextAttack, riftNextMove, riftNextClick = 0, 0, 0
local riftTarget: any = nil
local riftNextDismiss, riftCloseSeenAt = 0, nil
local function dismissRiftReward(now)
    if now < riftNextDismiss then return end
    riftNextDismiss = now + 0.5
    local pg = player:FindFirstChild("PlayerGui")
    if not pg then return end
    local revealUI = pg:FindFirstChild("RiftStarRevealUI")
    if revealUI and revealUI:GetAttribute("CloseAvailable") == true then
        riftCloseSeenAt = riftCloseSeenAt or now
        local closeBtn = revealUI:FindFirstChild("CloseRiftResult", true)
        if closeBtn and closeBtn:IsA("GuiButton") then
            invokeActivated(closeBtn)
        end
        if now - riftCloseSeenAt >= 2 and riftStarReveal and riftStarReveal.IsPlaying and riftStarReveal.IsPlaying() then
            pcall(riftStarReveal.Cancel)
            riftCloseSeenAt = nil
        end
        return
    else
        riftCloseSeenAt = nil
    end
    local resultUI = pg:FindFirstChild("RiftResultScreen")
    if resultUI and resultUI:IsA("ScreenGui") and resultUI.Enabled then
        local blackout = resultUI:FindFirstChild("Blackout")
        if blackout and blackout:IsA("GuiButton") then
            invokeActivated(blackout)
        end
    end
end
local function riftWorldAllowed(worldId)
    local list = options.riftWorlds
    if type(list) ~= "table" or #list == 0 then return true end
    for _, label in ipairs(list) do
        if riftWorldIdByLabel[label] == worldId then return true end
    end
    return false
end
local function riftEntranceCanvas(worldId)
    local def = worldId and riftConfig.ForWorld and riftConfig.ForWorld(worldId)
    if not def then return nil end
    local entranceMap = workspace:FindFirstChild(def.EntranceMap)
    local entranceFolder = entranceMap and entranceMap:FindFirstChild(def.EntranceFolder)
    local visual = entranceFolder and entranceFolder:FindFirstChild(def.EntranceVisual or "VacuumRiftVisual")
    local canvas = visual and visual:FindFirstChild("FlatRiftCanvas")
    return (canvas and canvas:IsA("BasePart")) and canvas or nil
end
local function riftExitCanvas(worldId)
    local def = worldId and riftConfig.ForWorld and riftConfig.ForWorld(worldId)
    if not def then return nil end
    local maps = workspace:FindFirstChild("Rifts Maps")
    local map = maps and maps:FindFirstChild(def.MapName)
    local visual = map and map:FindFirstChild("RiftExitVisual")
    local canvas = visual and visual:FindFirstChild("FlatRiftCanvas")
    return (canvas and canvas:IsA("BasePart")) and canvas or nil
end
local function riftView(now)
    local riftWorld = riftState and riftState:GetAttribute("World")
    local transitionUI = player.PlayerGui:FindFirstChild("IslandTransitionUI")
    local transitionPhase = transitionUI and transitionUI:GetAttribute("Phase")
    local transitioning = transitionPhase ~= nil and transitionPhase ~= "Idle"
    return {
        Clock = now,
        Time = workspace:GetServerTimeNow(),
        Enabled = options.autoRift,
        ServerState = riftState and riftState:GetAttribute("State") or "WAITING",
        RiftId = riftState and riftState:GetAttribute("RiftId") or "",
        RiftWorld = riftWorld,
        RiftWorldName = riftState and riftState:GetAttribute("WorldName"),
        BossName = riftState and riftState:GetAttribute("BossName"),
        EnemiesLeft = riftState and riftState:GetAttribute("EnemiesLeft") or 0,
        NextAt = riftState and riftState:GetAttribute("NextAt"),
        PortalClosesAt = riftState and riftState:GetAttribute("PortalClosesAt") or 0,
        EndsAt = riftState and riftState:GetAttribute("EndsAt") or 0,
        Active = player:GetAttribute("ActiveRiftId"),
        World = player:GetAttribute("CurrentWorld") or 1,
        UnlockedWorld = snapshot.World or 1,
        WorldAllowed = riftWorldAllowed(riftWorld),
        Loading = player:GetAttribute("InitialLoading") == true or transitioning,
        RewardInProgress = player:GetAttribute("RiftRewardInProgress") == true,
        Dead = not humanoid() or humanoid().Health <= 0,
        OtherEvent = player:GetAttribute("ActiveCastleId") ~= nil
            or player:GetAttribute("ActiveTrialId") ~= nil
            or player:GetAttribute("InTrialLobby") == true
            or player:GetAttribute("ActiveRaidId") ~= nil
            or (hub.Trial ~= nil and hub.Trial:IsBusy())
            or (hub.Castle ~= nil and hub.Castle:IsBusy()),
    }
end
local function riftAlive(n, run)
    return n:IsA("Model") and n:GetAttribute("IsGameNPC") == true
        and n:GetAttribute("RiftId") == run
        and (n:GetAttribute("Health") or 0) > 0
        and n:GetAttribute("Defeated") ~= true
        and n:GetAttribute("RiftPreparing") ~= true
        and not n:GetAttribute("RaidInvulnerable")
end
local function formatCompactHp(value)
    local v = tonumber(value) or 0
    if v >= 1e9 then return string.format("%.2fB", v / 1e9) end
    if v >= 1e6 then return string.format("%.2fM", v / 1e6) end
    if v >= 1e3 then return string.format("%.1fK", v / 1e3) end
    return tostring(math.floor(v))
end
local function riftCombat(v)
    local run = v.Active
    local r = root()
    if not r then return "Rift: aguardando personagem" end
    local folder = workspace:FindFirstChild("LiveNPCs")
    local priority = options.riftPriority or "Minions primeiro"
    if not riftTarget or not riftTarget.Parent or not riftAlive(riftTarget, run) then
        riftTarget = nil
        local bestScore = math.huge
        if folder then
            for _, n in ipairs(folder:GetChildren()) do
                if riftAlive(n, run) then
                    local hp = n:GetAttribute("Health") or math.huge
                    local isBoss = n:GetAttribute("IsBoss") == true or (v.BossName and n.Name == v.BossName)
                    local score = hp
                    if priority == "Minions primeiro" then
                        score = (isBoss and 1e18 or 0) + hp
                    elseif priority == "Boss primeiro" then
                        score = (isBoss and 0 or 1e18) + hp
                    end
                    if score < bestScore then
                        riftTarget = n
                        bestScore = score
                    end
                end
            end
        end
    end
    if riftTarget then
        local desiredDist = math.min(options.distance, 10)
        if v.Clock >= riftNextMove and range.Distance(player, riftTarget) > desiredDist + 2 then
            riftNextMove = v.Clock + 0.75
            moveNear(riftTarget:GetPivot().Position + Vector3.new(0, 1, desiredDist), true)
        end
        if range.CanSelect(player, riftTarget) then
            local combat = player:FindFirstChild("CombatTarget")
            if v.Clock >= riftNextAttack and (not combat or (combat :: any).Value ~= riftTarget) then
                riftNextAttack = v.Clock + 0.75
                send("AttackTarget", riftTarget)
            end
            if options.riftClick and v.Clock >= riftNextClick then
                riftNextClick = v.Clock + 1 / math.clamp(options.cps, 1, 6)
                send("DPC")
            end
        end
        return riftTarget.Name .. " | HP " .. formatCompactHp(riftTarget:GetAttribute("Health") or 0)
            .. " | Restantes: " .. tostring(v.EnemiesLeft or 0)
    end
    return "Rift: aguardando inimigos (" .. tostring(v.BossName or "Boss") .. ")"
end
local function pauseForRift()
    hub.Target = nil; riftTarget = nil; hub.OpenReady = false; hub.ManualOpen = false
    send("Retreat"); stopMovement(); stepAwayFromStar()
end
hub.Rift = createRiftController({
    capture = function()
        local r = root()
        if insideRift() then return hub.LastOverworld end
        if not r then return nil end
        return {World = player:GetAttribute("CurrentWorld") or 1, Position = r.CFrame, Options = table.clone(options),
            WasNativeStarAuto = player:GetAttribute("StarDropAutoOpen") == true}
    end,
    pause = pauseForRift,
    travel = function(worldId) travelTo(worldId) end,
    enter = function(worldId, riftId)
        local canvas = riftEntranceCanvas(worldId)
        if canvas then
            moveNear(canvas.Position + Vector3.new(0, 3, 0), true)
        end
        if riftRemote and riftId and riftId ~= "" then
            task.delay(0.25, function()
                if hub.Alive and hub.Rift and hub.Rift.Phase == "Joining" and hub.Rift.RunId == riftId then
                    riftRemote:FireServer("Join", riftId)
                end
            end)
        end
    end,
    exit = function(context, riftWorld, riftId, hasResult)
        if insideRift() then
            local canvas = riftExitCanvas(riftWorld or (riftState and riftState:GetAttribute("World")))
            if canvas then
                moveNear(canvas.Position + Vector3.new(0, 3, 0), true)
            end
            local activeId = player:GetAttribute("ActiveRiftId") or riftId
            if riftRemote and type(activeId) == "string" and activeId ~= "" then
                riftRemote:FireServer("Leave", activeId)
            end
            if not hasResult then
                travelTo(context.World)
                return
            end
        end
        travelTo(context.World)
    end,
    restore = function(context)
        local r = root()
        if r then r.CFrame = context.Position; r.AssemblyLinearVelocity = Vector3.zero end
    end,
    atOrigin = function(context)
        local r = root()
        return r and (r.Position - context.Position.Position).Magnitude < 8
    end,
    resume = function(context, resume)
        riftTarget = nil; hub.Target = nil; hub.LastRiftReturn = context
        if not resume then
            for _, key in ipairs({"farm", "autoAttack", "click", "autoOpen", "autoQuest", "autoEquip", "autoClaim", "autoFuse"}) do
                options[key] = false
                if hub.Controls[key] then hub.Controls[key]:Set(false, true) end
            end
        else
            resumeNativeStarAuto(context)
        end
        log:Append(resume and "Rift: ilha e posicao restauradas; farm retomado." or "Rift: retorno concluido, automacoes paradas.")
    end,
    combat = riftCombat,
    dismissReward = dismissRiftReward,
    log = function(message) log:Append(message) end,
})
if riftRemote then
    connect(riftRemote.OnClientEvent, function(kind, ok, message, id) hub.Rift:OnAction(kind, ok, message, id) end)
end
if riftResultRemote then
    connect(riftResultRemote.OnClientEvent, function(payload) hub.Rift:OnResult(payload) end)
end
hub.RiftView = riftView
local function insideCastle()
    local id = player:GetAttribute("ActiveCastleId")
    return type(id) == "string" and id ~= ""
end
local castleCardsById = {}
for _, card in ipairs(castleConfig.Cards or {}) do
    if type(card) == "table" and card.Id then
        castleCardsById[card.Id] = card
    end
end
local function scoreCastleCard(cardId, mode)
    local card = castleCardsById[cardId]
    if not card or type(card.Modifiers) ~= "table" then return 0 end
    local m = card.Modifiers
    local score = 0
    if mode == "Foco em Moedas" then
        score += (m.CoinReward or 0) * 4.0 + (m.BossReward or 0) * 2.5
            + (m.Damage or 0) * 1.2 + (m.AttackSpeed or 0) * 1.0
            + (m.SkillDamage or 0) * 0.8 + (m.BossDamage or 0) * 0.8
            - (m.NPCHealth or 0) * 0.25 - (m.BossHealth or 0) * 0.15
    elseif mode == "Equilibrado" then
        score += (m.Damage or 0) * 2.2 + (m.AttackSpeed or 0) * 2.0
            + (m.SkillDamage or 0) * 1.6 + (m.Cooldown or 0) * 1.5
            + (m.CoinReward or 0) * 2.0 + (m.BossReward or 0) * 1.4
            + (m.BossDamage or 0) * 1.5 + (m.CritChance or 0) * 1.5 + (m.CritDamage or 0) * 1.2
            + (m.Executioner or 0) * 1.2 + (m.ShieldDamage or 0) * 1.0 + (m.TankDamage or 0) * 1.0
            - (m.NPCHealth or 0) * 0.7 - (m.BossHealth or 0) * 0.4
            - (m.Shield or 0) * 0.15 - (m.Tank or 0) * 0.2
    else -- Foco em Dano
        score += (m.Damage or 0) * 3.0 + (m.AttackSpeed or 0) * 2.6
            + (m.SkillDamage or 0) * 2.2 + (m.Cooldown or 0) * 2.2
            + (m.BossDamage or 0) * 2.0 + (m.CritChance or 0) * 2.2 + (m.CritDamage or 0) * 1.6
            + (m.Executioner or 0) * 1.8 + (m.ShieldDamage or 0) * 1.5 + (m.TankDamage or 0) * 1.5
            + (m.MoveSpeed or 0) * 0.8 + (m.CoinReward or 0) * 0.3 + (m.BossReward or 0) * 0.2
            - (m.NPCHealth or 0) * 1.8 - (m.BossHealth or 0) * 1.4
            - (m.Shield or 0) * 0.35 - (m.Tank or 0) * 0.45
            - (m.TankEvery3 or 0) * 0.25 - (m.EliteEvery3 or 0) * 0.4 - (m.ShieldElite or 0) * 0.3
    end
    return score
end
local castleNextAttack, castleNextMove, castleNextClick = 0, 0, 0
local castleTarget: any = nil
local castleArenaOrigin: Vector3? = nil
local function isCastleBlackout()
    local pg = player:FindFirstChild("PlayerGui")
    local gui = pg and pg:FindFirstChild("CastleEntranceBlackout")
    local blackout = gui and gui:FindFirstChild("Blackout")
    return blackout ~= nil and blackout:IsA("GuiObject") and blackout.Visible == true
end
local function castleView(now)
    local transitionUI = player.PlayerGui:FindFirstChild("IslandTransitionUI")
    local transitionPhase = transitionUI and transitionUI:GetAttribute("Phase")
    local transitioning = transitionPhase ~= nil and transitionPhase ~= "Idle"
    return {
        Clock = now,
        Time = workspace:GetServerTimeNow(),
        Enabled = options.autoCastle,
        AutoReturn = options.castleAutoReturn == true,
        Lead = options.castleLead or 60,
        MaxWave = options.castleMaxWave or 0,
        IslandWorld = castleEntranceConfig.IslandWorld or 5,
        StartMinute = castleEntranceConfig.StartMinute or 20,
        StartsAt = castleEntranceState and castleEntranceState:GetAttribute("StartsAt") or 0,
        Active = player:GetAttribute("ActiveCastleId"),
        CastlePhase = player:GetAttribute("CastlePhase"),
        InShop = player:GetAttribute("VisibleIslandWorld") == (castleConfig.Region or 600),
        Blackout = isCastleBlackout(),
        World = player:GetAttribute("CurrentWorld") or 1,
        UnlockedWorld = snapshot.World or 1,
        Loading = player:GetAttribute("InitialLoading") == true or transitioning,
        StarRolling = isStarRolling(),
        Dead = not humanoid() or humanoid().Health <= 0,
        OtherEvent = player:GetAttribute("ActiveTrialId") ~= nil
            or player:GetAttribute("InTrialLobby") == true
            or player:GetAttribute("ActiveRiftId") ~= nil
            or player:GetAttribute("ActiveRaidId") ~= nil
            or (hub.Trial ~= nil and hub.Trial:IsBusy())
            or (hub.Rift ~= nil and hub.Rift:IsBusy()),
    }
end
local function castleAlive(n, run)
    return n:IsA("Model") and n:GetAttribute("IsGameNPC") == true
        and n:GetAttribute("CastleId") == run
        and (n:GetAttribute("Health") or 0) > 0
        and n:GetAttribute("Defeated") ~= true
        and not n:GetAttribute("RaidInvulnerable")
end
local function castleCombat(v, data)
    local run = v.Active
    local r = root()
    if not r then return "Castle: aguardando personagem" end
    -- Record the server-spawned arena position once ACTIVE so we never teleport out of arena bounds.
    if not castleArenaOrigin then
        castleArenaOrigin = r.Position
    end
    local folder = workspace:FindFirstChild("LiveNPCs")
    local priority = options.castlePriority or "Menor vida"
    local hasAliveEnemy = false
    if not castleTarget or not castleTarget.Parent or not castleAlive(castleTarget, run) then
        castleTarget = nil
        local bestScore = math.huge
        if folder then
            for _, n in ipairs(folder:GetChildren()) do
                if castleAlive(n, run) then
                    hasAliveEnemy = true
                    local hp = n:GetAttribute("Health") or math.huge
                    local dist = range.Distance(player, n)
                    local isBoss = n:GetAttribute("IsBoss") == true or n:GetAttribute("CastleType") == "Boss"
                    local isSpecial = n:GetAttribute("CastleType") == "Shield" or n:GetAttribute("CastleType") == "Tank"
                        or n.Name == "Thunder Demon" or n.Name == "Hands Demon"
                    local score = hp + dist * 0.01
                    if priority == "Mais proximo" then
                        score = dist
                    elseif priority == "Boss primeiro" then
                        score = (isBoss and 0 or 1e18) + hp
                    elseif priority == "Shield/Tank primeiro" then
                        score = (isSpecial and 0 or (isBoss and 1e15 or 1e18)) + hp
                    end
                    if score < bestScore then
                        castleTarget = n
                        bestScore = score
                    end
                end
            end
        end
    else
        hasAliveEnemy = true
    end
    if hasAliveEnemy and castleTarget then
        -- Only move if target is genuinely compatible (CastlePhase == ACTIVE) AND beyond selection range.
        if range.Compatible(player, castleTarget) then
            local dist = range.Distance(player, castleTarget)
            if dist > range.Selection() - 8 and v.Clock >= castleNextMove then
                castleNextMove = v.Clock + 0.75
                moveNear(castleTarget:GetPivot().Position + Vector3.new(0, 1, math.min(options.distance, 12)), true)
            elseif castleArenaOrigin and v.Clock >= castleNextMove and (r.Position - castleArenaOrigin).Magnitude > 14 then
                if (castleArenaOrigin - castleTarget:GetPivot().Position).Magnitude <= range.Selection() - 10 then
                    castleNextMove = v.Clock + 0.75
                    moveNear(castleArenaOrigin, true)
                end
            end
            if range.CanSelect(player, castleTarget) then
                local combat = player:FindFirstChild("CombatTarget")
                if v.Clock >= castleNextAttack and (not combat or (combat :: any).Value ~= castleTarget) then
                    castleNextAttack = v.Clock + 0.75
                    send("AttackTarget", castleTarget)
                end
                if options.castleClick and v.Clock >= castleNextClick then
                    castleNextClick = v.Clock + 1 / math.clamp(options.cps, 1, 6)
                    send("DPC")
                end
            end
        end
        return "Wave " .. tostring(data and data.Wave or 1) .. ": " .. castleTarget.Name
            .. " | HP " .. formatCompactHp(castleTarget:GetAttribute("Health") or 0)
    end
    if castleArenaOrigin and v.Clock >= castleNextMove and (r.Position - castleArenaOrigin).Magnitude > 10 then
        castleNextMove = v.Clock + 1
        moveNear(castleArenaOrigin, true)
    end
    return "Wave " .. tostring(data and data.Wave or 1) .. ": aguardando inimigos"
end
local function pauseForCastle()
    hub.Target = nil; castleTarget = nil; hub.OpenReady = false; hub.ManualOpen = false
    send("Retreat"); stopMovement(); stepAwayFromStar()
end
hub.Castle = createCastleController({
    capture = function()
        local r = root()
        if insideCastle() then return hub.LastOverworld end
        if not r then return nil end
        return {World = player:GetAttribute("CurrentWorld") or 1, Position = r.CFrame, Options = table.clone(options),
            WasNativeStarAuto = player:GetAttribute("StarDropAutoOpen") == true}
    end,
    pause = pauseForCastle,
    clearStar = stepAwayFromStar,
    resetArena = function() castleArenaOrigin = nil; castleTarget = nil end,
    travel = function(worldId) travelTo(worldId) end,
    inRing = function()
        local center = castleEntranceState and castleEntranceState:GetAttribute("Center")
        local r = root()
        if typeof(center) ~= "Vector3" or not r then return false end
        local d = r.Position - center
        return Vector2.new(d.X, d.Z).Magnitude <= (castleEntranceConfig.Radius or 30) - 4
            and math.abs(d.Y) <= (castleEntranceConfig.HeightTolerance or 10)
    end,
    standInRing = function()
        local center = castleEntranceState and castleEntranceState:GetAttribute("Center")
        if typeof(center) == "Vector3" then
            moveNear(center + Vector3.new(0, 3, 0), true)
        end
    end,
    sync = function()
        if castleRemote then castleRemote:FireServer("Sync") end
    end,
    pickCard = function(data)
        if options.castleCardMode == "Manual (nao escolher)" then return nil end
        local bestId, bestScore = nil, -math.huge
        for _, cardId in ipairs(data.Offer or {}) do
            local s = scoreCastleCard(cardId, options.castleCardMode)
            if s > bestScore then
                bestScore = s
                bestId = cardId
            end
        end
        if bestId and castleRemote then
            castleRemote:FireServer("Choose", data.Id, data.Serial, bestId)
            local card = castleCardsById[bestId]
            local label = card and (card.Name .. " [" .. tostring(card.Rarity) .. "]") or tostring(bestId)
            log:Append("Castle carta: " .. label)
            return label
        end
        return nil
    end,
    leaveToShop = function(runId)
        local activeId = player:GetAttribute("ActiveCastleId") or runId
        if insideCastle() and castleRemote and type(activeId) == "string" and activeId ~= "" then
            castleRemote:FireServer("Return", activeId)
        end
    end,
    stayInShop = function(context)
        castleTarget = nil; castleArenaOrigin = nil; hub.Target = nil; hub.LastCastleReturn = context
        log:Append("Castle: na Loja do Castelo (retorno automatico desligado). Use o botao para voltar ao farm.")
    end,
    exit = function(context, runId)
        local activeId = player:GetAttribute("ActiveCastleId") or runId
        if insideCastle() and castleRemote and type(activeId) == "string" and activeId ~= "" then
            castleRemote:FireServer("Return", activeId)
            return
        end
        travelTo(context.World)
    end,
    restore = function(context)
        local r = root()
        if r then r.CFrame = context.Position; r.AssemblyLinearVelocity = Vector3.zero end
    end,
    atOrigin = function(context)
        local r = root()
        return r and (r.Position - context.Position.Position).Magnitude < 8
    end,
    resume = function(context, resume)
        castleTarget = nil; castleArenaOrigin = nil; hub.Target = nil; hub.LastCastleReturn = context
        if not resume then
            for _, key in ipairs({"farm", "autoAttack", "click", "autoOpen", "autoQuest", "autoEquip", "autoClaim", "autoFuse"}) do
                options[key] = false
                if hub.Controls[key] then hub.Controls[key]:Set(false, true) end
            end
        else
            resumeNativeStarAuto(context)
        end
        log:Append(resume and "Castle: ilha e posicao restauradas; farm retomado." or "Castle: retorno concluido, automacoes paradas.")
    end,
    combat = castleCombat,
    log = function(message) log:Append(message) end,
})
if castleRemote then
    connect(castleRemote.OnClientEvent, function(kind, payload) hub.Castle:OnEvent(kind, payload) end)
end
hub.CastleView = castleView
local function castleStep(now)
    if not insideTrial() and not hub.Trial:IsBusy() and not insideRift() and not hub.Rift:IsBusy()
        and not insideCastle() and not hub.Castle:IsBusy() and root() then
        hub.LastOverworld = {World = player:GetAttribute("CurrentWorld") or 1, Position = root().CFrame, Options = table.clone(options),
            WasNativeStarAuto = player:GetAttribute("StarDropAutoOpen") == true}
    end
    hub.Castle:Step(castleView(now))
    hub.CastleStatus = hub.Castle.Status
end
local function riftStep(now)
    if not insideTrial() and not hub.Trial:IsBusy() and not insideRift() and not hub.Rift:IsBusy()
        and not insideCastle() and not hub.Castle:IsBusy() and root() then
        hub.LastOverworld = {World = player:GetAttribute("CurrentWorld") or 1, Position = root().CFrame, Options = table.clone(options),
            WasNativeStarAuto = player:GetAttribute("StarDropAutoOpen") == true}
    end
    hub.Rift:Step(riftView(now))
    hub.RiftStatus = hub.Rift.Status
end
local function trialStep(now)
    if lastTrialTouch and now>=lastTrialTouch.Until then
        hub.EndTrialTouch()
    end
    if not insideTrial() and not hub.Trial:IsBusy() and not insideRift() and not hub.Rift:IsBusy()
        and not insideCastle() and not hub.Castle:IsBusy() and root() then
        hub.LastOverworld={World=player:GetAttribute("CurrentWorld") or 1,Position=root().CFrame,Options=table.clone(options),
            WasNativeStarAuto=player:GetAttribute("StarDropAutoOpen")==true}
    end
    hub.Trial:Step(trialView(now))
    hub.TrialStatus=hub.Trial.Status
end
local function autoAttackStep(now)
    if not options.autoAttack or options.farm then return end
    local r, h = root(), humanoid()
    if not r or not h or h.Health <= 0 or player:GetAttribute("InitialLoading") then
        hub.Target = nil
        hub.AttackStatus = "Aguardando personagem"
        return
    end
    local target = hub.Target
    if not validEnemy(target) or not range.CanSelect(player, target) then
        target = nil
        local nearest = math.huge
        local folder = workspace:FindFirstChild("LiveNPCs")
        if folder then
            for _, enemy in ipairs(folder:GetChildren()) do
                if not validEnemy(enemy) or not range.CanSelect(player, enemy) then continue end
                local distance = range.Distance(player, enemy)
                if distance < nearest then target = enemy; nearest = distance end
            end
        end
        hub.Target = target
    end
    if not target then
        hub.AttackStatus = "Aguardando inimigo ao alcance"
        return
    end
    hub.AttackStatus = target.Name .. " | HP " .. math.floor(target:GetAttribute("Health") or 0)
    local combat = player:FindFirstChild("CombatTarget")
    if now - lastAttack >= 1 and (not combat or (combat :: any).Value ~= target) then
        lastAttack = now
        send("AttackTarget", target)
    end
end
local function farmStep(now)
    if not options.farm then return end
    local r = root()
    if not r then hub.FarmStatus = "Aguardando personagem"; return end
    local target = hub.Target
    local activeStar = options.autoOpen and hub.OpenReady and stars[options.star]
    local activeAnchor = activeStar and starPart(activeStar)
    if target and target.Parent and activeAnchor and (target:GetPivot().Position - activeAnchor.Position).Magnitude > 100 then
        target = nil
        hub.Target = nil
    end
    if not validEnemy(target) then
        target = nil
        local bestScore = math.huge
        local folder = workspace:FindFirstChild("LiveNPCs")
        local needed = options.questPriority and currentQuestRoles() or {}
        local star = options.autoOpen and hub.OpenReady and stars[options.star]
        local anchor = star and starPart(star)
        if folder then
            for _, n in ipairs(folder:GetChildren()) do
                if not validEnemy(n) then continue end
                if options.enemy ~= "Todos" and n.Name ~= options.enemy then continue end
                local boss = n:GetAttribute("IsBoss") == true
                if options.bosses == "Sem chefes" and boss then continue end
                if options.bosses == "Apenas chefes" and not boss then continue end
                local pos = n:GetPivot().Position
                local d = (pos - r.Position).Magnitude
                if d > options.radius then continue end
                -- Keep both automations in range of the star instead of bouncing between destinations.
                if anchor and (pos - anchor.Position).Magnitude > 100 then continue end
                if not options.approach and not range.CanSelect(player, n) then continue end
                local hp = n:GetAttribute("Health") or math.huge
                local score = d
                if options.mode == "Menor vida" then score = hp + d * 0.01 end
                if options.mode == "Melhor Yen por vida" then score = hp / math.max(1, n:GetAttribute("BaseRewardYen") or 1) + d * 0.001 end
                if needed[n:GetAttribute("Role")] then score *= 0.001 end
                if score < bestScore then target = n; bestScore = score end
            end
        end
        hub.Target = target
    end
    if not target then hub.FarmStatus = "Nenhum alvo compativel no raio"; return end
    hub.FarmStatus = target.Name .. " | HP " .. math.floor(target:GetAttribute("Health") or 0)
    if options.approach and not (options.autoOpen and hub.OpenReady) and now - lastMove > 1
        and (target:GetPivot().Position - r.Position).Magnitude > options.distance + 4 then
        lastMove = now
        moveNear(target:GetPivot().Position + Vector3.new(0, 1, options.distance), true)
    end
    if not range.CanSelect(player, target) then
        if options.approach and now - lastMove > 1 and not (options.autoOpen and hub.OpenReady) then
            lastMove = now
            moveNear(target:GetPivot().Position + Vector3.new(0, 1, options.distance), true)
        end
        return
    end
    local combat = player:FindFirstChild("CombatTarget")
    if now - lastAttack >= 1 and (not combat or (combat :: any).Value ~= target) then
        lastAttack = now
        send("AttackTarget", target)
    end
end
local function openStep(now)
    hub.OpenReady = false
    if not options.autoOpen and not hub.ManualOpen then return end
    local manual = hub.ManualOpen == true
    hub.ManualOpen = false
    local star = stars[options.star]
    if not star or star.world ~= (player:GetAttribute("CurrentWorld") or 1) or star.world > (snapshot.World or 1) then
        hub.OpenStatus = "Viaje para a ilha da estrela selecionada"; return
    end
    local part, r = starPart(star), root()
    if not part or not r then hub.OpenStatus = "Aguardando estrela/personagem"; return end
    local price = config.GetGachaPrice(star.world, star.id, snapshot.Passes and snapshot.Passes.VIP == true, workspace:FindFirstChild(star.map, true)) or star.cost
    if policy.RollBalance(snapshot) - options.reserve < price then hub.OpenStatus = "Aguardando Yen (preco " .. tostring(price) .. ")"; return end
    hub.OpenReady = true
    if (r.Position - part.Position).Magnitude > 15 then
        hub.OpenStatus = "Aproximando da estrela"
        if options.approachStar and now - lastMove > 1 then
            lastMove = now; moveNear(part.Position + Vector3.new(0, 0, 7), true)
        end
        if manual then notify("Aproxime-se e clique em Abrir uma vez novamente.") end
        return
    end
    if options.maxOpens > 0 and hub.Opens - (hub.OpenStart or 0) >= options.maxOpens then
        options.autoOpen = false; hub.Controls.autoOpen:Set(false, true)
        hub.OpenStatus = "Limite de aberturas atingido"; return
    end
    local count = snapshot.Multipliers and snapshot.Multipliers.Opens or 1
    if #(snapshot.Inventory or {}) + count > (snapshot.Capacity or 100) then
        hub.OpenStatus = "Inventario cheio"
        if not options.pauseFull then options.autoOpen = false; hub.Controls.autoOpen:Set(false, true) end
        return
    end
    if player:GetAttribute("InitialLoading") or player:GetAttribute("StarDropInProgress") or player:GetAttribute("GameMenuOpen") or reveal.IsPlaying() then
        hub.OpenStatus = "Aguardando animacao/menu do jogo"; return
    end
    if pending or now < retryAfter or now - lastOpen < options.openDelay then
        hub.OpenStatus = "Aguardando proxima abertura"
        if pending and now - lastOpen > 18 then pending = false; retryAfter = now + 5; send("StarRollFinished") end
        return
    end
    pending = true; lastOpen = now
    hub.OpenStatus = "Abrindo " .. options.star
    send("Gacha", star.world, star.id)
end
local function refreshStatus()
    setthreadidentity(8)
    refreshFuseSummary()
    local inv, names = snapshot.Inventory or {}, {}
    for _, f in ipairs(inv) do if f.Equipped then table.insert(names, tostring(f.Name) .. " Lv." .. tostring(f.Level) .. " | DMG " .. tostring(f.Damage)) end end
    invConsole:Set("Equipados: " .. tostring(snapshot.EquippedCount or #names) .. "/" .. tostring(snapshot.EquipCapacity or 3) .. "\n" .. table.concat(names, "\n"))
    local world = player:GetAttribute("CurrentWorld") or 1
    local p = quests.Progress(snapshot, world)
    local q = config.IslandQuests and config.IslandQuests[world]
    local mission = q and q.Missions[(p.Completed or 0) + 1]
    local lines = {"Ilha " .. tostring(world) .. " | Missoes completas: " .. tostring(p.Completed or 0)}
    if p.Active and mission then
        for _, objective in ipairs(quests.Objectives(config, world, mission, p.Current)) do
            table.insert(lines, objective.Name .. ": " .. objective.Count .. "/" .. objective.Required)
        end
    else table.insert(lines, "Nenhuma missao ativa") end
    setthreadidentity(8)
    questConsole:Set(table.concat(lines, "\n"))
    trialText:Set("Estado: "..tostring(hub.Trial.Phase).."\n"..hub.TrialStatus.."\nSala: "..tostring(player:GetAttribute("TrialRoom") or "-").."\nFarm anterior preservado: "..(hub.Trial.Context and "Sim" or "Aguardando entrada"))
    local rState = riftState and riftState:GetAttribute("State") or "WAITING"
    local rWorldName = riftState and riftState:GetAttribute("WorldName") or "-"
    local rBossName = riftState and riftState:GetAttribute("BossName") or "-"
    local serverNow = workspace:GetServerTimeNow()
    local rTimerLine = "Proximo Rift: " .. formatDuration((riftState and riftState:GetAttribute("NextAt") or serverNow) - serverNow)
    if rState == "FORMING" then
        rTimerLine = "Portal fecha em: " .. formatDuration((riftState:GetAttribute("PortalClosesAt") or serverNow) - serverNow)
    elseif rState == "ACTIVE" then
        rTimerLine = "Tempo restante: " .. formatDuration((riftState:GetAttribute("EndsAt") or serverNow) - serverNow)
    elseif rState == "PREPARING" then
        rTimerLine = "Preparando arena..."
    end
    riftText:Set("Estado: " .. tostring(hub.Rift.Phase) .. " (Servidor: " .. tostring(rState) .. ")\n"
        .. hub.RiftStatus .. "\nIlha/Boss: " .. tostring(rWorldName) .. " | " .. tostring(rBossName)
        .. "\n" .. rTimerLine
        .. "\nFarm anterior preservado: " .. (hub.Rift.Context and "Sim" or "Aguardando entrada"))
    local cData = hub.Castle and hub.Castle.Data
    local cStartsAt = castleEntranceState and tonumber(castleEntranceState:GetAttribute("StartsAt")) or 0
    local cTimerLine = cStartsAt > serverNow
        and ("Entrada fecha em: " .. formatDuration(cStartsAt - serverNow))
        or ("Abre toda hora no minuto :" .. string.format("%02d", castleEntranceConfig.StartMinute or 20))
    castleText:Set("Estado: " .. tostring(hub.Castle.Phase) .. " | Wave: " .. tostring(cData and cData.Wave or "-")
        .. "\n" .. hub.CastleStatus
        .. "\nCompletas: " .. tostring(cData and cData.Completed or 0) .. " | Coins: " .. tostring(cData and cData.Coins or 0)
        .. "\n" .. cTimerLine
        .. "\nFarm anterior preservado: " .. (hub.Castle.Context and "Sim" or "Aguardando entrada"))
    local rollBalance = policy.RollBalance(snapshot)
    setthreadidentity(8)
    status:Set(string.format("Ilha: %s | Yen: %s | Yen para estrelas: %s\nInventario: %d/%d | Equipados: %s/%s\nAuto Attack: %s\nAutofarm: %s\nAuto open: %s\nTrial: %s\nRift: %s\nCastle: %s\nBrawlers abertos nesta sessao: %d\nVariacao de Yen: %+d | Tempo: %ds\nParar tudo: F8 | Mostrar/esconder: Right Ctrl",
        tostring(world), tostring(snapshot.Yen or 0), tostring(rollBalance), #inv, snapshot.Capacity or 100,
        tostring(snapshot.EquippedCount or 0), tostring(snapshot.EquipCapacity or 3), hub.AttackStatus, hub.FarmStatus, hub.OpenStatus, hub.TrialStatus, hub.RiftStatus, hub.CastleStatus, hub.Opens,
        (snapshot.Yen or 0) - hub.InitialYen, math.floor(os.clock() - hub.Started)))
end
local lastSlow, lastUI, lastEquip = 0, 0, 0
task.spawn(function()
    while hub.Alive and not window.unloaded do
        setthreadidentity(8)
        local now = os.clock()
        local ok, err = pcall(function()
            local h = humanoid()
            if h then
                if oldWalk[h] == nil then oldWalk[h] = h.WalkSpeed end
                if options.customWalk then h.WalkSpeed = options.walk end
            end
            trialStep(now)
            riftStep(now)
            castleStep(now)
            local riftBusy = hub.Rift:IsBusy() or insideRift()
            local trialBusy = hub.Trial:IsBusy() or insideTrial()
            local castleBusy = hub.Castle:IsBusy() or insideCastle()
            local normal = not trialBusy and not riftBusy and not castleBusy
            hub.Fuse:Step(fuseView(now, not normal or player:GetAttribute("InitialLoading") == true or player:GetAttribute("RiftRewardInProgress") == true))
            hub.ManualFuse = false
            if normal then
                openStep(now)
                autoAttackStep(now)
                farmStep(now)
            else
                local pauseReason = castleBusy and "Pausado para castelo" or (riftBusy and "Pausado para rift" or "Pausado para trial")
                hub.FarmStatus = options.farm and pauseReason or "Desligado"
                hub.AttackStatus = options.autoAttack and pauseReason or "Desligado"
                hub.OpenStatus = options.autoOpen and pauseReason or "Desligado"
            end
            if normal and options.click and now - lastClick >= 1 / options.cps then
                local target = player:FindFirstChild("CombatTarget")
                if target and validEnemy((target :: any).Value) then send("DPC"); lastClick = now end
            end
            if now - lastSlow > 5 then
                lastSlow = now
                if options.autoClaim then claimReady() end
                if normal and options.autoQuest then
                    local world = player:GetAttribute("CurrentWorld") or 1
                    local p = quests.Progress(snapshot, world)
                    local def = config.IslandQuests and config.IslandQuests[world]
                    if def and not p.Active and (p.Completed or 0) < #def.Missions then send("AcceptIslandQuest", world) end
                end
            end
            if options.autoEquip and now - lastEquip > 10 then lastEquip = now; send("EquipBest") end
            if now - lastUI > 1 then lastUI = now; refreshStatus() end
        end)
        if not ok then
            hub.Errors += 1
            hub.Status = tostring(err)
            if hub.Errors <= 4 then log:Append("Erro: " .. tostring(err)); warn("[ABR]", err) end
            if hub.Errors >= 4 then stopAll(); break end
        end
        task.wait(0.1)
    end
    if hub.Alive then hub.Cleanup() end
end)
connect(player:GetAttributeChangedSignal("CurrentWorld"), function() hub.Target = nil; refreshEnemies() end)
log:Append("Menu carregado. Ative as automacoes nas respectivas abas.")
notify("Menu pronto. Auto Trial e Auto Rift disponiveis; F8 para parar tudo; Right Ctrl mostra/esconde.")
return "Anime Brawlers Hub carregado"
