-- Deterministic rules shared by the server, HUD and offline checks.
local A = {}
A.classes = {
    {"ผู้พิทักษ์", "พลังชีวิต +30"},
    {"นักดาบ", "โจมตี +5"},
    {"นักบวช", "ฮีลทีมเพิ่ม 14 HP"},
}
A.guilds = {"จันทรา", "รุ่งอรุณ", "พฤกษา"}
A.seals = {"หยก", "หิมะ", "อำพัน"}
A.rarity = {
    {"สามัญ","C3D0DD"}, {"พิเศษ","6FE3AC"}, {"หายาก","83D9FF"},
    {"มหากาพย์","D59AFF"}, {"ตำนาน","FFC675"},
}
A.defaults = {
    Level=1, XP=0, Gold=15, Blade=1, Armor=0, Potion=3, Herb=0, Ore=0,
    Stage=1, Count=0, Visited=1, Wins=0, Hunt2=0, Hunt3=0, Hunt4=0, Relics=0,
    Class=0, Guild=0, Glory=0, Day=0, Daily=0, Claimed=0, Clears=0, Giants=0, Pet=0,
}
local limits = {
    Blade=10, Armor=10, Stage=7, Visited=1023, Relics=31, Class=#A.classes,
    Guild=#A.guilds, Daily=5, Claimed=1, Pet=1,
}

function A.profile(data: any, need)
    local values = table.clone(A.defaults)
    if data == nil then return values end
    if type(data) ~= "table" then return nil end
    for key in A.defaults do
        local n: any = data[key]
        if n == nil then continue end
        if type(n) ~= "number" or n ~= n or math.abs(n) == math.huge then return nil end
        values[key] = math.clamp(math.floor(n), 0, limits[key] or 2^52)
    end
    for _,key in {"Stage","Level","Blade"} do values[key] = math.max(1, values[key]) end
    values.Visited = bit32.bor(values.Visited,1)
    for k = 2,4 do
        local key = "Hunt"..k
        if data[key] == nil then
            values[key] = values.Stage > k and need[k] or values.Stage == k and values.Count or 0
        end
        values[key] = math.min(need[k],values[key])
    end
    return values
end

function A.tier(level)
    return math.clamp(1 + math.floor(level / 2), 1, 5)
end
function A.damage(level, blade, class)
    return 16 + 2*level + 5*(blade-1) + (class==2 and 5 or 0)
end
function A.hp(level, armor, class)
    return 100 + 5*(level-1) + 20*armor + (class==1 and 30 or 0)
end
function A.heal(class, pet)
    return 14 + (class==3 and 14 or 0) + (pet==1 and 6 or 0)
end
function A.speed(sprint, count, riding)
    if riding then return 58 + count*2 end
    return sprint and 44 + count*2 or 23
end

local function increment(p,key,amount)
    p:SetAttribute(key,p:GetAttribute(key)+amount)
end

function A.mission(p)
    local stage = p:GetAttribute("Stage")
    if stage == 1 or stage == 7 then
        for k=2,4 do p:SetAttribute("Hunt"..k,0) end
        p:SetAttribute("Count",0)
        p:SetAttribute("Stage",2)
        return "start"
    elseif stage == 6 then
        p:SetAttribute("Stage",7)
        increment(p,"Gold",150)
        increment(p,"Wins",1)
        return "finish"
    end
    return nil
end

function A.hunt(p,k,need)
    local stage = p:GetAttribute("Stage")
    if k == 5 then
        if stage == 5 then p:SetAttribute("Stage",6) return 6 end
        return
    end
    local key = "Hunt"..k
    if stage >= 5 or p:GetAttribute(key) >= need[k] then return end
    increment(p,key,1)
    local nextStage = 5
    for j=2,4 do
        if p:GetAttribute("Hunt"..j) < need[j] then nextStage=j break end
    end
    p:SetAttribute("Stage",nextStage)
    return nextStage
end

function A.relic(p,index,found)
    if index < 1 or index > 5 then return 0 end
    local flag = 2^(index-1)
    local mask = p:GetAttribute("Relics")
    if bit32.band(mask,flag) ~= 0 then return 0 end
    local updated = bit32.bor(mask,flag)
    p:SetAttribute("Relics",updated)
    local gold = found(updated)==5 and 120 or 30
    increment(p,"Gold",gold)
    increment(p,"Potion",1)
    return gold
end

function A.daily(p,day,action)
    if day > p:GetAttribute("Day") then
        p:SetAttribute("Day",day)
        p:SetAttribute("Daily",0)
        p:SetAttribute("Claimed",0)
    end
    if action == "kill" and p:GetAttribute("Daily") < 5 then
        increment(p,"Daily",1)
    elseif action=="claim" and p:GetAttribute("Daily")==5 and p:GetAttribute("Claimed")==0 then
        p:SetAttribute("Claimed",1)
        increment(p,"Gold",60)
        increment(p,"Potion",2)
        return true
    end
    return false
end
return A
