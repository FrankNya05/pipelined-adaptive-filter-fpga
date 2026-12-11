%% A0 - FIR 5 coefficients fixes : reference MATLAB
% y(n) = sum_k w_k x(n-k), avec x(n) = 0 pour n < 0.
% Les coefficients sont ceux du canal h du jeu de donnees, quantifies en Fix16,14.

racine = fileparts(fileparts(fileparts(mfilename('fullpath'))));
load(fullfile(racine, 'data', 'inputs', 'dataset.mat'), 'x', 'h', 'Ns', 'W', 'F');

q = @(v) min(max(round(v*2^F)/2^F, -2^(W-F-1)), 2^(W-F-1) - 2^-F);
w = q(h);                 % coefficients fixes

N = numel(w);
y = zeros(Ns,1);
xv = zeros(N,1);          % [x(n) ... x(n-4)]
for n = 1:Ns
    xv = [x(n); xv(1:end-1)];
    y(n) = w.' * xv;
end

save(fullfile(racine, 'data', 'ref', 'A0_ref.mat'), 'y', 'w');
fprintf('A0 : max|y| = %.4f\n', max(abs(y)));
