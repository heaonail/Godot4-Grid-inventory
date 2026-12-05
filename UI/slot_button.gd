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
	
#右键功能，放入一个物品
#接受鼠标上的物品数据，实现“单个放入”当前格子，返回是否放入成功
#mouse_slot：参数，跟随鼠标物品的库存inventory格子数据，这里不是跟随鼠标物品，跟随鼠标物品在bag_ui中创建的
#mouse_item:SlotItem
#鼠标上物品的Slot数据，也就是item：ItemData和count
#bool,返回类型是bool型，放入成功是=true，失败时=false
func put_one_item(mouse_slot:Slot)->bool:
	#情况1，格子为空，直接放入一个，过程如下
	#新建一个全新的inventory数据格子
	#创建一个全新的物品显示节点SlotItem
	#新建的物品显示节点的要加载的inventory数据就是新建的inventory数据格子slot
	#调用当前格子的insert_()函数，把新物品插入格子
	#减少鼠标物品数量
	if is_empty():
		#创建新的Slot对象，也就是新的inventory slot，深copy，避免和鼠标物品数据冲突
		var new_slot:Slot=Slot.new()
		#:= 适合在声明的同时就拿到实例(不仅仅是instantiate()的场景；:Slot 适合你打算稍后在函数里再给变量赋值的场景。
		#var newslot:Slot
		#设置一下inventory数据格子slot的数据，new_slot物品类型也和鼠标保持一致
		new_slot.item=mouse_slot.item
		#由于只放一个，所以count=1
		new_slot.count=1
		
		#创建新的物品显示节点SlotItem，slot_item场景实例化
		var new_slot_item:=preload("uid://dvk7t1ieg0drc").instantiate() as SlotItem
		#把inventory slot数据赋值给新创建的物品显示节点，上边这个。
		new_slot_item.slot_=new_slot
		#调用当前格子的插入函数，把新物品插入格子，UI显示层
		insert_(new_slot_item)
		#减少鼠标上物品数量-1
		mouse_slot.count-=1
		#放入成功，返回true
		return true
#情况2，格子不空，检查是否是相同物品，且未满
#先判断：当前格子和鼠标物品ID，是否一致
#再判断，当前格子的物品数量是否<max_stack
#以上条件都满足，那么当前格子数量+1，鼠标物品数量-1
	else:
		#获取当前格子已有的物品数据slot
		var exiting_slot:Slot=slot_button_slot_item.slot_
		#判断：当前格子物品和鼠标物品ID是否一致
		if exiting_slot.item.id==mouse_slot.item.id:
			#是否达到最大堆叠数
			if exiting_slot.count<exiting_slot.item.max_stack:
				#都满足，格子物品数量+1
				exiting_slot.count+=1
				#跟随鼠标的物品-1
				mouse_slot.count-=1
				return true
	#其他情况表示放入失败
	return false
	#以上都是在inventory库存数据上进行的，UI界面还没有跟着更新
