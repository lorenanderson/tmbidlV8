PRO draw_beam, xcenter, ycenter, radius, nlines = nlines, _extra = extra

IF N_Elements(nlines) EQ 0 THEN nlines = 7.
s = radius / ((float(nlines)+1)/2)
max = floor(radius/s)
theta = asin(s*findgen(max+1) / radius)+!pi/4.

; Top half
xy = cv_coord(from_polar = transpose([[theta], [replicate(radius, N_Elements(theta))]]), /to_rect)
xy2 = cv_coord(from_polar = transpose([[3*!pi/2. - theta], [replicate(radius, N_Elements(theta))]]), /to_rect)
FOR i = 0, max-1 DO oplot, [xy[0, i]+xcenter, xy2[0, i]+xcenter], [xy[1, i]+ycenter, xy2[1, i]+ycenter], _extra = extra

; Bottom half
xy = cv_coord(from_polar = transpose([[!pi/2 - theta], [replicate(radius, N_Elements(theta))]]), /to_rect)
xy2 = cv_coord(from_polar = transpose([[!pi + theta], [replicate(radius, N_Elements(theta))]]), /to_rect)
FOR i = 0, max-1 DO oplot, [xy[0, i]+xcenter, xy2[0, i]+xcenter], [xy[1, i]+ycenter, xy2[1, i]+ycenter], _extra = extra

; Draw circle
circle = kang_circle(xcenter, ycenter, radius)
oplot, circle[0, *], circle[1, *], _extra = extra

END
