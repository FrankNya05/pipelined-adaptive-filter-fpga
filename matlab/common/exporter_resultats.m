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
