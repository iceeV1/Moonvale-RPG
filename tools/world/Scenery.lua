-- Roblox Studio Command Bar, Edit mode. Use a separate working copy.
assert(not game:GetService("RunService"):IsRunning(), "Use Edit mode")
local D=require(game:GetService("ReplicatedStorage"):WaitForChild("MoonData",5))
local destination=game:GetService("ServerStorage")
assert(not destination:FindFirstChild("MoonvalePreview"),"Preview already exists")
local W=workspace
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local rng=Random.new(6521)
local function R(a,b) return rng:NextNumber(a,b) end
local function pick(t) return t[rng:NextInteger(1,#t)] end
local function group(parent,name)
 local f=Instance.new("Model") f.Name=name f.Parent=parent return f
end
local root=Instance.new("Folder") root.Name="Moonvale"
local town=group(root,"Town")
local nodes=Instance.new("Folder",root) nodes.Name="Interactions"
local enemies=Instance.new("Folder",root) enemies.Name="Enemies"
local function part(f,name,cf,size,col,mat,solid,shape)
 local p=Instance.new("Part") p.Name=name p.Anchored=true
 p.Size=size p.CFrame=typeof(cf)=="Vector3" and C(cf) or cf
 p.Color=Color3.fromHex(col) p.Material=Enum.Material[mat or "SmoothPlastic"]
 if shape then p.Shape=Enum.PartType[shape] end
 p.CanCollide=solid==true p.CanTouch=false p.CanQuery=p.CanCollide p.CastShadow=mat~="Neon"
 p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
 p.Parent=f return p
end
local function disk(f,p,r,h,c,m,s)
 return part(f,"Round",(typeof(p)=="Vector3" and C(p) or p)*A(0,0,pi/2),V(h,2*r,2*r),c,m,s,"Cylinder")
end
local function ball(f,p,v,c,m,s) return part(f,"Gem",p,v,c,m,s,"Ball") end
local function beam(f,a,b,w,d,c,m,s)
 return part(f,"Beam",CFrame.lookAt((a+b)/2,b),V(w,d,(a-b).Magnitude+.04),c,m,s)
end
local function light(p,r,c)
 local l=Instance.new("PointLight",p) l.Color=Color3.fromHex(c or "FFB057") l.Brightness=1.45 l.Range=r or 14
end
local function tag(p,txt,y,c,range)
 local g=Instance.new("BillboardGui",p) g.Name="Tag" g.Size=UDim2.fromOffset(220,40) g.StudsOffsetWorldSpace=V(0,y,0) g.MaxDistance=range or 55
 local l=Instance.new("TextLabel",g) l.Name="Title" l.Size=UDim2.fromScale(1,1) l.Font=Enum.Font.GothamBold l.Text=txt l.TextSize=17 l.BackgroundTransparency=1 l.TextStrokeTransparency=.12 l.TextStrokeColor3=Color3.fromHex("181D32") l.TextColor3=Color3.fromHex(c or "FFF3D1")
 return g
end
local function interact(p,key,txt,action,r)
 p:SetAttribute("Key",key) p.CanQuery=true
 local q=Instance.new("ProximityPrompt",p) q.ObjectText=txt q.ActionText=action q.MaxActivationDistance=r or 10 q.HoldDuration=.18 q.RequiresLineOfSight=false
end
local function marker(n,pos,size,col,mat)
 local p=part(nodes,n,pos,size,col,mat) return p
end
local wood,dark,gold,stone="885135","4F3334","FFBF58","737A8A"
local function lamp(f,v,h)
 h=h or 7
 part(f,"Post",v+V(0,h/2,0),V(.52,h,.52),dark,"Wood")
 for _,k in {0,h-1,h+.8} do disk(f,v+V(0,k,0),.91,.38,"443442","Metal") end
 local a=part(f,"Lantern",v+V(0,h,0),V(1.08,1.6,1.08),"FFBB63","Neon",false,"Cylinder")
 a.CFrame*=A(0,0,pi/2) light(a)
end
local function crystal(f,v,h,c)
 for i=-1,1 do
 local a=i==0 and h or h*.63
 local cf=C(v+V(i*h*.24,a*.46,0))*A(.12,.63,-i*.42)
 part(f,"Shard",cf,V(h*.27,a,h*.27),c,"Glass")
 part(f,"Tip",cf*C(0,a/2,0)*A(.78,0,.78),V(h*.2,h*.2,h*.2),c,"Neon")
 end
end
local function tree(f,v,h,k)
 local snow=k==3
 local trunk=part(f,"Trunk",v+V(0,h*.23,0),V(.105*h,h*.48,.105*h),k==5 and "382846" or "714237","Wood",true)
 if k==4 then
 trunk.Color=Color3.fromHex("AB6944")
 for i=1,7 do
 local cf=C(v+V(0,h*.48,0))*A(0,i*.898,0)*A(R(-.6,.3),0,0)
 part(f,"Palm",cf*C(0,0,h*.18),V(.14*h,.05*h,.44*h),"398767","Grass")
 end
 elseif k==1 or k==2 and R(0,1)>.6 then
 local col=pick(k==1 and {"72A558","E59951","E87D79","9EBD59","EBA09B"} or {"388570","4FA05B","87B953"})
 for j=1,5 do local a=j*1.57 local l=j==5 and 0 or h*.18
 local p=v+V(l*math.cos(a),h*(j==5 and .77 or .56),l*math.sin(a))
 ball(f,p,V(.54,.5,.55)*h,col,"Grass")
 end
 else
 local c=snow and {"365975","9CC8D5","E4F6FF"} or k==5 and {"3F3157","643F76","945890"} or {"195758","267764","52A474"}
 for j=1,3 do
 local d=h*(.71-j*.14)
 local cf=C(v+V(0,h*(.21+j*.21),0))*A(0,j*.77,0)
 part(f,"Crown",cf,V(d,h*.32,d),c[j],"Grass")
 end end
end
local function dais(f,pos,r,c)
 disk(f,pos+V(0,.11,0),r,.3,"525574","Slate",true)
 disk(f,pos+V(0,.29,0),r*.94,.14,c,"Neon",true)
 disk(f,pos+V(0,.4,0),r*.9,.18,"76728B","Cobblestone",true)
end
local palettes={
 {"7DB059","93B558","BFA062","B2A084","DFC08A"},
 {"508D62","559C61","A89459","757974","DAB47D"},
 {"DBEFF4","A8C8DC","7798B1","5B6D8C","ACCAD8"},
 {"E7AD6C","DE9350","CB7945","AA5540","FFCB87"},
 {"59456B","573860","573F59","3C344D","88708B"}}
local terrain=group(root,"Frontier")
local function path(f,a,b,width,c)
 local cf=CFrame.lookAt((a+b)/2,b)
 part(f,"Road",cf,V(width,.14,(a-b).Magnitude+.2),c,"Sandstone",true)
 for i=-1,1,2 do
 for n=1,math.floor((a-b).Magnitude/5) do
 part(f,"Border",cf*C(i*width*.5,.07,-(a-b).Magnitude/2+5*n-2.5),V(.62,.24,4.8),"AA8668","Cobblestone")
 end end
end
local T=workspace.Terrain
local V=Vector3.new
local M=Enum.Material
local sqrt,abs,min,max,clamp=math.sqrt,math.abs,math.min,math.max,math.clamp
local function ease(v) v=clamp(v,0,1) return v*v*(3-2*v) end
local roads={}
D.bakedRoute(function(a,b)
 local v=b-a
 table.insert(roads,{a.X,a.Z,v.X,v.Z,1/v:Dot(v)})
end)
local function roadDistance(x,z)
 local dist=160000
 for _,s in roads do
 local dx,dz=x-s[1],z-s[2]
 local u=clamp((dx*s[3]+dz*s[4])*s[5],0,1)
 dist=min(dist,(dx-u*s[3])^2+(dz-u*s[4])^2)
 end
 return sqrt(dist)
end
local function sample(x,z)
 local nearest,k=1e9,1
 for i,t in D.zones do
 local d=(x-t.p.X)^2+(z-t.p.Z)^2
 if d<nearest then nearest,k=d,i end
 end
 local dist=sqrt(nearest)
 local r=roadDistance(x,z)
 local n=math.noise(x/168,z/168,8.91)
 local grit=math.noise(x/46,z/46,13.8)
 local edge=((abs(x)/794)^3+(abs(z+226)/809)^3)^.33333+n*.084
 local land=ease((dist-(k==1 and 120 or 101))/85)
 local snow=x < -252+64*n and z<70+80*grit
 local desert=x > 260+74*n and z<90+120*n
 local ash=abs(x)<245+n*89 and z< -578+64*n
 local ridge=12+45*n+10*grit+16*math.noise(x/82,z/113,4.5)
 local high=max(0,1.1-abs(math.noise(x/151,6.7,z/186))*2.8)
 if snow or ash then ridge+=high^3*83+15 elseif desert then ridge+=high*25 else ridge+=high^2*19 end
 local h=land*max(-4,ridge)*ease((r-8)/78)
 local lake=min(((abs(x)-236)/104)^2+((z+199)/85)^2,((abs(x)-200)/108)^2+((z-192)/77)^2,((abs(x)-258)/87)^2+((z+590)/70)^2)
 if lake<1.8 then h-=(h+31)*ease((1.64-lake+grit*.29)/.89)*ease((r-10)/23)*land end
 local coast=ease((edge-.85)/.15)
 if k==6 and z>443 then coast=max(coast,ease((z-443+grit*14)/64)) end
 h=h-(h+31)*coast
 local mat=M.Grass
 if snow then mat=h>58 and M.Glacier or M.Snow
 elseif ash then mat=h>32 and M.Basalt or M.Slate
 elseif desert then mat=h>27 and M.Sandstone or M.Sand
 elseif h>44 then mat=M.Rock
 elseif k==2 then mat=M.LeafyGrass
 elseif k==6 and z>364 then mat=M.Sand
 elseif k==7 and n>.1 then mat=M.Ground end
 if h< -5 then mat=snow and M.Ice or M.Sand
 elseif r<8+grit*3 and (k~=1 or dist>111) then mat=snow and M.Ice or ash and M.Cobblestone or desert and M.Ground or M.Sandstone end
 return h,mat,k,dist,r
end

for k,z in D.zones do
 local f=group(terrain,z.name)
 local v=z.p local pal=palettes[k] or palettes[1]
 if k<=5 then
 for j=1,32 do
 local a=j*pi/16
 if math.abs(math.cos(a))>.24 and math.abs(math.sin(a))>.24 and (k~=1 or j%3==0) then
 local rad=k==1 and 108 or 94
 local u=v+V(math.cos(a)*rad,0,math.sin(a)*rad)
 if k==4 then tree(f,u,18,4) elseif k==5 then crystal(f,u,22,"D380FF") else tree(f,u,R(18,32),k) end
 end end
 for j=1,145 do
 local a=R(0,pi*2) local r=R(k==1 and 20 or 33,97) local x,y=r*math.cos(a),r*math.sin(a)
 local p=v+V(x,0,y)
 if math.abs(x)>12 and math.abs(y)>12 and (p-z.gate).Magnitude>14 and (k~=1 or math.abs(x)<19 or (math.abs(x)>60 and y<62)) then
 if j%4==0 and (k~=1 or math.abs(x)>62) and r>54 then
 if k==5 or k==3 and j%8==0 then crystal(f,p,R(6,17),z.c) else tree(f,p,R(10,22),k) end
 elseif j%3==0 then
 local b=R(2,5)
 part(f,"Stone",C(p)*A(.17,a,.22),V(b,b*.6,b*.85),pal[4],"Slate")
 else
 local col=pick({"FFD474","FFEABA","FA978D",z.c})
 for u=-1,1 do
 part(f,"Petal",C(p+V(u*.64,.55,0))*A(.22,a,u*.35),V(.51,R(.75,1.7),.53),u==0 and col or pal[2])
 end end end end
 local xend=k==1 and 114 or k==3 and 114 or k==4 and 76 or 62
 local xstart=k==1 and -114 or k==4 and -114 or -70
 path(f,v+V(xstart,0,0),v+V(xend,0,0),12,pal[5])
 path(f,v+V(0,.015,k==1 and -114 or k==2 and -114 or -74),v+V(0,.015,(k==2 or k==5) and 114 or 84),12,pal[5])
 end
 local g=z.gate
 dais(f,g,5,z.c)
 disk(f,g+V(0,.72,0),2,.7,dark,"Metal",true)
 local gem=marker("Beacon"..k,C(g+V(0,4,0))*A(.78,0,.78),V(2.75,2.75,2.75),z.c,"Neon")
 light(gem,16,z.c) tag(gem,"◇  "..z.name,4,z.c,65)
 interact(gem,"Map","ศิลาเดินทาง","เปิดแผนที่",9)
end
local function house(origin,angle,roof,trim,title,service,index)
 local f=group(town,title) local cf=C(origin)*A(0,angle,0)
 local function P(x,y,z) return (cf*C(x,y,z)).Position end
 local function B(x,y,z,w,h,d,col,m,solid,rot)
 return part(f,"House",cf*C(x,y,z)*(rot or C()),V(w,h,d),col,m,solid)
 end
 local cream="F9DCAD" local beamcol="623D35"
 B(0,.24,0,27,.65,21,"A27052","WoodPlanks",true)
 B(0,.2,12,19,.52,4,wood,"WoodPlanks",true)
 B(0,6,-10,26,12,.8,cream,"Plaster",true)
 B(0,10,10,26,4,1,cream,"Plaster",true)
 for i=-1,1,2 do
 B(12.8*i,6,0,.8,12,20,cream,"Plaster",true)
 B(8*i,5,10,10,10,1,cream,"Plaster",true)
 for _,x in {3.2,12.5} do B(i*x,6.3,10.52,.78,12.5,.76,beamcol,"Wood",true) end
 for _,z in {-9.6,-2.7,4.1} do B(13*i,6,z,.87,12,.87,beamcol,"Wood") end
 for _,y in {1.45,10.9} do
 B(8*i,y,10.5,10,1,.55,beamcol,"Wood")
 B(13*i,y,0,.72,1,21,beamcol,"Wood") end
 for _,z in {10.6,-10.55} do
 B(8*i,6,z,5.4,5,.42,dark,"Wood")
 B(8*i,6,z+math.sign(z)*.26,4.6,4.25,.26,"FFD68D","Neon")
 B(8*i,6,z+math.sign(z)*.44,.34,4.36,.35,wood,"Wood")
 B(8*i,6,z+math.sign(z)*.44,4.7,.32,.35,wood,"Wood")
 end
 B(i*8,3.2,11.5,6.3,1,1.8,wood,"WoodPlanks")
 for j=-2,2 do ball(f,P(i*8+j,3.93,11.6),V(1.25,1.3,1.2),j%2==0 and "EA7669" or "9AC650","Grass") end
 for j=0,5 do
 B(i*(1.26+j*2.35),20.1-j*1.55,0,3.62,.93,25.5,j%2==0 and roof or trim,"Slate",true,A(0,0,-i*.583))
 end
 for _,z in {-12.9,12.9} do B(7.4*i,16,z,19,.98,1,beamcol,"Wood",false,A(0,0,-i*.583)) end
 for _,z in {-7,6} do
 B(13.3*i,6,z+1.1,.56,4,3.7,dark)
 B(13.65*i,6,z+1.1,.22,3.42,3.15,"FFCF80","Neon")
 B(13.87*i,6,z+1.1,.2,3.65,.31,wood)
 end
 end
 for j=0,8 do B(0,11.67+j,-.05,25-j*2.83,1.03,20.5,cream,"WoodPlanks",true) end
 B(0,11.8,0,27,.58,21.6,beamcol,"Wood",true)
 B(0,21,0,1.55,1.18,26,trim,"Slate")
 B(-8,17,-4,3.4,11,3.3,"874239","Brick",true)
 B(-8,22.6,-4,4.3,1.15,4.2,"653C40","Brick")
 local sm=Instance.new("Smoke",B(-8,23,-4,2,.2,2,dark)) sm.Color=Color3.fromHex("EBE8DC") sm.Opacity=.105 sm.RiseVelocity=4 sm.Size=3
 disk(f,cf*C(0,15,10.5)*A(pi/2,0,0),2.52,.7,beamcol,"Wood")
 disk(f,cf*C(0,15,10.94)*A(pi/2,0,0),2,.31,"FFD791","Neon")
 B(0,15,11.12,.4,4.1,.42,beamcol) B(0,15,11.12,4.1,.4,.42,beamcol)
 B(0,8.77,10.55,8,.8,1,beamcol,"Wood")
 for j=-3,3 do B(j*1.56,9.12,12.49,1.56,.37,4,j%2==0 and trim or "FFF3D3","Fabric",false,A(.25,0,0)) end
 for i=-1,1,2 do B(i*5.3,4.5,14,.62,8.7,.68,wood,"Wood") end
 local sign=B(0,8.46,14.4,8,1.45,.5,dark,"Wood")
 tag(sign,title,1.7,"FFE4A0",52)
 light(B(0,9.4,-.6,1.6,1.98,1.6,"FFCB75","Neon"),24)
 B(0,.62,-.5,11,.11,14,trim,"Fabric")
 B(0,.7,-.5,9.8,.09,12.9,roof,"Fabric")
 for _,x in {-10,10} do
 B(x,2.25,-7.9,4.35,3.1,2.7,"7B4730","WoodPlanks",true)
 B(x,4,-7.9,4.59,.45,3,wood,"Wood",true)
 for j=-1,1 do B(x+j,4.95,-7.9,.83,R(1.2,2.58),1.12,pick({trim,"FAE4C6","4D8C8C"}),"Fabric") end
 end
 B(8,1.57,1,5.2,2,8.5,beamcol,"Wood",true)
 B(8,2.84,1,5.25,.72,8.62,trim,"Fabric",true)
 B(8,3.44,-2,4,.46,1.7,"FCF1CF","Fabric")
 B(-8,2,3,5,3,4,wood,"Wood",true)
 B(-8,4,3,3,.8,2.7,gold,"Metal")
 local npc=marker("Vendor"..index,cf*C(0,3.4,-4.4),V(2.68,4,2),roof,"Fabric")
 ball(f,P(0,6,-4.4),V(2.62,2.68,2.58),"E8A771")
 B(0,6.95,-4.62,2.82,.99,2.52,beamcol,"Wood")
 for _,i in {-1,1} do B(i*.52,6,-3.24,.25,.47,.19,"2B1D2F") end
 tag(npc,title,5)
 interact(npc,service,title,service=="Rest" and "พักฟื้นฟรี" or service=="Party" and "รวมทีม" or "เปิดร้าน",11)
-- Each shop has its own street landmark and table display.
 local prop=cf*C(-11,0,18)
 local function detail(x,y,z,w,h,d,c,mat,rot)
 return part(f,"Shopfront",prop*C(x,y,z)*(rot or C()),V(w,h,d),c,mat)
 end
 if index==1 then
 for j=1,4 do detail(0,.7*j,0,4.4,.7,3.5,"674346","Brick") end
 detail(0,3,0,4.1,.4,3.25,"FF7824","Neon")
 light(detail(0,3.65,0,2.76,.94,2.02,"FFB627","Neon"),13)
 detail(-2.7,4.3,0,.65,8.8,.76,wood,"Wood",A(0,0,-.22))
 detail(-1.9,8.5,0,5.5,2.5,2.6,"40476A","Metal",A(0,0,-.22))
 detail(-1.88,8.5,0,1.3,2.7,2.78,gold,"Metal",A(0,0,-.22))
 elseif index==2 or index==6 then
 detail(0,1.4,0,8,2.8,3.8,wood,"WoodPlanks")
 for j=-1,1 do
 local c=({"FE758A","58EDC3","9A8BFF"})[j+2]
 if index==2 then
 ball(f,prop*C(j*2.5,3.98,0),V(2.25,2.25,2.25),c,"Neon")
 detail(j*2.5,5.1,0,.9,1,.9,"EBCBA9","Glass")
 detail(j*2.5,5.6,0,1,.45,1,"58402D","Wood")
 else crystal(f,P(-11+j*2.6,2.85,18),3.65,c) end end
 elseif index==3 then
 detail(0,4,0,.67,8,.65,wood,"Wood")
 detail(0,5,0,4.25,4.25,.7,"F9AD45","Metal",A(0,0,.78))
 detail(0,5,.4,3.43,3.43,.7,roof,"Metal",A(0,0,.78))
 for _,i in {-1,1} do
 detail(i*.1,5,.82,.43,4,.32,"D3ECFF","Metal",A(0,0,i*.73))
 detail(i*.79,4.1,1,1.4,.24,.4,gold,"Metal",A(0,0,i*.73)) end
 else
 for u=-1,1,2 do detail(u*3,4,0,.5,8,.5,wood,"Wood") end
 detail(0,8,0,7.3,.4,.55,dark,"Wood")
 for j=-2,2 do
 local y=7.4-math.abs(j)*.35
 ball(f,prop*C(j*1.48,y,0),V(1.78,1.78,1.6),index==4 and "FFBB5B" or "F57A9E",index==4 and "Neon" or "Grass")
 end end
 if index==2 or index==1 or index==6 then
 B(8,3.8,1,5.42,.52,8.65,wood,"Wood")
 for i=-1,1 do
 if index==1 then
 B(8,4.44,1+i*2,4,.53,.75,"CBD6E7","Metal")
 B(6.8,4.6,1+i*2,.41,.33,1.66,gold,"Metal")
 else
 ball(f,P(8,5,1+i*2.4),V(1.8,1.84,1.8),pick({"FE758A","58EDC3","9A8BFF"}),"Neon")
 B(8,6,1+i*2.4,.88,.62,.88,"704639","Wood") end
 end end

 lamp(f,P(10,0,15),7)
 for j=-1,1,2 do
 for i=1,3 do
 local pos=P(j*(5+i*2.6),1,17.9)
 ball(f,pos,V(3.95,3.1,3.52),"539354","Grass")
 ball(f,pos+V(0,1.23,0),V(1.25,1.25,1.25),trim)
 end end
 path(f,P(0,.04,14),P(0,.04,36),7,"DFC08A")
end
local homes={{-42,31,"A34543","DE7155","โรงตีดาบ","Shop"},{42,31,"237377","3DA29D","ร้านปรุงยา","Shop"},{-42,-32,"494F86","7E86C4","สมาคมนักล่า","Party"},{42,-32,"BB632E","E69E42","โรงแรมอรุณ","Rest"},{-41,74,"87466B","BF6286","เรือนกุหลาบ","Rest"},{41,74,"397254","70A453","ตลาดแร่ดาว","Shop"}}
for i,t in homes do house(V(t[1],0,t[2]),-math.sign(t[1])*pi/2,t[3],t[4],t[5],t[6],i) end
-- Town plaza
dais(town,Vector3.zero,19,"F6C888")
for _,r in {9,6,3} do
 local h=(9-r)*.76
 disk(town,V(0,h+1,0),r,1.18,"EDD1A1","Marble",true)
 disk(town,V(0,h+1.62,0),r-.6,.18,"5CDCDD","Neon")
 disk(town,V(0,h+2,0),r*.35,3,"FAE1B8","Marble",true)
end
local star=part(town,"Heart",C(0,10,0)*A(.78,0,.78),V(3.42,3.42,3.42),"72FFF2","Neon")
light(star,25,"5CEADB")
for _,i in {-1,1} do
 for _,j in {-1,1} do lamp(town,V(i*16,0,j*17),8) end
 for z=47,98,24 do lamp(town,V(i*9,0,-z)) end
end
local a=V(-7,0,20)
local aria=marker("Aria",a+V(0,2,0),V(2.9,4,2),"674A9B","Fabric")
disk(town,a+V(0,.8,0),1.97,1.34,"52326E","Fabric")
disk(town,a+V(0,1.49,0),1.95,.2,gold,"Metal")
ball(town,a+V(0,4.8,0),V(2.88,2.8,2.8),"EFAF80")
for i=-1,1,2 do
 part(town,"Eye",a+V(i*.43,4.84,1.28),V(.26,.44,.18),"392B44")
 part(town,"Hair",a+V(i*1.28,4.1,.16),V(.57,3,1.2),"DFB268")
end
disk(town,a+V(0,5.9,0),2.8,.32,"4E315F")
for j=0,4 do disk(town,a+V(j*.14,6.15+j*.52,0),1.67-.29*j,.58,j==1 and gold or "754C9E","Fabric") end
part(town,"Staff",a+V(2,3,0),V(.29,6,.29),wood,"Wood")
ball(town,a+V(2,6,0),V(1.2,1.2,1.2),"7EFFFF","Neon")
tag(aria,"!   อาเรีย  •  ภารกิจหลัก",8,"FFE38A",85)
interact(aria,"Quest","อาเรีย","สนทนา",11)
local function windmill(pos,ang)
 local f=group(town,"Windmill")
 local cf=C(pos)*A(0,ang,0)
 for j=0,5 do disk(f,cf*C(0,2.9+j*5.5,0),9-j*.66,5.65,"EECFB0","Plaster",true) end
 for j=0,5 do disk(f,cf*C(0,33+j*1.82,0),8-j*1.33,1.98,"A74744","Slate") end
 local sails=group(f,"Sails") sails.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
 for j=1,4 do
 local x=cf*C(0,26,10)*A(0,0,j*pi/2+.46)
 part(sails,"Spar",x*C(0,10,0),V(1,23,1),dark,"Wood")
 part(sails,"Sail",x*C(2,13,0),V(4,16,.42),"FFF0CB","Fabric")
 for _,y in {6,13,20} do part(sails,"Rail",x*C(2,y,.3),V(4,.4,.6),wood,"Wood") end end
 sails.WorldPivot=cf*C(0,26,10)
 ball(f,cf*C(0,26,10),V(4,4,4),gold,"Metal")
end
windmill(V(-79,0,-49),1.15)
for k=2,5 do
 local z=D.zones[k] local v=z.p
 local f=group(terrain,"Sanctuary"..k)
 dais(f,v,k==5 and 36 or 18,z.c)
 for j=0,7 do
 local cf=C(v)*A(0,(j+.5)*pi/4,0)*C(0,0,k==5 and 39 or 23)
 local h=k==5 and 27 or R(6,17)
 local c=palettes[k][4]
 part(f,"Column",cf*C(0,h*.5,0),V(3.7,h,3.7),c,"Slate",true)
 for _,y in {1,h-1} do part(f,"Band",cf*C(0,y,0),V(5,1.5,5),gold,"Metal",true) end
 part(f,"Rune",cf*C(0,h+1.5,0)*A(.78,0,.78),V(3.1,3.1,3.1),z.c,"Neon")
 end
 if k==5 then
 for j=1,24 do
 local cf=C(v+V(0,29,-48))*A(0,0,j*pi/12)*C(0,24,0)
 part(f,"Eclipse",cf,V(6.38,5,5),"322443","Slate",true)
 part(f,"Eclipse",cf*C(0,0,2.6),V(6.18,.85,.4),"EF75EB","Neon")
 end
 elseif k==4 then
 for _,x in {-57,57} do
 for j=1,9 do part(f,"Pyramid",v+V(x,2*j-1,-56),V(41-j*4,2,41-j*4),"E6A155","Sandstone",true) end end
 elseif k==3 then
 for _,x in {-58,58} do crystal(f,v+V(x,0,43),26,z.c) end
 else
 for _,x in {-39,39} do tree(f,v+V(x,0,-50),44,2) end end
end
-- The outer landmarks are visible well before the player's compass reaches them.
local wild=group(root,"Wilderness")
local function watch(v,top,beacon)
 local f=group(wild,"Watch")
 for i=0,5 do
 disk(f,v+V(0,i*9+4.5,0),13-i*1.2,9.1,i%2==0 and top or "F2DFBE","Brick",true)
 for a=1,4 do local cf=C(v)*A(0,pi*a/2,0)*C(0,i*9+4.5,13-i*1.2)
 part(f,"Window",cf,V(2,4,.45),"FFD984","Neon") end
 end
 disk(f,v+V(0,54,0),11,2,dark,"Wood",true)
 local lamp=part(f,"Fire",v+V(0,60,0),V(9,11,9),beacon,"Neon")
 light(lamp,40,beacon)
 for i=0,7 do part(f,"Rail",C(v)*A(0,i*pi/4,0)*C(0,60,7),V(.87,11,.87),dark,"Wood") end
 for i=0,4 do disk(f,v+V(0,66+i*2,0),11-i*2,2.1,top,"Slate") end
 part(f,"Flag",v+V(0,79,0),V(.47,14,.47),dark,"Wood")
 part(f,"Flag",v+V(5,83,0),V(10,6,.38),top,"Fabric")
end
watch(V(-36,0,427),"C54143","FFF59C")
watch(V(475,0,-675),"96502F","FFA04C")
windmill(V(-492,0,258),.5)
for k=6,10 do
 local z=D.zones[k] local v=z.p
 local f=group(wild,"Relic"..k)
 dais(f,v,12,z.c)
 for j=0,3 do
 local cf=C(v)*A(0,pi/4+j*pi/2,0)*C(0,0,11)
 part(f,"Relic",cf*C(0,4,0),V(1.9,8,1.9),"574E63","Slate",true)
 part(f,"Relic",cf*C(0,8,0),V(2.42,.7,2.42),gold,"Metal")
 part(f,"Relic",cf*C(0,10,0)*A(.78,0,.78),V(1.67,1.67,1.67),z.c,"Neon")
 end
 disk(f,v+V(0,1.56,0),2.56,2.6,"534A56","Marble",true)
 local p=marker("Rune"..k,C(v+V(0,6,0))*A(.78,0,.78),V(3,3,3),"FFCA52","Neon")
 p:SetAttribute("Index",k) light(p,23) tag(p,"★  ศิลานักสำรวจ",5,"FFDC8C",90)
 interact(p,"Relic",z.name,"สัมผัสศิลา",12)
 -- Gentle columns of light point to the relics.
 local b=disk(f,v+V(0,48,0),1.45,76,z.c,"Neon") b.Transparency=.84
end
for j=0,20 do
 local z=434+j*4
 part(wild,"Pier",V(0,.22,z),V(16,.48,3.93),j%2==0 and "A46D47" or "A7714C","WoodPlanks",true)
 if j%4==0 then for i=-1,1,2 do part(wild,"Post",V(7*i,-14,z),V(1.1,34,1.1),dark,"Wood",true) end end
end
for j=1,3 do
 local cf=C(28+j*19,-12,527+j*9)*A(0,j*.54,0)
 part(wild,"Boat",cf,V(9,4,22),wood,"WoodPlanks",true)
 part(wild,"Mast",cf*C(0,14,0),V(.8,28,.8),dark,"Wood")
 part(wild,"Sail",cf*C(0,17,1),V(13,17,.55),"FFEAB9","Fabric")
 part(wild,"Sail",cf*C(0,17,1.4)*A(0,0,.785),V(5,5,.2),"A94B49","Fabric")
end
for j=1,5 do
 local cf=C(450,0,328+j*10)
 for i=-1,1,2 do
 part(wild,"Torii",cf*C(9*i,9,0),V(1.62,18,1.62),"BC3837","Wood",true)
 part(wild,"Base",cf*C(9*i,1.6,0),V(2.1,3.2,2.1),"392E45","Metal")
 end
 part(wild,"Torii",cf*C(0,14,0),V(24,1.5,1.4),"B8392F","Wood")
 part(wild,"Torii",cf*C(0,18,0),V(28,1.82,2.4),"342D43","Slate")
end
for j=0,17 do
 local a=j*pi/9
 local v=V(450+math.cos(a)*56,0,300+math.sin(a)*52)
 if math.abs(v.X-450)>12 then
 local h=R(16,29)
 part(wild,"Sakura",v+V(0,h*.42,0),V(2.27,h*.84,2.27),dark,"Wood",true)
 for q=0,4 do
 ball(wild,v+V(8*math.cos(q*1.57),h*(q==4 and 1 or .77),8*math.sin(q*1.57)),V(17,14,16),pick({"F5A0B7","F78BA8","FFBCD1"}),"Grass") end
 end end
for j=1,24 do
 local cf=C(-430,35,-698)*A(0,0,j*pi/12)*C(0,32,0)
 part(wild,"Frostgate",cf,V(8.56,7,6),"6987AC","Glacier",true)
 part(wild,"Ice",cf*C(0,0,3.1),V(8.36,1,.4),"7FF4FF","Neon")
end
for _,x in {-1,1} do
 for j=1,5 do
 crystal(wild,V(-430+44*x,0,-707+j*17),R(14,33),"74ECFF")
 local v=V(-450+52*x,0,260+j*14)
 part(wild,"Grain",v+V(0,.6,0),V(33,1.7,12),"E6B244","Grass")
 for n=-1,1 do part(wild,"Grain",v+V(n*10,1.7,0),V(8,R(1,3),11),"EAC459","Grass") end
 end
end
for i=1,6 do
 local v=V(430+46*math.cos(i*1.04),0,-650+46*math.sin(i*1.04))
 if i~=5 then
 local h=R(17,32) disk(wild,v+V(0,h/2,0),3,h,"B96E49","Sandstone",true)
 disk(wild,v+V(0,h,0),4,2,gold,"Metal")
 end
end
for i=1,5 do
 local cf=C(430,42,-650)*A(.4*i,.8*i,0)
 for j=1,14 do part(wild,"Orbit",cf*A(0,0,j*pi/7)*C(0,21,0),V(9.71,.75,.75),"FFD668","Metal") end
end
ball(wild,V(430,42,-650),V(18,18,18),"FFB35A","Neon")
-- The ancient tree at the north edge of Jade Forest.
local trunk=V(46,0,-433)
disk(wild,trunk+V(0,29,0),8,60,"5B3734","Wood",true)
for j=1,10 do
 local a=pi*j/5
 local outer=trunk+V(29*math.sin(a),R(45,72),29*math.cos(a))
 beam(wild,trunk+V(0,32,0),outer,6,6,"603734","Wood",true)
 ball(wild,outer,V(38,29,39),pick({"489671","5AB669","88C854"}),"Grass")
 beam(wild,outer,outer-V(0,22,0),.32,.32,"795246","Wood")
 ball(wild,outer-V(0,22,0),V(2.56,4.65,2.56),"FFA646","Neon")
end
local sites={}
for i=1,1960 do
 local x,z=R(-745,745),R(-997,524)
 local h,m,k,d,r=sample(x,z)
 if d<104 or h< -4 or r<13 then continue end
 local v=V(x,h-.48,z)
 if i%8==0 and r>24 then
 local w=R(6,21)
 part(wild,"Boulder",C(v)*A(.25,i,.25),V(w,w*.77,w*.82),m==Enum.Material.Snow and "ADBCCD" or k==4 and "AE5939" or "788579","Slate",true)
 elseif k==10 or k==4 then
 if i%3==0 then
 local ht=R(7,18)
 part(wild,"Cactus",v+V(0,ht/2,0),V(2.4,ht,2.4),"52885A","Grass")
 part(wild,"Cactus",v+V(1.96,ht*.52,0),V(4.5,1.9,1.9),"52885A","Grass")
 part(wild,"Cactus",v+V(3.5,ht*.63,0),V(1.6,ht*.37,1.6),"659554","Grass")
 end
 elseif i%2==0 or h>30 then
 if k==5 then crystal(wild,v,R(8,24),"CE87F7")
 else tree(wild,v,R(13,33),(k==3 or k==9) and 3 or (k==6 and 4 or 2)) end
 else
 local c=pick({"FFD377","FFA1AC","B5C1FF","FFF4D2"})
 for j=-1,1 do part(wild,"Petal",C(v+V(j,1,0))*A(.34,i,j*.29),V(.88,2,.85),c,"SmoothPlastic") end
 end
end
D.bakedRoute(function(a,b)
 local length=(b-a).Magnitude
 local side=(b-a).Unit:Cross(V(0,1,0))
 for j=46,length-5,85 do
 local v=a:Lerp(b,j/length)+side*12
 local h,_,k,d=sample(v.X,v.Z)
 if d>112 then
 lamp(wild,V(v.X,h-.6,v.Z),6)
 if j==46 then
 local pos=v-side*26 local ht=sample(pos.X,pos.Z)
 pos=V(pos.X,ht+1.2,pos.Z)
 local p=marker("TrailCache",pos,V(3.6,2.64,2.6),"8B5037","WoodPlanks")
 part(wild,"Treasure",pos+V(0,.6,0),V(3.73,.38,2.8),gold,"Metal")
 tag(p,"เสบียง",2.84,"FFE2A3",22)
 interact(p,"Chest","เสบียง","เปิด",9)
 end end end
end)
for k=2,5 do
 local pos=({V(),V(0,0,-109),V(-109,0,0),V(109,0,0),V(0,0,-481)})[k]
 local cf=C(pos)*A(0,k==3 and pi/2 or k==4 and -pi/2 or 0,0)
 for _,i in {-1,1} do
 part(wild,"Gate",cf*C(i*10,9,0),V(1.5,18,1.5),dark,"Wood",true)
 part(wild,"Flag",cf*C(i*10,11,1),V(3.4,8,.3),D.zones[k].c,"Fabric")
 end
 local s=part(wild,"Arch",cf*C(0,17,0),V(25,2,2),wood,"Wood")
 tag(s,D.zones[k].name,3,D.zones[k].c,115)
end

local loot=0
for i,z in D.zones do
 for j=1,(i==1 and 5 or 9) do
 local a=j*2.4
 local p=z.p+V(math.cos(a)*66,0,math.sin(a)*66) if i==6 and p.Z>440 then p-=V(0,0,26) end
 if i==1 then p=({V(-11,0,51),V(11,0,57),V(12,0,-61),V(-11,0,-69),V(60,0,12)})[j] end
 local chest=j%4==0 or i==1 and j==5
 local herb=not chest and (i<3 or j%3==0)
 local s=chest and "Chest" or herb and "Herb" or "Ore"
 loot+=1
 local f=group(terrain,s..loot)
 local t=marker("Find"..loot,p+V(0,1.65,0),V(2.35,2.35,2.35),chest and "954B30" or herb and "9BDB5C" or "8AE4FF","SmoothPlastic")
 if chest then
 t.Size=V(4,2.9,2.9) t.Material=Enum.Material.WoodPlanks
 for _,x in {-1.5,1.5} do part(f,"Band",p+V(x,1.65,0),V(.38,3,3),gold,"Metal") end
 part(f,"Band",p+V(0,1.95,0),V(4.18,.27,3.1),gold,"Metal")
 part(f,"Lock",p+V(0,1.75,1.6),V(.88,1,.37),"FFE780","Neon")
 else
 t.Shape=Enum.PartType.Ball
 if herb then
 for k=1,4 do part(f,"Leaf",C(p)*A(0,pi*k/2,0)*C(0,1,1.08)*A(-.72,0,0),V(.88,2.45,.5),"38805D","Grass") end
 ball(f,p+V(0,2.91,0),V(1.24,1.25,1.24),"FFAA5F","Neon")
 else crystal(f,p,4,"81DDF7") end end
 local str=chest and "หีบสมบัติ" or herb and "สมุนไพร" or "แร่ดาว"
 tag(t,str,3.15,chest and "FFE89C" or "D5FFEB",26)
 interact(t,s,str,chest and "เปิด" or "เก็บ")
 end
end
local function monster(k,p,index)
 local m=group(enemies,"Guardian"..index) m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
 local boss=k==5 local s=({1,1,1.05,1.26,2.2})[k]
 local color=({"","31BB98","86B6FF","B05834","772D6C"})[k]
 local cf=C(p+V(0,({0,2.15,3.4,3.8,7})[k],0))
 local function B(x,y,z,w,h,d,c,mat,rot,shape)
 return part(m,"Detail",cf*C(V(x,y,z)*s)*(rot or C()),V(w,h,d)*s,c,mat,false,shape)
 end
 local main=B(0,0,0,4.65,4.14,4.3,color,k==4 and "Sandstone" or "SmoothPlastic",nil,(k==2 or k==3) and "Ball" or "Block")
 main.Name="Core" m.PrimaryPart=main
 for i=-1,1,2 do
 B(i*.87,.21,2.03,.54,.94,.31,boss and "FF4A79" or "221C33",boss and "Neon" or nil,A(0,0,i*.32))
 B(i*.77,.43,2.19,.16,.22,.07,"F1FCFF","Neon")
 if k==3 then
 B(i*2.55,.28,0,1.7,3.7,1,"CFEDFF","Ice",A(0,0,-i*.75))
 B(i*3.4,.76,0,.88,2.6,.64,"9AECFF","Neon",A(0,0,-i*.75))
 elseif k>=4 then
 B(i*2.88,-.44,0,1.52,3.8,2.06,boss and "402244" or "754338","Slate",A(0,0,.18*i))
 B(i*2.85,1.13,0,2.23,1.46,2.92,boss and gold or "F3B453","Metal")
 B(i*1.24,-2.26,0,1.65,1.52,2.42,"412437","Slate")
 end
 B(i*1.31,2,0,.68,1.73,.75,k==3 and "CFFFFF" or gold,"Metal",A(0,0,-i*.54))
 end
 B(0,-.62,2.1,.75,.22,.19,dark)
 if boss then
 B(0,2,0,4.93,.7,4.68,gold,"Metal") B(0,2.66,2.3,1.24,1.24,1,"FF386B","Neon",A(0,0,.78))
 B(0,-1.83,0,4.9,.51,4.5,"302843")
 end
 m:SetAttribute("Region",k)
 tag(main,D.monsters[k],3.86*s,"FFF2CF",boss and 120 or 48)
end
local n=0
for k=2,4 do
 for _,v in {V(0,0,53),V(-22,0,40),V(21,0,33),V(-45,0,1),V(0,0,0),V(42,0,-3),V(-22,0,-36),V(18,0,-43),V(0,0,-69)} do
 n+=1 monster(k,D.zones[k].p+v,n) end end
monster(5,D.zones[5].p,28)
n=28
for i=6,10 do
 for j=-1,1,2 do
 n+=1 monster(({2,2,2,3,4})[i-5],D.zones[i].p+V(j*37,0,-21),n) end end
for _,v in {V(0,0,-202),V(-150,0,0),V(150,0,0),V(0,0,222),V(-245,0,-360),V(245,0,-360),V(-42,0,-560),V(205,0,339),V(-205,0,339)} do
 n+=1 monster(v.X< -140 and 3 or v.X>140 and 4 or 2,v,n)
end


root:SetAttribute("Isles",true) root:SetAttribute("World",true)
root.Name="MoonvalePreview"
root.Parent=destination
return #root:GetDescendants()
