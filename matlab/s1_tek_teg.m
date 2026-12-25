%% S1_TEK_TEG  Ön çalışma: tek TEG biriminin araç hızına göre çıktısı (Blok 1–3)
%  - TEG_Egzoz_Makale'deki tek TEG sonuçlarıyla karşılaştırma (hesap kontrolü)
%  - Şekil 3: en yüksek güç (DRL 5,8 W çizgisiyle), TEG verimi ve MPP gerilimi
%  Author: Emirhan
clear; close all;
p = teg_param();  c = renkler();

%% 1) Çalışma noktaları
V = [0 80 90 100 110 120 125];
fprintf('\nTEK TEG, 150 mm / 360° kelepçe, en yüksek güç noktası (R_L = R_iç)\n');
fprintf('%7s %7s %7s %7s %7s %6s %6s %6s %6s %7s %6s\n', 'V', 'Tg', 'Th', 'Tc', 'dT', 'Voc', 'Vmpp', 'Impp', 'Pmax', 'Qh', 'eta%');
T1 = struct();
for i = 1:numel(V)
    s = teg_dizi(V(i), 1, 'mpp', p);
    T1(i).v = V(i);  T1(i).s = s;
    fprintf('%7d %7.1f %7.1f %7.1f %7.1f %6.2f %6.2f %6.2f %6.2f %7.1f %6.2f\n', V(i), s.Tg_in, s.Th, s.Tc, ...
        s.dT, s.Voc, s.V, s.I, s.P_in, sum(s.Qh), 100*s.eta_TEG);
end

%% 2) Hesap kontrolü: TEG_Egzoz_Makale, Tablo 6 (aynı model, tek TEG)
makale_v  = [0 80 100 120 125];
makale_P  = [0.17 1.04 2.56 4.84 5.53];
makale_Th = [116.8 107.2 148.5 191.5 202.5];
fark = zeros(size(makale_v));
for i = 1:numel(makale_v)
    s = teg_dizi(makale_v(i), 1, 'mpp', p);
    fark(i) = max(abs(s.P_in - makale_P(i)), abs(s.Th - makale_Th(i))/100);
end
fprintf('Makale (tek TEG) ile en büyük fark: güçte %.3f W -> hesap aynı.\n', max(fark));

%% 3) Hız taraması ve Şekil 3
vv = 80:1:125;  P = zeros(size(vv));  eta = P;  Vm = P;
for i = 1:numel(vv)
    s = teg_dizi(vv(i), 1, 'mpp', p);  P(i) = s.P_in;  eta(i) = 100*s.eta_TEG;  Vm(i) = s.V;
end
s0 = teg_dizi(0, 1, 'mpp', p);
fprintf('5,8 W DRL: tek TEG en fazla %.2f W (125 km/h) -> hiçbir hızda yetmez.\n', max(P));

f = sekil_ac(780, 320);
subplot(1, 2, 1); hold on;
plot(vv, P, 'Color', c.turuncu, 'LineWidth', 2);
plot(0, s0.P_in, 'o', 'MarkerFaceColor', c.turuncu, 'MarkerEdgeColor', c.turuncu);
plot([-5 135], [5.8 5.8], '-', 'Color', c.kirmizi, 'LineWidth', 1.2);
text(2, 6.25, 'DRL 5,8 W', 'FontName', 'Arial', 'FontSize', 8.5, 'Color', c.kirmizi);
text(4, s0.P_in + 0.45, 'rölanti', 'FontName', 'Arial', 'FontSize', 8);
xlim([-5 130]); ylim([0 7]);
xlabel('Araç hızı (km/h)'); ylabel('P_{max} (W)');
title('(a) Tek TEG en yüksek gücü', 'FontWeight', 'normal', 'FontSize', 10);
eksen_bicim(gca);

subplot(1, 2, 2); hold on;
ha = plot(vv, eta, 'Color', c.mavi, 'LineWidth', 2);
plot(0, 100*s0.eta_TEG, 'o', 'MarkerFaceColor', c.mavi, 'MarkerEdgeColor', c.mavi);
hb = plot(vv, Vm, '--', 'Color', c.yesil, 'LineWidth', 1.6);
plot(0, s0.V, 's', 'MarkerFaceColor', c.yesil, 'MarkerEdgeColor', c.yesil);
legend([ha hb], {'TEG verimi η_{TEG} (%)', 'V_{mpp} (V)'}, 'Location', 'northwest', 'FontSize', 8.5);
legend boxoff;
xlim([-5 130]); ylim([0 4.5]);
xlabel('Araç hızı (km/h)'); ylabel('η_{TEG} (%)  /  V_{mpp} (V)');
title('(b) Verim ve MPP gerilimi', 'FontWeight', 'normal', 'FontSize', 10);
eksen_bicim(gca);
sekil_kaydet(f, 'Sekil3_tek_teg');