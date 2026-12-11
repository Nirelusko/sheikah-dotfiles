-- Environmental variables (for reference https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/)
-- if you use UWSM, define your variables in ~/.config/uwsm/env
-- if you don't use UWSM, define your variables here (e.g. hl.env("QT_QPA_PLATFORM", "wayland"))

-- NVIDIA
 hl.env("GBM_BACKEND", "nvidia-drm")
 hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
 hl.env("LIBVA_DRIVER_NAME", "nvidia")
 hl.env("__GL_GSYNC_ALLOWED", "1")

 hl.env("QT_QPA_PLATFORM", "wayland")
 hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
 hl.env("MOZ_ENABLE_WAYLAND", "1")

-- Restored from the deleted ~/.config/uwsm/env
-- Classic is the black/white bibata (Amber turned out orange at 24px).
-- extracted to ~/.local/share/icons from the cachyos bibata-cursor-theme
-- package, since sudo isnt available without a password prompt
 hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Classic")
 hl.env("HYPRCURSOR_SIZE", "24")
 hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
 hl.env("XCURSOR_SIZE", "24")
-- qt6ct so Kvantum theme (KvBrown) actually applies to qt apps
 hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
 hl.env("TERM", "xterm-kitty")

-- Steam / Proton stability: avoid overlay + fullscreen presentation deadlocks
 hl.env("STEAM_COMPAT_CONFIG", "disablenvapi,nontsync")
