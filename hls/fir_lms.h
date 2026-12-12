#ifndef FIR_LMS_H_
#define FIR_LMS_H_

// Reprise du code du labo A3 (LMS.h) avec les formats du projet (config P0)
#include <ap_fixed.h>

#define N 5

// x, d, y, e : Fix16,14 ; mu*e : Fix16,15 ; w : Fix16,13
// arrondi au plus proche (egalite vers +/- inf) et saturation, comme les Convert de Model Composer
typedef ap_fixed<16, 2, AP_RND_INF, AP_SAT> in_t;
typedef ap_fixed<16, 2, AP_RND_INF, AP_SAT> out_t;
typedef ap_fixed<16, 1, AP_RND_INF, AP_SAT> mue_t;
typedef ap_fixed<16, 3, AP_RND_INF, AP_SAT> coef_t;
// somme du FIR en pleine precision avant la conversion de y
typedef ap_fixed<36, 8> acc_t;

void fir(out_t *y, coef_t c[N], in_t *x, in_t input[N]);
void LMS(out_t y, in_t ref, in_t mhu, in_t shift_reg[N], coef_t updated_c[N]);
void fir_LMS(in_t *x, out_t *y, in_t mhu, in_t ref, int nbTrain);

#endif
