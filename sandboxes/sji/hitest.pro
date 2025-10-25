pro hitest,help=help,vlsr,spec,rms
;+
; NAME: HITEST
;       
;
; ========================================================
; Syntax: hitest,help=help
; ========================================================
;
;   hitest Convert IGPS  HI data into TMBIDL and save it
;   ------ in a new database file named: 
;          '/mnt/drang/data/hi/igps_tmbidl/VGPS_HI.dat'
;
;   KEYWORDS: /help   gives help
;
;-
; MODIFICATION HISTORY:
;
; 23aug2021 tmb 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'hitest' & return & endif 
;
;  TMBIDL format output file
outname='/mnt/drang/data/hi/igps_tmbidl/VGPS_HI.dat'
openw,lun,outname,/get_lun
; hilist compiles info on strongest absorption spectra
hilist='/mnt/drang/data/hi/HIabsorptionlist.txt'
fmt='(i3,1x,a15,1x,2f8.3,1x,2f9.3,1x,f6.1,1x,a)'
openw,lun1,hilist,/get_lun 
;  HI data for input 
fname='/mnt/drang/data/hi/igps_spectra/' ; 32 chars
; 'fname' is the directory with IGPS.  Find all the VGPS data
; 'files' are VGPS aka MOS data with fully qualified file names
; restore cwd status after search
spawn,'pwd',cwd
cd,fname
files=file_search('*MOS*',count=fkount,/fully_qualify_path)
print & print,'There are ',fkount,' VGPS HI files'
cd, cwd 
;   sfile=fname+'G029.000+00.084_MOS_029_cont.Tb.fits.txt'
;   sfile=fname+'G028.656+00.491_MOS_029_cont.Tb.fits.txt'
;
kount=0
for i=0,fkount-1 do begin
;for i=4,6 do begin
kount=kount+1
sfile=files[i]
;
Gname=strmid(sfile,32,15)       ; Gname is 15 chars
gtype=strmid(sfile,32,23)        ; type distinguishes
nameg,Gname,lgal,bgal

;
   data=read_csv(sfile,count=fkount,header=hdr)
;   help,data,/structure
   vlsr=data.(0) 
   spec=data.(1) 
   npts=n_elements(spec)
   rms =data.(2)
;   
;
;  pack into TMBIDL_GRS_header
;   
   !b[0]=!blkrec
;
src=strtrim(Gname,2)
!b[0].source=byte(src)
!b[0].observer=byte(gtype)
!b[0].obsid=byte('IGPS HI')
!b[0].scan_num=kount
!b[0].beamxoff=0.
!b[0].line_id=byte('HI')
!b[0].l_gal=lgal & !b[0].b_gal=bgal
;
!b[0].ra=0.d
!b[0].dec=0.d
!b[0].epoch=1950.
!b[0].hor_offset=0
!b[0].ver_offset=0
;
; velocity info needs to be calculated for TMBIDL
;
CenCh=n_elements(vlsr)/2. 
Vcen=vlsr[CenCh]
!b[0].vel=Vcen
!b[0].ref_ch=CenCh
delta_v=vlsr[CenCh]-vlsr[CenCh-1]
;
!b[0].rest_freq=1420.4058D+6
!b[0].sky_freq =1420.4058D+6
!b[0].delta_x=delta_v 
;
df=-(delta_v/!light_c)*!b[0].rest_freq
;
!b[0].data_points=npts
;
!data_points=npts
!grsSpect=0.            ; initialize GRS spectrum - default is 659 channels
!grsSpect[0:npts-1]=spec ; default changed to 660 for 64 bit operation 
;
nspec=1.          ; each record is single spectrum
!b[0].bw=npts*abs(df)
!b[0].tintg=float(nspec)*60.
!b[0].tcal=1.d
!b[0].procseqn=0L ; default flag says data are really there
;
case 1 of ; test to see if spectral channels are less than GRS max.
          (npts lt !grsNchan): begin
                                !b[0].data[0:!grsNchan-1]=0.
                                !b[0].data[0:npts-1]=!grsSpect[0:npts-1]
                                !data_points=npts
                                end
                          else: !b[0].data=!grsSpect
endcase 
;
!nrset=2
!nregion=[-112,-98,155,165,0]
mask,dsig            ; get RMS in nregion:  will need case statement
                     ; here to deal with different nptss
                     ; maybe not.... look at default nrset above...
!b[0].tsys=dsig      ; replace Tsys with RMS in NREGIONs

writeu,lun,!b[0]

;
; display obviouos HI absorption only
; store info on these spectra in file
;
tmin=min(!b[0].data)
if tmin lt -15. then begin
   print,kount,Gname,lgal,bgal,vlsr[0],vlsr[npts-1],tmin,gtype, $
         format=fmt
   printf,lun1,kount,Gname,lgal,bgal,vlsr[0],vlsr[npts-1],tmin,gtype, $
         format=fmt
   smo,3 & scaley & xx & zline
   pause,/delay
endif
;
endfor                          ; loop on each data file
;
print,kount,' total VGPS files processed'
;
free_lun,lun
free_lun,lun1
;
return
end
