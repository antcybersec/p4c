
struct H {
	bit<8> a
	bit<8> b
}

header h instanceof H
header g instanceof H
header k instanceof H
header m instanceof H
header n instanceof H
header MainControlT_z instanceof H
header MainControlT_x instanceof H
header MainControlT_h instanceof H

struct Metadata {
	bit<32> pna_main_input_metadata_input_port
	bit<32> pna_main_output_metadata_output_port
}
metadata instanceof Metadata

regarray direction size 0x100 initval 0
action copy_back args none {
	return
}

action copy_other args none {
	jmpnv LABEL_FALSE_5 h.MainControlT_z
	validate h.n
	jmp LABEL_END_5
	LABEL_FALSE_5 :	invalidate h.n
	LABEL_END_5 :	mov h.n.a h.MainControlT_z.a
	mov h.n.b h.MainControlT_z.b
	return
}

table t_0 {
	actions {
		copy_back
	}
	default_action copy_back args none 
	size 0x10000
}


table u_0 {
	actions {
		copy_other
	}
	default_action copy_other args none 
	size 0x10000
}


apply {
	rx m.pna_main_input_metadata_input_port
	extract h.h
	extract h.g
	extract h.k
	extract h.m
	extract h.n
	invalidate h.MainControlT_z
	validate h.MainControlT_x
	mov h.MainControlT_x.a h.h.b
	mov h.MainControlT_x.b 0x7
	jmpnv LABEL_FALSE h.MainControlT_x
	validate h.h
	jmp LABEL_END
	LABEL_FALSE :	invalidate h.h
	LABEL_END :	mov h.h.a h.MainControlT_x.a
	mov h.h.b h.MainControlT_x.b
	jmpnv LABEL_FALSE_0 h.g
	validate h.MainControlT_h
	jmp LABEL_END_0
	LABEL_FALSE_0 :	invalidate h.MainControlT_h
	LABEL_END_0 :	mov h.MainControlT_h.a h.g.a
	mov h.MainControlT_h.b h.g.b
	add h.MainControlT_h.a 0x1
	jmpnv LABEL_FALSE_1 h.MainControlT_h
	validate h.g
	jmp LABEL_END_1
	LABEL_FALSE_1 :	invalidate h.g
	LABEL_END_1 :	mov h.g.a h.MainControlT_h.a
	mov h.g.b h.MainControlT_h.b
	jmpnv LABEL_FALSE_2 h.k
	validate h.MainControlT_h
	jmp LABEL_END_2
	LABEL_FALSE_2 :	invalidate h.MainControlT_h
	LABEL_END_2 :	mov h.MainControlT_h.a h.k.a
	mov h.MainControlT_h.b h.k.b
	add h.MainControlT_h.a 0x1
	jmpnv LABEL_FALSE_3 h.MainControlT_h
	validate h.k
	jmp LABEL_END_3
	LABEL_FALSE_3 :	invalidate h.k
	LABEL_END_3 :	mov h.k.a h.MainControlT_h.a
	mov h.k.b h.MainControlT_h.b
	mov h.m.a 0x5
	table t_0
	jmpnv LABEL_FALSE_4 h.MainControlT_h
	validate h.MainControlT_z
	jmp LABEL_END_4
	LABEL_FALSE_4 :	invalidate h.MainControlT_z
	LABEL_END_4 :	mov h.MainControlT_z.a h.MainControlT_h.a
	mov h.MainControlT_z.b h.MainControlT_h.b
	mov h.MainControlT_z.b 0x9
	table u_0
	mov m.pna_main_output_metadata_output_port 0x1
	emit h.h
	emit h.g
	emit h.k
	emit h.m
	emit h.n
	tx m.pna_main_output_metadata_output_port
}


