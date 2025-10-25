;
;  batch pro to generate line list for the WIM data set
;  uses lda's version of makelinelist
;
.r /mnt/drang/idl/tmbidlV8/sandboxes/lda/makelinelist
;
makelinelist,linelist=list,rlist=rxs,restFreqs=freq
;
; list is line ID string; rxs are VEGAS Rx strings
;
fname='/mnt/drang/idl/tmbidlV8/sandboxes/tmb/WIM.info'
openW,lun,fname,/get_lun
fmt='(A-10,1x,A4,2x,f7.5)'
num=n_elements(list)
for i=0,num-1 do begin & print,list[i],rxs[i],freq[i],format=fmt & endfor
for i=0,num-1 do begin & printf,lun,list[i],rxs[i],freq[i],format=fmt & endfor
free_lun,lun 
