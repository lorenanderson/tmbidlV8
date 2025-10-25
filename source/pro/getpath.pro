pro getpath, MORE=more
;+
; NAME:
;       GETPATH
;     
; PURPOSE:
;       To print out the current !path system variable as a list
;       of directories, rather than a character-separated string.
;     
; CALLING SEQUENCE:
;       GETPATH [,/MORE]
;     
; INPUTS:
;       None.
;     
; OUTPUTS:
;       None.
;
; KEYWORDS:
;       MORE : Set this keyword to list !PATH in style of MORE.
;
; COMMON BLOCKS:
;       None.
;
; SIDE EFFECTS:
;       The entire IDL path is printed to the screen.
;
; NOTES:
;       Tested for UNIX and Linux.
;
; MODIFICATION HISTORY:
;       Written Tim Robishaw, Berkeley 18 Feb 2002
;	Fixed to write to /dev/tty. T. Robishaw  01 Nov 2006
;-

; EXTRACT THE !PATH INTO A STRING ARRAY...
path = strsplit(!path, ':', /EXTRACT)
pathlen = N_elements(path)

; OPEN THE TERMINAL FOR WRITING...
openw, unit, '/dev/tty', /GET_LUN, MORE=keyword_set(MORE)

for i = 0, pathlen-1 do printf, unit, path[i]

; FREE THE LOGICAL UNIT NUMBERS...
free_lun, unit

end; getpath
