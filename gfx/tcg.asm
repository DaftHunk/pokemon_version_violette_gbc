TCGCardGFX_SurfingPikachu::	 INCBIN "gfx/tcg/surfing_pikachu_lv13.2bpp"
TCGCardAttrMap_SurfingPikachu:: INCBIN "gfx/tcg/surfing_pikachu_lv13.attrmap"
TCGCardPal_SurfingPikachu::	 INCBIN "gfx/tcg/surfing_pikachu_lv13.gbcpal"
	ASSERT TCGCardAttrMap_SurfingPikachu - TCGCardGFX_SurfingPikachu == 16 * 12 * 16
	ASSERT TCGCardPal_SurfingPikachu - TCGCardAttrMap_SurfingPikachu == 16 * 12
