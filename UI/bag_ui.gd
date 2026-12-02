extends Control
class_name BagUI

@onready var bag_slot_container: GridContainer = $PanelContainer/MarginContainer/VBoxContainer/BagSlotContainer
@onready var hot_bar_container: HBoxContainer = $PanelContainer/MarginContainer/VBoxContainer/HotBarContainer
#用于存储bag_ui下，所有格子的按钮
@onready var bag_slots:Array=$PanelContainer/MarginContainer/VBoxContainer/HotBarContainer.get_children()+\
$PanelContainer/MarginContainer/VBoxContainer/BagSlotContainer.get_children()
#在语句的末尾加\反斜杠，代表下一行是当前语句的延续
#bag_lots数组中一定要是HotBarContainer在先+BagSlotContainer这样的话，HotBar在前，BagSlot在后

var bag_inventory:Inventory
#背包库存资源变量，bag_ui就是读取这个bag_inventory数据中的物品
#暂时可加载player_inventory.tres
@onready var slot_item_scene:=preload("uid://dvk7t1ieg0drc")
#就是显示图片和堆叠数量的slot_item场景，可以实例化，然后显示图片和数量
var mouse_item:SlotItem=null
#存储当前跟随鼠标的物品节点，SlotItem类型，记录正被抓取的物品

func _ready() -> void:
	connect_signal()#调用信号连接函数，连接所有格子点击信号
	close_bag()#默认背包是关闭的
	#bag_inventory.inventory_update.connect(bag_update)
	#不能在ready函数中直接接收inventory_update信号，因为背包初始化、背包UI库存数据默认是
	#空的，什么都没有，应该在bag_ui打开后，也就是bag_ui被赋值之后，再连接这个信号
	#意思就是inventory发来通知，bag_ui才会进行数据更新
	for i in range(bag_slots):
		#给当前UI格子的slot_index变量赋值为i
		var slot=bag_slots[i]
		slot.slot_index=i

func connect_signal()->void:
	for slot_button:SlotButton in bag_slots:
		slot_button.mouse_button_left_press.connect(mouse_left_slot_button.bind(slot_button))
#mouse_left_slot_button需要一个当前格子作为参数，用bind绑定当前格子即可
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
			#if bag_slots[i].slot_button_slot_item:
				#bag_slots[i].slot_button_slot_item.queue_free()
				#bag_slots[i].slot_button_slot_item=null
				#将格子数据重置为null
			bag_slots[i].reset_color()
			continue
		#第一个if判断格子是否存在，不存在继续下一个
		#第二个if，inventory_slots对应格子如果是空的，但UI上对应的格子却有物品，则清除
		#inventory有Slot信息时，但没有ItemData信息时，即有格子没物品
		if !inventory_slots.item:
			#if bag_slots[i].slot_button_slot_item:
				#bag_slots[i].slot_button_slot_item.queue_free()
				#bag_slots[i].slot_button_slot_item=null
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
		#if event.pressed and event.keycode==KEY_E:
		if event.pressed and event.is_action_pressed("inventory_key"):
			visible=!visible
	item_follow_mouse()
#设置背包库存函数，用于外部库存数据传入
func set_player_inventory(player_inventory:Inventory)->void:
	#把外部库存数据传给player，并赋值给当前bag_ui的库存变量
	bag_inventory=player_inventory
	#如果库存不为空，就调用更新函数，同步bag_ui显示，避免打开ui是空白
	if bag_inventory:
		bag_update()

func open_bag(player_inventory:Inventory)->void:
	set_player_inventory(player_inventory)
	if bag_inventory.inventory_update.is_connected(bag_update):
		bag_inventory.inventory_update.disconnect(bag_update)
	bag_inventory.inventory_update.connect(bag_update)
	for slot_button:SlotButton in bag_slots:
		slot_button.slot_inventory=bag_inventory
	show()

func close_bag()->void:
	hide()#隐藏当前节点，也就是关闭背包

#鼠标左键点击格子的处理函数，判断是抓取物品还是放入物品
func mouse_left_slot_button(slot_button:SlotButton):
	#这个slot_button参数是对应的点击的哪一个格子，那个格子要作为参数传进来。
	#在connect()函数中，需要绑定一个参数给连接的函数
	#情况1，点击的slot_button是空的，且鼠标上有物品，那就是要把物品放进去
	if slot_button.is_empty() and mouse_item:
		insert_item_in_slot(slot_button)
	#情况2，点击的格子有物品，且鼠标上没物品，那就是要把物品抓起来
	elif !slot_button.is_empty() and !mouse_item:
		take_item_from_slot(slot_button)
func insert_item_in_slot(slot_button:SlotButton):
	#临时记录鼠标上的物品，避免后续操作丢失物品的引用
	var item_=mouse_item
	#让物品不再跟随鼠标，相当于松开物品，将物品放入格子
	remove_child(mouse_item)
	#充值mouse_item的值
	mouse_item=null
	#调用当前空格子slot_button的insert函数，把物品放进格子
	slot_button.insert_(item_)
	
#从格子中抓取物品的函数，调用slot_button的take_item,控制物品跟随鼠标
func take_item_from_slot(slot_button:SlotButton):
	#调用当前格子的take_item函数，取出物品，赋值给mouse_item,使其跟随鼠标
	mouse_item=slot_button.take_item()
	#把抓取到的物品节点，添加为当前bag_ui的子节点，让物品显示在背包上层，不被遮挡
	add_child(mouse_item)
	item_follow_mouse()#物品一开始就跟着鼠标走

func item_follow_mouse()->void:
	#如果鼠标上没物品就返回
	if !mouse_item:
		return
	#物品位置等于鼠标的位置
	mouse_item.global_position=get_global_mouse_position()
