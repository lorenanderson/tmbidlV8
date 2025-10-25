;+
; NAME:
;       CMAPVGPS
;
;            ==============================================
;            Syntax: cmapvgps,sname,size,$
;                    image=image,nocontours=nocontours,$
;                    gbt=gbt,vgps=vgps,ps=ps,fname=fname,help=help,$
;                    peak=peak,datapath=datapath
;            ==============================================
;
;   cmap_vgps  Procedue to create a L,B plot of continuum data 
;   ---------  from the VLA Galactic Plane Survey (VGPS).
;              (some) Requirements:
;                VGPS_cont fits header
;                VGPS_cont data location: /data/VGPS/continuum/
;                1024 datapoints
;              uses some code from lbmap.pro (T. Bania)
;              size->in arcmin
;                   Default size is 10.0 arcmin
;
;               NOTE: Something is still not right. Sources are not in center.
;
;   KEYWORDS:
;               image - displays a tv image also
;               nocontours - does not display contours
;               peak - normalize the contours to center of source
;                   default-normalize to max value of map
;               gbt - draws a circle representing the GBT beam size at X-band
;               vgps - draws a circle representing the VGPS Synthesized Beam Size
;               ps - postscript output
;               fname - overrides postscript output file
;               help - displays help text
;               datapath - fully qualified file path to the VGPS data
;                   default-/data/VGPS/continuum/ (as on Ninkasi)
;
; MODIFICATION HISTORY:
;
; V1.0 TVW 06feb2012 Created
;      TVW 07feb2012 added peak keyword
;      TVW 21feb2012 changed beam keywords, added gbt beam size display
;                    added default size=10.0 arcminutes
;      TVW 22feb2012 added datapath keyword
;      dsb 23feb2012 modified argument order in pcircle. Save/restore window.
;
;-
pro cmapvgps,sname,size,image=image,$
nocontours=nocontours,vgps=vgps,gbt=gbt,ps=ps,$
fname=fname,help=help,peak=peak,datapath=datapath
;
on_error,2        ; on error return to top level
compile_opt idl2  ; compile with long integers 
@CT_IN            ; save color table information
;
common map_data,map,hor,ver,levs,thick,colors,style,label, $
                title,xsize,ysize,DPC,WBB
;
if n_params() eq 0 or Keyword_Set(help) then begin
    print
    print,'cmap_vgps'
    print,'====='
    print,'Makes an L,B map of VGPS continuum data of source sname'
    print,'Map dimensions are given by size in arcminutes'
    print
    print,'*******************************************************************'
    print,'SYNTAX: cmapvgps,sname,size,$'
    print,'        image=image,nocontours=nocontours,vgps=vgps,gbt=gbt,$'
    print,'        ps=ps,fname=fname,help=help,peak=peak'
    print
    print,'   size in arminutes'
    print,'     default size is 10.0 arcminutes
    print
    print,'   Keywords: help - syntax'  
    print,'             ps - ps toggels for PostScript output'
    print,'             fname - fname overrides default PS file name'
    print,'             image - displays a tv image also'
    print,'             nocontours - does not display contours'
    print,'             gbt - draws a circle representing the GBT beam size at X-band'
    print,'             vgps - draws a circle representing the VGPS Synthesized Beam Size'
    print,'             peak - normalize contours to center of map'
    print,'                 default-normalize to max value of map'
    print,'             datapath - fully qualified file path to the VGPS data'
    print,'                 default-/data/VGPS/continuum/ (as on Ninkasi)'
    print,'*******************************************************************'
    @CT_OUT
    return
endif

; save window type
line=!line
;
; default size is 10.0 arcmin
if n_params() lt 2 then begin
    size=10.0
    print,"  Using default size of 10.0 arcminutes."
endif
;
; get gal. co-ordinates from source name
lgal=1.
bgal=1.
nameg,sname,lgal,bgal
;print,lgal,bgal
;
; determine which data file to use
if keyword_set(datapath) then begin
    files=findfile(datapath+'*')
endif else begin
    files=findfile('/export/home/duli/dbalser/data/VGPS/continuum/*')
endelse
;
; convert arcmin to degs
sizedeg = size/60.
;
; determine l and b range in degrees
lrange=[lgal-(sizedeg/2.),lgal+(sizedeg/2.)];
brange=[bgal-(sizedeg/2.),bgal+(sizedeg/2.)]
;print,lrange,brange
;
; save some vars before loop
data=1.
lscale=1.
loffset=1.
bscale=1.
boffset=1.
ldata=indgen(1024)*1.
bdata=indgen(1024)*1.
;
; make sure file is found
found=0
;
for i=0,size(files,/n_elements)-1 do begin
    data=readfits(files[i], head, /silent)
;
; get pixel size and offset in l
    lscale=sxpar(head,"CDELT1")
    loffset=sxpar(head,"CRPIX1")
;    print,lscale,loffset
;
; get pixel size and offset in b
    bscale=sxpar(head,"CDELT2")
    boffset=sxpar(head,"CRPIX2")
;    print,bscale,boffset
;
; convert pixel to degs
    for j=0,1023 do begin
        ldata[j]=lscale*(double(j)-loffset)
        bdata[j]=bscale*(double(j)-boffset)
    endfor
;    print,ldata[0],ldata[1023]
;
; check that our area falls in range
;    print,min(ldata),max(ldata),min(bdata),max(bdata)
    if min(lrange) gt min(ldata) and min(brange) gt min(bdata) and $
    max(lrange) lt max(ldata) and max(brange) lt max(bdata) then begin
        found=1
        break
    endif
;
endfor
;
if ~found then begin 
    print,'Source Galactic Position not found in data.'
    !line=line ; restore window type
    @CT_OUT
    return
endif
;
if Keyword_Set(ps) then begin 
   if Keyword_Set(fname) then printon,fname else printon
endif
;
xtitle_state=!xtitle & !xtitle='L [deg]' &
ytitle_state=!ytitle & !ytitle='B [deg]' &
;
; get pixel range so we can extract subdata from data
; use ceil and floor so we get whole pixels from the data
; otherwise we try to pull out some fraction of a pixel
; and who knows what happens with that.
lpixrange=(lrange/lscale)+loffset
;print,lpixrange
; remember, lpixrange is backwards here
lpixrange[0]=ceil(lpixrange[0])
lpixrange[1]=floor(lpixrange[1])
bpixrange=(brange/bscale)+boffset
;print,bpixrange
bpixrange[0]=floor(bpixrange[0])
bpixrange[1]=ceil(bpixrange[1])
;print,lpixrange,bpixrange
;
; correct lrange and brange (in degrees) so they correspond to the
; ends of the pixels that we pulled out right above
; put lrange is now backwards
lrange=lscale*(lpixrange-loffset)
brange=bscale*(bpixrange-boffset)
;print,lrange,brange
;
; get subdata of source
subdata=data[min(lpixrange):max(lpixrange),min(bpixrange):max(bpixrange)]
lsubdata=ldata[min(lpixrange):max(lpixrange)]
bsubdata=bdata[min(bpixrange):max(bpixrange)]
;
lmidpix=n_elements(subdata[*,0])/2
bmidpix=n_elements(subdata[0,*])/2
;
; set common block data
map=subdata
hor=lsubdata
ver=bsubdata
title="L-B Plot of "+sname
;
if ~Keyword_Set(ps) then begin
    window,!map_win,title=title,xsize=1000,ysize=1000
    !line=2  ; ID window for TMBIDL
endif
;
; position of tv image
imageposition=[0.1,0.1,0.9,0.9]
;
erase
;
if keyword_set(image) then begin
; generate tv image of data
    loadct,3
    tvimage,hist_equal(subdata),position=imageposition,/keep_aspect_ratio
; plot axes if nocontours
    if keyword_set(nocontours) then begin
        plot,lsubdata,bsubdata,/nodata,xstyle=1,ystyle=1,$
        xrange=[max(lrange),min(lrange)],yrange=[min(brange),max(brange)],$
        position=imageposition,/noerase,/isotropic
    endif
endif
;
; return to old color table
tvlct,!ct.oldr,!ct.oldg,!ct.oldb
;
;print,imageposition
;
if ~keyword_set(nocontours) then begin
; normalize data for contours
    if keyword_set(peak) then begin
        Nsubdata=subdata/subdata[lmidpix,bmidpix]
    endif else begin
        Nsubdata=subdata/max(subdata)
    endelse
; Contour code from lbmap.pro (T.Bania)
;  define look and feel of the contour plots
    levs =[0.1,0.2,0.3,0.4,0.5,0.6,0.7,0.8,0.9]
    thick=[1.0,1.5,1.5,2.0,2.5,2.5,3.0,4.0,5.0]
    label=[  0,  1,  0,  0,  1,  1,  1,  1,  0]
    style=[  0,  2,  0,  2,  0,  2,  0,  2,  0]
    c_size=n_elements(levs)
    colors=fltarr(c_size)
    colors[0:c_size-1]=!orange
    colors[0]=!white & colors[1:2]=!red & colors[3:4]=!magenta & 
    colors[5]=!cyan  & colors[6]=!yellow &
;
    contour,Nsubdata,lsubdata,bsubdata,xstyle=1,ystyle=1,/follow,levels=levs,c_thick=thick,$
            c_colors=colors,c_linestyle=style,c_labels=label,charsize=1.5,charthick=1.5,$
            xrange=[max(lrange),min(lrange)],yrange=[min(brange),max(brange)],$
            position=imageposition,/noerase,/isotropic
endif
;
;
if keyword_set(vgps) then begin
    vgps_beam_synth=45./3600.; degrees
    pcircle,lgal,bgal,!green,vgps_beam_synth
    xyouts,0.10,0.92,"VGPS Beam Size",/normal,charsize=1.5,charthick=2.0,color=!green
;    print,vgps_beam_synth
endif
;
if keyword_set(gbt) then begin
    gbt_beam=82./3600.; degrees
    pcircle,lgal,bgal,!blue,gbt_beam
    xyouts,0.40,0.92,"GBT Beam Size (X-band)",/normal,charsize=1.5,charthick=2.0,color=!blue
endif
;
position,lgal,bgal,!green  ; plot map center
title="VGPS Continuum of "+sname
xyouts,0.10,.96,title,/normal,charsize=2.5,charthick=3.0, $
  color=!cyan
;
!xtitle=xtitle_state & !ytitle=ytitle_state
if Keyword_Set(ps) then printoff
!line=line ; restore window type
@CT_OUT
return
end
