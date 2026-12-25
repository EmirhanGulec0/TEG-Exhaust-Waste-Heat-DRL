function kutu(x, y, w, h, metin, renk, fs)
%KUTU  Şemalarda köşesi yuvarlatılmış, ortası yazılı kutu (veri koordinatları).
if nargin < 7, fs = 9; end
rectangle('Position', [x y w h], 'Curvature', 0.12, 'FaceColor', renk, ...
          'EdgeColor', [0.25 0.25 0.25], 'LineWidth', 0.9);
text(x + w/2, y + h/2, metin, 'HorizontalAlignment', 'center', ...
     'VerticalAlignment', 'middle', 'FontName', 'Arial', 'FontSize', fs);
end
