extends Node3D

const STORY = [
["Возвращение","Коч возвращается в город. Доберись до центральной площади.",0,0], ["Старые знакомые","Поговори с жителем у жилого квартала.",90,90], ["Первый заработок","Выполни любую городскую активность.",-120,120], ["Следы прошлого","Найди старый гараж.",-392,255], ["Неожиданная встреча","Доберись до прибрежной дороги.",420,300], ["Долги города","Посети промзону.",-300,-300], ["Новая работа","Забери посылку в северной части.",75,430], ["Проверка доверия","Посети клинику.",372,355], ["Деловое предложение","Доберись до центра.",0,-45], ["Два пути","Переключи героя клавишей Left Alt.",5,10], ["Ночная поездка","Посети город ночью или вечером.",-180,-175], ["Сложный маршрут","Доберись до аэропортового района.",500,-420], ["Старая станция","Найди железнодорожный район.",-500,120], ["Береговая линия","Посети порт.",520,400], ["Подозрительная сделка","Вернись к центральной площади.",0,0], ["Предательство","Поговори с Голдой: переключи персонажа и доберись до центра.",0,0], ["Последний шанс","Выполни ещё две активности.",250,212], ["Последний выбор","Посети северную окраину.",-500,-500], ["Новый порядок","Вернись в центр города.",0,-45], ["Эпилог","Заверши любую активность и сохрани игру клавишей G.",0,0],
["Граница штата","Пересечь межштатную трассу и добраться до Пайн-Крик.",900,-500], ["Пыльный контракт","Встретиться с союзником на окраине Красного каньона.",1320,-420], ["Ограбление I: Золотой банк","Игровая головоломка и точка завершения в Нью-Коче.",1240,520], ["Побег через каньон","Доберись до отмеченной безопасной точки.",1320,-420], ["Ограбление II: Казино «Неон»","Условные испытания и игровая эвакуация.",1240,520], ["Тайна озёрного округа","Найди свидетеля у озера.",920,560], ["Ограбление III: Ночной экспресс","Реши задачу с символами на станции.",1180,455], ["Ограбление IV: Аукцион века","Командное испытание и сюжетный выбор.",1280,575], ["Последний выбор штата","Вернись в Коч-Сити и реши судьбу союза.",0,-45], ["Эпилог: Два берега","Посети Нью-Коч и заверши новую главу.",1240,520]
]
const ACTIVITIES = [["Уличные гонки","Пройди контрольную точку на скорости.",-150,-40,180],["Футбольная площадка","Мини-матч: доберись до площадки.",120,120,120],["Рыбалка","Отдохни у воды.",500,360,90],["Ралли","Испытай машину на загородной трассе.",-480,450,160],["Боулинг","Посети развлекательный центр.",180,-260,100],["Аркадный зал","Загляни в игровой зал.",250,212,90],["Бильярд","Посети клуб.",-220,-180,100],["Баскетбол","Посети площадку.",-120,120,110],["Паркур","Доберись до тренировочной зоны.",-360,-120,130],["Такси","Подойди к стоянке такси.",65,20,100],["Доставка","Забери заказ в городе.",-180,145,140],["Фотозадание","Найди красивый вид в парке.",360,360,100],["Коллекция","Найди коллекционный предмет.",-330,-390,120],["Парковка","Припаркуйся рядом с гаражом.",-392,255,110],["Дерби","Посети арену.",-420,-220,150],["Секретное место","Отыщи дальнюю точку на окраине.",570,-560,200]]
const BUSINESSES = [{"name":"Кафе «У Коча»","x":82,"z":-28,"cost":1800,"income":45},{"name":"Автомастерская","x":-385,"z":250,"cost":3200,"income":75},{"name":"Прибрежный отель","x":505,"z":345,"cost":5200,"income":120}]
const HEISTS = {"Ограбление I: Золотой банк":["СОЛНЦЕ","ВОЛНА","ЗВЕЗДА"],"Ограбление II: Казино «Неон»":["ЗВЕЗДА","ЛУНА","ВОЛНА"],"Ограбление III: Ночной экспресс":["ВОЛНА","СОЛНЦЕ","ЛУНА"],"Ограбление IV: Аукцион века":["ЛУНА","ЗВЕЗДА","СОЛНЦЕ"]}
var player: CharacterBody3D
var camera: Camera3D
var hud: Label
var panel: PanelContainer
var story_index := 0
var cash := 2500
var wanted := 0
var active_character := "КОЧ"
var activity_done := []
var business_owned := [false,false,false]
var business_level := [1,1,1]
var vehicle_mode := "Пешком"
var current_heist := ""
var heist_step := 0
var heist_order := []
var marker_nodes := []
var day_clock := 0.0
var speed := 8.0
var look_sensitivity := 0.0025
var is_paused := false

func _ready():
    _setup_input(); _build_world(); _build_player(); _build_ui(); _load_game(); _refresh_hud()
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _setup_input():
    var actions = {"forward":[KEY_W,KEY_UP],"back":[KEY_S,KEY_DOWN],"left":[KEY_A,KEY_LEFT],"right":[KEY_D,KEY_RIGHT],"jump":[KEY_SPACE],"interact":[KEY_E],"switch":[KEY_ALT],"save":[KEY_G],"pause":[KEY_ESCAPE],"run":[KEY_SHIFT]}
    for action in actions:
        if not InputMap.has_action(action): InputMap.add_action(action)
        for key in actions[action]:
            var ev=InputEventKey.new(); ev.physical_keycode=key; InputMap.action_add_event(action,ev)

func _mat(color: Color, rough := 0.85) -> StandardMaterial3D:
    var m=StandardMaterial3D.new(); m.albedo_color=color; m.roughness=rough; return m

func _box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, name := "Prop") -> MeshInstance3D:
    var n=MeshInstance3D.new(); var mesh=BoxMesh.new(); mesh.size=size; n.mesh=mesh; n.position=pos; n.material_override=_mat(color); n.name=name; parent.add_child(n); return n

func _build_world():
    var env=WorldEnvironment.new(); var e=Environment.new(); e.background_mode=Environment.BG_SKY; e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color=Color(0.55,0.62,0.72); e.ambient_light_energy=0.8; env.environment=e; add_child(env)
    var sun=DirectionalLight3D.new(); sun.rotation_degrees=Vector3(-52,-30,0); sun.light_energy=1.2; sun.shadow_enabled=true; add_child(sun)
    _box(self,Vector3(0,-0.6,0),Vector3(3200,1,3200),Color(0.16,0.24,0.18),"Ground")
    # Roads and district grid
    for z in range(-1400,1500,120): _box(self,Vector3(0,0,z),Vector3(3200,0.12,18),Color(0.09,0.1,0.12),"Road")
    for x in range(-1400,1500,120): _box(self,Vector3(x,0,0),Vector3(18,0.12,3200),Color(0.09,0.1,0.12),"Road")
    var rng=RandomNumberGenerator.new(); rng.seed=566
    for x in range(-1350,1400,90):
        for z in range(-1350,1400,90):
            if abs(x)%120<24 or abs(z)%120<24: continue
            var h=rng.randf_range(12,65); var w=rng.randf_range(22,52)
            _box(self,Vector3(x,h/2,z),Vector3(w,h,w),Color.from_hsv(rng.randf_range(0.52,0.62),rng.randf_range(0.12,0.28),rng.randf_range(0.22,0.42)),"Building")
    _box(self,Vector3(0,22,-45),Vector3(38,44,38),Color(0.25,0.32,0.42),"KOCH_TOWER")
    _box(self,Vector3(82,5,-28),Vector3(24,10,20),Color(0.55,0.29,0.12),"Cafe")
    _box(self,Vector3(-385,7,250),Vector3(30,14,24),Color(0.18,0.34,0.48),"Workshop")
    _box(self,Vector3(505,18,345),Vector3(40,36,32),Color(0.18,0.43,0.34),"Hotel")
    _box(self,Vector3(-30,7,20),Vector3(24,14,24),Color(0.18,0.22,0.32),"KOCH_GROUP_OFFICE")
    # Import and place original assets when available.
    _place_model("res://assets/eclipse_tower.glb",Vector3(180,0,180),Vector3(1,1,1))
    _place_model("res://assets/burger_restaurant.glb",Vector3(82,0,-28),Vector3(1,1,1))
    _place_model("res://assets/casa_do_ryder_re-work.glb",Vector3(-392,0,255),Vector3(1,1,1))
    _place_model("res://assets/1979_chevrolet_camaro_z28.glb",Vector3(18,0,15),Vector3(0.7,0.7,0.7))
    _place_model("res://assets/1992_jeep_cherokee.glb",Vector3(30,0,15),Vector3(0.8,0.8,0.8))
    _place_model("res://assets/2003_sterling_a9500.glb",Vector3(-40,0,30),Vector3(0.5,0.5,0.5))
    _place_model("res://assets/honda_sonic150r.glb",Vector3(40,0,15),Vector3(0.8,0.8,0.8))
    _place_model("res://assets/roadman01_01_psx_rigged_lowpoly.glb",Vector3(4,0,8),Vector3(1,1,1))
    _place_model("res://assets/cj_animated_gta_character_rigged_game_ready.glb",Vector3(9,0,8),Vector3(1,1,1))
    for i in STORY.size(): _add_marker(Vector3(STORY[i][2],0.2,STORY[i][3]),Color(1,0.68,0.2) if i in [22,24,26,27] else Color(0.2,0.72,1),"story_%d"%i)
    for i in ACTIVITIES.size(): _add_marker(Vector3(ACTIVITIES[i][2],0.2,ACTIVITIES[i][3]),Color(0.2,1,0.65),"activity_%d"%i)
    for b in BUSINESSES: _add_marker(Vector3(b.x,0.25,b.z),Color(1,0.8,0.25),"business")

func _place_model(path:String,pos:Vector3,scale_v:Vector3):
    if ResourceLoader.exists(path):
        var packed=load(path)
        if packed is PackedScene:
            var inst=packed.instantiate(); inst.position=pos; inst.scale=scale_v; add_child(inst)

func _add_marker(pos:Vector3,color:Color,n:String):
    var root=Node3D.new(); root.position=pos; root.name=n; add_child(root)
    var mesh=MeshInstance3D.new(); var cyl=CylinderMesh.new(); cyl.top_radius=2.2; cyl.bottom_radius=2.2; cyl.height=0.25; mesh.mesh=cyl; mesh.material_override=_mat(color); root.add_child(mesh)
    var light=OmniLight3D.new(); light.light_color=color; light.light_energy=0.6; light.omni_range=7; light.position.y=2; root.add_child(light); marker_nodes.append(root)

func _build_player():
    player=CharacterBody3D.new(); player.position=Vector3(0,2,12); add_child(player)
    var col=CollisionShape3D.new(); var shape=CapsuleShape3D.new(); shape.height=2; shape.radius=0.42; col.shape=shape; col.position.y=1; player.add_child(col)
    var body=MeshInstance3D.new(); var capsule=CapsuleMesh.new(); capsule.height=2; capsule.radius=0.42; body.mesh=capsule; body.position.y=1; body.material_override=_mat(Color(0.12,0.55,0.82)); player.add_child(body)
    camera=Camera3D.new(); camera.position=Vector3(0,2.1,5.5); camera.rotation_degrees.x=-12; player.add_child(camera); camera.current=true

func _build_ui():
    var layer=CanvasLayer.new(); add_child(layer)
    hud=Label.new(); hud.position=Vector2(20,18); hud.add_theme_font_size_override("font_size",18); hud.add_theme_color_override("font_color",Color.WHITE); layer.add_child(hud)
    var help=Label.new(); help.text="WASD — движение  |  Shift — бег  |  E — взаимодействие  |  Alt — КОЧ/ГОЛДА  |  G — сохранить  |  Esc — меню"; help.position=Vector2(20,680); help.add_theme_font_size_override("font_size",14); layer.add_child(help)
    panel=PanelContainer.new(); panel.position=Vector2(300,120); panel.size=Vector2(680,480); panel.visible=false; layer.add_child(panel)

func _refresh_hud():
    var m=STORY[story_index] if story_index<STORY.size() else ["Сюжет завершён","Исследуй город и выполняй активности.",0,0]
    hud.text="КОЧ-СИТИ 5.6.6\nПерсонаж: %s   Транспорт: %s\nДеньги: %d ₭   Розыск: %d\nЗАДАНИЕ %d/%d: %s\n%s\nАктивности: %d/%d"%[active_character,vehicle_mode,cash,wanted,mini(story_index+1,STORY.size()),STORY.size(),m[0],m[1],activity_done.size(),ACTIVITIES.size()]

func _physics_process(delta):
    if is_paused: return
    day_clock+=delta
    var input=Vector2(Input.get_action_strength("right")-Input.get_action_strength("left"),Input.get_action_strength("back")-Input.get_action_strength("forward")).normalized()
    var basis=camera.global_transform.basis; var dir=(basis.x*input.x + -basis.z*input.y); dir.y=0; dir=dir.normalized()
    var move_speed=speed*(1.55 if Input.is_action_pressed("run") else 1.0)
    player.velocity.x=dir.x*move_speed; player.velocity.z=dir.z*move_speed
    if not player.is_on_floor(): player.velocity.y-=22*delta
    elif Input.is_action_just_pressed("jump"): player.velocity.y=7
    player.move_and_slide()
    if Input.is_action_just_pressed("interact"): _interact()
    if Input.is_action_just_pressed("switch"): active_character="ГОЛДА" if active_character=="КОЧ" else "КОЧ"; _refresh_hud()
    if Input.is_action_just_pressed("save"): _save_game()
    if Input.is_action_just_pressed("pause"): _toggle_menu()
    for node in marker_nodes: node.rotation.y+=delta*0.55

func _unhandled_input(event):
    if event is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED and not is_paused:
        player.rotate_y(-event.relative.x*look_sensitivity)
        camera.rotate_x(-event.relative.y*look_sensitivity); camera.rotation.x=clamp(camera.rotation.x,-1.15,0.35)
    if event is InputEventMouseButton and event.pressed and is_paused: Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func _interact():
    var here=Vector2(player.position.x,player.position.z)
    if Vector2(here.x+30,here.y-20).length()<12: _show_business(); return
    for i in ACTIVITIES.size():
        var a=ACTIVITIES[i]; if i not in activity_done and here.distance_to(Vector2(a[2],a[3]))<13:
            activity_done.append(i); cash+=a[4]; _advance_story_if_activity(); _refresh_hud(); _message("Активность выполнена: %s  +%d ₭"%[a[0],a[4]]); return
    if story_index<STORY.size():
        var m=STORY[story_index]
        if here.distance_to(Vector2(m[2],m[3]))<20:
            if m[0].begins_with("Ограбление"): _start_heist(m[0])
            else: story_index+=1; cash+=100; _refresh_hud(); _message("Сюжетное задание выполнено! +100 ₭"); return
    if here.distance_to(Vector2(0,0))<18: vehicle_mode="Автомобиль"; _message("Сел в автомобиль. Для выхода нажми E ещё раз."); return
    if vehicle_mode!="Пешком": vehicle_mode="Пешком"; _message("Ты вышел из транспорта.")

func _advance_story_if_activity():
    if story_index<STORY.size() and STORY[story_index][0] in ["Первый заработок","Последний шанс"]: story_index+=1

func _start_heist(title:String):
    current_heist=title; heist_order=HEISTS.get(title,["СОЛНЦЕ","ВОЛНА","ЗВЕЗДА"]); heist_step=0
    _show_choices("СЮЖЕТНАЯ ОПЕРАЦИЯ: "+title,"Повтори последовательность символов. Это абстрактная игровая головоломка.", ["СОЛНЦЕ","ВОЛНА","ЗВЕЗДА","ЛУНА"])

func _show_choices(title:String,desc:String,choices:Array):
    var box=VBoxContainer.new(); box.add_theme_constant_override("separation",10)
    var heading=Label.new(); heading.text=title+"\n"+desc; heading.add_theme_font_size_override("font_size",20); box.add_child(heading)
    var row=HBoxContainer.new(); box.add_child(row)
    for c in choices:
        var b=Button.new(); b.text=c; b.custom_minimum_size=Vector2(130,52); b.pressed.connect(_pick_symbol.bind(c)); row.add_child(b)
    var close=Button.new(); close.text="Закрыть"; close.pressed.connect(func(): panel.visible=false); box.add_child(close)
    _set_panel(box)

func _pick_symbol(symbol:String):
    if current_heist=="": return
    if symbol!=heist_order[heist_step]: heist_step=0; _message("Неверная последовательность. Попробуй снова."); return
    heist_step+=1
    if heist_step>=heist_order.size(): current_heist=""; story_index+=1; cash+=500; panel.visible=false; _refresh_hud(); _message("Операция завершена! +500 ₭"); return
    _message("Верно! Этап %d/3"%[heist_step])

func _show_business():
    var box=VBoxContainer.new(); var title=Label.new(); title.text="ОФИС · KOCH GROUP — УПРАВЛЕНИЕ БИЗНЕСОМ"; title.add_theme_font_size_override("font_size",20); box.add_child(title)
    for i in BUSINESSES.size():
        var b=BUSINESSES[i]; var line=HBoxContainer.new(); var l=Label.new(); l.text="%s — %s"%[b.name,("Доход %d ₭/выплата · ур. %d"%[b.income*business_level[i],business_level[i]] if business_owned[i] else "Цена %d ₭"%b.cost)]; l.size_flags_horizontal=Control.SIZE_EXPAND_FILL; line.add_child(l)
        var act=Button.new(); act.text="Улучшить" if business_owned[i] else "Купить"; act.pressed.connect(_business_action.bind(i)); line.add_child(act); box.add_child(line)
    var close=Button.new(); close.text="Закрыть"; close.pressed.connect(func(): panel.visible=false); box.add_child(close); _set_panel(box)

func _business_action(i:int):
    var b=BUSINESSES[i]
    if not business_owned[i]:
        if cash<b.cost: _message("Не хватает жетонов."); return
        cash-=b.cost; business_owned[i]=true
    elif business_level[i]<3:
        var cost=int(b.cost*(0.45+0.2*business_level[i])); if cash<cost: _message("Не хватает жетонов."); return
        cash-=cost; business_level[i]+=1
    _save_game(); _show_business(); _refresh_hud()

func _toggle_menu():
    is_paused=not is_paused; panel.visible=is_paused
    if is_paused:
        var box=VBoxContainer.new(); var title=Label.new(); title.text="КОЧ-СИТИ · МЕНЮ ПАУЗЫ"; title.add_theme_font_size_override("font_size",24); box.add_child(title)
        var buttons=[["СЮЖЕТ И ЗАДАНИЯ",_show_journal],["АКТИВНОСТИ",_show_activities],["КАРТА",_show_map],["ОФИС / БИЗНЕС",_show_business],["СОХРАНИТЬ",_save_game],["ПРОДОЛЖИТЬ",_toggle_menu]]
        for item in buttons:
            var b=Button.new(); b.text=item[0]; b.custom_minimum_size=Vector2(400,46); b.pressed.connect(item[1]); box.add_child(b)
        _set_panel(box); Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
    else: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func _set_panel(content:Control):
    for child in panel.get_children(): child.queue_free()
    panel.add_child(content); panel.visible=true

func _show_journal():
    var box=VBoxContainer.new(); var title=Label.new(); title.text="СЮЖЕТ — 7 ГЛАВ / 30 ЗАДАНИЙ + КАМПАНИЯ ШТАТОВ"; box.add_child(title)
    var scroll=ScrollContainer.new(); scroll.custom_minimum_size=Vector2(620,340); box.add_child(scroll); var list=VBoxContainer.new(); scroll.add_child(list)
    for i in STORY.size():
        var l=Label.new(); l.text="%s%d. %s — %s"%[("✓ " if i<story_index else ("▶ " if i==story_index else "○ "),i+1,STORY[i][0],STORY[i][1])]; list.add_child(l)
    var close=Button.new(); close.text="Назад"; close.pressed.connect(_toggle_menu); box.add_child(close); _set_panel(box)

func _show_activities():
    var box=VBoxContainer.new(); var title=Label.new(); title.text="АКТИВНОСТИ ГОРОДА"; box.add_child(title)
    for i in ACTIVITIES.size():
        var a=ACTIVITIES[i]; var l=Label.new(); l.text="%s%d. %s — %s"%[("✓ " if i in activity_done else "○ "),i+1,a[0],a[1]]; box.add_child(l)
    var close=Button.new(); close.text="Назад"; close.pressed.connect(_toggle_menu); box.add_child(close); _set_panel(box)

func _show_map():
    var box=VBoxContainer.new(); var l=Label.new(); l.text="КАРТА КОЧ-СИТИ И ШТАТОВ\nТвоя позиция: X %.0f / Z %.0f\nЦентр: 0, -45 · Аэропорт: 500, -420 · Нью-Коч: 1240, 520\nЖилой район: 180, 180 · Порт: 520, 360"%[player.position.x,player.position.z]; box.add_child(l)
    var close=Button.new(); close.text="Назад"; close.pressed.connect(_toggle_menu); box.add_child(close); _set_panel(box)

func _message(msg:String):
    hud.text += "\n"+msg

func _save_game():
    var data={"story_index":story_index,"cash":cash,"wanted":wanted,"character":active_character,"position":[player.position.x,player.position.y,player.position.z],"activities":activity_done,"business_owned":business_owned,"business_level":business_level}
    var f=FileAccess.open("user://koch_city_save.json",FileAccess.WRITE); if f: f.store_string(JSON.stringify(data)); _message("Игра сохранена.")

func _load_game():
    if not FileAccess.file_exists("user://koch_city_save.json"): return
    var f=FileAccess.open("user://koch_city_save.json",FileAccess.READ); if not f: return
    var parsed=JSON.parse_string(f.get_as_text()); if typeof(parsed)!=TYPE_DICTIONARY: return
    story_index=clampi(int(parsed.get("story_index",0)),0,STORY.size()); cash=int(parsed.get("cash",cash)); wanted=int(parsed.get("wanted",0)); active_character=str(parsed.get("character","КОЧ")); activity_done=parsed.get("activities",[]); business_owned=parsed.get("business_owned",business_owned); business_level=parsed.get("business_level",business_level)
    var p=parsed.get("position",[0,2,12]); player.position=Vector3(float(p[0]),float(p[1]),float(p[2]))

func _process(delta):
    if not is_paused:
        var total=0
        for i in BUSINESSES.size():
            if business_owned[i]: total+=BUSINESSES[i].income*business_level[i]
        if total>0 and int(Time.get_ticks_msec()/90000.0)!=int((Time.get_ticks_msec()-int(delta*1000))/90000.0): cash+=total; _refresh_hud()
