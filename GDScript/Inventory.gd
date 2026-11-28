extends Resource
#给背包模板起个类名Inventory，以后都用它
class_name Inventory
#定义一个Slot类型的slots数组，默认是空数组
#数组就是容器，把所有格子都存在这里，比如背包20格，那么这里就存20格
@export var slots:Array[Slot]
