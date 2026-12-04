-- Renders teams. Changes are only requests; the server decides.
local TeamManagement = {}

function TeamManagement.render(ui, page, state, request)
	ui:addRow(page, "Current team: " .. state.currentTeam)
	if #state.teams == 0 then
		ui:addRow(page, "No configured teams exist in the Teams service.")
	end
	for _, name in ipairs(state.teams) do
		ui:addRow(page, "Join " .. name, function()
			request("changeTeam", { team = name })
		end)
	end
end

return TeamManagement
