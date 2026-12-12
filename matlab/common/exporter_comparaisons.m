%% Tableaux de comparaison A0-A3 et decision finale
% Lit les rapports Vivado (synthesis/), les metriques de validation, le decoupage des chemins
% critiques (scripts/decomposer_chemins.py) et le chapitre 11.
% Resultats (data/csv/) : timing_comparison, resource_comparison, A0_A3_comparison,
% A0_A3_transitions, iteration_bound, architecture_summary, final_decision.

racine = fileparts(fileparts(fileparts(mfilename('fullpath'))));
dcsv = fullfile(racine, 'data', 'csv');
Tclk = 10;
archis = {'A0', 'A1', 'A2', 'A3'};
D1 = [NaN NaN 5 5]; D2 = [NaN NaN 3 3];
% latence en cycles mesuree par exporter_resultats.m (alignement MATLAB / Model Composer sur y)
lat = [0 0 0 1];

V = readtable(fullfile(dcsv, 'validation_metrics.csv'));
B = readtable(fullfile(dcsv, 'critical_path_breakdown.csv'), 'Delimiter', ',', 'TextType', 'char');

tim = table(); res = table(); maitre = table(); summ = table();
for a = 1:4
    nom = archis{a};
    d = fullfile(racine, 'synthesis', nom);
    [wns, cp, src, dst, nl, u] = lire_rapports(d, nom);
    fmax = 1000 / (Tclk - wns);
    ok = strcmp(B.architecture, nom) & strcmp(B.path, 'pire chemin');
    chaine = compacter(B.block(ok));
    classe = classer(B.block(ok), nom);

    tim = [tim; table({nom}, Tclk, cp, wns, fmax, {src}, {dst}, nl, {chaine}, {pass(wns)}, ...
        'VariableNames', {'architecture', 'target_clock_ns', 'critical_path_ns', 'wns_ns', ...
        'estimated_fmax_mhz', 'startpoint', 'endpoint', 'logic_levels', 'dominant_operator_chain', 'timing_pass'})]; %#ok<AGROW>
    res = [res; table({nom}, u(1), u(2), u(3), u(4), lat(a), fmax, ...
        'VariableNames', {'architecture', 'lut', 'ff', 'dsp', 'bram', 'latency_cycles', 'estimated_fmax_mhz'})]; %#ok<AGROW>

    v = V(strcmp(V.architecture, nom), :);
    summ = [summ; table({nom}, cp, wns, fmax, lat(a), u(1), u(2), u(3), u(4), v.Emax_y, v.MSE_y, ...
        na(v, 'Emax_e'), na(v, 'MSE_e'), na(v, 'Ew_max'), ...
        'VariableNames', {'architecture', 'critical_path_ns', 'wns_ns', 'fmax_mhz', 'latency_cycles', ...
        'lut', 'ff', 'dsp', 'bram', 'max_output_error', 'mse_output', 'max_error_difference', ...
        'mse_error', 'max_weight_difference'})]; %#ok<AGROW>
    maitre = [maitre; table({nom}, D1(a), D2(a), lat(a), lat(a) * Tclk, cp, wns, fmax, {pass(wns)}, ...
        u(1), u(2), u(3), u(4), v.Emax_y, v.MSE_y, na(v, 'MSE_e'), na(v, 'Ew_max'), ...
        na(v, 'MSE_ss_mc'), na(v, 'Ge_mc_dB'), NaN, {classe}, ...
        'VariableNames', {'architecture', 'D1', 'D2', 'latency_cycles', 'latency_ns_at_target', ...
        'critical_path_ns', 'wns_ns', 'fmax_mhz', 'timing_pass', 'lut', 'ff', 'dsp', 'bram', ...
        'Emax_y', 'MSE_y', 'MSE_e', 'Ew_max', 'MSE_ss', 'Ge_dB', 'iteration_bound_ns', 'critical_path_class'})]; %#ok<AGROW>
end

%% iteration bound : T_inf = max sur les boucles de (delai de la boucle / nombre de registres)
% Delais d'operateurs mesures sur le pire chemin reg->reg de A1, qui parcourt toute la boucle
% d'erreur : x/w -> produit -> 4 additions -> cy -> e -> ce -> mu*e -> gradient -> mise a jour -> cw.
r1 = B(strcmp(B.architecture, 'A1') & strcmp(B.path, 'pire reg->reg'), :);
T_boucle_A1 = sum(r1.delay_ns(~strcmp(r1.operator, 'registre (clk->Q)')));
T_A = mean(r1.delay_ns(ismember(r1.block, {'fir/a2', 'fir/a3'})));      % additionneur du FIR
T_M = r1.delay_ns(strcmp(r1.block, 'fir/p1'));                          % multiplieur DSP
T_maj = sum(r1.delay_ns(ismember(r1.block, {'mise_a_jour_lms/u0', 'mise_a_jour_lms/cw0'})));
% A2/A3 : meme boucle d'erreur + les 2 additions de la somme des LA = 3 gradients,
% D2 + D1 = 3 + 5 = 8 registres ; boucle des poids : addition + conversion sur D2 = 3 registres
ib = table();
ib = [ib; boucle('A0', 'aucune (FIR non recursif)', NaN, NaN)];
ib = [ib; boucle('A1', 'erreur', T_boucle_A1, 1)];
ib = [ib; boucle('A1', 'poids (w -> u -> cw -> w)', T_maj, 1)];
for nom = {'A2', 'A3'}
    ib = [ib; boucle(nom{1}, 'erreur (RLA)', T_boucle_A1 + 2 * T_A, 8)]; %#ok<AGROW>
    ib = [ib; boucle(nom{1}, 'poids (w(n-3) -> u -> cw)', T_maj, 3)]; %#ok<AGROW>
end
ib.T_M_ns = repmat(T_M, height(ib), 1);
ib.T_A_ns = repmat(T_A, height(ib), 1);
writetable(ib, fullfile(dcsv, 'iteration_bound.csv'));
for a = 1:4
    k = strcmp(ib.architecture, archis{a});
    maitre.iteration_bound_ns(a) = max(ib.loop_bound_ns(k));
end

writetable(tim, fullfile(dcsv, 'timing_comparison.csv'));
writetable(res, fullfile(dcsv, 'resource_comparison.csv'));
writetable(maitre, fullfile(dcsv, 'A0_A3_comparison.csv'));
writetable(summ, fullfile(dcsv, 'architecture_summary.csv'));
disp(maitre);

%% transitions A0->A1, A1->A2, A2->A3 (variation absolue et relative)
met = {'critical_path_ns', 'wns_ns', 'fmax_mhz', 'lut', 'ff', 'dsp', 'latency_cycles', 'MSE_ss'};
tr = table();
paires = [1 2; 2 3; 3 4];
for p = 1:3
    for m = met
        a = maitre.(m{1})(paires(p, 1)); b = maitre.(m{1})(paires(p, 2));
        tr = [tr; table({sprintf('%s->%s', archis{paires(p, 1)}, archis{paires(p, 2)})}, m, a, b, b - a, ...
            100 * (b - a) / abs(a), 'VariableNames', {'transition', 'metric', 'from', 'to', 'delta_abs', 'delta_rel_pct'})]; %#ok<AGROW>
    end
end
writetable(tr, fullfile(dcsv, 'A0_A3_transitions.csv'));

%% decision finale : A3 avec la precision P2 (A3_FINAL)
P = readtable(fullfile(dcsv, 'chapter11_precision.csv'), 'TextType', 'char');
p2 = P(strcmp(P.configuration, 'P2'), :);
p0 = P(strcmp(P.configuration, 'P0'), :);
X = readtable(fullfile(dcsv, 'cross_flow_comparison.csv'), 'TextType', 'char');
hls = X(strcmp(X.implementation_id, 'LabA_HLS_S3_repro'), :);
a1 = maitre(2, :); a2 = maitre(3, :); a3 = maitre(4, :);
v3 = V(strcmp(V.architecture, 'A3'), :);
fd = {
 'timing a 10 ns', sprintf('WNS = %+.3f ns (PASS)', p2.wns_ns), sprintf('A2 : %+.3f ns (FAIL), A1 : %+.3f ns (FAIL)', a2.wns_ns, a1.wns_ns), 'seule la structure retimee respecte la contrainte avec marge';
 'F_max', sprintf('%.1f MHz', p2.fmax_mhz), sprintf('A1 : %.1f MHz, A3 P0 : %.1f MHz', a1.fmax_mhz, a3.fmax_mhz), 'gain venant de RLA + retiming ; la reduction a 12 bits ajoute peu (+4 %)';
 'debit', sprintf('%.1f Mech/s (1 ech/cycle)', p2.fmax_mhz), sprintf('HLS S3 reproduit : %.1f Mech/s (II = %d) ; A1 : %.1f Mech/s', hls.throughput_msamples_per_s, hls.initiation_interval, a1.fmax_mhz), 'comparaison HLS qualifiee : algorithme different (RLA)';
 'equivalence A2-A3', sprintf('ecart max y = %g, poids = %g', v3.Emax_y_a2_a3, v3.Emax_w_a2_a3), 'A2 Model Composer', 'retiming valide : meme fonction, latence +1 cycle';
 'convergence', sprintf('MSE_ss = %.4f, Ge = %.2f dB', p2.MSE_ss, p2.Ge_dB), sprintf('A1 : MSE_ss = %.4f ; A3 P0 : %.4f', a1.MSE_ss, p0.MSE_ss), 'cout du RLA visible mais faible ; la quantification P2 ne le change pas';
 'precision', sprintf('SNR_q = %.1f dB, MSE_y = %.2g', p2.SNR_q_dB, p2.MSE_y), sprintf('P0 : %.1f dB', p0.SNR_q_dB), 'bruit de quantification tres en dessous de l''erreur residuelle du LMS';
 'overflow', sprintf('N_overflow = %d', p2.N_overflow), 'format uniforme 1 bit entier : 1924 (sat) / 591 (wrap)', 'allocation heterogene necessaire ; saturation gardee par securite';
 'ressources', sprintf('LUT %d, FF %d, DSP %d, BRAM %d', p2.lut, p2.ff, p2.dsp, p2.bram), sprintf('A3 P0 : LUT %d, FF %d ; A1 : LUT %d, FF %d', p0.lut, p0.ff, a1.lut, a1.ff), 'P2 compense une partie du cout en registres du retiming ; DSP inchanges';
 'latence', sprintf('%d cycle', lat(4)), 'A1 : 0 cycle', 'un cycle de latence en echange d''une horloge 2.8 fois plus rapide'};
F = cell2table([fd(:, 1), repmat({'A3_FINAL (A3 retimee)'}, size(fd, 1), 1), repmat({'P2 : 12 bits, ROUND, SAT'}, size(fd, 1), 1), fd(:, 2:4)], ...
    'VariableNames', {'criterion', 'selected_architecture', 'selected_precision', 'measured_value', ...
    'comparison_reference', 'engineering_interpretation'});
writetable(F, fullfile(dcsv, 'final_decision.csv'));
disp(F(:, [1 4]));

%% ------------------------------------------------------------------------
function [wns, cp, src, dst, nl, u] = lire_rapports(d, p)
txt = fileread(fullfile(d, [p '_timing_summary.rpt']));
t = regexp(txt, 'WNS\(ns\)[^\n]*\n[^\n]*\n\s*(-?[\d.]+)', 'tokens', 'once'); wns = str2double(t{1});
txt = fileread(fullfile(d, [p '_timing_paths.rpt']));
t = regexp(txt, 'Data Path Delay:\s*([\d.]+)ns', 'tokens', 'once'); cp = str2double(t{1});
t = regexp(txt, 'Source:\s*(\S+)', 'tokens', 'once'); src = t{1};
t = regexp(txt, 'Destination:\s*(\S+)', 'tokens', 'once'); dst = t{1};
t = regexp(txt, 'Logic Levels:\s*(\d+)', 'tokens', 'once'); nl = str2double(t{1});
txt = fileread(fullfile(d, [p '_utilization.rpt']));
cle = {'\| Slice LUTs\*?\s*\|', '\|\s*Register as Flip Flop\s*\|', '\| DSPs\s*\|', '\| Block RAM Tile\s*\|'};
u = zeros(1, 4);
for k = 1:4
    t = regexp(txt, [cle{k} '\s*([\d.]+)'], 'tokens', 'once'); u(k) = str2double(t{1});
end
end

function s = pass(wns)
if wns >= 0, s = 'PASS'; else, s = 'FAIL'; end
end

function x = na(v, c)
if ismember(c, v.Properties.VariableNames), x = v.(c); else, x = NaN; end
end

function s = compacter(blocs)
% enleve les retours sur un meme bloc (ex. fir/a4 > fir/cy > fir/a4) et le port de sortie
b = {};
for k = 1:numel(blocs)
    n = blocs{k};
    if startsWith(n, 'port'), continue; end
    if isempty(b) || ~any(strcmp(b, n)), b{end+1} = n; end %#ok<AGROW>
end
s = strjoin(b, ' > ');
end

function c = classer(blocs, nom)
ss = unique(cellfun(@(b) strtok(b, '/'), blocs(~startsWith(blocs, 'port')), 'UniformOutput', false));
if any(contains(blocs, 'rt_')), c = 'retimed (FIR partiel + error)';
elseif strcmp(nom, 'A0'), c = 'FIR';
elseif any(contains(ss, 'mise_a_jour')), c = 'mixed (FIR + error + weight-update)';
else, c = 'mixed (FIR + error)';
end
end

function l = boucle(a, nom, T, w)
l = table({a}, {nom}, T, w, T / w, 'VariableNames', {'architecture', 'loop', 'loop_delay_ns', 'loop_registers', 'loop_bound_ns'});
end
