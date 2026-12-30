extends Control


func _ready(): 
	hide() #hides minigame at start of game so it doesnt open when its not supposed to
	
	spacebar_icon.scale = Vector2(0.2, 0.2) #resting spacebar scale
	base_scale = spacebar_icon.scale


#Tells us that the minigame is finished when the requiremnets are met.
signal minigame_finished

#export puts the variable into the inspector so I dont have to adjust inside of the code
@export var key_presses: int = 10    #stores required amount of presses

var current_presses: int = 0 #Hpw many presses that have been pressed so far
var mg_is_active: bool = false  #Says the minigame is off right now - so you can turn it on later and cant press it outside of the minigame

#tween
var press_tween: Tween
var base_scale: Vector2

#saves a shortcut to the (THING) so it can be adjusted by other things later
@onready var number_counter: Label = $Label
@onready var spacebar_icon: TextureRect = $Spacebarkey
@onready var anim_player: AnimationPlayer = $AnimationPlayer

func start_minigame():
	current_presses = 0 #amount of current key presses (duh)
	mg_is_active = true #turns on the minigame
	number_counter.text = str(current_presses) + "/" + str (key_presses) #displays key presses
	show()
	anim_player.play("idle") #starts idle animation

func _input(event):
	if not mg_is_active: #if the minigame is not active then ignore
		return
	
	
	if not event is InputEventKey:  #makes sure that input is a key and not mouse movement
		return
	if not event.pressed or event.echo: #if its being pressed (and not held) then the event is valid
		return
	
	#if space is pressed it adds 1 to the code and display
	if event.keycode == KEY_SPACE: 
		current_presses += 1 #tells code to add 1 to counter
		number_counter.text = str(current_presses) + "/" + str(key_presses) #displays 1 is being added to counter
		_play_press_anim()

	
		if current_presses >= key_presses: #if the current presses match the goal presses
			mg_is_active = false
			anim_player.play("RESET") #stops idle animation
			hide()
			minigame_finished.emit()

func _play_press_anim() -> void:
	if press_tween and press_tween.is_valid(): # press_tween is null (nothing has been created yet). Checking it first prevents Godot from trying to call .is_valid() on nothing.
		press_tween.kill() #If you mash the spacebar fast, the previous bounce hasn't finished yet. Calling .kill() cancels it immediately so two animations don't fight each other over the icon's size.
	press_tween = create_tween() #Spawns a brand-new Tween and saves its "remote control" inside press_tween so the next press can cancel it if needed.
	press_tween.tween_property(spacebar_icon, "scale", base_scale * 0.85, 0.05) #scales the size down and then right back up
	press_tween.tween_property(spacebar_icon, "scale", base_scale, 0.08)
