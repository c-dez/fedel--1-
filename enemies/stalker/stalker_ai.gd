extends CharacterBody3D


@export_group('Move')
@export var move_speed:= 6.
@export var rotation_speed := 8.

@export_group('Charge')
@export var charge_speed := 18.
@export var charge_duration := .5
@export var charge_cooldown := 2.
@export var charge_range := 7.

var is_charging := false
var charge_timer := 0.
var cooldown_timer := 0.
var charge_dir := Vector3.ZERO


