extends CharacterBody2D
class_name Player

@onready var bag_ui: BagUI = $CanvasLayer/bag_ui

#玩家专属库存变量
@export var player_inventory:Inventory
#func _ready() -> void:
	#动态创建玩家的库存资源，只有在游戏运行的时候才有库存资源
	#player_inventory=Inventory.new()
	#无法在Godot引擎里编译代码的时候就看到，所以注释掉
	#用上边那个export，直接从tres文件拖过去

var is_bag_open:bool=false
#背包是否打开
#输入事件检测函数（Godot默认函数，检测玩家的键盘、鼠标等输入）
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory_key"):
		toggle_bag()

#背包切换逻辑函数
func toggle_bag():
	if is_bag_open==true:
		bag_ui.close_bag()
		is_bag_open=false
	elif is_bag_open==false:
		bag_ui.open_bag(player_inventory)
		is_bag_open=true
