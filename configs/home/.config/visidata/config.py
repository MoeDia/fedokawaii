# ~/.config/visidata/config.py — VisiData (vd, the Tables window) in the desktop's colours.
# Python: vd 3 reads it at start, in place of ~/.visidatarc (`vd --help` lists every option;
# `vd -b` tests this file without a screen).
#
# vd draws with curses: a colour is one of the terminal's by number (0-15, foot's palette)
# or by name (black … white = 0-7), so it follows the dark and light theme like the shell,
# bat and yazi — nothing per theme here. Its own defaults reach into the 256-colour cube
# (81, 215, 237 …), which neither palette has; each of those is set below to one of the
# desktop's own slots past the sixteen (foot.ini, docs/design-system.md §7): 19 edge2 (a rule
# between columns), 20 accent_text (a mark, a match, a key pressed: never words), 21 muted, 22 faint,
# 23 strong, 24 the menus' band under the row you are on, 25 the words on it (S233: one selection
# everywhere). Quiet as every text screen: no strip of another ink, no bold, no yellow; a heading
# strong, a status line muted. 'normal' alone is the terminal's own text on its own ground.

options.color_default = 'normal'                 # cells: text on the ground
options.color_default_hdr = '23'                 # column names: a heading's word, strong
options.color_bottom_hdr = '21'
options.color_current_row = '25 on 24'           # the row under the cursor: the band, as fzf's
options.color_current_col = '23'                 # the cursor's column: its cells strong
options.color_current_hdr = '25 on 24'           # the cursor's column name, on the band the same
options.color_column_sep = '19'                  # the rules between columns: edge2, as every rule
options.color_key_col = '23'                     # key columns (!): strong (their ║ says which)
options.color_hidden_col = '22'
options.color_selected_row = '23'                # selected rows (s, |): strong words, their mark (•) at the row's
options.color_note_row = '20'                    # … left edge in accent_text, as yazi's mark
options.color_note_type = '22'
options.color_edit_cell = 'underline 23'         # typing into a cell: strong, a rule under it (a field)
options.color_edit_unfocused = '21'
options.color_status = '21'                      # the status line: muted, on the ground
options.color_active_status = '21'               # … of the active window: the same quiet line
options.color_inactive_status = '22'
options.color_top_status = '21'
options.color_keystrokes = '20'                  # the keys you pressed, at the right: accent_text
options.color_longname_status = '22'             # … and the command's name, faint beside them
options.color_highlight_status = '23'
options.color_aggregator = '23'                  # the sum row (+)
options.color_code = '23'
options.color_longname_guide = '22'
options.color_guide_unwritten = '22'
options.color_graph_hidden = '22'
options.color_heading = '23'                     # a help sheet's heading, the sidebar's title
options.color_sidebar_title = '23'
options.color_keys = '20'                        # keys in the help
options.color_match = '20'                       # the letters matched in the command palette
options.color_change_pending = 'underline 23'
options.color_error = '23'                       # what went wrong: words, the strongest ink (accent_text is a mark's)
options.color_warning = '23'
options.color_working = '21'                     # a load still running (on the status bar)
options.color_menu = '21'                        # the menu bar (Alt+H)
options.color_menu_active = '25 on 24'           # … its item under the cursor, on the band as every menu's
options.color_menu_spec = '23'
options.color_menu_help = '22'
options.color_cmdpalette = '21'                  # the command palette (Space)
options.color_sidebar = '21'
options.plot_colors = '9 14 3 2 4 5 6 11 10'     # the graph's series (.)

# q on a sheet with unsaved changes asks first (Ctrl+S saves: the name's extension picks
# the format — .csv, .tsv, .json, .xlsx needs python3-openpyxl, which is not installed)
options.quitguard = True

# no message of the day fetched from visidata.org at each day's first start: vd stays offline
options.motd_url = ''
# …and none shown: without one, vd shows its own default, a link to its author's sponsors page (visidata/motd.py,
# vd.motd; VisiData 3.3, read 10 Dec 2026); nor its version line (main.py puts it first, this file is read after):
# the box of statuses a table opens with says only what it opened
VisiData.domotd = lambda vd: None
vd.statuses.clear()

# no menu line along the top ("VisiData 3.3 · Support VisiData"): Alt+H opens the menu all the same
options.disp_menu = False

# the row under the cursor carries the one selection arrow (S234.9: Sumi Icons Term U+FF011 in the accent, foot's slot 16,
# on the band, slot 24) in its first cell, the cell vd leaves blank before every column's text (disp_column_fill). vd has
# no option for a cursor mark (VisiData 3.3: docs.visidata.org/docs/customize/ and `vd --help`, read 10 Dec 2026), so it is
# drawn after the row, in drawRow (visidata/sheets.py; the sheet's own draw, run for every table, help and menu sheet).
_fk_draw_row = TableSheet.drawRow
def _fk_draw_row_arrow(self, scr, row, rowidx, ybase, *args, **kwargs):
    height = _fk_draw_row(self, scr, row, rowidx, ybase, *args, **kwargs)
    if rowidx == self.cursorRowIndex:
        clipdraw(scr, ybase, 0, '\U000FF011', colors.get_color('16 on 24'), literal=True)
    return height
TableSheet.drawRow = _fk_draw_row_arrow
