pro lmake,infile,help=help
;+
; NAME:
;      LMAKE
;
;   lmake   Reads SDFITS ACS spectral line data file and converts
;   -----   these data into {tmbidl_data_V7.0} records stored to a
;           default file:  '../data/line/Ldata.tmbidl'
;           Attaches this file to the ONLINE file.
;           New data can be appended to this file via UPDATE command.
;
;     =================================================
;     Syntax: lmake,fully_qualified_file_name,help=help
;     =================================================
;-
; V5.2 18 Dec 2007  tmb
;       4 Jan 2008  added /get_lun to fetch lun for SDFITS file
;      23Jan08 dsb set !kon=0 before loop to fix counter problem.
;                  added online command near eof.
;      05Aug08 tmb added l_gal,b_gal to TMBIDL header
;
; V6.0 June 2009
;
; V6.1 06feb2011 tmb 
;      21dec2011 tmb  modified to service new rxidrec.pro that 
;                     accounts for change in GBT sampler mapping 
; V7.0 03may2013 tvw - added /help, !debug
;      22jun2013 tmb - updated documentation 
;      23jun2013 tmb - fixed big/little endian mrdfits issue
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2
if keyword_set(help) then begin & get_help,'Lmake' & return & endif
;
if n_params() eq 0 then begin
              print,'Input file name= no quotes necessary'
              filein=''
              read,filein,prompt='Set SDFITS Spectral Line Data File Name: '
              infile=strtrim(filein,2)   ; trim blanks fore and aft
              if infile eq "" or infile eq " " then begin
                        print,'Invalid Input file name'
                        return
                        endif
              find_file,infile
endif
;
; Initialize package: !data_points, !nchan, !recs_per_scan
;
num_points=0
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
; Read the SDFITS data file 
;
!datafile=infile      ; set the spectral SDFITS file name for UPDATE
;                       make sure big endian 
openr,inlun,!datafile,byteorder,/swap_if_little_endian,/get_lun
;
sdd = mrdfits(inlun, 1, hdr, status=status) ; makes SDFITS data structure array
free_lun,inlun
;
!kount=n_elements(sdd)
;
print
print,'Constructing ONLINE data file from SDFITS file ==> ' + !datafile
print
print,!datafile + ' Contains ' + fstring(!kount,'(i5)') + ' records '
print
;
;  create the ONLINE data file from an existing SDFITS file 
;
!online_data=!line_data
openw,!onunit,!online_data      ;  use default value for spectral line data 
;
out={tmbidl_data}                  ;  convert SDFITS format to GBT format
;
!kon=0
for i=0,!kount-1 do begin
    in=sdd[i]
    sd_to_gbt,in,out
    line_id=out.line_id         ; set line_id using subcorrelator band flag
    date_obs=out.date
    rxidrec,line_id,date_obs
    out.line_id=line_id 
    !b[0]=out
;   add the l_gal,b_gal to the TMBIDL header
    ra2lb,gl,gb & !b[0].l_gal=gl & !b[0].b_gal=gb 
    out=!b[0]
    writeu,!onunit,out
    !kon=!kon+1                 ; increment number of ONLINE data records
endfor
;
!recmax=!kon                    ; set maximum record number for gbt data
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
