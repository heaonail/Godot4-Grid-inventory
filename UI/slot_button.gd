extends Button
class_name SlotButton

@onready var slot_back_ground: ColorRect = $SlotBackGround
@onready var center_container: CenterContainer = $SlotBackGround/CenterContainer

#存储当前格子里的物品显示节点（就是显示SlotItem类型，对应的slot_item节点）
var slot_button_slot_item:SlotItem

func _ready() -> void:
	reset_color()

func reset_color()->void:
	slot_back_ground.color=Color(0.5,0.5,0.5,0.8)

#把传进来的si物品，赋值给slot_button_slot_item,也就是当前格子变量，
#这一步就是记录了当前格子里的物品，它不再为null
func insert_(si:SlotItem)->void:
	slot_button_slot_item=si
	#有物品时改变当前格子颜色
	slot_back_ground.color=Color(0.7,0.7,0.7,0.8)
	#把物品显示节点（图标+数量）添加到center_container
	center_container.add_child(slot_button_slot_item)
