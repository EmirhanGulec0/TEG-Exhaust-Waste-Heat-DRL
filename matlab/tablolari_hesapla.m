%% TABLOLARI_HESAPLA  n = 1–8 seri TEG için P_net(v, Tg_etkin) tablolarını hesaplar
%  Sürüş çevrimi betikleri (s3, s4) ve Simulink modeli bu tabloları kullanır.
%  Sonuç: pnet_tablolari.mat  (MATLAB'da birkaç saniye, Octave'da birkaç dakika sürer)
%  Author: Emirhan
p = teg_param();
TB = cell(1,8);
for n = 1:8
    TB{n} = pnet_tablosu(n, p);
    fprintf('n = %d tablosu hazır\n', n);
end
save('-v7', 'pnet_tablolari.mat', 'TB');
