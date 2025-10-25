;
; batch script to convert GBT WIM SDFITS data into TMBIDL format
;
session=''
infile='/mnt/drang/data/gbt/wim/fits/AGBT20A_483_'
infile=infile+session+'.avg.vegas.fits'
;
outfile='/mnt/drang/data/gbt/wim/tmbidl/line/Ldata_20A_483_'
outfile=outfile+session+'.tmbidl'
;
n_points=8192
n_recs=128
;
Lmake,infile,outfile,n_points=n_points,n_recs=n_recs
;

