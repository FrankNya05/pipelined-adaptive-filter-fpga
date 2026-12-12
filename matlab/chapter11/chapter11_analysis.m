%% Chapitre 11 : mise a l'echelle, quantification et bruit d'approximation sur A3
% 1) reference haute precision A3_HIGH_PRECISION et noeuds internes
% 2) statistiques, covariance, dynamique -> decision sur les bits entiers
% 3) simulation au bit pres de A3 pour P0, P1, P2 (arrondi/troncature, saturation/wrap)
% 4) metriques MSE, SNR_q, poids, convergence (+ synthese si les rapports existent)
% La structure de A3 ne change pas : seuls les formats des points de quantification changent.

racine = fileparts(fileparts(fileparts(mfilename('fullpath'))));
dcsv = fullfile(racine, 'data', 'csv');
addpath(fileparts(mfilename('fullpath')));
load(fullfile(racine, 'data', 'inputs', 'dataset.mat'), 'x', 'd', 'Ns');

%% 1) reference haute precision (double, memes equations que A2/A3, sans quantification)
hp = simuler_a3(x, d, []);
hp.y_HP = hp.y; hp.e_HP = hp.e; hp.W_HP = hp.W;
save(fullfile(racine, 'data', 'ref', 'A3_HIGH_PRECISION.mat'), '-struct', 'hp');

% vecteur de noeuds z(n)
Z = [hp.x hp.d hp.y hp.e hp.mue hp.P hp.A hp.G hp.S hp.W];
noms = [{'x', 'd', 'y', 'e', 'mue'}, compose('p%d', 0:4), {'a1', 'a2', 'a3'}, ...
        compose('g%d', 0:4), compose('dw%d', 0:4), compose('w%d', 0:4)];

%% 2) statistiques et covariance
zm = mean(Z);
K = cov(Z);                 % normalisation 1/(Ns-1)
sig = sqrt(diag(K))';
R = K ./ (sig' * sig);   % correlation normalisee
st = table(noms', zm', diag(K), sig', min(Z)', max(Z)', max(abs(Z))', ...
    'VariableNames', {'signal', 'mean', 'variance', 'std', 'min', 'max', 'max_abs'});
writetable(st, fullfile(dcsv, 'chapter11_statistics.csv'));

[ii, jj] = ndgrid(1:numel(noms));
cv = table(noms(ii(:))', noms(jj(:))', K(:), R(:), ...
    'VariableNames', {'row_signal', 'column_signal', 'covariance', 'correlation'});
writetable(cv, fullfile(dcsv, 'chapter11_covariance.csv'));

% dynamique par famille de signaux
fam = {'entree', {'x'}; 'desire', {'d'}; 'sortie', {'y'}; 'erreur', {'e'}; 'mu_e', {'mue'}; ...
       'produits_FIR', compose('p%d', 0:4); 'accumulation_FIR', {'a1', 'a2', 'a3', 'y'}; ...
       'gradients', compose('g%d', 0:4); 'corrections', compose('dw%d', 0:4); ...
       'accumulateurs_maj', compose('w%d', 0:4)};
rg = table();
for f = 1:size(fam, 1)
    for s = fam{f, 2}
        k = strcmp(noms, s{1});
        rg = [rg; table(fam(f, 1), s, min(Z(:, k)), max(Z(:, k)), max(abs(Z(:, k))), ...
            'VariableNames', {'family', 'signal', 'min', 'max', 'max_abs'})]; %#ok<AGROW>
    end
end
writetable(rg, fullfile(dcsv, 'chapter11_signal_ranges.csv'));

%% decision sur les bits entiers
% A_design = max(max|z|, |moyenne| + delta*sigma) ; on ajoute la moyenne car plusieurs noeuds
% (w0, w2, y, d) ne sont pas centres : sigma seul sous-estime leur amplitude.
% delta = 3 : +/- 3 sigma, la crete observee est de toute facon prise en compte.
delta = 3;
grp = {'x', {'x'}, 'quantifie (Gateway In)'; 'd', {'d'}, 'quantifie (Gateway In)'; ...
       'y', {'y'}, 'quantifie (cy)'; 'e', {'e'}, 'quantifie (ce)'; 'mue', {'mue'}, 'quantifie (cmu)'; ...
       'p_k', compose('p%d', 0:4), 'pleine precision'; 'a_FIR', {'a1', 'a2', 'a3'}, 'pleine precision'; ...
       'g_k', compose('g%d', 0:4), 'pleine precision'; 'dw_k', compose('dw%d', 0:4), 'pleine precision'; ...
       'w0', {'w0'}, 'quantifie (cw0)'; 'w2', {'w2'}, 'quantifie (cw2)'; ...
       'w1_w3_w4', {'w1', 'w3', 'w4'}, 'quantifie (cw1, cw3, cw4)'};
Wref = 16;
dec = table();
for g = 1:size(grp, 1)
    k = ismember(noms, grp{g, 2});
    pic = max(max(abs(Z(:, k))));
    a_stat = max(abs(zm(k)) + delta * sig(k));
    A = max(pic, a_stat);
    I_th = floor(log2(A)) + 2;         % plus petit I tel que 2^(I-1) > A
    I = max(I_th, 0);                   % bin_pt <= n_bits dans Model Composer
    if I_th < 0
        why = sprintf('%s ; I theorique %d, ramene a 0 (bin_pt <= W)', grp{g, 3}, I_th);
    else
        why = grp{g, 3};
    end
    dec = [dec; table(grp(g, 1), max(var(Z(:, k))), max(sig(k)), pic, delta, A, I, Wref, Wref - I, {why}, ...
        'VariableNames', {'signal_group', 'variance', 'std', 'max_abs', 'delta', 'design_amplitude', ...
        'integer_bits', 'total_bits', 'fractional_bits', 'rationale'})]; %#ok<AGROW>
end
writetable(dec, fullfile(dcsv, 'chapter11_wordlength_decision.csv'));
disp(dec(:, 1:8));

%% 3) configurations
cfgs = {'P0', 'P0_ANALYSE', 'P1_ROUND', 'P1_TRUNC', 'P1_WRAP', 'P2', 'P2_TRUNC', 'P2_WRAP', ...
        'P1_DEPART', 'P2_DEPART', 'P2_UNIF1_SAT', 'P2_UNIF1_WRAP'};

% formats de chaque point (quantifies) et croissance naturelle des noeuds internes
fm = table();
for c = cfgs
    C = chapter11_config(c{1});
    qm = upper(C.quant); om = upper(C.ovf);
    pts = {'x', C.x; 'd', C.d; 'y', C.y; 'e', C.e; 'mue', C.mue};
    for k = 0:4, pts(end+1, :) = {sprintf('w%d', k), C.w(k+1, :)}; end %#ok<AGROW>
    for k = 1:size(pts, 1)
        fm = [fm; table(c, pts(k, 1), pts{k, 2}(1), pts{k, 2}(2), true, {qm}, {om}, ...
            'VariableNames', {'configuration', 'signal_group', 'word_length', 'fractional_bits', ...
            'signed', 'rounding_mode', 'overflow_mode'})]; %#ok<AGROW>
    end
    % pleine precision : produit (Wa+Wb, Fa+Fb), addition (+1 bit entier)
    for k = 0:4
        p = [C.w(k+1, 1) + C.x(1), C.w(k+1, 2) + C.x(2)];
        fm = [fm; table(c, {sprintf('p%d', k)}, p(1), p(2), true, {'FULL'}, {'FULL'}, ...
            'VariableNames', fm.Properties.VariableNames)]; %#ok<AGROW>
    end
    g = [C.mue(1) + C.x(1), C.mue(2) + C.x(2)];
    fm = [fm; table(c, {'g_k'}, g(1), g(2), true, {'FULL'}, {'FULL'}, 'VariableNames', fm.Properties.VariableNames)]; %#ok<AGROW>
    fm = [fm; table(c, {'dw_k (somme de 3)'}, g(1) + 2, g(2), true, {'FULL'}, {'FULL'}, 'VariableNames', fm.Properties.VariableNames)]; %#ok<AGROW>
end
writetable(fm, fullfile(dcsv, 'chapter11_signal_formats.csv'));

%% 4) simulation au bit pres et metriques
pr = table();
for c = cfgs
    C = chapter11_config(c{1});
    r = simuler_a3(x, d, C);
    qy = hp.y - r.y;
    l = table();
    l.configuration = c;
    l.word_length = C.W;
    l.rounding_mode = {upper(C.quant)};
    l.overflow_mode = {upper(C.ovf)};
    l.N_overflow = sum(cell2mat(struct2cell(r.ovf)));
    l.overflow_detail = {detail(r.ovf)};
    l.MSE_y = mean(qy.^2);
    l.SNR_q_dB = 10*log10(sum(hp.y.^2) / sum(qy.^2));
    l.MSE_e = mean((hp.e - r.e).^2);
    l.Ew_final = max(abs(r.W(end, :) - hp.W(end, :)));
    l.Ew_max = max(max(abs(r.W - hp.W)));
    l.MSE_start = mean(r.e(1:200).^2);
    l.MSE_ss = mean(r.e(1801:2000).^2);
    l.Ge_dB = 10*log10(l.MSE_start / l.MSE_ss);
    % comparaison avec la simulation Model Composer de la meme configuration, si elle existe
    l.max_diff_vs_mc = ecart_mc(racine, c{1}, r);
    % synthese OOC si elle a ete faite
    [l.lut, l.ff, l.dsp, l.bram, l.critical_path_ns, l.wns_ns] = lire_synthese(racine, c{1});
    l.fmax_mhz = 1000 / (10 - l.wns_ns);
    pr = [pr; l]; %#ok<AGROW>
end
writetable(pr, fullfile(dcsv, 'chapter11_precision.csv'));
disp(pr(:, {'configuration', 'N_overflow', 'MSE_y', 'SNR_q_dB', 'Ew_final', 'MSE_ss', 'Ge_dB', 'max_diff_vs_mc', 'lut', 'ff', 'wns_ns'}));

%% ------------------------------------------------------------------------
function r = simuler_a3(x, d, C)
% A3 au bit pres (C vide : double precision). Meme fonction que A2 ; le retiming
% ne change que la latence de sortie (y et e en retard de 1), sans effet sur les valeurs.
N = 5; mu = 0.25; D1 = 5; D2 = 3; Ns = numel(x);
ovf = struct('x', 0, 'd', 0, 'y', 0, 'e', 0, 'mue', 0, 'w', 0);
if isempty(C)
    fx = []; fd = []; fy = []; fe = []; fmu = []; fw = cell(1, 5); qm = ''; om = '';
else
    fx = C.x; fd = C.d; fy = C.y; fe = C.e; fmu = C.mue; fw = num2cell(C.w, 2)'; qm = C.quant; om = C.ovf;
end
xq = zeros(Ns, 1); dq = zeros(Ns, 1);
for n = 1:Ns
    [xq(n), o] = quant(x(n), fx, qm, om); ovf.x = ovf.x + o;
    [dq(n), o] = quant(d(n), fd, qm, om); ovf.d = ovf.d + o;
end
X = zeros(Ns, N);
for k = 0:N-1, X(k+1:end, k+1) = xq(1:end-k); end
W = zeros(Ns, N); y = zeros(Ns, 1); e = zeros(Ns, 1); mue = zeros(Ns, 1);
P = zeros(Ns, N); A = zeros(Ns, 3); G = zeros(Ns, N); S = zeros(Ns, N);
for n = 1:Ns
    if n > D2, wold = W(n-D2, :); else, wold = zeros(1, N); end
    P(n, :) = wold .* X(n, :);
    acc = cumsum(P(n, :));
    A(n, :) = acc(2:4);
    [y(n), o] = quant(acc(5), fy, qm, om); ovf.y = ovf.y + o;
    [e(n), o] = quant(dq(n) - y(n), fe, qm, om); ovf.e = ovf.e + o;
    m = n - D1;
    if m >= 1
        [mue(n), o] = quant(mu * e(m), fmu, qm, om); ovf.mue = ovf.mue + o;
        G(n, :) = mue(n) * X(m, :);
    end
    S(n, :) = G(n, :);
    if n > 1, S(n, :) = S(n, :) + G(n-1, :); end
    if n > 2, S(n, :) = S(n, :) + G(n-2, :); end
    for k = 1:N
        [W(n, k), o] = quant(wold(k) + S(n, k), fw{k}, qm, om); ovf.w = ovf.w + o;
    end
end
r = struct('x', xq, 'd', dq, 'y', y, 'e', e, 'mue', mue, 'P', P, 'A', A, 'G', G, 'S', S, 'W', W, 'ovf', ovf);
end

function [v, o] = quant(v, f, qm, om)
% Fix(W,F) signe ; arrondi au plus proche avec egalite vers +/- inf (comme Model Composer) ou troncature
o = 0;
if isempty(f), return; end
s = v * 2^f(2);
if strcmp(qm, 'round'), s = sign(s) * floor(abs(s) + 0.5); else, s = floor(s); end
lo = -2^(f(1)-1); hi = 2^(f(1)-1) - 1;
if s < lo || s > hi
    o = 1;
    if strcmp(om, 'sat'), s = min(max(s, lo), hi);
    else, s = mod(s - lo, 2^f(1)) + lo; end
end
v = s / 2^f(2);
end

function t = detail(ovf)
c = fieldnames(ovf); t = '';
for k = 1:numel(c)
    if ovf.(c{k}) > 0, t = [t sprintf('%s:%d ', c{k}, ovf.(c{k}))]; end %#ok<AGROW>
end
t = strtrim(t);
end

function dmax = ecart_mc(racine, nom, r)
dmax = NaN;
if strcmp(nom, 'P0')
    f = fullfile(racine, 'data', 'mc', 'A3_mc.mat');
else
    f = fullfile(racine, 'data', 'mc', 'chapter11', [nom '_mc.mat']);
end
if ~exist(f, 'file'), return; end
m = load(f);
% sorties MC de A3 : y et e en retard de 1 coup d'horloge
L = 1;
n = min(numel(m.y_mc) - L, numel(r.y));
dy = abs(m.y_mc(1+L:L+n) - r.y(1:n));
de = abs(m.e_mc(1+L:L+n) - r.e(1:n));
dw = abs(m.W_mc(1:size(r.W, 1), :) - r.W);
dmax = max([dy(:); de(:); dw(:)]);
end

function [lut, ff, dsp, bram, cp, wns] = lire_synthese(racine, nom)
lut = NaN; ff = NaN; dsp = NaN; bram = NaN; cp = NaN; wns = NaN;
if strcmp(nom, 'P0')
    d = fullfile(racine, 'synthesis', 'A3'); p = 'A3';
else
    d = fullfile(racine, 'synthesis', 'chapter11', nom); p = nom;
end
f = fullfile(d, [p '_timing_summary.rpt']);
if ~exist(f, 'file'), return; end
txt = fileread(f);
t = regexp(txt, 'WNS\(ns\)[^\n]*\n[^\n]*\n\s*(-?[\d.]+)', 'tokens', 'once'); wns = str2double(t{1});
t = regexp(txt, 'Data Path Delay:\s*([\d.]+)ns', 'tokens', 'once'); cp = str2double(t{1});
u = fileread(fullfile(d, [p '_utilization.rpt']));
cle = {'\| Slice LUTs\*?\s*\|', '\|\s*Register as Flip Flop\s*\|', '\| DSPs\s*\|', '\| Block RAM Tile\s*\|'};
v = zeros(1, 4);
for k = 1:4
    t = regexp(u, [cle{k} '\s*([\d.]+)'], 'tokens', 'once'); v(k) = str2double(t{1});
end
lut = v(1); ff = v(2); dsp = v(3); bram = v(4);
end
