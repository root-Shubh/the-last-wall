## Small drawn icon for the HUD (SVTLW-117): a filled shape in a token colour. Each resource gets its own shape
## AND colour, so a resource is never told apart by colour alone. Also draws the thin accent rule under titles.
class_name UIGlyph
extends Control

enum Shape { DIAMOND, SQUARE, CIRCLE, TRIANGLE, HEXAGON, RULE }

var shape: Shape = Shape.DIAMOND
var tone: String = "accent"


static func make(shape_kind: Shape, tone_token: String, px: int = 12) -> UIGlyph:
	var glyph: UIGlyph = UIGlyph.new()
	glyph.shape = shape_kind
	glyph.tone = tone_token
	glyph.custom_minimum_size = Vector2(px, px)
	glyph.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return glyph


## A one-pixel accent rule, brightest in the middle, used as the divider under screen titles.
static func rule(width: int = 240) -> UIGlyph:
	var glyph: UIGlyph = make(Shape.RULE, "accent", 1)
	glyph.custom_minimum_size = Vector2(width, 3)
	glyph.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return glyph


func _draw() -> void:
	var c: Color = UITheme.color(tone)
	var r: Rect2 = Rect2(Vector2.ZERO, size)
	var mid: Vector2 = r.get_center()
	var half: float = minf(size.x, size.y) / 2.0
	match shape:
		Shape.DIAMOND:
			draw_colored_polygon(PackedVector2Array([mid + Vector2(0, -half), mid + Vector2(half, 0), mid + Vector2(0, half), mid + Vector2(-half, 0)]), c)
		Shape.SQUARE:
			draw_rect(Rect2(mid - Vector2(half, half) * 0.85, Vector2(half, half) * 1.7), c)
		Shape.CIRCLE:
			draw_circle(mid, half * 0.9, c)
		Shape.TRIANGLE:
			draw_colored_polygon(PackedVector2Array([mid + Vector2(0, -half), mid + Vector2(half, half * 0.8), mid + Vector2(-half, half * 0.8)]), c)
		Shape.HEXAGON:
			var pts: PackedVector2Array = PackedVector2Array()
			for i: int in 6:
				pts.append(mid + Vector2.from_angle(PI / 3.0 * i) * half)
			draw_colored_polygon(pts, c)
		Shape.RULE:
			var faint: Color = Color(c, 0.0)
			var steps: int = 24
			for i: int in steps:
				var t: float = float(i) / float(steps - 1)
				var weight: float = 1.0 - absf(t - 0.5) * 2.0
				var seg_w: float = size.x / steps
				draw_rect(Rect2(i * seg_w, 0.0, seg_w + 1.0, 2.0), faint.lerp(c, weight))
