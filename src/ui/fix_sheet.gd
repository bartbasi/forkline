# Forkline. Copyright 2026 Play, Inc.
# Free software under the GNU GPL v3 with additional terms: see LICENSE and NOTICE.
class_name FixSheet
extends EditSheet
## "What to fix" (docs/design/CUSTOM_MAPS.md 5.1): one line for each problem of the play check, in the
## check's order. A tap on a line closes the list and asks the editor to show it: the tab it belongs
## to, its tiles marked, or its wave open.

signal chosen(index: int)

var rows: Array[TapRow] = []
var close_button: TapButton


func _init(lines: Array[String]) -> void:
	super("What to fix")
	for i: int in lines.size():
		var row: TapRow = TapRow.new()
		row.set_look(Palette.PANEL_RAISED, Palette.PANEL_EDGE, 3, 24)
		row.body.add_child(UiKit.label(lines[i], &"Label"))
		row.tapped.connect(func() -> void:
			request_close()
			chosen.emit(i))
		rows.append(row)
		body.add_child(row)
	close_button = UiKit.button("Close", &"PrimaryButton")
	close_button.tapped.connect(request_close)
	body.add_child(close_button)
