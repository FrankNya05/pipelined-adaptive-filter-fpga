%% Export des CSV de validation (MATLAB vs Model Composer)
% Lit data/ref/*_ref.mat (references MATLAB) et data/mc/*_mc.mat (sorties
% des simulations Model Composer), mesure la latence L de chaque modele et
% ecrit les CSV de data/csv apres alignement.

racine = fileparts(fileparts(fileparts(mfilename('fullpath'))));
dref = fullfile(racine, 'data', 'ref');
dmc  = fullfile(racine, 'data', 'mc');
dcsv = fullfile(racine, 'data', 'csv');
load(fullfile(racine, 'data', 'inputs', 'dataset.mat'), 'x', 'd', 'Ns');
n = (1:Ns)';

%% A0
if exist(fullfile(dmc, 'A0_mc.mat'), 'file')
    r = load(fullfile(dref, 'A0_ref.mat'));
    s = load(fullfile(dmc, 'A0_mc.mat'));
    L = trouver_latence(r.y, s.y_mc(:));
    y_mc = decaler(s.y_mc(:), L, Ns);
    T = table(n, x, r.y, y_mc, abs(r.y - y_mc), ...
        'VariableNames', {'n', 'x', 'y_matlab', 'y_mc', 'abs_err_y'});
    writetable(T, fullfile(dcsv, 'A0_FIR_signals.csv'));
    k = (0:4)';
    writetable(table(k, r.w, 'VariableNames', {'k', 'w_k'}), fullfile(dcsv, 'A0_FIR_coefficients.csv'));
    fprintf('A0 : latence L = %d cycles\n', L);
end

%% A1
if exist(fullfile(dmc, 'A1_mc.mat'), 'file')
    r = load(fullfile(dref, 'A1_ref.mat'));
    s = load(fullfile(dmc, 'A1_mc.mat'));
    L = trouver_latence(r.y, s.y_mc(:));
    ecrire_adaptatif('A1_LMS', r, s, L, x, d, Ns, dcsv);
    fprintf('A1 : latence L = %d cycles\n', L);
end

%% A2
if exist(fullfile(dmc, 'A2_mc.mat'), 'file')
    r = load(fullfile(dref, 'A2_ref.mat'));
    s = load(fullfile(dmc, 'A2_mc.mat'));
    L = trouver_latence(r.y, s.y_mc(:));
    ecrire_adaptatif('A2_RLA_D1_5_D2_3', r, s, L, x, d, Ns, dcsv);
    fprintf('A2 : latence L = %d cycles\n', L);
end

%% A3 : reference = A2 MATLAB, comparaison directe avec A2 Model Composer
if exist(fullfile(dmc, 'A3_mc.mat'), 'file')
    r  = load(fullfile(dref, 'A2_ref.mat'));
    s2 = load(fullfile(dmc, 'A2_mc.mat'));
    s3 = load(fullfile(dmc, 'A3_mc.mat'));
    Ly = trouver_latence(r.y, s3.y_mc(:));          % latence des sorties y et e
    Lw = trouver_latence(r.W(:,1), s3.W_mc(:,1));   % latence des poids
    y3 = decaler(s3.y_mc(:), Ly, Ns);  e3 = decaler(s3.e_mc(:), Ly, Ns);
    y2 = decaler(s2.y_mc(:), 0, Ns);   e2 = decaler(s2.e_mc(:), 0, Ns);
    T = table(n, x, d, r.y, y2, y3, r.e(:), e2, e3, abs(r.y - y3), abs(r.e(:) - e3), abs(y2 - y3), abs(e2 - e3), ...
        'VariableNames', {'n', 'x', 'd', 'y_matlab', 'y_a2', 'y_mc', 'e_matlab', 'e_a2', 'e_mc', ...
                          'abs_err_y', 'abs_err_e', 'abs_diff_y_a2_a3', 'abs_diff_e_a2_a3'});
    writetable(T, fullfile(dcsv, 'A3_RLA_Retimed_signals.csv'));
    P = table(n);
    for k = 1:5, P.(sprintf('w%d_matlab', k-1)) = r.W(:, k); end
    for k = 1:5, P.(sprintf('w%d_a2', k-1)) = decaler(s2.W_mc(:, k), 0, Ns); end
    for k = 1:5, P.(sprintf('w%d_mc', k-1)) = decaler(s3.W_mc(:, k), Lw, Ns); end
    writetable(P, fullfile(dcsv, 'A3_RLA_Retimed_weights.csv'));
    fprintf('A3 : latence L = %d cycles sur y et e, %d sur les poids\n', Ly, Lw);
end

function ecrire_adaptatif(nom, r, s, L, x, d, Ns, dcsv)
% CSV signaux et poids d'une architecture adaptative
n = (1:Ns)';
y_mc = decaler(s.y_mc(:), L, Ns);
e_mc = decaler(s.e_mc(:), L, Ns);
T = table(n, x, d, r.y, y_mc, r.e(:), e_mc, abs(r.y - y_mc), abs(r.e(:) - e_mc), ...
    'VariableNames', {'n', 'x', 'd', 'y_matlab', 'y_mc', 'e_matlab', 'e_mc', 'abs_err_y', 'abs_err_e'});
writetable(T, fullfile(dcsv, [nom '_signals.csv']));
W = table(n);
for k = 1:5
    W.(sprintf('w%d_matlab', k-1)) = r.W(:, k);
end
for k = 1:5
    W.(sprintf('w%d_mc', k-1)) = decaler(s.W_mc(:, k), L, Ns);
end
writetable(W, fullfile(dcsv, [nom '_weights.csv']));
end

function L = trouver_latence(ref, mc)
% decalage entier (0 a 20) qui minimise l'ecart max entre ref(n) et mc(n+L)
meilleur = inf; L = 0;
for k = 0:20
    m = min(numel(ref), numel(mc) - k);
    ecart = max(abs(ref(1:m) - mc(1+k:m+k)));
    if ecart < meilleur
        meilleur = ecart; L = k;
    end
end
end

function v = decaler(mc, L, Ns)
% retire les L premiers echantillons ; complete par NaN si la simulation est plus courte
v = nan(Ns, 1);
m = min(Ns, numel(mc) - L);
v(1:m) = mc(1+L:m+L);
end
