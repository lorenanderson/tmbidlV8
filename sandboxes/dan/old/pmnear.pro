pro pmnear,rahist=rahist,dechist=dechist,vhist=vhist,$
           ob2=ob2,ob9=ob9,ob1=ob1,open=open,help=help,ps=ps
;+
; NAME: PMNEAR
;       
;        ================================================================
;        Syntax:pmnear,rahist=rahist,dechist=dechist,vhist=vhist,$
;                      ob2=ob2,ob9=ob9,ob1=ob1,open=open,help=help,ps=ps
;        ================================================================
;
;   pmnear plot proper motion velocity distributions for various  
;   ------    OB associations in Cygnus
;
;
;   KEYWORDS: dechist - make a histogram of pmdec
;              rahist - make a histogram of pmra
;               vhist - make a histogram of total pm
;                 ob2 - plot only the stars near Cyg OB2
;                 ob9 - plot only the stars near Cyg OB9
;                 ob1 - plot only the stars near Cyg OB1
;                 ob1 - plot only the stars near (82,0) - no association  
;                help - gives this help
;                  ps - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 18 July 2017 drr
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'pmnear' & return & endif 
;
if Keyword_Set(ps) then printon
;
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
oldplthdr=!plthdr
hdroff
;
;
;
if keyword_set(ob2) then begin
; Read and plot stars from Wright et al 2016 proper motion survey
   fname1='/home/danryb/Cygnus/data/ProperMotions/tests/ob2/test1.dat'
   fname2='/home/danryb/Cygnus/data/ProperMotions/tests/ob2/test2.dat'
   fname3='/home/danryb/Cygnus/data/ProperMotions/tests/ob2/test3.dat'
   fname4='/home/danryb/Cygnus/data/ProperMotions/tests/ob2/test4.dat'
   fname5='/home/danryb/Cygnus/data/ProperMotions/tests/ob2/test5.dat'
   fname6='/home/danryb/Cygnus/data/ProperMotions/tests/ob2/test6.dat'
   fname7='/home/danryb/Cygnus/data/ProperMotions/tests/ob2/test7.dat'
   fname8='/home/danryb/Cygnus/data/ProperMotions/tests/ob2/test8.dat'
   fname9='/home/danryb/Cygnus/data/ProperMotions/tests/ob2/test9.dat'
   data1=' '
   data2=' '
   data3=' '
   data4=' '
   data5=' '
   data6=' '
   data7=' '
   data8=' '
   data9=' ' 
   read_table, fname1, data=data1, /silent
   ;read_table, fname2, data=data2, /silent
   read_table, fname3, data=data3, /silent
   read_table, fname4, data=data4, /silent
   read_table, fname5, data=data5, /silent
   read_table, fname6, data=data6, /silent
   read_table, fname7, data=data7, /silent
   read_table, fname8, data=data8, /silent
   read_table, fname9, data=data9, /silent
;
   pmra1=data1.pmra
   ;pmra2=data2.pmra
   pmra3=data3.pmra
   pmra4=data4.pmra
   pmra5=data5.pmra
   pmra6=data6.pmra
   pmra7=data7.pmra
   pmra8=data8.pmra
   pmra9=data9.pmra
;
   pmdec1=data1.pmdec
   ;pmdec2=data2.pmdec
   pmdec3=data3.pmdec
   pmdec4=data4.pmdec
   pmdec5=data5.pmdec
   pmdec6=data6.pmdec
   pmdec7=data7.pmdec
   pmdec8=data8.pmdec
   pmdec9=data9.pmdec
;
   pmra=[pmra1,$                ;pmra2,
         pmra3,pmra4,pmra5,pmra6,pmra7,pmra8,pmra9]
   pmdec=[pmdec1,$              ;pmdec2,
          pmdec3,pmdec4,pmdec5,pmdec6,pmdec7,pmdec8,pmdec9]
endif
;
if keyword_set(ob9) then begin
; Read and plot stars from Wright et al 2016 proper motion survey
   fname1 ='/home/danryb/Cygnus/data/ProperMotions/tests/ob9/test1.dat'
   fname2 ='/home/danryb/Cygnus/data/ProperMotions/tests/ob9/test2.dat'
   fname3 ='/home/danryb/Cygnus/data/ProperMotions/tests/ob9/test3.dat'
   fname4 ='/home/danryb/Cygnus/data/ProperMotions/tests/ob9/test4.dat'
   fname5 ='/home/danryb/Cygnus/data/ProperMotions/tests/ob9/test5.dat'
   fname6 ='/home/danryb/Cygnus/data/ProperMotions/tests/ob9/test6.dat'
   fname7 ='/home/danryb/Cygnus/data/ProperMotions/tests/ob9/test7.dat'
   fname8 ='/home/danryb/Cygnus/data/ProperMotions/tests/ob9/test8.dat'
   fname9 ='/home/danryb/Cygnus/data/ProperMotions/tests/ob9/test9.dat'
   fname10='/home/danryb/Cygnus/data/ProperMotions/tests/ob9/test10.dat'
   fname11='/home/danryb/Cygnus/data/ProperMotions/tests/ob9/test11.dat'
   fname12='/home/danryb/Cygnus/data/ProperMotions/tests/ob9/test12.dat'
   data1 =' '
   data2 =' '
   data3 =' '
   data4 =' '
   data5 =' '
   data6 =' '
   data7 =' '
   data8 =' '
   data9 =' ' 
   data10=' '
   data11=' '
   data12=' '
   read_table, fname1,  data=data1,  /silent
   read_table, fname2,  data=data2,  /silent
   read_table, fname3,  data=data3,  /silent
   read_table, fname4,  data=data4,  /silent
   read_table, fname5,  data=data5,  /silent
   read_table, fname6,  data=data6,  /silent
   read_table, fname7,  data=data7,  /silent
   read_table, fname8,  data=data8,  /silent
   read_table, fname9,  data=data9,  /silent
   read_table, fname10, data=data10, /silent
   read_table, fname11, data=data11, /silent
   read_table, fname12, data=data12, /silent
;
   pmra1=data1.pmra
   pmra2=data2.pmra
   pmra3=data3.pmra
   pmra4=data4.pmra
   pmra5=data5.pmra
   pmra6=data6.pmra
   pmra7=data7.pmra
   pmra8=data8.pmra
   pmra9=data9.pmra
   pmra10=data10.pmra
   pmra11=data11.pmra
   pmra12=data12.pmra
;
   pmdec1=data1.pmdec
   pmdec2=data2.pmdec
   pmdec3=data3.pmdec
   pmdec4=data4.pmdec
   pmdec5=data5.pmdec
   pmdec6=data6.pmdec
   pmdec7=data7.pmdec
   pmdec8=data8.pmdec
   pmdec9=data9.pmdec
   pmdec10=data10.pmdec
   pmdec11=data11.pmdec
   pmdec12=data12.pmdec
;
   pmra=[pmra1,pmra2,pmra3,pmra4,pmra5,pmra6,$
         pmra7,pmra8,pmra9,pmra10,pmra11,pmra12]
   pmdec=[pmdec1,pmdec2,pmdec3,pmdec4,pmdec5,pmdec6,$
          pmdec7,pmdec8,pmdec9,pmra10,pmra11,pmra12]
endif
;
if keyword_set(ob1) then begin
; Read and plot stars from Wright et al 2016 proper motion survey
   fname1='/home/danryb/Cygnus/data/ProperMotions/tests/ob1/ob1_1.dat'
   fname2='/home/danryb/Cygnus/data/ProperMotions/tests/ob1/ob1_2.dat'
   fname3='/home/danryb/Cygnus/data/ProperMotions/tests/ob1/ob1_3.dat'
   fname4='/home/danryb/Cygnus/data/ProperMotions/tests/ob1/ob1_4.dat'
   fname5='/home/danryb/Cygnus/data/ProperMotions/tests/ob1/ob1_5.dat'
   fname6='/home/danryb/Cygnus/data/ProperMotions/tests/ob1/ob1_6.dat'
   fname7='/home/danryb/Cygnus/data/ProperMotions/tests/ob1/ob1_7.dat'
   fname8='/home/danryb/Cygnus/data/ProperMotions/tests/ob1/ob1_8.dat'
   fname9='/home/danryb/Cygnus/data/ProperMotions/tests/ob1/ob1_9.dat'
   fname10='/home/danryb/Cygnus/data/ProperMotions/tests/ob1/ob1_10.dat'
   fname11='/home/danryb/Cygnus/data/ProperMotions/tests/ob1/ob1_11.dat'
   fname12='/home/danryb/Cygnus/data/ProperMotions/tests/ob1/ob1_12.dat'
   fname13='/home/danryb/Cygnus/data/ProperMotions/tests/ob1/ob1_13.dat'
;
   data1=' '
   data2=' '
   data3=' '
   data4=' '
   data5=' '
   data6=' '
   data7=' '
   data8=' '
   data9=' '
   data10=' '
   data11=' '
   data12=' '
   data13=' '
   read_table, fname1, data=data1, /silent
   read_table, fname2, data=data2, /silent
   read_table, fname3, data=data3, /silent
   read_table, fname4, data=data4, /silent
   read_table, fname5, data=data5, /silent
   read_table, fname6, data=data6, /silent
   read_table, fname7, data=data7, /silent
   read_table, fname8, data=data8, /silent
   read_table, fname9, data=data9, /silent
   read_table, fname10, data=data10, /silent
   read_table, fname11, data=data11, /silent
   read_table, fname12, data=data12, /silent
   read_table, fname13, data=data13, /silent
;
   pmra1=data1.pmra
   pmra2=data2.pmra
   pmra3=data3.pmra
   pmra4=data4.pmra
   pmra5=data5.pmra
   pmra6=data6.pmra
   pmra7=data7.pmra
   pmra8=data8.pmra
   pmra9=data9.pmra
   pmra10=data10.pmra
   pmra11=data11.pmra
   pmra12=data12.pmra
   pmra13=data13.pmra
;
   pmdec1=data1.pmdec
   pmdec2=data2.pmdec
   pmdec3=data3.pmdec
   pmdec4=data4.pmdec
   pmdec5=data5.pmdec
   pmdec6=data6.pmdec
   pmdec7=data7.pmdec
   pmdec8=data8.pmdec
   pmdec9=data9.pmdec
   pmdec10=data10.pmdec
   pmdec11=data11.pmdec
   pmdec12=data12.pmdec
   pmdec13=data13.pmdec
   
;
   pmra=[pmra1,pmra2,pmra3,pmra4,pmra5,pmra6,pmra7,$
         pmra8,pmra9,pmra10,pmra11,pmra12,pmra13]
   pmdec=[pmdec1,pmdec2,pmdec3,pmdec4,pmdec5,pmdec6,pmdec7,$
          pmdec8,pmdec9,pmdec10,pmdec11,pmdec12,pmdec13]
endif
;
if keyword_set(open) then begin
; Read and plot stars from Wright et al 2016 proper motion survey
   fname1='/home/danryb/Cygnus/data/ProperMotions/tests/open_82_0/open1.dat'
   fname2='/home/danryb/Cygnus/data/ProperMotions/tests/open_82_0/open2.dat'
   fname3='/home/danryb/Cygnus/data/ProperMotions/tests/open_82_0/open3.dat'
   fname4='/home/danryb/Cygnus/data/ProperMotions/tests/open_82_0/open4.dat'
   data1=' '
   data2=' '
   data3=' '
   data4=' '
   read_table, fname1, data=data1, /silent
   read_table, fname2, data=data2, /silent
   read_table, fname3, data=data3, /silent
   read_table, fname4, data=data4, /silent
;   
   pmra1=data1.pmra
   pmra2=data2.pmra
   pmra3=data3.pmra
   pmra4=data4.pmra
;
   pmdec1=data1.pmdec
   pmdec2=data2.pmdec
   pmdec3=data3.pmdec
   pmdec4=data4.pmdec
;
   pmra=[pmra1,pmra2,pmra3,pmra4]
   pmdec=[pmdec1,pmdec2,pmdec3,pmdec4]
endif
;
if keyword_set(ob1) or keyword_set(ob2) or $
   keyword_set(ob9) or keyword_set(open) then begin
   print,"Avg pmra     ",avg(abs(pmra))
   print,"Avg pmdec   ",avg(abs(pmdec))
   print,"Median pmra  ",median(abs(pmra))
   print,"Median pmdec",median(abs(pmdec))
   pm=sqrt(pmra^2+pmdec^2)
   print,"Avg pm     ",avg(pm)
   print,"Median pm  ",median(pm)
   print,"Stddev pm  ",stddev(pm)
   pm=pm[sort(pm)]
   print,".741(IQR)  ",.741*(pm[3*n_elements(pm)/4]-pm[n_elements(pm)/4])
endif
;
binsize=1
if keyword_set(rahist) then begin
   hist_plot,pmra,binsize=binsize,nbins=40,xtitle="",ytitle="N",title="",$
             charsize=2,charthick=2,xthick=2,ythick=2
endif
if keyword_set(dechist) then begin
   hist_plot,pmdec,binsize=binsize,nbins=40,xtitle="",ytitle="N",title="",$
             charsize=2,charthick=2,xthick=2,ythick=2
endif
if keyword_set(vhist) then begin
   hist_plot,pm,binsize=binsize,nbins=40,xtitle="",ytitle="N",title="",$
             charsize=2,charthick=2,xthick=2,ythick=2
endif
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
