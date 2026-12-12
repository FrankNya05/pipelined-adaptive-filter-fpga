%% Comparaison entre flots : HLS (Lab A), VHDL (Lab B) et Model Composer
% 1) validation fonctionnelle des reproductions sur le jeu de donnees du projet
% 2) table cross_flow_comparison.csv construite a partir des rapports bruts
% Resultats : data/csv/cross_flow_signals.csv, cross_flow_validation.csv,
%             cross_flow_comparison.csv

racine = fileparts(fileparts(fileparts(mfilename('fullpath'))));
dcsv = fullfile(racine, 'data', 'csv');
dsyn = fullfile(racine, 'synthesis');
Tclk = 10;

%% 1) signaux et validation
A1 = readtable(fullfile(dcsv, 'A1_LMS_signals.csv'));
S0 = readtable(fullfile(racine, 'data', 'hls', 'HLS_S0_cosim_signals.csv'));
S3 = readtable(fullfile(racine, 'data', 'hls', 'HLS_S3_cosim_signals.csv'));
V  = readtable(fullfile(racine, 'data', 'vhdl', 'VHDL_B3_signals.csv'));

sig = table(A1.n, A1.d, A1.y_matlab, A1.y_mc, S0.y_hls, S3.y_hls, V.y_vhdl_int / 2^14, ...
    'VariableNames', {'n', 'd', 'y_matlab', 'y_mc_A1', 'y_hls_S0', 'y_hls_S3', 'y_vhdl16'});
writetable(sig, fullfile(dcsv, 'cross_flow_signals.csv'));

noms = {'MC_A1', 'LabA_HLS_S0_repro', 'LabA_HLS_S3_repro', 'LabB_VHDL16_repro'};
ys = {sig.y_mc_A1, sig.y_hls_S0, sig.y_hls_S3, sig.y_vhdl16};
val = table();
for k = 1:numel(noms)
    y = ys{k};
    e = sig.d - y;
    l = table();
    l.implementation_id = noms(k);
    l.n_compares = numel(y);
    l.Emax_y_vs_matlab = max(abs(y - sig.y_matlab));
    l.MSE_y_vs_matlab = mean((y - sig.y_matlab).^2);
    l.Emax_y_vs_mc_A1 = max(abs(y - sig.y_mc_A1));
    l.MSE_start = mean(e(1:200).^2);
    l.MSE_ss = mean(e(1801:2000).^2);
    l.Ge_dB = 10*log10(l.MSE_start / l.MSE_ss);
    val = [val; l]; %#ok<AGROW>
end
writetable(val, fullfile(dcsv, 'cross_flow_validation.csv'));
disp(val);

%% 2) table de comparaison
% colonnes de l'annexe A.3, plus le throughput en echantillons/s
c = {};

% Lab A3 solutionS3 tel que remis (estimation HLS seulement)
r = 'synthesis/historique/LabA3_solutionS3/fir_LMS_csynth.rpt';
[lat, ii, est, res] = lire_csynth(fullfile(racine, r));
c(end+1, :) = {'LabA3_S3_original', 'Vitis HLS', 'Lab A3 solutionS3', ...
    'LMS avec adaptation limitee a nbTrain echantillons', 'int 32 bits', 'xc7k160t-ffv676-1', Tclk, ...
    'estimation C synthesis', lat, ii, 1/ii, est, NaN, 1000/est, res(1), res(2), res(3), res(4), r, 'original', 'C'};

% Lab A reproduit (S0 sans pipeline, S3 pipeline) : latence et II mesures en co-simulation
for s = {'S0', 'S3'}
    p = ['LabA_HLS_' s{1}];
    [lat, ii] = lire_cosim(fullfile(dsyn, p, [p '_cosim.rpt']));
    [wns, dp, res] = lire_vivado(fullfile(dsyn, p), p);
    c(end+1, :) = {[p '_repro'], 'Vitis HLS', ['Lab A3 directives ' s{1}], ...
        'LMS conventionnel (code du labo, adaptation sur 2000 ech.)', 'P0 Fix16 (ap_fixed, RND_INF/SAT)', ...
        'xc7k160tfbg676-3', Tclk, 'synthese OOC Vivado', lat, ii, 1/ii, dp, wns, 1000/(Tclk - wns), ...
        res(1), res(2), res(3), res(4), ['synthesis/' p '/'], 'reproduit', 'A'}; %#ok<AGROW>
end

% Lab B3 tel que remis (8 bits, rapport apres implementation, avec buffers d'E/S)
r = 'synthesis/historique/LabB3_B3_Submission/';
[wns, dp, res] = lire_vivado_hist(fullfile(racine, r));
c(end+1, :) = {'LabB3_original', 'VHDL/Vivado', 'Lab B3 B3_Submission', ...
    'LMS conventionnel, mu = 0.125', 'Q1.7 8 bits, troncature', 'xc7k160t-ffv676-1', Tclk, ...
    'implementation (avec E/S)', 0, NaN, 1, dp, wns, 1000/(Tclk - wns), ...
    res(1), res(2), res(3), res(4), r, 'original', 'C'};

% Lab B3 reproduit en 16 bits
p = 'LabB_VHDL16';
[wns, dp, res] = lire_vivado(fullfile(dsyn, p), p);
c(end+1, :) = {'LabB_VHDL16_repro', 'VHDL/Vivado', 'Lab B3 passe en 16 bits', ...
    'LMS conventionnel, mu = 0.25', 'Fix16 E/S, troncature, accumulateurs 32 bits', ...
    'xc7k160tfbg676-3', Tclk, 'synthese OOC Vivado', 0, NaN, 1, dp, wns, 1000/(Tclk - wns), ...
    res(1), res(2), res(3), res(4), ['synthesis/' p '/'], 'reproduit', 'B'};

% Model Composer : A1 (reference de la comparaison) et A3 (architecture transformee)
mc = {'A1', 'MC_A1', 'LMS conventionnel', 0, 'A'; ...
      'A3', 'MC_A3', 'RLA D1=5 D2=3 LA=3 + retiming', 1, 'B'};
for k = 1:size(mc, 1)
    [wns, dp, res] = lire_vivado(fullfile(dsyn, mc{k,1}), mc{k,1});
    c(end+1, :) = {mc{k,2}, 'Model Composer', ['projet ' mc{k,1}], mc{k,3}, 'P0 Fix16 (Convert Round/Saturate)', ...
        'xc7k160tfbg676-3', Tclk, 'synthese OOC Vivado', mc{k,4}, NaN, 1, dp, wns, 1000/(Tclk - wns), ...
        res(1), res(2), res(3), res(4), ['synthesis/' mc{k,1} '/'], 'projet', mc{k,5}}; %#ok<AGROW>
end

T = cell2table(c, 'VariableNames', {'implementation_id', 'flow', 'source_activity', 'algorithm_variant', ...
    'numeric_format', 'target_fpga', 'clock_constraint_ns', 'synthesis_stage', 'latency_cycles', ...
    'initiation_interval', 'throughput_samples_per_cycle', 'critical_path_ns', 'wns_ns', 'fmax_mhz', ...
    'lut', 'ff', 'dsp', 'bram', 'source_report', 'original_or_reproduced', 'directly_comparable'});
T.throughput_msamples_per_s = T.fmax_mhz .* T.throughput_samples_per_cycle;
writetable(T, fullfile(dcsv, 'cross_flow_comparison.csv'));
disp(T(:, {'implementation_id', 'latency_cycles', 'initiation_interval', 'critical_path_ns', 'wns_ns', ...
    'fmax_mhz', 'throughput_msamples_per_s', 'lut', 'ff', 'dsp'}));

%% fonctions de lecture des rapports
function [wns, dp, res] = lire_vivado(d, p)
    txt = fileread(fullfile(d, [p '_timing_summary.rpt']));
    t = regexp(txt, 'WNS\(ns\)[^\n]*\n[^\n]*\n\s*(-?[\d.]+)', 'tokens', 'once');
    wns = str2double(t{1});
    t = regexp(txt, 'Data Path Delay:\s*([\d.]+)ns', 'tokens', 'once');
    dp = str2double(t{1});
    res = lire_util(fullfile(d, [p '_utilization.rpt']));
end

function [wns, dp, res] = lire_vivado_hist(d)
    txt = fileread(fullfile(d, 'timing.rpt'));
    t = regexp(txt, 'Slack \(\w+\)\s*:\s*(-?[\d.]+)ns', 'tokens', 'once');
    wns = str2double(t{1});
    t = regexp(txt, 'Data Path Delay:\s*([\d.]+)ns', 'tokens', 'once');
    dp = str2double(t{1});
    res = lire_util(fullfile(d, 'utilization.rpt'));
end

function res = lire_util(f)
    txt = fileread(f);
    cle = {'\| Slice LUTs\*?\s*\|', '\|\s*Register as Flip Flop\s*\|', '\| DSPs\s*\|', '\| Block RAM Tile\s*\|'};
    res = zeros(1, 4);
    for k = 1:4
        t = regexp(txt, [cle{k} '\s*([\d.]+)'], 'tokens', 'once');
        res(k) = str2double(t{1});
    end
end

function [lat, ii, est, res] = lire_csynth(f)
    txt = fileread(f);
    t = regexp(txt, '\|ap_clk\s*\|\s*[\d.]+ ns\|\s*([\d.]+) ns', 'tokens', 'once');
    est = str2double(t{1});
    t = regexp(txt, 'Latency \(cycles\).*?\n.*?\n.*?\n\s*\|\s*(\d+)\|\s*(\d+)\|[^|]*\|[^|]*\|\s*(\d+)\|\s*(\d+)\|', 'tokens', 'once');
    lat = str2double(t{2}); ii = str2double(t{4});
    t = regexp(txt, '\|Total\s*\|\s*(\d+)\|\s*(\d+)\|\s*(\d+)\|\s*(\d+)\|', 'tokens', 'once');
    % ordre du rapport HLS : BRAM, DSP, FF, LUT
    res = [str2double(t{4}) str2double(t{3}) str2double(t{2}) str2double(t{1})];
end

function [lat, ii] = lire_cosim(f)
    txt = fileread(f);
    t = regexp(txt, '\|\s*VHDL\|\s*Pass\|\s*(\d+)\|\s*(\d+)\|\s*(\d+)\|\s*(\d+)\|\s*(\d+)\|\s*(\d+)\|', 'tokens', 'once');
    lat = str2double(t{3}); ii = str2double(t{6});
end
