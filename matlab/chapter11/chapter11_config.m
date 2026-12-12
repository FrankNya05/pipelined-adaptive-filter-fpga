function C = chapter11_config(nom, modele)
% Formats numeriques des configurations du chapitre 11 (A3 figee, seule la representation change)
%   C = chapter11_config('P1_ROUND')         -> structure des formats
%   chapter11_config('P1_ROUND', 'A3_xxx')   -> applique aussi les formats au modele charge
%
% Points de quantification de A3 : Gateway In x et d, Convert cy (y), ce (e), cmu (mu*e),
% cw0..cw4 (poids). Produits et sommes restent en pleine precision (croissance naturelle,
% ce qui joue le role de bits de garde dans le FIR et dans la somme des gradients).
% I = bits entiers, signe inclus : Fix(W, W-I), plage [-2^(I-1), 2^(I-1)).

% allocation de depart (D-011) et allocation issue de l'analyse statistique (chapter11_analysis.m)
I_dep = struct('x', 2, 'd', 2, 'y', 2, 'e', 2, 'mue', 1, 'w', [3 3 3 3 3]);
I_ana = struct('x', 1, 'd', 2, 'y', 2, 'e', 1, 'mue', 0, 'w', [2 0 1 0 0]);
I_un1 = struct('x', 1, 'd', 1, 'y', 1, 'e', 1, 'mue', 1, 'w', [1 1 1 1 1]);

switch nom
    case 'P0',            W = 16; I = I_dep; q = 'round'; o = 'sat';
    case 'P0_ANALYSE',    W = 16; I = I_ana; q = 'round'; o = 'sat';
    case 'P1_ROUND',      W = 14; I = I_ana; q = 'round'; o = 'sat';
    case 'P1_TRUNC',      W = 14; I = I_ana; q = 'trunc'; o = 'sat';
    case 'P1_WRAP',       W = 14; I = I_ana; q = 'round'; o = 'wrap';
    case 'P2',            W = 12; I = I_ana; q = 'round'; o = 'sat';
    case 'P2_TRUNC',      W = 12; I = I_ana; q = 'trunc'; o = 'sat';
    case 'P2_WRAP',       W = 12; I = I_ana; q = 'round'; o = 'wrap';
    case 'P1_DEPART',     W = 14; I = I_dep; q = 'round'; o = 'sat';
    case 'P2_DEPART',     W = 12; I = I_dep; q = 'round'; o = 'sat';
    case 'P2_UNIF1_SAT',  W = 12; I = I_un1; q = 'round'; o = 'sat';
    case 'P2_UNIF1_WRAP', W = 12; I = I_un1; q = 'round'; o = 'wrap';
    otherwise, error('configuration inconnue : %s', nom);
end

C.nom = nom; C.W = W; C.quant = q; C.ovf = o;
for s = {'x', 'd', 'y', 'e', 'mue'}
    C.(s{1}) = [W, W - I.(s{1})];
end
C.w = [W * ones(5, 1), W - I.w(:)];

if nargin > 1
    qm = struct('round', 'Round  (unbiased: +/- Inf)', 'trunc', 'Truncate');
    om = struct('sat', 'Saturate', 'wrap', 'Wrap');
    blocs = {'x', C.x; 'd', C.d; 'cy', C.y; 'ce', C.e; 'cmu', C.mue};
    for k = 0:4, blocs(end+1, :) = {sprintf('cw%d', k), C.w(k+1, :)}; end %#ok<AGROW>
    for k = 1:size(blocs, 1)
        b = find_system(modele, 'LookUnderMasks', 'all', 'Name', blocs{k, 1});
        set_param(b{1}, 'n_bits', num2str(blocs{k, 2}(1)), 'bin_pt', num2str(blocs{k, 2}(2)), ...
            'quantization', qm.(q), 'overflow', om.(o));
    end
end
end
