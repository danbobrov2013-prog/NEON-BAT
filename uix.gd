class_name UIX
extends RefCounted

const TX := Color(0.918, 0.949, 1.0)

class Icon extends Control:
	var shape := "circle"
	var col := Color.WHITE
	func _init(s: String, c: Color, sz: int = 22) -> void:
		shape = s
		col = c
		custom_minimum_size = Vector2(sz, sz)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var ctr := size * 0.5
		var r := minf(size.x, size.y) * 0.44
		match shape:
			"circle":
				draw_circle(ctr, r, col)
			"coin":
				draw_circle(ctr, r, col)
				draw_circle(ctr, r * 0.55, Color(0, 0, 0, 0.35))
			"eye":
				draw_circle(ctr, r, col)
				draw_circle(ctr, r * 0.6, Color("0E1526"))
				draw_circle(ctr, r * 0.28, col)
			"diamond":
				draw_colored_polygon(PackedVector2Array([ctr + Vector2(0, -r), ctr + Vector2(r * 0.8, 0), ctr + Vector2(0, r), ctr + Vector2(-r * 0.8, 0)]), col)
			"tri":
				draw_colored_polygon(PackedVector2Array([ctr + Vector2(0, -r), ctr + Vector2(r, r * 0.8), ctr + Vector2(-r, r * 0.8)]), col)
			"star":
				var pts := PackedVector2Array()
				for i in 10:
					var a := -PI / 2.0 + i * PI / 5.0
					var rr := r if i % 2 == 0 else r * 0.45
					pts.append(ctr + Vector2(cos(a), sin(a)) * rr)
				draw_colored_polygon(pts, col)
			"plus":
				draw_rect(Rect2(ctr - Vector2(r * 0.28, r), Vector2(r * 0.56, r * 2)), col)
				draw_rect(Rect2(ctr - Vector2(r, r * 0.28), Vector2(r * 2, r * 0.56)), col)
			"pct":
				draw_circle(ctr + Vector2(-r * 0.5, -r * 0.5), r * 0.34, col)
				draw_circle(ctr + Vector2(r * 0.5, r * 0.5), r * 0.34, col)
				draw_line(ctr + Vector2(r * 0.7, -r * 0.8), ctr + Vector2(-r * 0.7, r * 0.8), col, r * 0.24)
			"up":
				draw_colored_polygon(PackedVector2Array([ctr + Vector2(0, -r), ctr + Vector2(r * 0.8, r * 0.1), ctr + Vector2(-r * 0.8, r * 0.1)]), col)
				draw_rect(Rect2(ctr + Vector2(-r * 0.24, 0), Vector2(r * 0.48, r)), col)
			"down":
				draw_colored_polygon(PackedVector2Array([ctr + Vector2(0, r), ctr + Vector2(r * 0.8, -r * 0.1), ctr + Vector2(-r * 0.8, -r * 0.1)]), col)
				draw_rect(Rect2(ctr + Vector2(-r * 0.24, -r), Vector2(r * 0.48, r)), col)
			"bolt":
				draw_colored_polygon(PackedVector2Array([ctr + Vector2(r * 0.25, -r), ctr + Vector2(-r * 0.55, r * 0.15), ctr + Vector2(-r * 0.05, r * 0.15), ctr + Vector2(-r * 0.25, r), ctr + Vector2(r * 0.55, -r * 0.15), ctr + Vector2(r * 0.05, -r * 0.15)]), col)

static var _bold: FontVariation = null
static var _th: Theme = null

static func bold() -> FontVariation:
	if _bold == null:
		_bold = FontVariation.new()
		_bold.base_font = ThemeDB.fallback_font
		_bold.variation_embolden = 0.6
	return _bold

static func icon(s: String, c: Color, sz: int = 22) -> Icon:
	return Icon.new(s, c, sz)

static func sb(bg: Color, border: Color = Color.TRANSPARENT, corner: int = 10, cw: int = 14, ch: int = 10, bw: int = 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(corner)
	s.content_margin_left = cw
	s.content_margin_right = cw
	s.content_margin_top = ch
	s.content_margin_bottom = ch
	if border.a > 0.0:
		s.border_color = border
		s.set_border_width_all(bw)
	return s

static func lbl(text: String, size: int = 15, color: Color = TX, is_bold: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if is_bold:
		l.add_theme_font_override("font", bold())
	return l

static func btn(text: String, kind: String = "ghost", size: int = 15) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_font_override("font", bold())
	b.focus_mode = Control.FOCUS_NONE
	var n: StyleBoxFlat
	var h: StyleBoxFlat
	var p: StyleBoxFlat
	var fc: Color
	match kind:
		"primary":
			n = sb(Color("FF2E88"), Color("FF5CA8"), 12, 18, 12)
			h = sb(Color("FF5CA8"), Color("FF8FC2"), 12, 18, 12)
			p = sb(Color("D11A6C"), Color("FF5CA8"), 12, 18, 12)
			fc = Color(1, 1, 1)
		"acid":
			n = sb(Color("A6FF3D"), Color("C4FF7A"), 12, 18, 12)
			h = sb(Color("C4FF7A"), Color("E2FFB8"), 12, 18, 12)
			p = sb(Color("86DB22"), Color("A6FF3D"), 12, 18, 12)
			fc = Color("0A2405")
		"amber":
			n = sb(Color("FFB300"), Color("FFCB4D"), 12, 16, 10)
			h = sb(Color("FFCB4D"), Color("FFE08A"), 12, 16, 10)
			p = sb(Color("DB9400"), Color("FFB300"), 12, 16, 10)
			fc = Color("241A00")
		"danger":
			n = sb(Color(0, 0, 0, 0), Color("FF4757"), 10, 12, 8)
			h = sb(Color("FF4757", 0.15), Color("FF4757"), 10, 12, 8)
			p = sb(Color("FF4757", 0.3), Color("FF4757"), 10, 12, 8)
			fc = Color("FF4757")
		_:
			n = sb(Color("0E1526"), Color("26355A"), 10, 14, 10)
			h = sb(Color("141D36"), Color("2BD9FF"), 10, 14, 10)
			p = sb(Color("26355A"), Color("2BD9FF"), 10, 14, 10)
			fc = Color("EAF2FF")
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", p)
	var d: StyleBoxFlat = n.duplicate()
	d.bg_color.a *= 0.45
	d.border_color.a *= 0.45
	b.add_theme_stylebox_override("disabled", d)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_color_override("font_color", fc)
	b.add_theme_color_override("font_hover_color", fc)
	b.add_theme_color_override("font_pressed_color", fc)
	b.add_theme_color_override("font_disabled_color", Color(fc, 0.45))
	return b

static func pill(shape: String, ic: Color) -> Dictionary:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", sb(Color("0E1526"), Color("26355A"), 20, 12, 6))
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 7)
	var il := icon(shape, ic, 18)
	var vl := lbl("0", 15, TX, true)
	hb.add_child(il)
	hb.add_child(vl)
	pc.add_child(hb)
	return {"box": pc, "val": vl, "icon": il}

static func fmt(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	var c := 0
	for i in range(s.length() - 1, -1, -1):
		out = s[i] + out
		c += 1
		if c % 3 == 0 and i > 0:
			out = " " + out
	return ("-" if n < 0 else "") + out

static func theme() -> Theme:
	if _th != null:
		return _th
	var t := Theme.new()
	t.default_font = ThemeDB.fallback_font
	t.default_font_size = 15
	t.set_stylebox("normal", "Button", sb(Color("0E1526"), Color("26355A"), 10, 14, 10))
	t.set_stylebox("hover", "Button", sb(Color("141D36"), Color("2BD9FF"), 10, 14, 10))
	t.set_stylebox("pressed", "Button", sb(Color("26355A"), Color("2BD9FF"), 10, 14, 10))
	var bd := sb(Color("0E1526", 0.5), Color("26355A", 0.5), 10, 14, 10)
	t.set_stylebox("disabled", "Button", bd)
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", TX)
	t.set_color("font_hover_color", "Button", Color(1, 1, 1))
	t.set_color("font_pressed_color", "Button", Color(1, 1, 1))
	t.set_color("font_disabled_color", "Button", Color("8CA0C4", 0.5))
	t.set_color("font_color", "Label", TX)
	t.set_stylebox("panel", "PanelContainer", sb(Color("141D36"), Color("26355A"), 14, 14, 14))
	t.set_stylebox("background", "ProgressBar", sb(Color("070B18"), Color.TRANSPARENT, 6, 0, 3))
	t.set_stylebox("fill", "ProgressBar", sb(Color("A6FF3D"), Color.TRANSPARENT, 6, 0, 3))
	var track := sb(Color("0B1220"), Color.TRANSPARENT, 5, 5, 0)
	var grab := sb(Color("2BD9FF", 0.35), Color.TRANSPARENT, 5, 0, 0)
	var grab_h := sb(Color("2BD9FF", 0.75), Color.TRANSPARENT, 5, 0, 0)
	var grab_p := sb(Color("A6FF3D"), Color.TRANSPARENT, 5, 0, 0)
	for sc in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox("scroll", sc, track)
		t.set_stylebox("scroll_focus", sc, StyleBoxEmpty.new())
		t.set_stylebox("grabber", sc, grab)
		t.set_stylebox("grabber_highlight", sc, grab_h)
		t.set_stylebox("grabber_pressed", sc, grab_p)
	t.set_stylebox("panel", "ScrollContainer", StyleBoxEmpty.new())
	_th = t
	return t