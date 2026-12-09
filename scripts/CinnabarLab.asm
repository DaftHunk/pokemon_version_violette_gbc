CinnabarLabScript:
	call EnableAutoTextBoxDrawing
	ret

CinnabarLabTextPointers:
	dw CinnabarLabText1
	dw CinnabarLabText2
	dw CinnabarLabText3
	dw CinnabarLabText4
	dw CinnabarLabText5

CinnabarLabText1:
	TX_FAR _CinnabarLabText1
	db "@"

CinnabarLabText2:
	TX_FAR _CinnabarLabText2
	db "@"

CinnabarLabText3:
	TX_FAR _CinnabarLabText3
	db "@"

CinnabarLabText4:
	TX_FAR _CinnabarLabText4
	db "@"

CinnabarLabText5:
	TX_FAR _CinnabarLabText5
	db "@"
