-- Roblox Studio Command Bar, Edit mode. Use a separate working copy.
assert(not game:GetService("RunService"):IsRunning(), "Use Edit mode")
local D=require(game:GetService("ReplicatedStorage"):WaitForChild("MoonData",5))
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
 elseif r<8+grit*3 and (k~=1 or dist>88) then mat=snow and M.Ice or ash and M.Cobblestone or desert and M.Ground or M.Sandstone end
 return h,mat,k,dist,r
end
local function sculpt()
 assert(T:CountCells()==0,"Existing terrain must be preserved")
 T:SetAttribute("MoonvaleLand",true)
 T.GrassLength=.23 T.WaterColor=Color3.fromHex("2399B5") T.WaterTransparency=.28 T.WaterWaveSize=.22 T.WaterWaveSpeed=9
 T:SetMaterialColor(M.Grass,Color3.fromHex("89B665"))
 T:SetMaterialColor(M.LeafyGrass,Color3.fromHex("70A955"))
 T:SetMaterialColor(M.Sandstone,Color3.fromHex("DEB67E"))
 T:SetMaterialColor(M.Sand,Color3.fromHex("F3C78A"))
 T:SetMaterialColor(M.Snow,Color3.fromHex("D9EBF6"))
 T:SetMaterialColor(M.Slate,Color3.fromHex("655877"))
 for x=-896,768,128 do
 for z=-1152,640,128 do
 local grid={} local highest=8
 for i=1,32 do grid[i]={} for j=1,32 do
 local h,m=sample(x+i*4-2,z+j*4-2)
 if m==M.Grass and math.abs(x+i*4)<121 and math.abs(z+j*4)<121 then m=M.LeafyGrass end grid[i][j]={h-2.14,m} highest=max(highest,h) end end
 local top=math.ceil(highest/4)*4+4
 local reg=Region3.new(V(x,-40,z),V(x+128,top,z+128))
 local mat,occ={},{}
 for i=1,32 do mat[i]={} occ[i]={}
 for y=1,(top+40)/4 do
 local base=-40+(y-1)*4
 local materials=table.create(32,M.Air) local amounts=table.create(32,0)
 for j,cell in grid[i] do
 local h=cell[1]
 if base<h then materials[j]=cell[2] amounts[j]=min(1,(h-base)/4)
 elseif base< -12 then materials[j]=M.Water amounts[j]=1 end
 end
 mat[i][y]=materials occ[i][y]=amounts
 end end
 T:WriteVoxels(reg,4,mat,occ)
 end
 task.wait()
 end
end


sculpt()
return T:CountCells()
