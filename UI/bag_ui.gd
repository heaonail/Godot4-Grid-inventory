extends Control
class_name BagUI

@onready var bag_slot_container: GridContainer = $PanelContainer/MarginContainer/VBoxContainer/BagSlotContainer
@onready var hot_bar_container: HBoxContainer = $PanelContainer/MarginContainer/VBoxContainer/HotBarContainer
#用于存储bag_ui下，所有格子的按钮
@onready var bag_slots:Array=$PanelContainer/MarginContainer/VBoxContainer/HotBarContainer.get_children()+\
$PanelContainer/MarginContainer/VBoxContainer/BagSlotContainer.get_children()
#在语句的末尾加\反斜杠，代表下一行是当前语句的延续
#bag_lots数组中一定要是HotBarContainer在先+BagSlotContainer这样的话，HotBar在前，BagSlot在后

@onready var bag_inventory:Inventory=preload("uid://buq6k3osp3bas")
#背包库存资源变量，bag_ui就是读取这个bag_inventory数据中的物品
#暂时可加载player_inventory.tres
@onready var slot_item_scene:=preload("uid://dvk7t1ieg0drc")
#就是显示图片和堆叠数量的slot_item场景，可以实例化，然后显示图片和数量

func _ready() -> void:
	bag_update()
#背包更新核心函数，把库存数据（bag_inventory:player_inventor.tres）同步到UI格子上去，
#后续物品增减，切换都需要用到这个函数
func bag_update()->void:
	if bag_inventory.slots.size()!=bag_slots.size():return
	#好像明白了，inventory是数据，而bag_ui是界面，现在做的是让inventory在ui上显示出来
	#如果两边的数量对不上，那说明有bug了，直接退出
	for i in range(bag_slots.size()):
	#for i in bag_slots.size():
		var inventory_slots:Slot=bag_inventory.slots[i]
		#inventory没有itemData信息，但UI的slot却有时
		if !inventory_slots:
			if bag_slots[i].slot_button_slot_item:
				bag_slots[i].slot_button_slot_item.queue_free()
				bag_slots[i].slot_button_slot_item=null
				#将格子数据重置为null
			bag_slots[i].reset_color()
			continue
		#第一个if判断格子是否存在，不存在继续下一个
		#第二个if，inventory_slots对应格子如果是空的，但UI上对应的格子却有物品，则清除
		#inventory有Slot信息时，但没有ItemData信息时，即有格子没物品
		if !inventory_slots.item:
			if bag_slots[i].slot_button_slot_item:
				bag_slots[i].slot_button_slot_item.queue_free()
				bag_slots[i].slot_button_slot_item=null
			bag_slots[i].reset_color()
			continue
		#以上两个if运行结束，到这里，说明inventory中有slot也有itemdata，则显示
		#也就是既有格子slot也有物品itemdata
		var slot_item:SlotItem=bag_slots[i].slot_button_slot_item
		#获取当前UI格子里的物品显示节点，
		if !slot_item:#如果当前的UI格子里面没有物品显示
			slot_item=slot_item_scene.instantiate()
			bag_slots[i].insert_(slot_item)#把实例化的物品显示节点，插入到UI的背包格子里
		slot_item.slot_=inventory_slots
		#将inventory_slots也就是库存的slot数据赋值给UI的slot_item.slot
		#调用物品显示节点的更新函数，让它显示物品和数量，显示节点就是slot_item.tscn
		slot_item.slot_item_update()
		#SlotItem类中该函数可以调用Slot类型的变量初始化该SlotItem场景，并add_child()到UI上
		
func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and event.keycode==KEY_E:
			visible=!visible
