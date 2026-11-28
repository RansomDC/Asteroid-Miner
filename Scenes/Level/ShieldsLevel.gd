class_name ShieldsLevel extends BaseShop

# Node Refs
@onready var exit                 = $Exit
@onready var medShieldUpgrade     = $MediumShields
@onready var largeShieldUpgrade   = $LargeShields
@onready var MasterShieldUpgrade  = $MasterShields

func _ready():
	exit.ShopName = "Exit"
	
	medShieldUpgrade.upgrade_constructor(Enums.Upgrades.MED_SHIELD, 4, "res://Assets/Images/MediumShield.png", "Medium Shield (4)")
	largeShieldUpgrade.upgrade_constructor(Enums.Upgrades.HEAVY_SHIELD, 6, "res://Assets/Images/LargeShield.png", "Large Shield (6)")
	MasterShieldUpgrade.upgrade_constructor(Enums.Upgrades.MASTER_SHIELD, 8, "res://Assets/Images/MasterShield.png", "Master Shield (8)")

func _on_exit_area_area_entered(area):
	if area.get_parent() is Player:
		send_leave_shop_request()
