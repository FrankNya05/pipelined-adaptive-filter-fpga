// Banc d'essai : lit le jeu de donnees du projet (n,x,d), adapte sur les 2000 echantillons
// et ecrit y et e dans un fichier csv pour la comparaison avec MATLAB et Model Composer
#include <cstdio>
#include <cstdlib>
#include "fir_lms.h"

int main(int argc, char **argv)
{
	if (argc < 3) {
		printf("usage : fir_lms_tb dataset.csv sortie.csv\n");
		return 1;
	}
	FILE *fin = fopen(argv[1], "r");
	FILE *fout = fopen(argv[2], "w");
	if (!fin || !fout) {
		printf("fichier introuvable\n");
		return 1;
	}

	char ligne[128];
	fgets(ligne, sizeof(ligne), fin);   // entete
	fprintf(fout, "n,y_hls,e_hls\n");

	const int Ns = 2000;
	in_t mu = 0.25;
	int n;
	double xv, dv;
	int k = 0;
	while (fscanf(fin, "%d,%lf,%lf", &n, &xv, &dv) == 3) {
		in_t x = xv;
		in_t d = dv;
		out_t y;
		fir_LMS(&x, &y, mu, d, Ns);
		out_t e = d - y;
		fprintf(fout, "%d,%.10f,%.10f\n", n, y.to_double(), e.to_double());
		k++;
	}
	fclose(fin);
	fclose(fout);
	printf("%d echantillons traites\n", k);
	return (k == Ns) ? 0 : 1;
}
