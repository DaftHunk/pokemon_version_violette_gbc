TradeMons:
; givemonster, getmonster, textstring, nickname (11 bytes), 14 bytes total
;unused localization names for blue-jp trades per 
;https://tcrf.net/Development:Pok%C3%A9mon_Red_and_Blue/Localization#Pok%C3%A9mon_Nicknames
;	FLUFFY
;	MYMO
;	<beedrill has no localized name>
;	VALERIE
;	SWANNY
;	JIMBO
;	MICHELLE
;	JENNY
;	SHANE
;	WAGSTER
	db MANKEY,    HERACROSS, 0,"Bibiche@@@@" ; Route11Gate2F
	db ABRA,      MR_MIME,   0,"Marcel@@@@@" ; Route2TradeHouse
	db KAKUNA,    TANGELA,   2,"Bigoudi@@@@" ; Route22Gate1F
	db SEEL,      ELECTABUZZ,1,"Kourjus@@@@" ; CinnabarLabFossilRoom
	db SPEAROW,   FARFETCHD, 2,"Julio@@@@@@" ; VermilionTradeHouse
	db EXEGGCUTE, LICKITUNG, 0,"Glavioteur@" ; Route18Gate2F
	db POLIWAG,   MARILL,    1,"Pikablu@@@@" ; CeruleanTradeHouse
	db VENONAT,   SCYTHER,   2,"Gratouille@" ; CinnabarLabTradeRoom
	db PONYTA,    JYNX,      1,"Nini@@@@@@@" ; CinnabarLabTradeRoom
	db NIDORAN_F, HOUNDOUR,  2,"Fabi@@@@@@@" ; UndergroundPathRoute5
	db SEAKING,   SNEASEL,   0,"Bibi@@@@@@@" ; Lighthouse
TradeMonsEnd:

InGameTrade_TrainerStrings:
	db "Florian@@@@" ; Route11Gate2F
	db "Antonin@@@@" ; Route2TradeHouse
	db "Nicolas@@@@" ; Route22Gate1F
	db "Florent@@@@" ; CinnabarLabFossilRoom
	db "Marie@@@@@@" ; VermilionTradeHouse
	db "Claude@@@@@" ; Route18Gate2F
	db "Francis@@@@" ; CeruleanTradeHouse
	db "Cédric@@@@@" ; CinnabarLabTradeRoom
	db "Edwina@@@@@" ; CinnabarLabTradeRoom
	db "Elodie@@@@@" ; UndergroundPathRoute5
	db "Daniel@@@@@" ; Lighthouse
InGameTrade_TrainerStringsEnd:

; fail the build if the tables drift away from what the engine code expects
	assert TradeMonsEnd - TradeMons == NUM_IN_GAME_TRADES * TRADE_ENTRY_SIZE
	assert InGameTrade_TrainerStringsEnd - InGameTrade_TrainerStrings == NUM_IN_GAME_TRADES * NAME_LENGTH
