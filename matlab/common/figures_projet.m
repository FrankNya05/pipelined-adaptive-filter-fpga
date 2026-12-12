%% Figures du rapport (a partir des CSV de data/csv) -> figures/*.png
racine = fileparts(fileparts(fileparts(mfilename('fullpath'))));
dcsv = fullfile(racine, 'data', 'csv');
dfig = fullfile(racine, 'figures');
if ~exist(dfig, 'dir'), mkdir(dfig); end
fen = 50;     % moyenne glissante de e^2 sur 50 echantillons
sauver = @(f, nom) exportgraphics(f, fullfile(dfig, [nom '.png']), 'Resolution', 150);

%% A0 : superposition MATLAB / Model Composer
S = readtable(fullfile(dcsv, 'A0_FIR_signals.csv'));
f = figure('Visible', 'off', 'Position', [100 100 900 500]);
subplot(2, 1, 1); plot(S.n, S.y_matlab, 'b', S.n, S.y_mc, 'r--'); grid on; xlim([1 200]);
legend('y MATLAB', 'y Model Composer'); ylabel('y(n)'); title('A0 : sortie du FIR (200 premiers echantillons)');
subplot(2, 1, 2); plot(S.n, abs(S.y_matlab - S.y_mc), 'k'); grid on;
ylabel('|y_{MATLAB} - y_{MC}|'); xlabel('n'); title(sprintf('ecart max = %g', max(abs(S.y_matlab - S.y_mc))));
sauver(f, 'A0_sortie'); close(f);

%% A1, A2, A3 : les quatre figures obligatoires
archis = {'A1', 'A1_LMS'; 'A2', 'A2_RLA_D1_5_D2_3'; 'A3', 'A3_RLA_Retimed'};
for a = 1:3
    S = readtable(fullfile(dcsv, [archis{a, 2} '_signals.csv']));
    W = readtable(fullfile(dcsv, [archis{a, 2} '_weights.csv']));
    nom = archis{a, 1};

    f = figure('Visible', 'off', 'Position', [100 100 900 550]);
    zones = {[1 150], [1851 2000]};
    for z = 1:2
        subplot(2, 1, z);
        plot(S.n, S.d, 'k:', S.n, S.y_matlab, 'b', S.n, S.y_mc, 'r--'); grid on; xlim(zones{z});
        ylabel('amplitude');
        title(sprintf('%s : d(n), y(n) MATLAB et Model Composer, n = %d a %d', nom, zones{z}));
    end
    legend('d', 'y MATLAB', 'y MC', 'Location', 'best'); xlabel('n');
    sauver(f, [nom '_sortie']); close(f);

    f = figure('Visible', 'off', 'Position', [100 100 900 450]);
    plot(S.n, S.e_matlab, 'b', S.n, S.e_mc, 'r--'); grid on;
    legend('e MATLAB', 'e Model Composer'); xlabel('n'); ylabel('e(n)');
    title(sprintf('%s : erreur (ecart max MATLAB/MC = %.3g)', nom, max(abs(S.e_matlab - S.e_mc), [], 'omitnan')));
    sauver(f, [nom '_erreur']); close(f);

    f = figure('Visible', 'off', 'Position', [100 100 900 450]);
    m1 = movmean(S.e_matlab.^2, fen); m2 = movmean(S.e_mc.^2, fen, 'omitnan');
    semilogy(S.n, m1, 'b', S.n, m2, 'r--'); grid on;
    legend('MATLAB', 'Model Composer'); xlabel('n'); ylabel(sprintf('moyenne glissante de e^2 (%d ech.)', fen));
    title(sprintf('%s : erreur quadratique, MSE_{ss} (1801-2000) = %.4f', nom, mean(S.e_mc(1801:2000).^2)));
    sauver(f, [nom '_mse']); close(f);

    f = figure('Visible', 'off', 'Position', [100 100 900 500]);
    c = lines(5); hold on; h = gobjects(1, 5);
    for k = 0:4
        h(k+1) = plot(W.n, W.(sprintf('w%d_matlab', k)), '-', 'Color', c(k+1, :), 'LineWidth', 1);
        plot(W.n, W.(sprintf('w%d_mc', k)), '--', 'Color', 0.6 * c(k+1, :));
    end
    grid on; xlabel('n'); ylabel('w_k(n)');
    legend(h, compose('w%d', 0:4), 'Location', 'eastoutside');
    title(sprintf('%s : trajectoires des poids (trait plein MATLAB, pointille MC)', nom));
    sauver(f, [nom '_poids']); close(f);
end

%% migration du chemin critique (pire chemin reg->reg, decoupe par bloc)
B = readtable(fullfile(dcsv, 'critical_path_breakdown.csv'), 'Delimiter', ',', 'TextType', 'char');
ordre = {'A1', 'A2', 'A3', 'A3_P2'};
coul = containers.Map({'fir', 'erreur', 'mise_a_jour_lms', 'structure_d1', 'reg'}, ...
    {[0.30 0.55 0.85], [0.90 0.45 0.20], [0.40 0.70 0.35], [0.6 0.6 0.6], [0.2 0.2 0.2]});
f = figure('Visible', 'off', 'Position', [100 100 1000 420]); hold on;
for a = 1:numel(ordre)
    r = B(strcmp(B.architecture, ordre{a}) & strcmp(B.path, 'pire reg->reg'), :);
    x0 = 0;
    for k = 1:height(r)
        s = strtok(r.block{k}, '/');
        if strcmp(r.operator{k}, 'registre (clk->Q)'), s = 'reg'; end
        if ~isKey(coul, s), s = 'structure_d1'; end
        rectangle('Position', [x0 a-0.3 r.delay_ns(k) 0.6], 'FaceColor', coul(s), 'EdgeColor', 'w');
        if r.delay_ns(k) > 0.8
            text(x0 + r.delay_ns(k)/2, a, strrep(r.block{k}(find([r.block{k} '/'] == '/', 1)+1:end), '_', '\_'), ...
                'HorizontalAlignment', 'center', 'FontSize', 7, 'Color', 'w');
        end
        x0 = x0 + r.delay_ns(k);
    end
    text(x0 + 0.2, a, sprintf('%.2f ns', x0), 'FontSize', 9);
end
xline(10, 'r--', 'T_{clk} = 10 ns', 'LabelOrientation', 'horizontal', 'LabelVerticalAlignment', 'bottom');
set(gca, 'YTick', 1:numel(ordre), 'YTickLabel', {'A1', 'A2', 'A3 (P0)', 'A3 (P2)'}, 'YDir', 'reverse');
xlabel('delai cumule du pire chemin registre -> registre (ns)'); xlim([0 20]); grid on;
title('Migration du chemin critique (bleu : FIR, orange : erreur, vert : mise a jour, noir : clk->Q)');
sauver(f, 'migration_chemin_critique'); close(f);

%% chapitre 11
P = readtable(fullfile(dcsv, 'chapter11_precision.csv'), 'TextType', 'char');
cfg = {'P0', 'P1_ROUND', 'P1_TRUNC', 'P2', 'P2_TRUNC', 'P1_DEPART', 'P2_DEPART', 'P2_UNIF1_SAT', 'P2_UNIF1_WRAP'};
[~, ix] = ismember(cfg, P.configuration);
Q = P(ix, :);
f = figure('Visible', 'off', 'Position', [100 100 1000 450]);
subplot(1, 2, 1); bar(Q.SNR_q_dB); grid on;
set(gca, 'XTickLabel', strrep(cfg, '_', '\_'), 'XTickLabelRotation', 45); ylabel('SNR_q (dB)');
title('Bruit de quantification sur y (reference A3\_HIGH\_PRECISION)');
subplot(1, 2, 2); yyaxis left; bar(Q.Ge_dB); ylabel('G_e (dB)');
yyaxis right; plot(1:numel(cfg), Q.N_overflow, 'o-', 'LineWidth', 1.5); ylabel('N_{overflow}');
set(gca, 'XTick', 1:numel(cfg), 'XTickLabel', strrep(cfg, '_', '\_'), 'XTickLabelRotation', 45); grid on;
title('Convergence et debordements');
sauver(f, 'chapitre11_precision'); close(f);

s = {'P0', 'P1_ROUND', 'P1_TRUNC', 'P2'};
[~, ix] = ismember(s, P.configuration);
Q = P(ix, :);
f = figure('Visible', 'off', 'Position', [100 100 1000 420]);
subplot(1, 2, 1); bar([Q.lut Q.ff]); grid on; legend('LUT', 'FF');
set(gca, 'XTickLabel', strrep(s, '_', '\_')); title('Ressources de A3 selon la precision (DSP = 10 partout)');
subplot(1, 2, 2); bar(Q.fmax_mhz); grid on; ylabel('F_{max} (MHz)');
set(gca, 'XTickLabel', strrep(s, '_', '\_')); title('F_{max} = 1 / (10 ns - WNS)');
sauver(f, 'chapitre11_synthese'); close(f);

%% comparaison entre flots
X = readtable(fullfile(dcsv, 'cross_flow_comparison.csv'), 'TextType', 'char');
k = ~strcmp(X.original_or_reproduced, 'original');
X = X(k, :);
f = figure('Visible', 'off', 'Position', [100 100 1000 420]);
subplot(1, 2, 1); bar(X.fmax_mhz); grid on; ylabel('F_{max} (MHz)');
set(gca, 'XTickLabel', strrep(X.implementation_id, '_', '\_'), 'XTickLabelRotation', 30);
title('Frequence maximale (meme cible, meme contrainte)');
subplot(1, 2, 2); bar(X.throughput_msamples_per_s); grid on; ylabel('debit (Mech/s)');
set(gca, 'XTickLabel', strrep(X.implementation_id, '_', '\_'), 'XTickLabelRotation', 30);
title('Debit = F_{max} x echantillons par cycle');
sauver(f, 'cross_flow_debit'); close(f);
disp('figures ecrites');

%% A3 : ecart direct avec A2 apres alignement (L = 1)
S = readtable(fullfile(dcsv, 'A3_RLA_Retimed_signals.csv'));
W = readtable(fullfile(dcsv, 'A3_RLA_Retimed_weights.csv'));
dw = zeros(height(W), 1);
for k = 0:4, dw = max(dw, abs(W.(sprintf('w%d_a2', k)) - W.(sprintf('w%d_mc', k)))); end
f = figure('Visible', 'off', 'Position', [100 100 900 420]);
plot(S.n, S.abs_diff_y_a2_a3, 'b', S.n, S.abs_diff_e_a2_a3, 'r--', W.n, dw, 'k:', 'LineWidth', 1.2); grid on;
ylim([-1e-4 1e-3]); xlabel('n'); ylabel('ecart absolu');
legend('|y_{A2}(n) - y_{A3}(n+1)|', '|e_{A2}(n) - e_{A3}(n+1)|', 'max_k |w_{k,A2} - w_{k,A3}|');
title(sprintf('Equivalence A2 - A3 apres alignement : ecart max y = %g, e = %g, w = %g', ...
    max(S.abs_diff_y_a2_a3), max(S.abs_diff_e_a2_a3), max(dw)));
sauver(f, 'A3_ecart_A2'); close(f);
disp('figure ecart A2-A3 ecrite');
