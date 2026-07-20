local Settings = {}

function Settings.Init(context)
	local page = context.UI.Pages.Settings
	context.UI:CreateHeader(page, "Interface", 1)
	context.UI:CreateButton(page, "Menu key: RightControl (fixed)", 2)

	local close = context.UI:CreateButton(page, "Close menu", 3)
	close.Activated:Connect(function()
		context.UI:Close()
	end)
end

return Settings
