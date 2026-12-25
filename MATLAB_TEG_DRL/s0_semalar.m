%% S0_SEMALAR  Başvurudaki şemalar: sistem mimarisi, TEG birimi, fizibilite düzeneği
%  Şekil 1: Sistem mimarisi (ısıl yol, elektriksel yol, enerji yönetimi)
%  Şekil 2: Tek TEG biriminin (a) kesiti ve (b) yandan görünüşü
%  Şekil 4: Tek TEG fizibilite deney düzeneği
%  Çıktı: sekiller/Sekil1_sistem.png, Sekil2_teg_birimi.png, Sekil4_deney_duzenegi.png
%  Author: Emirhan
clear; close all;
c = renkler();
yz = {'FontName', 'Arial'};

%% ======================= ŞEKİL 1: SİSTEM MİMARİSİ ========================
f = sekil_ac(800, 430);
axes('Position', [0 0 1 1]); hold on; axis equal; axis off;
xlim([0 156]); ylim([0 84]);
text(2, 80, 'Isıl yol', yz{:}, 'FontSize', 9, 'FontWeight', 'bold', 'Color', c.turuncu);
kutu(2, 62, 24, 13, sprintf('Motor ve\nkatalitik\nkonvertör'), c.acikgri, 8.5);
kutu(34, 60, 46, 17, sprintf('Egzoz uzatma borusu\nn × TEG birimi (bakır kelepçe\n+ TEG + pasif soğutucu)'), c.sicak, 8.5);
kutu(88, 62, 24, 13, 'Susturucu', c.acikgri, 8.5);
ok(26, 68.5, 34, 68.5, c.turuncu, 1.4, 2);  ok(80, 68.5, 88, 68.5, c.turuncu, 1.4, 2);
text(27, 71.5, 'T_g, ṁ', yz{:}, 'FontSize', 7.5, 'Color', c.turuncu);
ok(40, 80, 74, 80, [0.35 0.55 0.75], 1.2, 2);
text(76, 80, 'araç altı hava akışı (soğutucular)', yz{:}, 'FontSize', 7.5, 'Color', [0.35 0.55 0.75]);

text(2, 54, 'Elektriksel yol', yz{:}, 'FontSize', 9, 'FontWeight', 'bold', 'Color', c.mavi);
kutu(34, 38, 46, 12, sprintf('Seri TEG dizisi\nV_{oc} = Σ α_k ΔT_k ,  R = Σ R_{iç,k}'), c.elek, 8.5);
ok(57, 60, 57, 50, c.mavi, 1.4, 2);
kutu(88, 38, 28, 12, sprintf('MPPT''li alçaltıcı-\nyükseltici dönüştürücü\n(simülasyon)'), c.elek, 8);
ok(80, 44, 88, 44, c.mavi, 1.4, 2);
kutu(124, 38, 28, 12, sprintf('Güç yolu\nseçici'), c.elek, 8.5);
ok(116, 44, 124, 44, c.mavi, 1.4, 2);
kutu(88, 18, 28, 12, sprintf('Yedek pil\n4S LiFePO_4, 19,2 Wh\n+ BMS'), c.elek, 8);
ok(102, 38, 102, 30, c.mavi, 1.2, 2);      % dönüştürücü -> pil (şarj)
ok(116, 26, 127, 38, c.mavi, 1.2, 2);      % pil -> seçici
kutu(124, 18, 28, 12, sprintf('LED gündüz farı\n(DRL, 5,8 W)'), [1 0.97 0.80], 8.5);
ok(138, 38, 138, 30, c.mavi, 1.4, 2);
kutu(124, 2, 28, 11, sprintf('Araç aküsü\n12 V hattı'), c.acikgri, 8.5);
line([152 155 155 152.6], [7.5 7.5 41 41], 'Color', c.gri, 'LineWidth', 1.2);
ok(155, 41, 152, 41, c.gri, 1.2, 2);
kutu(34, 14, 46, 16, sprintf('Mikrodenetleyici\nMPPT (V_{oc}/2 + P&O),\nSOC izleme ve mod seçimi'), c.kontrol, 8.5);
line([70 70 94 94], [30 34 34 38], 'Color', c.yesil, 'LineStyle', '--', 'LineWidth', 1);
line([80 88], [22 22], 'Color', c.yesil, 'LineStyle', '--', 'LineWidth', 1);
text(84, 24, 'BMS', yz{:}, 'FontSize', 7, 'Color', c.yesil, 'HorizontalAlignment', 'center');
line([57 57 120 120 126], [14 9 9 34 38], 'Color', c.yesil, 'LineStyle', '--', 'LineWidth', 1);
text(62, 11, 'mod komutu · gövde kontrol birimi ile CAN', yz{:}, 'FontSize', 7, 'Color', c.yesil);
% açıklama
line([2 7], [10 10], 'Color', c.turuncu, 'LineWidth', 1.4);  text(8, 10, 'ısı', yz{:}, 'FontSize', 7.5);
line([2 7], [6 6], 'Color', c.mavi, 'LineWidth', 1.4);       text(8, 6, 'elektrik enerjisi', yz{:}, 'FontSize', 7.5);
line([2 7], [2 2], 'Color', c.yesil, 'LineStyle', '--');     text(8, 2, 'ölçüm / denetim', yz{:}, 'FontSize', 7.5);
text(2, 33, sprintf('Projede 1 TEG birimi\nüretilip deneyle\ndoğrulanır; n,\ndoğrulanmış\nmodelle hesaplanır.'), ...
     yz{:}, 'FontSize', 7.5, 'Color', [0.3 0.3 0.3], 'VerticalAlignment', 'middle');
sekil_kaydet(f, 'Sekil1_sistem');

%% ================= ŞEKİL 2: TEG BİRİMİ (KESİT + YANDAN) =================
f = sekil_ac(800, 400);
ro = 25.4;  ri = 23.9;  rs = 29.4;  ytop = 31.4;  yal = 7;  yb = ytop + 5.3;
th = linspace(0, 2*pi, 200);
numara = @(x, y, k) text(x, y, sprintf('%d', k), yz{:}, 'FontSize', 8, 'FontWeight', 'bold', ...
    'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', 'BackgroundColor', 'w', 'EdgeColor', [0.3 0.3 0.3], 'Margin', 1);
% ---------- (a) kesit ----------
axes('Position', [0.00 0.15 0.40 0.83]); hold on; axis equal; axis off;
th1 = linspace(pi, 2*pi, 100);
px = [-49 -49 (rs+yal)*cos(th1) 49 49 32+yal 32+yal -32-yal -32-yal];
py = [6+yal 0 (rs+yal)*sin(th1) 0 6+yal 6+yal ytop ytop 6+yal];
patch(px, py, [0.96 0.93 0.82], 'EdgeColor', [0.7 0.65 0.5], 'LineStyle', '--');
ti = linspace(pi, 2*pi, 100);  a0 = asin(4/rs);  to = linspace(2*pi - a0, pi + a0, 100);
patch([-42 -ro ro*cos(ti) ro 42 42 rs*cos(to) -42], [0 0 ro*sin(ti) 0 0 -4 rs*sin(to) -4], c.bakir, 'EdgeColor', [0.45 0.25 0.1]);
tg = linspace(pi, 0, 100);
patch([-42 -ro ro*cos(tg) ro 42 42 32 32 -32 -32 -42], [0 0 ro*sin(tg) 0 0 6 6 ytop ytop 6 6], min(c.bakir*1.08,1), 'EdgeColor', [0.45 0.25 0.1]);
patch(ro*cos(th), ro*sin(th), [0.55 0.55 0.58], 'EdgeColor', 'k');
patch(ri*cos(th), ri*sin(th), [1.0 0.86 0.72], 'EdgeColor', [0.6 0.5 0.4]);
text(0, 0, sprintf('egzoz\ngazı'), 'HorizontalAlignment', 'center', yz{:}, 'FontSize', 8);
for xb = [-37 37]
    line([xb xb], [-7 9], 'Color', [0.2 0.2 0.2], 'LineWidth', 2);
    patch(xb + [-3 3 3 -3], [9 9 11 11], [0.3 0.3 0.3]);
end
patch([-28 28 28 -28], [ytop ytop ytop+0.8 ytop+0.8], [0.1 0.1 0.1]);
patch([-28 28 28 -28], [ytop+0.8 ytop+0.8 yb yb], c.teg);
patch([-30 30 30 -30], [yb yb yb+5 yb+5], c.alu, 'EdgeColor', [0.4 0.4 0.4]);
for k = 0:23
    x0 = -30 + 0.6 + k*2.5;
    patch([x0 x0+1.1 x0+1.1 x0], [yb+5 yb+5 yb+25 yb+25], c.alu, 'EdgeColor', [0.45 0.45 0.45]);
end
numara(-50, -8, 1);  line([-46 -24.3], [-8 -4.7], 'Color', 'k');
numara(-48, 24, 2);  line([-44 -30], [24 24], 'Color', 'k');
numara(40, -30, 3);  line([36 19], [-27.5 -19], 'Color', 'k');
numara(44, ytop+0.4, 4);  line([40 28], [ytop+0.4 ytop+0.4], 'Color', 'k');
numara(-44, ytop+3, 5);  line([-40 -28], [ytop+3 ytop+3], 'Color', 'k');
numara(44, yb+16, 6);  line([40 30], [yb+16 yb+16], 'Color', 'k');
numara(-50, -30, 7);  line([-46 -24], [-29 -24], 'Color', 'k');
numara(52, 8, 8);  line([48 40], [8 8], 'Color', 'k');
text(-55, 66, '(a) Kesit', yz{:}, 'FontSize', 9, 'FontWeight', 'bold');
xlim([-58 58]); ylim([-42 68]);
% ---------- (b) yandan görünüş ----------
axes('Position', [0.41 0.15 0.58 0.83]); hold on; axis equal; axis off;
patch([-85 85 85 -85], [-rs-yal -rs-yal ytop ytop], [0.96 0.93 0.82], 'EdgeColor', [0.7 0.65 0.5], 'LineStyle', '--');
patch([-112 112 112 -112], [-ro -ro ro ro], [0.55 0.55 0.58], 'EdgeColor', 'k');
patch([-112 112 112 -112], [-ri -ri ri ri], [1.0 0.86 0.72], 'EdgeColor', 'none');
patch([-75 75 75 -75], [ro ro ytop ytop], min(c.bakir*1.08,1), 'EdgeColor', [0.45 0.25 0.1]);
patch([-75 75 75 -75], [-rs -rs -ro -ro], c.bakir, 'EdgeColor', [0.45 0.25 0.1]);
ok(-100, 0, -55, 0, [0.75 0.35 0.1], 1.4, 6);  ok(55, 0, 100, 0, [0.75 0.35 0.1], 1.4, 6);
text(0, 0, 'egzoz akışı', 'HorizontalAlignment', 'center', yz{:}, 'FontSize', 8);
patch([-28 28 28 -28], [ytop ytop ytop+0.8 ytop+0.8], [0.1 0.1 0.1]);
patch([-28 28 28 -28], [ytop+0.8 ytop+0.8 yb yb], c.teg);
patch([-75 75 75 -75], [yb yb yb+5 yb+5], c.alu, 'EdgeColor', [0.4 0.4 0.4]);
patch([-75 75 75 -75], [yb+5 yb+5 yb+25 yb+25], c.alu*0.97, 'EdgeColor', [0.45 0.45 0.45]);
for xb = [-35 35]
    line([xb xb], [ytop-4.5 yb+5], 'Color', [0.15 0.15 0.15], 'LineWidth', 2.2);
    patch(xb + [-4 4 4 -4], [yb+5 yb+5 yb+8 yb+8], [0.25 0.25 0.25]);
end
ok(-108, yb+15, -80, yb+15, [0.3 0.5 0.75], 1.3, 6);
text(-108, yb+21, 'araç altı hava', yz{:}, 'FontSize', 7.5, 'Color', [0.3 0.5 0.75]);
line([-75 75], [-rs-yal-5 -rs-yal-5], 'Color', 'k');
line([-75 -75], [-rs-yal-8 -rs-yal-2], 'Color', 'k');  line([75 75], [-rs-yal-8 -rs-yal-2], 'Color', 'k');
text(0, -rs-yal-9.5, '150 mm (kelepçe boruyu 360° sarar)', 'HorizontalAlignment', 'center', yz{:}, 'FontSize', 7.5);
numara(-100, 34, 1);  line([-100 -100], [30.5 25.4], 'Color', 'k');  numara(-60, 40, 2);  line([-60 -60], [36 30], 'Color', 'k');
numara(-98, -36, 3);  line([-94 -70], [-35 -27.5], 'Color', 'k');
numara(15, ytop-3.2, 4);  numara(0, ytop+3, 5);
numara(60, yb+15, 6);  numara(30, -33, 7);  numara(-35, yb+14, 8);
text(-110, 66, '(b) Yandan görünüş', yz{:}, 'FontSize', 9, 'FontWeight', 'bold');
xlim([-114 114]); ylim([-50 68]);
% ---------- numara açıklamaları ----------
axes('Position', [0 0 1 0.14]); axis off; xlim([0 1]); ylim([0 1]);
txt1 = '1 Egzoz borusu (2 inç)     2 Üst bakır plaka (boruya göre yuvalı)     3 Alt bakır kabuk     4 Grafit ısıl ped';
txt2 = '5 TEG (56×56×4,5 mm, 300 °C)     6 Kanatlı alüminyum soğutucu 150×60×25 mm (fansız)     7 Yalıtım sargısı     8 M5 paslanmaz cıvata';
text(0.02, 0.70, txt1, yz{:}, 'FontSize', 8);  text(0.02, 0.25, txt2, yz{:}, 'FontSize', 8);
sekil_kaydet(f, 'Sekil2_teg_birimi');

%% =============== ŞEKİL 4: TEK TEG FİZİBİLİTE DÜZENEĞİ ===================
f = sekil_ac(800, 460);
axes('Position', [0 0 1 1]); hold on; axis equal; axis off;
xlim([0 152]); ylim([0 88]);
text(2, 84, 'Isıl kısım (tek TEG birimi)', yz{:}, 'FontSize', 9, 'FontWeight', 'bold', 'Color', c.turuncu);
% kesit: silindirik rezistans + bakır kelepçe + TEG + soğutucu
cx = 26;  cy = 46;  rh = 7;  rc = 10.5;  yt = cy + 13;
patch([cx-15 cx+15 cx+15 cx-15], [cy-rc-4 cy-rc-4 yt+1 yt+1], [0.96 0.93 0.82], 'EdgeColor', [0.7 0.65 0.5], 'LineStyle', '--');
tt = linspace(0, 2*pi, 120);
patch([cx-11 cx+11 cx+11 cx-11], [cy cy yt yt], c.bakir, 'EdgeColor', [0.45 0.25 0.1]);
patch(cx + rc*cos(tt), cy + rc*sin(tt), c.bakir, 'EdgeColor', [0.45 0.25 0.1]);
patch(cx + rh*cos(tt), cy + rh*sin(tt), [0.85 0.30 0.22], 'EdgeColor', 'k');
text(cx, cy, sprintf('R'), 'HorizontalAlignment', 'center', yz{:}, 'FontSize', 9, 'Color', 'w', 'FontWeight', 'bold');
patch([cx-8 cx+8 cx+8 cx-8], [yt yt yt+2 yt+2], c.teg);
patch([cx-11 cx+11 cx+11 cx-11], [yt+2 yt+2 yt+3.5 yt+3.5], c.alu, 'EdgeColor', [0.4 0.4 0.4]);
for k = 0:10
    x0 = cx - 10.6 + k*2;
    patch([x0 x0+0.9 x0+0.9 x0], [yt+3.5 yt+3.5 yt+11 yt+11], c.alu, 'EdgeColor', [0.45 0.45 0.45]);
end
patch([2 8 8 2], [yt+3 yt+3 yt+11 yt+11], [0.80 0.85 0.90], 'EdgeColor', 'k');
text(5, yt+7, 'fan', 'HorizontalAlignment', 'center', yz{:}, 'FontSize', 7);
ok(8.5, yt+7, 14.5, yt+7, [0.3 0.5 0.75], 1.2, 1.6);
tcs = [cx-11 cy+6; cx-8.5 yt+1; cx+8.5 yt+2.8; 11 yt+12];
for k = 1:4
    plot(tcs(k,1), tcs(k,2), 'o', 'MarkerSize', 4, 'MarkerFaceColor', c.yesil, 'MarkerEdgeColor', c.yesil);
end
text(cx-13, cy+6, 'T1', yz{:}, 'FontSize', 7, 'Color', c.yesil, 'HorizontalAlignment', 'right');
text(cx-10, yt+1.2, 'T2', yz{:}, 'FontSize', 7, 'Color', c.yesil, 'HorizontalAlignment', 'right');
text(cx+12.5, yt+6.8, 'T3', yz{:}, 'FontSize', 7, 'Color', c.yesil);
text(12.5, yt+13, 'T4', yz{:}, 'FontSize', 7, 'Color', c.yesil);
lbl = {[cx+4 cy-4], [44 cy-8], 'silindirik rezistans'; ...
       [cx+10 cy+4], [44 cy+3], 'bakır kelepçe'; ...
       [cx+3 yt+1], [44 yt-3], 'TEG'; ...
       [cx+11 yt+8], [44 yt+8], 'soğutma bloğu'};
for k = 1:size(lbl,1)
    a = lbl{k,1};  b = lbl{k,2};
    line([a(1) b(1)-0.5], [a(2) b(2)], 'Color', [0.4 0.4 0.4], 'LineWidth', 0.5);
    text(b(1), b(2), lbl{k,3}, yz{:}, 'FontSize', 7.5);
end
kutu(2, 14, 21, 10, sprintf('PID denetleyici\n+ katı hal rölesi'), c.kontrol, 7.5);
kutu(27, 14, 21, 10, sprintf('AC güç ölçer\n(ısıtıcı gücü)'), c.kontrol, 7.5);
ok(12.5, 24, 21, 33, c.gri, 1.0, 1.5);  ok(37.5, 24, 30, 33, c.gri, 1.0, 1.5);
text(2, 6, sprintf('T1 bakır (PID geri beslemesi) · T2 TEG sıcak yüz\nT3 TEG soğuk yüz / soğutucu tabanı · T4 hava'), yz{:}, 'FontSize', 7);
% elektriksel kısım
text(60, 84, 'Elektriksel kısım', yz{:}, 'FontSize', 9, 'FontWeight', 'bold', 'Color', c.mavi);
line([cx+8 40 40 58], [yt+1 yt+1 64 64], 'Color', c.mavi, 'LineWidth', 1.4);
kutu(58, 59, 18, 10, sprintf('Akım–gerilim\nsensörü 1'), c.elek, 7.5);
kutu(82, 71, 20, 9, sprintf('Ayarlı yük\n(V–I taraması)'), c.elek, 7.5);
kutu(82, 59, 20, 10, sprintf('Yükseltici modül\n(≥ 2 V giriş)'), c.elek, 7.5);
ok(76, 66, 82, 74, c.mavi, 1.1, 1.5);  ok(76, 64, 82, 64, c.mavi, 1.2, 1.5);
kutu(108, 59, 20, 10, sprintf('LED yükü\n1 / 3 / 5,8 W'), [1 0.97 0.80], 7.5);
ok(102, 64, 108, 64, c.mavi, 1.2, 1.5);
text(134, 64, sprintf('Yedek pil, BMS ve\nmod geçişleri yalnızca\nsimülasyonda\n(Simulink)'), yz{:}, 'FontSize', 7, 'Color', [0.4 0.4 0.4]);
kutu(58, 14, 40, 16, sprintf('Mikrodenetleyici\nTEG ve LED tarafı V–I (I²C),\ntermokupllar (SPI), ısıtıcı gücü\n(UART), fan PWM'), c.kontrol, 7.5);
kutu(108, 16, 42, 12, sprintf('Bilgisayar (MATLAB): canlı izleme,\nverim ve model karşılaştırması'), c.kontrol, 7.5);
ok(98, 22, 108, 22, c.yesil, 1.1, 1.5);
dl = {'Color', c.yesil, 'LineStyle', '--', 'LineWidth', 0.9};
line([67 67], [30 59], dl{:});
line([94 94 118 118], [30 40 40 59], dl{:});  text(119, 45, 'sensör 2', yz{:}, 'FontSize', 7, 'Color', c.yesil);
line([58 51 51 41.5], [22 22 33 33], dl{:});  text(50.5, 27, 'T1–T4', yz{:}, 'FontSize', 7, 'Color', c.yesil, 'HorizontalAlignment', 'right');
line([58 48], [17 19], dl{:});
sekil_kaydet(f, 'Sekil4_deney_duzenegi');
