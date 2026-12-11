%% Generation du jeu de donnees commun (Ns = 2000)
% Base : script FIR_LMS_EQ_2.m des Labs A (egaliseur de canal).
%   d(n) : symboles binaires +-0.5
%   x(n) : sortie du canal h + bruit blanc gaussien (SNR = 10 dB)
% Seule difference avec le script du lab : le bruit est mis a l'echelle
% pour donner vraiment 10 dB de SNR (le lab utilisait 10^(-SNR), soit un
% bruit de l'ordre de 1e-10, invisible apres quantification).

racine = fileparts(fileparts(fileparts(mfilename('fullpath'))));

rng(1064, 'twister');
Ns  = 2000;
h   = [0.5976; 0.02873; -0.1360; 0.02210; 0.00964];
SNR = 10;   % dB

d_reel = 0.5*sign(2*randn(Ns,1) + 1);
bruit  = randn(Ns,1);
y_can  = filter(h, 1, d_reel);
sigma  = sqrt(var(y_can) / 10^(SNR/10));
x_reel = y_can + sigma*bruit;

% Quantification Fix16,14 (signe, arrondi, saturation) comme au Gateway In
W = 16; F = 14;
q = @(v) min(max(round(v*2^F)/2^F, -2^(W-F-1)), 2^(W-F-1) - 2^-F);
x = q(x_reel);
d = q(d_reel);

fprintf('max|x| = %.4f, max|d| = %.4f, SNR mesure = %.2f dB\n', ...
        max(abs(x)), max(abs(d)), 10*log10(var(y_can)/var(sigma*bruit)));

save(fullfile(racine, 'data', 'inputs', 'dataset.mat'), 'x', 'd', 'h', 'Ns', 'SNR', 'W', 'F');
n = (1:Ns)';
writetable(table(n, x, d), fullfile(racine, 'data', 'inputs', 'dataset.csv'));
