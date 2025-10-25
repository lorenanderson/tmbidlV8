;+
;  interpsinc2.pro   interpolate using sinc function 
;  --------------   
;
;                   xold  - x values at which f is sampled
;                           (must be sorted and uniform)
;                   f     - observed samples at xold
;                   xnew  - new x locations at which to interpolate f
;                           (must be sorted and uniform)
;-
; Modification History
;              V7.0 09 May 2013 - tmb - adopted from previous versions added !debug
;                   22 Jul 2013 - lda - fixed bug when checking
;                                 arguments
;                   16 Sep 2020 - tvw - re-write

;-
function interpsinc2, xold, f, xnew
;

; get size of old and new samples
old_size = size(xold, /n_elements)
new_size = size(xnew, /n_elements)

; get old and new sample spacing
old_res = xold[1] - xold[0]
new_res = xnew[1] - xnew[0]

; construct sinc weights
sinc_wts = dblarr(new_size, old_size) * !values.f_nan
for i=0, new_size-1 do begin
   ; skip if extrapolating instead of interpolating
   if (xnew[i] lt xold[0]) or (xnew[i] gt xold[old_size-1]) then continue
   ; normalize
   wts = sinc((xnew[i] - xold)/new_res)
   sinc_wts[i, 0:old_size-1] = wts / total(wts)
endfor

; dot weights with data
return, sinc_wts#f
end
