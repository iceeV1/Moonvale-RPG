-- All actions are proposals. The server owns progression and validates each one.
return function(ui)
    local players=game:GetService("Players")
    local p=players.LocalPlayer
    local A,D=ui.rules,ui.data
    local val,txt,btn,strip=ui.val,ui.txt,ui.btn,ui.strip
    local root,fire=ui.root,ui.fire
    local gold,mint,pale="FFD48B","6FE3CA","C3D5E9"
    local active,neutral,danger="24736F","344C68","864754"
    local page,give,take,confirmLeave=1,1,2,false
    local function button(row,text,callback,col)
        return btn(row,text,398,6,173,40,col or active,callback,15)
    end
    local function row(i,label,sub,color)
        local item=strip(50+(i-1)*59,52)
        txt(item,label,12,1,380,26,16,color or gold)
        txt(item,sub,12,26,380,22,14,pale).Name="Detail"
        return item
    end
    local function list(y)
        local s=Instance.new("ScrollingFrame")
        s.Size=UDim2.fromOffset(580,345-y)
        s.Position=UDim2.fromOffset(0,y)
        s.BackgroundTransparency=1
        s.BorderSizePixel=0
        s.ScrollBarThickness=5
        s.Parent=root
        return s
    end
    local function hero()
        for i,t in A.classes do
            local chosen=val("Class")==i
            button(row(i,t[1],t[2],chosen and mint or gold),chosen and "อาชีพปัจจุบัน" or "เลือกอาชีพ",function()
                if not chosen then fire("Class",i) end
            end,chosen and neutral or active)
        end
        button(row(4,"ภูตจันทร์ • สัตว์เลี้ยง","เพิ่มพลังฮีลของดาราอีก 6 HP"),val("Pet")==1 and "เก็บภูต" or "เรียกภูต",function() fire("Pet") end)
        local n=D.found(val("Relics"))
        button(row(5,"กระเบนฟ้า • พาหนะ",n<2 and "ปลดล็อกเมื่อพบศิลาทอง 2 แห่ง" or "ความเร็ว "..A.speed(false,n,true).." สตัด/วิ • กดวิ่งเพื่อลง"),
            val("Riding")==true and "ลงจากพาหนะ" or "ขึ้นพาหนะ",function() fire("Ride") end,n<2 and neutral or active)
    end
    local updateClock
    local function events()
        local world=workspace:FindFirstChild("Moonvale")
        local function remaining(key)
            return math.max(0,math.ceil(((world and world:GetAttribute(key)) or 0)-workspace:GetServerTimeNow()))
        end
        local wave=world and world:GetAttribute("Wave") or 0
        local claimed=val("Claimed")==1
        button(row(1,"ล่าประจำวัน   "..val("Daily").."/5  •  รีเซ็ต 07:00 น. ไทย","รางวัล 60 ทอง และยา 2 ขวด"),
            claimed and "รับแล้ว" or "รับรางวัล",function() if not claimed then fire("Daily") end end,claimed and neutral or active)
        local vault=row(2,"ดันเจี้ยน • วิหารดารา","")
        local boss=row(3,"บอสโลก • ราชันคลื่น","")
        button(vault,val("InVault")==true and "ออกจากวิหาร" or "เข้าวิหาร",function() fire("Vault") ui.close() end)
        button(boss,"นำทางไปหาบอส",ui.track)
        updateClock=function()
            local waitTime=remaining("GiantAt")
            vault.Detail.Text=wave==0 and "ร่วมมือทั้งเซิร์ฟเวอร์ • 3 ระลอกใน 5 นาที" or
                (wave==4 and "พิชิตแล้ว" or "ระลอก "..wave.."/3").." • เหลือ "..remaining("Ends").." วินาที"
            boss.Detail.Text=waitTime==0 and "ชายฝั่งตะวันออกของอ่าวแสงดาว" or "เกิดอีกครั้งใน "..waitTime.." วินาที"
        end
        updateClock()
        local tier=A.rarity[A.tier(val("Blade"))]
        local armor=A.rarity[A.tier(val("Armor"))]
        button(row(4,"ดาบ "..tier[1].."  /  เกราะ "..armor[1],"ระดับความหายากเพิ่มที่ +2, +4, +6, +8",tier[2]),"ตีอุปกรณ์",function() ui.open("Shop") end)
        row(5,"สถิติการผจญภัย","ผ่านวิหาร "..val("Clears").." ครั้ง   •   ชนะบอสโลก "..val("Giants").." ครั้ง",mint)
    end
    local function guild()
        local totals={0,0,0}
        local roster=players:GetPlayers()
        for _,q in roster do
            local g=q:GetAttribute("Guild")
            if totals[g] then totals[g]+=q:GetAttribute("Glory") or 0 end
        end
        local mine=val("Guild")
        for i,title in A.guilds do
            local item=row(i,"กิลด์"..title,"เกียรติยศสมาชิกออนไลน์   "..totals[i],mine==i and mint or gold)
            if mine==i then
                button(item,confirmLeave and "ยืนยัน • ล้างแต้ม" or "ออกจากกิลด์",function()
                    if confirmLeave then fire("LeaveGuild") end
                    confirmLeave=not confirmLeave
                    ui.render()
                end,danger)
            elseif mine==0 then
                button(item,"เข้าร่วม",function() fire("Guild",i) end)
            end
        end
        txt(root,"อันดับในเซิร์ฟเวอร์   •   ล่า +1   บอส +10   ออกจากกิลด์จะเสียแต้ม",6,222,570,27,15,mint)
        local scroll=list(251)
        local function points(q) return q:GetAttribute("Glory") or 0 end
        table.sort(roster,function(a,b)
            if points(a)==points(b) then return a.UserId<b.UserId end
            return points(a)>points(b)
        end)
        for i,q in roster do
            local y=(i-1)*32
            txt(scroll,i..".  @"..q.Name,8,y,270,30,15)
            txt(scroll,A.guilds[q:GetAttribute("Guild")] or "อิสระ",280,y,134,30,15,pale)
            txt(scroll,points(q).." แต้ม",423,y,142,30,15,gold)
        end
        scroll.CanvasSize=UDim2.fromOffset(0,#roster*32)
    end
    local function trade()
        local names={}
        for i,title in A.seals do table.insert(names,title.." ×"..val("Seal"..i)) end
        button(row(1,table.concat(names,"    "),"ตราจากการล่าใช้ได้จนออกเกม • ชุดละ 35 ทอง +2 แร่"),"ส่งครบ 3 สี",function() fire("Redeem") end)
        local id=val("Offer")
        if id~=0 then
            local q=players:GetPlayerByUserId(val("OfferBy"))
            local a,b=A.seals[val("Give")],A.seals[val("Take")]
            if not q or not a or not b then return end
            row(2,"แลกกับ @"..q.Name,"ให้ "..a.." ×1    รับ "..b.." ×1    •    หมดเวลาใน 30 วิ",mint)
            if id>0 then
                btn(root,"ยืนยันการแลก",0,188,280,48,active,function() fire("Confirm",id) end)
            else txt(root,"รออีกฝ่ายตอบรับ",12,188,260,48,16,gold) end
            btn(root,"ยกเลิก",294,188,280,48,danger,function() fire("Cancel",math.abs(id)) end)
            return
        end
        local function cycle(i,other)
            repeat i=i%3+1 until i~=other
            return i
        end
        btn(root,"ให้  "..A.seals[give].."  ×1   ›",0,111,283,44,neutral,function()
            give=cycle(give,take) ui.render()
        end)
        btn(root,"รับ  "..A.seals[take].."  ×1   ›",291,111,283,44,neutral,function()
            take=cycle(take,give) ui.render()
        end)
        txt(root,"แตะเพื่อเปลี่ยนสีตรา • แลกกับเพื่อนในระยะ 25 สตัด",6,160,570,28,15,mint)
        local scroll=list(193)
        local y=0
        for _,q in players:GetPlayers() do
            if q==p then continue end
            txt(scroll,"@"..q.Name,8,y,248,44,16)
            txt(scroll,A.seals[take].." ×"..(q:GetAttribute("Seal"..take) or 0),266,y,137,44,15,gold)
            btn(scroll,"ส่งข้อเสนอ",407,y+2,157,40,active,function() fire("Offer",{q.UserId,give,take}) end)
            y+=49
        end
        if y==0 then txt(scroll,"รอผู้เล่นคนอื่นเข้าร่วมเซิร์ฟเวอร์",10,8,540,40,17,pale) end
        scroll.CanvasSize=UDim2.fromOffset(0,y)
    end
    return function()
        for i,title in {"อาชีพ","กิจกรรม","กิลด์","แลกตรา"} do
            btn(root,title,(i-1)*146,0,141,41,page==i and active or neutral,function()
                page=i confirmLeave=false ui.render()
            end)
        end
        updateClock=nil
        local pages={hero,events,guild,trade}
        pages[page]()
    end,function()
        if updateClock then updateClock() end
    end
end
