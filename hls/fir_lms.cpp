#include "fir_lms.h"

void fir(out_t *y, coef_t c[N], in_t *x, in_t input[N])
{
	static in_t shift_reg[N] = {0};
	acc_t acc;
	int i;

	acc = 0;
	Shift_Accum_Loop: for (i = N - 1; i > 0; i--)
	{
		shift_reg[i] = shift_reg[i - 1];
		input[i] = shift_reg[i];
		acc += shift_reg[i] * c[i];
	}

	shift_reg[0] = *x;
	input[0] = shift_reg[0];
	acc += *x * c[0];

	*y = acc;
}

void LMS(out_t y, in_t ref, in_t mhu, in_t shift_reg[N], coef_t updated_c[N])
{
	out_t e;
	mue_t mue;
	static coef_t c[N] = {0};

	e = ref - y;
	mue = mhu * e;

	LMS_label0: for (int i = 0; i < N; ++i)
	{
		c[i] = c[i] + mue * shift_reg[i];
		updated_c[i] = c[i];
	}
}

void fir_LMS(in_t *x, out_t *y, in_t mhu, in_t ref, int nbTrain)
{
	in_t input[N];
	static coef_t updated_c[N] = {0};
	static int train_count = 0;
	out_t ycpy;

	fir(&ycpy, updated_c, x, input);

	if (train_count < nbTrain)
	{
		LMS(ycpy, ref, mhu, input, updated_c);
		++train_count;
	}

	*y = ycpy;
}
