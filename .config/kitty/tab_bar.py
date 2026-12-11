from __future__ import annotations

# slate tab bar. active tab is a bronze plate like the bar islands,
# inactive ones sit flat on the dark bar with a dim divider between.
# colors are the same pile as kitty.conf / quickshell Theme.qml.
# titles are drawn by hand here because draw_title's template resets
# the bg, which would wash the plate color off the title cells.
# markers: diamond-dot on the active plate like a slate button lit up,
# empty circle on idle tabs. hylian glyphs would be nicer but that
# font maps its glyphs onto ascii a-s, so it cant go in typed text

from kitty.tab_bar import as_rgb, draw_tab_with_fade

bar_bg = as_rgb(0x1E1C18)
plate_bg = as_rgb(0xC89D54)
plate_fg = as_rgb(0x24221E)
idle_bg = as_rgb(0x2B2823)
idle_fg = as_rgb(0xB8B3A8)
active_elsewhere_fg = as_rgb(0xD8A94E)
attention_bg = as_rgb(0x4A2E1E)
attention_fg = as_rgb(0xFF9E2C)
divider_fg = as_rgb(0x8C6D3F)


def draw_tab(draw_data, screen, tab, before, max_tab_length, index, is_last, extra_data):
    try:
        if tab.needs_attention:
            bg, fg = attention_bg, attention_fg
        elif tab.is_active:
            bg, fg = plate_bg, plate_fg
        elif tab.has_activity_since_last_focus:
            bg, fg = idle_bg, active_elsewhere_fg
        else:
            bg, fg = idle_bg, idle_fg

        text = tab.title.split('\n')[0]
        if tab.needs_attention and draw_data.bell_on_tab:
            text = draw_data.bell_on_tab + text
        elif tab.has_activity_since_last_focus and not tab.is_active:
            text = draw_data.tab_activity_symbol + text
        elif tab.is_active:
            text = '◈ ' + text
        else:
            text = '○ ' + text

        # one cell breathing room each side of whatever fits
        room = max_tab_length - (screen.cursor.x - before) - 2
        if room > 0 and len(text) > room:
            text = text[:room - 1] + '…' if room > 1 else '…'

        screen.cursor.bg = bg
        screen.cursor.fg = fg
        # bold on the plate only, idle tabs stay regular weight
        screen.cursor.bold = bool(tab.is_active)
        screen.draw(' ' + text + ' ')
        end = screen.cursor.x

        screen.cursor.bold = screen.cursor.italic = False
        if not is_last:
            screen.cursor.bg = bar_bg
            screen.cursor.fg = divider_fg
            screen.draw('╎')
        screen.cursor.bg = 0
        screen.cursor.fg = 0
        return end
    except Exception:
        return draw_tab_with_fade(draw_data, screen, tab, before, max_tab_length, index, is_last, extra_data)
