--!strict
omniwm.keymap.set("Control+B", omniwm.act.openApp("com.brave.Browser"), { label = "Open Brave Browser" })
omniwm.keymap.set("Control+T", omniwm.act.openApp("com.superlogical.rex"), { label = "Open Rex" })

-- Default catch-all: unmatched apps float on workspace 1 (more specific appRules take precedence)
omniwm.rule({
    id = "D2E4B5C6-F708-431A-A495-A0B1C2D3E4F5",
    titleRegex = ".*",
    layout = "float",
    assignToWorkspace = "1",
})
