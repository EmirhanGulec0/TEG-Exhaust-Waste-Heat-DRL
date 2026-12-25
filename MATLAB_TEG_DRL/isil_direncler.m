function r = isil_direncler(Tg, mdot, v_hava, p)
%ISIL_DIRENCLER  Blok 2: bir kelepçe biriminin dış ısıl dirençleri
%   r = isil_direncler(Tg, mdot, v_hava, p)
%   Tg [°C], mdot [kg/s], v_hava [m/s]
%
%   Gaz tarafı (Dittus–Boelter, n = 0,3; Incropera vd., 2011):
%     Re = 4 ṁ/(pi d_i mu),  Nu = 0,023 Re^0,8 Pr^0,3,  h_g = Nu k_g/d_i
%     R_g = 1/(h_g theta (d_i/2) L),  R_boru = ln(d_o/d_i)/(theta k_w L)
%   Soğutucu: R_hs = 1/[S eta_hs (G0 + G1 v^0,8)]
TK = Tg + 273.15;
mu = interp1(p.TA, p.MU, TK, 'linear', 'extrap');
kg = interp1(p.TA, p.KA, TK, 'linear', 'extrap');
Pr = interp1(p.TA, p.PR, TK, 'linear', 'extrap');
r.Re  = 4*mdot/(pi*p.d_i*mu);
r.h_g = 0.023*r.Re^0.8*Pr^0.3*kg/p.d_i;
r.R_g = 1/(r.h_g*p.theta*(p.d_i/2)*p.L);
r.R_boru = log(p.d_o/p.d_i)/(p.theta*p.k_w*p.L);
r.R_hs = R_sogutucu(v_hava, p);
r.R_sicak = r.R_g + r.R_boru + p.R_ch;
r.R_soguk = p.R_cc + r.R_hs;
end
