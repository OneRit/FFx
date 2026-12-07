-- FFlag Injector v9 (reset fix: proper types + actualName) | Themes: Liquid Glass / Christmas / Halloween / Nothing
local P,UIS,HS=game:GetService("Players"),game:GetService("UserInputService"),game:GetService("HttpService")
local LG=game:GetService("Lighting")
local TS=game:GetService("TweenService")
local lp=P.LocalPlayer if not lp then return end
local pg=lp:WaitForChild("PlayerGui",10) if not pg then return end
for _,v in pairs(pg:GetChildren()) do if v.Name=="FFlagGUI" then pcall(function()v:Destroy()end) end end
for _,v in pairs(LG:GetChildren()) do if v.Name=="FFlagBlur" then pcall(function()v:Destroy()end) end end
local blur=Instance.new("BlurEffect") blur.Name="FFlagBlur" blur.Size=0 blur.Parent=LG

local sg=Instance.new("ScreenGui") sg.Name="FFlagGUI" sg.ResetOnSpawn=false sg.IgnoreGuiInset=false sg.DisplayOrder=999999 sg.Parent=pg

local function N(c,p,par)local o=Instance.new(c)if p then for k,v in pairs(p)do pcall(function()o[k]=v end)end end if par then o.Parent=par end return o end
local function C(o,r)N("UICorner",{CornerRadius=UDim.new(0,r or 8)},o)end

-- ===================== THEMES =====================
local WHITE=Color3.new(1,1,1)
local themes={
    {name="Liquid Glass",desc="frosted glass + blur",
     bg=Color3.fromRGB(70,92,150),bgT=.42, sb=Color3.fromRGB(90,112,175),sbT=.6,
     card=WHITE,cardT=.86,inT=.82,
     ac=Color3.fromRGB(110,165,255),accT=.25, ok=Color3.fromRGB(90,220,150),okT=.3, er=Color3.fromRGB(255,105,115),erT=.3,
     tx=Color3.fromRGB(245,248,255),mu=Color3.fromRGB(190,205,240),logo=Color3.fromRGB(175,205,255),
     gradOn=true,gc0=WHITE,gc1=Color3.fromRGB(185,200,250),gT=.22,
     strokeOn=true,stroke=WHITE,sheen=true,shine=true,blur=14,fx=nil,extra="shimmer",flavor="Жидкое стекло",flavorEn="Liquid Glass",glowT=.9},
    {name="Christmas",desc="snow & gold",
     bg=Color3.fromRGB(28,78,56),bgT=.38, sb=Color3.fromRGB(150,35,45),sbT=.5,
     card=Color3.fromRGB(255,240,240),cardT=.86,inT=.8,
     ac=Color3.fromRGB(215,60,70),accT=.25, ok=Color3.fromRGB(80,205,125),okT=.3, er=Color3.fromRGB(255,120,80),erT=.3,
     tx=Color3.fromRGB(255,250,245),mu=Color3.fromRGB(215,230,215),logo=Color3.fromRGB(255,215,120),
     gradOn=true,gc0=WHITE,gc1=Color3.fromRGB(225,195,195),gT=.22,
     strokeOn=true,stroke=Color3.fromRGB(255,220,130),sheen=true,shine=true,blur=12,fx="snow",extra="lights",flavor="Зимний уют",flavorEn="Winter Cheer",glowT=.85},
    {name="Halloween",desc="pumpkin & embers",
     bg=Color3.fromRGB(38,22,58),bgT=.3, sb=Color3.fromRGB(70,28,95),sbT=.45,
     card=Color3.fromRGB(255,215,170),cardT=.88,inT=.82,
     ac=Color3.fromRGB(255,140,40),accT=.2, ok=Color3.fromRGB(130,230,90),okT=.3, er=Color3.fromRGB(255,70,100),erT=.3,
     tx=Color3.fromRGB(255,243,230),mu=Color3.fromRGB(210,185,225),logo=Color3.fromRGB(255,160,60),
     gradOn=true,gc0=WHITE,gc1=Color3.fromRGB(205,165,255),gT=.22,
     strokeOn=true,stroke=Color3.fromRGB(255,155,70),sheen=true,shine=true,blur=12,fx="embers",extra="fog",flavor="Жуткий вечер",flavorEn="Spooky Night",glowT=.82},
    {name="Nothing",desc="flat, no effects",
     bg=Color3.fromRGB(24,26,34),bgT=0, sb=Color3.fromRGB(32,35,46),sbT=0,
     card=Color3.fromRGB(48,52,66),cardT=0,inT=0,
     ac=Color3.fromRGB(80,130,230),accT=0, ok=Color3.fromRGB(60,170,110),okT=0, er=Color3.fromRGB(200,70,70),erT=0,
     tx=Color3.fromRGB(235,238,245),mu=Color3.fromRGB(150,158,175),logo=Color3.fromRGB(110,150,235),
     gradOn=false,gc0=WHITE,gc1=WHITE,gT=0,
     strokeOn=false,stroke=WHITE,sheen=false,shine=false,blur=0,fx=nil,extra=nil,flavor="",flavorEn="",glowT=1},
}
local curT=themes[1]
local curTheme=1
local curTab=1
local lastOk=nil
local fxMode=nil
local shown=true
local tok=0
local confirmDlg
local dlgOpen=false
local saveState, loadState, setRowDisabledStyle, setTheme, yesB, noB, playClick, addPresetRow, giftShow, giftHide
local restoring=false
local SAVE_FILE="FFx_SavedFlags.json"
local THEME_FILE="FFx_SavedTheme.json"
local LANG_FILE="FFx_SavedLang.json"
local ADV_FILE="FFx_Advent2026.json"

-- ===================== ЯЗЫК =====================
local lang="ru"
local LOC={
    ru={addTab="Доп.",visBtn="Визуал: %s",visTitle="Выберите стиль",advBtn="Адвент-календарь",
        advTitle="Адвент-календарь 2027",advLocked="Откроется %d декабря",advOut="Не декабрь — загляни позже",
        langBtn="Язык: Русский",delTitle="Вы точно хотите удалить ффлаг?",closeTitle="Вы точно хотите закрыть скрипт?",
        yes="Да",no="Нет",jsonApply="Apply JSON",jsonClear="Очистить",close="Закрыть",
        giftAsk="Хотите открыть подарок?",
        badge15Msg="Вы получили награду за 15 день игры в конце 2026!",
        badge31Msg="Встречали 2027 с этим скриптом!",
        testerOn="Вы вошли в режим тестировщика",testerOff="Вы вышли из режима тестировщика"},
    en={addTab="More",visBtn="Visual: %s",visTitle="Choose a style",advBtn="Advent Calendar",
        advTitle="Advent Calendar 2027",advLocked="Unlocks Dec %d",advOut="Not December yet — check back later",
        langBtn="Language: English",delTitle="Delete this flag?",closeTitle="Close the script?",
        yes="Yes",no="No",jsonApply="Apply JSON",jsonClear="Clear",close="Close",
        giftAsk="Want to open the gift?",
        badge15Msg="You got an award for day 15 of playing at the end of 2026!",
        badge31Msg="You celebrated 2027 with this script!",
        testerOn="You entered tester mode",testerOff="You left tester mode"},
}
local function T(k) return (LOC[lang] or LOC.ru)[k] or k end
local function saveLang()
    if typeof(writefile)~="function" then return end
    pcall(function() writefile(LANG_FILE, lang) end)
end
local function loadLang()
    if typeof(isfile)~="function" or typeof(readfile)~="function" then return end
    local okE,exists=pcall(isfile,LANG_FILE)
    if not okE or not exists then return end
    local okR,raw=pcall(readfile,LANG_FILE)
    if okR and (raw=="ru" or raw=="en") then lang=raw end
end
loadLang()

-- динамические цвета (имена сохранены)
local TX,MU,AC,OK,ER,CD=curT.tx,curT.mu,curT.ac,curT.ok,curT.er,curT.card
local CD2=CD

-- ===================== GLASS HELPERS + РЕЕСТР ТЕМ =====================
local TI_FAST=TweenInfo.new(.18,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
local TI_OPEN=TweenInfo.new(.30,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
local TI_CLOSE=TweenInfo.new(.20,Enum.EasingStyle.Quad,Enum.EasingDirection.In)
local function tw(o,info,props)pcall(function()TS:Create(o,info,props):Play()end)end
local function setBlur(v)pcall(function()tw(blur,TI_OPEN,{Size=v})end)end

-- звук клика при переключении вкладок/ячеек
do
    local clickSnd=N("Sound",{SoundId="rbxasset://sounds/button.wav",Volume=.5},sg)
    playClick=function()pcall(function() clickSnd.TimePosition=0 clickSnd:Play() end)end
end

local R,SHN,BARS,TL={},{},{},{}

local function kv(k)
    local t=curT
    if k=="win" then return t.bg,t.bgT
    elseif k=="side" then return t.sb,t.sbT
    elseif k=="card" then return t.card,t.cardT
    elseif k=="input" then return t.card,t.inT
    elseif k=="acc" then return t.ac,t.accT
    elseif k=="ok" then return t.ok,t.okT
    elseif k=="er" then return t.er,t.erT
    elseif k=="pill" then return t.ac,math.min(t.accT+.2,1)
    end
    return t.card,t.cardT
end

local function ST(o,th,tr)
    tr=tr or .3
    local s=N("UIStroke",{Color=WHITE,Thickness=th or 1.2,Transparency=0,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},o)
    N("UIGradient",{Transparency=NumberSequence.new({
        NumberSequenceKeypoint.new(0,tr),
        NumberSequenceKeypoint.new(.35,.82),
        NumberSequenceKeypoint.new(.65,.86),
        NumberSequenceKeypoint.new(1,math.min(tr+.12,1))}),Rotation=45},s)
    return s
end

local function shine(o,r)
    local f=N("Frame",{Size=UDim2.new(1,-(r or 8)*2,0,1),Position=UDim2.fromOffset(r or 8,1),BackgroundColor3=WHITE,BackgroundTransparency=0,BorderSizePixel=0,Active=false},o)
    N("UIGradient",{Transparency=NumberSequence.new({
        NumberSequenceKeypoint.new(0,1),
        NumberSequenceKeypoint.new(.5,.35),
        NumberSequenceKeypoint.new(1,1)})},f)
    return f
end

-- панель (Frame): градиент + обводка + блик
local function GF(o,kind,r,withShine)
    local c,t=kv(kind) o.BackgroundColor3=c o.BackgroundTransparency=t
    C(o,r)
    local g=N("UIGradient",{Color=ColorSequence.new(WHITE,Color3.fromRGB(185,200,250)),Transparency=NumberSequence.new(0,.22),Rotation=115},o)
    local s=ST(o,1.2,.28)
    local sh=withShine and shine(o,r) or nil
    local ent={o=o,k=kind,s=s,g=g,sh=sh}
    R[#R+1]=ent
    return ent
end

-- кнопка / поле ввода
local function GB(b,kind,r)
    if kind~="tab" then local c,t=kv(kind) b.BackgroundColor3=c b.BackgroundTransparency=t end
    C(b,r)
    local s=ST(b,1,.3)
    s.Transparency=.2
    local sh=shine(b,r)
    b.MouseEnter:Connect(function()tw(s,TI_FAST,{Transparency=0})end)
    b.MouseLeave:Connect(function()tw(s,TI_FAST,{Transparency=.2})end)
    R[#R+1]={o=b,k=kind,s=s,sh=sh}
    return b
end

local function sheen(o,r)
    local f=N("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=WHITE,BackgroundTransparency=0,BorderSizePixel=0,Active=false},o)
    C(f,r)
    local g=N("UIGradient",{Transparency=NumberSequence.new({
        NumberSequenceKeypoint.new(0,.74),
        NumberSequenceKeypoint.new(.3,.93),
        NumberSequenceKeypoint.new(.62,.98),
        NumberSequenceKeypoint.new(1,.9)}),Rotation=125},f)
    SHN[#SHN+1]=f
    return f,g
end

-- регистрация текста: role = "tx" | "mu" | "logo"
local function TXT(o,role)TL[#TL+1]={o=o,r=role or "tx"}return o end
local function BAR(o)BARS[#BARS+1]=o return o end

local vp=(workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(400,700)
local W=math.clamp(math.floor(vp.X*0.85),280,380)
local H=math.clamp(math.floor(vp.Y*0.65),360,500)

local win=N("Frame",{Size=UDim2.fromOffset(W,H),Position=UDim2.fromScale(.5,.5),AnchorPoint=Vector2.new(.5,.5),BorderSizePixel=0,Active=true},sg)
local winSheenF,winSheenGrad=sheen(win,18)
-- медленный «живой» блик, ползущий по стеклу
tw(winSheenGrad,TweenInfo.new(7,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Rotation=165})
-- слой частиц (снег / искры) под всем контентом
local fx=N("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,ClipsDescendants=true,Active=false},win)
GF(win,"win",18,true)
local scl=N("UIScale",{Scale=1},win)

local SW=50
local side=N("Frame",{Size=UDim2.fromOffset(SW,H-16),Position=UDim2.fromOffset(8,8),BorderSizePixel=0},win)
GF(side,"side",14,true)
local logoBtn=TXT(N("TextButton",{Size=UDim2.new(1,0,0,42),BackgroundTransparency=1,Text="FF",TextColor3=curT.logo,Font=Enum.Font.GothamBlack,TextSize=16,AutoButtonColor=false},side),"logo")

local tB={}
for i,k in ipairs({"L","J","P","A"})do
    local b=N("TextButton",{Size=UDim2.fromOffset(36,36),Position=UDim2.new(.5,-18,0,48+(i-1)*42),BackgroundColor3=i==1 and AC or CD,BackgroundTransparency=i==1 and curT.accT or curT.cardT,Text=k,TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=13,AutoButtonColor=false},side)
    TXT(b,"tx") GB(b,"tab",11) tB[i]=b
end
local rB=TXT(N("TextButton",{Size=UDim2.fromOffset(36,36),Position=UDim2.new(.5,-18,1,-84),Text="R",TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=13,AutoButtonColor=false},side))GB(rB,"ok",11)
local uB=TXT(N("TextButton",{Size=UDim2.fromOffset(36,36),Position=UDim2.new(.5,-18,1,-44),Text="U",TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=13,AutoButtonColor=false},side))GB(uB,"acc",11)

local mainX=SW+16 local mainW=W-mainX-8 local mainH=H-16
local main=N("Frame",{Size=UDim2.fromOffset(mainW,mainH),Position=UDim2.fromOffset(mainX,8),BackgroundTransparency=1},win)

local hdr=N("Frame",{Size=UDim2.new(1,0,0,40),BackgroundTransparency=1},main)
TXT(N("TextLabel",{Size=UDim2.new(1,-64,0,16),Position=UDim2.fromOffset(6,0),BackgroundTransparency=1,Text="FFlag Injector",TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left},hdr))
local flavorLbl=TXT(N("TextLabel",{Size=UDim2.new(1,-64,0,14),Position=UDim2.fromOffset(6,17),BackgroundTransparency=1,Text=(lang=="en" and curT.flavorEn or curT.flavor) or "",Font=Enum.Font.Code,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left},hdr),"acc")

-- бейджики за адвент-календарь (день 15 — красный, день 31 — синий)
local redBadge=N("TextButton",{Size=UDim2.fromOffset(15,15),Position=UDim2.fromOffset(98,1),BackgroundColor3=Color3.fromRGB(235,245,255),Text="",AutoButtonColor=false,Visible=false,ZIndex=2},hdr)
C(redBadge,8) N("UIStroke",{Color=Color3.fromRGB(60,60,70),Thickness=1,Transparency=.3},redBadge)
N("TextLabel",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text="FFx",TextColor3=Color3.fromRGB(30,30,35),Font=Enum.Font.GothamBlack,TextSize=5,TextScaled=false},redBadge)
C(N("Frame",{Size=UDim2.fromOffset(5,5),Position=UDim2.new(.5,-2,1,-4),BackgroundColor3=Color3.fromRGB(230,30,40),BorderSizePixel=0},redBadge),3)
local blueBadge=N("TextButton",{Size=UDim2.fromOffset(15,15),Position=UDim2.fromOffset(98,1),BackgroundColor3=Color3.fromRGB(235,245,255),Text="",AutoButtonColor=false,Visible=false,ZIndex=2},hdr)
C(blueBadge,8) N("UIStroke",{Color=Color3.fromRGB(60,60,70),Thickness=1,Transparency=.3},blueBadge)
N("TextLabel",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text="FFx",TextColor3=Color3.fromRGB(30,30,35),Font=Enum.Font.GothamBlack,TextSize=5},blueBadge)
C(N("Frame",{Size=UDim2.fromOffset(5,5),Position=UDim2.new(.5,-2,1,-4),BackgroundColor3=Color3.fromRGB(45,110,235),BorderSizePixel=0},blueBadge),3)
local function layoutBadges()
    redBadge.Position=UDim2.fromOffset(98,1)
    blueBadge.Position = redBadge.Visible and UDim2.fromOffset(118,1) or UDim2.fromOffset(98,1)
end
local function hb(t,x,kind)local b=TXT(N("TextButton",{Size=UDim2.fromOffset(26,26),Position=UDim2.new(1,x,.5,-13),Text=t,TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=12,AutoButtonColor=false},hdr))GB(b,kind,8)return b end
local closeB=hb("X",-60,"er") local hideB=hb("_",-32,"input")

do
    local d,ds,sp
    hdr.InputBegan:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then d,ds,sp=true,i.Position,win.Position end end)
    UIS.InputChanged:Connect(function(i)if d and(i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch)then local v=i.Position-ds win.Position=UDim2.new(sp.X.Scale,sp.X.Offset+v.X,sp.Y.Scale,sp.Y.Offset+v.Y)end end)
    UIS.InputEnded:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then d=false end end)
end

local cont=N("Frame",{Size=UDim2.new(1,0,1,-64),Position=UDim2.fromOffset(0,40),BackgroundTransparency=1,ClipsDescendants=true},main)
local pn={}
for i=1,4 do pn[i]=N("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=i==1},cont)end
local function tab(i)
    curTab=i
    for j,p in ipairs(pn)do p.Visible=j==i end
    for j,b in ipairs(tB)do
        tw(b,TI_FAST,{BackgroundColor3=j==i and AC or CD,BackgroundTransparency=j==i and curT.accT or curT.cardT})
    end
end
for i,b in ipairs(tB)do b.MouseButton1Click:Connect(function()
    if curTab~=i then playClick() end
    tab(i)
end)end

local st=N("TextLabel",{Size=UDim2.new(1,0,0,20),Position=UDim2.new(0,0,1,-22),BackgroundTransparency=1,Text="ready",TextColor3=MU,Font=Enum.Font.Gotham,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd},main)
local function S(t,ok)lastOk=ok and true or false st.Text=t st.TextColor3=ok and OK or ER end

-- ===================== УВЕДОМЛЕНИЯ (правый верхний угол) =====================
local toastBox=N("Frame",{Size=UDim2.fromOffset(190,400),AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-12,0,12),BackgroundTransparency=1,BorderSizePixel=0,Active=false},sg)
N("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder,HorizontalAlignment=Enum.HorizontalAlignment.Right},toastBox)
local tOrd=0
local function toast(text,col)
    tOrd+=1
    local wrap=N("Frame",{Size=UDim2.fromOffset(190,34),BackgroundTransparency=1,BorderSizePixel=0,LayoutOrder=tOrd},toastBox)
    local t=N("Frame",{Size=UDim2.fromScale(1,1),Position=UDim2.fromOffset(210,0)},wrap)
    GF(t,"win",11,true)
    local tb=N("Frame",{Size=UDim2.fromOffset(3,18),Position=UDim2.fromOffset(9,8),BackgroundColor3=col or OK,BorderSizePixel=0},t) C(tb,2)
    TXT(N("TextLabel",{Size=UDim2.new(1,-24,1,0),Position=UDim2.fromOffset(20,0),BackgroundTransparency=1,Text=text,TextColor3=TX,Font=Enum.Font.SourceSansBold,TextSize=17,TextXAlignment=Enum.TextXAlignment.Left},t))
    tw(t,TI_OPEN,{Position=UDim2.fromOffset(0,0)})
    task.delay(2.4,function()
        tw(t,TI_CLOSE,{Position=UDim2.fromOffset(210,0)})
        task.wait(.3)
        pcall(function()wrap:Destroy()end)
    end)
end

-- режим тестировщика: 4 тапа по логотипу "FF" подряд (ничего не сохраняется между запусками)
local testerMode=false
do
    local taps,lastTap=0,0
    logoBtn.MouseButton1Click:Connect(function()
        local now=tick()
        if now-lastTap>2 then taps=0 end
        lastTap=now
        taps+=1
        if taps>=4 then
            taps=0
            testerMode = not testerMode
            toast(testerMode and T("testerOn") or T("testerOff"), testerMode and OK or ER)
        end
    end)
end

-- несколько флагов подряд (JSON) складываются в одно уведомление
local pendAdd,pendUpd,flushing=0,0,false
local function queueToast(kind)
    if restoring then return end
    if kind=="add" then pendAdd+=1 else pendUpd+=1 end
    if flushing then return end
    flushing=true
    task.delay(.15,function()
        flushing=false
        local a,u=pendAdd,pendUpd
        pendAdd,pendUpd=0,0
        if a>0 then toast("добавлено "..a.." ФФ") end
        if u>0 then toast("обновлено "..u.." ФФ",curT.ac) end
    end)
end

-- зелёная вспышка новой/обновлённой строки, плавно возвращается к обычному виду
local function flashRow(e)
    local r=e.row
    if not r or not r.Parent then return end
    local g=Color3.fromRGB(70,230,130)
    local c,t=kv("card")
    local info=TweenInfo.new(2.4,Enum.EasingStyle.Quad,Enum.EasingDirection.Out,0,false,.8)
    r.BackgroundColor3=g r.BackgroundTransparency=.35
    tw(r,info,{BackgroundColor3=c,BackgroundTransparency=t})
    if e.st then e.st.Color=g tw(e.st,info,{Color=curT.stroke}) end
    if e.bar then e.bar.BackgroundColor3=g tw(e.bar,info,{BackgroundColor3=AC}) end
end

local function findFn(name)
    local fns = {
        function() return _G[name] end,
        function() return rawget(getfenv(0),name) end,
        function() local e=getgenv and getgenv() return e and e[name] end,
        function()
            if name=="setfflag" then return setfflag end
            if name=="setflag" then return setflag end
            if name=="getfflag" then return getfflag end
            if name=="getflag" then return getflag end
        end,
        function() if type(debug)=="table" then return debug[name] end end,
    }
    for _,fn in ipairs(fns) do
        local ok,v = pcall(fn)
        if ok and type(v)=="function" then return v end
    end
    return nil
end

local setf = findFn("setfflag") or findFn("setflag")
local getf = findFn("getfflag") or findFn("getflag")

-- ★ FIX: правильный тип (число для Int, bool для bool) + проверка возврата
local function trySetRaw(name, value)
    if not setf then return false end
    local vs = tostring(value):gsub("^%s*(.-)%s*$","%1")
    local cands = {}
    local isInt = name:find("Int") or name:find("int") or name:find("FInt")
    if isInt then
        local num = tonumber(vs)
        if num then
            cands[#cands+1] = math.floor(num)
            cands[#cands+1] = tostring(math.floor(num))
        end
    elseif vs:lower()=="true" or vs:lower()=="false" then
        cands[#cands+1] = vs:lower()=="true"
        cands[#cands+1] = vs:lower()
    end
    cands[#cands+1] = vs
    for _,c in ipairs(cands) do
        local ok, ret = pcall(setf, name, c)
        if ok and ret ~= false then return true end
    end
    return false
end

-- ★ FIX: возвращаем actualName (под каким именем реально лёг флаг)
local function inject(n,v)
    if not setf then return false,"no setfflag",nil end
    n = tostring(n):gsub("^%s*(.-)%s*$","%1")
    if n=="" then return false,"empty",nil end
    local vs = tostring(v):gsub("^%s*(.-)%s*$","%1")
    if trySetRaw(n, vs) then return true, "ok", n end
    local s = n:gsub("^[DF]*[Ff]lag",""):gsub("^[DF]*[Ii]nt",""):gsub("^[DF]*[Ss]tring",""):gsub("^[DF]*[Ll]og","")
    if s~="" and s~=n then
        if trySetRaw(s, vs) then return true, "stripped", s end
    end
    return false, "failed", nil
end

local RD={DFIntTaskSchedulerTargetFps="60",FFlagTaskSchedulerUncapFps="false",FFlagDebugDisplayFPS="false",DFIntDebugFRMQualityLevelOverride="10",FIntRenderShadowIntensity="0",FFlagDisablePostFx="false",FFlagDebugDisableOTAMMS="false",DFIntS2PhysicsSenderRate="15",FIntRenderMsaa="1",DFIntHttpCurlConnectionCacheSize="32",DFIntRenderTextureQualityOverride="0"}

-- ★ FIX: hardReset с правильными типами, проверкой и actualName
local function hardReset(nm, orig, actualName)
    if not setf then return false, "no setf" end
    local name = actualName or nm
    -- 1: восстановить orig
    if orig ~= nil then
        if trySetRaw(name, orig) then
            if getf then
                local okg, gv = pcall(getf, name)
                if okg and gv ~= nil and tostring(gv) == tostring(orig) then
                    return true, "restored"
                end
            else
                return true, "restored"
            end
        end
    end
    -- 2: дефолт Roblox из таблицы
    if RD[nm] then
        if trySetRaw(name, RD[nm]) then
            if getf then
                local okg, gv = pcall(getf, name)
                if okg and gv ~= nil and tostring(gv) == tostring(RD[nm]) then
                    return true, "default"
                end
            else
                return true, "default"
            end
        end
    end
    -- 3: nil + нейтральное
    pcall(setf, name, nil)
    if nm:find("Flag") then pcall(setf, name, false) end
    if nm:find("Int") then pcall(setf, name, 0) end
    return true, "nil"
end

-- LIST
local LP=pn[1]
N("UIListLayout",{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},LP)
local addBar=N("Frame",{Size=UDim2.new(1,0,0,34),LayoutOrder=1},LP)
GF(addBar,"card",11,false)
N("UIPadding",{PaddingLeft=UDim.new(0,6),PaddingRight=UDim.new(0,6),PaddingTop=UDim.new(0,4),PaddingBottom=UDim.new(0,4)},addBar)
N("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,4),VerticalAlignment=Enum.VerticalAlignment.Center,SortOrder=Enum.SortOrder.LayoutOrder},addBar)
local nB=TXT(N("TextBox",{Size=UDim2.new(1,-88,1,0),BackgroundTransparency=1,Text="",TextColor3=TX,PlaceholderText="",PlaceholderColor3=MU,Font=Enum.Font.Code,TextSize=10,ClearTextOnFocus=false,LayoutOrder=1},addBar))
local vB=TXT(N("TextBox",{Size=UDim2.fromOffset(58,24),Text="",TextColor3=TX,PlaceholderText="",PlaceholderColor3=MU,Font=Enum.Font.Code,TextSize=10,ClearTextOnFocus=false,LayoutOrder=2},addBar))GB(vB,"input",7)
local pB=TXT(N("TextButton",{Size=UDim2.fromOffset(24,24),Text="+",TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=15,AutoButtonColor=false,LayoutOrder=3},addBar))GB(pB,"acc",8)
local scr=N("ScrollingFrame",{Size=UDim2.new(1,0,1,-40),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=WHITE,ScrollBarImageTransparency=.55,CanvasSize=UDim2.new(),ScrollingDirection=Enum.ScrollingDirection.Y,LayoutOrder=2},LP)
N("UIListLayout",{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder},scr)

local AF={} local ord=0

-- ===================== СОХРАНЕНИЕ МЕЖДУ ПЛЕЙСАМИ =====================
saveState=function()
    if restoring then return end
    if typeof(writefile)~="function" then return end
    local data={}
    for nm,e in pairs(AF) do data[nm]={value=e.value, disabled=e.disabled or false} end
    pcall(function() writefile(SAVE_FILE, HS:JSONEncode(data)) end)
end
local function upd()local h=4 for _,c in ipairs(scr:GetChildren())do if c:IsA("Frame")then h=h+c.Size.Y.Offset+4 end end scr.CanvasSize=UDim2.new(0,0,0,h)end

-- внешний вид строки при временном отключении флага (кнопка "=")
setRowDisabledStyle=function(e,off)
    if not e.row then return end
    if off then
        tw(e.row,TI_FAST,{BackgroundTransparency=math.min(curT.cardT+.08,1)})
        if e.st then tw(e.st,TI_FAST,{Transparency=.78}) end
        if e.bar then tw(e.bar,TI_FAST,{BackgroundColor3=MU}) end
        if e.vl then e.vl.Text="откл. = "..e.value end
        if e.tgB then e.tgB.Text="▶" end
    else
        local c,t=kv("card")
        tw(e.row,TI_FAST,{BackgroundColor3=c,BackgroundTransparency=t})
        if e.st then tw(e.st,TI_FAST,{Transparency=.28}) end
        if e.bar then tw(e.bar,TI_FAST,{BackgroundColor3=AC}) end
        if e.vl then e.vl.Text="= "..e.value end
        if e.tgB then e.tgB.Text="=" end
    end
end

local function mkRow(nm)
    ord+=1 local e=AF[nm]
    local r=N("Frame",{Size=UDim2.new(1,0,0,44),LayoutOrder=ord},scr)
    local rent=GF(r,"card",11,true)
    local bar=BAR(N("Frame",{Size=UDim2.fromOffset(3,26),Position=UDim2.fromOffset(4,9),BackgroundColor3=AC,BorderSizePixel=0},r)) C(bar,2)
    TXT(N("TextLabel",{Size=UDim2.new(1,-94,0,14),Position=UDim2.fromOffset(14,5),BackgroundTransparency=1,Text=nm,TextColor3=TX,Font=Enum.Font.Code,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd},r))
    e.vl=TXT(N("TextLabel",{Size=UDim2.new(1,-94,0,12),Position=UDim2.fromOffset(14,22),BackgroundTransparency=1,Text="= "..e.value,TextColor3=MU,Font=Enum.Font.Code,TextSize=9,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd},r),"mu")
    local eb=TXT(N("TextButton",{Size=UDim2.fromOffset(24,24),Position=UDim2.new(1,-80,.5,-12),Text="E",TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=11,AutoButtonColor=false},r))GB(eb,"input",8)
    local tgB=TXT(N("TextButton",{Size=UDim2.fromOffset(24,24),Position=UDim2.new(1,-54,.5,-12),Text="=",TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=13,AutoButtonColor=false},r))GB(tgB,"input",8)
    local xb=TXT(N("TextButton",{Size=UDim2.fromOffset(24,24),Position=UDim2.new(1,-28,.5,-12),Text="X",TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=11,AutoButtonColor=false},r))GB(xb,"er",8)
    e.row=r e.st=rent.s e.bar=bar e.tgB=tgB
    e.disabled = e.disabled or false
    if e.disabled then setRowDisabledStyle(e,true) end
    xb.MouseButton1Click:Connect(function()
        confirmDlg(T("delTitle"), nm, function()
            if AF[nm]~=e then return end
            local ok, how = hardReset(nm, e.orig, e.actualName)
            r:Destroy() AF[nm]=nil upd()
            saveState()
            S("removed "..nm.." ("..(how or "?")..")", ok)
        end)
    end)
    tgB.MouseButton1Click:Connect(function()
        if AF[nm]~=e then return end
        if e.disabled then
            local ok,info,an = inject(nm, e.value)
            if an then e.actualName = an end
            e.disabled = false
            setRowDisabledStyle(e,false)
            saveState()
            S("включено "..nm, ok)
        else
            local ok, how = hardReset(nm, e.orig, e.actualName)
            e.disabled = true
            setRowDisabledStyle(e,true)
            saveState()
            S("выключено "..nm.." ("..(how or "?")..")", ok)
        end
    end)
    eb.MouseButton1Click:Connect(function()nB.Text=nm vB.Text=e.value end)
    upd()
    flashRow(e)
end

-- ★ FIX: orig ДО inject, actualName после
local function apply(n,v)
    n=tostring(n):gsub("^%s*(.-)%s*$","%1")
    v=tostring(v):gsub("^%s*(.-)%s*$","%1")
    if n=="" or v=="" then return false,"empty" end
    if AF[n] then
        local ok,info,an = inject(n,v)
        if not ok then return false,info end
        AF[n].value=v
        if an then AF[n].actualName = an end
        AF[n].vl.Text="= "..v
        if AF[n].disabled then AF[n].disabled=false setRowDisabledStyle(AF[n],false) end
        flashRow(AF[n])
        queueToast("upd")
        saveState()
        return true, info
    end
    local orig = nil
    if getf then
        local okg, g = pcall(getf, n)
        if okg then orig = g end
    end
    local ok,info,an = inject(n,v)
    if not ok then return false,info end
    AF[n] = {value=v, orig=orig, actualName=an, disabled=false}
    mkRow(n)
    queueToast("add")
    saveState()
    return true, info
end

local function add()
    if nB.Text=="" or vB.Text=="" then S("fill fields",false) return end
    local ok,info=apply(nB.Text,vB.Text)
    if ok then S("added "..nB.Text,true) nB.Text="" vB.Text=""
    else S(info,false) end
end
pB.MouseButton1Click:Connect(add)
nB.FocusLost:Connect(function(e)if e and vB.Text==""then vB:CaptureFocus()end end)
vB.FocusLost:Connect(function(e)if e then add()end end)

-- JSON
local JP=pn[2]
N("UIListLayout",{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},JP)
local jb=TXT(N("TextBox",{Size=UDim2.new(1,0,1,-40),Text="",TextColor3=TX,PlaceholderText="",PlaceholderColor3=MU,Font=Enum.Font.Code,TextSize=10,TextWrapped=true,MultiLine=true,TextYAlignment=Enum.TextYAlignment.Top,TextXAlignment=Enum.TextXAlignment.Left,ClearTextOnFocus=false,LayoutOrder=1},JP))
GB(jb,"card",11)
N("UIPadding",{PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8),PaddingTop=UDim.new(0,6),PaddingBottom=UDim.new(0,6)},jb)
local jRow=N("Frame",{Size=UDim2.new(1,0,0,32),BackgroundTransparency=1,LayoutOrder=2},JP)
N("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},jRow)
local jB=TXT(N("TextButton",{Size=UDim2.new(.62,-3,1,0),Text=T("jsonApply"),TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=11,AutoButtonColor=false,LayoutOrder=1},jRow))GB(jB,"ok",11)
local jClearB=TXT(N("TextButton",{Size=UDim2.new(.38,-3,1,0),Text=T("jsonClear"),TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=11,AutoButtonColor=false,LayoutOrder=2},jRow))GB(jClearB,"er",11)
jB.MouseButton1Click:Connect(function()
    if jb.Text==""then S("JSON empty",false)return end
    local okp,p=pcall(function()return HS:JSONDecode(jb.Text)end)
    if not okp or type(p)~="table"then S("bad JSON",false)return end
    local a,f=0,0
    for n,v in pairs(p)do if apply(n,v)then a+=1 else f+=1 end end
    S(string.format("ok %d err %d",a,f),a>0)
    if a>0 then tab(1)end
end)
jClearB.MouseButton1Click:Connect(function()
    jb.Text=""
    S("поле JSON очищено",true)
end)

-- PRESETS
do
    local PS=N("ScrollingFrame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=WHITE,ScrollBarImageTransparency=.55,CanvasSize=UDim2.new(),ScrollingDirection=Enum.ScrollingDirection.Y},pn[3])
    N("UIListLayout",{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder},PS)
    local prs={
    {"FPS 60","DFIntTaskSchedulerTargetFps","60"},{"FPS 120","DFIntTaskSchedulerTargetFps","120"},
    {"FPS 144","DFIntTaskSchedulerTargetFps","144"},{"FPS 240","DFIntTaskSchedulerTargetFps","240"},
    {"FPS 999","DFIntTaskSchedulerTargetFps","999"},{"Uncap","FFlagTaskSchedulerUncapFps","true"},
    {"Show FPS","FFlagDebugDisplayFPS","true"},{"Max GFX","DFIntDebugFRMQualityLevelOverride","21"},
    {"Low GFX","DFIntDebugFRMQualityLevelOverride","1"},{"No Shadow","FIntRenderShadowIntensity","0"},
    {"No PostFX","FFlagDisablePostFx","true"},{"No OTA","FFlagDebugDisableOTAMMS","true"},
    {"Fast Net","DFIntS2PhysicsSenderRate","60"},{"MSAA x4","FIntRenderMsaa","4"},
    {"Cache 256","DFIntHttpCurlConnectionCacheSize","256"},
    }
    local psOrd=0
    addPresetRow=function(p)
        psOrd+=1
        local b=N("TextButton",{Size=UDim2.new(1,0,0,34),Text="",AutoButtonColor=false,LayoutOrder=psOrd},PS)
        GB(b,"card",11)
        TXT(N("TextLabel",{Size=UDim2.new(1,-14,0,14),Position=UDim2.fromOffset(10,3),BackgroundTransparency=1,Text=p[1],TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left},b))
        TXT(N("TextLabel",{Size=UDim2.new(1,-14,0,12),Position=UDim2.fromOffset(10,18),BackgroundTransparency=1,Text=p[2],TextColor3=MU,Font=Enum.Font.Code,TextSize=8,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd},b),"mu")
        b.MouseButton1Click:Connect(function()
            local ok = apply(p[2],p[3])
            if ok then N("UIStroke",{Color=OK,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},b) S(p[1].." OK",true)
            else S(p[1].." FAILED",false) end
            tab(1)
        end)
        PS.CanvasSize=UDim2.new(0,0,0,psOrd*38)
        return b
    end
    for i,p in ipairs(prs)do addPresetRow(p) end
end

-- ДОПОЛНИТЕЛЬНО (ранее "Визуал") — визуал одной кнопкой + адвент-календарь + язык
local VP=pn[4]
N("UIListLayout",{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},VP)
local addHdr=TXT(N("TextLabel",{Size=UDim2.new(1,0,0,18),BackgroundTransparency=1,Text=T("addTab"),TextColor3=MU,Font=Enum.Font.GothamBold,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=0},VP),"mu")

local function mkMenuBtn(txt,order)
    local b=N("TextButton",{Size=UDim2.new(1,0,0,40),Text="",AutoButtonColor=false,LayoutOrder=order},VP)
    GB(b,"card",11)
    local lbl=TXT(N("TextLabel",{Size=UDim2.new(1,-16,1,0),Position=UDim2.fromOffset(12,0),BackgroundTransparency=1,Text=txt,TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=12,TextXAlignment=Enum.TextXAlignment.Left},b))
    return b,lbl
end
local visBtn,visLbl=mkMenuBtn(string.format(T("visBtn"),curT.name),1)
local advBtn,advLbl=mkMenuBtn(T("advBtn"),2)
local langBtn,langLbl=mkMenuBtn(T("langBtn"),3)

-- общее всплывающее окно-список (для выбора темы и для адвент-календаря)
local pop=N("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,Active=false,Visible=false,ZIndex=60},sg)
local popBox=N("Frame",{Size=UDim2.fromOffset(280,260),AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Active=true},pop)
GF(popBox,"win",16,true)
local popScl=N("UIScale",{Scale=.9},popBox)
local popTitle=TXT(N("TextLabel",{Size=UDim2.new(1,-44,0,30),Position=UDim2.fromOffset(14,10),BackgroundTransparency=1,Text="",TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=14,TextXAlignment=Enum.TextXAlignment.Left},popBox))
local popCloseB=TXT(N("TextButton",{Size=UDim2.fromOffset(26,26),Position=UDim2.new(1,-36,0,10),Text="X",TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=12,AutoButtonColor=false},popBox))GB(popCloseB,"er",8)
local popContent=N("Frame",{Size=UDim2.new(1,-28,1,-50),Position=UDim2.fromOffset(14,44),BackgroundTransparency=1,ClipsDescendants=true},popBox)

local function popShow(title,w,h)
    popTitle.Text=title
    popBox.Size=UDim2.fromOffset(w or 280,h or 260)
    pop.Visible=true popScl.Scale=.9
    tw(popScl,TI_OPEN,{Scale=1})
end
local function popHide()
    tw(popScl,TI_CLOSE,{Scale=.9})
    task.delay(.2,function()pop.Visible=false end)
end
popCloseB.MouseButton1Click:Connect(popHide)
local function clearPop() for _,c in ipairs(popContent:GetChildren())do pcall(function()c:Destroy()end)end end

do
    local function showBadgeInfo(msg)
        clearPop()
        TXT(N("TextLabel",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text=msg,TextColor3=TX,Font=Enum.Font.SourceSansBold,TextSize=16,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top},popContent))
        popShow("FFx",260,140)
    end
    redBadge.MouseButton1Click:Connect(function() showBadgeInfo(T("badge15Msg")) end)
    blueBadge.MouseButton1Click:Connect(function() showBadgeInfo(T("badge31Msg")) end)

    -- иконка подарка из простых фигур (без внешних картинок)
    local function makeGiftIcon(parent,size)
        size=size or 70
        local box=N("Frame",{Size=UDim2.fromOffset(size,size*.72),Position=UDim2.fromOffset(0,size*.28),BackgroundColor3=Color3.fromRGB(205,55,65),BorderSizePixel=0},parent)
        C(box,6)
        local lid=N("Frame",{Size=UDim2.fromOffset(size*1.08,size*.16),Position=UDim2.fromOffset(-size*.04,size*.20),BackgroundColor3=Color3.fromRGB(170,40,50),BorderSizePixel=0},parent) C(lid,4)
        N("Frame",{Size=UDim2.fromOffset(size*.16,size),Position=UDim2.fromOffset(size*.42,0),BackgroundColor3=Color3.fromRGB(255,215,110),BorderSizePixel=0},parent)
        N("Frame",{Size=UDim2.fromOffset(size,size*.14),Position=UDim2.fromOffset(0,size*.21),BackgroundColor3=Color3.fromRGB(255,215,110),BorderSizePixel=0},parent)
        local bowL=N("Frame",{Size=UDim2.fromOffset(size*.18,size*.14),Position=UDim2.fromOffset(size*.32,size*.02),BackgroundColor3=Color3.fromRGB(255,215,110),BorderSizePixel=0,Rotation=-25},parent) C(bowL,4)
        local bowR=N("Frame",{Size=UDim2.fromOffset(size*.18,size*.14),Position=UDim2.fromOffset(size*.5,size*.02),BackgroundColor3=Color3.fromRGB(255,215,110),BorderSizePixel=0,Rotation=25},parent) C(bowR,4)
    end

    -- окно "Хотите открыть подарок?" (отдельный слой поверх адвент-попапа)
    local giftDlg=N("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,Active=false,Visible=false,ZIndex=70},sg)
    local giftBox=N("Frame",{Size=UDim2.fromOffset(220,210),AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Active=true},giftDlg)
    GF(giftBox,"win",16,true)
    local giftScl=N("UIScale",{Scale=.9},giftBox)
    makeGiftIcon(N("Frame",{Size=UDim2.fromOffset(70,70),Position=UDim2.new(.5,-35,0,14),BackgroundTransparency=1},giftBox),70)
    local giftMsg=TXT(N("TextLabel",{Size=UDim2.new(1,-20,0,40),Position=UDim2.fromOffset(10,94),BackgroundTransparency=1,Text="",TextColor3=TX,Font=Enum.Font.SourceSansBold,TextSize=16,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Center},giftBox))
    local giftYesB=TXT(N("TextButton",{Size=UDim2.fromOffset(90,32),Position=UDim2.new(.5,-96,1,-44),Text="",TextColor3=TX,Font=Enum.Font.SourceSansBold,TextSize=16,AutoButtonColor=false},giftBox))GB(giftYesB,"ok",10)
    local giftNoB=TXT(N("TextButton",{Size=UDim2.fromOffset(90,32),Position=UDim2.new(.5,6,1,-44),Text="",TextColor3=TX,Font=Enum.Font.SourceSansBold,TextSize=16,AutoButtonColor=false},giftBox))GB(giftNoB,"input",10)
    local giftYesCb=nil
    giftShow=function(onYes)
        giftMsg.Text=T("giftAsk") giftYesB.Text=T("yes") giftNoB.Text=T("no")
        giftYesCb=onYes
        giftDlg.Visible=true giftScl.Scale=.9
        tw(giftScl,TI_OPEN,{Scale=1})
    end
    giftHide=function()
        tw(giftScl,TI_CLOSE,{Scale=.9})
        task.delay(.2,function()giftDlg.Visible=false end)
    end
    giftYesB.MouseButton1Click:Connect(function() local f=giftYesCb giftYesCb=nil giftHide() if f then pcall(f) end end)
    giftNoB.MouseButton1Click:Connect(function() giftYesCb=nil giftHide() end)
end

-- выбор темы
local function openVisualPicker()
    clearPop()
    for i,t in ipairs(themes) do
        local b=N("TextButton",{Size=UDim2.new(1,0,0,44),Position=UDim2.fromOffset(0,(i-1)*50),Text="",AutoButtonColor=false},popContent)
        GB(b,"card",11)
        TXT(N("TextLabel",{Size=UDim2.fromOffset(26,44),Position=UDim2.fromOffset(6,0),BackgroundTransparency=1,Text=tostring(i),TextColor3=TX,Font=Enum.Font.GothamBlack,TextSize=16},b),"logo")
        TXT(N("TextLabel",{Size=UDim2.new(1,-70,0,16),Position=UDim2.fromOffset(34,6),BackgroundTransparency=1,Text=t.name,TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=12,TextXAlignment=Enum.TextXAlignment.Left},b))
        TXT(N("TextLabel",{Size=UDim2.new(1,-70,0,12),Position=UDim2.fromOffset(34,24),BackgroundTransparency=1,Text=t.desc,TextColor3=MU,Font=Enum.Font.Code,TextSize=9,TextXAlignment=Enum.TextXAlignment.Left},b),"mu")
        if i==curTheme then local dot=N("Frame",{Size=UDim2.fromOffset(8,8),Position=UDim2.new(1,-18,.5,-4),BackgroundColor3=AC,BorderSizePixel=0},b) C(dot,4) end
        b.MouseButton1Click:Connect(function() setTheme(i) popHide() end)
    end
    popShow(T("visTitle"),280,20+#themes*50)
end
visBtn.MouseButton1Click:Connect(openVisualPicker)

-- адвент-календарь (декабрь, пожелания на 2027)
local advOpened={}   -- дверка доступна по дате (дошли до этого дня)
local advRevealed={} -- подарок подтверждён и открыт пользователем
local DAY10_FLAG_NAME="FIntNonSolidFloorPercentForceApplication"
local DAY10_FLAG_VALUE="-9000"
local DAY10_DESC_RU="Если кто-то встанет на твою голову и начнёт прыгать, то есть шанс флинга."
local DAY10_DESC_EN="If someone stands on your head and starts jumping, there's a chance of a fling."
local flingPresetAdded=false
local function day10Text()
    local desc = lang=="en" and DAY10_DESC_EN or DAY10_DESC_RU
    return DAY10_FLAG_NAME.." = "..DAY10_FLAG_VALUE.."\n\n"..desc
end
local function loadAdvent()
    if typeof(isfile)~="function" or typeof(readfile)~="function" then return end
    local okE,exists=pcall(isfile,ADV_FILE)
    if not okE or not exists then return end
    local okR,raw=pcall(readfile,ADV_FILE)
    if not okR or type(raw)~="string" or raw=="" then return end
    local okD,data=pcall(function() return HS:JSONDecode(raw) end)
    if okD and type(data)=="table" then
        if type(data.opened)=="table" then advOpened=data.opened end
        if type(data.revealed)=="table" then advRevealed=data.revealed end
    end
end
local function saveAdvent()
    if typeof(writefile)~="function" then return end
    pcall(function() writefile(ADV_FILE, HS:JSONEncode({opened=advOpened,revealed=advRevealed})) end)
end
local function todayDec()
    if typeof(os)~="table" or typeof(os.date)~="function" then return nil end
    local okT,t=pcall(os.date,"*t")
    if not okT or type(t)~="table" or t.month~=12 then return nil end
    return math.clamp(t.day,1,25)
end
local function advanceAdvent()
    local today=todayDec()
    if not today then return end
    local changed=false
    for d=1,today do
        local k=tostring(d)
        if not advOpened[k] then advOpened[k]=true changed=true end
    end
    if changed then saveAdvent() end
end
loadAdvent()
advanceAdvent()
-- восстановить награды/пресет из прошлых сессий
if advRevealed["15"] then redBadge.Visible=true end
if advRevealed["31"] then blueBadge.Visible=true end
layoutBadges()
if advRevealed["10"] and not flingPresetAdded then
    addPresetRow({"Fling Chance", DAY10_FLAG_NAME, DAY10_FLAG_VALUE})
    flingPresetAdded=true
end

local WISHES_RU={
    "Пусть 2027 начнётся легко, без спешки и суеты.",
    "Пусть в новом году будет больше поводов для искренней улыбки.",
    "Пусть все начатые дела доводятся до конца без лишних нервов.",
    "Пусть рядом будут люди, с которыми легко и тепло.",
    "Пусть здоровья хватит на все задуманные планы.",
    "Пусть любимое дело приносит не только пользу, но и радость.",
    "Пусть 2027 подарит хотя бы одно настоящее приключение.",
    "Пусть дом всегда остаётся местом, куда хочется возвращаться.",
    "Пусть финансы растут быстрее, чем список хотелок.",
    "Пусть в новом году будет меньше тревог и больше сна.",
    "Пусть старые обиды останутся в прошлом году.",
    "Пусть получится то, на что в этом году не хватило смелости.",
    "Пусть близкие будут здоровы и счастливы весь год.",
    "Пусть новый год принесёт неожиданную, но приятную новость.",
    "Пусть терпения хватит даже на самые трудные дни.",
    "Пусть будет время не только на дела, но и на отдых.",
    "Пусть 2027 станет годом маленьких, но настоящих побед.",
    "Пусть дружба проверяется только хорошими временами.",
    "Пусть получится найти баланс между работой и жизнью.",
    "Пусть всё загаданное под бой курантов сбудется.",
    "Пусть в новом году будет меньше случайностей и больше удачи.",
    "Пусть любые перемены в 2027 будут к лучшему.",
    "Пусть рядом всегда найдётся повод для доброго смеха.",
    "Пусть 2027 запомнится теплом, а не трудностями.",
    "С Новым 2027 годом! Пусть он будет твоим лучшим годом.",
}
local WISHES_EN={
    "May 2027 start calmly, without rush or stress.",
    "May the new year bring more reasons for a genuine smile.",
    "May every project you start get finished without extra nerves.",
    "May you be surrounded by people who feel easy and warm.",
    "May you have enough health for everything you've planned.",
    "May your favorite work bring joy, not just results.",
    "May 2027 give you at least one real adventure.",
    "May home always stay a place you want to return to.",
    "May your finances grow faster than your wishlist.",
    "May the new year bring less worry and more sleep.",
    "May old grudges stay behind in the old year.",
    "May you finally do what you didn't dare to this year.",
    "May your loved ones stay healthy and happy all year.",
    "May the new year bring one unexpected, pleasant surprise.",
    "May you have patience even on the hardest days.",
    "May you find time for rest, not only for tasks.",
    "May 2027 be a year of small but real wins.",
    "May friendship only ever be tested by good times.",
    "May you find balance between work and life.",
    "May everything you wish for at midnight come true.",
    "May the new year bring less bad luck and more good.",
    "May every change in 2027 turn out for the better.",
    "May there always be a reason for a good laugh nearby.",
    "May 2027 be remembered for warmth, not hardship.",
    "Happy 2027! May it be your best year yet.",
}

local function openAdvent()
    clearPop()
    local today=todayDec()
    local cols,sz,gap=5,44,6
    local grid=N("Frame",{Size=UDim2.fromOffset(cols*(sz+gap)-gap,5*(sz+gap)-gap),Position=UDim2.fromOffset(0,0),BackgroundTransparency=1},popContent)
    local wishLbl=TXT(N("TextLabel",{Size=UDim2.new(1,0,0,70),Position=UDim2.fromOffset(0,5*(sz+gap)-gap+10),BackgroundTransparency=1,Text="",TextColor3=MU,Font=Enum.Font.Code,TextSize=10,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top},popContent),"mu")
    for d=1,25 do
        local row=math.floor((d-1)/cols) local col=(d-1)%cols
        local unlocked=testerMode or advOpened[tostring(d)]==true
        local revealed=testerMode or advRevealed[tostring(d)]==true
        local btn=N("TextButton",{Size=UDim2.fromOffset(sz,sz),Position=UDim2.fromOffset(col*(sz+gap),row*(sz+gap)),BackgroundColor3=revealed and OK or (unlocked and AC or CD),BackgroundTransparency=revealed and .35 or (unlocked and .25 or .86),Text="",AutoButtonColor=false},grid)
        C(btn,9)
        local numLbl=TXT(N("TextLabel",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text=tostring(d),TextColor3=(unlocked or revealed) and TX or MU,Font=Enum.Font.GothamBold,TextSize=14},btn))
        local function showContent()
            if d==10 then wishLbl.Text=day10Text()
            else wishLbl.Text=(lang=="en" and WISHES_EN[d] or WISHES_RU[d]) or "" end
        end
        btn.MouseButton1Click:Connect(function()
            playClick()
            if revealed then
                showContent()
            elseif unlocked then
                giftShow(function()
                    advRevealed[tostring(d)]=true
                    saveAdvent()
                    revealed=true
                    tw(btn,TI_FAST,{BackgroundColor3=OK,BackgroundTransparency=.35})
                    numLbl.TextColor3=TX
                    showContent()
                    if d==10 and not flingPresetAdded then
                        addPresetRow({"Fling Chance", DAY10_FLAG_NAME, DAY10_FLAG_VALUE})
                        flingPresetAdded=true
                    elseif d==15 then
                        redBadge.Visible=true layoutBadges()
                    elseif d==31 then
                        blueBadge.Visible=true layoutBadges()
                    end
                end)
            elseif today then
                wishLbl.Text=string.format(T("advLocked"),d)
            else
                wishLbl.Text=T("advOut")
            end
        end)
    end
    popShow(T("advTitle"), cols*(sz+gap)+28, 5*(sz+gap)+110)
end
advBtn.MouseButton1Click:Connect(openAdvent)

-- переключение языка
local function refreshLangTexts()
    visLbl.Text=string.format(T("visBtn"),curT.name)
    advLbl.Text=T("advBtn")
    langLbl.Text=T("langBtn")
    addHdr.Text=T("addTab")
    flavorLbl.Text=(lang=="en" and curT.flavorEn or curT.flavor) or ""
    jB.Text=T("jsonApply")
    jClearB.Text=T("jsonClear")
    if yesB then yesB.Text=T("yes") end
    if noB then noB.Text=T("no") end
end
langBtn.MouseButton1Click:Connect(function()
    lang = lang=="ru" and "en" or "ru"
    saveLang()
    refreshLangTexts()
    S(lang=="ru" and "язык: русский" or "language: english", true)
end)

local function refreshSel()
    visLbl.Text=string.format(T("visBtn"),curT.name)
end

-- R: всё активное → hardReset
rB.MouseButton1Click:Connect(function()
    local a,okc=0,0
    for nm,e in pairs(AF)do
        local ok = hardReset(nm, e.orig, e.actualName)
        if ok then okc+=1 end
        if e.row then e.row:Destroy() end
        a+=1
    end
    AF={} upd()
    saveState()
    S(string.format("reset %d (ok %d)",a,okc), okc>0)
end)

-- U: только к orig
uB.MouseButton1Click:Connect(function()
    if not setf then S("no setfflag",false)return end
    local n=0
    for nm,e in pairs(AF)do
        local name = e.actualName or nm
        if e.orig~=nil then trySetRaw(name, e.orig) else pcall(setf, name, nil) end
        if e.row then e.row:Destroy() end
        n+=1
    end
    AF={} upd()
    saveState()
    S("restored "..n, n>0)
end)

-- PILL
local pill=N("Frame",{Size=UDim2.fromOffset(44,44),Position=UDim2.new(1,-60,.5,-22),Visible=false,Active=true,ClipsDescendants=true},sg)
GF(pill,"pill",22,false)
TXT(N("TextLabel",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text="FF",TextColor3=TX,Font=Enum.Font.GothamBlack,TextSize=14},pill))

-- ===================== ОКНО ПОДТВЕРЖДЕНИЯ (Да / Нет) =====================
local dlgYes
local dlg=N("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,Active=false,Visible=false,ZIndex=50},sg)
local dbox=N("Frame",{Size=UDim2.fromOffset(260,140),AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Active=true},dlg)
GF(dbox,"win",16,true)
local dsc=N("UIScale",{Scale=.9},dbox)
local dMsg=TXT(N("TextLabel",{Size=UDim2.new(1,-24,0,50),Position=UDim2.fromOffset(12,14),BackgroundTransparency=1,Text="",TextColor3=TX,Font=Enum.Font.SourceSansBold,TextSize=20,TextWrapped=true},dbox))
local dSub=TXT(N("TextLabel",{Size=UDim2.new(1,-24,0,16),Position=UDim2.fromOffset(12,64),BackgroundTransparency=1,Text="",TextColor3=MU,Font=Enum.Font.Code,TextSize=10,TextTruncate=Enum.TextTruncate.AtEnd},dbox),"mu")
yesB=TXT(N("TextButton",{Size=UDim2.fromOffset(112,34),Position=UDim2.new(.5,-120,1,-48),Text=T("yes"),TextColor3=TX,Font=Enum.Font.SourceSansBold,TextSize=19,AutoButtonColor=false},dbox))GB(yesB,"er",11)
noB=TXT(N("TextButton",{Size=UDim2.fromOffset(112,34),Position=UDim2.new(.5,8,1,-48),Text=T("no"),TextColor3=TX,Font=Enum.Font.SourceSansBold,TextSize=19,AutoButtonColor=false},dbox))GB(noB,"input",11)

local function dClose()
    dlgOpen=false
    tw(dsc,TI_CLOSE,{Scale=.9})
    task.delay(.2,function()if not dlgOpen then dlg.Visible=false end end)
end
confirmDlg=function(msg,sub,onYes)
    dMsg.Text=msg dSub.Text=sub or ""
    dlgYes=onYes dlgOpen=true
    dlg.Visible=true dsc.Scale=.9
    tw(dsc,TI_OPEN,{Scale=1})
end
yesB.MouseButton1Click:Connect(function()
    local f=dlgYes dlgYes=nil
    dClose()
    if f then pcall(f) end
end)
noB.MouseButton1Click:Connect(function()dlgYes=nil dClose()end)

-- ===================== УНИКАЛЬНЫЕ ФИШКИ ТЕМ =====================
local function buildDecor(th)
    if th.extra=="lights" then
        -- гирлянда из мигающих огоньков вдоль верха окна
        local n=9
        local cols={Color3.fromRGB(255,90,90),Color3.fromRGB(100,225,130),Color3.fromRGB(255,215,95),Color3.fromRGB(130,180,255)}
        for i=1,n do
            local x=10+(i-1)*((W-36)/(n-1))
            local col=cols[((i-1)%#cols)+1]
            local bulb=N("Frame",{Size=UDim2.fromOffset(7,7),Position=UDim2.fromOffset(x,5),BackgroundColor3=col,BorderSizePixel=0,Active=false},fx)
            C(bulb,4)
            local glowS=N("UIStroke",{Color=col,Thickness=3,Transparency=.5,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},bulb)
            task.spawn(function()
                task.wait((i-1)*.15)
                while bulb.Parent do
                    tw(bulb,TweenInfo.new(.6,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{BackgroundTransparency=.65})
                    tw(glowS,TweenInfo.new(.6,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{Transparency=.85})
                    task.wait(.6) if not bulb.Parent then break end
                    tw(bulb,TweenInfo.new(.6,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{BackgroundTransparency=0})
                    tw(glowS,TweenInfo.new(.6,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{Transparency=.4})
                    task.wait(.6)
                end
            end)
        end
    elseif th.extra=="fog" then
        -- стелющийся туман снизу
        for i=1,2 do
            local y0=H-74+i*4
            local fog=N("Frame",{Size=UDim2.new(1,0,0,70),Position=UDim2.fromOffset(0,y0),BackgroundColor3=Color3.fromRGB(60,25,80),BackgroundTransparency=.82,BorderSizePixel=0,Active=false},fx)
            N("UIGradient",{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(1,.55)}),Rotation=90},fog)
            task.spawn(function()
                local dir=1
                while fog.Parent do
                    tw(fog,TweenInfo.new(3,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{Position=UDim2.fromOffset(0,y0+dir*6)})
                    task.wait(3) if not fog.Parent then break end
                    dir=-dir
                end
            end)
        end
        -- паутинка в верхнем левом углу
        local web=N("Frame",{Size=UDim2.fromOffset(46,46),Position=UDim2.fromOffset(-6,-6),BackgroundTransparency=1,Active=false},fx)
        for a=0,5 do
            N("Frame",{Size=UDim2.fromOffset(46,1),Position=UDim2.fromOffset(0,0),AnchorPoint=Vector2.new(0,.5),BackgroundColor3=Color3.fromRGB(225,210,235),BackgroundTransparency=.55,BorderSizePixel=0,Rotation=a*15,Active=false},web)
        end
        for r=14,40,13 do
            local arc=N("Frame",{Size=UDim2.fromOffset(r,r),Position=UDim2.fromOffset(0,0),BackgroundTransparency=1,BorderSizePixel=0,Active=false},web)
            N("UIStroke",{Color=Color3.fromRGB(225,210,235),Thickness=1,Transparency=.6},arc)
            C(arc,r)
        end
    end
end

-- ===================== ПРИМЕНЕНИЕ ТЕМЫ =====================
local function clearFx()for _,c in ipairs(fx:GetChildren())do pcall(function()c:Destroy()end)end end

local function applyTheme(th)
    curT=th
    TX,MU,AC,OK,ER,CD=th.tx,th.mu,th.ac,th.ok,th.er,th.card
    CD2=CD
    -- панели / кнопки
    for i=#R,1,-1 do
        local e=R[i]
        if not e.o:IsDescendantOf(sg) then table.remove(R,i)
        else
            if e.k~="tab" then
                local c,t=kv(e.k)
                tw(e.o,TI_FAST,{BackgroundColor3=c,BackgroundTransparency=t})
            end
            if e.s then e.s.Enabled=th.strokeOn e.s.Color=th.stroke end
            if e.g then
                e.g.Enabled=th.gradOn
                e.g.Color=ColorSequence.new(th.gc0,th.gc1)
                e.g.Transparency=NumberSequence.new(0,th.gT)
            end
            if e.sh then e.sh.Visible=th.shine end
        end
    end
    for _,f in ipairs(SHN)do f.Visible=th.sheen end
    -- акценты
    for i=#BARS,1,-1 do
        local o=BARS[i]
        if not o:IsDescendantOf(sg) then table.remove(BARS,i) else tw(o,TI_FAST,{BackgroundColor3=AC}) end
    end
    -- тексты
    for i=#TL,1,-1 do
        local e=TL[i]
        if not e.o:IsDescendantOf(sg) then table.remove(TL,i)
        else
            local c=e.r=="mu" and MU or e.r=="logo" and th.logo or e.r=="acc" and AC or TX
            pcall(function()e.o.TextColor3=c end)
            if e.o:IsA("TextBox") then pcall(function()e.o.PlaceholderColor3=MU end) end
        end
    end
    st.TextColor3=lastOk==nil and MU or (lastOk and OK or ER)
    -- подзаголовок темы
    flavorLbl.Text=(lang=="en" and th.flavorEn or th.flavor) or ""
    -- блюр + частицы + уникальные фишки темы
    if shown then setBlur(th.blur) end
    fxMode=th.fx
    clearFx()
    buildDecor(th)
    tab(curTab)
    refreshSel()
end

local function saveTheme(i)
    if typeof(writefile)~="function" then return end
    pcall(function() writefile(THEME_FILE, tostring(i)) end)
end
local function loadTheme()
    if typeof(isfile)~="function" or typeof(readfile)~="function" then return nil end
    local okE,exists=pcall(isfile,THEME_FILE)
    if not okE or not exists then return nil end
    local okR,raw=pcall(readfile,THEME_FILE)
    if not okR or type(raw)~="string" or raw=="" then return nil end
    local i=tonumber(raw)
    if i and themes[math.floor(i)] then return math.floor(i) end
    return nil
end

setTheme=function(i)
    if not themes[i] then return end
    curTheme=i
    applyTheme(themes[i])
    saveTheme(i)
    S("style: "..themes[i].name,true)
end

-- частицы: снег (Christmas) / искры (Halloween)
local rng=Random.new()
local function spawnP()
    local mode=fxMode if not mode then return end
    local down=mode=="snow"
    local cols=down and {WHITE,WHITE,WHITE,Color3.fromRGB(255,225,140)}
        or {Color3.fromRGB(255,150,50),Color3.fromRGB(255,150,50),Color3.fromRGB(190,130,255),Color3.fromRGB(140,235,90)}
    local sz=rng:NextInteger(3,6)
    local x=rng:NextInteger(0,W)
    local y0=down and -8 or H+8
    local y1=down and H+8 or -8
    local d=N("Frame",{Size=UDim2.fromOffset(sz,sz),Position=UDim2.fromOffset(x,y0),BackgroundColor3=cols[rng:NextInteger(1,#cols)],BackgroundTransparency=rng:NextNumber(.25,.6),BorderSizePixel=0,Active=false},fx)
    C(d,sz)
    local tn=TS:Create(d,TweenInfo.new(rng:NextNumber(5,9),Enum.EasingStyle.Linear),{Position=UDim2.fromOffset(x+rng:NextInteger(-30,30),y1)})
    tn.Completed:Connect(function()pcall(function()d:Destroy()end)end)
    tn:Play()
end
task.spawn(function()
    while sg.Parent do
        task.wait(.35)
        if fxMode and shown and win.Visible and #fx:GetChildren()<20 then pcall(spawnP) end
    end
end)

local function open()
    tok+=1 shown=true
    win.Visible=true pill.Visible=false
    scl.Scale=.92
    tw(scl,TI_OPEN,{Scale=1})
    setBlur(curT.blur)
end
local function hide()
    tok+=1 shown=false
    local my=tok
    tw(scl,TI_CLOSE,{Scale=.9})
    setBlur(0)
    task.delay(.2,function()
        if tok==my then win.Visible=false pill.Visible=true end
    end)
end

do
    local d,ds,sp,mv,t0
    pill.InputBegan:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then d,ds,sp,mv,t0=true,i.Position,pill.Position,false,tick()end end)
    UIS.InputChanged:Connect(function(i)if d and(i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch)then local v=i.Position-ds if v.Magnitude>6 then mv=true end pill.Position=UDim2.new(sp.X.Scale,sp.X.Offset+v.X,sp.Y.Scale,sp.Y.Offset+v.Y)end end)
    UIS.InputEnded:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then if d and not mv and tick()-t0<.5 then open()end d=false end end)
end
hideB.MouseButton1Click:Connect(hide)
closeB.MouseButton1Click:Connect(function()
    confirmDlg(T("closeTitle"), "", function()
        pcall(function()blur:Destroy()end)
        sg:Destroy()
    end)
end)
UIS.InputBegan:Connect(function(i,g)if g then return end if i.KeyCode==Enum.KeyCode.RightShift then if dlgOpen then return end if shown then hide()else open()end end end)

-- восстановление флагов, добавленных этим скриптом в прошлой сессии (другой плейс/перезапуск)
loadState=function()
    if typeof(isfile)~="function" or typeof(readfile)~="function" then return end
    local okE,exists=pcall(isfile,SAVE_FILE)
    if not okE or not exists then return end
    local okR,raw=pcall(readfile,SAVE_FILE)
    if not okR or type(raw)~="string" or raw=="" then return end
    local okD,data=pcall(function() return HS:JSONDecode(raw) end)
    if not okD or type(data)~="table" then return end
    restoring=true
    local n=0
    for nm,info in pairs(data) do
        if type(info)=="table" and info.value~=nil then
            -- apply() сам пробует и исходное имя, и "очищенное" (без DFInt/FFlag/FString/FLog),
            -- так что нестандартные/неизвестные флаги тоже находятся и попадают в список
            local okA = apply(nm, tostring(info.value))
            if okA then
                n+=1
                if info.disabled and AF[nm] then
                    local e2=AF[nm]
                    hardReset(nm, e2.orig, e2.actualName)
                    e2.disabled=true
                    setRowDisabledStyle(e2,true)
                end
            end
        end
    end
    restoring=false
    if n>0 then saveState() S("восстановлено "..n.." ФФ из прошлой сессии", true) end
end

local savedTheme = loadTheme()
if savedTheme then curTheme = savedTheme end
applyTheme(themes[curTheme])
open()
S(setf and "ready  "..(getf and "verify" or "no getf") or "setfflag NOT FOUND", setf~=nil)
loadState()
print("[FFLAG] v9 loaded")
