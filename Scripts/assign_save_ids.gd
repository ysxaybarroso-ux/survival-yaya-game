@tool
extends EditorScript


func _run() -> void:
	var root  = EditorInterface.get_edited_scene_root()
	if root == null:
		return 
	var seen := {}
	_visit(root, root , seen)

func _visit( node: Node , root: Node , seen : Dictionary) -> void:
	if (node == root or node.owner == root) and "save_id" in node:
		if node.save_id == "" or node.save_id in seen:
			var id = new_id(node)
			while id in seen:
				id = new_id(node)
			node.save_id = id
		seen[node.save_id] = true
	for child in node.get_children():
		_visit(child, root , seen)

func new_id(node : Node)-> String:
	return node.name.to_lower() + "_" +  ("%08x" % randi())
