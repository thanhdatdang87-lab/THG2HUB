local P=ThePlayer
if P._ab then P._ab:Kill() end
local b=P.HUD:AddChild(require("widgets/imagebutton")())
P._ab=b
b:SetText("AUTO PICK")
b:SetScale(.8)
local T=TheInput
local function S()
  if P._tk then P._tk:Cancel() P._tk=nil end
  b:SetText("AUTO PICK")
end
b:SetOnClick(function()
  if b.dr then b.dr=false return end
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
b.OnUpdate=function()
  local D,s=T:IsControlPressed(CONTROL_PRIMARY),T:GetScreenPosition()
  if D and b.focus then
    if not b.s0 then b.s0,b.p0,b.dr=s,b:GetPosition(),false end
    local k=P.HUD:GetWorldScale().x
    local x,y=s.x-b.s0.x,s.y-b.s0.y
    if b.dr or x*x+y*y>400 then
      b.dr=true
      b:SetPosition(b.p0.x+x/k,b.p0.y+y/k)
    end
  elseif not D then
    b.s0=nil
  end
end
b:StartUpdating()
