function R = R_sogutucu(v_hava, p)
%R_SOGUTUCU  150x60x25 mm kanatlı alüminyum soğutucunun hava hızına bağlı direnci [K/W]
%   Referans 40x40x23 mm soğutucunun G = G0 + G1 v^0,8 verisinin alan oranı (S)
%   ve kanat verimi (eta_hs) ile ölçeklenmesi. v_hava [m/s].
R = 1 ./ (p.S_hs*p.eta_hs*(p.G0 + p.G1*max(v_hava,0).^0.8));
end
