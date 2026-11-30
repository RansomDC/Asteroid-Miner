class_name EnginesLevel extends BaseShop

# Node Refs
@onready var exit                 = $Exit
@onready var medThrustUpgrade     = $MediumThrust
@onready var heavyThrustUpgrade   = $HeavyThrust
@onready var BrakesUPgrade        = $Brakes

# Props
var myProp : int = 0


func _ready():
	exit.ShopName = "Exit"
	
	medThrustUpgrade.upgrade_constructor(Enums.Upgrades.MED_ENGINES, 4, "res://Assets/Images/MediumThrust.png", "Medium Thrust (6)")
	heavyThrustUpgrade.upgrade_constructor(Enums.Upgrades.HEAVY_ENGINES, 6, "res://Assets/Images/HeavyThrust.png", "Heavy Thruster (8)")
	BrakesUPgrade.upgrade_constructor(Enums.Upgrades.BRAKES, 8, "res://Assets/Images/Brakes.png", "Brakes (4)")


func _on_exit_area_area_entered(area):
	if area.get_parent() is Player:
		send_leave_shop_request()
