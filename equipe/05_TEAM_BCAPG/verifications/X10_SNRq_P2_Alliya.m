% X4 - Verification croisee (Alliya) : SNR_q de P2 (C1)
% A3_HIGH_PRECISION.mat et P2_mc.mat ne sont pas dans le depot : recalcul
% INDEPENDANT par un modele au bit pres, ecrit a partir des formats P2 publies
% (data/csv/chapter11_signal_formats.csv) :
%   x Fix12,11 ; d, y, w0 Fix12,10 ; e, w2 Fix12,11 ; mu*e, w1, w3, w4 Fix12,12
%   arrondi au plus proche (loin de zero) + saturation ; produits et sommes
%   en pleine precision. RLA : D1 = 5, D2 = 3, LA = 3, mu = 0,25.
% Entrees x, d : data/csv/A1_LMS_signals.csv (jeu d'equipe D-003).
% Controle : la sortie haute precision doit egaler y_matlab de A2.
% Usage : placer ce script a la racine du depot, puis lancer X4_SNRq_P2
clear; clc;
A = csvread(fullfile('data','csv','A1_LMS_signals.csv'), 1, 0);
x = A(:,2); d = A(:,3);
HP = struct('x',[],'d',[],'y',[],'e',[],'mue',[], ...
            'w',{{[],[],[],[],[]}});
P2 = struct('x',[12 11],'d',[12 10],'y',[12 10],'e',[12 11],'mue',[12 12], ...
            'w',{{[12 10],[12 12],[12 11],[12 12],[12 12]}});
yHP = rla(x, d, HP);
yP2 = rla(x, d, P2);
R = csvread(fullfile('data','csv','A2_RLA_D1_5_D2_3_signals.csv'), 1, 0);
fprintf('Controle HP vs y_matlab(A2) : ecart max = %.2e\n', max(abs(yHP - R(:,4))));
SNRq = 10*log10(sum(yHP.^2) / sum((yHP - yP2).^2));
fprintf('SNR_q(P2) = %.2f dB   MSE_y = %.3e\n', SNRq, mean((yHP - yP2).^2));

function v = q(v, f)
% quantification Fix W,F : arrondi loin de zero + saturation ([] = pas de quantification)
if isempty(f), return; end
W = f(1); F = f(2);
k = round(v * 2^F);
k = min(max(k, -2^(W-1)), 2^(W-1) - 1);
v = k / 2^F;
end

function y = rla(x, d, fm)
D1 = 5; D2 = 3; LA = 3; mu = 0.25; off = 20; N = numel(x);
X = zeros(N+off,1); E = zeros(N+off,1); MU = zeros(N+off,1);
Wt = zeros(5, N+off); y = zeros(N,1);
for n = 1:N
    m = n + off;
    X(m) = q(x(n), fm.x);
    dn = q(d(n), fm.d);
    y(n) = q(Wt(:, m-D2).' * X(m - (0:4)), fm.y);
    E(m) = q(dn - y(n), fm.e);
    MU(m) = q(mu * E(m-D1), fm.mue);
    for k = 0:4
        g = 0;
        for i = 0:LA-1
            g = g + MU(m-i) * X(m-i-D1-k);
        end
        Wt(k+1, m) = q(Wt(k+1, m-D2) + g, fm.w{k+1});
    end
end
end
