local P=ThePlayer
if P._ab then P._ab:Kill() end
local b=P.HUD:AddChild(require("widgets/imagebutton")())
P._ab=b
b:SetText("AUTO PICK")
b:SetScale(.8)
b:SetPosition(570,200)
local function S()
  if P._tk then P._tk:Cancel() P._tk=nil end
  b:SetText("AUTO PICK")
end
P._x=S
b:SetOnClick(function()
  if P._tk then S() return end
  b:SetText("STOP PICK")
  P._tk=P:DoPeriodicTask(.075,function()
    pcall(function()
      if P:HasTag("moving") or P:HasTag("busy") then return end
      local x,y,z=P.Transform:GetWorldPosition()
      local t,d
      for _,e in pairs(TheSim:FindEntities(x,y,z,10,{"pickable"},{"INLIMBO"})) do
        if e.prefab=="grass" or e.prefab=="sapling" then
          local w=P:GetDistanceSqToInst(e)
          if not d or w<d then t,d=e,w end
        end
      end
      if not t then S() return end
      SendRPCToServer(RPC.ControllerActionButton,ACTIONS.PICK.code,t,false,true)
    end)
  end)
end)

-- tự tắt khi người chơi thao tác
pcall(function()
  local pc=P.components.playercontroller
  local iv=P.replica.inventory
  local js=P.HUD.controls.virtualstick
  local function H(o,n)
    local f=o[n]
    if f and not o["_o"..n] then
      o["_o"..n]=f
      o[n]=function(...) P._x() return f(...) end
    end
  end
  H(pc,"DoAttackButton")
  H(iv,"UseItemFromInvTile")
  H(iv,"ControllerUseItemOnSelfFromInvTile")
  if not pc._oDA then
    local d=pc.DoAction
    pc._oDA=d
    pc.DoAction=function(s,a,...)
      if a and a.action and a.action.id~="LOOKAT" and a.action.id~="WALKTO" then P._x() end
      return d(s,a,...)
    end
  end
  if not js._oOU then
    local o=js.OnUpdate
    js._oOU=o
    js.OnUpdate=function(s,dt)
      o(s,dt)
      if s.touchID~=nil and s.length>0 then P._x() end
    end
  end
end)
