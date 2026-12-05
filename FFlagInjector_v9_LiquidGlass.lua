-- FFlag Injector v9 (reset fix: proper types + actualName) | Liquid Glass visual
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

-- ===================== LIQUID GLASS HELPERS =====================
local WHITE=Color3.new(1,1,1)
local TI_FAST=TweenInfo.new(.18,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
local TI_OPEN=TweenInfo.new(.30,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
local TI_CLOSE=TweenInfo.new(.20,Enum.EasingStyle.Quad,Enum.EasingDirection.In)
local function tw(o,info,props)pcall(function()TS:Create(o,info,props):Play()end)end

-- стеклянная обводка: яркая по краям-углам, почти прозрачная в середине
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

-- тонкий верхний блик
local function shine(o,r)
    local f=N("Frame",{Size=UDim2.new(1,-(r or 8)*2,0,1),Position=UDim2.fromOffset(r or 8,1),BackgroundColor3=WHITE,BackgroundTransparency=0,BorderSizePixel=0,Active=false},o)
    N("UIGradient",{Transparency=NumberSequence.new({
        NumberSequenceKeypoint.new(0,1),
        NumberSequenceKeypoint.new(.5,.35),
        NumberSequenceKeypoint.new(1,1)})},f)
    return f
end

-- стеклянная панель (Frame)
local function GF(o,tint,tr,r,withShine)
    o.BackgroundColor3=tint o.BackgroundTransparency=tr
    C(o,r)
    N("UIGradient",{Color=ColorSequence.new(WHITE,Color3.fromRGB(185,200,250)),Transparency=NumberSequence.new(0,.22),Rotation=115},o)
    ST(o,1.2,.28)
    if withShine then shine(o,r) end
end

-- стеклянная кнопка / поле ввода (без градиента на самом объекте, чтобы не трогать текст)
local function GB(b,tint,tr,r)
    b.BackgroundColor3=tint b.BackgroundTransparency=tr
    C(b,r)
    local s=ST(b,1,.3)
    s.Transparency=.2
    shine(b,r)
    b.MouseEnter:Connect(function()tw(s,TI_FAST,{Transparency=0})end)
    b.MouseLeave:Connect(function()tw(s,TI_FAST,{Transparency=.2})end)
    return b
end

-- общий диагональный «жидкий» отблеск на большом окне
local function sheen(o,r)
    local f=N("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=WHITE,BackgroundTransparency=0,BorderSizePixel=0,Active=false},o)
    C(f,r)
    N("UIGradient",{Transparency=NumberSequence.new({
        NumberSequenceKeypoint.new(0,.74),
        NumberSequenceKeypoint.new(.3,.93),
        NumberSequenceKeypoint.new(.62,.98),
        NumberSequenceKeypoint.new(1,.9)}),Rotation=125},f)
    return f
end

local vp=(workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(400,700)
local W=math.clamp(math.floor(vp.X*0.85),280,380)
local H=math.clamp(math.floor(vp.Y*0.65),360,500)

-- палитра (имена сохранены)
local BG=Color3.fromRGB(70,92,150)
local SB=Color3.fromRGB(90,112,175)
local CD=Color3.fromRGB(255,255,255) local CD2=Color3.fromRGB(255,255,255)
local TX=Color3.fromRGB(245,248,255) local MU=Color3.fromRGB(190,205,240)
local AC=Color3.fromRGB(110,165,255) local OK=Color3.fromRGB(90,220,150) local ER=Color3.fromRGB(255,105,115)

local win=N("Frame",{Size=UDim2.fromOffset(W,H),Position=UDim2.fromScale(.5,.5),AnchorPoint=Vector2.new(.5,.5),BorderSizePixel=0,Active=true},sg)
sheen(win,18)
GF(win,BG,.42,18,true)
local scl=N("UIScale",{Scale=1},win)

local SW=50
local side=N("Frame",{Size=UDim2.fromOffset(SW,H-16),Position=UDim2.fromOffset(8,8),BorderSizePixel=0},win)
GF(side,SB,.6,14,true)
N("TextLabel",{Size=UDim2.new(1,0,0,42),BackgroundTransparency=1,Text="FF",TextColor3=Color3.fromRGB(175,205,255),Font=Enum.Font.GothamBlack,TextSize=16},side)

local tB={}
for i,k in ipairs({"L","J","P"})do
    local b=N("TextButton",{Size=UDim2.fromOffset(36,36),Position=UDim2.new(.5,-18,0,48+(i-1)*42),Text=k,TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=13,AutoButtonColor=false},side)
    GB(b,i==1 and AC or CD,i==1 and .2 or .86,11) tB[i]=b
end
local rB=N("TextButton",{Size=UDim2.fromOffset(36,36),Position=UDim2.new(.5,-18,1,-84),Text="R",TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=13,AutoButtonColor=false},side)GB(rB,OK,.3,11)
local uB=N("TextButton",{Size=UDim2.fromOffset(36,36),Position=UDim2.new(.5,-18,1,-44),Text="U",TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=13,AutoButtonColor=false},side)GB(uB,AC,.3,11)

local mainX=SW+16 local mainW=W-mainX-8 local mainH=H-16
local main=N("Frame",{Size=UDim2.fromOffset(mainW,mainH),Position=UDim2.fromOffset(mainX,8),BackgroundTransparency=1},win)

local hdr=N("Frame",{Size=UDim2.new(1,0,0,40),BackgroundTransparency=1},main)
N("TextLabel",{Size=UDim2.new(1,-64,1,0),Position=UDim2.fromOffset(6,0),BackgroundTransparency=1,Text="FFlag Injector",TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left},hdr)
local function hb(t,x,bg,tr)local b=N("TextButton",{Size=UDim2.fromOffset(26,26),Position=UDim2.new(1,x,.5,-13),Text=t,TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=12,AutoButtonColor=false},hdr)GB(b,bg,tr,8)return b end
local closeB=hb("X",-60,ER,.3) local hideB=hb("_",-32,CD2,.84)

do
    local d,ds,sp
    hdr.InputBegan:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then d,ds,sp=true,i.Position,win.Position end end)
    UIS.InputChanged:Connect(function(i)if d and(i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch)then local v=i.Position-ds win.Position=UDim2.new(sp.X.Scale,sp.X.Offset+v.X,sp.Y.Scale,sp.Y.Offset+v.Y)end end)
    UIS.InputEnded:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then d=false end end)
end

local cont=N("Frame",{Size=UDim2.new(1,0,1,-64),Position=UDim2.fromOffset(0,40),BackgroundTransparency=1,ClipsDescendants=true},main)
local pn={}
for i=1,3 do pn[i]=N("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=i==1},cont)end
local function tab(i)
    for j,p in ipairs(pn)do p.Visible=j==i end
    for j,b in ipairs(tB)do
        tw(b,TI_FAST,{BackgroundColor3=j==i and AC or CD,BackgroundTransparency=j==i and .2 or .86})
    end
end
for i,b in ipairs(tB)do b.MouseButton1Click:Connect(function()tab(i)end)end

local st=N("TextLabel",{Size=UDim2.new(1,0,0,20),Position=UDim2.new(0,0,1,-22),BackgroundTransparency=1,Text="ready",TextColor3=MU,Font=Enum.Font.Gotham,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd},main)
local function S(t,ok)st.Text=t st.TextColor3=ok and OK or ER end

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
GF(addBar,CD,.86,11,false)
N("UIPadding",{PaddingLeft=UDim.new(0,6),PaddingRight=UDim.new(0,6),PaddingTop=UDim.new(0,4),PaddingBottom=UDim.new(0,4)},addBar)
N("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,4),VerticalAlignment=Enum.VerticalAlignment.Center,SortOrder=Enum.SortOrder.LayoutOrder},addBar)
local nB=N("TextBox",{Size=UDim2.new(1,-88,1,0),BackgroundTransparency=1,Text="",TextColor3=TX,PlaceholderText="",PlaceholderColor3=MU,Font=Enum.Font.Code,TextSize=10,ClearTextOnFocus=false,LayoutOrder=1},addBar)
local vB=N("TextBox",{Size=UDim2.fromOffset(58,24),Text="",TextColor3=TX,PlaceholderText="",PlaceholderColor3=MU,Font=Enum.Font.Code,TextSize=10,ClearTextOnFocus=false,LayoutOrder=2},addBar)GB(vB,CD2,.82,7)
local pB=N("TextButton",{Size=UDim2.fromOffset(24,24),Text="+",TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=15,AutoButtonColor=false,LayoutOrder=3},addBar)GB(pB,AC,.25,8)
local scr=N("ScrollingFrame",{Size=UDim2.new(1,0,1,-40),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=WHITE,ScrollBarImageTransparency=.55,CanvasSize=UDim2.new(),ScrollingDirection=Enum.ScrollingDirection.Y,LayoutOrder=2},LP)
N("UIListLayout",{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder},scr)

local AF={} local ord=0
local function upd()local h=4 for _,c in ipairs(scr:GetChildren())do if c:IsA("Frame")then h=h+c.Size.Y.Offset+4 end end scr.CanvasSize=UDim2.new(0,0,0,h)end

local function mkRow(nm)
    ord+=1 local e=AF[nm]
    local r=N("Frame",{Size=UDim2.new(1,0,0,44),LayoutOrder=ord},scr)
    GF(r,CD,.86,11,true)
    local bar=N("Frame",{Size=UDim2.fromOffset(3,26),Position=UDim2.fromOffset(4,9),BackgroundColor3=AC,BorderSizePixel=0},r) C(bar,2)
    N("TextLabel",{Size=UDim2.new(1,-70,0,14),Position=UDim2.fromOffset(14,5),BackgroundTransparency=1,Text=nm,TextColor3=TX,Font=Enum.Font.Code,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd},r)
    e.vl=N("TextLabel",{Size=UDim2.new(1,-70,0,12),Position=UDim2.fromOffset(14,22),BackgroundTransparency=1,Text="= "..e.value,TextColor3=MU,Font=Enum.Font.Code,TextSize=9,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd},r)
    local eb=N("TextButton",{Size=UDim2.fromOffset(24,24),Position=UDim2.new(1,-56,.5,-12),Text="E",TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=11,AutoButtonColor=false},r)GB(eb,CD2,.82,8)
    local xb=N("TextButton",{Size=UDim2.fromOffset(24,24),Position=UDim2.new(1,-28,.5,-12),Text="X",TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=11,AutoButtonColor=false},r)GB(xb,ER,.3,8)
    e.row=r
    xb.MouseButton1Click:Connect(function()
        local ok, how = hardReset(nm, e.orig, e.actualName)
        r:Destroy() AF[nm]=nil upd()
        S("removed "..nm.." ("..(how or "?")..")", ok)
    end)
    eb.MouseButton1Click:Connect(function()nB.Text=nm vB.Text=e.value end)
    upd()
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
        return true, info
    end
    local orig = nil
    if getf then
        local okg, g = pcall(getf, n)
        if okg then orig = g end
    end
    local ok,info,an = inject(n,v)
    if not ok then return false,info end
    AF[n] = {value=v, orig=orig, actualName=an}
    mkRow(n)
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
local jb=N("TextBox",{Size=UDim2.new(1,0,1,-40),Text="",TextColor3=Color3.fromRGB(225,233,255),PlaceholderText="",PlaceholderColor3=MU,Font=Enum.Font.Code,TextSize=10,TextWrapped=true,MultiLine=true,TextYAlignment=Enum.TextYAlignment.Top,TextXAlignment=Enum.TextXAlignment.Left,ClearTextOnFocus=false,LayoutOrder=1},JP)
GB(jb,CD,.86,11)
N("UIPadding",{PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8),PaddingTop=UDim.new(0,6),PaddingBottom=UDim.new(0,6)},jb)
local jB=N("TextButton",{Size=UDim2.new(1,0,0,32),Text="Apply JSON",TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=11,AutoButtonColor=false,LayoutOrder=2},JP)GB(jB,OK,.3,11)
jB.MouseButton1Click:Connect(function()
    if jb.Text==""then S("JSON empty",false)return end
    local okp,p=pcall(function()return HS:JSONDecode(jb.Text)end)
    if not okp or type(p)~="table"then S("bad JSON",false)return end
    local a,f=0,0
    for n,v in pairs(p)do if apply(n,v)then a+=1 else f+=1 end end
    S(string.format("ok %d err %d",a,f),a>0)
    if a>0 then tab(1)end
end)

-- PRESETS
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
for i,p in ipairs(prs)do
    local b=N("TextButton",{Size=UDim2.new(1,0,0,34),Text="",AutoButtonColor=false,LayoutOrder=i},PS)
    GB(b,CD,.86,11)
    N("TextLabel",{Size=UDim2.new(1,-14,0,14),Position=UDim2.fromOffset(10,3),BackgroundTransparency=1,Text=p[1],TextColor3=TX,Font=Enum.Font.GothamBold,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left},b)
    N("TextLabel",{Size=UDim2.new(1,-14,0,12),Position=UDim2.fromOffset(10,18),BackgroundTransparency=1,Text=p[2],TextColor3=MU,Font=Enum.Font.Code,TextSize=8,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd},b)
    b.MouseButton1Click:Connect(function()
        local ok = apply(p[2],p[3])
        if ok then N("UIStroke",{Color=OK,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},b) S(p[1].." OK",true)
        else S(p[1].." FAILED",false) end
        tab(1)
    end)
end
PS.CanvasSize=UDim2.new(0,0,0,#prs*38)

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
    S("restored "..n, n>0)
end)

-- PILL
local pill=N("Frame",{Size=UDim2.fromOffset(44,44),Position=UDim2.new(1,-60,.5,-22),Visible=false,Active=true,ClipsDescendants=true},sg)
GF(pill,AC,.45,22,false)
N("TextLabel",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text="FF",TextColor3=TX,Font=Enum.Font.GothamBlack,TextSize=14},pill)

local shown=true
local tok=0
local function setBlur(v)pcall(function()tw(blur,TI_OPEN,{Size=v})end)end
local function open()
    tok+=1 shown=true
    win.Visible=true pill.Visible=false
    scl.Scale=.92
    tw(scl,TI_OPEN,{Scale=1})
    setBlur(14)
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
closeB.MouseButton1Click:Connect(function()pcall(function()blur:Destroy()end)sg:Destroy()end)
UIS.InputBegan:Connect(function(i,g)if g then return end if i.KeyCode==Enum.KeyCode.RightShift then if shown then hide()else open()end end end)

open()
S(setf and "ready  "..(getf and "verify" or "no getf") or "setfflag NOT FOUND", setf~=nil)
print("[FFLAG] v9 loaded")
