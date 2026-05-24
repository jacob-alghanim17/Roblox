-- HitDetection.lua
-- WHAT: Helper for server-side raycasts when bullets are fired.
-- LEARNING: The server always raycasts itself — clients only send aim direction.

local HitDetection = {}

local Workspace = game:GetService("Workspace")

function HitDetection.Raycast(origin: Vector3, direction: Vector3, maxDistance: number, excludeList: { Instance }?)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = excludeList or {}
	params.IgnoreWater = true

	local rayDirection = direction.Unit * maxDistance
	return Workspace:Raycast(origin, rayDirection, params)
end

-- Walk up the instance tree to find a Humanoid on a character model.
function HitDetection.findHumanoidFromPart(hitPart: BasePart): Humanoid?
	local current: Instance? = hitPart
	while current do
		if current:IsA("Model") then
			local humanoid = current:FindFirstChildOfClass("Humanoid")
			if humanoid then
				return humanoid
			end
		end
		current = current.Parent
	end
	return nil
end

return HitDetection
