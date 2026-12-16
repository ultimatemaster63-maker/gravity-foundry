--!strict
-- Multi-part ammunition stays one authoritative claim with bounded cosmetic parts.
local Body = {}
function Body.move(root: BasePart, cf: CFrame)
	root.CFrame = cf
	for _, p in root:GetChildren() do
		if p:IsA("BasePart") and p:GetAttribute("BodyOffset") then
			p.CFrame = cf * (p:GetAttribute("BodyOffset") :: CFrame)
		end
	end
end
function Body.hide(root: BasePart, alpha: number)
	root.LocalTransparencyModifier = alpha
	for _, p in root:GetChildren() do
		if p:IsA("BasePart") and p:GetAttribute("BodyOffset") then
			p.LocalTransparencyModifier = alpha
		end
	end
end
function Body.clean(root: BasePart)
	for _, child in root:GetChildren() do
		if child:IsA("BasePart") and child:GetAttribute("BodyOffset") then
			child.Anchored, child.CanCollide, child.CanQuery, child.CanTouch =
				true, false, false, false
			child.LocalTransparencyModifier = 0
		elseif
			not (
				child:IsA("DataModelMesh")
				or child:IsA("SurfaceAppearance")
				or child:IsA("Decal")
				or child:IsA("Texture")
			)
		then
			child:Destroy()
		end
	end
end
return Body
