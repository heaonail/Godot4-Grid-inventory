extends Button
class_name SlotButton

signal mouse_button_left_press
signal mouse_button_right_press

@onready var slot_back_ground: ColorRect = $SlotBackGround
@onready var center_container: CenterContainer = $SlotBackGround/CenterContainer

#存储当前格子关联的inventory，和bag_ui传入的inventory一样
#不同player有不同的inventory，取出和放入的时候可以区分开来，不会彼此干扰
var slot_inventory:Inventory

#当前格子对应的inventory索引，比如第0个，第1个……和inventory中slots一一对应
var slot_index:int

#存储当前格子里的物品显示节点（就是显示SlotItem类型，对应的slot_item节点）
var slot_button_slot_item:SlotItem

func _ready() -> void:
	#设置按钮可以响应的鼠标按键（左键+右键），避免只响应左键或右键
	button_mask=MOUSE_BUTTON_MASK_LEFT | MOUSE_BUTTON_MASK_RIGHT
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
	
	#容错判断，如果当前物品没有对应的格子数据也就是slot_(为null),直接返回，避免报错
	#防止出现“物品显示节点存在，但没有库存数据的情况”，导致调用insert_slot报错
	if !slot_button_slot_item.slot_:
		return
	#调用inventory.insert_slot(),同步插入物品到inventory
	slot_inventory.insert_slot(slot_index,slot_button_slot_item.slot_)


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
			mouse_button_left_press.emit()
		elif event.button_index==MOUSE_BUTTON_RIGHT and event.pressed:
			mouse_button_right_press.emit()

#抓取物品函数，核心函数，被bag_ui调用，取出当前格子的物品
func take_item()->SlotItem:
	#把当前格子里的物品显示节点SlotItem赋值给临时变量take_item,记录抓取的物品
	var take_item_=slot_button_slot_item
	#告诉inventory物品被拿走了，需要清空对应格子的内容
	slot_inventory.remove_slot(slot_button_slot_item.slot_)
	#remove_slot()逻辑，如果需要移除，那么就说明当前格子的内容不为null，也就是
	#slot_button_slot_item：ItemSlot不为null，它不为null，也就是它必然有一个
	#存储当前物品的对应的格子数据，也就是它必然有一个放ItemSlot数据的格子，即.slot_
	
	#既然已经被抓取了，那么就要清空该slot的slotitem，使物品消失跟随鼠标
	center_container.remove_child(slot_button_slot_item)
	#slot_button_slot_item中的slotitem已经没有了，要清空其内容,重置状态
	slot_button_slot_item=null
	#顺便重置一下颜色
	reset_color()
	#最后，返回被抓取的物品
	return take_item_

#判断格子是否为空的函数
func is_empty()->bool:
	#逻辑：如果slot_button_slot_item==null,空的，就返回true,否则false
	#!slot_button_slot_item---非空判断的意思，null的非值就是true
	return !slot_button_slot_item
	
