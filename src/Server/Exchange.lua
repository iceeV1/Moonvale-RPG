-- Only session drops are transferable. No cross-profile writes or paid items.
return function(near, clock, send)
    local offers,serial = {},0
    local function set(p,id,other,give,take)
        p:SetAttribute("OfferBy",other and other.UserId or 0)
        p:SetAttribute("Give",give or 0)
        p:SetAttribute("Take",take or 0)
        p:SetAttribute("Offer",id)
    end
    local function cancel(p,reason)
        local t=offers[p]
        if not t then return end
        for _,q in {t.from,t.to} do
            offers[q]=nil
            set(q,0)
            if reason then send(q,reason) end
        end
    end
    local function valid(index)
        return type(index)=="number" and index>=1 and index<=3 and index%1==0
    end
    local function offer(p,q,give,take)
        if not q or p==q or not valid(give) or not valid(take) or give==take then return end
        if offers[p] or offers[q] then send(p,"มีข้อเสนอค้างอยู่") return end
        if not near(p,q) then send(p,"ต้องอยู่ใกล้กันภายใน 25 สตัด") return end
        if p:GetAttribute("Seal"..give)<1 or q:GetAttribute("Seal"..take)<1 then
            send(p,"ตราที่ต้องการแลกไม่พอ") return
        end
        serial+=1
        local t={from=p,to=q,give=give,take=take,id=serial,expires=clock()+30}
        offers[p],offers[q]=t,t
        set(p,-serial,q,give,take)
        set(q,serial,p,take,give)
        send(q,"มีข้อเสนอแลกตรา • เปิดเมนูผจญภัย > แลกตรา")
    end
    local function answer(p,id,accept)
        local t=offers[p]
        if not t or id~=t.id then return end
        if not accept then cancel(p,"ยกเลิกการแลกแล้ว") return end
        if t.to~=p then return end
        local q=t.from
        if clock()>=t.expires or not near(p,q) then cancel(p,"ข้อเสนอหมดอายุหรืออยู่ไกลเกินไป") return end
        local a,b = "Seal"..t.give,"Seal"..t.take
        if q:GetAttribute(a)<1 or p:GetAttribute(b)<1 then cancel(p,"ตราไม่พอ") return end
        -- No yielding between validation, consumption and delivery.
        q:SetAttribute(a,q:GetAttribute(a)-1)
        p:SetAttribute(b,p:GetAttribute(b)-1)
        q:SetAttribute(b,q:GetAttribute(b)+1)
        p:SetAttribute(a,p:GetAttribute(a)+1)
        cancel(p,"แลกตราสำเร็จ")
    end
    local function redeem(p)
        if offers[p] then send(p,"จัดการข้อเสนอค้างก่อน") return end
        for i=1,3 do if p:GetAttribute("Seal"..i)<1 then send(p,"ต้องมีตราครบ 3 สี") return end end
        for i=1,3 do p:SetAttribute("Seal"..i,p:GetAttribute("Seal"..i)-1) end
        p:SetAttribute("Gold",p:GetAttribute("Gold")+35)
        p:SetAttribute("Ore",p:GetAttribute("Ore")+2)
        send(p,"ส่งชุดตรา • +35 ทอง  +2 แร่")
    end
    local function tick()
        for p,t in offers do
            if clock()>=t.expires then cancel(p,"ข้อเสนอหมดอายุ") end
        end
    end
    return {offer=offer,answer=answer,cancel=cancel,tick=tick,redeem=redeem}
end
