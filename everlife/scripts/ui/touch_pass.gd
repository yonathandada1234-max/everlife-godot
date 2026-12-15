class_name TouchPass
extends RefCounted
## Makes a scrolling page follow a finger: a panel or button that "stops" a touch keeps it from the ScrollContainer
## around it, so dragging over it would not scroll. Call this on the content of every ScrollContainer.

static func apply(node: Node) -> void:
	if node is Control and node.mouse_filter == Control.MOUSE_FILTER_STOP:
		if not (node is ScrollContainer or node is Range or node is LineEdit or node is TextEdit):
			node.mouse_filter = Control.MOUSE_FILTER_PASS
	for c in node.get_children():
		apply(c)

## A ScrollContainer for one page: vertical only, touch scrolling over its content.
static func page(content: Control) -> ScrollContainer:
	var s := ScrollContainer.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL   # a scroll page gives its content the full width only if it asks
	s.add_child(content)
	apply(content)
	return s
