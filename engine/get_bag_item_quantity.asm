; Gets how many of an item are owned, searching all bag compartments
; (Objet, Important, Utilitaire, CT, CS).
GetQuantityOfItemInBag:
; In: b = item ID
; Out: b = how many of that item are in the bag
	call GetPredefRegisters
	ld e, b
	callba GetBagItemQuantity
	ld b, d ; the Bankswitch trampoline returns with b = the old bank
	ret
