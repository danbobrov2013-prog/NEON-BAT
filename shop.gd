class_name Shop
extends Control

signal closed

var current_tab := 0
var tabs: Array = []
var content: ScrollContainer
var body: VBoxContainer
var panel: PanelContainer
var coins_val: Label
var confirm: ConfirmationDialog
var preview_root: Node3D = null
var preview_mat: StandardMaterial3D = null
var preview_seam: Node3D = null
var preview_light: OmniLight3D = null
var preview_name: Label = null
var preview_desc: Label = null
var preview_stats: Label = null
var reveal_row: HBoxContainer = null
var last_pack: Array = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = UIX.theme()
	visible = false
	_build()
	Game.changed.connect(refresh_coins)
	get_viewport().size_changed.connect(func():
		if visible:
			_layout()
			_rebuild())


func _spacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c


func _narrow() -> bool:
	return get_viewport_rect().size.x < 800.0


func _insets() -> Vector2:
	var top := 12.0
	var bottom := 12.0
	var ws := DisplayServer.window_get_size()
	var sa := DisplayServer.get_display_safe_area()
	var vs := get_viewport_rect().size
	if ws.y > 0 and sa.size.y > 0 and vs.y > 0.0:
		var k := vs.y / float(ws.y)
		top = maxf(float(sa.position.y) * k, 12.0)
		bottom = maxf(float(ws.y - sa.position.y - sa.size.y) * k, 12.0)
	return Vector2(clampf(top, 12.0, 90.0), clampf(bottom, 12.0, 90.0))


func _build() -> void:
	var scrim := ColorRect.new()
	scrim.color = Color(0, 0, 0, 0.72)
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	scrim.gui_input.connect(func(e: InputEvent):
		if (e is InputEventMouseButton and e.pressed) or (e is InputEventScreenTouch and e.pressed):
			closed.emit())
	add_child(scrim)

	panel = PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(panel)
	var mg := MarginContainer.new()
	for m in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		mg.add_theme_constant_override(m, 14)
	panel.add_child(mg)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	mg.add_child(v)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	header.add_child(UIX.lbl("МАГАЗИН", 24, DB.P.text, true))
	header.add_child(_spacer())
	var cp := UIX.pill("coin", DB.P.amber)
	coins_val = cp.val
	coins_val.add_theme_font_size_override("font_size", 17)
	header.add_child(cp.box)
	var close_btn := UIX.btn("×", "ghost", 22)
	close_btn.custom_minimum_size = Vector2(48, 48)
	close_btn.pressed.connect(func(): closed.emit())
	header.add_child(close_btn)
	v.add_child(header)

	var tabrow := HBoxContainer.new()
	tabrow.add_theme_constant_override("separation", 8)
	var group := ButtonGroup.new()
	var titles := ["ПРОКАЧКА", "МЯЧИ", "КАРТЫ"]
	for i in 3:
		var b := UIX.btn(titles[i], "ghost", 15)
		b.toggle_mode = true
		b.button_group = group
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 52
		b.toggled.connect(func(on: bool):
			if on:
				_switch(i))
		tabs.append(b)
		tabrow.add_child(b)
	v.add_child(tabrow)

	content = ScrollContainer.new()
	content.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.custom_minimum_size = Vector2(0, 120)
	body = VBoxContainer.new()
	body.add_theme_constant_override("separation", 12)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(body)
	v.add_child(content)

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 10)
	var reset_btn := UIX.btn("Сброс", "danger", 13)
	reset_btn.custom_minimum_size = Vector2(0, 40)
	reset_btn.pressed.connect(func(): confirm.popup_centered())
	footer.add_child(reset_btn)
	var fh := UIX.lbl("Прогресс сохраняется автоматически", 12, DB.P.muted)
	fh.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fh.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fh.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	fh.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	footer.add_child(fh)
	v.add_child(footer)

	confirm = ConfirmationDialog.new()
	confirm.title = "Подтверждение"
	confirm.dialog_text = "Сбросить весь прогресс? Монеты, прокачка, мячи и карты будут удалены."
	confirm.theme = UIX.theme()
	add_child(confirm)
	confirm.get_ok_button().text = "Сбросить"
	confirm.get_cancel_button().text = "Отмена"
	confirm.confirmed.connect(func():
		Game.reset_all()
		Sfx.play("strike", -8)
		get_tree().call_group("hud", "toast", "Прогресс сброшен", DB.P.red)
		_rebuild())
	tabs[0].button_pressed = true
	_style_tabs()


func open(tab: int) -> void:
	visible = true
	current_tab = tab
	tabs[tab].button_pressed = true
	_style_tabs()
	_layout()
	_rebuild()
	refresh_coins()
	Sfx.play("click", -8)


func refresh_coins() -> void:
	coins_val.text = UIX.fmt(Game.coins)


func _style_tabs() -> void:
	for i in 3:
		var b: Button = tabs[i]
		if i == current_tab:
			b.add_theme_stylebox_override("normal", UIX.sb(Color("141D36"), Color("2BD9FF"), 10, 10, 10, 2))
			b.add_theme_color_override("font_color", DB.P.cyan)
		else:
			b.remove_theme_stylebox_override("normal")
			b.remove_theme_color_override("font_color")


func _switch(i: int) -> void:
	current_tab = i
	_style_tabs()
	_rebuild()
	Sfx.play("click", -10)


func _layout() -> void:
	var sz := get_viewport_rect().size
	var ins := _insets()
	panel.offset_left = 8
	panel.offset_right = -8
	panel.offset_top = ins.x
	panel.offset_bottom = -ins.y
	content.custom_minimum_size.y = maxf(120.0, sz.y - ins.x - ins.y - 250.0)


func _clear() -> void:
	preview_root = null
	preview_mat = null
	for c in body.get_children():
		body.remove_child(c)
		c.queue_free()


func _rebuild() -> void:
	var sp := content.scroll_vertical
	_clear()
	match current_tab:
		0: _build_upgrades()
		1: _build_balls()
		2: _build_cards()
	content.set_deferred("scroll_vertical", sp)


func _upg_effect(d: Dictionary) -> String:
	var lvl: int = Game.upg[d.id]
	var T := 17.2 / Game.pitch_speed()
	match d.id:
		"power":
			if lvl >= 10:
				return "Скорость мяча: %.1f м/с (максимум)" % (22.0 + lvl * 2.2)
			return "Скорость мяча: %.1f → %.1f м/с" % [22.0 + lvl * 2.2, 22.0 + (lvl + 1) * 2.2]
		"precision":
			if lvl >= 10:
				return "Идеальное окно: ±%d мс (максимум)" % int((0.030 + lvl * 0.0045) * T * 1000.0)
			return "Идеальное окно: ±%d → ±%d мс" % [int((0.030 + lvl * 0.0045) * T * 1000.0), int((0.030 + (lvl + 1) * 0.0045) * T * 1000.0)]
		"control":
			if lvl >= 10:
				return "Разброс угла: ±%.1f° (максимум)" % maxf(1.5, 7.0 * (1.0 - lvl * 0.075))
			return "Разброс угла: ±%.1f° → ±%.1f°" % [maxf(1.5, 7.0 * (1.0 - lvl * 0.075)), maxf(1.5, 7.0 * (1.0 - (lvl + 1) * 0.075))]
		"luck":
			if lvl >= 10:
				return "Шанс крита: %d%% (максимум)" % (5 + lvl * 4)
			return "Шанс крита: %d%% → %d%%" % [5 + lvl * 4, 5 + (lvl + 1) * 4]
	return ""


func _build_upgrades() -> void:
	var narrow := _narrow()
	for d in DB.UPGRADES:
		var lvl: int = Game.upg[d.id]
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", UIX.sb(Color("0E1526"), Color("26355A"), 12, 14, 12))
		var outer := VBoxContainer.new()
		outer.add_theme_constant_override("separation", 8)
		row.add_child(outer)

		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 12)
		top.add_child(UIX.icon(d.icon, d.color, 28))
		var nl := UIX.lbl(d.name, 18, DB.P.text, true)
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(nl)
		top.add_child(UIX.lbl("УР. %d/10" % lvl, 13, DB.P.muted, true))
		outer.add_child(top)

		var desc := UIX.lbl(d.desc, 13, DB.P.muted)
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		outer.add_child(desc)

		var pips := HBoxContainer.new()
		pips.add_theme_constant_override("separation", 4)
		for i in 10:
			var pr := ColorRect.new()
			pr.custom_minimum_size = Vector2(0, 8)
			pr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			pr.color = DB.P.acid if i < lvl else DB.P.line
			pips.add_child(pr)
		outer.add_child(pips)

		var eff := UIX.lbl(_upg_effect(d), 13, DB.P.cyan)
		eff.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		outer.add_child(eff)

		var buy: Button
		if lvl >= 10:
			buy = UIX.btn("МАКСИМУМ", "ghost", 15)
			buy.disabled = true
		else:
			var cost := Game.upg_cost(d.id)
			buy = UIX.btn("ПРОКАЧАТЬ · %s" % UIX.fmt(cost), "amber", 16)
			buy.disabled = Game.coins < cost
			buy.pressed.connect(func():
				if Game.buy_upgrade(d.id):
					Sfx.play("buy", -6)
					get_tree().call_group("hud", "toast", "Прокачано: " + d.name, d.color)
					_rebuild())
		buy.custom_minimum_size = Vector2(0, 52 if narrow else 46)
		outer.add_child(buy)
		body.add_child(row)


func _ball_stats(d: Dictionary) -> String:
	return "Скорость ×%.2f · Монеты ×%.1f · Отскок %d%%" % [d.speed, d.coins, int(d.bounce * 100.0)]


func _preview(d: Dictionary) -> void:
	if preview_mat == null or not is_instance_valid(preview_mat):
		return
	preview_mat.albedo_color = d.color
	preview_mat.metallic = d.metal
	if d.glow > 0.0:
		preview_mat.emission_enabled = true
		preview_mat.emission = d.color
		preview_mat.emission_energy_multiplier = d.glow * 0.6
	else:
		preview_mat.emission_enabled = false
	preview_seam.visible = d.get("seam", false)
	preview_light.light_color = d.trail
	preview_name.text = d.name
	preview_desc.text = d.desc
	preview_stats.text = _ball_stats(d)


func _build_balls() -> void:
	var narrow := _narrow()
	var header := VBoxContainer.new()
	header.add_theme_constant_override("separation", 8)

	var svc := SubViewportContainer.new()
	svc.stretch = true
	svc.custom_minimum_size = Vector2(150, 150)
	svc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var sv := SubViewport.new()
	sv.size = Vector2i(150, 150)
	sv.own_world_3d = true
	sv.transparent_bg = true
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.msaa_3d = Viewport.MSAA_2X
	svc.add_child(sv)
	preview_root = Node3D.new()
	sv.add_child(preview_root)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 0.35, 1.6)
	cam.fov = 38.0
	cam.current = true
	sv.add_child(cam)
	cam.look_at(Vector3.ZERO)
	var key := OmniLight3D.new()
	key.position = Vector3(1.5, 2, 1.5)
	key.light_energy = 2.2
	key.omni_range = 10.0
	sv.add_child(key)
	preview_light = OmniLight3D.new()
	preview_light.position = Vector3(-1.5, 0.6, -1)
	preview_light.light_energy = 1.6
	preview_light.omni_range = 10.0
	sv.add_child(preview_light)
	preview_mat = StandardMaterial3D.new()
	preview_mat.roughness = 0.5
	var sph := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.5
	sm.height = 1.0
	sph.mesh = sm
	sph.material_override = preview_mat
	preview_root.add_child(sph)
	preview_seam = Node3D.new()
	preview_root.add_child(preview_seam)
	var seam_mat := StandardMaterial3D.new()
	seam_mat.albedo_color = Color("E23B4E")
	for rot in [Vector3.ZERO, Vector3(PI / 2.0, 0, 0)]:
		var ti := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.467
		tm.outer_radius = 0.55
		ti.mesh = tm
		ti.material_override = seam_mat
		ti.rotation = rot
		preview_seam.add_child(ti)
	header.add_child(svc)

	preview_name = UIX.lbl("", 22, DB.P.text, true)
	preview_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	preview_desc = UIX.lbl("", 14, DB.P.muted)
	preview_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	preview_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	preview_stats = UIX.lbl("", 13, DB.P.cyan)
	preview_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	preview_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_child(preview_name)
	header.add_child(preview_desc)
	header.add_child(preview_stats)
	body.add_child(header)

	var grid := GridContainer.new()
	grid.columns = 2 if narrow else 3
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	for b in DB.BALLS:
		var owned: bool = b.id in Game.owned_balls
		var selected: bool = Game.ball_id == b.id
		var locked: bool = Game.level < b.lvl and not owned
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(140, 210)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		var border: Color = DB.P.acid if selected else DB.P.line
		card.add_theme_stylebox_override("panel", UIX.sb(Color("0E1526"), border, 12, 10, 12, 2 if selected else 1))
		if locked:
			card.modulate = Color(0.72, 0.72, 0.72, 1.0)
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 7)
		card.add_child(cv)
		var orb := Panel.new()
		orb.custom_minimum_size = Vector2(60, 60)
		orb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		orb.add_theme_stylebox_override("panel", UIX.sb(b.color, b.trail, 30, 0, 0, 2))
		cv.add_child(orb)
		var nl := UIX.lbl(b.name, 16, DB.P.text, true)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cv.add_child(nl)
		var sl := UIX.lbl("дальн. ×%.2f\nмонеты ×%.1f" % [b.speed, b.coins], 12, DB.P.muted)
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		cv.add_child(sl)
		var act: Button
		if selected:
			act = UIX.btn("В ИГРЕ", "acid", 14)
			act.disabled = true
		elif owned:
			act = UIX.btn("ВЫБРАТЬ", "ghost", 14)
			act.pressed.connect(func():
				Game.select_ball(b.id)
				Sfx.play("equip", -6)
				get_tree().call_group("hud", "toast", "Выбран мяч: " + b.name, b.color)
				_rebuild())
		elif locked:
			act = UIX.btn("С УР. %d" % b.lvl, "ghost", 14)
			act.disabled = true
		else:
			act = UIX.btn(UIX.fmt(b.price), "amber", 14)
			act.disabled = Game.coins < b.price
			act.pressed.connect(func():
				if Game.buy_ball(b.id):
					Sfx.play("buy", -6)
					get_tree().call_group("hud", "toast", "Новый мяч: " + b.name, b.color)
					_rebuild())
		act.custom_minimum_size = Vector2(0, 46)
		cv.add_child(act)
		card.mouse_entered.connect(func(): _preview(b))
		card.gui_input.connect(func(e: InputEvent):
			if e is InputEventScreenTouch and e.pressed:
				_preview(b))
		grid.add_child(card)
	body.add_child(grid)
	_preview(Game.ball_def())


func _card_view(id: String, count: int, eq: bool, small: bool = false) -> PanelContainer:
	var c := DB.card(id)
	var rc: Color = DB.RARITY[c.rarity].color
	var pc := PanelContainer.new()
	var msz := Vector2(140, 190)
	if small:
		msz = Vector2(104, 146)
	pc.custom_minimum_size = msz
	if not small:
		pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc.mouse_filter = Control.MOUSE_FILTER_STOP
	pc.add_theme_stylebox_override("panel", UIX.sb(Color("0E1526"), DB.P.acid if eq else rc, 12, 10, 9, 3 if eq else 2))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	pc.add_child(v)
	var top := HBoxContainer.new()
	top.add_child(UIX.lbl(DB.RARITY[c.rarity].name, 8 if small else 9, rc, true))
	top.add_child(_spacer())
	if count > 1:
		top.add_child(UIX.lbl("×%d" % count, 11, DB.P.muted))
	v.add_child(top)
	var ic := UIX.icon(c.icon, rc, 24 if small else 32)
	ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(ic)
	var nl := UIX.lbl(c.name, 11 if small else 14, DB.P.text, true)
	nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(nl)
	var dl := UIX.lbl(c.desc, 9 if small else 12, DB.P.muted)
	dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(dl)
	if eq:
		var el := UIX.lbl("В СЛОТЕ", 10, DB.P.acid, true)
		el.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(el)
	return pc


func _build_cards() -> void:
	var narrow := _narrow()
	var slots := HBoxContainer.new()
	slots.add_theme_constant_override("separation", 8)
	for i in 3:
		var slot := PanelContainer.new()
		slot.custom_minimum_size = Vector2(0, 62)
		slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if i < Game.equipped.size():
			var c := DB.card(Game.equipped[i])
			var rc: Color = DB.RARITY[c.rarity].color
			slot.add_theme_stylebox_override("panel", UIX.sb(Color("0E1526"), rc, 10, 8, 7, 2))
			var sv := VBoxContainer.new()
			var nl := UIX.lbl(c.name, 11, DB.P.text, true)
			nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			sv.add_child(nl)
			sv.add_child(UIX.lbl(DB.RARITY[c.rarity].name, 8, rc, true))
			slot.add_child(sv)
		else:
			slot.add_theme_stylebox_override("panel", UIX.sb(Color("0B1220"), Color("26355A"), 10, 8, 7))
			var el := UIX.lbl("СЛОТ %d" % (i + 1), 11, DB.P.muted)
			el.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			el.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			slot.add_child(el)
	body.add_child(slots)

	var pack := UIX.btn("НАБОР КАРТ · 150", "amber", 18)
	pack.custom_minimum_size = Vector2(0, 58)
	pack.disabled = Game.coins < 150
	pack.pressed.connect(_buy_pack)
	body.add_child(pack)
	var ph := UIX.lbl("3 случайные карты · дубликат = +40 монет", 12, DB.P.muted)
	ph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(ph)

	reveal_row = HBoxContainer.new()
	reveal_row.add_theme_constant_override("separation", 8)
	reveal_row.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_child(reveal_row)
	for r in last_pack:
		var cv := _card_view(r.id, int(Game.cards.get(r.id, 1)), Game.equipped.has(r.id), true)
		if r.dup:
			var badge := UIX.lbl("+40 · дубль", 9, DB.P.amber, true)
			badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			cv.get_child(0).add_child(badge)
		reveal_row.add_child(cv)

	var hint := UIX.lbl("Тап по карте — надеть или снять. Активны до 3 карт одновременно.", 12, DB.P.muted)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(hint)

	if Game.cards.is_empty():
		var empty := UIX.lbl("Пока пусто. Купи набор — карты усиливают удары, монеты и тайминг.", 14, DB.P.muted)
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.add_child(empty)
	else:
		var grid := GridContainer.new()
		grid.columns = 2 if narrow else 4
		grid.add_theme_constant_override("h_separation", 10)
		grid.add_theme_constant_override("v_separation", 10)
		for id in Game.cards.keys():
			var cv := _card_view(id, int(Game.cards[id]), Game.equipped.has(id))
			cv.gui_input.connect(func(e: InputEvent):
				if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventScreenTouch and e.pressed):
					if Game.toggle_equip(id):
						Sfx.play("equip", -6)
						_rebuild()
					else:
						Sfx.play("strike", -14)
						get_tree().call_group("hud", "toast", "Все 3 слота заняты — сними карту", DB.P.amber))
			grid.add_child(cv)
		body.add_child(grid)


func _buy_pack() -> void:
	var res := Game.buy_pack()
	if res.is_empty():
		return
	Sfx.play("buy", -6)
	last_pack = res
	var dup_count := 0
	for r in res:
		if r.dup:
			dup_count += 1
	if dup_count > 0:
		get_tree().call_group("hud", "toast", "Дубликаты: +%d монет" % (dup_count * 40), DB.P.amber)
	_rebuild()
	if reveal_row != null:
		var i := 0
		for node in reveal_row.get_children():
			var cv := node as Control
			if cv == null:
				continue
			cv.modulate.a = 0.0
			cv.scale = Vector2(0.6, 0.6)
			cv.pivot_offset = cv.custom_minimum_size * 0.5
			var tw := create_tween()
			tw.tween_interval(i * 0.15)
			tw.tween_property(cv, "modulate:a", 1.0, 0.2)
			tw.parallel().tween_property(cv, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			var pitch := 1.0 + i * 0.12
			tw.tween_callback(func(): Sfx.play("card", -8, pitch))
			i += 1


func _process(dt: float) -> void:
	if visible and preview_root != null and is_instance_valid(preview_root):
		preview_root.rotation.y += dt * 1.2