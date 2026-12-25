%% S4_CO2  Egzoz enerjisinden yararlanma oranı ve kaçınılan CO2 (AB eko-inovasyon yöntemi)
%  Alternatörden çekilmeyen elektrik = DRL'nin TEG'den karşılanan enerjisi (E_DRL,TEG)
%    Yakıt: dFC = E_DRL,TEG / eta_A · V_Pe ;   CO2: dCO2 = dFC · CF      (AB 2016/587)
%    eta_A = 0,67; dizel V_Pe = 0,220 l/kWh, CF = 2640 g/l; benzin 0,264 l/kWh, 2330 g/l
%  Yararlanma: phi_isi = Q_h,top / Q_egz,  phi_el = E_net / Q_egz,  Q_egz = ṁ cp (Tg − T_amb)
%  Şekil 8: (a) 100 km/h'te enerji akışı (n = 1 ve 4), (b) senaryolara göre CO2
%  Author: Emirhan
clear; close all;
p = teg_param();  c = renkler();
load('pnet_tablolari.mat', 'TB');
if exist('sonuc_surus.mat', 'file'), load('sonuc_surus.mat', 'pay58'); else, s3_wltc_yedek_pil; end
wltc = wltc_sinif3b();
sen = {wltc, [wltc; 110*ones(1800,1)], 120*ones(3600,1)};
gCO2_Wh = 1/1000/p.eta_A*p.VPe_dizel*p.CF_dizel;          % g CO2 / Wh elektrik (dizel)
gCO2_Wh_b = 1/1000/p.eta_A*p.VPe_benzin*p.CF_benzin;      % benzin
fprintf('\n1 Wh elektrik = %.3f g CO2 (dizel), %.3f g CO2 (benzin)\n', gCO2_Wh, gCO2_Wh_b);

fprintf('\nEGZOZ ENERJİSİNDEN YARARLANMA VE CO2 (dizel referans araç)\n');
fprintf('%2s | %8s %8s %8s %9s | %8s %8s %8s | %7s %7s %7s | %8s %8s\n', 'n', 'Qegz100', 'Qh100', 'Pnet100', 'yakit%', ...
    'phiQ_S1', 'phiE_S1', 'E_DRL_S1', 'g/km S1', 'g/km S2', 'g/km S3', 'kg/yil', 'l/yil');
R = zeros(4, 12);
for n = 1:4
    s = teg_dizi(100, n, 'donusturucu', p);
    g = zeros(1,3);
    for k = 1:3
        cc = cevrim_ciktisi(sen{k}, TB{n}, p, p.T_rol);
        E_DRL_TEG = pay58(n,k)*p.P_DRL*numel(sen{k})/3600;      % Wh/sürüş
        g(k) = E_DRL_TEG*gCO2_Wh/cc.km;
        if k == 1, phiQ = cc.E_Qh/cc.E_egz; phiE = cc.E_TEG/cc.E_egz; E1 = E_DRL_TEG; end
    end
    kg = g(1)*p.km_yil/1000;  litre = kg*1000/p.CF_dizel;
    R(n,:) = [s.Q_egz sum(s.Qh) s.P_net 100*s.P_net/s.e.Q_yakit 100*phiQ 100*phiE E1 g kg litre];
    fprintf('%2d | %8.0f %8.0f %8.2f %9.4f | %8.2f %8.3f %8.2f | %7.3f %7.3f %7.3f | %8.2f %8.2f\n', n, R(n,:));
end
fprintf('(Q, P: W;  phi: %%;  E_DRL_S1: TEG''den DRL''ye giden enerji, Wh/çevrim;  yıllık: %d km, S1)\n', p.km_yil);
fprintf('AB eko-inovasyon eşiği 1 g CO2/km ile karşılaştırma (n=4, S2): eşiğin %.0f katı altında\n', 1/R(4,9));

%% Şekil 8
f = sekil_ac(780, 330);
subplot(1, 2, 1);
s1 = teg_dizi(100, 1, 'donusturucu', p);  s4 = teg_dizi(100, 4, 'donusturucu', p);
Y = [s1.e.Q_yakit s4.e.Q_yakit; s1.Q_egz s4.Q_egz; sum(s1.Qh) sum(s4.Qh); s1.P_in s4.P_in; s1.P_net s4.P_net];
Y = flipud(Y);  hold on;  set(gca, 'XScale', 'log');
hb = zeros(1,2);  rk = {c.turuncu, c.mavi};
for i = 1:5
    for j = 1:2
        y0 = i + (j - 1.5)*0.38 - 0.18;  y1 = y0 + 0.36;
        hb(j) = patch([1 Y(i,j) Y(i,j) 1], [y0 y0 y1 y1], rk{j}, 'EdgeColor', [0.3 0.3 0.3]);
        if Y(i,j) < 100, et = strrep(sprintf('%.1f', Y(i,j)), '.', ','); else, et = sprintf('%.0f', Y(i,j)); end
        text(Y(i,j)*1.3, (y0 + y1)/2, et, 'FontName', 'Arial', 'FontSize', 7);
    end
end
set(gca, 'YTick', 1:5, 'YTickLabel', fliplr({'Yakıt gücü', 'Egzoz ısısı', 'TEG''lerden ısı', 'TEG elektriği', 'Net çıkış'}));
xlim([1 1e6]);  ylim([0.4 5.6]);  xlabel('Güç (W, logaritmik)');
legend(hb, {'n = 1', 'n = 4'}, 'Location', 'southeast', 'FontSize', 8.5); legend boxoff;
title('(a) 100 km/h''te enerji akışı', 'FontWeight', 'normal', 'FontSize', 10);
eksen_bicim(gca);  set(gca, 'XMinorGrid', 'off', 'XTick', [1 10 100 1e3 1e4 1e5 1e6]);
subplot(1, 2, 2);
b = bar(1:4, R(:, 8:10), 0.85);
set(b(1), 'FaceColor', c.turuncu);  set(b(2), 'FaceColor', c.mavi);  set(b(3), 'FaceColor', c.yesil);
set(gca, 'XTick', 1:4);  xlabel('Seri TEG sayısı n');  ylabel('Kaçınılan CO_2 (g/km)');
legend({'S1 WLTC', 'S2 WLTC + 110 km/h', 'S3 120 km/h'}, 'Location', 'northwest', 'FontSize', 8); legend boxoff;
title('(b) DRL enerjisinden kaçınılan CO_2', 'FontWeight', 'normal', 'FontSize', 10);
eksen_bicim(gca);
sekil_kaydet(f, 'Sekil8_enerji_co2');
save('-v7', 'sonuc_co2.mat', 'R', 'gCO2_Wh', 'gCO2_Wh_b');
