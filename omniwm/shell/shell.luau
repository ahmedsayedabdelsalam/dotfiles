return {
    profiles = {
        default = {
            theme = "catppuccin",
            hiddenBar = {
                enabled = true,
            },
            workspaceBar = {
                position = "overlappingMenuBar",
                fullWidth = false,
                windowLevel = "popup",
                xOffset = 0,
                reserveLayoutSpace = true,
                height = 32,
                backgroundOpacity = 0,
                transparentBackground = false,
                showItemBackgrounds = false,
                solidBlackBackground = false,
                showAccentHighlights = true,
            },
            widgets = {
                ["status-item@vorssaint"] = {
                    bundleID = "com.vorssaint.utils",
                    display = "themed",
                    ordinal = 0.0,
                },
            },
            center = {},
            leading = {
                "apple-menu",
                "workspaces",
                "scratchpads",
            },
            trailing = {
                "notifications",
                "control-center",
                "system-stats",
            },
        },
    },
}
