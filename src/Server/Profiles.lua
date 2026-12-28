-- Serialize writes per player. Never overwrite a newer session or a failed read.
return function(store, rules, need, send)
    local function load(p,st)
        if not store then return end
        local ok,data
        for attempt = 1,3 do
            if attempt>1 then task.wait(attempt) end
            ok,data = pcall(function() return store:GetAsync("player/"..p.UserId) end)
            if ok then break end
        end
        local values = ok and rules.profile(data,need)
        if not values then
            p:SetAttribute("Offline",true)
            return
        end
        for k,v in values do p:SetAttribute(k,v) end
        st.revision = data and data.revision
        st.stamp = data and data.stamp
        st.savable = true
    end

    local function save(p,st)
        if not store or not st or not st.savable or not st.ready then return end
        while st.saving do task.wait() end
        if not st.savable then return end
        st.saving = true
        local data = {stamp=os.time(), revision=game:GetService("HttpService"):GenerateGUID(false)}
        for k in rules.defaults do data[k] = p:GetAttribute(k) end
        for attempt=1,3 do
            local ok,result = pcall(function()
                return store:UpdateAsync("player/"..p.UserId,function(old)
                    if old ~= nil and type(old) ~= "table" then return nil end
                    if old and old.revision==data.revision then return old end
                    if (old and old.revision)~=st.revision or (old and old.stamp)~=st.stamp then return nil end
                    return data
                end)
            end)
            if ok then
                if result then
                    st.revision,st.stamp = result.revision,result.stamp
                else
                    st.savable = false
                    p:SetAttribute("Offline",true)
                end
                break
            end
            if attempt<3 then task.wait(attempt) elseif p.Parent then
                send(p,"บันทึกไม่สำเร็จ • จะลองใหม่รอบถัดไป")
            end
        end
        st.saving = false
    end
    return load,save
end
