-- Read-only checks of replicated objects in your own test place.
-- A clean result does not prove that a game is secure.
local SecurityScanner = {}

local EXPECTED = { Request = true, Response = true }

function SecurityScanner.scan(replicatedStorage, doors)
	local findings = {}
	for _, object in ipairs(replicatedStorage:GetDescendants()) do
		if object:IsA("RemoteEvent") or object:IsA("RemoteFunction") then
			local ours = object.Parent.Name == "PrisonAdminRemotes" and EXPECTED[object.Name]
			if not ours then
				table.insert(findings, "Review server validation: " .. object:GetFullName())
			end
		elseif object:IsA("ModuleScript") then
			table.insert(findings, "Client-readable module (no secrets): " .. object:GetFullName())
		end
	end
	for _, door in ipairs(doors) do
		if door:IsA("BasePart") and not door.Anchored then
			table.insert(findings, "Test door is not anchored: " .. door:GetFullName())
		end
	end
	return findings
end

return SecurityScanner
