;
; legend code for Nazar 
;
   sDN=textoidl('\Delta')+'N='
   item1=sDN+'1 '+textoidl('\alpha')
   item2=sDN+'2 '+textoidl('\beta')
   item3=sDN+'3 '+textoidl('\gamma')
   item4=sDN+'4 '+textoidl('\delta')
   items=[item1,item2,item3,item4]
   sym=[16,17,15,14]
   al_legend,items,/fill,psym=sym,symsize=1.5, $
             pos=[0.75,0.50],/norm, $
             charsize=2.0,charthick=2.0,spacing=2.5, $
             margin=1,box=0
