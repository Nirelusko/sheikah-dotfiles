-- Look and feel configuration

hl.config({
    general = {
        gaps_in = 3,
        gaps_out = 8,
        border_size = 2,
        extend_border_grab_area = 10,
        resize_on_border = true,
        col = {
            active_border = {
                colors = { SLATEGOLD, SLATEBRONZE },
                angle = 45,
            },
            inactive_border = SLATEGRAY,
        },
    },
    group = {
        col = {
            border_active = SLATEGOLD,
            border_inactive = SLATEGRAY,
            border_locked_active = SLATEORANGE,
            border_locked_inactive = SLATEGRAY,
        },
        groupbar = {
            col = {
                active = SLATEGOLD,
                inactive = SLATEGRAY,
                locked_active = SLATEORANGE,
                locked_inactive = SLATEGRAY,
            },
        },
    },
    decoration = {
        dim_special = 0.3,
        rounding = 10,
        active_opacity = 0.90,
        inactive_opacity = 0.80,
        fullscreen_opacity = 1,
        blur = {
            size = 5,
            passes = 4,
            special = true,
        },
    },
})
