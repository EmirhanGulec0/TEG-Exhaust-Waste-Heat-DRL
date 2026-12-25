function sekil_kaydet(f, ad)
%SEKIL_KAYDET  Şekli 'sekiller' klasörüne 200 dpi PNG olarak kaydeder (MATLAB ve Octave).
if ~exist('sekiller', 'dir'), mkdir('sekiller'); end
set(f, 'PaperPositionMode', 'auto', 'Color', 'w', 'InvertHardcopy', 'off');
print(f, '-dpng', '-r200', fullfile('sekiller', [ad '.png']));
fprintf('  kaydedildi: sekiller/%s.png\n', ad);
end
