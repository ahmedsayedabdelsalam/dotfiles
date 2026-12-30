--!strict
omniwm.keymap.set("Control+B", omniwm.act.openApp("com.brave.Browser"), { label = "Open Brave Browser" })
omniwm.keymap.set("Control+T", omniwm.act.openApp("com.superlogical.rex"), { label = "Open Rex" })

-- Route unmatched apps to workspace 1 while letting floating apps stay in the active workspace
local keepInPlace: { [string]: boolean } = {
    -- Workspace 2 & 3 apps (routed by appRules in settings.luau)
    ["com.brave.Browser"] = true,
    ["com.superlogical.rex"] = true,
    ["com.mitchellh.ghostty"] = true,
    ["com.github.wez.wezterm"] = true,
    ["com.microsoft.VSCode"] = true,

    -- Floating apps (stay in active workspace)
    ["com.apple.finder"] = true,
    ["com.apple.mail"] = true,
    ["com.apple.iCal"] = true,
    ["com.apple.Passwords"] = true,
    ["com.apple.LocalAuthentication.UIAgent"] = true,
    ["com.apple.PasswordManagerBrowserExtensionHelper"] = true,
    ["com.toggl.daneel"] = true,
    ["com.1password.1password"] = true,
    ["com.barut.OmniWM"] = true,
}

omniwm.on("window.open", function(event)
    local bundleId = event.bundleId
    if not bundleId or keepInPlace[bundleId] then
        return
    end
    if event.workspaceName ~= "1" then
        omniwm.dispatch("window", "move-to-workspace", event.id, "1")
        omniwm.dispatch("workspace", "focus-name", "1")
    end
end)
