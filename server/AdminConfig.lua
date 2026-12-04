-- Server-only settings. Clients cannot read ServerScriptService.
return {
	-- Add the numeric UserIds of trusted administrators.
	adminUserIds = {},
	-- The user who owns the experience is an admin automatically.
	allowCreator = true,
	-- Studio only: treat every test player as admin. Keep false when not testing.
	studioEveryoneIsAdmin = false,

	teams = { "Guards", "Inmates", "Testers" },
	items = { "TestKeycard", "TestFlashlight" },
	doorTag = "PA_TestDoor",

	rateBurst = 8,
	ratePerSecond = 3,
	maxLogs = 100,
}
