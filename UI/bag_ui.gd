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
@onready var slot_item_:=preload("uid://dvk7t1ieg0drc")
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
	for i in range(bag_slots.size()):
		#给当前UI格子的slot_index变量赋值为i
		var slot=bag_slots[i]
		slot.slot_index=i

func connect_signal()->void:
	for slot_button:SlotButton in bag_slots:
		slot_button.mouse_button_left_press.connect(mouse_left_slot_button.bind(slot_button))
		slot_button.mouse_button_right_press.connect(mouse_right_slot_button.bind(slot_button))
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
			slot_item=slot_item_.instantiate()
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
	#情况3，交换逻辑，点击的格子有物品，且鼠标上有东西
	elif !slot_button.is_empty() and mouse_item:
		#这个if负责物品不一样的时候，所以if是!=
		if slot_button.slot_button_slot_item.slot_.item.id!=mouse_item.slot_.item.id:
			swap_item(slot_button)
		#slot_button是一个SlotButton类(UI意义上的一个使用者可视的格子)，它会存储一个SlotItem，
		#去现实其存储的内容，也就是slot_button_slot_item:SlotItem,SlotItem中有一个slot_:Slot
		#slot_存储的是inventory数据，是其对应的格子的slot，是一个非UI的不可视的Slot,记录了里面存了什么
		#存的是item：ItemData和数量count，而ItemData则包含id,name,texture，max_stack等等
		#slot_button.slot_button_slot_item.slot_.item.id格子里存放的对应物品的ID
		#mouse_item.slot_.item.id鼠标上物品的ID.用name属性其实也可以
		#情况3-1
		elif slot_button.slot_button_slot_item.slot_.item.id==mouse_item.slot_.item.id:
		#这个if处理物品ID相同的时候，所以if是==.但要判断堆叠数量,是1则不堆叠，交换之
		#情况3-2-1
			if slot_button.slot_button_slot_item.slot_.item.max_stack==1:
				#if slot_button.slot_button_slot_item.slot_.count==slot_button.slot_button_slot_item.slot_.item.max_stack:
				#这个逻辑更好，不管它最大堆叠数是1还是100，只要到达最大堆叠数，就直接交换，但UP主是以minecraft的
				#交换方式进行的，所以注释掉
				swap_item(slot_button)
			#情况3-2-2，max_stack不为1的时候
			else:
				stack_item(slot_button)
		else:
			return
	else:
		return
		
		
		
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

func swap_item(slot_button:SlotButton)->void:
	#注释掉的代码是自己想的，全错啦！！！！！
	#var one_item:=slot_button.slot_button_slot_item
	#slot_button.slot_button_slot_item=mouse_item
	#mouse_item=one_item
	#以下才是正确思路：第一步，调用当前格子也就是slot_button的take_item()，取出格子内物品，赋值给临时变量
	#one_item
	var one_item:=slot_button.take_item()
	#第二步，调用放入物品的函数，把鼠标上的物品放入slot_button
	#注释掉的代码表示又想错了
	#slot_button.insert_(mouse_item)
	insert_item_in_slot(slot_button)
	#第三步，临时保存的物品，赋值给mouse_item，并跟随鼠标
	mouse_item=one_item
	#第四步，把跟随鼠标的物品one_item，添加为bag_ui的子节点
	add_child(mouse_item)
	#第五步，让物品跟随鼠标位置
	item_follow_mouse()

func stack_item(slot_button:SlotButton)->void:
	#第一步，获取当前点击格子里的物品显示节点SlotItem，赋值给临时变量one_item
	#作用，后续操作当前格子里的物品，修改数量，更新显示等
	var one_item:SlotItem=slot_button.slot_button_slot_item
	#第二步，获取当前物品的最大堆叠数,自己写的不简洁，注释掉
	#var max_count:int=slot_button.slot_button_slot_item.slot_.item.max_stack
	var max_stack_count:int=one_item.slot_.item.max_stack
	#第三步，计算当前格子物品数量+鼠标物品数量=总数量
	var total_count:int=slot_button.slot_button_slot_item.slot_.count+mouse_item.slot_.count
	#第四步，容错判断：如果达到最大堆叠上限直接返回，避免出现超出上限的bug
	if one_item.slot_.count==max_stack_count:
		return
	#接下来有两种情况，1.total_count达不到最大堆叠数量2.超过了最大堆叠数量
	#情况1时，格子物品数量更新为total_count，并消除mouse_item
	#堆叠逻辑和取出放入物品的逻辑不同，取出放入要先执行UI更新操作，然后库存数据跟着变
	#堆叠物品是直接改变inventory数据，在inventory数据中添加，然后让ui跟着更新
	if total_count<=max_stack_count:
		#把当前格子物品数量更新为total_count
		one_item.slot_.count=total_count
		#同时删除mouse_item，销毁鼠标上的物品显示节点
		remove_child(mouse_item)
		mouse_item.queue_free()
		#重置鼠标物品节点
		mouse_item=null
	#情况2，total_count大于max_stack，那么格子最大数量等于max_stack,鼠标上的数量等于total_count-max_stack
	else:
		one_item.slot_.count=max_stack_count
		mouse_item.slot_.count=total_count-max_stack_count
		#此时，bag_ui还没有更新，要更新一下，只需要更新一下对应的物品显示节点即可
	#第六步，更新物品显示，很关键！让格子和鼠标上的物品显示正常
	#如果当前格子物品存在，调用slot_item_update()更新数据显示
	if one_item:
		one_item.slot_item_update()
	#如果鼠标上还有剩余物品，也调用slot_item_update()
	if mouse_item:
		mouse_item.slot_item_update()
	
func mouse_right_slot_button(slot_button:SlotButton)->void:
	#case1，格子上有物品，鼠标上有物品，开始交换物品，和左键类似
	if !slot_button.is_empty() and mouse_item:
		#case1-1：两个物品ID不一样，执行交换，和左键逻辑完全一致
		if slot_button.slot_button_slot_item.slot_.item.id!=mouse_item.slot_.item.id:
			swap_item(slot_button)
		#case1-2，两个物品ID不一致，放入一个物品判断
		else:
			put_one_item_to_slot(slot_button)
	#case2,格子上有物品，且鼠标上没物品，则取一半物品
	elif !slot_button.is_empty() and !mouse_item:
		#调用新增函数，实现拆分堆叠
		take_half_items(slot_button)
	#case3,点击的格子是空的，且鼠标上有物品
	elif slot_button.is_empty() and mouse_item:
		#调用投放函数，放入1个物品
		put_one_item_to_slot(slot_button)
	else:
		return

func take_half_items(slot_button:SlotButton):
#如果物品数量为1，则就是取出逻辑
	if slot_button.slot_button_slot_item.slot_.count==1:
	#swap_item(slot_button)自己想的，错了
		take_item_from_slot(slot_button)
		return #执行后直接返回，不执行后续的一半逻辑
	#创建三个变量，origin_item格子里的原物品，origin_count格子里原物品的数量
	#take_count计算要取出的数量，可以向上取整
	#第一个变量：获取当前格子里的原物品显示节点SlotItem，赋值给origin_item
	var origin_item:SlotItem=slot_button.slot_button_slot_item
	#第二个变量：格子里原物品的数量.自己写的复杂，注销掉
	#var origin_count:int=slot_button.slot_button_slot_item.slot_.count
	var origin_count:int=origin_item.slot_.count
	#第三个变量，计算要取出的数量，ceil()函数是向上取证，避免出现小数
	var take_count:int=ceil(origin_count/2)
	#神奇语法糖：假设origin_count是5，因为是int类型，计算后origin_count/2=2.5，
	#由于是int型，所以=2，再用ceil()向上取整，2依然是2，所有take_count=2.
	#但是，当把2换为2.0的时候，规则变了，是浮点数除法，结果依然=2.5，但是不会像
	#int那样自动取整，在ceil(2.5)进行向上取整后，take_count=3.
	#也即是说，奇数堆物品拆分时，想留下的多，就用int，想取走的多，就用float
	
	
	#注意：mouse_item和origin_item是指向同一个slotItem对象，修改一个会影响另一个
	#正确做法：1.创建一个新的SlotItem物品显示节点
	#2.再创建一个新的Slot库存数据格子，这个库存数据绑定给新的物品显示节点，即上边那个
	#3.新的库存数据格子拷贝一下原物品数据origin_item
	#4.再设置一下新的库存数量和origin_item数量
	#5.最后把新的SlotItem赋值给鼠标物品变量mouse_item
	
	#深copy，重点：避免和原物品数据冲突
	#为什么要深copy？如果直接把原物品赋值给新物品，新物品和原物品共用一个套数据，
	#修改一个会影响另一个
	#创建新的物品节点，用于跟随鼠标
	var new_item:=slot_item_.instantiate() as SlotItem
	#创建新的slot对象，深copy
	var new_slot=Slot.new()
	
	#新物品类型，和原物品一致，比如都是苹果
	new_slot.item=origin_item.slot_.item
	#新的物品的数量，就是刚才取出的数量
	new_slot.count=take_count
	#创建新的物品显示节点，并设置对应slot数据，也就是物品itemdata和count
	new_item.slot_=new_slot
	#最后更新一下格子里原物品的数量，即原数量-取出数量后的剩余
	origin_item.slot_.count=origin_count-take_count
	
	#跟随鼠标的物品,让新创建的物品，即取出的一半，跟随鼠标
	mouse_item=new_item#告诉程序，当前跟随鼠标的是这个新物品
	add_child(mouse_item)#把新物品添加为bag_ui的子节点
	item_follow_mouse()#让物品跟随鼠标
	
	
	#以上内容，依然是在inventory数据中进行的数据更新，依然没有更新
	#bag_ui
	
	#更新物品显示节点
	#更新格子上的物品显示，调用slot_item_update()更新数据显示
	if origin_item:
		origin_item.slot_item_update()
	#鼠标上的物品显示也更新，也调用slot_item_update()
	if mouse_item:
		mouse_item.slot_item_update()

func put_one_item_to_slot(slot_button:SlotButton):
	#核心步骤：调用当前格子的put_one_item()函数，传入鼠标物品的slot数据，并判断是否成功
	var success:bool=slot_button.put_one_item(mouse_item.slot_)
	if success:
		#判断鼠标上物品数量：
		#<0,删除跟随鼠标的物品显示节点slotItem，重置mouse_item
		#>0,更新一下物品显示节点
		if mouse_item.slot_.count<=0:
			#把鼠标物品从bag_ui中删除，不再跟随鼠标
			remove_child(mouse_item)
			#销毁鼠标物品节点，避免内存泄露
			mouse_item.queue_free()
			#重置下mouse_item
			mouse_item=null
		#其他情况，鼠标上还有剩余的物品，更新物品数量显示
		else:
			#mouse_item.slot_.count-=1这是我自己想的，现在才意识到，这个语句改变的是inventory
			#中的数据，不是更新物品显示，更新物品显示要靠SlotItem中的slot_item_update也不是改的bag_ui中的数据，
			#bag_ui中的数据更改要靠inventory中的inventory_update函数实现
			mouse_item.slot_item_update()
	#发送库存更新信号，通知UI同步更新，确保格子，鼠标物品数量和库存一致
	bag_inventory.inventory_update.emit()
