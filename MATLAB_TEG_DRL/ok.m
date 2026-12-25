function ok(x1, y1, x2, y2, renk, kalinlik, uc)
%OK  (x1,y1)'den (x2,y2)'ye ok çizer (çizgi + dolu üçgen uç). Eksen eşit ölçekli olmalı.
if nargin < 5 || isempty(renk), renk = [0.2 0.2 0.2]; end
if nargin < 6 || isempty(kalinlik), kalinlik = 1.2; end
if nargin < 7 || isempty(uc), uc = 1.6; end
L = hypot(x2 - x1, y2 - y1);  ux = (x2 - x1)/L;  uy = (y2 - y1)/L;
xb = x2 - uc*ux;  yb = y2 - uc*uy;
line([x1 xb], [y1 yb], 'Color', renk, 'LineWidth', kalinlik);
px = [x2, xb - 0.45*uc*uy, xb + 0.45*uc*uy];
py = [y2, yb + 0.45*uc*ux, yb - 0.45*uc*ux];
patch(px, py, renk, 'EdgeColor', renk);
end
