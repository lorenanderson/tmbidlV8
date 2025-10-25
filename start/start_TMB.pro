pro start_TMB, filename,help=help
;+
; NAME:
;       START_TMB
;
;            ===========================
;            Syntax: start_TMB,help=help
;            ===========================
;
;   start_TMB  INITIALIZES TMBIDL for TMB
;   ---------
;              December 2018 3He PNe configuration 
;-
; MODIFICATION HISTORY:
; V5.1 27aug08 tmb 
;
; V6.0 June 2009
;  6.1 tmb 22sept09  adjustments for HII Survey analysis
;      tmb 02mar2011 adjustments for 3He Baseline Program 
; V7.0 03may2013 tvw - added /help, !debug
; V7.1 05aug2013 tmb - moved data definition to 
;                      .../tmbidl/data/
;                      deleted directory ../v7.1/data_def 
; V8.0 23feb2016 tmb - VEGAS Cband tests 14B_431_10
;      10mar2016 tmb - VEGAS
;      
;      13dec2018 tmb - tweaks for 3He PNe opus 
;      10may2019 tmb - ditto 
;      22may2020 tmb - ditto tweaked to include Nazar in the loop
;      01oct2022 tmb - configured for Spencer tutorial 
;-
;
on_error,!debug ? 0 : 2
on_ioerror, fault
compile_opt idl2      ; all integers are 32bit longwords by default
                      ; forces array indices to be [] 
if keyword_set(help) then begin & get_help,'start_TMB' & return & endif
;
print
print,'Initializing TMBIDL V8 for TMB in 3He ACS PNe configuration'
;print,'Initializing TMBIDL V8 for TMB'
print
;
ftype=99
nparm=n_params()
;if filename eq '' then nparm=0
case nparm of
             0: goto,no_file_name_input
          else: goto,process_input_file
endcase
;
process_input_file:
filename=strtrim(filename,2)
print,'Input file is: '+filename
print,'Is file SDFITS (=0), TMBIDL(=1), or NSAVE (=2) ??? '
typ=0
read,typ,prompt='File type is: '
case typ of 
           0:begin
             init_data,filename
             end
           1:begin
             datafile='ONLINE'
             print,datafile+' file is '+filename
             end
           2:begin 
             datafile='NSAVE'
             nsdat=filename 
             len=strlen(nsdat) & len=len-4 &
             nslog=strmid(nsdat,0,len)+'.log'
             msg=datafile+' files are '+nsdat
             msg=msg+' and '+nslog
             end
        else:begin
             print
             print,'Invalid file type choice!!'
             print
             goto,process_input_file
             end
endcase
;
no_file_name_input:
;
if ftype ne 0 then !data_points=4096  ; 3-Helium default
;if ftype ne 0 then !data_points=8192  ; VEGAS default
;
!nchan=!data_points 
;
@tmbidl_header  ; define {tmbidl_header} with tweaked header info
                ; that nonetheless has same 1024 byte size
;Now we know !data_points so define the {tmbidl_data} structure
;complete with header and data
;
tmb=create_struct(name='tmbidl_data',tmb,'data',fltarr(!data_points))
;

@GLOBALS          ; initialize system variables

;
@../data/INIT_DATA_FILES  ; define data files
;
;@/idl/tmbidl/sandboxes/tmb/INITIALIZE_TMB   ; define special TMB stuff
;@/idl/tmbidl/sandboxes/tmb/GLOBALS_TMB
;@../sandboxes/tmb/COMPILE_TMB  <== do this in 3He package....
;
package,4 ; 3He .pro package
;
!recs_per_scan=16  ; ACS
;!recs_per_scan=128 ; VEGAS C band
gbt_win         ; initialize the plot window and iconify, perhaps
cgbt_win
;
!jrnl_file='../saves/jrnl_TMB'
jfile=!jrnl_file     ; !vars passed by value not reference
journal,jfile        ; starts a journal file = !journal 
;
; continuum data 
;
;cdata='/data/gbt/hii/tmbidl/cont/c.hii'
;cnsav0="/idl/tmbidl/data/nsaves/hii.cns.0"
;cnkey0="/idl/tmbidl/data/nsaves/hii.cns.key.0"
;
; 3He baseline project
;
; line nsave
lsav0='/data/gbt/he3/nsaves/line/he3.lns.0'
lsav11A='/data/gbt/he3/nsaves/line/11A_043/he3.lns.0'
lsav12A='/data/gbt/he3/nsaves/line/12A_114/he3.lns.0'
lkey0='/data/gbt/he3/nsaves/line/he3.lns.key.0'
lkey11A='/data/gbt/he3/nsaves/line/11A_043/he3.lns.key.0'
lkey12A='/data/gbt/he3/nsaves/line/12A_114/he3.lns.key.0'
;
; continuum nsave
;csav0='/data/gbt/he3/nsaves/cont/he3.cns.0'
;ckey0='/data/gbt/he3/nsaves/cont/he3.cns.key.0'
; ONLINE file
;onfile='/data/gbt/he3/tmbidl/line/l.he3'
;onfile=tl05
;offile=tl06
;offile=lsav12A
;
offline='OFFLINE'
;file='../data/continuum/Cdata.tmbidl'
;attach,offline,line12
;offline
;
online='ONLINE'
fname='/mnt/drang/data/gbt/he3/tmbidl/line/11A_043/line.he3'
attach,online,fname
online
;
nsave='NSAVE'
; These files defined in INIT_DATA_FILES
nsav=pnNS 
nskey=pnNSkey 
;mode=0    ; analyze KPC3 project
;mode=1    ; analyze HII Survey project
mode=2     ; analyze 3He baseline project 
;mode=2     ; analyze VEGAS C band tests
;
case mode of 
          0:begin
            ;attach,type,kpc3line
            attach,nsave,kpc3nsave,kpc3nsavekey
            epoch="KPC3"
         end
          1:begin 
            ;attach,type,nsav0
            attach,nsave,cnsav0,cnkey0
            epoch="HII"
         end
          2:begin 
            attach,nsave,nsav,nskey
            epoch="PNe"
            day=" "
         end
endcase
;
start_epoch,epoch
day=' '
;read,day,prompt='Input Session (Sxx): '
;start_day,day
;
nson           ; write protect the nsave file
;nroff          ; turn off NREGION display
line           ; for spectral line  mode
;
;!config=1     ; 7ALPHA ACS tuning
!config=4      ; 11A_043 & 12A_114 3-He tuning
;!config=6      ;VEGAS tuning
;
;files          ; show which files are being used 
clrstk         ; must clear the STACK because IDL starts arrays at 0
;
;
online
clearset
setrange,0,9999
;
;goto,Skip_W3
;
setsrc,'W3'
settype,'ON'
setid,'rx2'
setpol,''
;
select
;
setx,1700,2500 
;nreg=[1700,1827,1856,1866,1959,2112,2279,2342,2433,2500] ; 5 boxes
nreg=[1700,1800,1995,2081,2305,2319,2450,2500] ; 4 boxes
nrset,4,nreg
nron
avgstk 
;fetch,!astack[0]
smo,3 
bbb,5,/no
copy,0,15
scaley
hdroff
;sety,-0.05,0.55
;printon
bw
xx & zline
;rrlflag,dnmax=3
rrlflag
copy,0,15
;
goto,skip
;
tag,'W3', 0.8,0.7,size=4.,thick=2.,align='C'
tag,'GBT',0.8,0.6,size=2.,thick=2.,align='C'
tag,'VEGAS',0.8,0.55,size=2.,thick=2.,align='C'
tag,'26.7 hrs',0.8,0.5,size=2.,thick=2.,align='C'
;tag,'12 min',0.8,0.5,size=2.,thick=2.,align='C'
tag,'rms 2.9 mK',0.8,0.45,size=2.,thick=2.,align='C'
;
skip: 
;printoff
clr
;
;
Skip_W3:
;
; attach online, offline, and nsave files
;
;attach,online,cjn04            ; jno4 continuum
;attach,offline,ns11A,ns11Akey          ; NEW data
;attach,offline,pnNS2,pnNS2key         ; OLD data
attach,nsave,pnarchive,pnarchivekey   ; archive 
;attach,online,c5A
;attach,offline,c8A
;attach,nsave,Cns,Cnskey
;offline
!cosdec=1 ; turn on cos(Dec) correction to RA
;
files
;
goto,flush
;
fault:  begin
        print,!err_string
        return
        end
;
flush:
return
end
