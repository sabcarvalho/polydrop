extends RigidBody2D
class_name Piece

@export var gravity_direction = Vector2(0,-1)
@export var gravity_strength = 980.0
@export var tipo_peca: String
@export var corrigir: bool = false


var esta_arrastando: bool = false
var offset: Vector2 = Vector2.ZERO
@onready var posicao_inicial_toque: Vector2 = self.position

const DISTANCIA_MINIMA: float = 30.0
var mouse: bool = false
var lancado: bool = false
var parado_ha_algum_tempo: float = 0.0
const TEMPO_PARA_CONGELAR: float = 0.2 
const LIMITE_VELOCIDADE: float = 1.0 
var offset_x = 0

var tween_dica: Tween
@onready var sprite: Sprite2D = $Sprite2D
@onready var effect: AudioStreamPlayer2D = %FallEffect
var ja_toquei_som_colisao: bool = false

@onready var recebeu_puxao: bool = false

func _integrate_forces(state):
	state.apply_central_force(gravity_direction * gravity_strength)

func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	# REGRAS DE IHC / BLOQUEIO:
	# Se a peça NÃO estiver congelada (ou seja, está voando/se movendo), 
	# ou se ela já estiver sendo arrastada, ignore qualquer nova tentativa de toque.
	if not freeze:
		return
		
	if (event is InputEventMouseButton or event is InputEventScreenTouch) and event.is_pressed():
		esta_arrastando = true
		
		# CORREÇÃO: Usamos event.position para AMBOS. 
		# No PC, InputEventMouseButton também possui a propriedade .position nativa!
		posicao_inicial_toque = event.position
		
		# ---- FEEDBACK DE TOQUE ----
		chacoalhar_peca()
		
		get_viewport().set_input_as_handled()

# FUNÇÃO QUE FAZ A ARTE DA PEÇA CHACOALHAR
func chacoalhar_peca() -> void:
	if not sprite:
		return
		
	# Criamos um Tween que vai fazer movimentos rápidos de vai e vem
	var tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	# Força do chacoalhão (quantos pixels ela vai se mover para os lados)
	var forca = 6.0 
	# Tempo de cada tremida (muito rápido!)
	var tempo_frame = 0.04 

	# Sequência de movimentos (Direita, Esquerda, Direita, Centro)
	tween.tween_property(sprite, "position", Vector2(forca, -forca), tempo_frame)
	tween.tween_property(sprite, "position", Vector2(-forca, forca), tempo_frame)
	tween.tween_property(sprite, "position", Vector2(forca / 2, 0), tempo_frame)
	tween.tween_property(sprite, "position", Vector2(-forca / 2, -forca / 2), tempo_frame)
	# Retorna exatamente para a posição original (Vector2.ZERO relativo ao pai)
	tween.tween_property(sprite, "position", Vector2.ZERO, tempo_frame)

func _physics_process(delta: float) -> void:
	if esta_arrastando:
		return
	if lancado:
		parado_ha_algum_tempo += delta
		if parado_ha_algum_tempo >= 1:
			lancado = false
			parado_ha_algum_tempo = 0.0
		return
	
	# get_colliding_bodies() devolve uma lista de coisas em que a peça está encostando
	var encostando_em_algo = get_colliding_bodies().size() > 0
	var velocidade_linear_baixa = linear_velocity.length() < LIMITE_VELOCIDADE
	var velocidade_angular_baixa = abs(angular_velocity) < 0.1
	

	# Verifica se a velocidade linear (movimento) e angular (rotação) estão quase paradas
	
	if abs(angular_velocity) > 1:
		if angular_velocity > 0:
			offset_x = -20
		else:
			offset_x = +20
	if encostando_em_algo and velocidade_linear_baixa and velocidade_angular_baixa:
		parado_ha_algum_tempo += delta
		if parado_ha_algum_tempo >= TEMPO_PARA_CONGELAR:
			var desloc = position - posicao_inicial_toque
			if corrigir and not freeze and desloc.length()>300 : 
				var mult = 0
				if gravity_direction.x != 0:
					mult = -1
				var offset_vector = Vector2(gravity_direction.y * offset_x, mult * offset_x)
				#print("offset: "+ str(offset_vector))
				#print("desloc: "+ str(desloc.length()))
				#print("posicao: "+ str(position))
				#print("posicao inicial toque: "+ str(posicao_inicial_toque))
				self.position += offset_vector
			freeze = true
			lancado = false
	else:
		# Se ela ainda estiver se movendo ou rolando, reseta o temporizador
		parado_ha_algum_tempo = 0.0
		
func _input(event):
	if not esta_arrastando:
		return

	# DETECTA QUANDO O JOGADOR SOLTA O MOUSE OU O DEDO
	if (event is InputEventMouseButton and not event.pressed) or (event is InputEventScreenTouch and not event.pressed):
		esta_arrastando = false
		if Global.efeitos_ligado:
			effect.play(0.8) 
		# CORREÇÃO DEFINITIVA: Passamos event.position de forma universal para o cálculo.
		# Isso elimina qualquer diferença de coordenadas globais que o navegador do PC cause.
		_detectar_direcao_do_puxao(event.position)

func _detectar_direcao_do_puxao(posicao_final: Vector2) -> void:
	recebeu_puxao = true
	var vetor_movimento: Vector2 = posicao_final - posicao_inicial_toque
	
	if vetor_movimento.length() < DISTANCIA_MINIMA:
		print("Toque muito curto, direção ignorada.")
		return
	
	var direcao_normalizada: Vector2 = vetor_movimento.normalized()
	if abs(direcao_normalizada.x) > abs(direcao_normalizada.y):
		if direcao_normalizada.x > 0: #direita
			gravity_direction = Vector2(1,0)
		else: #esq
			gravity_direction = Vector2(-1,0)
	else:
		if direcao_normalizada.y > 0: #baixo
			gravity_direction = Vector2(0,1)
		else: #cima
			gravity_direction = Vector2(0,-1)
	freeze = false
	lancado = true
	ja_toquei_som_colisao = false

func disappear():
	hide()
	set_process(false)
	set_physics_process(false)
	

func piscar_dica_inatividade() -> void:
	# Se a peça já estiver congelada (encaixada), não precisa de dica
	if freeze and position == posicao_inicial_toque: # ajuste conforme sua lógica
		return
		
	# Se o pulsar já estiver rodando, não cria outro por cima
	if tween_dica and tween_dica.is_running():
		return
		
	if not sprite:
		return
		
	# Criamos um Tween configurado em LOOP infinito
	tween_dica = create_tween().set_loops()
	tween_dica.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	# Passo 1: Diminui a opacidade da sprite para 40% em 1 segundo
	tween_dica.tween_property(sprite, "modulate:a", 0.4, 1.0)
	# Passo 2: Volta a opacidade para 100% em mais 1 segundo
	tween_dica.tween_property(sprite, "modulate:a", 1.0, 1.0)

func _on_area_2d_mouse_entered() -> void:
	mouse =true

func _on_area_2d_mouse_exited() -> void:
	mouse = false

func change_direction(new_direction):
	freeze = false
	lancado = true
	gravity_direction = new_direction


func _stop() -> void:
	if tween_dica:
		tween_dica.kill()
	sprite.modulate.a = 1.0


func _timeout() -> void:
	piscar_dica_inatividade()
	
