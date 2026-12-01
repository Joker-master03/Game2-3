extends Node3D

const QUESTIONS = [
    {
        "title": "第一關｜鏽霧工房",
        "intro": "鐵製齒輪碰上水和氧氣就容易生鏽。選出能隔開水氣、保護鐵器的方法，打開工房大門！",
        "prompt": "哪一種方法最適合防止腳踏車鏈條生鏽？",
        "answers": ["塗上一層油", "泡在水裡", "放在潮濕角落"],
        "correct": 0,
        "fact": "油膜能隔絕水和氧氣，減少鐵生鏽的機會。",
        "color": Color(0.44, 0.23, 0.13),
        "room": "RUST"
    },
    {
        "title": "第二關｜時間冰窖",
        "intro": "夢魔的食物倉庫快要變質了！選出合適的保存方式，讓食物安全又新鮮。",
        "prompt": "剩下的熟食要延長保存時間，哪一個做法最好？",
        "answers": ["放進冰箱冷藏", "放在桌上過夜", "放在陽光下"],
        "correct": 0,
        "fact": "低溫能減慢微生物生長；熟食仍要妥善加蓋並盡快冷藏。",
        "color": Color(0.14, 0.37, 0.55),
        "room": "FOOD"
    }
]

var stage := 0
var score := 0
var solved := [false, false]
var tries := [0, 0]
var answered := false
var finished := false
var root3d: Node3D
var hud: CanvasLayer
var status_label: Label
var score_label: Label
var question_label: Label
var feedback_label: Label
var buttons: Array[Button] = []
var scene_title: Label

func _ready() -> void:
    _build_world()
    _build_hud()
    _show_intro()

func _build_world() -> void:
    root3d = Node3D.new()
    add_child(root3d)
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.25, 0.27, 0.36)
    env.ambient_light_energy = 0.45
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world_env.environment = env
    root3d.add_child(world_env)
    var light := DirectionalLight3D.new()
    light.rotation_degrees = Vector3(-42, -28, 0)
    light.light_energy = 1.1
    root3d.add_child(light)
    _make_camera()
    _make_room()

func _make_camera() -> void:
    var cam := Camera3D.new()
    cam.position = Vector3(0, 4.6, 9.3)
    cam.rotation_degrees = Vector3(-20, 0, 0)
    cam.fov = 48
    root3d.add_child(cam)
    cam.current = true

func _mat(color: Color, roughness := 0.85, metallic := 0.0) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = roughness
    m.metallic = metallic
    return m

func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color, metal := 0.0) -> MeshInstance3D:
    var mesh := BoxMesh.new()
    mesh.size = size
    var inst := MeshInstance3D.new()
    inst.mesh = mesh
    inst.position = pos
    inst.material_override = _mat(color, 0.8, metal)
    parent.add_child(inst)
    return inst

func _make_room() -> void:
    var data: Dictionary = QUESTIONS[stage]
    var base_color: Color = data.color
    _box(root3d, Vector3(16, 0.4, 12), Vector3(0, -0.35, 0), Color(0.095, 0.09, 0.12))
    _box(root3d, Vector3(16, 8, 0.35), Vector3(0, 3.6, -5.5), base_color.darkened(0.3))
    _box(root3d, Vector3(0.35, 8, 12), Vector3(-8, 3.6, 0), base_color.darkened(0.4))
    _box(root3d, Vector3(0.35, 8, 12), Vector3(8, 3.6, 0), base_color.darkened(0.4))
    _box(root3d, Vector3(16, 0.35, 12), Vector3(0, 7.55, 0), Color(0.11, 0.1, 0.13))
    # Oversized pipes, beams, and a distant exit establish a whimsical, eerie scale.
    _box(root3d, Vector3(0.55, 0.55, 10), Vector3(-5.7, 5.9, 0), Color(0.13, 0.15, 0.17), 0.55)
    _box(root3d, Vector3(0.55, 0.55, 10), Vector3(5.9, 5.2, 0), Color(0.13, 0.15, 0.17), 0.55)
    _box(root3d, Vector3(2.2, 3.8, 0.55), Vector3(0, 1.7, -5.22), Color(0.07, 0.08, 0.11), 0.25)
    _box(root3d, Vector3(1.35, 2.7, 0.3), Vector3(0, 1.5, -4.85), Color(0.28, 0.18, 0.12), 0.35)
    _box(root3d, Vector3(0.16, 2.9, 0.16), Vector3(-0.57, 1.5, -4.62), Color(0.8, 0.58, 0.22), 0.55)
    _box(root3d, Vector3(0.16, 2.9, 0.16), Vector3(0.57, 1.5, -4.62), Color(0.8, 0.58, 0.22), 0.55)
    # Little raincoat dreamer, with a hood and glowing eyes.
    _box(root3d, Vector3(0.62, 1.25, 0.48), Vector3(-3.05, 0.82, 1.25), Color(0.82, 0.48, 0.12))
    _box(root3d, Vector3(0.5, 0.5, 0.45), Vector3(-3.05, 1.66, 1.25), Color(0.86, 0.72, 0.46))
    _box(root3d, Vector3(0.62, 0.18, 0.54), Vector3(-3.05, 1.94, 1.25), Color(0.92, 0.45, 0.08))
    for x in [-3.16, -2.94]:
        var eye := _box(root3d, Vector3(0.06, 0.06, 0.04), Vector3(x, 1.7, 1.0), Color(0.95, 0.87, 0.54), 0.1)
        eye.material_override.emission_enabled = true
        eye.material_override.emission = Color(0.8, 0.45, 0.1)
    # Room-specific props built from primitive meshes.
    if stage == 0:
        _box(root3d, Vector3(2.4, 0.22, 1.5), Vector3(3.15, 0.65, 0.55), Color(0.24, 0.16, 0.11))
        for i in range(3):
            var gear := MeshInstance3D.new()
            var cyl := CylinderMesh.new()
            cyl.top_radius = 0.53 - float(i) * 0.08
            cyl.bottom_radius = cyl.top_radius
            cyl.height = 0.16
            gear.mesh = cyl
            gear.position = Vector3(2.45 + i * 0.62, 1.05, 0.5)
            gear.rotation_degrees.x = 90
            gear.material_override = _mat(Color(0.45, 0.32, 0.19), 0.35, 0.8)
            root3d.add_child(gear)
        _box(root3d, Vector3(0.45, 1.8, 0.45), Vector3(4.45, 0.9, -0.25), Color(0.35, 0.12, 0.08), 0.65)
    else:
        _box(root3d, Vector3(2.7, 2.4, 1.9), Vector3(3.2, 1.25, 0.35), Color(0.53, 0.65, 0.68), 0.22)
        _box(root3d, Vector3(2.35, 0.13, 1.6), Vector3(3.2, 1.65, 0.32), Color(0.73, 0.86, 0.9), 0.35)
        for x in [2.65, 3.05, 3.45]:
            _box(root3d, Vector3(0.32, 0.32, 0.32), Vector3(x, 1.88, 0.1), Color(0.67, 0.27, 0.2))
        _box(root3d, Vector3(0.5, 1.8, 0.5), Vector3(-5, 0.9, -0.5), Color(0.2, 0.53, 0.36))

func _build_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    var panel := PanelContainer.new()
    panel.anchor_left = 0.025
    panel.anchor_top = 0.035
    panel.anchor_right = 0.975
    panel.anchor_bottom = 0.965
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.025, 0.035, 0.055, 0.91)
    style.border_color = Color(0.75, 0.57, 0.27, 0.8)
    style.set_border_width_all(2)
    style.set_corner_radius_all(18)
    style.content_margin_left = 28
    style.content_margin_right = 28
    style.content_margin_top = 20
    style.content_margin_bottom = 20
    panel.add_theme_stylebox_override("panel", style)
    hud.add_child(panel)
    var v := VBoxContainer.new()
    v.add_theme_constant_override("separation", 14)
    panel.add_child(v)
    var header := HBoxContainer.new()
    v.add_child(header)
    scene_title = Label.new()
    scene_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    scene_title.add_theme_font_size_override("font_size", 30)
    scene_title.add_theme_color_override("font_color", Color(0.96, 0.78, 0.43))
    header.add_child(scene_title)
    score_label = Label.new()
    score_label.add_theme_font_size_override("font_size", 24)
    score_label.add_theme_color_override("font_color", Color(0.75, 0.9, 0.87))
    header.add_child(score_label)
    status_label = Label.new()
    status_label.add_theme_font_size_override("font_size", 17)
    status_label.add_theme_color_override("font_color", Color(0.79, 0.84, 0.87))
    v.add_child(status_label)
    question_label = Label.new()
    question_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    question_label.custom_minimum_size.y = 105
    question_label.add_theme_font_size_override("font_size", 23)
    v.add_child(question_label)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 14)
    v.add_child(row)
    for i in range(3):
        var b := Button.new()
        b.custom_minimum_size = Vector2(0, 62)
        b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        b.add_theme_font_size_override("font_size", 18)
        b.pressed.connect(_on_answer.bind(i))
        row.add_child(b)
        buttons.append(b)
    feedback_label = Label.new()
    feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    feedback_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
    feedback_label.add_theme_font_size_override("font_size", 18)
    feedback_label.add_theme_color_override("font_color", Color(0.85, 0.88, 0.8))
    v.add_child(feedback_label)
    var bottom := HBoxContainer.new()
    bottom.alignment = BoxContainer.ALIGNMENT_END
    v.add_child(bottom)
    var action := Button.new()
    action.name = "ActionButton"
    action.custom_minimum_size = Vector2(235, 54)
    action.add_theme_font_size_override("font_size", 18)
    action.pressed.connect(_on_action)
    bottom.add_child(action)
    _set_action("開始冒險", true)

func _set_action(caption: String, visible: bool) -> void:
    var b := _find_action(hud)
    if b == null: return
    b.text = caption
    b.visible = visible
    b.disabled = false

func _find_action(n: Node) -> Button:
    if n is Button and n.name == "ActionButton": return n as Button
    for c in n.get_children():
        var got := _find_action(c)
        if got != null: return got
    return null

func _show_intro() -> void:
    var data: Dictionary = QUESTIONS[stage]
    scene_title.text = data.title
    score_label.text = "總分  %03d" % score
    status_label.text = "夢境探索  %d / 2　　鑰匙  %s　　%s" % [stage + 1, "🗝️" if solved[0] else "○", "🗝️" if solved[1] else "○"]
    question_label.text = data.intro
    for b in buttons: b.visible = false
    feedback_label.text = "觀察場景中的道具，想一想：什麼原因讓物品生鏽或食物變質？準備好就開始互動挑戰。"
    _set_action("開始互動挑戰", true)
    answered = false

func _start_challenge() -> void:
    var data: Dictionary = QUESTIONS[stage]
    question_label.text = data.prompt
    status_label.text = "互動單元　|　讀題後選擇正確方法，解題成功即可取得 KEY。"
    for i in range(3):
        buttons[i].text = data.answers[i]
        buttons[i].visible = true
        buttons[i].disabled = false
    feedback_label.text = "選一個答案吧！答錯也可以再想想，重新挑戰。"
    _set_action("", false)
    answered = false

func _on_answer(index: int) -> void:
    if answered or finished: return
    answered = true
    var data: Dictionary = QUESTIONS[stage]
    tries[stage] += 1
    for b in buttons: b.disabled = true
    if index == int(data.correct):
        solved[stage] = true
        var gained := 100 if tries[stage] == 1 else 70
        score += gained
        feedback_label.text = "答對了！取得 KEY 🗝️　+%d 分\n%s" % [gained, data.fact]
        score_label.text = "本關 +%d　總分 %03d" % [gained, score]
        status_label.text = "互動單元完成　|　鑰匙已取得：大門的鎖發出清脆聲響。"
        _set_action("進入下一個夢境" if stage == 0 else "查看進步成果", true)
    else:
        feedback_label.text = "這個方法效果不好，再想一想水氣、氧氣或微生物的影響。\n小提示：" + ("能形成保護層的方法比較有效。" if stage == 0 else "低溫能讓微生物生長慢下來。")
        status_label.text = "還差一點　|　再試一次，答對就能拿到 KEY。"
        _set_action("重新作答", true)
    answered = false if index != int(data.correct) else true

func _on_action() -> void:
    if finished:
        stage = 0
        score = 0
        solved = [false, false]
        tries = [0, 0]
        finished = false
        _rebuild_scene()
        return
    if not buttons[0].visible:
        _start_challenge()
    elif solved[stage]:
        if stage == 0:
            stage = 1
            _rebuild_scene()
        else:
            _show_results()
    else:
        _start_challenge()

func _rebuild_scene() -> void:
    root3d.queue_free()
    root3d = null
    _build_world()
    _show_intro()

func _show_results() -> void:
    finished = true
    for b in buttons: b.visible = false
    var first := "首次答對" if tries[0] == 1 else "經過 %d 次嘗試答對" % tries[0]
    var second := "首次答對" if tries[1] == 1 else "經過 %d 次嘗試答對" % tries[1]
    question_label.text = "兩把 KEY 都收集完成！夢魔的倉庫重新安全了。\n\n你的學習進步成果"
    status_label.text = "冒險完成　|　防鏽工房 + 食物冰窖"
    feedback_label.text = "總分：%d / 200　　通關：2 / 2\n防止生鏽：%s｜懂得油膜隔絕水氣。\n保存食物：%s｜知道低溫能減慢微生物生長。\n\n每答對一關可得 100 分；多次嘗試答對可得 70 分。" % [score, first, second]
    score_label.text = "最終得分  %03d" % score
    _set_action("再玩一次", true)

