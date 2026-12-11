%% Calcul des metriques de validation et de convergence a partir des CSV
% Pour chaque architecture : Emax, MAE et MSE sur y ; Emax et MSE sur e ;
% ecart max par coefficient ; MSE_start (1-200), MSE_ss (1801-2000), Ge.
% Pour A3 : ecarts directs A2-A3 apres alignement.
% Resultat : data/csv/validation_metrics.csv

racine = fileparts(fileparts(fileparts(mfilename('fullpath'))));
dcsv = fullfile(racine, 'data', 'csv');
archis = {'A0', 'A0_FIR'; 'A1', 'A1_LMS'; 'A2', 'A2_RLA_D1_5_D2_3'; 'A3', 'A3_RLA_Retimed'};
res = table();

for a = 1:size(archis, 1)
    f = fullfile(dcsv, [archis{a,2} '_signals.csv']);
    if ~exist(f, 'file'), continue; end
    S = readtable(f);
    ok = ~isnan(S.y_mc);
    dy = S.y_matlab(ok) - S.y_mc(ok);
    l = table();
    l.architecture = archis(a,1);
    l.n_compares = sum(ok);
    l.Emax_y = max(abs(dy));
    l.MAE_y = mean(abs(dy));
    l.MSE_y = mean(dy.^2);
    if ismember('e_mc', S.Properties.VariableNames)
        de = S.e_matlab(ok) - S.e_mc(ok);
        l.Emax_e = max(abs(de));
        l.MSE_e = mean(de.^2);
        P = readtable(fullfile(dcsv, [archis{a,2} '_weights.csv']));
        Ewk = zeros(1, 5);
        for k = 0:4
            Ewk(k+1) = max(abs(P.(sprintf('w%d_matlab', k)) - P.(sprintf('w%d_mc', k))), [], 'omitnan');
        end
        l.Ew0_max = Ewk(1); l.Ew1_max = Ewk(2); l.Ew2_max = Ewk(3); l.Ew3_max = Ewk(4); l.Ew4_max = Ewk(5);
        l.Ew_max = max(Ewk);
        l.MSE_start_matlab = mean(S.e_matlab(1:200).^2);
        l.MSE_ss_matlab = mean(S.e_matlab(1801:2000).^2);
        l.Ge_matlab_dB = 10*log10(l.MSE_start_matlab / l.MSE_ss_matlab);
        l.MSE_start_mc = mean(S.e_mc(1:200).^2, 'omitnan');
        l.MSE_ss_mc = mean(S.e_mc(1801:2000).^2, 'omitnan');
        l.Ge_mc_dB = 10*log10(l.MSE_start_mc / l.MSE_ss_mc);
    else
        % A0 n'a ni erreur LMS ni poids adaptatifs
        for c = {'Emax_e', 'MSE_e', 'Ew0_max', 'Ew1_max', 'Ew2_max', 'Ew3_max', 'Ew4_max', 'Ew_max', ...
                 'MSE_start_matlab', 'MSE_ss_matlab', 'Ge_matlab_dB', 'MSE_start_mc', 'MSE_ss_mc', 'Ge_mc_dB'}
            l.(c{1}) = NaN;
        end
    end
    % equivalence directe A2-A3 (A3 seulement)
    l.Emax_y_a2_a3 = NaN; l.MSE_y_a2_a3 = NaN; l.Emax_w_a2_a3 = NaN;
    if ismember('y_a2', S.Properties.VariableNames)
        ok2 = ok & ~isnan(S.y_a2);
        l.Emax_y_a2_a3 = max(abs(S.y_a2(ok2) - S.y_mc(ok2)));
        l.MSE_y_a2_a3 = mean((S.y_a2(ok2) - S.y_mc(ok2)).^2);
        P = readtable(fullfile(dcsv, [archis{a,2} '_weights.csv']));
        ew = 0;
        for k = 0:4
            ew = max(ew, max(abs(P.(sprintf('w%d_a2', k)) - P.(sprintf('w%d_mc', k))), [], 'omitnan'));
        end
        l.Emax_w_a2_a3 = ew;
    end
    res = [res; l]; %#ok<AGROW>
end

writetable(res, fullfile(dcsv, 'validation_metrics.csv'));
disp(res);
