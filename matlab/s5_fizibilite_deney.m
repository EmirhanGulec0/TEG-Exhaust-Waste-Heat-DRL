%% S5_FIZIBILITE_DENEY  Tek TEG fizibilite deneyinin model tahminleri (deneyden ÖNCE)
%  Düzenek: silindirik rezistans ısıtıcı -> 360° bakır kelepçe -> TEG -> soğutma bloğu (+ fan)
%  - Araç eşdeğeri deney noktaları: T1 hedefi = araç modelindeki boru dış yüzeyi sıcaklığı,
%    fan hızı = araç altı etkin hava hızı (ortam 25 °C laboratuvar)
%  - Isıtıcı gücü, beklenen V_oc, P_max, TEG verimi ve LED'in yanma eşikleri
%  Şekil 5: (a) P_max – bakır sıcaklığı (3 fan hızı) ve LED eşikleri, (b) V–I ve P–I eğrileri
%  Author: Emirhan
clear; close all;
p = teg_param();  c = renkler();
eta_yuks = 0.80;          % >>> SEÇİM: deneyde kullanılacak yükseltici modülün verimi (varsayım)
P_LED = [1 3 5.8];        % >>> SEÇİM: denenecek LED yükleri [W]

%% 1) Araç eşdeğeri deney noktaları
Vd = [0 80 100 120 125];  ad = {'Rölanti', '80 km/h', '100 km/h', '120 km/h', '125 km/h'};
fprintf('\nTEK TEG DENEY NOKTALARI (model tahmini, laboratuvar 25 °C)\n');
fprintf('%-9s %7s %6s | %7s %7s %6s %6s %6s %6s %6s %7s\n', 'Durum', 'T1 (C)', 'v m/s', 'Th', 'Tc', 'Voc0', 'Vmpp', 'Impp', 'Pmax', 'eta%', 'Pisit W');
D = zeros(numel(Vd), 11);
for i = 1:numel(Vd)
    s = teg_dizi(Vd(i), 1, 'mpp', p);
    r = isil_direncler(s.Tg_in, s.e.mdot, s.e.v_hava, p);
    T1 = s.Tg_in - sum(s.Qh)*(r.R_g + r.R_boru);
    d = deney_modeli(T1, s.e.v_hava, 'mpp', p);
    d0 = deney_modeli(T1, s.e.v_hava, 'acik', p);
    D(i,:) = [T1 s.e.v_hava d.Th d.Tc d0.Voc d.V d.I d.P 100*d.eta_TEG d.P_isitici s.P_in];
    fprintf('%-9s %7.1f %6.1f | %7.1f %7.1f %6.2f %6.2f %6.2f %6.2f %6.2f %7.0f\n', ad{i}, D(i,1:10));
end
fprintf('Not: Araçta (ortam 35 °C) aynı noktalarda P_max = %s W.\n', sprintf('%.2f ', D(:,11)));

%% 2) Bakır sıcaklığı taraması ve LED eşikleri
Tcu = 80:5:230;  vf = [0 4 8];  Pm = zeros(numel(vf), numel(Tcu));
for j = 1:numel(vf)
    for i = 1:numel(Tcu)
        d = deney_modeli(Tcu(i), vf(j), 'mpp', p);  Pm(j,i) = d.P;
    end
end
fprintf('\nLED''İN YANDIĞI EN DÜŞÜK BAKIR SICAKLIĞI (yükseltici verimi %.2f)\n', eta_yuks);
for k = 1:numel(P_LED)
    fprintf('  %4.1f W LED: ', P_LED(k));
    for j = 1:numel(vf)
        i = find(eta_yuks*Pm(j,:) >= P_LED(k), 1);
        if isempty(i), fprintf('fan %d m/s: >230 °C   ', vf(j)); else, fprintf('fan %d m/s: %3d °C   ', vf(j), Tcu(i)); end
    end
    fprintf('\n');
end

%% Şekil 5
f = sekil_ac(780, 330);
subplot(1, 2, 1); hold on;
hs = zeros(1, numel(vf));
for j = 1:numel(vf)
    hs(j) = plot(Tcu, Pm(j,:), 'Color', c.seri{j}, 'LineWidth', 1.8);
end
for k = 1:numel(P_LED)
    y = P_LED(k)/eta_yuks;
    plot([80 230], [y y], ':', 'Color', c.gri, 'LineWidth', 1.1);
    text(228, y + 0.3, sprintf('%.1f W LED', P_LED(k)), 'FontName', 'Arial', 'FontSize', 7.5, 'Color', c.gri, 'HorizontalAlignment', 'right');
end
legend(hs, {'fan yok (0 m/s)', '4 m/s', '8 m/s'}, 'Location', 'northwest', 'FontSize', 8); legend boxoff;
xlim([80 230]);  ylim([0 9]);
xlabel('Bakır kelepçe sıcaklığı T1 (°C)');  ylabel('Tek TEG P_{max} (W)');
title('(a) Isıtıcı ayarına göre TEG gücü', 'FontWeight', 'normal', 'FontSize', 10);
eksen_bicim(gca);
subplot(1, 2, 2); hold on;
hv = zeros(1, numel(Vd));
for i = 1:numel(Vd)
    d = deney_modeli(D(i,1), D(i,2), 'mpp', p);
    Ik = linspace(0, d.Voc/d.R, 30);  Vk = d.Voc - d.R*Ik;
    hv(i) = plot(Ik, Vk, 'Color', c.seri{i}, 'LineWidth', 1.6);
    plot(Ik, Vk.*Ik, '--', 'Color', c.seri{i}, 'LineWidth', 1.0);
    plot(d.I, d.V, 'o', 'MarkerSize', 4, 'MarkerFaceColor', c.seri{i}, 'MarkerEdgeColor', c.seri{i});
end
legend(hv, ad, 'Location', 'northeast', 'FontSize', 7.5); legend boxoff;
xlim([0 3.4]);  ylim([0 8.5]);
xlabel('TEG akımı I (A)');  ylabel('V (V) — düz;  P (W) — kesikli');
title('(b) Deney noktalarında V–I ve P–I', 'FontWeight', 'normal', 'FontSize', 10);
eksen_bicim(gca);
sekil_kaydet(f, 'Sekil5_deney_tahmini');
save('-v7', 'sonuc_deney_tahmini.mat', 'D', 'Tcu', 'vf', 'Pm');
