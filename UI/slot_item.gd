extends Control
class_name SlotItem

@onready var item_texture: TextureRect = $ItemTexture
@onready var amount_label: Label = $AmountLabel
#该类是物品显示节点，这个slot_变量，就是记录对应inventory数据的格子Slot，Slot类中记录了
#格子里放了什么东西，也就是一个item：ItemData和count数量是多少，而item：ItemData则包含了
#id，name，max_stack等等
var slot_:Slot#存储当前物品，对应的库存inventory格子的数据
#物品显示更新函数，核心函数，用来同步库存数据到图标和数量
func slot_item_update()->void:
	if !slot_ or !slot_.item:return#如果没有库存格子数据，或者库存格子里没有物品，直接返回
	item_texture.visible=true
	item_texture.texture=slot_.item.texture
	#如果库存存在，那么这个格子的visible为true，图片为Slot类中var item:ItemData中的var texture
	if slot_.count>1:
		amount_label.visible=true#堆叠数量>1时，显示数量标签
		amount_label.text=str(slot_.count)
	else:
		amount_label.visible=false
	
