;+
;  gaussModelNoise.pro    Model Gaussian function plus Gaussian noise
;  -------------------
;                         x      - dependent variable
;                         peak   - Gaussian peak
;                         center - Gaussian center
;                         width  - Gaussian width
;                         rms    - standard deviation of noise
;                         seed   - seed number
;
;  dsb 22Apr2015 - add seed number
;-
function gaussModelNoise, x, peak, center, width, rms, seed
;

; generate the Gaussian curve
g = peak*exp(-4.0*alog(2.0)*( ((x - center)/width)*((x - center)/width) ))

; generate the noise
npoints=n_elements(x)
noise = randomn(seed, npoints)*rms

; add the Gaussian and the noise
f = g + noise
;
return, f
end

