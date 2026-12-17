% X1 - Verification croisee (Alliya) : equivalence A2-A3 de C1
% Lit data/csv/A3_RLA_Retimed_signals.csv et A3_RLA_Retimed_weights.csv
% du depot pipelined-adaptive-filter-fpga (commit 7d6f8e6, 2026-12-12).
% Usage : placer ce script a la racine du depot, puis lancer X1_equivalence_A2_A3
clear; clc;
S = csvread(fullfile('data','csv','A3_RLA_Retimed_signals.csv'), 1, 0);
W = csvread(fullfile('data','csv','A3_RLA_Retimed_weights.csv'), 1, 0);
% colonnes signals : n,x,d,y_matlab,y_a2,y_mc,e_matlab,e_a2,e_mc,...
% colonnes weights : n,w0..w4_matlab,w0..w4_a2,w0..w4_mc
dy = S(:,5) - S(:,6);
de = S(:,8) - S(:,9);
dw = W(:,7:11) - W(:,12:16);
fprintf('N = %d echantillons\n', size(S,1));
fprintf('MSE_y,A2-A3   = %.3e\n', mean(dy.^2));
fprintf('E_max,y,A2-A3 = %.3e\n', max(abs(dy)));
fprintf('E_max,e,A2-A3 = %.3e\n', max(abs(de)));
fprintf('E_max,w,A2-A3 = %.3e\n', max(abs(dw(:))));
