%% S6_DENEY_DEGERLENDIRME  Tek TEG ölçümlerinin değerlendirilmesi (İP2–İP3)
%  1) Her deney noktasında V–I taramasından alpha ve R_iç (V = V_oc − R I, en küçük kareler)
%  2) Ölçülen P_max, sıcak yüze giren ısı ve TEG verimi (iki yöntem)
%  3) Model–deney karşılaştırması: MAPE (güç), RMSE (T_h)  ->  H1: MAPE ≤ %15, |ΔT_h| ≤ 5 °C
%  4) Ölçülen/model güç oranıyla araç tahmininin düzeltilmesi ve gereken TEG sayısı
%
%  >>> DENEY: 'ornek_veri = false' yapıp 'olcum' yapısını kendi ölçümlerinle doldur.
%      Şimdilik model çıktısına ±%3 gürültü eklenmiş ÖRNEK veri kullanılır (gerçek sonuç değildir).
%  Author: Emirhan
clear; close all;
p = teg_param();
ornek_veri = true;        % >>> DENEY: gerçek veriyle false yap
R_kayip = 6.0;            % >>> DENEY: kalibrasyondan (TEG yerine yalıtım bloğu) bulunan kayıp direnci [K/W]

%% Ölçüm yapısı (her satır bir deney noktası)
%  T1, T2(=Th), T3(=Tc) [°C], v_fan [m/s], P_isitici [W], I ve V vektörleri (V–I taraması)
Vd = [0 80 100 120 125];               % araç eşdeğeri hızlar (yalnızca etiket ve düzeltme için)
olcum = struct('T1', {}, 'v_fan', {}, 'T2', {}, 'T3', {}, 'P_isitici', {}, 'I', {}, 'V', {});
if ornek_veri
    rng(1);
    for i = 1:numel(Vd)
        s = teg_dizi(Vd(i), 1, 'mpp', p);
        r = isil_direncler(s.Tg_in, s.e.mdot, s.e.v_hava, p);
        T1 = s.Tg_in - sum(s.Qh)*(r.R_g + r.R_boru);
        d = deney_modeli(T1, s.e.v_hava, 'mpp', p);
        Ik = linspace(0, 0.95*d.Voc/d.R, 8);
        olcum(i).T1 = T1;  olcum(i).v_fan = s.e.v_hava;
        olcum(i).T2 = d.Th + randn;  olcum(i).T3 = d.Tc + randn;
        olcum(i).P_isitici = d.P_isitici*(1 + 0.02*randn);
        olcum(i).I = Ik;  olcum(i).V = (d.Voc - d.R*Ik).*(1 + 0.03*randn(size(Ik)));
    end
else
    % >>> DENEY: ölçümleri buraya gir, ör.
    % olcum(1).T1 = 119.0; olcum(1).v_fan = 0; olcum(1).T2 = 115.9; olcum(1).T3 = 87.5;
    % olcum(1).P_isitici = 53; olcum(1).I = [0 0.05 0.10 ...]; olcum(1).V = [1.60 1.49 ...];
    error('Gerçek ölçüm verisini girin.');
end

%% Değerlendirme
N = numel(olcum);
fprintf('\n%-6s %6s %6s %6s %6s %6s %7s %7s %6s | %7s %7s %6s\n', 'v', 'Voc', 'R', 'R2', 'alfa', 'Pmax', 'Qh,1', 'Qh,2', 'eta%', 'P_mod', 'Th_mod', 'hata%');
P_olc = zeros(1,N);  P_mod = P_olc;  dTh = P_olc;  k_duz = P_olc;
for i = 1:N
    o = olcum(i);
    c = polyfit(o.I, o.V, 1);                       % V = c(2) + c(1) I
    Voc = c(2);  R = -c(1);
    Vf = polyval(c, o.I);  R2 = 1 - sum((o.V - Vf).^2)/sum((o.V - mean(o.V)).^2);
    dT = o.T2 - o.T3;  alfa = Voc/dT;
    Pmax = Voc^2/(4*R);  Impp = Voc/(2*R);
    Qh1 = o.P_isitici - (o.T1 - p.T_lab)/R_kayip;                                    % ısı dengesi
    Qh2 = p.K*dT + alfa*Impp*(o.T2 + 273.15) - 0.5*Impp^2*R;                         % Kanimba ve Tian
    eta = Pmax/Qh1;
    d = deney_modeli(o.T1, o.v_fan, 'mpp', p);
    P_olc(i) = Pmax;  P_mod(i) = d.P;  dTh(i) = o.T2 - d.Th;  k_duz(i) = Pmax/max(d.P, eps);
    fprintf('%-6d %6.2f %6.3f %6.3f %6.4f %6.2f %7.1f %7.1f %6.2f | %7.2f %7.1f %6.1f\n', Vd(i), Voc, R, R2, ...
        alfa, Pmax, Qh1, Qh2, 100*eta, d.P, d.Th, 100*(Pmax - d.P)/d.P);
end
MAPE = 100*mean(abs(P_olc - P_mod)./P_mod);  RMSE = sqrt(mean(dTh.^2));
if MAPE <= 15 && max(abs(dTh)) <= 5, sonuc = 'sağlandı'; else, sonuc = 'sağlanmadı'; end
fprintf('MAPE (güç) = %.1f %%,  RMSE (T_h) = %.1f °C  ->  H1 %s\n', MAPE, RMSE, sonuc);

%% Araç tahmininin düzeltilmesi ve gereken TEG sayısı (5,8 W DRL)
fprintf('\nDÜZELTİLMİŞ ARAÇ TAHMİNİ (tek TEG) VE GEREKEN TEG SAYISI\n');
for i = 2:N
    s = teg_dizi(Vd(i), 1, 'mpp', p);
    P1 = k_duz(i)*s.P_in;
    fprintf('  %3d km/h: model %.2f W -> düzeltilmiş %.2f W, n(5,8 W) = %d\n', Vd(i), s.P_in, P1, teg_sayisi(P1, p.P_DRL, p));
end
