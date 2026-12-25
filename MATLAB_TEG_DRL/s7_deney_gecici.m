%% S7_DENEY_GECICI  TEG_Deney_Tek.slx modelinin MATLAB eşdeğeri (Simulink olmadan da çalışır)
%  Tek TEG'in geçici ısıl modeli (Th, Tc durumları), alpha(T) ve R_iç(T), P&O MPPT
%  (yükseltici = programlanabilir direnç, R_prog = R_L (1−D)^2) ve LED + yedek pil.
%  Amaç: basamak deneyinde beklenen sıcaklık/güç yanıtı ve MPPT'nin MPP'ye oturması.
%  Author: Emirhan
clear; close all;
p = teg_param();  c = renkler();
teg_deney_init;                       % T1/fan profili, C_h, C_c, RL_mppt, eta_yuks, P_LED, pil_par
dt = 0.1;  N = round(t_son/dt);
Th = p.T_lab;  Tc = p.T_lab;  D = 0.3;  Pk = 0;  dD = 0.01;
durum.SOC = pil_par(8);  durum.mod3 = false;
kay = zeros(N, 6);  P1s = zeros(t_son, 1);  P_acc = 0;  n_acc = 0;
for k = 1:N
    t = (k-1)*dt;
    T1 = interp1(deney_ts(:,1), deney_ts(:,2), t, 'previous', 'extrap');
    vf = interp1(deney_ts(:,1), deney_ts(:,3), t, 'previous', 'extrap');
    Rprog = RL_mppt*(1 - D)^2;
    f = @(x) teg_turev(x, T1, vf, Rprog, isil_par);
    x = [Th; Tc];
    k1 = f(x);  k2 = f(x + dt/2*k1);  k3 = f(x + dt/2*k2);  k4 = f(x + dt*k3);
    x = x + dt/6*(k1 + 2*k2 + 2*k3 + k4);  Th = x(1);  Tc = x(2);
    [~, V, I] = teg_turev(x, T1, vf, Rprog, isil_par);
    if mod(k-1, round(Ts_mppt/dt)) == 0          % P&O MPPT adımı
        P = V*I;  if P < Pk, dD = -dD; end
        D = min(max(D + dD, 0), 0.95);  Pk = P;
    end
    P_acc = P_acc + V*I;  n_acc = n_acc + 1;
    if mod(k, round(1/dt)) == 0, P1s(round(k*dt)) = eta_yuks*P_acc/n_acc; P_acc = 0; n_acc = 0; end
    kay(k,:) = [t T1 Th Tc V*I D];
end
[r, durum] = surus_simulasyonu(P1s, p, P_LED, durum);
% her basamağın son 60 s ortalaması ile kararlı hal modelinin karşılaştırması
fprintf('\nGEÇİCİ MODEL (P&O) – KARARLI HAL MODELİ KARŞILAŞTIRMASI\n');
for j = 1:numel(T1_hedef)
    idx = kay(:,1) > j*t_adim - 60 & kay(:,1) <= j*t_adim;
    d = deney_modeli(T1_hedef(j), fan_hedef(j), 'mpp', p);
    fprintf('  T1 = %5.1f °C, fan %.1f m/s: P (P&O) = %.2f W, P_max (kararlı) = %.2f W, Th %.1f / %.1f °C\n', ...
        T1_hedef(j), fan_hedef(j), mean(kay(idx,5)), d.P, mean(kay(idx,3)), d.Th);
end
% soğuk taraf zaman sabiti (100 km/h -> 120 km/h basamağı, %63 yanıt)
i0 = find(kay(:,1) >= 3*t_adim, 1);  i1 = find(kay(:,1) >= 4*t_adim - 1, 1);
Tc0 = kay(i0-1,4);  Tc1 = kay(i1,4);  i63 = find(kay(i0:i1,4) >= Tc0 + 0.632*(Tc1 - Tc0), 1);
fprintf('Soğuk yüz zaman sabiti (basamak, %%63): yaklaşık %.0f s\n', kay(i0+i63-1,1) - 3*t_adim);
fprintf('LED %.1f W: TEG''in yükseltici çıkışından verdiği enerji %.2f Wh, LED ihtiyacı %.2f Wh, pil SOC %%%.0f -> %%%.0f\n', P_LED, sum(P1s)/3600, r.E_DRL, 100*pil_par(8), 100*durum.SOC);

f = sekil_ac(780, 300);
subplot(1, 2, 1); hold on;
plot(kay(:,1)/60, kay(:,2), 'Color', c.gri, 'LineWidth', 1.2);
plot(kay(:,1)/60, kay(:,3), 'Color', c.turuncu, 'LineWidth', 1.6);
plot(kay(:,1)/60, kay(:,4), 'Color', c.mavi, 'LineWidth', 1.6);
legend({'T1 (bakır)', 'T_h', 'T_c'}, 'Location', 'northwest', 'FontSize', 8); legend boxoff;
xlabel('Süre (dk)'); ylabel('Sıcaklık (°C)'); xlim([0 t_son/60]);
title('(a) Basamak deneyi: sıcaklıklar', 'FontWeight', 'normal', 'FontSize', 10); eksen_bicim(gca);
subplot(1, 2, 2); hold on;
plot(kay(:,1)/60, kay(:,5), 'Color', c.turuncu, 'LineWidth', 1.2);
for j = 1:numel(T1_hedef)
    d = deney_modeli(T1_hedef(j), fan_hedef(j), 'mpp', p);
    plot([(j-1)*t_adim j*t_adim]/60, [d.P d.P], '--', 'Color', c.gri);
end
xlabel('Süre (dk)'); ylabel('TEG gücü (W)'); xlim([0 t_son/60]);
title('(b) P&O MPPT ile güç (kesikli: kararlı P_{max})', 'FontWeight', 'normal', 'FontSize', 10); eksen_bicim(gca);
sekil_kaydet(f, 'EkSekil_deney_gecici');
