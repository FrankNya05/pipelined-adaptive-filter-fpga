%% A1 - FIR-LMS conventionnel : reference MATLAB
% y(n) = w(n-1)' x(n),  e(n) = d(n) - y(n),  w(n) = w(n-1) + mu e(n) x(n)
% mu = 0.25, poids initiaux nuls. Calcul en double precision.

racine = fileparts(fileparts(fileparts(mfilename('fullpath'))));
load(fullfile(racine, 'data', 'inputs', 'dataset.mat'), 'x', 'd', 'Ns');

N  = 5;
mu = 0.25;
w  = zeros(N,1);
xv = zeros(N,1);
y  = zeros(Ns,1);
e  = zeros(Ns,1);
W  = zeros(Ns,N);         % poids apres la mise a jour de l'echantillon n

for n = 1:Ns
    xv = [x(n); xv(1:end-1)];
    y(n) = w.' * xv;
    e(n) = d(n) - y(n);
    w = w + mu*e(n)*xv;
    W(n,:) = w.';
end

mse_start = mean(e(1:200).^2);
mse_ss    = mean(e(1801:2000).^2);
Ge = 10*log10(mse_start/mse_ss);
save(fullfile(racine, 'data', 'ref', 'A1_ref.mat'), 'y', 'e', 'W', 'mu');
fprintf('A1 : MSE_start = %.4g, MSE_ss = %.4g, Ge = %.2f dB\n', mse_start, mse_ss, Ge);
fprintf('poids finaux : %s\n', mat2str(w.', 5));
