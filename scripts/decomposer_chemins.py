"""Decoupe le pire chemin de chaque architecture par bloc Model Composer.

Lit les rapports Vivado de synthesis/<arch>/ (pire chemin global et pire chemin
registre -> registre), rattache chaque cellule et chaque net au bloc Simulink
dont il porte le nom, et additionne les delais par bloc.
Sortie : data/csv/critical_path_breakdown.csv
"""
import csv
import os
import re

RACINE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# composants de nom ajoutes par Model Composer / Vivado (pas des blocs du modele)
INTERNE = re.compile(r'^(comp\d|std_|srl_|inp_|op_mem|U0|xst|i_|g[A-Z]|reg_array|partial|fd|latency|mult'
                     r'|.*INST|.*\.|.*\[|.*_n_\d+$|.*_i_\d+$|S$|D$|CO$|O$|I\d$|C$|Q$|CLK$|P$|A$)')

ARCHIS = [('A0', '', 'A0'), ('A1', '', 'A1'), ('A2', 'a2_rla_dut', 'A2'), ('A3', 'a3_rla_dut', 'A3'),
          ('A3_P2', 'a3_rla_dut', os.path.join('chapter11', 'P2'))]


def bloc(ressource, dut):
    if '/' not in ressource:
        return 'port ' + ressource
    c = ressource.split('/')[1:]
    if c and c[0] == dut:
        c = c[1:]
    garde = []
    for x in c:
        if INTERNE.match(x):
            break
        garde.append(x)
    return '/'.join(garde) if garde else '?'


def premier_chemin(fichier, dut):
    texte = open(fichier).read()
    chemin = texte.split('Slack')[1]
    lignes = chemin.split('\n')
    seq = []
    for i, l in enumerate(lignes):
        m = re.match(r'^\s+(\S.*?)\s+(-?\d+\.\d+)\s+(\d+\.\d+)\s+[rf]?\s+(\S+)\s*$', l)
        if m:
            typ, inc, res = m.group(1), float(m.group(2)), m.group(4)
        else:
            m = re.match(r'^\s+(-?\d+\.\d+)\s+(\d+\.\d+)\s+[rf]?\s+(\S+)\s*$', l)
            if not m or i == 0:
                continue
            typ, inc, res = lignes[i - 1].strip(), float(m.group(1)), m.group(3)
        if typ.startswith('(') or 'clock' in typ or 'propagated' in typ:
            continue
        seq.append((bloc(res, dut), typ.split()[0], inc))
    groupes = []
    for b, ty, inc in seq:
        if groupes and groupes[-1][0] == b:
            groupes[-1][1] += inc
            groupes[-1][2].add(ty)
        else:
            groupes.append([b, inc, {ty}])
    return groupes


def operateur(cellules):
    if 'DSP48E1' in cellules:
        return 'multiplication (DSP48E1)'
    if 'FDRE' in cellules or 'SRLC32E' in cellules:
        return 'registre (clk->Q)'
    if 'CARRY4' in cellules:
        return 'addition/conversion (CARRY4)'
    if cellules - {'net'}:
        return 'logique (LUT)'
    return 'routage'


def main():
    sortie = os.path.join(RACINE, 'data', 'csv', 'critical_path_breakdown.csv')
    with open(sortie, 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['architecture', 'path', 'order', 'block', 'subsystem', 'operator', 'cells', 'delay_ns',
                    'cumulative_ns', 'source_report'])
        for nom, dut, dossier in ARCHIS:
            pref = os.path.basename(dossier) if nom != 'A3_P2' else 'P2'
            for chemin, suffixe in [('pire chemin', '_timing_paths.rpt'), ('pire reg->reg', '_chemins_reg_reg.rpt')]:
                rpt = os.path.join('synthesis', dossier, pref + suffixe)
                if not os.path.exists(os.path.join(RACINE, rpt)):
                    continue
                cumul = 0.0
                for k, (b, d, cel) in enumerate(premier_chemin(os.path.join(RACINE, rpt), dut)):
                    cumul += d
                    ss = b.split('/')[0] if '/' in b else '(niveau haut)'
                    w.writerow([nom, chemin, k + 1, b, ss, operateur(cel), ' '.join(sorted(cel - {'net'})),
                                round(d, 3), round(cumul, 3), rpt.replace(os.sep, '/')])
    print('ecrit :', sortie)


if __name__ == '__main__':
    main()
