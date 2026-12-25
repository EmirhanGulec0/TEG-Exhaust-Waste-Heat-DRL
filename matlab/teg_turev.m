function [dx, V, I] = teg_turev(x, T1, vfan, Rprog, par)
%TEG_TUREV  Tek TEG geçici modeli (TEG_Deney_Tek.slx içindeki MATLAB Function ile aynı)
%   x = [Th; Tc] [°C];  par = [K R_ch R_cc T_lab C_h C_c S_hs eta_hs G0 G1]
K = par(1); Rch = par(2); Rcc = par(3); Tlab = par(4); Ch = par(5); Cc = par(6);
Rhs = 1/(par(7)*par(8)*(par(9) + par(10)*max(vfan,0)^0.8));
Th = x(1);  Tc = x(2);
[a, R] = teg_alfa_R(Th, Tc);
Voc = a*(Th - Tc);  I = Voc/(R + Rprog);  V = I*Rprog;
Qh = K*(Th - Tc) + a*I*(Th + 273.15) - 0.5*I^2*R;
Qc = K*(Th - Tc) + a*I*(Tc + 273.15) + 0.5*I^2*R;
dx = [((T1 - Th)/Rch - Qh)/Ch; (Qc - (Tc - Tlab)/(Rcc + Rhs))/Cc];
end
