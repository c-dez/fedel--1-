extends Node


# rock trow
@export var rock_attack_cost: float = 20

# Componente de gestión de ataques para el jugador.
# Permite lanzar ataques simples y triples según el estado de la armadura y la carga disponible.
# Utiliza el sistema de estado (PlayerStateMachine) para verificar el estado de la armadura y lanzar proyectiles.


@onready var sm: PlayerStateMachine = get_parent()
@onready var muzzle: Node3D = owner.get_node('Muzzle')
# @onready var fireball: PackedScene = preload('res://projectiles/fireball/fireball.tscn')
@onready var shield_component: Node3D = owner.get_node('ShieldComponent')
#BaseProjectile
@onready var base: PackedScene = preload('res://projectiles/base_projectile/base_projectile.tscn')
# GravityOrb
@onready var orb: PackedScene = preload('res://projectiles/gravity_orb/GravityOrb.tscn')
@onready var aguja:PackedScene = preload('res://projectiles/crystal_shard/CrystalShard.tscn')


func _process(_delta: float) -> void:
    if Input.is_action_just_pressed('lmb'):
        try_shoot_attack()

    if Input.is_action_just_pressed('rmb'):
        try_rock_attack()

func try_shoot_attack() -> void:
        if sm.shield_state == sm.SHIELD_STATE.overcharge:
            shoot_triple_attack()
        if sm.shield_state == sm.SHIELD_STATE.normal:
            shoot_attack()
    

func shoot_attack() -> void:
    var muzzle_forward := -muzzle.global_transform.basis.z
        # baseProjectile -------

    var f: BaseProjectile = base.instantiate()
        

    # f.collision_layer = 16
    # muzzle.add_child(f)
    # f.launch(muzzle_forward)
    # f.gravity = 0.

    # f.shooter = self
    var o :BaseProjectile= aguja.instantiate()
    muzzle.add_child(o)
    o.launch(muzzle_forward,false,owner)
   
func shoot_triple_attack() -> void:
    print('request attack shoot_triple_attack')

    
func try_rock_attack() -> void:
    if sm.shield_state != sm.SHIELD_STATE.overcharge:
        return

    if shield_component.charge < rock_attack_cost:
        return

    rock_attack()


func rock_attack() -> void:
    shield_component.charge -= rock_attack_cost
    print('request attack rock attack')

    # var l: BaseProjectile = base.instantiate()
    # var r: BaseProjectile = base.instantiate()

    var l: GravityOrb = orb.instantiate()
    var r: GravityOrb = orb.instantiate()


    var player_attacks_layer = 16
    l.collision_layer = player_attacks_layer
    r.collision_layer = player_attacks_layer

    %L_Muzzle.add_child(l)
    %R_Muzzle.add_child(r)
    l.launch(-%L_Muzzle.global_transform.basis.z, owner)
    r.launch(-%R_Muzzle.global_transform.basis.z, owner)
    pass
