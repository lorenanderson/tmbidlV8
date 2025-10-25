;+
; NAME:
;   SETCONFIG
;
;            ============================================
;            Syntax: setconfig, configuration_#,help=help
;            ============================================
;
;   setconfig  Sets the correlator configuration for automatic 
;   ---------  flagging of spectral transitions in CHANnel space.
;
; V5.1 17jul08 tmb 
;
; V6.1 05feg11 tmb setup structure of many new configurations 
;
;-
pro setconfig,config_num
;
on_error,2
;
npar = n_params(0)
;
menu: if npar eq 0 or KeyWord_Set(help) then begin
      print
      print,'Set the Correlator configuration for line flagging:'
      print,'==========================
      print,'Syntax: setconfig,config_#'
      print,'=========================='
      print
      print,'config_# = 0 for GBT 3-Helium flags'
      print,'         = 1 for GBT 7-alpha (X-band) flags'
      print,'         = 2 for GBT 7-alpha (C-band) flags'
      print,'         = 3 for ARECIBO 3-Helium flags'
      print,'         = 4 = testm3 for GBT 3-Helium'
      print,'         = 5 = not yet implemented'
      print
      end
;
case config_num of 
                  0: !config = 0 
                  1: !config = 1
                  2: !config = 2
                  3: !config = 3
                  4: !config = 4
                  5: !config = 5
               else: begin
                     print,'CORRELATOR CONFIGURATION NOT SUPPORTED !!!'
                     return
                     end
endcase
;
return                                                
end 


