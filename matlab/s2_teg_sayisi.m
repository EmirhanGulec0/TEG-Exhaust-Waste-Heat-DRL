%% S2_TEG_SAYISI  Gereken TEG (kelepçe birimi) sayısı – güce ve hıza göre tasarım tablosu
%  Seri n birim + kısıtlı MPPT'li dönüştürücü (eta_d = 0,85, P_yrd = 0,15 W, V_min = 3 V)
%  Şekil 6: (a) n = 1–4 için net çıkış, (b) DRL'yi doğrudan beslemek için gereken n
%  Author: Emirhan
clear; close all;
p = teg_param();  c = renkler();
Vt = [0 80 90 100 110 120 125];
nmax = 12;
Pn = zeros(nmax, numel(Vt));
for n = 1:nmax
    for j = 1:numel(Vt)
        s = teg_dizi(Vt(j), n, 'donusturucu', p);  Pn(n, j) = s.P_net;
    end
end
fprintf('\nNET SİSTEM ÇIKIŞI P_net (W)\n%4s', 'n');  fprintf(' %7d', Vt);  fprintf('  Voc_maks  L_boru\n');
for n = 1:5
    s = teg_dizi(131.3, n, 'acik', p);
    fprintf('%4d', n);  fprintf(' %7.2f', Pn(n,:));  fprintf('  %7.1f  %5.2f\n', s.Voc, s.L_boru);
end

hedef = [3 5.8 11.6 15.8];
fprintf('\nDOĞRUDAN BESLEME İÇİN GEREKEN EN AZ TEG SAYISI (ayrıntılı model)\n%8s', 'P (W)');
fprintf(' %6d', Vt(2:end));  fprintf('\n');
Ngerek = zeros(numel(hedef), numel(Vt)-1);
for i = 1:numel(hedef)
    fprintf('%8.1f', hedef(i));
    for j = 2:numel(Vt)
        k = find(Pn(:, j) >= hedef(i), 1);
        if isempty(k), Ngerek(i, j-1) = NaN; fprintf(' %6s', '>12');
        else, Ngerek(i, j-1) = k; fprintf(' %6d', k); end
    end
    fprintf('\n');
end
fprintf('Basit bağıntı n = tavan[(P+P_yrd)/(eta_d P1)], 5,8 W: ');
for j = 2:numel(Vt)
    s = teg_dizi(Vt(j), 1, 'mpp', p);  fprintf('%d km/h: %d  ', Vt(j), teg_sayisi(s.P_in, 5.8, p));
end
fprintf('\n');
% DRL eşik hızları
vv = 80:0.5:131;  esik = NaN(1, 4);
for n = 1:4
    for i = 1:numel(vv)
        s = teg_dizi(vv(i), n, 'donusturucu', p);
        if s.P_net >= p.P_DRL, esik(n) = vv(i); break; end
    end
end
fprintf('5,8 W DRL''nin doğrudan karşılandığı en düşük hız: n=2: %.1f, n=3: %.1f, n=4: %.1f km/h\n', esik(2), esik(3), esik(4));

%% Şekil 6
vs = 80:2.5:125;  Ps = zeros(4, numel(vs));
for n = 1:4
    for i = 1:numel(vs)
        s = teg_dizi(vs(i), n, 'donusturucu', p);  Ps(n, i) = s.P_net;
    end
end
f = sekil_ac(780, 320);
subplot(1, 2, 1); hold on;
for n = 1:4
    plot(vs, Ps(n,:), 'Color', c.seri{n}, 'LineWidth', 1.8);
end
plot([75 130], [5.8 5.8], '-', 'Color', c.kirmizi, 'LineWidth', 1.1);
text(81, 6.6, 'DRL 5,8 W', 'FontName', 'Arial', 'FontSize', 8.5, 'Color', c.kirmizi);
legend({'n = 1', 'n = 2', 'n = 3', 'n = 4'}, 'Location', 'northwest', 'FontSize', 8.5); legend boxoff;
xlim([78 127]); ylim([0 20]);
xlabel('Araç hızı (km/h)'); ylabel('P_{net} (W)');
title('(a) n seri TEG ile net çıkış', 'FontWeight', 'normal', 'FontSize', 10);
eksen_bicim(gca);
subplot(1, 2, 2); hold on;
xx = Vt(2:end);
N58 = Ngerek(2,:);  N158 = Ngerek(4,:);  N3 = Ngerek(1,:);
N158(isnan(N158)) = 13;
b = bar(1:numel(xx), [N3; N58; N158]', 0.9);
for j = 1:numel(xx)
    if N158(j) > 12, text(j + 0.22, 13.3, '>12', 'FontName', 'Arial', 'FontSize', 7.5, 'HorizontalAlignment', 'center'); end
end
set(b(1), 'FaceColor', c.gri*1.5);  set(b(2), 'FaceColor', c.turuncu);  set(b(3), 'FaceColor', c.mavi);
legend({'3 W (eski yük)', 'DRL 5,8 W', 'DRL 15,8 W'}, 'Location', 'northeast', 'FontSize', 8.5); legend boxoff;
ylim([0 14.5]); xlim([0.4 numel(xx)+0.6]);
set(gca, 'XTick', 1:numel(xx), 'XTickLabel', arrayfun(@num2str, xx, 'UniformOutput', false), 'YTick', 0:2:12);
xlabel('Sabit araç hızı (km/h)'); ylabel('Gereken en az TEG sayısı');
title('(b) Doğrudan besleme için TEG sayısı', 'FontWeight', 'normal', 'FontSize', 10);
eksen_bicim(gca);
sekil_kaydet(f, 'Sekil6_teg_sayisi');
save('-v7', 'sonuc_teg_sayisi.mat', 'Vt', 'Pn', 'hedef', 'Ngerek', 'esik');
