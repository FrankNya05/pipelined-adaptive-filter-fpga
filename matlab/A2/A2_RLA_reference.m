%% A2 - FIR-LMS relaxed look-ahead : reference MATLAB
% e(n) = d(n) - w(n-D2)' x(n)
% w(n) = w(n-D2) + mu * sum_{i=0}^{LA-1} e(n-D1-i) x(n-D1-i)
% D1 = 5, D2 = 3, LA = 3, mu = 0.25 (cours 8, diapos 48 a 51).
% Tous les etats retardes (w, e, x) sont nuls avant n = 1.

racine = fileparts(fileparts(fileparts(mfilename('fullpath'))));
load(fullfile(racine, 'data', 'inputs', 'dataset.mat'), 'x', 'd', 'Ns');

N  = 5;
mu = 0.25;
D1 = 5;
D2 = 3;
LA = 3;

% vecteurs d'entree X(n,:) = [x(n) ... x(n-4)], x(n) = 0 pour n < 1
X = zeros(Ns, N);
for k = 0:N-1
    X(k+1:end, k+1) = x(1:end-k);
end

W = zeros(Ns, N);         % w(n) apres la mise a jour de l'echantillon n
y = zeros(Ns, 1);
e = zeros(Ns, 1);

for n = 1:Ns
    if n - D2 >= 1
        w_old = W(n-D2, :).';
    else
        w_old = zeros(N, 1);
    end
    y(n) = w_old.' * X(n, :).';
    e(n) = d(n) - y(n);

    grad = zeros(N, 1);
    for i = 0:LA-1
        m = n - D1 - i;
        if m >= 1
            grad = grad + e(m) * X(m, :).';
        end
    end
    W(n, :) = (w_old + mu*grad).';
end

mse_start = mean(e(1:200).^2);
mse_ss    = mean(e(1801:2000).^2);
Ge = 10*log10(mse_start/mse_ss);
save(fullfile(racine, 'data', 'ref', 'A2_ref.mat'), 'y', 'e', 'W', 'mu', 'D1', 'D2', 'LA');
fprintf('A2 : MSE_start = %.4g, MSE_ss = %.4g, Ge = %.2f dB\n', mse_start, mse_ss, Ge);
fprintf('poids finaux : %s\n', mat2str(W(end,:), 5));
