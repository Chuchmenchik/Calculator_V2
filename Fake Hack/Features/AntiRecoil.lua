-- The source specification exposes Anti Recoil as a toggle only.
-- Keep it isolated so a real weapon-specific implementation can be added
-- later without changing the Aimbot module.

local AntiRecoil = {}

function AntiRecoil.Init(context)
	context.UI:CreateToggle(context.UI.Pages.Combat, "Anti Recoil", "AntiRecoil", 17)
end

function AntiRecoil.Update(_context)
	-- Intentionally empty: the specification's original toggle had no
	-- client-side recoil manipulation.
end

return AntiRecoil
