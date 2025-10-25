pro oclstars,hii=hii,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
            allpm=allpm,vec=vec,headsize=headsize,id=id,$
            zoom=zoom,features=features,reg=reg,cav=cav,bows=bows,$
            stars=stars,pm=pm,clscale=clscale,help=help,ps=ps
;+
; NAME: OCLSTARS
;       
;        =================================================================
;        Syntax:oclstars,hii=hii,allpm=allpm,vec=vec$
;                        xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
;                        id=id,headsize=headsize,zoom=zoom,$
;                        features=features,reg=reg,cav=cav,bows=bows,$
;                        stars=stars,clscale=clscale,help=help,ps=ps
;         ================================================================
;
;   oclstars    Make a pretty map of Cyg OB2/CygX
;   --------
;
;   KEYWORDS:   hii - plot WISE HII regions
;              xmin - define minimum Galactic longitude (deg)
;              xmax - define maximum Galactic longitude (deg)
;              ymin - define minimum Galactic latitude (deg)
;              ymax - define maximum Galactic latitude (deg)
;               vec - scale of velocity vectors; default is 0.005
;          headsize - size of arrowhead
;                id - label the stars
;              zoom - zoom in on region covered by Clemens data
;          features - draw features from Cyg OB2
;               reg - draw the region in a red circle
;               cav - draw the cavity in a blue circle
;              bows - draw the bow shocks in black boxes
;             stars - draw the OB stars in the region  
;              help - gives this help
;                ps - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 28 Aug 2017
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'oclstars' & return & endif 
;
if keyword_set(stars) then begin
   fname='/home/danryb/Cygnus/data/wrt15.dat' & data=' '
   read_table, fname, data=data, /silent
   mt91w=data.mt91
   nw=n_elements(mt91w)
   rah = data.rah & ram = data.ram & ras = data.ras
   decd = data.decd & decm = data.decm & decs = data.decs
   sptype = data.sptype
   masses=data.mass
   ; Several stars don't have known masses
   masses=masses[where(masses gt 0)]
   ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
   glactc, ra, dec, 2000., glongw, glatw, 1
   syms,1,1.5,1
   oplot,glongw,glatw,psym=8,color=!white
   syms,1,1,1
   oplot,glongw,glatw,psym=8,color=!black
   if keyword_set(id) then begin
      onplot=where(glongw gt xmin and glongw lt xmax and $
                   glatw gt ymin and glatw lt ymax)
      for i=0,n_elements(glongw)-1 do begin
         if mt91w[i] gt 0 then begin
            numstr=string(mt91w[i],format='(i3)')
            if glongw[i] gt xmin and glongw[i] lt xmax and $
               glatw[i] gt ymin and glatw[i] lt ymax then $
                  xyouts,glongw[i],glatw[i]+(ymax-ymin)*0.02,numstr,$
                         align=0.5
         endif
      endfor
   endif
   ;
   fname='/home/danryb/Cygnus/data/newstars/newstars.dat'
   data=' '
   read_table, fname, data=data, /silent
   newid=data.object
   rah = data.rah & ram = data.ram & ras = data.ras
   decd = data.decd & decm = data.decm & decs = data.decs
   sptype = data.sptype
   num = n_elements(rah)
   ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
   glong = fltarr(num) & glat = fltarr(num)
   glactc, ra, dec, 2000., glongnew, glatnew, 1
   syms,1,1.5,1
   oplot,glongnew,glatnew,psym=8,color=!white
   syms,1,1,1
   oplot,glongnew,glatnew,psym=8,color=!black
   if keyword_set(id) then begin
      onplot=where(glongnew gt xmin and glongnew lt xmax and $
                   glatnew gt ymin and glatnew lt ymax)
      print,newid[onplot]
   endif
endif
if keyword_set(pm) then begin
   fname='/home/danryb/Cygnus/data/ProperMotions/ProperMotionsMT91.dat'
   data=' '
   read_table,fname,data=data, /silent
   mt91pm=data.idmt91
   rah = data.rah & ram = data.ram & ras = data.ras
   decd = data.decd & decm = data.decm & decs = data.decs
   pmra=data.pmra
   pmdec=data.pmdec
   num = n_elements(rah)
   ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
   gls=[]
   gbs=[]
   pmgls=[]
   pmgbs=[]
   for i=0,num-1 do begin
      glactc_pm,ra[i],dec[i],pmra[i],pmdec[i],2000,$
                gl,gb,pmgl,pmgb,1,/mustar
      gls=[gls,gl]
      gbs=[gbs,gb]
      pmgls=[pmgls,pmgl]
      pmgbs=[pmgbs,pmgb]
   endfor
   if ~keyword_set(vec) then vec=0.005
   newgls=gls+pmgls*vec
   newgbs=gbs+pmgbs*vec
   onplot=where(gls ge xmin and gls le xmax and $
                gbs ge ymin and gbs le ymax)
   gls=gls[onplot]
   gbs=gbs[onplot]
   newgls=newgls[onplot]
   newgbs=newgbs[onplot]
   onplot=where(newgls ge xmin and newgls le xmax and $
                newgbs ge ymin and newgbs le ymax)
   gls=gls[onplot]
   gbs=gbs[onplot]
   newgls=newgls[onplot]
   newgbs=newgbs[onplot]
   syms,1,1.5,1
   oplot,glong,glat,psym=8,color=!white
   syms,1,1,1
   oplot,glong,glat,psym=8,color=!black
   if ~keyword_set(headsize) then arrow,gls,gbs,newgls,newgbs,$
                                        /data ;,color=!black
   if keyword_set(headsize) then arrow,gls,gbs,newgls,newgbs,$
                                       hsize=headsize,/data ;,color=!black
                                ;
   xleft=xmax-(xmax-xmin)*0.1
   kmsbar=(20./6.49445)
   xright=xleft-vec*kmsbar
   height=ymin+(ymax-ymin)*0.05
   plots,xleft,height
   plots,xright,height,/continue,thick=4 ;,color=!black
   kmslab=textoidl('20 kms^{-1}')
   xyouts,(xright+xleft)/2,height+(ymax-ymin)*.01,kmslab,$
                                ;color=!black,
          align=0.5,charthick=1.5,charsize=1.5
endif
;
if keyword_set(allpm) then begin
   fname='/home/danryb/Cygnus/data/ProperMotions/ProperMotionsAll.dat'
   data=' '
   read_table,fname,data=data,/silent
   rah = data.rah & ram = data.ram & ras = data.ras
   decd = data.decd & decm = data.decm & decs = data.decs
   pmra=data.pmra
   pmdec=data.pmdec
   idx=data.idx
   num = n_elements(idx)
   ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
   allgls=[]
   allgbs=[]
   allpmgls=[]
   allpmgbs=[]
   for i=0,num-1 do begin
      pm2v=6.49445
      glactc_pm,ra[i],dec[i],pmra[i],pmdec[i],2000,$
                allgl,allgb,allpmgl,allpmgb,1,/mustar
      if ~keyword_set(runaway) or $
         sqrt(allpmgl^2+allpmgb^2)*pm2v ge 30 then begin
         allgls=[allgls,allgl]
         allgbs=[allgbs,allgb]
         allpmgls=[allpmgls,allpmgl]
         allpmgbs=[allpmgbs,allpmgb]
      endif
   endfor
   if ~keyword_set(vec) then vec=0.005
   allnewgls=allgls+allpmgls*vec
   allnewgbs=allgbs+allpmgbs*vec
   syms,1,1,1
   if n_elements(allgls) eq 1 then begin
      arrow,[allgls],[allgbs],[allnewgls],[allnewgbs],/data;,color=!black
      oplot,[allgls],[allgbs],psym=8;,color=!black
   endif
   if n_elements(allgls) gt 1 then begin
      onplot=where(allgls ge xmin and allgls le xmax and $
                   allgbs ge ymin and allgbs le ymax)
      allgls=allgls[onplot]
      allgbs=allgbs[onplot]
      allnewgls=allnewgls[onplot]
      allnewgbs=allnewgbs[onplot]
      onplot=where(allnewgls ge xmin and allnewgls le xmax and $
                   allnewgbs ge ymin and allnewgbs le ymax)
      allgls=allgls[onplot]
      allgbs=allgbs[onplot]
      allnewgls=allnewgls[onplot]
      allnewgbs=allnewgbs[onplot]
      if ~keyword_set(headsize) then begin
         arrow,allgls,allgbs,allnewgls,allnewgbs,$
               /data;,color=!black
      endif else begin
         arrow,allgls,allgbs,allnewgls,allnewgbs,$
               /data,hsize=headsize;,color=!black
      endelse
      oplot,allgls,allgbs,psym=8;,color=!black
   endif
endif
;
;
;
; Read and plot WISE HII regions on contour
if keyword_set(hii) then begin
   fname='/home/danryb/Cygnus/data/WISE_hii_V1.3_hrds.dat' & data=' '
   read_table, fname, data=data, /silent
   glong=data.glong
   glat=data.glat
   vlsr=data.vlsr
   neg= where(glong gt 180.) & glong[neg]=glong[neg]-360
   ;
   if keyword_set(vhiimax) or keyword_set(vhiimin) then begin
      if ~keyword_set(vhiimin) then vhiimin=min(vlsr)
      if ~keyword_set(vhiimax) then vhiimax=max(vlsr)
      v_in=where(vlsr le vhiimax and vlsr ge vhiimin)
      glong=glong[v_in]
      glat=glat[v_in]
      vlsr=vlsr[v_in]
   endif
   cyg=where(glong gt xmin and glong lt xmax and $
             glat gt ymin and glat lt ymax)
   glong=glong[cyg] & glat=glat[cyg] & vlsr=vlsr[cyg]
   if n_elements(cyg) gt 0 then begin 
      syms, 1, 1.5, 1
      oplot, glong, glat, psym=8, color=!white
      syms, 1, 1, 1
      oplot, glong, glat, psym=8, color=!blue
   endif
endif
;
;
;
if ~keyword_set(clscale) then clscale=1
drawclemens,scale=clscale
;
;
;
if keyword_set(features) then begin
   dist=1.37e+3
   cavsize=9
   cavcenter=[80.21,1.08]
   thetacav=atan(cavsize/dist)
   thetacav=thetacav*!radeg/2
   tvcircle,thetacav,cavcenter[0],cavcenter[1],!blue,/data,thick=10
   ;
   cygcenter=[80.224456,0.78422334]
   reff=10.1/60. & cygsize=2*reff
   theta=cygsize   
   tvcircle,theta,cygcenter[0],cygcenter[1],!red,/data,thick=10
   ;
   lcoordsbow1=[80.19,80.19,80.26,80.26,80.19]
   bcoordsbow1=[0.77,0.84,0.84,0.77,0.77]
   lcoordsbow2=[80.2,80.2,80.3,80.3,80.2]
   bcoordsbow2=[0.66,0.8,0.8,0.66,0.66]
   for i=0,3 do begin
      plots,lcoordsbow1[i],bcoordsbow1[i] 
      plots,lcoordsbow1[i+1],bcoordsbow1[i+1],/continue,color=!white,thick=15
      plots,lcoordsbow1[i],bcoordsbow1[i]
      plots,lcoordsbow1[i+1],bcoordsbow1[i+1],/continue,color=!black,thick=7.5
      plots,lcoordsbow2[i],bcoordsbow2[i] 
      plots,lcoordsbow2[i+1],bcoordsbow2[i+1],/continue,color=!white,thick=15
      plots,lcoordsbow2[i],bcoordsbow2[i]
      plots,lcoordsbow2[i+1],bcoordsbow2[i+1],/continue,color=!black,thick=7.5
   endfor
endif
;
if keyword_set(cav) then begin
   dist=1.37e+3
   cavsize=9
   cavcenter=[80.21,1.08]
   thetacav=atan(cavsize/dist)
   thetacav=thetacav*!radeg/2
   tvcircle,thetacav,cavcenter[0],cavcenter[1],!blue,/data,thick=10
endif
;
if keyword_set(reg) then begin
   cygcenter=[80.224456,0.78422334]
   reff=10.1/60. & cygsize=2*reff
   theta=cygsize   
   tvcircle,theta,cygcenter[0],cygcenter[1],!red,/data,thick=10
endif
;
if keyword_set(bows) then begin
   lcoordsbow1=[80.19,80.19,80.26,80.26,80.19]
   bcoordsbow1=[0.77,0.84,0.84,0.77,0.77]
   lcoordsbow2=[80.2,80.2,80.3,80.3,80.2]
   bcoordsbow2=[0.66,0.8,0.8,0.66,0.66]
   for i=0,3 do begin
      plots,lcoordsbow1[i],bcoordsbow1[i] 
      plots,lcoordsbow1[i+1],bcoordsbow1[i+1],/continue,color=!white,thick=15
      plots,lcoordsbow1[i],bcoordsbow1[i]
      plots,lcoordsbow1[i+1],bcoordsbow1[i+1],/continue,color=!black,thick=7.5
      plots,lcoordsbow2[i],bcoordsbow2[i] 
      plots,lcoordsbow2[i+1],bcoordsbow2[i+1],/continue,color=!white,thick=15
      plots,lcoordsbow2[i],bcoordsbow2[i]
      plots,lcoordsbow2[i+1],bcoordsbow2[i+1],/continue,color=!black,thick=7.5
   endfor
endif
;
;
;
;
return
end
