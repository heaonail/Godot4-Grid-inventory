#继承自Resource类，Resource类是Godot专门存数据的模板，好管理
extends Resource
#给这个模板起一个名字，后面其他脚本可以直接用这个名字
class_name ItemData

@export var id:int=0#物品唯一编号
@export var name:String#物品名字
@export var texture:Texture#物品图标
@export var max_stack:int=64#最大堆叠数量
@export var description:String#物品描述，不一定用得上
