%% S3_WLTC_YEDEK_PIL  Sürüş senaryolarında DRL enerjisinin TEG'den karşılanan payı
%  S1: WLTC Sınıf 3b (1800 s, 23,3 km)        – karma/şehir içi sürüş
%  S2: WLTC + 30 dk 110 km/h                   – şehirlerarası
%  S3: 60 dk 120 km/h                          – otoyol
%  Yedek pil (4S LiFePO4, 19,2 Wh) ve 3 modlu enerji yönetimi; aynı sürüş her gün
%  tekrarlanır, son 10 günün ortalaması alınır. Isıl gecikme tau = 120 s (İP3'te ölçülecek).
%  Şekil 7: (a) n'e göre karşılama payı, (b) S2'de hız, TEG çıkışı ve pil SOC'si
%  Author: Emirhan
clear; close all;
p = teg_param();  c = renkler();
if exist('pnet_tablolari.mat', 'file')
    load('pnet_tablolari.mat', 'TB');
else
    tablolari_hesapla;  load('pnet_tablolari.mat', 'TB');
end
wltc = wltc_sinif3b();
sen = {wltc, [wltc; 110*ones(1800,1)], 120*ones(3600,1)};
sen_ad = {'S1 WLTC', 'S2 WLTC+30dk 110', 'S3 60dk 120'};
nmax = numel(TB);
pay58 = zeros(nmax, 3);  pay158 = zeros(nmax, 3);  E = zeros(nmax, 3);
for n = 1:nmax
    for k = 1:3
        cc = cevrim_ciktisi(sen{k}, TB{n}, p, p.T_rol);
        E(n, k) = cc.E_TEG;
        o = periyodik_rejim(cc.P, p, p.P_DRL);    pay58(n, k) = o.pay;
        o = periyodik_rejim(cc.P, p, p.P_DRL2);   pay158(n, k) = o.pay;
    end
end
fprintf('\nDRL ENERJİSİNİN TEG''DEN KARŞILANAN PAYI (%%), yedek pil ile, tau = %d s\n', p.tau);
fprintf('%3s %9s %9s %9s | %9s %9s | %8s %8s\n', 'n', 'S1 5,8W', 'S2 5,8W', 'S3 5,8W', 'S1 15,8W', 'S2 15,8W', 'E_S1 Wh', 'E_S2 Wh');
for n = 1:nmax
    fprintf('%3d %9.1f %9.1f %9.1f | %9.1f %9.1f | %8.2f %8.2f\n', n, 100*pay58(n,:), 100*pay158(n,1:2), E(n,1), E(n,2));
end
fprintf('DRL ihtiyacı: S1 %.2f Wh, S2 %.2f Wh, S3 %.2f Wh\n', p.P_DRL*1800/3600, p.P_DRL*3600/3600, p.P_DRL*3600/3600);
% ısıl gecikmenin etkisi (kararlı hal karşılaştırması)
p0 = p;  p0.tau = 1;
for n = [1 4]
    cc0 = cevrim_ciktisi(wltc, TB{n}, p0, p.T_rol);  cc = cevrim_ciktisi(wltc, TB{n}, p, p.T_rol);
    fprintf('n=%d WLTC net enerji: kararlı hal %.2f Wh, tau=120 s %.2f Wh (%.0f%% düşük)\n', n, cc0.E_TEG, cc.E_TEG, 100*(1-cc.E_TEG/cc0.E_TEG));
end

%% Şekil 7
nsec = 3;      % >>> SEÇİM: zaman grafiği için TEG sayısı
f = sekil_ac(780, 340);
subplot(1, 2, 1); hold on;
b = bar(1:nmax, 100*pay58, 0.9);
set(b(1), 'FaceColor', c.turuncu);  set(b(2), 'FaceColor', c.mavi);  set(b(3), 'FaceColor', c.yesil);
legend({'S1 WLTC', 'S2 WLTC + 30 dk 110 km/h', 'S3 60 dk 120 km/h'}, 'Location', 'northwest', 'FontSize', 8); legend boxoff;
xlim([0.4 nmax+0.6]);  ylim([0 145]);  set(gca, 'XTick', 1:nmax, 'YTick', 0:20:100);
xlabel('Seri TEG sayısı n'); ylabel('DRL enerjisinin TEG payı (%)');
title('(a) 5,8 W DRL, yedek pil ile', 'FontWeight', 'normal', 'FontSize', 10);
eksen_bicim(gca);
cc = cevrim_ciktisi(sen{2}, TB{nsec}, p, p.T_rol);
durum.SOC = 0.5;  durum.mod3 = false;
for g = 1:20, [r, durum] = surus_simulasyonu(cc.P, p, p.P_DRL, durum); end
t = cc.t/60;
subplot(3, 2, 2); plot(t, cc.v, 'Color', c.gri, 'LineWidth', 1); ylabel('v (km/h)'); xlim([0 60]); ylim([0 140]); set(gca, 'YTick', [0 60 120]);
title(sprintf('(b) S2, n = %d', nsec), 'FontWeight', 'normal', 'FontSize', 10); eksen_bicim(gca);
subplot(3, 2, 4); hold on; plot(t, cc.P, 'Color', c.turuncu, 'LineWidth', 1.2);
plot([0 60], [p.P_DRL p.P_DRL], '-', 'Color', c.kirmizi); ylabel('P_{TEG} (W)'); xlim([0 60]); ylim([0 12]); set(gca, 'YTick', [0 6 12]); eksen_bicim(gca);
subplot(3, 2, 6); plot(t, 100*r.SOC, 'Color', c.mavi, 'LineWidth', 1.4); ylabel('SOC (%)'); xlim([0 60]);
yl = [10*floor(min(100*r.SOC)/10) 10*ceil(max(100*r.SOC)/10)]; ylim(yl); set(gca, 'YTick', yl(1):10:yl(2));
xlabel('Süre (dk)'); eksen_bicim(gca);
sekil_kaydet(f, 'Sekil7_surus_pil');
save('-v7', 'sonuc_surus.mat', 'pay58', 'pay158', 'E');
