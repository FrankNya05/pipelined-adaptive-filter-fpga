%% Choix du nombre de termes de gradient LA pour A2 (double precision)
% Meme formulation que A2_RLA_reference.m, avec LA = 1, 2, 3 (D1 = 5, D2 = 3)
% et la configuration D1 = 0, D2 = 1, LA = 1 qui doit redonner A1.
% Resultat : data/csv/A2_choix_LA.csv

racine = fileparts(fileparts(fileparts(mfilename('fullpath'))));
load(fullfile(racine, 'data', 'inputs', 'dataset.mat'), 'x', 'd', 'Ns');
N = 5; mu = 0.25;
X = zeros(Ns, N);
for k = 0:N-1, X(k+1:end, k+1) = x(1:end-k); end

cfg = [0 1 1; 5 3 1; 5 3 2; 5 3 3];    % D1 D2 LA
noms = {'A1 (D1=0, D2=1, LA=1)', 'D1=5, D2=3, LA=1', 'D1=5, D2=3, LA=2', 'D1=5, D2=3, LA=3 (A2)'};
res = table();
for c = 1:size(cfg, 1)
    D1 = cfg(c, 1); D2 = cfg(c, 2); LA = cfg(c, 3);
    W = zeros(Ns, N); e = zeros(Ns, 1);
    for n = 1:Ns
        if n - D2 >= 1, w_old = W(n-D2, :).'; else, w_old = zeros(N, 1); end
        e(n) = d(n) - w_old.' * X(n, :).';
        grad = zeros(N, 1);
        for i = 0:LA-1
            m = n - D1 - i;
            if m >= 1, grad = grad + e(m) * X(m, :).'; end
        end
        W(n, :) = (w_old + mu*grad).';
    end
    l = table();
    l.configuration = noms(c);
    l.D1 = D1; l.D2 = D2; l.LA = LA;
    l.MSE_start = mean(e(1:200).^2);
    l.MSE_ss = mean(e(1801:2000).^2);
    l.Ge_dB = 10*log10(l.MSE_start / l.MSE_ss);
    l.w_final = {mat2str(W(end, :), 4)};
    l.diverge = ~isfinite(l.MSE_ss) || l.MSE_ss > 1;
    res = [res; l]; %#ok<AGROW>
end
writetable(res, fullfile(racine, 'data', 'csv', 'A2_choix_LA.csv'));
disp(res);
