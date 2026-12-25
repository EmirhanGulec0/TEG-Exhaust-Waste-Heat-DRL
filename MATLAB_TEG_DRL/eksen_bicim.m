function eksen_bicim(ax)
%EKSEN_BICIM  Tüm grafiklerde ortak eksen biçimi.
if nargin < 1, ax = gca; end
set(ax, 'FontName', 'Arial', 'FontSize', 10, 'Box', 'off', 'LineWidth', 0.8, ...
    'XColor', [0.25 0.25 0.25], 'YColor', [0.25 0.25 0.25], 'TickDir', 'out');
grid(ax, 'on');
set(ax, 'GridColor', [0.85 0.85 0.85], 'GridAlpha', 1);
end
