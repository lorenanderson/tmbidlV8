pro classmake,class_file,help=help
;+
; NAME:
;       CLASSMAKE
;
;            ================================================
;            Syntax: classmake, class_file, help=help
;            ================================================
;
;   classmake   Reads CLASS data file and converts these data into
;   ---------   TMBIDL records stored to default file 
;               '../data/line/Ldata.tmbidl'
;               Attaches this file to the ONLINE file
;
;               class_file is CLASS data file
;-
; MODIFICATION HISTORY:
; V8.0 tvw Feb 2016
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2
if keyword_set(help) then begin & get_help,'class_to_gbt' & return & endif
;
if n_params() eq 0 then begin
   print,'Input file name (no quotes necessary)'
   class_file=''
   read,class_file,prompt='Set CLASS data file name: '
   class_file=strtrim(class_file,2); trim blanks
   find_file,class_file
endif
;
; Initialize package: !data_points, !nchan, !recs_per_scan
;
print,'What backend? (FB = Filter bank, MAC = ditigal correlator)'
backend=' '
read,backend,prompt='Input backend type: '
print,'Using backend: ',backend
print,'Input # data points per spectrum'
read,num_points,prompt='Input # data points per spectrum:'
!data_points=num_points & !nchan=!data_points &
print,'==> Spectra have '+fstring(!data_points,'(I6)')+' data points'
recs_per_scan=0
print,'Input # records per scan, i.e. # subcorrelators in configuration'
read,recs_per_scan,prompt='Input # records per scan: '
!recs_per_scan=recs_per_scan
print,'==> Each Scan makes '+fstring(!recs_per_scan,'(I3)')+' spectra'
;
!datafile=class_file      ; set the CLASS file name for UPDATE
;
; open datafile
openr,lun,!datafile,/get_lun
;
print
print,'Constructing ONLINE data file from CLASS file ==> ' + !datafile
print
;
;  create the ONLINE data file from an existing SDFITS file 
;
!online_data=!line_data
openw,!onunit,!online_data ; use default value for spectral line data 
;
; TMBIDL data structure format
out = {tmbidl_data}
;
; Keep track of number of records put into ONLINE file
!kon=0
; 
; File byte info from:
; http://www.iram-institute.org/medias/uploads/classic-data-container.pdf
; http://iram.fr/IRAMFR/GILDAS/doc/html/class-html/node59.html
;
;=====================================================================
; File Descriptor
;=====================================================================
;
; file code
code=string(read_binary(lun,data_start=0*4,data_type=1,data_dims=[4]))
if code ne '1A  ' then begin
   print,'Found code ',code
   print,"**** ONLY CLASS VERSION 1A IS SUPPORTED ****"
   return
endif
; next free record
next=read_binary(lun,data_start=1*4,data_type=3,data_dims=0)
; length of first extension (number of entries)
lex=read_binary(lun,data_start=2*4,data_type=3,data_dims=0)
; Number of extensions
nex=read_binary(lun,data_start=3*4,data_type=3,data_dims=0)
; Next available entry number
xnext=read_binary(lun,data_start=4*4,data_type=3,data_dims=0)
; Array of extension addresses
ex=read_binary(lun,data_start=5*4,data_type=3,data_dims=[250])
;
; NOTE: record length is 128 words * 4 byte/word = 512 bytes
reclen = 512L
;
; Loop through the extension addresses, skip zeros
foreach ex_addr, ex, ex_addr_idx do begin
   ;
   ;==================================================================
   ; Extensions
   ;==================================================================
   ;
   if ex_addr eq 0 then continue
   for ex_idx=0,lex-1 do begin
      ; Read extension indexes for this extension
      ; Starting byte is (ext address - 1) * rec length + index spot
      ex_start = (ex_addr-1)*reclen + ex_idx*128L
      ;
      ;===============================================================
      ; Extension Index
      ;===============================================================
      ;
      ; Record where observation is to be found
      bloc=read_binary(lun,data_start=ex_start+0*4,data_type=3,data_dims=0)
      ; Skip if index is empty
      if bloc eq 0 then continue
      ; Observation number
      num=read_binary(lun,data_start=ex_start+1*4,data_type=3,data_dims=0)
      ; Observation version
      ver=read_binary(lun,data_start=ex_start+2*4,data_type=3,data_dims=0)
      ; Source name
      ; N.B. May also be telescope name according to iram.fr guide
      csour=string(read_binary(lun,data_start=ex_start+3*4,data_type=1,data_dims=[12]))
      ; Line name
      cline=string(read_binary(lun,data_start=ex_start+6*4,data_type=1,data_dims=[12]))
      ; Telescope name
      ctele=string(read_binary(lun,data_start=ex_start+9*4,data_type=1,data_dims=[12]))
      ; Skip if selected backend is not in telescope name
      if strpos(ctele,backend) eq -1 then continue
      ; Skip if SKY or HOT scan (OFF or calibration)
      if strpos(ctele,'SKY') ne -1 then continue
      if strpos(ctele,'HOT') ne -1 then continue
      ; Observation date
      dobs=read_binary(lun,data_start=ex_start+12*4,data_type=3,data_dims=0)
      ; Reduction date
      dred=read_binary(lun,data_start=ex_start+13*4,data_type=3,data_dims=0)
      ; Lambda offset
      off1=read_binary(lun,data_start=ex_start+14*4,data_type=4,data_dims=0)
      ; Beta offset
      off2=read_binary(lun,data_start=ex_start+15*4,data_type=4,data_dims=0)
      ; Coordinate system
      type=read_binary(lun,data_start=ex_start+16*4,data_type=3,data_dims=0)
      ; Kind of data
      kind=read_binary(lun,data_start=ex_start+17*4,data_type=3,data_dims=0)
      ; Quality of data
      qual=read_binary(lun,data_start=ex_start+18*4,data_type=3,data_dims=0)
      ; Scan number
      scan=read_binary(lun,data_start=ex_start+19*4,data_type=3,data_dims=0)
      ; Position angle (drifts)
      posa=read_binary(lun,data_start=ex_start+20*4,data_type=4,data_dims=0)
      ; Subscan number
      subscan=read_binary(lun,data_start=ex_start+21*4,data_type=3,data_dims=0)
      ; words 22-31 empty
      print,'Extension Index'
      print,bloc,num,ver,csour,cline,ctele,dobs,dred,off1,off2,type,kind,qual,scan,posa,subscan
      ;
      ;===============================================================
      ; Entry Description
      ;===============================================================
      ;
      entry_start = (bloc-1)*reclen
      ; Identifier of entry discriptors
      code=string(read_binary(lun,data_start=entry_start+0*4,data_type=1,data_dims=[4]))
      ; Number of records of this entry
      nbloc=read_binary(lun,data_start=entry_start+1*4,data_type=3,data_dims=0)
      ; Number of words of this entry
      nword=read_binary(lun,data_start=entry_start+2*4,data_type=3,data_dims=0)
      ; word 4 empty
      ; Data address (in words) from the beginning of the entry
      adata=read_binary(lun,data_start=entry_start+4*4,data_type=3,data_dims=0)
      ; Data length (in words)
      ldata=read_binary(lun,data_start=entry_start+5*4,data_type=3,data_dims=0)
      ; word 7 empty
      ; Number of sections
      nsec=read_binary(lun,data_start=entry_start+7*4,data_type=3,data_dims=0)
      ; Entry number
      xnum=read_binary(lun,data_start=entry_start+8*4,data_type=3,data_dims=0)
      print,'Entry Description'
      print,code,nbloc,nword,adata,ldata,nsec,xnum
      ; 
      ; N.B. that the list in the classic-data-containers.pdf document
      ; has the following three variables out of order. The variable 
      ; names are right, but the listed purposes are wrong.
      ; 
      ; Section numbers (identifiers)
      seciden=read_binary(lun,data_start=entry_start+9*4,data_type=3,data_dims=[nsec])
      ; Section lengths (in words)
      secleng=read_binary(lun,data_start=entry_start+9*4+nsec*4,data_type=3,data_dims=[nsec])
      ; Section addresses (in words)
      secaddr=read_binary(lun,data_start=entry_start+9*4+nsec*4*2,data_type=3,data_dims=[nsec])
      ;
      ; read each section
      for sec_idx=0,nsec-1 do begin
         ;
         ;============================================================
         ; Sections
         ;============================================================
         ;
         sec_start = entry_start+(secaddr[sec_idx]-1)*4
         case seciden[sec_idx] of
            -2: begin
               ; General Parameters
               ; http://iram.fr/IRAMFR/GILDAS/doc/html/class-html/node61.html
               ; UT of observation
               ut=read_binary(lun,data_start=sec_start+0*4,data_type=5,data_dims=0)
               ; LST of observation
               st=read_binary(lun,data_start=sec_start+2*4,data_type=5,data_dims=0)
               ; Azimuth
               az=read_binary(lun,data_start=sec_start+4*4,data_type=4,data_dims=0)
               ; Elevation
               el=read_binary(lun,data_start=sec_start+5*4,data_type=4,data_dims=0)
               ; Opacity
               tau=read_binary(lun,data_start=sec_start+6*4,data_type=4,data_dims=0)
               ; System temperature
               tsys=read_binary(lun,data_start=sec_start+7*4,data_type=4,data_dims=0)
               ; Integration time
               time=read_binary(lun,data_start=sec_start+8*4,data_type=4,data_dims=0)
               ; X unit (if X coordinates section is present)
               xunit=read_binary(lun,data_start=sec_start+9*4,data_type=3,data_dims=0)
               print,'General Parameters Section'
               print,ut,st,az,el,tau,tsys,time,xunit
            end
            -3: begin
               ; Position information
               ; http://iram.fr/IRAMFR/GILDAS/doc/html/class-html/node62.html
               ; Source name
               sourc=string(read_binary(lun,data_start=sec_start+0*4,data_type=1,data_dims=[12]))
               ; Equinox of coordinates
               equinox=read_binary(lun,data_start=sec_start+3*4,data_type=4,data_dims=0)
               ; Lambda
               lam=read_binary(lun,data_start=sec_start+4*4,data_type=5,data_dims=0)
               ; Beta
               bet=read_binary(lun,data_start=sec_start+6*4,data_type=5,data_dims=0)
               ; Offset in lambda
               lamof=read_binary(lun,data_start=sec_start+8*4,data_type=4,data_dims=0)
               ; Offset in beta
               betof=read_binary(lun,data_start=sec_start+9*4,data_type=4,data_dims=0)
               ; Projection system
               proj=read_binary(lun,data_start=sec_start+10*4,data_type=3,data_dims=0)
               print,'Position information Section'
               print,sourc,equinox,lam,bet,lamof,betof,proj
            end
            -4: begin
               ; Spectroscopic information
               ; http://iram.fr/IRAMFR/GILDAS/doc/html/class-html/node63.html
               ; Line name
               line=string(read_binary(lun,data_start=sec_start+0*4,data_type=1,data_dims=[12]))
               ; Rest frequency
               restf=read_binary(lun,data_start=sec_start+3*4,data_type=5,data_dims=0)
               ; Number of channels
               nchan=read_binary(lun,data_start=sec_start+5*4,data_type=3,data_dims=0)
               ; Reference channel
               rchan=read_binary(lun,data_start=sec_start+6*4,data_type=4,data_dims=0)
               ; Frequency resolution
               fres=read_binary(lun,data_start=sec_start+7*4,data_type=4,data_dims=0)
               ; Frequency offset
               foff=read_binary(lun,data_start=sec_start+8*4,data_type=4,data_dims=0)
               ; Velocity resolution
               vres=read_binary(lun,data_start=sec_start+9*4,data_type=4,data_dims=0)
               ; Velocity at reference channel
               voff=read_binary(lun,data_start=sec_start+10*4,data_type=4,data_dims=0)
               ; Blanking value
               bad=read_binary(lun,data_start=sec_start+11*4,data_type=4,data_dims=0)
               ; Image frequency
               image=read_binary(lun,data_start=sec_start+12*4,data_type=5,data_dims=0)
               ; Type of velocity
               vtype=read_binary(lun,data_start=sec_start+14*4,data_type=3,data_dims=0)
               ; Sky frequency
               skyfr=read_binary(lun,data_start=sec_start+15*4,data_type=5,data_dims=0)
               ; Telescope velocity
               vteles=read_binary(lun,data_start=sec_start+17*4,data_type=4,data_dims=0)
               print,'Spectroscopic Parameters Section'
               print,line,restf,nchan,rchan,fres,foff,vres,voff,bad,image,vtype,skyfr,vteles
            end
            -14: begin
               ; Calibration parameters
               ; http://iram.fr/IRAMFR/GILDAS/doc/html/class-html/node68.html
               ; Beam efficiency
               beeff=read_binary(lun,data_start=sec_start+0*4,data_type=4,data_dims=0)
               ; Forward efficiency
               foeff=read_binary(lun,data_start=sec_start+1*4,data_type=4,data_dims=0)
               ; Image/Signal gain ratio
               gaini=read_binary(lun,data_start=sec_start+2*4,data_type=4,data_dims=0)
               ; Water vapor content (mm)
               h2omm=read_binary(lun,data_start=sec_start+3*4,data_type=4,data_dims=0)
               ; Ambient pressure (hPa)
               pamb=read_binary(lun,data_start=sec_start+4*4,data_type=4,data_dims=0)
               ; Ambient tempertature (K)
               tamb=read_binary(lun,data_start=sec_start+5*4,data_type=4,data_dims=0)
               ; Atomsphere temp in signal band (K)
               tatms=read_binary(lun,data_start=sec_start+6*4,data_type=4,data_dims=0)
               ; Chopper temperature (K)
               tchop=read_binary(lun,data_start=sec_start+7*4,data_type=4,data_dims=0)
               ; Cold load temperature (K)
               tcold=read_binary(lun,data_start=sec_start+8*4,data_type=4,data_dims=0)
               ; Opacity in signal band (neper)
               taus=read_binary(lun,data_start=sec_start+9*4,data_type=4,data_dims=0)
               ; Opacity in image band (neper)
               taui=read_binary(lun,data_start=sec_start+10*4,data_type=4,data_dims=0)
               ; Atmosphere temp in image band
               tatmi=read_binary(lun,data_start=sec_start+11*4,data_type=4,data_dims=0)
               ; Receiver temperature (K)
               trec=read_binary(lun,data_start=sec_start+12*4,data_type=4,data_dims=0)
               ; Calibration mode
               cmode=read_binary(lun,data_start=sec_start+13*4,data_type=3,data_dims=0)
               ; Applied calibration factor
               atfac=read_binary(lun,data_start=sec_start+14*4,data_type=4,data_dims=0)
               ; Site elevation (m)
               alti=read_binary(lun,data_start=sec_start+15*4,data_type=4,data_dims=0)
               ; Power of atmmosphere, chopper, cold (count)
               count=read_binary(lun,data_start=sec_start+16*4,data_type=4,data_dims=[3])
               ; Longitude offset for sky measurement (rad)
               lcalof=read_binary(lun,data_start=sec_start+19*4,data_type=4,data_dims=0)
               ; Latitude offset for sky measurement (rad)
               bcalof=read_binary(lun,data_start=sec_start+20*4,data_type=4,data_dims=0)
               print,"Calibration parameters section"
               print,beeff,foeff,gaini,h2omm,pamb,tamb,tatms,tchop,tcold,taus,taui,tatmi
               print,trec,cmode,atfac,alti,count,lcalof,bcalof
               print
               print
               print
            end
         endcase
      endfor
      ;
      ;===============================================================
      ; Data
      ;===============================================================
      ;
      data_start=entry_start+(adata-1)*4
      data=read_binary(lun,data_start=data_start,data_type=4,data_dims=[!data_points])
      ;
      ;===============================================================
      ; Populate TMBIDL structure
      ;===============================================================
      out.source=byte(sourc)
      out.observer=byte('ARO 12-m '+backend)
      out.obsid=byte(' ')
      out.scan_num=scan
      out.last_on=0
      out.last_off=0
      out.procseqn=0
      out.procsize=2
      out.line_id=byte(line)
      ; get polarization from telescope id
      if strpos(ctele,'11') ne -1 then begin
         out.pol_id=byte('LL')
      endif else if strpos(ctele,'12') ne -1 then begin
         out.pol_id=byte('RR')
      endif else begin 
         print,"**** COULD NOT FIND POL ID FOR "+backend
         out.pol_id=byte('??')
      endelse
      out.scan_type=byte('             PS ')
      out.lst=st
      ; convert mjd to month,day,year
      caldat,dobs+60549.+2400000.5,m,d,y
      out.date=byte(string(y,m,d,format='(I04,"-",I02,"-",I02)'))
      out.frontend=byte('ALMA Band3')
      out.ra=lam*180.d/!dpi
      out.dec=bet*180.d/!dpi
      out.epoch=equinox
      out.az=az*180.d/!dpi
      out.el=el*180.d/!dpi
      out.vel=vteles
      out.sky_freq=skyfr*1.d3
      out.rest_freq=restf*1.d3
      out.freqoff=foff*1.d3
      out.ref_ch=rchan
      out.delta_x=fres*1.d3
      out.vel_def=byte('RAD')
      out.vframe=0. ; ???)
      out.rvsys=0. ; ???
      out.bw=nchan*fres*1.d3
      out.tsys=tsys
      out.tcal=0.
      out.tintg=time
      out.feed=0. ; ???
      out.srfeed=0. ; ???
      out.beamxoff=0. ; ???
      out.beameoff=0. ; ???
      out.sideband=byte(' ')
      out.data_points=n_elements(data)
      out.data=data
      out.yunits=byte('K')
      out.ytype=byte('TA*')
      ; get l_gal,b_gal
      !b[0]=out
      ra2lb,gl,gb & !b[0].l_gal=gl & !b[0].b_gal=gb
      out=!b[0]
      writeu,!onunit,out
      !kon=!kon+1
   endfor
endforeach
free_lun,lun
;
!recmax=!kon ; maximum record number
!kount=!recmax
;
print
print,'Made ONLINE data file '+!online_data+' with '+$
      fstring(!kon,'(i5)')+' records'
print
; 
close,!onunit
;
;  find value of last scan number
;
copy,0,10
get,!kount-1
!last_scan=!b[0].scan_num
copy,10,0
setrange,0,!last_scan
;
online
;
return
end
