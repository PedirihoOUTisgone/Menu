local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local PPS = game:GetService("ProximityPromptService")
local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
LocalPlayer = Players.LocalPlayer
end
local playerGui = LocalPlayer:WaitForChild("PlayerGui")
local function getCamera() return workspace.CurrentCamera end
local function N(c, p, pai)
local o = Instance.new(c)
for k, v in pairs(p) do o[k] = v end
o.Parent = pai
return o
end
local function T(p, pai) p.BackgroundTransparency = 1 return N("TextLabel", p, pai) end
local function C(r, g, b) return Color3.fromRGB(r, g, b) end
local function cantos(pai, off, esc) return N("UICorner", {CornerRadius = UDim.new(esc or 0, off or 0)}, pai) end
local function contorno(pai, cor, esp, tr) return N("UIStroke", {Color = cor, Thickness = esp, Transparency = tr or 0}, pai) end
local function lista(pai, pad, extra)
extra = extra or {}
extra.Padding = UDim.new(0, pad)
extra.SortOrder = Enum.SortOrder.LayoutOrder
return N("UIListLayout", extra, pai)
end
local BRANCO, PRETO = C(255, 255, 255), C(0, 0, 0)
local ROXO, ROXO_ESP, DOURADO = C(170, 60, 255), C(168, 85, 247), C(255, 200, 40)
local FUNDO, CINZA, VERDE = C(30, 36, 46), C(180, 190, 205), C(34, 197, 94)
for _, nome in ipairs({"AdmMenuCustomGui", "MiraNicoleBordaGui", "MiraNicoleAvisoGui", "EspGuiADM", "NotificacaoJogadoresGui"}) do
local velho = playerGui:FindFirstChild(nome)
if velho then velho:Destroy() end
end
local velhoHl = workspace:FindFirstChild("EspHighlightsADM")
if velhoHl then velhoHl:Destroy() end
local MAX_NOTIFS, TEMPO_NOTIF = 5, 5
local NotifGui = N("ScreenGui", {Name = "NotificacaoJogadoresGui", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 999970}, playerGui)
local NotifLista = N("Frame", {Name = "NotifLista", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.fromOffset(220, 160), Active = false}, NotifGui)
lista(NotifLista, 3, {HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Top})
local SomNotif = N("Sound", {Name = "SomNotif", SoundId = "rbxassetid://3442983711", Volume = 1}, NotifGui)
local SomSaida = N("Sound", {Name = "SomSaida", SoundId = "rbxassetid://96334570383985", Volume = 1}, NotifGui)
local contadorNotif, notifsAtivas = 0, {}
local function removerNotif(item)
local i = table.find(notifsAtivas, item)
if i then table.remove(notifsAtivas, i) end
if item and item.Parent then item:Destroy() end
end
local function mostrarNotificacao(nome, userId, entrou)
contadorNotif += 1
local som = entrou and SomNotif or SomSaida
pcall(function() som.TimePosition = 0 som:Play() end)
local Item = N("Frame", {Name = "Notif_" .. tostring(nome), AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 0, 26), BackgroundColor3 = C(20, 24, 30), BackgroundTransparency = 0.3, BorderSizePixel = 0, LayoutOrder = contadorNotif}, NotifLista)
lista(Item, 5, {FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center})
N("UIPadding", {PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 8)}, Item)
cantos(Item, 8)
local Foto = N("ImageLabel", {Name = "Foto", Size = UDim2.fromOffset(20, 20), BackgroundColor3 = C(50, 56, 66), BorderSizePixel = 0, Image = "", LayoutOrder = 1}, Item)
cantos(Foto, 0, 1)
local Texto = T({Name = "Texto", AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 0, 20), RichText = true, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = BRANCO, LayoutOrder = 2,
Text = string.format('%s  <font color="%s"><b>%s</b></font>', tostring(nome), entrou and "#4ADE80" or "#F87171", entrou and "entrou" or "saiu")}, Item)
task.spawn(function()
local ok, img = pcall(Players.GetUserThumbnailAsync, Players, userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
if ok and img and Foto.Parent then Foto.Image = img end
end)
table.insert(notifsAtivas, Item)
if #notifsAtivas > MAX_NOTIFS then removerNotif(notifsAtivas[1]) end
task.delay(TEMPO_NOTIF, function()
if not Item.Parent then return end
local info = TweenInfo.new(0.4)
local t1 = TweenService:Create(Item, info, {BackgroundTransparency = 1})
TweenService:Create(Foto, info, {ImageTransparency = 1, BackgroundTransparency = 1}):Play()
TweenService:Create(Texto, info, {TextTransparency = 1}):Play()
t1:Play()
t1.Completed:Wait()
removerNotif(Item)
end)
end
Players.PlayerAdded:Connect(function(p) if p ~= LocalPlayer then mostrarNotificacao(p.Name, p.UserId, true) end end)
Players.PlayerRemoving:Connect(function(p) if p ~= LocalPlayer then mostrarNotificacao(p.Name, p.UserId, false) end end)
local EspAtivo, EspObjetos = false, {}
local EspGui = N("ScreenGui", {Name = "EspGuiADM", ResetOnSpawn = false, IgnoreGuiInset = true, Enabled = false}, playerGui)
local HighlightsFolder = N("Folder", {Name = "EspHighlightsADM"}, workspace)
local function corPorVida(hp, maxHp)
if hp <= 0 then return ROXO_ESP end
local pct = (hp / math.max(maxHp, 1)) * 100
if pct > 60 then return VERDE elseif pct >= 30 then return C(234, 179, 8) end
return C(239, 68, 68)
end
local function criarEsp(player)
if player == LocalPlayer or EspObjetos[player] then return end
local Box = N("Frame", {Name = "Box_" .. player.Name, BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false}, EspGui)
contorno(Box, C(192, 132, 252), 2)
EspObjetos[player] = {
Highlight = N("Highlight", {Name = "Hl_" .. player.Name, FillColor = ROXO_ESP, OutlineColor = ROXO_ESP, FillTransparency = 0.55, OutlineTransparency = 0, Enabled = false}, HighlightsFolder),
Box = Box,
Label = T({Font = Enum.Font.GothamBold, TextSize = 13, RichText = true, TextStrokeTransparency = 0.2, TextColor3 = BRANCO, Size = UDim2.new(0, 260, 0, 22), AnchorPoint = Vector2.new(0.5, 1), Visible = false}, EspGui),
UltimoTexto = "", UltimoChar = nil,
}
end
local function removerEsp(player)
local d = EspObjetos[player]
if d then
d.Highlight:Destroy() d.Box:Destroy() d.Label:Destroy()
EspObjetos[player] = nil
end
end
for _, p in ipairs(Players:GetPlayers()) do criarEsp(p) end
Players.PlayerAdded:Connect(criarEsp)
Players.PlayerRemoving:Connect(removerEsp)
local function setEspEstado(estado)
EspAtivo = estado
EspGui.Enabled = estado
for _, d in pairs(EspObjetos) do
d.Highlight.Enabled = estado and d.UltimoChar ~= nil
if not estado then d.Box.Visible = false d.Label.Visible = false end
end
end
local AmigosIds, AmigosCache = {}, {}
local atualizarVisualAmigo = nil
local function ehAmigo(player)
if player == LocalPlayer then return false end
if AmigosIds[player.UserId] then return true end
local c = AmigosCache[player]
return c == nil or c == true
end
local function verificarAmizade(player)
if player == LocalPlayer then return end
task.spawn(function()
local ok, r = pcall(function() return LocalPlayer:IsFriendsWith(player.UserId) end)
if ok then AmigosCache[player] = (r == true)
elseif AmigosCache[player] == nil then AmigosCache[player] = false end
if atualizarVisualAmigo then atualizarVisualAmigo(player) end
end)
end
local function atualizarTodosAmigos()
local ok, pags = pcall(function() return Players:GetFriendsAsync(LocalPlayer.UserId) end)
if ok and pags then
local novos = {}
for _ = 1, 50 do
local okPag, itens = pcall(function() return pags:GetCurrentPage() end)
if not okPag or not itens then break end
for _, item in ipairs(itens) do novos[item.Id] = true end
if pags.IsFinished or not pcall(function() pags:AdvanceToNextPageAsync() end) then break end
end
AmigosIds = novos
end
for _, p in ipairs(Players:GetPlayers()) do verificarAmizade(p) end
end
Players.PlayerAdded:Connect(verificarAmizade)
task.spawn(function()
while true do
atualizarTodosAmigos()
task.wait(10)
end
end)
local mira, caminhoMira, escolhendo, ligado, miraCabeca, alvo = nil, nil, false, false, false, nil
local ultimaBusca, cantoFrac = 0, Vector2.new(0, 0)
local ultimoToque = {tempo = 0, pos = Vector2.new(0, 0)}
local JANELA_DUPLO, INTERVALO_BUSCA = 0.4, 0.15
local NOMES_BLOQUEADOS = {}
for _, n in ipairs({"JumpButton", "ThumbstickFrame", "DynamicThumbstickFrame", "TouchControlFrame", "DynamicThumbstick", "Thumbstick", "TouchGui", "MiraNicoleBordaGui", "MiraNicoleAvisoGui", "AdmMenuCustomGui", "EspGuiADM", "NotificacaoJogadoresGui"}) do
NOMES_BLOQUEADOS[n] = true
end
local function bloqueado(obj)
while obj and obj ~= game do
if NOMES_BLOQUEADOS[obj.Name] then return true end
obj = obj.Parent
end
return false
end
local function pegarCaminho(obj)
local l = {}
while obj and obj ~= playerGui do
table.insert(l, 1, obj.Name)
obj = obj.Parent
end
return obj == playerGui and l or nil
end
local function acharPorCaminho(l)
if not l then return nil end
local atual = playerGui
for _, nome in ipairs(l) do
atual = atual:FindFirstChild(nome)
if not atual then return nil end
end
return atual
end
local bordaGui = N("ScreenGui", {Name = "MiraNicoleBordaGui", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 999990}, playerGui)
local borda = N("Frame", {BackgroundTransparency = 1, Active = false, Visible = false}, bordaGui)
contorno(borda, C(0, 120, 255), 3)
local marcador = N("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(8, 8), BackgroundColor3 = C(255, 60, 60), BorderSizePixel = 0, Active = false, Visible = false}, bordaGui)
cantos(marcador, 0, 1)
local function pontoDoCanto()
if not mira then return Vector2.zero end
return mira.AbsolutePosition + mira.AbsoluteSize * cantoFrac
end
local avisoGui = N("ScreenGui", {Name = "MiraNicoleAvisoGui", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 999999}, playerGui)
local avisoLabel = N("TextLabel", {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 12), Size = UDim2.fromOffset(280, 34), BackgroundColor3 = PRETO, TextColor3 = BRANCO, Font = Enum.Font.GothamBold, TextSize = 15, Visible = false, Active = false}, avisoGui)
contorno(avisoLabel, ROXO, 2)
local avisoId = 0
local function aviso(texto, tempo)
avisoId += 1
local meu = avisoId
avisoLabel.Text = texto
avisoLabel.Visible = true
task.delay(tempo or 3, function()
if avisoId == meu then avisoLabel.Visible = false end
end)
end
local function pegarObjetoEm(pos)
local cam = getCamera()
if not cam then return nil end
local objs = playerGui:GetGuiObjectsAtPosition(pos.X, pos.Y)
for _, o in ipairs(objs) do
if o:FindFirstAncestor("AdmMenuCustomGui") or o:FindFirstAncestor("MiraNicoleAvisoGui") then return nil end
end
local areaTela = cam.ViewportSize.X * cam.ViewportSize.Y
local melhor, melhorArea = nil, math.huge
for _, obj in ipairs(objs) do
if obj:IsA("GuiObject") and obj.Visible and not bloqueado(obj) then
local area = obj.AbsoluteSize.X * obj.AbsoluteSize.Y
if area > 0 and area < areaTela * 0.6 and area < melhorArea then melhor, melhorArea = obj, area end
end
end
return melhor
end
local opcaoSelecionar, opcaoMiraCabeca, MainFrame
UIS.InputBegan:Connect(function(input)
if not escolhendo then return end
if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
local pos = Vector2.new(input.Position.X, input.Position.Y)
local obj = pegarObjetoEm(pos)
if not obj then ultimoToque.tempo = 0 return end
local agora = os.clock()
if (agora - ultimoToque.tempo) <= JANELA_DUPLO and (pos - ultimoToque.pos).Magnitude <= 60 then
ultimoToque.tempo = 0
escolhendo = false
mira = obj
caminhoMira = pegarCaminho(obj)
if opcaoSelecionar then opcaoSelecionar.set(false) end
if MainFrame then MainFrame.Visible = true end
aviso("Mira escolhida!")
else
ultimoToque.tempo, ultimoToque.pos = agora, pos
end
end)
local function pegarTronco(char)
return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
end
local function pegarParteAlvo(p)
local char = p.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
if not hum or hum.Health <= 0 then return nil end
if ligado and miraCabeca then return char:FindFirstChild("Head") or pegarTronco(char) end
return pegarTronco(char)
end
local function temVisao(parteAlvo)
local cam = getCamera()
if not cam then return false end
local origem, ignorar = cam.CFrame.Position, {}
for _, p in ipairs(Players:GetPlayers()) do
if p.Character then ignorar[#ignorar + 1] = p.Character end
end
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.IgnoreWater = true
local destino = parteAlvo.Position
for _ = 1, 4 do
params.FilterDescendantsInstances = ignorar
local r = workspace:Raycast(origem, destino - origem, params)
if not r then return true end
local parte = r.Instance
if parte.Transparency >= 0.95 or (not parte.CanCollide and parte.Transparency > 0.5) then
ignorar[#ignorar + 1] = parte
else
return false
end
end
return false
end
local function posicaoNaTela(p)
local cam = getCamera()
local parteAlvo = cam and pegarParteAlvo(p)
if not parteAlvo then return nil end
local v, naTela = cam:WorldToViewportPoint(parteAlvo.Position)
if not naTela or v.Z <= 0 or not temVisao(parteAlvo) then return nil end
return Vector2.new(v.X, v.Y)
end
local function escolherNovoAlvo()
local cam = getCamera()
if not cam then return nil end
local centro = cam.ViewportSize / 2
local melhor, melhorDist = nil, math.huge
for _, p in ipairs(Players:GetPlayers()) do
if p ~= LocalPlayer and not ehAmigo(p) then
local pos = posicaoNaTela(p)
if pos then
local d = (pos - centro).Magnitude
if d < melhorDist then melhor, melhorDist = p, d end
end
end
end
return melhor
end
local carroAtivo, carroSeat, carroWeld = false, nil, nil
local connPuloCarro, connLoopCarro = nil, nil
local function destruirSeatDebug()
if carroWeld and carroWeld.Parent then carroWeld:Destroy() end
carroWeld = nil
if carroSeat and carroSeat.Parent then carroSeat:Destroy() end
carroSeat = nil
end
local function limparCarroDebug()
carroAtivo = false
if connPuloCarro then connPuloCarro:Disconnect() connPuloCarro = nil end
if connLoopCarro then connLoopCarro:Disconnect() connLoopCarro = nil end
destruirSeatDebug()
end
local function forcarSentarNoSeat(seat, hum)
if not (seat and seat.Parent and hum and hum.Parent) then return end
pcall(function()
hum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
seat:Sit(hum)
end)
if hum.SeatPart ~= seat then
pcall(function() hum.SeatPart = seat end)
end
if not hum.Sit then
pcall(function() hum:ChangeState(Enum.HumanoidStateType.Seated) end)
hum.Sit = true
end
end
local function criarSeatDebug(hum, root)
if not (hum and root and hum.Parent and root.Parent) then return nil, nil end
local seat = N("Seat", {
Name = "CarroDebugSeat",
Size = Vector3.new(3.2, 0.5, 3.2),
Color = ROXO_ESP,
Material = Enum.Material.SmoothPlastic,
Transparency = 0.25,
CanCollide = true,
CanTouch = true,
CanQuery = false,
Massless = true,
Anchored = false,
TopSurface = Enum.SurfaceType.Smooth,
BottomSurface = Enum.SurfaceType.Smooth,
CFrame = root.CFrame * CFrame.new(0, -2.5, 0),
}, workspace)
forcarSentarNoSeat(seat, hum)
local weld = N("WeldConstraint", {
Part0 = root,
Part1 = seat,
}, seat)
return seat, weld
end
local function garantirSeatDebug(hum, root)
if not (hum and root and hum.Parent and root.Parent and hum.Health > 0) then return end
if not carroSeat or not carroSeat.Parent or not carroSeat:IsDescendantOf(workspace) then
destruirSeatDebug()
carroSeat, carroWeld = criarSeatDebug(hum, root)
return
end
pcall(function()
carroSeat.Anchored = false
carroSeat.CanCollide = true
carroSeat.CanTouch = true
carroSeat.Massless = true
if carroSeat.Parent ~= workspace then
carroSeat.Parent = workspace
end
end)
if not carroWeld or not carroWeld.Parent or carroWeld.Part0 ~= root or carroWeld.Part1 ~= carroSeat then
if carroWeld and carroWeld.Parent then carroWeld:Destroy() end
carroSeat.CFrame = root.CFrame * CFrame.new(0, -2.5, 0)
carroWeld = N("WeldConstraint", {
Part0 = root,
Part1 = carroSeat,
}, carroSeat)
end
if not hum.Sit or hum.SeatPart ~= carroSeat then
forcarSentarNoSeat(carroSeat, hum)
end
end
local function ativarCarroDebug()
local char = LocalPlayer.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
local root = char and char:FindFirstChild("HumanoidRootPart")
if not (char and hum and root) then
aviso("Personagem não encontrado", 2)
return
end
limparCarroDebug()
carroAtivo = true
garantirSeatDebug(hum, root)
connLoopCarro = RunService.Heartbeat:Connect(function()
if not carroAtivo then return end
local c = LocalPlayer.Character
local h = c and c:FindFirstChildOfClass("Humanoid")
local r = c and c:FindFirstChild("HumanoidRootPart")
if not (c and h and r and h.Health > 0) then
limparCarroDebug()
return
end
garantirSeatDebug(h, r)
end)
connPuloCarro = UIS.JumpRequest:Connect(function()
local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
if h and h.Parent then
h.Sit = false
pcall(function() h:ChangeState(Enum.HumanoidStateType.GettingUp) end)
end
limparCarroDebug()
end)
aviso("Seat ativo! Pule para sair.", 2.5)
end
local ALTURA_SUBTERRANEA, VELOCIDADE_SUBTERRANEA, OFFSET_FINAL = 10, 24, 1
local FASE_BAIXO, FASE_HORIZONTAL, FASE_SUBINDO, FASE_CHEGOU = 1, 2, 3, 4
local PROXIMA_FASE = {
[FASE_BAIXO] = {FASE_HORIZONTAL, "Indo até o botão de interação..."},
[FASE_HORIZONTAL] = {FASE_SUBINDO, "Subindo até o botão de interação..."},
[FASE_SUBINDO] = {FASE_CHEGOU, "Cheguei no botão! (parado)"},
}
local faseAtual = nil
local CF_DEITADO = CFrame.Angles(math.rad(90), 0, 0)
local function cfDeitado(pos) return CFrame.new(pos) * CF_DEITADO end
local promptSelecionado, destinoVirtual, destinoRec, estadoOriginalChar = nil, nil, nil, nil
local atualizarVisualListaPrompts = nil
local function posDe(inst)
if not inst then return nil end
if inst:IsA("BasePart") then return inst.Position end
if inst:IsA("Attachment") then return inst.WorldPosition end
if inst:IsA("Model") then
if inst.PrimaryPart then return inst.PrimaryPart.Position end
local ok, pivot = pcall(function() return inst:GetPivot().Position end)
if ok then return pivot end
end
return nil
end
local function obterPosicaoPrompt(prompt)
if not prompt or not prompt.Parent then return nil end
local p = posDe(prompt.Parent)
if p then return p end
local parte = prompt:FindFirstAncestorWhichIsA("BasePart")
return parte and parte.Position or nil
end
local NOMES_GENERICOS = {}
for _, n in ipairs({"prompt", "proximityprompt", "part", "attachment", "meshpart", "union", "model", "handle"}) do
NOMES_GENERICOS[n] = true
end
local function nomeDoPrompt(prompt)
local nome = prompt.ObjectText
if nome == nil or nome == "" then
local atual, passos = prompt.Parent, 0
nome = nil
while atual and atual ~= workspace and passos < 4 do
if not NOMES_GENERICOS[string.lower(atual.Name)] then nome = atual.Name break end
atual = atual.Parent
passos += 1
end
nome = nome or (prompt.Parent and prompt.Parent.Name or "Sem nome")
end
local acao = prompt.ActionText
if acao == nil or acao == "" then acao = "Interagir" end
return nome, acao
end
local NOME_FIXADO_EXIBIDO, DISTANCIA_ROTULO = "Mercado Negro", 10
local MemoriaFixados = {}
local function contemFixado(txt)
if type(txt) ~= "string" or txt == "" then return false end
local t = string.gsub(string.gsub(string.lower(txt), "<[^>]->", ""), "[^%a]", "")
if t == "" then return false end
return string.find(t, "mercadonegro", 1, true) or string.find(t, "blackmarket", 1, true)
or (string.find(t, "ercado", 1, true) and string.find(t, "egro", 1, true)) or false
end
local function ehFixado(prompt, letreiros, rapido)
if contemFixado(prompt.ObjectText) or contemFixado(prompt.ActionText) or contemFixado(prompt.Name) or contemFixado((nomeDoPrompt(prompt))) then
return true
end
local atual, nivel = prompt.Parent, 0
while atual and atual ~= workspace and nivel < 4 do
if contemFixado(atual.Name) then return true end
if not rapido and (atual:IsA("Model") or atual:IsA("BasePart") or atual:IsA("Attachment")) then
local alvoAtual = atual
local ok, desc = pcall(function() return alvoAtual:GetDescendants() end)
if ok and #desc <= 200 then
for _, d in ipairs(desc) do
if contemFixado(d.Name) then return true end
if d:IsA("Humanoid") and contemFixado(d.DisplayName) then return true end
if (d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox")) and contemFixado(d.Text) then return true end
end
end
end
atual = atual.Parent
nivel += 1
end
if not rapido and letreiros then
local pos = obterPosicaoPrompt(prompt)
if pos then
for _, p in ipairs(letreiros) do
if (pos - p).Magnitude <= DISTANCIA_ROTULO then return true end
end
end
end
return false
end
local function registrarFixado(prompt)
local pos = obterPosicaoPrompt(prompt)
if not pos then return nil end
for _, rec in ipairs(MemoriaFixados) do
if rec.prompt == prompt or (rec.pos - pos).Magnitude < 6 then
rec.prompt, rec.pos = prompt, pos
return rec
end
end
local rec = {prompt = prompt, pos = pos}
table.insert(MemoriaFixados, rec)
return rec
end
PPS.PromptShown:Connect(function(prompt)
if ehFixado(prompt, {}, false) then registrarFixado(prompt) end
end)
local AUTO_COLETA, VELOCIDADE_COLETA = false, 50
local INTERVALO_PERTO, MAX_POR_QUADRO = 0.25, 25
local PromptsCache, PromptsPerto = {}, {}
local HoldOriginal = setmetatable({}, {__mode = "k"})
local function registrarPrompt(d)
PromptsCache[d] = true
if ehFixado(d, {}, true) then registrarFixado(d) end
end
for _, d in ipairs(workspace:GetDescendants()) do
if d:IsA("ProximityPrompt") then registrarPrompt(d) end
end
workspace.DescendantAdded:Connect(function(d)
if d:IsA("ProximityPrompt") then
PromptsCache[d] = true
task.defer(function()
if d.Parent and ehFixado(d, {}, true) then registrarFixado(d) end
end)
end
end)
workspace.DescendantRemoving:Connect(function(d)
if d:IsA("ProximityPrompt") then PromptsCache[d] = nil HoldOriginal[d] = nil end
end)
local function coletarPrompt(prompt)
if not prompt or not prompt.Parent then return end
if prompt.HoldDuration > 0 then
if HoldOriginal[prompt] == nil then HoldOriginal[prompt] = prompt.HoldDuration end
pcall(function() prompt.HoldDuration = 0 end)
end
if typeof(fireproximityprompt) == "function" then
pcall(fireproximityprompt, prompt)
else
task.spawn(function()
pcall(function()
prompt:InputHoldBegin()
task.wait(0.05)
if prompt.Parent then prompt:InputHoldEnd() end
end)
end)
end
end
local function restaurarHoldDuration()
for prompt, original in pairs(HoldOriginal) do
if prompt and prompt.Parent then pcall(function() prompt.HoldDuration = original end) end
end
table.clear(HoldOriginal)
end
task.spawn(function()
while true do
task.wait(INTERVALO_PERTO)
if AUTO_COLETA then
local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
local novos = {}
if root then
local contador = 0
for prompt in pairs(PromptsCache) do
contador += 1
if contador % 150 == 0 then task.wait() end
if prompt and prompt.Parent and prompt.Enabled then
local pos = obterPosicaoPrompt(prompt)
if pos and (root.Position - pos).Magnitude <= prompt.MaxActivationDistance + 1 then
novos[#novos + 1] = prompt
end
end
end
end
PromptsPerto = novos
elseif #PromptsPerto > 0 then
PromptsPerto = {}
end
end
end)
local acumuladorColeta, cursorColeta = 0, 1
RunService.Heartbeat:Connect(function(dt)
if not AUTO_COLETA then return end
local total = #PromptsPerto
if total == 0 then return end
acumuladorColeta += dt
local t = 1 - (math.clamp(VELOCIDADE_COLETA, 0, 100) / 100)
if acumuladorColeta < 0.5 * t * t then return end
acumuladorColeta = 0
local vezes = 1 + math.floor(math.clamp(VELOCIDADE_COLETA, 0, 100) / 50)
for _ = 1, math.min(total, MAX_POR_QUADRO) do
if cursorColeta > total then cursorColeta = 1 end
local prompt = PromptsPerto[cursorColeta]
cursorColeta += 1
if prompt and prompt.Parent and prompt.Enabled then
for _ = 1, vezes do coletarPrompt(prompt) end
end
end
end)
local function salvarEstadoPersonagem(char, hum)
local col = {}
for _, d in ipairs(char:GetDescendants()) do
if d:IsA("BasePart") then col[d] = d.CanCollide end
end
return {char = char, hum = hum, colisao = col, platformStand = hum.PlatformStand, autoRotate = hum.AutoRotate}
end
local function restaurarPersonagem()
local e = estadoOriginalChar
if e then
if e.char and e.char.Parent then
for part, cc in pairs(e.colisao) do
if part and part.Parent then part.CanCollide = cc end
end
end
if e.hum and e.hum.Parent then
e.hum.PlatformStand = e.platformStand
e.hum.AutoRotate = e.autoRotate
pcall(function() e.hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
end
estadoOriginalChar = nil
end
local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
if root then
root.Anchored = false
root.CFrame = CFrame.new(root.Position)
root.AssemblyLinearVelocity = Vector3.zero
root.AssemblyAngularVelocity = Vector3.zero
end
end
local function limparSelecao()
promptSelecionado, destinoVirtual, destinoRec = nil, nil, nil
end
local function pararMovimento(texto)
limparSelecao()
faseAtual = nil
restaurarPersonagem()
if texto then aviso(texto, 2.5) end
if atualizarVisualListaPrompts then atualizarVisualListaPrompts() end
end
local function iniciarMovimento()
faseAtual = FASE_BAIXO
local char = LocalPlayer.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
local root = char and char:FindFirstChild("HumanoidRootPart")
if char and hum and root then
estadoOriginalChar = salvarEstadoPersonagem(char, hum)
hum.PlatformStand = true
hum.AutoRotate = false
root.Anchored = false
root.AssemblyLinearVelocity = Vector3.zero
root.AssemblyAngularVelocity = Vector3.zero
root.CFrame = cfDeitado(root.Position)
end
end
local function selecionarPrompt(prompt)
if promptSelecionado == prompt then pararMovimento("Movimento subterrâneo desativado") return end
if not prompt or not prompt.Parent or not obterPosicaoPrompt(prompt) then
aviso("Botão de interação inválido ou removido", 2.5)
return
end
restaurarPersonagem()
limparSelecao()
promptSelecionado = prompt
iniciarMovimento()
aviso("Indo por baixo até: " .. nomeDoPrompt(prompt), 3)
if atualizarVisualListaPrompts then atualizarVisualListaPrompts() end
end
local function selecionarFixadoVirtual(rec)
if destinoRec == rec and faseAtual then pararMovimento("Movimento subterrâneo desativado") return end
if not rec or not rec.pos then aviso("Posição do Mercado Negro desconhecida", 2.5) return end
restaurarPersonagem()
limparSelecao()
destinoRec, destinoVirtual = rec, rec.pos
iniciarMovimento()
aviso("Indo até o Mercado Negro (ainda não carregou)", 3)
if atualizarVisualListaPrompts then atualizarVisualListaPrompts() end
end
LocalPlayer.CharacterAdded:Connect(function()
limparSelecao()
limparCarroDebug()
faseAtual, estadoOriginalChar = nil, nil
if atualizarVisualListaPrompts then atualizarVisualListaPrompts() end
end)
RunService.RenderStepped:Connect(function(dt)
local camera = getCamera()
if not camera then return end
if EspAtivo then
local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
for player, d in pairs(EspObjetos) do
local char = player.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
local root = char and char:FindFirstChild("HumanoidRootPart")
if d.UltimoChar ~= char then d.UltimoChar = char d.Highlight.Adornee = char end
d.Highlight.Enabled = char ~= nil
local sp, naTela
if char and root and hum then sp, naTela = camera:WorldToViewportPoint(root.Position) end
d.Box.Visible = naTela == true
d.Label.Visible = naTela == true
if naTela then
local hp = math.max(0, math.floor(hum.Health))
local maxHp = math.max(1, math.floor(hum.MaxHealth))
local dist = myRoot and math.floor((myRoot.Position - root.Position).Magnitude) or 0
local altura = math.clamp(2200 / math.max(sp.Z, 1), 36, 260)
local largura = altura * 0.6
d.Box.Size = UDim2.fromOffset(largura, altura)
d.Box.Position = UDim2.fromOffset(sp.X - largura / 2, sp.Y - altura / 2)
d.Label.Position = UDim2.fromOffset(sp.X, sp.Y - altura / 2 - 4)
local cor = corPorVida(hp, maxHp)
local texto = string.format('%dm | %s | <font color="#%02X%02X%02X"><b>%s</b></font>', dist, player.Name,
math.floor(cor.R * 255), math.floor(cor.G * 255), math.floor(cor.B * 255),
hp <= 0 and "MORTO" or (math.floor((hp / maxHp) * 100) .. "%"))
if texto ~= d.UltimoTexto then d.UltimoTexto = texto d.Label.Text = texto end
end
end
end
if (promptSelecionado or destinoVirtual) and faseAtual then
local char = LocalPlayer.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
local root = char and char:FindFirstChild("HumanoidRootPart")
if destinoRec and not promptSelecionado then
local rp = destinoRec.prompt
if rp and rp.Parent and rp:IsDescendantOf(workspace) then promptSelecionado = rp end
end
local alvoPos = (promptSelecionado and promptSelecionado.Parent and obterPosicaoPrompt(promptSelecionado)) or destinoVirtual
if not alvoPos then
pararMovimento("O botão de interação desapareceu")
elseif char and hum and root then
if not estadoOriginalChar then estadoOriginalChar = salvarEstadoPersonagem(char, hum) end
if faseAtual == FASE_CHEGOU then
if not root.Anchored then root.Anchored = true end
else
hum.PlatformStand = true
hum.AutoRotate = false
for _, d in ipairs(char:GetDescendants()) do
if d:IsA("BasePart") then d.CanCollide = false end
end
local atual = root.Position
local alvoFinal
if faseAtual == FASE_BAIXO then
alvoFinal = Vector3.new(atual.X, alvoPos.Y - ALTURA_SUBTERRANEA, atual.Z)
elseif faseAtual == FASE_HORIZONTAL then
alvoFinal = Vector3.new(alvoPos.X, atual.Y, alvoPos.Z)
else
alvoFinal = Vector3.new(alvoPos.X, alvoPos.Y + OFFSET_FINAL, alvoPos.Z)
end
local delta = alvoFinal - atual
local dist = delta.Magnitude
local passo = VELOCIDADE_SUBTERRANEA * math.min(dt, 0.05)
local novaPos
if dist <= passo or dist < 0.1 then
novaPos = alvoFinal
local prox = PROXIMA_FASE[faseAtual]
if prox then faseAtual = prox[1] aviso(prox[2], 2) end
else
novaPos = atual + delta.Unit * passo
end
root.AssemblyLinearVelocity = Vector3.zero
root.AssemblyAngularVelocity = Vector3.zero
root.CFrame = cfDeitado(novaPos)
if faseAtual == FASE_CHEGOU and not root.Anchored then root.Anchored = true end
end
end
end
if mira and not mira.Parent then
mira = acharPorCaminho(caminhoMira) or mira
end
local miraGui = mira and mira.Parent and mira:FindFirstAncestorWhichIsA("ScreenGui")
if not miraGui then
borda.Visible = false
marcador.Visible = false
return
end
local inset = miraGui.IgnoreGuiInset and Vector2.zero or GuiService:GetGuiInset()
if ligado then
if alvo and ehAmigo(alvo) then alvo = nil end
local pos = alvo and alvo.Parent and posicaoNaTela(alvo)
if not pos then
local agora = os.clock()
if agora - ultimaBusca >= INTERVALO_BUSCA then
ultimaBusca = agora
alvo = escolherNovoAlvo()
pos = alvo and posicaoNaTela(alvo)
end
end
if pos then
local d = (pos - inset) - pontoDoCanto()
local p = mira.Position
mira.Position = UDim2.new(p.X.Scale, p.X.Offset + d.X, p.Y.Scale, p.Y.Offset + d.Y)
end
end
borda.Visible = mira.Visible
marcador.Visible = mira.Visible
if mira.Visible then
bordaGui.IgnoreGuiInset = miraGui.IgnoreGuiInset
borda.Position = UDim2.fromOffset(mira.AbsolutePosition.X - 2, mira.AbsolutePosition.Y - 2)
borda.Size = UDim2.fromOffset(mira.AbsoluteSize.X + 4, mira.AbsoluteSize.Y + 4)
local pt = pontoDoCanto()
marcador.Position = UDim2.fromOffset(pt.X, pt.Y)
end
end)
local MenuGui = N("ScreenGui", {Name = "AdmMenuCustomGui", ResetOnSpawn = false, DisplayOrder = 999980, ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, playerGui)
local arrastando = nil
local function tornarArrastavel(handle, alvoFrame, aoClicar)
handle.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
arrastando = {alvo = alvoFrame, inicio = Vector2.new(input.Position.X, input.Position.Y), posInicial = alvoFrame.Position, moveu = false, input = input, aoClicar = aoClicar}
end
end)
end
UIS.InputChanged:Connect(function(input)
local a = arrastando
if not a then return end
if input == a.input or (input.UserInputType == Enum.UserInputType.MouseMovement and a.input.UserInputType == Enum.UserInputType.MouseButton1) then
local delta = Vector2.new(input.Position.X, input.Position.Y) - a.inicio
if delta.Magnitude > 5 then a.moveu = true end
if a.moveu then
local p = a.posInicial
a.alvo.Position = UDim2.new(p.X.Scale, p.X.Offset + delta.X, p.Y.Scale, p.Y.Offset + delta.Y)
end
end
end)
UIS.InputEnded:Connect(function(input)
local a = arrastando
if a and input == a.input then
arrastando = nil
if not a.moveu and a.aoClicar then a.aoClicar() end
end
end)
local ToggleBall = N("TextButton", {Name = "ToggleBall", Size = UDim2.new(0, 46, 0, 46), Position = UDim2.new(0, 24, 0, 140), BackgroundColor3 = C(20, 24, 30), BackgroundTransparency = 0.15, Text = "ADM", TextColor3 = BRANCO, Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false}, MenuGui)
cantos(ToggleBall, 0, 1)
local BallStroke = contorno(ToggleBall, ROXO_ESP, 2)
MainFrame = N("Frame", {Name = "MainFrame", Size = UDim2.new(0, 320, 0, 380), Position = UDim2.new(0.5, -160, 0.5, -190), BackgroundColor3 = C(18, 22, 28), BackgroundTransparency = 0.25, BorderSizePixel = 0, Active = true}, MenuGui)
cantos(MainFrame, 12)
contorno(MainFrame, BRANCO, 1, 0.85)
local Header = N("Frame", {Name = "Header", Size = UDim2.new(1, -24, 0, 56), Position = UDim2.new(0, 12, 0, 10), BackgroundTransparency = 1}, MainFrame)
T({Size = UDim2.new(1, 0, 0, 26), Text = "Menu ADM", TextColor3 = BRANCO, Font = Enum.Font.GothamBold, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left}, Header)
T({Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 0, 0, 28), RichText = true, TextColor3 = C(226, 232, 240), Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
Text = '<font color="#4ADE80">ESP</font> | <font color="#C084FC">Mira</font> | <font color="#38BDF8">Lista</font> | <font color="#FACC15">Gun Mods</font>'}, Header)
local TabsBar = N("Frame", {Name = "TabsBar", Size = UDim2.new(1, -24, 0, 30), Position = UDim2.new(0, 12, 0, 68), BackgroundTransparency = 1}, MainFrame)
lista(TabsBar, 4, {FillDirection = Enum.FillDirection.Horizontal})
local function criarAba(texto, ordem)
local b = N("TextButton", {Name = "Aba_" .. texto, Size = UDim2.new(0.25, -3, 1, 0), BackgroundColor3 = FUNDO, BackgroundTransparency = 0.2, Text = texto, TextColor3 = BRANCO, Font = Enum.Font.GothamBold, TextSize = 12, TextScaled = true, AutoButtonColor = false, LayoutOrder = ordem}, TabsBar)
N("UITextSizeConstraint", {MaxTextSize = 12, MinTextSize = 8}, b)
cantos(b, 8)
return b, contorno(b, BRANCO, 1.5, 0.7)
end
local AbaOpcoes, AbaOpcoesStroke = criarAba("Opções", 1)
local AbaLista, AbaListaStroke = criarAba("Lista", 2)
local AbaJogadores, AbaJogadoresStroke = criarAba("Jogadores", 3)
local AbaGun, AbaGunStroke = criarAba("Gun Mods", 4)
local AREA_POS, AREA_TAM = UDim2.new(0, 12, 0, 104), UDim2.new(1, -24, 1, -148)
local function criarScroll(nome, visivel)
local s = N("ScrollingFrame", {Name = nome, Size = AREA_TAM, Position = AREA_POS, BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, ScrollBarImageColor3 = ROXO_ESP, Visible = visivel}, MainFrame)
lista(s, 6)
return s
end
local OptionsContainer = criarScroll("OptionsContainer", true)
local PlayersContainer = criarScroll("PlayersContainer", false)
local GunContainer = criarScroll("GunContainer", false)
local function criarContainer(nome)
return N("Frame", {Name = nome, Size = AREA_TAM, Position = AREA_POS, BackgroundTransparency = 1, Visible = false}, MainFrame)
end
local ListaContainer = criarContainer("ListaContainer")
local ConfigContainer = criarContainer("ConfigContainer")
local function botaoTopo(nome, texto, pai)
local b = N("TextButton", {Name = nome, Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = FUNDO, BackgroundTransparency = 0.25, Text = texto, TextColor3 = BRANCO, Font = Enum.Font.GothamBold, TextSize = 12}, pai)
cantos(b, 6)
return b
end
local RefreshPromptsBtn = botaoTopo("RefreshPromptsBtn", "Atualizar lista", ListaContainer)
local PromptsScroll = N("ScrollingFrame", {Name = "PromptsScroll", Size = UDim2.new(1, 0, 1, -76), Position = UDim2.new(0, 0, 0, 76), BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4, ScrollBarImageColor3 = ROXO_ESP, ScrollingDirection = Enum.ScrollingDirection.Y, ElasticBehavior = Enum.ElasticBehavior.Always, Active = true}, ListaContainer)
lista(PromptsScroll, 6)
local function radio(pai, lado, x, esp, interno)
local o = N("Frame", {Size = UDim2.fromOffset(lado, lado), Position = UDim2.new(0, x, 0.5, -lado / 2), BackgroundTransparency = 1}, pai)
cantos(o, 0, 1)
local s = contorno(o, BRANCO, esp)
local i = N("Frame", {Size = UDim2.fromOffset(interno, interno), Position = UDim2.new(0.5, -interno / 2, 0.5, -interno / 2), BackgroundColor3 = BRANCO, Visible = false}, o)
cantos(i, 0, 1)
return s, i
end
local botoesPrompts = {}
atualizarVisualListaPrompts = function()
for chave, d in pairs(botoesPrompts) do
local sel = (chave == promptSelecionado) or (chave == destinoRec)
d.inner.Visible = sel
d.stroke.Color = sel and VERDE or BRANCO
d.inner.BackgroundColor3 = sel and VERDE or BRANCO
d.label.TextColor3 = sel and C(74, 222, 128) or (d.fixado and DOURADO or BRANCO)
end
end
local function recarregarListaPrompts()
for _, c in ipairs(PromptsScroll:GetChildren()) do
if c:IsA("TextButton") or c:IsA("TextLabel") then c:Destroy() end
end
table.clear(botoesPrompts)
local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
local prompts, letreiros = {}, {}
for _, d in ipairs(workspace:GetDescendants()) do
if d:IsA("ProximityPrompt") then
table.insert(prompts, d)
elseif d:IsA("TextLabel") and d.Text ~= "" and contemFixado(d.Text) then
local gui = d:FindFirstAncestorWhichIsA("LayerCollector")
if gui and (gui:IsA("BillboardGui") or gui:IsA("SurfaceGui")) then
local pos = posDe(gui.Adornee or gui.Parent)
if pos then table.insert(letreiros, pos) end
end
end
end
local entradas = {}
for _, prompt in ipairs(prompts) do
local fixado = ehFixado(prompt, letreiros, false)
if fixado then registrarFixado(prompt) end
local pos = obterPosicaoPrompt(prompt)
table.insert(entradas, {prompt = prompt, fixado = fixado, dist = (pos and root) and (root.Position - pos).Magnitude or math.huge, caminho = prompt:GetFullName()})
end
local cobertos = {}
for _, rec in ipairs(MemoriaFixados) do
if rec.prompt and rec.prompt:IsDescendantOf(workspace) then
for _, e in ipairs(entradas) do
if e.prompt == rec.prompt then e.fixado = true cobertos[rec] = true break end
end
end
end
for _, rec in ipairs(MemoriaFixados) do
if not cobertos[rec] then
table.insert(entradas, {rec = rec, fixado = true, dist = root and (root.Position - rec.pos).Magnitude or math.huge, caminho = "~"})
end
end
table.sort(entradas, function(a, b)
if a.fixado ~= b.fixado then return a.fixado end
if a.dist ~= b.dist then return a.dist < b.dist end
return a.caminho < b.caminho
end)
if #entradas == 0 then
T({Size = UDim2.new(1, 0, 0, 36), Text = "Nenhum botão de interação encontrado", TextColor3 = C(148, 163, 184), Font = Enum.Font.GothamMedium, TextSize = 13}, PromptsScroll)
return
end
for idx, e in ipairs(entradas) do
local prompt, fixado = e.prompt, e.fixado
local nome = fixado and NOME_FIXADO_EXIBIDO or nomeDoPrompt(prompt)
local Row = N("TextButton", {Name = "PromptItem_" .. idx, Size = UDim2.new(1, -6, 0, 46), BackgroundColor3 = fixado and C(50, 42, 20) or C(28, 34, 44), BackgroundTransparency = 0.35, Text = "", AutoButtonColor = false, LayoutOrder = idx}, PromptsScroll)
cantos(Row, 8)
if fixado then contorno(Row, DOURADO, 2) end
local rs, ri = radio(Row, 20, 8, 2, 10)
local ItemLabel = T({Size = UDim2.new(1, -38, 0, 22), Position = UDim2.new(0, 34, 0, 4), Text = fixado and ("⭐ " .. nome) or nome, TextColor3 = fixado and DOURADO or BRANCO, Font = Enum.Font.GothamBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, Row)
local sub
if prompt then
local _, acao = nomeDoPrompt(prompt)
local pos = obterPosicaoPrompt(prompt)
sub = (pos and root) and string.format("%s  •  %dm", acao, math.floor((root.Position - pos).Magnitude)) or acao
else
sub = "Interagir  •  " .. (e.dist ~= math.huge and string.format("%dm", math.floor(e.dist)) or "?") .. "  •  fora do alcance"
end
T({Size = UDim2.new(1, -38, 0, 16), Position = UDim2.new(0, 34, 0, 25), Text = sub, TextColor3 = CINZA, Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, Row)
botoesPrompts[prompt or e.rec] = {stroke = rs, inner = ri, label = ItemLabel, fixado = fixado}
Row.MouseButton1Click:Connect(function()
if prompt then selecionarPrompt(prompt) elseif e.rec then selecionarFixadoVirtual(e.rec) end
end)
end
atualizarVisualListaPrompts()
end
local VoltarBtn = botaoTopo("VoltarBtn", "← Voltar", ConfigContainer)
local function textoConfig(y, h, txt, cor, fonte, tam, extra)
local p = {Size = UDim2.new(1, 0, 0, h), Position = UDim2.new(0, 0, 0, y), Text = txt, TextColor3 = cor, Font = fonte, TextSize = tam, TextXAlignment = Enum.TextXAlignment.Left}
for k, v in pairs(extra or {}) do p[k] = v end
return T(p, ConfigContainer)
end
textoConfig(38, 24, "⚙️ Velocidade da coleta", BRANCO, Enum.Font.GothamBold, 16)
local ValorLabel = textoConfig(66, 22, "Velocidade: 50", ROXO_ESP, Enum.Font.GothamBold, 15)
local SliderHit = N("Frame", {Name = "SliderHit", Size = UDim2.new(1, 0, 0, 44), Position = UDim2.new(0, 0, 0, 94), BackgroundTransparency = 1, Active = true}, ConfigContainer)
local Trilho = N("Frame", {Name = "Trilho", Size = UDim2.new(1, -24, 0, 8), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundColor3 = C(45, 52, 64), BorderSizePixel = 0}, SliderHit)
cantos(Trilho, 0, 1)
local Preenchimento = N("Frame", {Name = "Preenchimento", Size = UDim2.new(0.5, 0, 1, 0), BackgroundColor3 = ROXO_ESP, BorderSizePixel = 0}, Trilho)
cantos(Preenchimento, 0, 1)
local Bolinha = N("Frame", {Name = "Bolinha", Size = UDim2.fromOffset(24, 24), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundColor3 = BRANCO, BorderSizePixel = 0}, Trilho)
cantos(Bolinha, 0, 1)
contorno(Bolinha, ROXO_ESP, 3)
textoConfig(140, 18, "0 (devagar)                         100 (máximo)", C(148, 163, 184), Enum.Font.GothamMedium, 11)
textoConfig(166, 60, "Quanto maior, mais rápido ele pega os botões perto de você. Sem lag: só mexe nos botões que estão ao seu alcance.", CINZA, Enum.Font.GothamMedium, 12, {TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top})
local function atualizarSlider(v)
v = math.clamp(math.floor(v + 0.5), 0, 100)
VELOCIDADE_COLETA = v
Preenchimento.Size = UDim2.new(v / 100, 0, 1, 0)
Bolinha.Position = UDim2.new(v / 100, 0, 0.5, 0)
ValorLabel.Text = "Velocidade: " .. v
end
atualizarSlider(VELOCIDADE_COLETA)
local function valorPelaPosicaoX(x)
local larg = Trilho.AbsoluteSize.X
if larg <= 0 then return VELOCIDADE_COLETA end
return math.clamp((x - Trilho.AbsolutePosition.X) / larg, 0, 1) * 100
end
local sliderInput = nil
SliderHit.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
sliderInput = input
atualizarSlider(valorPelaPosicaoX(input.Position.X))
end
end)
UIS.InputChanged:Connect(function(input)
if sliderInput and (input == sliderInput or (input.UserInputType == Enum.UserInputType.MouseMovement and sliderInput.UserInputType == Enum.UserInputType.MouseButton1)) then
atualizarSlider(valorPelaPosicaoX(input.Position.X))
end
end)
UIS.InputEnded:Connect(function(input)
if sliderInput and input == sliderInput then sliderInput = nil end
end)
local function mostrarAba(nome)
OptionsContainer.Visible = nome == "opcoes"
ListaContainer.Visible = nome == "lista"
PlayersContainer.Visible = nome == "jogadores"
ConfigContainer.Visible = nome == "config"
GunContainer.Visible = nome == "gun"
local function ativo(s, a) s.Color = a and ROXO_ESP or BRANCO s.Transparency = a and 0 or 0.7 end
ativo(AbaOpcoesStroke, nome == "opcoes")
ativo(AbaListaStroke, nome == "lista" or nome == "config")
ativo(AbaJogadoresStroke, nome == "jogadores")
ativo(AbaGunStroke, nome == "gun")
if nome == "lista" then recarregarListaPrompts() end
end
AbaOpcoes.MouseButton1Click:Connect(function() mostrarAba("opcoes") end)
AbaLista.MouseButton1Click:Connect(function() mostrarAba("lista") end)
AbaJogadores.MouseButton1Click:Connect(function() mostrarAba("jogadores") end)
AbaGun.MouseButton1Click:Connect(function() mostrarAba("gun") end)
VoltarBtn.MouseButton1Click:Connect(function() mostrarAba("lista") end)
mostrarAba("opcoes")
RefreshPromptsBtn.MouseButton1Click:Connect(function()
recarregarListaPrompts()
aviso("Lista atualizada", 2)
end)
local function criarOpcaoMenu(texto, ordem, aoMudar, pai, posicao)
local Row = N("TextButton", {Name = texto .. "Option", Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, LayoutOrder = ordem, Position = posicao or UDim2.new()}, pai or OptionsContainer)
local rs, ri = radio(Row, 26, 4, 2.5, 12)
T({Size = UDim2.new(1, -44, 1, 0), Position = UDim2.new(0, 40, 0, 0), Text = texto, TextColor3 = BRANCO, Font = Enum.Font.GothamBold, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Left}, Row)
local ativo, controle = false, {row = Row}
function controle.set(v)
ativo = v
ri.Visible = v
rs.Color = v and ROXO_ESP or BRANCO
ri.BackgroundColor3 = v and ROXO_ESP or BRANCO
end
Row.MouseButton1Click:Connect(function()
local prox = not ativo
if aoMudar(prox) ~= false then controle.set(prox) end
end)
return controle
end
criarOpcaoMenu("ESP", 1, function(v)
setEspEstado(v)
BallStroke.Color = v and VERDE or ROXO_ESP
return true
end)
opcaoSelecionar = criarOpcaoMenu("Escolher mira", 2, function(v)
escolhendo = v
if v then
ultimoToque.tempo = 0
MainFrame.Visible = false
aviso("Dê 2 cliques rápidos na mira", 4)
end
return true
end)
criarOpcaoMenu("Seguir jogador", 3, function(v)
if v and not (mira and mira.Parent) then aviso("Use 'Escolher mira' primeiro") return false end
ligado, alvo = v, nil
if not v then
miraCabeca = false
if opcaoMiraCabeca then opcaoMiraCabeca.set(false) end
end
return true
end)
opcaoMiraCabeca = criarOpcaoMenu("Mira na cabeça", 4, function(v)
if v and not ligado then aviso("Ative 'Seguir jogador' primeiro") return false end
miraCabeca = v
return true
end)
criarOpcaoMenu("No meio", 5, function(v)
cantoFrac = v and Vector2.new(0.5, 0.5) or Vector2.new(0, 0)
return true
end)
local opcaoCarroDebug
opcaoCarroDebug = criarOpcaoMenu("Carro debug", 6, function(v)
if not v then
limparCarroDebug()
return true
end
ativarCarroDebug()
return true
end)
local opcaoAutoColeta = criarOpcaoMenu("Auto coleta", 1, function(v)
AUTO_COLETA = v
if v then
aviso("Auto coleta ligada: chegue perto dos botões", 3)
else
PromptsPerto = {}
restaurarHoldDuration()
aviso("Auto coleta desligada", 2)
end
return true
end, ListaContainer, UDim2.new(0, 0, 0, 30))
local Engrenagem = N("TextButton", {Name = "Engrenagem", Size = UDim2.fromOffset(34, 34), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -2, 0.5, 0), BackgroundColor3 = FUNDO, BackgroundTransparency = 0.2, Text = "⚙️", TextColor3 = BRANCO, Font = Enum.Font.GothamBold, TextSize = 20, AutoButtonColor = false}, opcaoAutoColeta.row)
cantos(Engrenagem, 8)
contorno(Engrenagem, ROXO_ESP, 1.5)
Engrenagem.MouseButton1Click:Connect(function() mostrarAba("config") end)
local LinhasJogadores = {}
local AMIGO_COR = C(250, 200, 50)
local function aplicarEstiloAmigo(player)
local r = LinhasJogadores[player]
if not r or not r.linha.Parent or player == LocalPlayer then return end
local amigo = AmigosIds[player.UserId] == true or AmigosCache[player] == true
r.linha.BackgroundColor3 = amigo and C(50, 42, 20) or FUNDO
r.photoStroke.Color = amigo and AMIGO_COR or ROXO_ESP
r.photoStroke.Thickness = amigo and 3 or 2
r.nomeLabel.Text = r.nomeBase .. (amigo and " ⭐" or "")
end
atualizarVisualAmigo = aplicarEstiloAmigo
local function atualizarTituloAba()
AbaJogadores.Text = "Jogadores (" .. #Players:GetPlayers() .. ")"
end
local function criarLinhaJogador(player)
if LinhasJogadores[player] then return end
local eu = player == LocalPlayer
local Linha = N("Frame", {Name = "Linha_" .. player.Name, Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = FUNDO, BackgroundTransparency = 0.3, BorderSizePixel = 0, LayoutOrder = string.byte(string.lower(player.Name), 1) or 0}, PlayersContainer)
cantos(Linha, 8)
local Foto = N("ImageLabel", {Size = UDim2.fromOffset(40, 40), Position = UDim2.new(0, 6, 0.5, -20), BackgroundColor3 = C(50, 56, 66), BorderSizePixel = 0, Image = ""}, Linha)
cantos(Foto, 0, 1)
local fs = contorno(Foto, eu and VERDE or ROXO_ESP, 2)
local nomeBase = player.DisplayName .. (eu and " (você)" or "")
local Nome = T({Size = UDim2.new(1, -60, 0, 22), Position = UDim2.new(0, 54, 0, 6), Text = nomeBase, TextColor3 = BRANCO, Font = Enum.Font.GothamBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, Linha)
T({Size = UDim2.new(1, -60, 0, 18), Position = UDim2.new(0, 54, 0, 28), Text = "@" .. player.Name, TextColor3 = CINZA, Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, Linha)
LinhasJogadores[player] = {linha = Linha, photoStroke = fs, nomeLabel = Nome, nomeBase = nomeBase}
if not eu then
aplicarEstiloAmigo(player)
if AmigosCache[player] == nil then verificarAmizade(player) end
end
task.spawn(function()
local ok, img = pcall(Players.GetUserThumbnailAsync, Players, player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
if ok and img and Foto.Parent then Foto.Image = img end
end)
atualizarTituloAba()
end
local function removerLinhaJogador(player)
local r = LinhasJogadores[player]
if r then r.linha:Destroy() end
LinhasJogadores[player] = nil
AmigosCache[player] = nil
task.defer(atualizarTituloAba)
end
for _, p in ipairs(Players:GetPlayers()) do criarLinhaJogador(p) end
Players.PlayerAdded:Connect(criarLinhaJogador)
Players.PlayerRemoving:Connect(removerLinhaJogador)
atualizarTituloAba()
task.spawn(function()
while true do
task.wait(3)
for p in pairs(LinhasJogadores) do aplicarEstiloAmigo(p) end
end
end)
local Footer = N("Frame", {Name = "Footer", Size = UDim2.new(1, -24, 0, 30), Position = UDim2.new(0, 12, 1, -36), BackgroundTransparency = 1}, MainFrame)
local HideBtn = N("TextButton", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "FECHAR", TextColor3 = BRANCO, Font = Enum.Font.GothamBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left}, Footer)
HideBtn.MouseButton1Click:Connect(function() MainFrame.Visible = false end)
tornarArrastavel(ToggleBall, ToggleBall, function() MainFrame.Visible = not MainFrame.Visible end)
tornarArrastavel(Header, MainFrame, nil)
aviso("Toque na bolinha ADM para abrir o menu", 4)
task.spawn(function()
local INF = 9999999999
local TXT_INF = "9999999999/99999999"
local TXT_ESQ = "9999999999"
local TXT_DIR = "99999999"
local PADRAO_CONTADOR = "%d*%s*/%s*%d*"
local cfg = {rapid = false, semi = false, ammo = false}
local ferramentaAtual, mouseHeld, botaoFogoAtivo, escaneando = nil, false, false, false
local gcAchados = setmetatable({}, {__mode = "k"})
local funcoesTiro, alvos, huds = {}, {}, {}
local hudSet = setmetatable({}, {__mode = "k"})
local munTabelas, munUp = {}, {}
local filaHud = {}
local scanToken = 0
local reescaneando, reescanPendente = false, false
local scanHudAtivo = false
local ORCAMENTO_FATIA = 0.0025
local function fatia(est)
if os.clock() - est.t > ORCAMENTO_FATIA then
task.wait()
est.t = os.clock()
end
end
local NOMES_MUN = {"ammo", "clip", "magazine", "bullets", "rounds", "municao", "munição", "mag", "reserve", "stock"}
local NOMES_NAO_MUN = {"reload", "time", "delay", "rate", "speed", "cooldown", "damage", "magnitude", "image", "max"}
local NOMES_TIRO = {"firerate", "fire_rate", "firedelay", "shootdelay", "shotdelay", "cooldown", "firespeed", "rpm", "delay", "interval"}
local NOMES_TREMOR = {"recoil", "shake", "kick", "flinch", "sway"}
local CHAVES_GC_MUN = {"Ammo", "ammo", "CurrentAmmo", "currentAmmo", "Clip", "clip", "Mag", "Magazine", "Bullets", "bullets"}
local CHAVES_GC_TIRO = {"FireRate", "Firerate", "fireRate", "firerate", "Cooldown", "cooldown", "FireDelay", "fireDelay", "ShootDelay", "RPM", "rpm"}
local CHAVES_GC_TREMOR = {"Recoil", "recoil", "CameraShake", "cameraShake", "Shake", "shake", "Kick", "kick"}
local LISTAS_GC = {CHAVES_GC_MUN, CHAVES_GC_TIRO, CHAVES_GC_TREMOR}
local ORIGINAIS = setmetatable({}, {__mode = "k"})
local function contem(nome, l)
nome = string.lower(nome)
for _, k in ipairs(l) do
if string.find(nome, k, 1, true) then return true end
end
return false
end
local function nomeMun(nome)
return contem(nome, NOMES_MUN) and not contem(nome, NOMES_NAO_MUN)
end
local function ler(obj, chave, modo)
if modo == "attr" then return obj:GetAttribute(chave)
elseif modo == "val" then return obj.Value end
return rawget(obj, chave)
end
local function escrever(obj, chave, modo, v)
pcall(function()
if modo == "attr" then obj:SetAttribute(chave, v)
elseif modo == "val" then obj.Value = v
elseif modo == "up" then debug.setupvalue(obj, chave, v)
else
if typeof(setreadonly) == "function" then pcall(setreadonly, obj, false) end
obj[chave] = v
end
end)
end
local function guardarOriginal(obj, chave, modo, valor)
local reg = ORIGINAIS[obj]
if not reg then reg = {} ORIGINAIS[obj] = reg end
if reg[chave] == nil then reg[chave] = {v = valor, modo = modo} end
end
local function restaurarTudo()
for obj, reg in pairs(ORIGINAIS) do
for chave, info in pairs(reg) do escrever(obj, chave, info.modo, info.v) end
end
table.clear(ORIGINAIS)
end
local function novoTiro(nome, valor)
local ln = string.lower(nome)
if string.find(ln, "rpm", 1, true) then return 3000 end
if string.find(ln, "rate", 1, true) or string.find(ln, "speed", 1, true) then return valor < 1 and 0.02 or 1000 end
return 0.02
end
local function coletar(dest, obj, chave, modo, nome, valor)
if type(valor) ~= "number" or #dest >= 100 then return end
local tipo
if cfg.ammo and nomeMun(nome) then tipo = "ammo"
elseif cfg.semi and contem(nome, NOMES_TREMOR) then tipo = "tremor"
elseif cfg.rapid and contem(nome, NOMES_TIRO) then tipo = "tiro" end
if tipo then table.insert(dest, {obj = obj, chave = chave, modo = modo, tipo = tipo}) end
end
local function coletarInst(dest, inst)
if #dest >= 100 then return end
if inst:IsA("NumberValue") or inst:IsA("IntValue") then coletar(dest, inst, "Value", "val", inst.Name, inst.Value) end
for nome, valor in pairs(inst:GetAttributes()) do coletar(dest, inst, nome, "attr", nome, valor) end
end
local function varrerLeve(dest, raiz)
if not raiz then return end
coletarInst(dest, raiz)
for _, c in ipairs(raiz:GetChildren()) do
if #dest >= 100 then break end
coletarInst(dest, c)
for _, g in ipairs(c:GetChildren()) do
if #dest >= 100 then break end
coletarInst(dest, g)
end
end
end
local function reescanear()
if reescaneando then reescanPendente = true return end
reescaneando = true
task.spawn(function()
repeat
reescanPendente = false
local tok = scanToken
local novos = {}
local est = {t = os.clock()}
pcall(varrerLeve, novos, ferramentaAtual)
pcall(coletarInst, novos, LocalPlayer)
local tabs = {}
for t in pairs(gcAchados) do tabs[#tabs + 1] = t end
for _, t in ipairs(tabs) do
if #novos >= 100 then break end
for _, chaves in ipairs(LISTAS_GC) do
for _, k in ipairs(chaves) do coletar(novos, t, k, "gc", k, rawget(t, k)) end
end
fatia(est)
end
if tok == scanToken then alvos = novos end
until not reescanPendente
reescaneando = false
end)
end
local function tipoLigado(tp)
if tp == "ammo" then return cfg.ammo end
if tp == "tremor" then return cfg.semi end
return cfg.rapid
end
local function aplicar()
for _, a in ipairs(alvos) do
if tipoLigado(a.tipo) and (a.modo == "gc" or a.obj.Parent) then
local ok, v = pcall(ler, a.obj, a.chave, a.modo)
if ok and type(v) == "number" then
local novo = (a.tipo == "ammo" and INF) or (a.tipo == "tremor" and 0) or novoTiro(a.chave, v)
if v ~= novo then
guardarOriginal(a.obj, a.chave, a.modo, v)
escrever(a.obj, a.chave, a.modo, novo)
end
end
end
end
end
local function aplicarMunicao()
for _, e in ipairs(munTabelas) do
local v = rawget(e[1], e[2])
if type(v) == "number" and v ~= INF then
guardarOriginal(e[1], e[2], "gc", v)
escrever(e[1], e[2], "gc", INF)
end
end
for _, e in ipairs(munUp) do
local ok, _, v = pcall(debug.getupvalue, e[1], e[2])
if ok and type(v) == "number" and v ~= INF then
guardarOriginal(e[1], e[2], "up", v)
escrever(e[1], e[2], "up", INF)
end
end
end
local function limpo(s) return (string.gsub(s, "<[^>]->", "")) end
local function temBarraContagem(t)
local match = string.match(t, PADRAO_CONTADOR)
return match ~= nil and string.find(match, "/", 1, true) ~= nil
end
local function pareceNumeroMunicaoSolto(d)
if not (d:IsA("TextLabel") or d:IsA("TextButton")) or bloqueado(d) then return false end
local t = string.match(limpo(d.Text), "^%s*(.-)%s*$")
if t == "" or #t > 16 then return false end
if string.match(t, "^%d+$") then
local n = tonumber(t)
if n ~= nil and (n >= 99999 or n <= 500) then
if n >= 99999 then return true, "dir" end
return true, "esq"
end
end
local n = tonumber(t)
if n ~= nil and n >= 99999 then return true, "dir" end
return false
end
local function ehHud(d)
if not (d:IsA("TextLabel") or d:IsA("TextButton")) or bloqueado(d) then return false end
local t = limpo(d.Text)
if t == "" or #t > 50 then return false end
if t == TXT_INF or (string.match(t, "^%s*%d*%s*/%s*%d*%s*$") and string.find(t, "/", 1, true)) then
return true, "barra"
end
if temBarraContagem(t) then
local ln = string.lower(t)
if (string.find(ln, "ammo", 1, true) or string.find(ln, "muni", 1, true) or string.find(ln, "bala", 1, true) or string.find(ln, "mag", 1, true)) ~= nil then
return true, "barra"
end
end
local solto, lado = pareceNumeroMunicaoSolto(d)
if solto then return true, lado end
return false
end
local function registrarHud(d)
if hudSet[d] or #huds >= 60 then return end
local okHud, modo = ehHud(d)
if okHud then
hudSet[d] = true
table.insert(huds, {inst = d, modo = modo})
end
end
local function escanearHud()
if scanHudAtivo then return end
scanHudAtivo = true
task.spawn(function()
local est = {t = os.clock()}
local ok, desc = pcall(function() return playerGui:GetDescendants() end)
if ok then
table.clear(huds)
hudSet = setmetatable({}, {__mode = "k"})
for _, d in ipairs(desc) do
if d.Parent then pcall(registrarHud, d) end
fatia(est)
end
end
scanHudAtivo = false
end)
end
playerGui.DescendantAdded:Connect(function(d)
if cfg.ammo and #filaHud < 4000 and (d:IsA("TextLabel") or d:IsA("TextButton")) then
filaHud[#filaHud + 1] = d
end
end)
local function formatarHud(textoAtual, modo)
local t = limpo(textoAtual)
if modo == "esq" then return t == TXT_ESQ and textoAtual or TXT_ESQ
elseif modo == "dir" then return t == TXT_DIR and textoAtual or TXT_DIR end
if t == TXT_INF then return textoAtual end
if string.match(t, "^%s*%d*%s*/%s*%d*%s*$") and string.find(t, "/", 1, true) then return TXT_INF end
local substituido = string.gsub(t, "(%d*%s*/%s*%d*)", function(parte)
if string.find(parte, "/", 1, true) and string.match(parte, "%d") then return TXT_INF end
return parte
end, 1)
return substituido ~= t and substituido or textoAtual
end
local function aplicarHud()
for i = #huds, 1, -1 do
local item = huds[i]
local d = item.inst
if not d or not d.Parent then
hudSet[d] = nil
table.remove(huds, i)
else
local novo = formatarHud(d.Text, item.modo)
if novo ~= d.Text then d.Text = novo end
end
end
end
local function temChave(t, l)
for _, k in ipairs(l) do
if rawget(t, k) ~= nil then return true end
end
return false
end
local function escanearGcManual()
if escaneando or typeof(getgc) ~= "function" then return end
escaneando = true
task.spawn(function()
local ok, l = pcall(getgc, true)
if ok and type(l) == "table" then
local novosGc, novasMun, novosUp = {}, {}, {}
local dbg = typeof(debug) == "table" and typeof(debug.getupvalue) == "function" and typeof(debug.setupvalue) == "function"
local ehLua = typeof(islclosure) == "function" and islclosure or nil
local ehExec = (typeof(isexecutorclosure) == "function" and isexecutorclosure)
or (typeof(is_synapse_function) == "function" and is_synapse_function) or nil
local countGc = 0
for i, o in ipairs(l) do
local tp = type(o)
if tp == "table" and countGc < 120 then
local n = 0
for _, chaves in ipairs(LISTAS_GC) do
if temChave(o, chaves) then n += 1 end
end
if n >= 2 and not novosGc[o] then
novosGc[o] = true
countGc += 1
end
local cont = 0
for k, v in next, o do
cont += 1
if cont > 40 then break end
if type(k) == "string" and type(v) == "number" and v >= 0 and v < 100000000000 and nomeMun(k) and #novasMun < 100 then
table.insert(novasMun, {o, k})
end
end
elseif tp == "function" and dbg and #novosUp < 100 and (not ehLua or ehLua(o)) and not (ehExec and ehExec(o)) then
for idx = 1, 14 do
local okU, nome, val = pcall(debug.getupvalue, o, idx)
if not okU or not nome then break end
if type(val) == "number" and val >= 0 and val < 100000000000 and nomeMun(nome) then
table.insert(novosUp, {o, idx, nome})
end
end
end
if i % 6000 == 0 then task.wait() end
end
table.clear(gcAchados)
for t in pairs(novosGc) do gcAchados[t] = true end
munTabelas, munUp = novasMun, novosUp
reescanear()
end
escaneando = false
end)
end
local function ehBotaoDeTiro(inst)
if not inst or not inst:IsA("GuiObject") then return false end
local n = string.lower(inst.Name)
if string.find(n, "fire", 1, true) or string.find(n, "shoot", 1, true) or string.find(n, "fogo", 1, true) or string.find(n, "atirar", 1, true) then
return true
end
if inst:IsA("TextButton") or inst:IsA("ImageButton") then
local txt = inst:IsA("TextButton") and string.lower(inst.Text) or ""
if string.find(txt, "fogo", 1, true) or string.find(txt, "fire", 1, true) then return true end
end
return false
end
local function conectarBotoesFogo()
for _, d in ipairs(playerGui:GetDescendants()) do
if (d:IsA("GuiButton") or d:IsA("TextButton") or d:IsA("ImageButton")) and ehBotaoDeTiro(d) and not d:GetAttribute("_AdmFogoLigado") then
d:SetAttribute("_AdmFogoLigado", true)
pcall(function()
d.MouseButton1Down:Connect(function() botaoFogoAtivo = true end)
d.MouseButton1Up:Connect(function() botaoFogoAtivo = false end)
d.InputBegan:Connect(function(inp)
if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
botaoFogoAtivo = true
end
end)
d.InputEnded:Connect(function(inp)
if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
botaoFogoAtivo = false
end
end)
end)
end
end
end
UIS.InputBegan:Connect(function(input, gpe)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
if not gpe then
mouseHeld = true
else
local objs = playerGui:GetGuiObjectsAtPosition(input.Position.X, input.Position.Y)
for _, o in ipairs(objs) do
if ehBotaoDeTiro(o) then
mouseHeld = true
break
end
end
end
end
end)
UIS.InputEnded:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
mouseHeld = false
botaoFogoAtivo = false
end
end)
local function coletarSinal(sinal)
local fnGC = getconnections or get_connections
if typeof(fnGC) ~= "function" or not sinal then return end
local ok, conns = pcall(fnGC, sinal)
if not ok or type(conns) ~= "table" then return end
for _, conn in ipairs(conns) do
local fn = conn.Function or conn.func or conn.fn
if typeof(fn) == "function" and not table.find(funcoesTiro, fn) then
table.insert(funcoesTiro, fn)
end
end
end
local function atualizarFuncoesTiro(tool)
table.clear(funcoesTiro)
if not tool then return end
coletarSinal(tool.Activated)
local mouse = LocalPlayer:GetMouse()
if mouse then coletarSinal(mouse.Button1Down) end
end
local function resetarCooldown(fn)
local setUp = setupvalue or (typeof(debug) == "table" and debug.setupvalue)
local getUp = typeof(debug) == "table" and debug.getupvalue
if typeof(setUp) ~= "function" or typeof(getUp) ~= "function" then return end
for i = 1, 14 do
local ok, name, val = pcall(getUp, fn, i)
if not ok or not name then break end
if type(val) == "number" and val > 0 and val < 100 then
local ln = string.lower(name)
for _, k in ipairs({"cool", "delay", "rate", "timer", "last", "next", "wait", "recoil", "heat", "db", "deb"}) do
if string.find(ln, k, 1, true) then
pcall(setUp, fn, i, 0)
break
end
end
end
end
end
local function dispararRapido()
if not ferramentaAtual or not ferramentaAtual.Parent then return end
for i = 1, math.min(#funcoesTiro, 4) do
local fn = funcoesTiro[i]
resetarCooldown(fn)
pcall(fn)
end
if #funcoesTiro == 0 then
pcall(function() ferramentaAtual:Activate() end)
end
end
local function agendarScan(atraso)
scanToken += 1
local meu = scanToken
task.delay(atraso or 0.25, function()
if meu ~= scanToken or not ferramentaAtual then return end
reescanear()
if cfg.rapid then atualizarFuncoesTiro(ferramentaAtual) end
end)
end
local function ligarFerramenta(tool)
ferramentaAtual = tool
table.clear(funcoesTiro)
alvos = {}
scanToken += 1
if not tool then return end
conectarBotoesFogo()
if cfg.rapid or cfg.semi or cfg.ammo then
agendarScan(0.3)
end
end
pcall(function() RunService:UnbindFromRenderStep("AdmGunCamera") end)
pcall(function() RunService:UnbindFromRenderStep("AdmGunUltimo") end)
RunService:BindToRenderStep("AdmGunUltimo", Enum.RenderPriority.Last.Value, function()
if cfg.ammo and ferramentaAtual then aplicarHud() end
end)
LocalPlayer.CharacterRemoving:Connect(function()
ferramentaAtual = nil
botaoFogoAtivo = false
table.clear(funcoesTiro)
alvos = {}
scanToken += 1
end)
local acumScan, acumAplicar, acumMun, ultimaBuscaFn, acumTiro = 0, 0, 0, 0, 0
RunService.Heartbeat:Connect(function(dt)
local nFila = #filaHud
if nFila > 0 then
if cfg.ammo then
for _ = 1, math.min(20, nFila) do
local d = filaHud[#filaHud]
filaHud[#filaHud] = nil
if d and d.Parent then registrarHud(d) end
end
else
table.clear(filaHud)
end
end
local char = LocalPlayer.Character
local tool = char and char:FindFirstChildOfClass("Tool")
if tool ~= ferramentaAtual then ligarFerramenta(tool) end
if not tool then return end
local segurandoTiro = mouseHeld or botaoFogoAtivo
if cfg.rapid and segurandoTiro then
if #funcoesTiro == 0 and (os.clock() - ultimaBuscaFn) > 1 then
ultimaBuscaFn = os.clock()
atualizarFuncoesTiro(tool)
end
acumTiro = math.min(acumTiro + dt, 0.09)
local disparos = 0
while acumTiro >= 0.045 and disparos < 2 do
acumTiro -= 0.045
disparos += 1
dispararRapido()
end
else
acumTiro = 0
end
if not (cfg.rapid or cfg.semi or cfg.ammo) then return end
acumScan += dt
if acumScan >= 3 then
acumScan = 0
reescanear()
end
acumAplicar += dt
if acumAplicar >= 0.04 then
acumAplicar = 0
aplicar()
end
if cfg.ammo then
acumMun += dt
if acumMun >= 0.08 then
acumMun = 0
aplicarMunicao()
end
end
end)
local function ligar(chave, texto)
return function(v)
cfg[chave] = v
if not v then restaurarTudo() end
if v then
conectarBotoesFogo()
if chave == "ammo" then escanearHud() end
if ferramentaAtual then agendarScan(0.05) end
end
aviso(texto .. (v and " ligado" or " desligado"), 2.5)
return true
end
end
criarOpcaoMenu("Rapid Fire", 1, ligar("rapid", "Rapid Fire"), GunContainer)
criarOpcaoMenu("Semi Auto", 2, ligar("semi", "Sem tremor de tela"), GunContainer)
criarOpcaoMenu("Infinite Ammo", 3, ligar("ammo", "Infinite Ammo"), GunContainer)
local RescanBtn = N("TextButton", {Name = "RescanBtn", Size = UDim2.new(1, -6, 0, 32), BackgroundColor3 = FUNDO, BackgroundTransparency = 0.2, Text = "Reescanear munição", TextColor3 = BRANCO, Font = Enum.Font.GothamBold, TextSize = 13, LayoutOrder = 4}, GunContainer)
cantos(RescanBtn, 8)
RescanBtn.MouseButton1Click:Connect(function()
if escaneando then aviso("Já está escaneando...", 2) return end
escanearGcManual()
if cfg.ammo then escanearHud() end
aviso("Escaneando a memória do jogo...", 3)
end)
local DiagBtn = N("TextButton", {Name = "DiagBtn", Size = UDim2.new(1, -6, 0, 32), BackgroundColor3 = FUNDO, BackgroundTransparency = 0.2, Text = "Diagnóstico da arma", TextColor3 = BRANCO, Font = Enum.Font.GothamBold, TextSize = 13, LayoutOrder = 5}, GunContainer)
cantos(DiagBtn, 8)
local DiagBox = N("TextBox", {Name = "DiagBox", Size = UDim2.new(1, -6, 0, 150), BackgroundColor3 = C(12, 14, 18), BackgroundTransparency = 0.2, TextColor3 = C(200, 210, 225), Font = Enum.Font.Code, TextSize = 11, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ClearTextOnFocus = false, MultiLine = true, TextEditable = false, Text = "Equipe a arma e toque em Diagnóstico.", LayoutOrder = 6}, GunContainer)
cantos(DiagBox, 8)
local function descrever(inst, linhas, limite)
if #linhas >= limite then return end
table.insert(linhas, inst.ClassName .. " " .. inst.Name .. (inst:IsA("ValueBase") and (" = " .. tostring(inst.Value)) or ""))
for nome, valor in pairs(inst:GetAttributes()) do
if #linhas < limite then table.insert(linhas, "   attr " .. nome .. " = " .. tostring(valor)) end
end
end
DiagBtn.MouseButton1Click:Connect(function()
local char = LocalPlayer.Character
local tool = char and char:FindFirstChildOfClass("Tool")
if not tool then DiagBox.Text = "Nenhuma arma na mão. Equipe a arma primeiro." return end
local linhas = {"ARMA: " .. tool.Name}
descrever(tool, linhas, 70)
for _, d in ipairs(tool:GetDescendants()) do descrever(d, linhas, 70) end
table.insert(linhas, "-- PERSONAGEM/JOGADOR --")
for nome, valor in pairs(LocalPlayer:GetAttributes()) do table.insert(linhas, "player attr " .. nome .. " = " .. tostring(valor)) end
if char then
for nome, valor in pairs(char:GetAttributes()) do table.insert(linhas, "char attr " .. nome .. " = " .. tostring(valor)) end
end
table.insert(linhas, "getgc: " .. tostring(typeof(getgc) == "function"))
table.insert(linhas, "getconnections: " .. tostring(typeof(getconnections) == "function" or typeof(get_connections) == "function"))
table.insert(linhas, "debug.getupvalue: " .. tostring(typeof(debug) == "table" and typeof(debug.getupvalue) == "function"))
table.insert(linhas, "callbacks encontrados: " .. #funcoesTiro)
local n = 0
for _ in pairs(gcAchados) do n += 1 end
table.insert(linhas, "tabelas achadas no jogo: " .. n)
table.insert(linhas, "valores sendo alterados: " .. #alvos)
table.insert(linhas, "contadores de munição na tela: " .. #huds)
table.insert(linhas, "-- MUNIÇÃO NA MEMÓRIA --")
table.insert(linhas, "tabelas: " .. #munTabelas .. " | variáveis: " .. #munUp)
for i, e in ipairs(munTabelas) do
if i > 12 then break end
table.insert(linhas, "tab " .. e[2] .. " = " .. tostring(rawget(e[1], e[2])))
end
for i, e in ipairs(munUp) do
if i > 12 then break end
local _, _, v = pcall(debug.getupvalue, e[1], e[2])
table.insert(linhas, "var " .. e[3] .. " = " .. tostring(v))
end
local texto = table.concat(linhas, "\n")
DiagBox.Text = texto
pcall(function() if typeof(setclipboard) == "function" then setclipboard(texto) end end)
aviso("Diagnóstico pronto (copiado se possível)", 3)
end)
end)
