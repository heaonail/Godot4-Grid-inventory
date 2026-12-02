extends Resource
#给背包模板起个类名Inventory，以后都用它
class_name Inventory
#库存更新信号，inventory的数据发生变化时，发出该信号，通知bag_ui同步更新内容，抓取放入等
signal inventory_update

#定义一个Slot类型的slots数组，默认是空数组
#数组就是容器，把所有格子都存在这里，比如背包20格，那么这里就存20格
@export var slots:Array[Slot]

func remove_slot(slot__:Slot)->void:
#找slot__到在inventory类的slots数组中的具体位置，用find()，找不到返回-1
	var index_=slots.find(slot__)
	if index_<0:return
	#核心操作，把slots数组中的index_位置，替换为一个新的slot
	slots[index_]=Slot.new()
	#inventory数据有更新，发出信号通知bag_ui
	inventory_update.emit()

	#这个函数和上面的remove_slot是对应的
func insert_slot(slot_index:int,slot__:Slot):
	#核心操作，把传入物品的格子数据slot__,赋值给slots数组中指定索引的位置
	slots[slot_index]=slot__
	#发送一下更新信号
	inventory_update.emit()
