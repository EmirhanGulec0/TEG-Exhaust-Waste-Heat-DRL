function n = teg_sayisi(P1, P_hedef, p)
%TEG_SAYISI  Tek TEG gücünden hedef yükü doğrudan beslemek için gereken TEG sayısı
%   n = teg_sayisi(P1, P_hedef, p)
%   P1      : tek TEG'in en yüksek güç noktasındaki gücü [W] (model veya DENEY)
%   P_hedef : beslenecek yük, ör. DRL 5,8 W
%   Basit tasarım bağıntısı (seri dizide birimler bağımsız kabul edilir):
%     n = tavan[ (P_hedef + P_yrd) / (eta_d · P1) ]
%   Ayrıntılı sonuç için teg_dizi(v, n, 'donusturucu', p) kullanılır (gazın soğuması
%   ve dönüştürücünün 3 V alt sınırı dahil).
n = ceil((P_hedef + p.P_yrd) ./ (p.eta_d*max(P1, 1e-9)));
end
