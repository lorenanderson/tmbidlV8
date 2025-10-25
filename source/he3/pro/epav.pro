pro epav,nrx1=nrx1,nrx2=nrx2,npol=npol,auto=auto,help=help
;+
; NAME:
;       EPAV
;
;   epav     Make epoch average with editing capability.
;   ----     Defaults to !this_epoch or promts for it.
;            Asks to set SOURCE and LINE ID. 
;            Asks if you want to do a new source.
;
;            ====================================================
;            Syntax: epav,nrx1=nrx1,nrx2=nrx2,npol=npol,auto=auto
;            ====================================================
;
;         nrx1: first rx to average (1-8; default=1)
;         nrx2: second rx to average (1-8; default=8)
;         npol: polarizations to process (LL, RR, XX, YY, cir, lin, L+R, X+Y)
;               (cir-> both LL,RR; lin-> both XX,RR; default 'cir')
;               If npol not input defaults to LL and RR averages
;                       else npol=1 -> LL
;                                 2 -> RR
;                                 3 -> RR+LL
;
;         auto: SKIPS processing of individual spectra, a batch
;               feature
;         help: gives this help
;-
; V5.0 July 2007
;
; V6.1 02 Apr 2011 tmb  adapted for 3He GBT filler program
;      19 Apr 2011 tmb  fixed L+R avg bug for NSAVE 
;      01 Jul 2011 tmb  added RFI excision capability 
;      07 Jul 2011 tmb  added ability to epav by rx no
;                       fixed x RFI bug.
;      06 Sep 2011 tmb  added /auto KeyWord
;      10 Jun 2012 tmb  BEWARE there is a bug when you do not use /auto
;                       the individual sidereal passes plus the epoch
;                       average are averaged when the L+R average is
;                       made...
;                       tmb has not been able to find it. 
;      10 Aug 2012 tmb  so he has changed the default processing
;                       to be LL and RR only 
;                       tweaked type to 'EPAVE_XXX'
;      24 Aug 2012 tmb  fixed bug to take account for rx missing entirely 
;-
if KeyWord_Set(help) then begin & get_help,'epav' & return & end 
;
on_error,2
compile_opt idl2
;
bmark=!bmark            ; turn off nregion display
!bmark=0 
flag=!flag              ; turn on flag for hdr info
!flag=1
;
; set the defaults
;
if ~keyword_set(nrx1) then nrx1=1
if ~keyword_set(nrx2) then nrx2=8
if ~keyword_set(npol) then npol=0
;print,nrx1,nrx2,npol
; check that the rx order is correct
if nrx2 lt nrx1 then begin
                      print,'nrx2 (second parameter) >= nrx1 (first parameter)'
                      return
                      end
;
if npol lt 0 or npol gt 3 then begin
   print,'Polarization Set Error!!! => Syntax: epav,npol=npol'
   print,'                             ======================'
   print,'npol=0 -> process LL and RR'
   print,'     1 ->         LL only'
   print,'     2 ->         RR only'
   print,'     3 ->         LL+RR only'
   return
end
;
case npol of
             0: begin
                imin=1 & imax=2 &  ;  <==  DEFAULT            
                end
             1: begin
                imin=1 & imax=1 &
                end
             2: begin
                imin=2 & imax=2 &
                end
             3: begin
                imin=3 & imax=3 &
                end
         else : begin
                print, 'Invalid Polarization processing choice.'
                return
               end
endcase
;
pol=['*','LL  ','RR  ','*','L+R']
llabel=['HE3a','A91 ','B115','A92 ','HE3b','HE++','G131','G132']
llabel=['rx1','rx2','rx3','rx4','rx5','rx6','rx7','rx8']
;
print,'Data epoch is: '+string(!this_epoch)+' is this OK? (y/n)'
pause,c_ans
if c_ans ne 'y' then begin
   epoch=''
   read,epoch,prompt='Set Data Epoch: '
   !this_epoch=byte(epoch)
endif
;
this_epoch=string(!this_epoch)
;
another_source:
;
print,'Source Name= no quotes necessary'
src=''
read,src,prompt='Set Source Name: '
setsrc,src
;
for itrans=nrx1,nrx2 do begin ;start transition loop
;    print,'Line ID, nx for Next, q for quit = (Valid Choices Line IDs are:)'
;    print,llabel
;    id=''
;    read,id,prompt='enter Line ID, nx, or q (for quit): '
;    if id eq 'q' then return
;    if id eq 'nx' then begin
;        id=llabel[itrans-1]
;    end
    id=llabel[itrans-1] 
    setid,id
;
    for i=imin,imax do begin   ; start polarization loop
        settype,'S'
        poli=pol[i]
        setpol,poli
;       special treatment for L+R average
        if i eq 3 then begin  ; set to L+R
           pol4=pol[4] & tagpol,pol4
        end
;
        clrstk
        selectns
;       if STACK is empty loop back
        if !acount eq 0 then begin & print,'No data for this search !' & goto,pol_loop & endif
;
        editstk       ; do some editing
        tellstk
;      
        if keyword_set(auto) then daze,auto=auto else daze
;
        tagtype,'EPAVE'+'_'+this_epoch        
        xx
        rrlflag
        !lastns=!lastns+1
        lastns=!lastns
;
        print,'Save in NSAVE= '+fstring(lastns,'(i4)')+' ? (y or n)'  
        ans=get_kbrd(1)
        case ans of
            'y': begin
                putavns,lastns
            end
            else : begin
                print, 'Enter new NSAVE location (<0 aborts)'
                read,lastns
                if (lastns lt 0) then begin
                    print,'Data NOT saved!'
                    goto, pol_loop
                end
                putavns,lastns
                !lastns=lastns
            end
        endcase
;
        pol_loop:
    end   ; end polarization loop
;
;
end                             ;  end transition loop
;

print,'Do you want to process another source? (y/n)'
ans=get_kbrd(1)
case ans of 
            'y': goto, another_source
          else : goto, out
endcase

;
out:
!bmark=bmark     ;  restore bmark  to initial state
!flag=flag       ;  restore flag to initial state
;
return
end

