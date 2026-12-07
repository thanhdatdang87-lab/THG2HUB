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
