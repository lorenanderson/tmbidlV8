pro autorfi,window=window,dev=dev,help=help,silent=silent
;+
; NAME:
;       AUTORFI
;
;    =============================================================
;    Syntax: autorfi,window=window,dev=dev,help=help,silent=silent
;    =============================================================
;
;
;  autorfi - removes RFI using a median filter.
;            Classic outlier removal techinique:
;              For each data point:
;                - extract WINDOW nearby data points
;                - Calculate absolute deviation of this data point
;                    = abs(data_point - median(data_in_window))
;                - Calculate median absolute devation of window
;                    = median(abs(data_in_window - median(data_in_window)))
;                - If abs_dev / median(abs_dev) is larger than DEV,
;                  classify this point as RFI
;                - Use ORTHO_POLY to fit through RFI data
;
; N.B. This algorithm does not deal with data within WINDOW/2 of
;      edges
;
;  KEYWORDS:
;       WINDOW - size of filter box in channels (ODD NUMBER)
;                Default: 200 appropriate for VEGAS 
;       DEV    - absolute median deviation limit for RFI
;                Default: 5 appropriate for VEGAS
;       SILENT - if set runs in batch mode, i.e. no plotting
;;
;-
; V8.0 18mar2016 tvw - creation
;      21mar2016 tvw - changed how we select data for interpolation 
;                      since older verions of IDL don't have empty
;                      array initialization. This way is more
;                      efficient anyway. Fixed get_help
;      22mar2016 tmb - changed window,dev defaults to those tvw found
;                      best for this configuration
;      27apr2016 tmb - added SILENT keyword
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2      ; all integers are 32bit longwords by default
if keyword_set(help) then begin & get_help,'autorfi' & return & endif
@CT_IN
;
if ~keyword_set(window) then window = 200
if ~keyword_set(dev) then dev = 5.d
window = floor(window)
dev = double(dev)
;
if window mod 5 ne 0 then begin
    print,"Window must be ODD INTEGER"
    return
endif
;
copy,0,2 ; original data to buffer 2 - backup
copy,0,1 ; original data to buffer 1 - where "clean" data is constructed
;
is_rfi = intarr(!nchan)
;
; First, look for RFI points
; This is a separate loop because we don't want to use any nearby
; RFI in the ORTHO fitting routine
for i=window/2,!nchan-window/2-1 do begin
  ; get this data point
  point = !b[0].data[i]
  ; get data for this window
  yy = !b[0].data[i-window/2:i+window/2]
  ; calculate absolute deviation
  abs_dev = abs(point - median(yy))
  ; calculate median absolute deviation
  med_abs_dev = median(abs(yy - median(yy)))
  ; check for RFI
  if abs_dev/med_abs_dev gt dev then begin
     is_rfi[i] = 1
     if !verbose then print,"Eliminating RFI at !xx[",i,"] = ",!xx[i]
  endif
endfor
;
rfi_points = where(is_rfi)
;
if rfi_points[0] eq -1 then begin
  if !verbose then print,"No RFI found"
  return
endif
;
; Now, go back and interpolate through bad data points
for i=0,n_elements(rfi_points)-1 do begin
  rfi_point = rfi_points[i]
  ; get data near rfi_point, excluding other RFI
  xx_window = !xx[rfi_point-window/2:rfi_point+window/2]
  yy_window = !b[0].data[rfi_point-window/2:rfi_point+window/2]
  is_rfi_window = is_rfi[rfi_point-window/2:rfi_point+window/2]
  not_rfi = where(~is_rfi_window)
  xx_window = xx_window[not_rfi]
  yy_window = yy_window[not_rfi]
  if n_elements(xx_window) eq 0 then begin
    print,"Error: RFI width exceeds window size. Increase WINDOW and/or DEV."
    return
  endif
  ; Eliminate RFI by interpolation
  fitcoeffs=ortho_fit(xx_window,yy_window,!nfit,cfit,rms) ; John Lyon's fitter 
  ;
  point = ortho_poly(!xx[rfi_point],fitcoeffs)
  !b[1].data[rfi_point] = point[0] ; clean data point in buffer 1
endfor

if ~!batch then begin
  ; Show clean data
  oplot,!xx,!b[1].data,color=!red
  print,'<CR> to return'
  ans = get_kbrd(1)
endif
;
; Copy clean data to buffer 0
!b[0].data = !b[1].data
;
xx
;
@CT_OUT
return
end

