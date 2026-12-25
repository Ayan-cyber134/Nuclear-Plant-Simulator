extends PanelContainer
class_name FacilityDirectory
signal terminal_requested(page: String)
var catalog: Array[Dictionary] = []
var list_box: VBoxContainer
var details: RichTextLabel

func _ready() -> void:
    catalog = FacilityCatalog.entries()
    custom_minimum_size = Vector2(680, 440)
    var layout := HBoxContainer.new()
    add_child(layout)
    var scroll := ScrollContainer.new()
    scroll.custom_minimum_size.x = 245
    layout.add_child(scroll)
    list_box = VBoxContainer.new()
    list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    scroll.add_child(list_box)
    var right := VBoxContainer.new()
    right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    layout.add_child(right)
    details = RichTextLabel.new()
    details.bbcode_enabled = true
    details.fit_content = true
    details.size_flags_vertical = Control.SIZE_EXPAND_FILL
    right.add_child(details)
    var open_terminal := Button.new()
    open_terminal.text = "OPEN RELATED TERMINAL"
    open_terminal.custom_minimum_size.y = 46
    open_terminal.pressed.connect(func():
        var selected := _selected_item()
        if not selected.is_empty():
            terminal_requested.emit(str(selected.terminal))
    )
    right.add_child(open_terminal)
    for item in catalog:
        var b := Button.new()
        b.text = str(item.name)
        b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        b.pressed.connect(_select.bind(item))
        list_box.add_child(b)
    if not catalog.is_empty():
        _select(catalog[0])

var current_item: Dictionary = {}\n\nfunc _selected_item() -> Dictionary:\n    return current_item\n\nfunc _select(item: Dictionary) -> void:\n    current_item = item
    details.text = "[b]%s[/b]\n%s\n\n[b]Zone[/b]\n%s\n\n[b]Areas and scenery[/b]\n• %s\n\n[b]Related terminal[/b]\n%s\n\n%s" % [
        item.name, item.description, item.zone, "\n• ".join(item.systems), item.terminal,
        "All descriptions refer to fictional game systems, not real plant instructions."
    ]
    for child in list_box.get_children():
        if child is Button:
            child.button_pressed = child.text == item.name
    terminal_requested.emit(str(item.terminal))
