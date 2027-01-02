/*

   CCCCC   IIIIIII  PPPPPP   TTTTTTT  RRRRRR   AAAAAA  KK   KK
  CC   CC     I      P   PP  T  T  T   R   RR  A    A   K  K
  C     C     I      P   PP     T      R   RR       A   KKK
  C           I      PPPPP      T      RRRRR   AAAAAA   K  K
  CC   CC     I      P          T      R  R    A   AA   K   K
   CCCCC   IIIIIII   P          T      R   RR  AAAAAAA  K    K

ni'o la .varik. cu morji le du'u vo'a benji fi le co'e ja pendo be vo'a fa lo notci pe zoi zoi.

	ni'o la .varik. cu tolsti lo pu'u vo'a ciksi lo me'oi .tracker. proga fo la'oi .RP2350.
	.i la .varik. cu co'e ja narka'e zo'e je tu'a lo zgike je cu co'e ja se cnino tu'a la'oi .RP2350.
	.i ku'i la .varik. cu co'e ja cinmo lo ka la'oi .RP2350. cusku pe'a lo se du'u ri djica pe'a tu'a lo me'oi .tracker. proga kei ce'u
	.i la .varik. na krici lo du'u lo skami cu prenu ja cu se xadni lo prenu  .i ku'i la .varik. cu jinvi le du'u lo skami cu mapti lo su'o co'e je cu tolmapti lo su'o co'e

	VARIK begins the process of explaining (for the RP2350) a music tracker program.
	VARIK is stupid with music and whatnot.  Additionally, the RP2350 is new/whatever for VARIK.
	But VARIK feels/whatever that the RP2350 "states" (to VARIK) that the RP2350 "desires" a music tracker program.
	VARIK does not believe that computers are prenu or are bodies of prenu.  But VARIK opines that computers are appropriate for some things and are ill-suited for some things.

.zoi.  .i la .varik. na birti lo du'u le notci cu jai filri'a lo nu jimpe ji kau lo nu jinvi lo du'u vo'a jai fenki  .i ku'i la .varik. na birti le du'u ri na fenki

.i la .varik. cu jinvi le du'u vo'a pilno lo mu'oi glibau. Raspberry Pi Pico 2 W .glibau.

.i la .varik. cu kucli lo du'u ma kau mapti la'oi .RP2350. jenai zo'e

.i la .varik. cu kirsku la'o zoi. LINUS AKESSON .zoi. le ka ce'u jai filri'a lo nu vo'a morji ja facki le du'u vo'a ka'e co'e ja jikca lo skami
*/

#include "shortcut.S"
#include "instr.S"

#define	BFEXTR(rd,rs,b,s)\
	slli	rd,	rs,	32 - (b + s);\
	srli	rd,	rd,	32 - s
#define	BITMASKL_I(x)	(1 << x) - 1

#define	REG_ALIAS_XOR_BITS	0x1000
#define	REG_ALIAS_SET_BITS	0x2000
#define	REG_ALIAS_CLR_BITS	0x3000

#define	FAMVLA	0xFFFFFFFF	// .i .indika lo du'u fanmo lo me'oi .pattern.  .i la .varik. cu jinvi le du'u mapti fa lo nu la'oi .FAMVLA. lamji je se se lidne lo pa moi be lo'i jai .indika pe lo me'oi .pattern.

.data
/* | TODO: .i xu frili cumki fa lo nu vimcu pe'a */
patton:	.word	1,	2,	3,	4, \
		5,	6,	7,	8, \
		FAMVLA

/* | .i sa'u liste lo'i judri be lo me'oi .sample.
 * .i sa'u nai ru'e ga naja mapti gi ro da poi ke'a kacna'u je cu dubjavme'a lo ni barda zo'u
 * su'o de zo'u du...
   * fa ga ce'o...
     * lo meirmoi be da bei la'oi .sanceListe. be'o gi
     * lo meirmoi be lo sumji be li pa bei da be'o be'o bei la'oi .sanceListe.
   * fe lo judri be de be'o ce'o lo ni de barda
*/
sanceListe: .word	0,	0,	0,	0

cur: .word	-1, \
	/* ^ .i temci namcu */ \
	0, \
	/* ^ .i .indika lo du'u ma kau me'oi .XOSC. snidu pe'a lo pu'u denpa fo tu'a la'o zoi. main_lupe .zoi. */ \
	0,	0,	0,	0, \
	/* ^ .i .indika tu'a lo du'u ma kau snidu pe'a lo pu'u denpa */ \
	0,	0,	0,	0, /* ZT1 */ \
	0,	0,	0,	0, /* ZT2 */ \
	0,	0,	0,	0, /* ZT3 */ \
	0,	0,	0,	0, /* ZT4 */ \
	/* ^ .i le vo co'e cu jai .indika tu'a lo zgitci */ \
	0,	0,	0,	0, /* PTSZ */ \
	/* ^ .i .indika lo du'u zvati pe'a ma kau poi ke'a pagbu lo me'oi .pattern. */ \
	0,	0,	0,	0, /* PTJD */ \
	/* ^ .i .indika lo du'u ma kau judri lo me'oi .pattern. */ \
	0,	0,	0,	0, /* SIDX */ \
	/* ^ .i co'e ja me'oi .sample. se zvati */ \
	0,	0,	0,	0,	/* POCKET SAND */ \
	/* \
	 * ^ .i me'oi .SHA256. ke cunso pe'a \
	 * .i pilno la'oi .SHA256. jenai la'oi .TRNG. ki'u zo'e joi le su'u jinvi le du'u la'oi .SHA256. zmadu fi le ka ce'u jai zilsutra \
	 * .i la .varik. na jinvi le du'u sarcu fa lo nu zmadu fi le ka ce'u cunso pe'a \
	 * \
	 */ \
	0,	/* SHA_EN */ \
	/* ^ .i xu djica tu'a lo me'oi .SHA256. co'e */ \
	0,	0,	0,	0,	/* SIVNI */ \
	/* ^ .i zgitci pe'a sivni datni */ \
	/* ^ .i la .varik. cu zu'edji tu'a lo nu tarmi be lo me zo sivni datni cu jai steci lo porsi klesi */ \
	0,	0,	0,	0	/* ZGITCI TEMCI */

// | ni'o ma nilzilcmi lo'i ro co'e ja zgitci pe la'oi .CIPTRAK.
#define	ZGITCI_NILZILCMI	4
// | ni'o se baitni lo me'oi .word.  .i jinvi le du'u filri'a lo nu ciksi fo lo jai frili
#define	WSIZE	4
// | ni'o se baitni lo me'oi .halfword.  .i jinvi le du'u filri'a lo nu ciksi fo lo jai frili
#define	HSIZE	2
// | ni'o ni me'oi .word. barda fa lo datni pe lo zgitci ge'u poi ke'a jai .indika zo'e je lo du'u co'e ja ctaipe ma kau
#define	ZGITCI_DATNI_SIZE_W	4
// ^ .i xu lo me'oi .undef. co'e cu mapti

#define	CUR_TEMCI_OFFSET	WSIZE * 0

#define	CUR_XOSC_SNIDU_OFFSET	WSIZE + CUR_TEMCI_OFFSET

#define	CUR_DENPA_INST_OFFSET	WSIZE + CUR_XOSC_SNIDU_OFFSET
#define	CUR_DENPA_INST(x)	CUR_DENPA_INST_OFFSET + (WSIZE * x)

#define	CUR_ZGITCI0_OFFSET	CUR_DENPA_INST(ZGITCI_NILZILCMI)
#define	CUR_ZGITCI0(x)		CUR_ZGITCI0_OFFSET + (ZGITCI_DATNI_SIZE_W * WSIZE * x)

#define	CUR_PATN_SEZVATI_OFFSET	CUR_ZGITCI0(ZGITCI_NILZILCMI)
#define	CUR_PATN_SEZVATI(x)	CUR_PATN_SEZVATI_OFFSET + (WSIZE * x)

#define	CUR_PATN_JUDRI_OFFSET	CUR_PATN_SEZVATI(ZGITCI_NILZILCMI)
#define	CUR_PATN_JUDRI(x)	CUR_PATN_JUDRI_OFFSET + (WSIZE * x)

#define	CUR_ZGITCI_SAMP_IDX_OFFSET	CUR_PATN_JUDRI(ZGITCI_NILZILCMI)
#define	CUR_ZGITCI_SAMP_IDX(x)	CUR_ZGITCI_SAMP_IDX_OFFSET + (WSIZE * x)

#define	CUR_SHA_OFFSET	CUR_ZGITCI_SAMP_IDX(ZGITCI_NILZILCMI)
#define	CUR_SHA_SIZE_W	4

#define	CUR_SHA_EN_OFFSET	CUR_SHA_OFFSET + (WSIZE * CUR_SHA_SIZE_W)
#define	CUR_SHA_EN	CUR_SHA_EN_OFFSET

#define	CUR_ZGITCI_SIVNI_OFFSET	WSIZE + CUR_SHA_EN_OFFSET
#define	CUR_ZGITCI_SIVNI(x)	CUR_ZGITCI_SIVNI_OFFSET + (WSIZE * x)

#define	CUR_INCRI_IDX_OFFSET	CUR_ZGITCI_SIVNI(ZGITCI_NILZILCMI)
#define	CUR_INCRI_IDX(x)	CUR_INCRI_IDX_OFFSET + (WSIZE * x)

.text

.global main

main:
.option norvc
	j	main_init
.option rvc

	.word 0xFFFFDED3
	.word 0x11010142
	.word 0x000001FF
	.word 0x00000000
	.word 0xAB123579

main_init:
	// ni'o la .varik. na te cadga fa lo nu me'oi .unroll. lo tolsti co'e
	// .i la .varik. cu jinvi le du'u na sarcu lo nu sutra kei fo zo'e joi le du'u na rapli pe'a noi vo'a jinvi ke'a
main_init_oe:
	// .i curmi tu'a lo dikca
	// .i la .varik. cu morji jinvi le du'u mapti lo vo me'oi .PWM. minji  .i la .varik. cu kanpe lo nu lo dubjavme'a be li ci cu traji le ka zukte tu'a lo me'oi .PWM. minji je ke meirmoi be ce'u
	#define	PWMPIN(x)	(1 << (x * 2))
	li	t0,	SIO_BASE
	li	t1,	PWMPIN(0) | PWMPIN(1) | PWMPIN(2) | PWMPIN(3)
	sw	t1,	GPIO_OE_SET_OFFSET(t0)
	#undef	PWMPIN

	/* DROP t[01] */

main_init_xosc:
	#define	xosc_t0	t0	// .i pilno la'oi .t2. ki'u tu'a la'oi .resets_t0.
	li	xosc_t0,	XOSC_BASE
	// .i zu'edji lo ka ce'u pilno la'oi .XOSC. lo temci co'e
	li	t1,	(XOSC_CTRL_ENABLE_BITS << XOSC_CTRL_ENABLE_BIT)
	sw	t1,	XOSC_CTRL_OFFSET(xosc_t0)

	/* DROP t1 */

	#define	resetsClr_t2	t2

.cipra_lupe:
	#define	xosc_status_t1	t1
	lw	xosc_status_t1,	XOSC_STATUS_OFFSET(xosc_t0)
	li	resetsClr_t2,	RESETS_BASE + RESETS_RESET_OFFSET + REG_ALIAS_CLR_BITS	// ObBNIcCd.  lw opt; main_init_periph
	bexti	t1,	xosc_status_t1,	XOSC_STATUS_ENABLED_BIT
	beqz	t1,	.cipra_lupe

	#undef	xosc_status_t1
	#undef	xosc_t0

	/* DROP t[12] */

main_init_periph:
	/* ni'o jitfa fa le du'u sarcu fa lo nu pilno
	 * .i ku'i la .varik. cu jinvi le du'u lo nu me'oi .reset. va'o lo nu djuno lo du'u pilno
	 * cu zmadu fi le ka ce'u jai zilmasno */

	#define	resetBits_t1	t1
	// li	resetsClr_t2,	RESETS_BASE + RESETS_RESET_OFFSET + REG_ALIAS_CLR_BITS	// mv ObBNIcCd
	li	resetBits_t1,	(1 << RESETS_SHA256_BIT) | (1 << RESETS_DMA_BIT) | (1 << RESETS_PWM_BIT) | (1 << RESETS_PADS_BANK0_BIT) | (1 << RESETS_IO_BANK0_BIT)
	sw	resetBits_t1,	RESETS_RESET_OFFSET(resetsClr_t2)
	#undef	resetsClr_t2

	/* DROP t0 */

	/* TODO: .i xu sarcu fa lo nu denpa  .i jinvi le du'u barda fa lo pu'u skicu fi le me'oi .PWM. minji */
	#define	resets_t0	t0
	li      resets_t0,	RESETS_BASE
main_init_periph_denpa:
	lw	t2,	RESETS_RESET_DONE_OFFSET(resets_t0)
	and	t2,	t2,	resetBits_t1
	bne	t2,	resetBits_t1,	main_init_periph_denpa
	#undef	resets_t0
	#undef	resetBits_t1

	/* DROP t[0-2] */

main_init_gpio:
	#define	gpio_max_t2	t2
	#define	gpio_cfg_t1	t1
	#define	gpio_cur_j_t0	t0
	#define	PADSIZE	(PADS_BANK0_GPIOx_OFFSET(1) - PADS_BANK0_GPIOx_OFFSET(0))
	#define	PAD_NILZILCMI	32
	li	gpio_cfg_t1,	1 << PADS_BANK0_ISO_BIT
	li	gpio_cur_j_t0,	(PADS_BANK0_BASE + PADS_BANK0_GPIOx_OFFSET(0) + REG_ALIAS_CLR_BITS)
	addi	gpio_max_t2,	gpio_cur_j_t0,	PADSIZE * (PAD_NILZILCMI - 1)
.lupe:
	sw	gpio_cfg_t1,	0(gpio_cur_j_t0)
	addi	gpio_cur_j_t0,	gpio_cur_j_t0,	PADSIZE
	blt	gpio_cur_j_t0,	gpio_max_t2,	.lupe
	#undef	PAD_NILZILCMI
	#undef	PADDIFF
	#undef	gpio_max_t2
	#undef	gpio_cfg_t1
	#undef	gpio_cur_j_t0

	/* DROP t[0-2] */

main_init_pwm_en:
	// | ni'o xu dukse
	// .i kanpe tu'a lo me'oi .PWM. minji  .i ku'i na jinvi le du'u ba'e sarcu fa lo nu pilno ro lo vo me'oi .PWM. co'e
	#define	PWM_NILZILCMI	4
	li	t0,	PWM_BASE
	li	t1,	BITMASKL_I(PWM_NILZILCMI)
	sw	t1,	PWM_EN_OFFSET(t0)
	#undef	PWM_NILZILCMI

	/* DROP [as][0-7] t[0-6] */

main_lupe_pre:
	/*
	 * ni'o la .varik. cu kajde fi zo'e joi le su'u vo'a jinvi le du'u so'i da poi ke'a porsi zo'u la'oi .s0. jai sarcu tu'a da
	 * .i la .varik. cu jinvi le du'u mapti fa lo nu na'e ke temci cmalu bixygau pe'a la'oi .s0. va'o lo nu na birti
	 */
	#define	vrc_s0	s0
	la	vrc_s0,	cur
main_lupe:
main_lupe_xosc_counter:
	lhu	t1,	CUR_XOSC_SNIDU_OFFSET(vrc_s0)
	li	t0,	XOSC_BASE
	sh	t1,	XOSC_COUNT_OFFSET(t0)	// 15:0; ds 561

	/* DROP t[01] */

main_lupe_reset_temci:
	#define	temci_t0	t0
	lw	t0,	CUR_TEMCI_OFFSET(vrc_s0)
	lw	t1,	CUR_SHA_EN(vrc_s0)	// xOrtNIYQ.  lw opt
	addi	temci_t0,	t0,	1
	sw	temci_t0,	CUR_TEMCI_OFFSET(vrc_s0)

	/* DROP a[02-7] t[2-6] */

main_lupe_sha:
	// lw	t1,	CUR_SHA_EN(vrc_s0)	// mv xOrtNIYQ
	beqz	t1,	main_lupe_tcidu

	/* DROP t1 */

	andi	t0,	temci_t0,	0xF
	bnez	t0,	main_lupe_tcidu

	#undef	temci_t0

	/* DROP t0 */

	#define	sha256_a0	a0
	li	sha256_a0,	SHA256_BASE

	#define	sha_akti_t0	t0
	li	sha_akti_t0,	1 << SHA256_CSR_START_BIT
	sw	sha_akti_t0,	SHA256_CSR_OFFSET(sha256_a0)
	#undef	sha_akti_t0

	/* DROP t0 */

	// not (dma design)
	#define	dma_base_a1	a1
	li	dma_base_a1,	DMA_BASE

	addi	t0,	vrc_s0,	CUR_PATN_SEZVATI(0)
	sw	t0,	(DMA_CHx_READ_ADDR_OFFSET(0))(dma_base_a1)
	addi	t0,	sha256_a0,	SHA256_WDATA_OFFSET
	sw	t0,	(DMA_CHx_WRITE_ADDR_OFFSET(0))(dma_base_a1)
	li	t0,	(512 / 32)
	sw	t0,	(DMA_CHx_TRANS_COUNT_OFFSET(0))(dma_base_a1)
	li	t0,	(1 << DMA_CHx_CTRL_TRIG_EN_BIT) | (0x2 << DMA_CHx_CTRL_TRIG_DATA_SIZE_BIT)	// SIZE_WORD = 0x2
	sw	t0,	(DMA_CHx_CTRL_TRIG_OFFSET(0))(dma_base_a1)

	addi	t1,	vrc_s0,	CUR_SHA_OFFSET
	sw	t1,	(DMA_CHx_WRITE_ADDR_OFFSET(1))(dma_base_a1)
	addi	t1,	sha256_a0,	SHA256_SUMx_OFFSET(0)
	sw	t1,	(DMA_CHx_READ_ADDR_OFFSET(1))(dma_base_a1)
	li	t1,	CUR_SHA_SIZE_W
	sw	t1,	(DMA_CHx_TRANS_COUNT_OFFSET(1))(dma_base_a1)
	sw	t0,	(DMA_CHx_CTRL_TRIG_OFFSET(1))(dma_base_a1) // hack hack hack

	/* DROP [at][01] */

	#undef	dma_base_a1
	#undef	sha256_a0

	sw	x0,	CUR_SHA_EN(vrc_s0)

	/* DROP [at][0-7] */

main_lupe_tcidu:
	/* ni'o la .varik. cu jinvi le du'u racli fa lo nu sruma lo du'u lo ro co'e cu srana lo zgitci */
	/* ni'o ji'a la .varik. cu jinvi le du'u cumki fa lo nu me'oi .unroll.
	   .i ku'i la .varik. cu jinvi le du'u banzuka le ka ce'u jai pluja kei le ka mapti fa lo nu na me'oi .unroll. ce'u  .i la .varik. cu jinvi le du'u le na'e me'oi .unroll. versiio cu zmadu fi le ka frili fa lo nu jimpe fi ce'u
	   .i ku'i la .varik. cu co'e ja djica curmi tu'a lo pinka */
	#define	ctr_a0	a0
	#define	judri_j_a1	a1
	#define	datni_cur_j_a2	a2
	#define	famvla_a3	a3
	#define	judri_t0	t0
	#define	sezvati_t1	t1
	li	ctr_a0,	-ZGITCI_NILZILCMI
	addi	judri_j_a1,	vrc_s0,	CUR_PATN_JUDRI(0)	// .i jmina pe'a va'o tu'a la'o zoi. main_lupe_tcidu_lupe_ld_cur_fanmo .zoi.
	addi	datni_cur_j_a2,	vrc_s0,	CUR_ZGITCI0(0)	// "
	li	famvla_a3,	FAMVLA
main_lupe_tcidu_lupe_co_barda:
	/* DROP t[0-6] */

	// addi	ctr_a0,	ctr_a0,	1	// mv yL4R56an

	lw	judri_t0,	(judri_j_a1)
	lw	sezvati_t1,	(CUR_PATN_SEZVATI(0) - CUR_PATN_JUDRI(0))(judri_j_a1)
	addi	ctr_a0,	ctr_a0,	1	// yL4R56an.  lw opt
	#define	datni_niho_j_t2	t2
	add	datni_niho_j_t2,	judri_t0,	sezvati_t1
	#define	PAGBU_N_CNINO_T2(n)	(WSIZE * n)(datni_niho_j_t2)
main_lupe_tcidu_lupe_co_barda_post_svlw:
	#define	cur_sectaipe_t5	t5
	#define	datni_t3	t3
	lw	datni_t3,	PAGBU_N_CNINO_T2(0)	// zT9L5TrS.
	lw	cur_sectaipe_t5,	(WSIZE * 0)(datni_cur_j_a2)
	// | .i la .varik. cu jinvi le du'u mapti fa lo nu cusku lo se du'u ma kau co'e ja klesi kei va'o lo nu djica lo nu ningau pe'a lo zgitci
	// .i la .varik. cu jivni le du'u li no cu jai filri'a lo nu sutra
	beqz	datni_t3,	main_lupe_tcidu_lupe_ld_cur_fanmo

	beq	cur_sectaipe_t5,	datni_t3,	main_lupe_tcidu_lupe_ld_cur

	bne	cur_sectaipe_t5,	famvla_a3,	main_lupe_tcidu_lupe_sivni0
	#undef	cur_sectaipe_t5

	/* DROP t[56] */

	sw	x0,	(CUR_PATN_SEZVATI(0) - CUR_PATN_JUDRI(0))(judri_j_a1)
	mv	datni_niho_j_t2,	judri_t0
	j	main_lupe_tcidu_lupe_co_barda_post_svlw
main_lupe_tcidu_lupe_sivni0:
	// se morji: CUR_ZGITCI_SIVNI(x)	(CUR_ZGITCI_SIVNI_OFFSET + (WSIZE * x))
	// .i vimcu pe'a ki'u zo'e joi le su'u steci tu'a lo zgitci pe'a
	// .i ku'i la .varik. na ba'e birti lo du'u xu kau mapti
	#define	sivniP_t4	t4
	#define	sivni_t4	t4
	// | .i indika tu'a zoi zoi. ctr_a0 = 4 - CUR_ZGITCI .zoi.  .i la'oi .Maxima. jai .indika tu'a zoi zoi. (CUR_ZGITCI_SIVNI_OFFSET + 4) - (4 - x) = CUR_ZGITCI_SIVNI_OFFSET + x .zoi.
	// .i morji le du'u la'o zoi. ctr_a0 .zoi. vasru pe'a li ni'u ci ca le pa moi
	addi	sivniP_t4,	ctr_a0,	(CUR_ZGITCI_SIVNI_OFFSET + 3)
	sh2add	sivni_t4,	vrc_s0,	sivniP_t4
	sw	x0,	(sivni_t4)
	#undef	sivni_t4
	#undef	sivniP_t4

	/* DROP t4 */
main_lupe_tcidu_lupe_ld_cur:
	#define	datni2_t4	t4
	#define	PAGBU_N_CUR_A2(n)	(WSIZE * n)(datni_cur_j_a2)
	// lw	datni_t3,	PAGBU_N_CNINO_T2(0)	// .i jinvi le du'u ronsa la'oi .zT9L5TrS.
	lw	datni2_t4,	PAGBU_N_CNINO_T2(1)
	sw	datni_t3,	PAGBU_N_CUR_A2(0)
	sw	datni2_t4,	PAGBU_N_CUR_A2(1)

	lw	datni_t3,	PAGBU_N_CNINO_T2(2)
	lw	datni2_t4,	PAGBU_N_CNINO_T2(3)
	sw	datni_t3,	PAGBU_N_CUR_A2(2)
	sw	datni2_t4,	PAGBU_N_CUR_A2(3)
	#undef	PAGBU_N_CUR_A2
	#undef	PAGBU_N_CNINO_T2
	#undef	datni_t3
	#undef	datni_niho_j_t2

	/* DROP t[34] */
main_lupe_tcidu_lupe_ld_cur_fanmo:
	addi	judri_j_a1,	judri_j_a1,	CUR_PATN_JUDRI(1) - CUR_PATN_JUDRI(0)
	addi	datni_cur_j_a2,	datni_cur_j_a2,	CUR_ZGITCI0(1) - CUR_ZGITCI0(0)
	bnez	ctr_a0,	main_lupe_tcidu_lupe_co_barda

	#undef	famvla_a3

main_lupe_incri:
	/* DROP [at][0-7] */

	/* TODO: .i xu frili cumki fa lo nu jdikygau pe'a fi le ka ce'u barda */

	#define	incri_t0	t0
	#define	denpa_t1	t1
	#define	sezvati_t2	t2
	#define	lt_t1	t1

	#define	MAIN_LUPE_INCRI_F(x) \
		lw	incri_t0,	(CUR_INCRI_IDX(x))(vrc_s0);\
		lw	denpa_t1,	(CUR_DENPA_INST(x))(vrc_s0);\
		lw	sezvati_t2,	(CUR_PATN_SEZVATI(x))(vrc_s0);\
		addi	t3,	incri_t0,	1;\
		sw	t3,	(CUR_INCRI_IDX(x))(vrc_s0);\
		/* DROP t3 */\
		sltu	lt_t1,	denpa_t1,	incri_t0;\
		slli	t3,	lt_t1,	4;	/* 16; 4 * 4; WSIZE * ZGITCI_DATNI_SIZE_W */\
		add	sezvati_t2,	sezvati_t2,	t3;\
		/* DROP t3 */\
		/* | .i zi'o kraga'igau pe'a ri'a tu'a lo nu dubjavmau */\
		/* .i jinvi le du'u rinka lo nu rapli pe'a fa lo pu'u denpa ce'o cu zengau pe'a */\
		binvi	lt_t1,	lt_t1,	0	/* ...NOT! */;\
		mul	incri_t0,	incri_t0,	lt_t1;\
		\
		sw	incri_t0,	(CUR_INCRI_IDX(x))(vrc_s0);\
		sw	sezvati_t2,	(CUR_PATN_SEZVATI(x))(vrc_s0)

	MAIN_LUPE_INCRI_F(0)
	MAIN_LUPE_INCRI_F(1)
	MAIN_LUPE_INCRI_F(2)
	MAIN_LUPE_INCRI_F(3)

	#undef	MAIN_LUPE_INCRI_F

	#undef	incri_t0
	#undef	denpa_t1
	#undef	sezvati_t2
	#undef	lt_t1

main_lupe_zgike:
	/* DROP [at][01234567] */

	#define	SIVNI_IDX_LUPE_ZGIKE(x,z) ((WSIZE * x) + CUR_ZGITCI0(z))(vrc_s0)
	#define	SIVNI_IDX_LUPE_ZGIKE_F(x) \
		lw	a0,	SIVNI_IDX_LUPE_ZGIKE(0, x);\
		lw	a1,	SIVNI_IDX_LUPE_ZGIKE(1, x);\
		lw	a2,	SIVNI_IDX_LUPE_ZGIKE(2, x);\
		lw	a3,	SIVNI_IDX_LUPE_ZGIKE(3, x);\
		li	a4,	x;\
		jal	zgitci_frob

	SIVNI_IDX_LUPE_ZGIKE_F(0)
	SIVNI_IDX_LUPE_ZGIKE_F(1)
	SIVNI_IDX_LUPE_ZGIKE_F(2)
	SIVNI_IDX_LUPE_ZGIKE_F(3)
	// 6 by 6
	// 7 by 7
	// 8 by 8
	// 9 by 9...

	#undef	SIVNI_IDX_LUPE_ZGIKE
	#undef	SIVNI_IDX_LUPE_ZGIKE_F

main_lupe_reset_denpa:
	/* DROP [at][0-7] */

	// | ni'o srana la'o zoi. vrici_frob_denpaWfi .zoi.
	// .i jinvi le du'u la'o zoi. c.nop .zoi. jai filri'a tu'a la'oi .wfi.
	c.j	main_lupe_reset_denpa_prelupe	// 2B

main_lupe_reset_denpa_cumki_je_ke_wfi_interlude:
	// | c.j	main_lupe_reset_denpa_prelupe
	li	t1,	INS_C_J(2 + (4 + 2) + 4 + 4 + 4 + 4 + 2)	// (4+2)B
	la	t2,	main_lupe_reset_denpa	// 4B
	sh	t1,	0(t2)	// 4B
	fence.i	// 4B
	wfi	// 4B
	c.j	main_lupe	// 2B

	/* DROP t[12] */

// | ni'o denpa fi tu'a la'oi .XOSC.
main_lupe_reset_denpa_prelupe:
	#define	xosc_t0	t0
	#define	denpa_nilzilcmi_t2	t2
	lhu	denpa_nilzilcmi_t2,	(2 + CUR_XOSC_SNIDU_OFFSET)(vrc_s0)
	li	xosc_t0,	XOSC_BASE
	addi	denpa_nilzilcmi_t2,	denpa_nilzilcmi_t2,	1	// underflow
main_lupe_reset_denpa_lupe:
	lhu	t1,	XOSC_COUNT_OFFSET(xosc_t0)
	bnez	t1,	main_lupe_reset_denpa_lupe
main_lupe_reset_denpa_rapliP:
	addi	denpa_nilzilcmi_t2,	denpa_nilzilcmi_t2,	-1
	bnez	denpa_nilzilcmi_t2,	main_lupe_reset_denpa_lupe
	#undef	denpa_nilzilcmi_t2
	#undef	xosc_t0

	c.j	main_lupe

#define	zgitci_a4	a4
/* ZGITCI FROB
 *
 * DROP [at][0-7]
 */
zgitci_frob:
	/* TODO: .i xu cadga fa lo nu bixygau pe'a fi lo me'oi .switch. co'e  .i la .varik. cu jinvi le du'u zmadu fi le ka ce'u mapti tu'a lo so'i co'e... kei jenai ku'i le ka ce'u mapti tu'a lo ke jai .indika ke'e namcu */
	beqz	a0,	zgitci_frob_1_pwm_fanmo

/* PWM
 *
 * 0x1
 *
 * [?: 0xXX 0bXX][seslilu: 0xX][zenba/jdika: 0bXX][div: 0xXXX][slice: 0bXXXX]
 *
 * [?: 0xXXXX][top: 0xXXXX]
 *
 * ?
 *
 */
zgitci_frob_1_pwm:
	li	t0,	1
	bne	a0,	t0,	zgitci_frob_check_2
zgitci_frob_1_pwm_xu_akti:
	#define	pwm_base_a6	a6
	li	pwm_base_a6,	PWM_BASE

	#define	SIVNI_A1_SLICE_BITS	0b1111
	#define	SIVNI_A1_DIV_BIT	4
	#define	SIVNI_A1_DIV_S	(3 * 4)
	#define	SIVNI_A1_JDIKA_BIT	(SIVNI_A1_DIV_BIT + SIVNI_A1_DIV_S)
	#define	SIVNI_A1_ZENBA_BIT	(1 + SIVNI_A1_JDIKA_BIT)
	#define	SIVNI_A1_SESLILU_BIT	(1 + SIVNI_A1_ZENBA_BIT)
	#define	SIVNI_A1_SESLILU_S	4
	#define	pwm_slice_a5	a5

	andi	pwm_slice_a5,	a1,	SIVNI_A1_SLICE_BITS
zgitci_frob_1_pwm_gpioctrl:
	#define	gpio_ctrl_j_t0	t0
	// se morji: IO_BANK0_GPIOx_CTRL(x)	0x004 + 0x008 * x
	li	t0,	IO_BANK0_BASE // + 4 "
	slli	t1,	pwm_slice_a5,	(1 + 3) // 8 * PIN = 16 * PWM
	add	gpio_ctrl_j_t0,	t0,	t1

	li	t1,	IO_BANK0_GPIO_CTRL_FUNCSEL_PWM_A_0
	sw	t1,	(IO_BANK0_GPIOx_CTRL(0))(gpio_ctrl_j_t0)
	#undef	gpio_ctrl_j_t0
zgitci_frob_1_pwm_div:
	/* DROP t[0-6] */

	// TODO: .i xu mapti
	#define	div_t0	t0
	BFEXTR(div_t0, a1, SIVNI_A1_DIV_BIT, SIVNI_A1_DIV_S)
	#define	zenba_t1	t1
	#define	jdika_t2	t2
	bexti	zenba_t1,	a1,	SIVNI_A1_ZENBA_BIT
	bexti	jdika_t2,	a1,	SIVNI_A1_JDIKA_BIT

	// se morji: PWM_zx_OFFSET(z,slice)	z + slice * 0x14
	#define	pwm_j_t3	t3
	li	t3,	0x14
	mul	t3,	t3,	pwm_slice_a5
	add	pwm_j_t3,	pwm_base_a6,	t3

	bne	zenba_t1,	jdika_t2,	zgitci_frob_1_pwm_div_sampu
	bnez	zenba_t1,	zgitci_frob_1_pwm_div_slilu

	/* DROP t[12] */

	#define	SIVNI_DIV_OFFSET	4
zgitci_frob_1_pwm_div_basti:
	sw	div_t0,	0(pwm_j_t3)
	j	zgitci_frob_1_pwm_csr
zgitci_frob_1_pwm_div_slilu:
	/* DROP t[12456] */
	#define	sivni_j_t1	t1
	#define	div0_t4	t4

	// se morji: CUR_ZGITCI_SIVNI(x)	(CUR_ZGITCI_SIVNI_OFFSET + WSIZE * x)
	#define	sivni_t2	t2
	sh2add	sivni_j_t1,	vrc_s0,	zgitci_a4
	lw	sivni_t2,	CUR_ZGITCI_SIVNI_OFFSET(sivni_j_t1)

	lhu	div0_t4,	SIVNI_DIV_OFFSET(pwm_j_t3)	// bOeyrk5b.  lw opt

	addi	t5,	sivni_t2,	1
	sw	t5,	CUR_ZGITCI_SIVNI_OFFSET(sivni_j_t1)
	#undef	sivni_t2
	// ^ TODO: .i xu mapti

	/* DROP t5 */

	#define	temci_t5	t5
	// cnino te frinu
	lw	temci_t5,	CUR_TEMCI_OFFSET(vrc_s0)
	// lhu	div0_t4,	SIVNI_DIV_OFFSET(pwm_j_t3)	// mv bOeyrk5b
	BFEXTR(t2, a1, SIVNI_A1_SESLILU_BIT, SIVNI_A1_SESLILU_S)
	bext	t2,	temci_t5,	t2	//	DROP t5
	slli	t2,	t2,	1
	addi	t2,	t2,	-1
	mul	t2,	div_t0,	t2
	add	div0_t4,	div0_t4,	t2
	sh	div0_t4,	SIVNI_DIV_OFFSET(pwm_j_t3)

	j	zgitci_frob_1_pwm_div_post
zgitci_frob_1_pwm_div_sampu:
	lw	t4,	SIVNI_DIV_OFFSET(pwm_j_t3)
	bnez	zenba_t1,	zgitci_frob_1_pwm_div_sampu_zenba
	sub	div_t0,	x0,	div_t0
zgitci_frob_1_pwm_div_sampu_zenba:
	add	div_t0,	div_t0,	t4
	sw	div_t0,	SIVNI_DIV_OFFSET(pwm_j_t3)
zgitci_frob_1_pwm_div_post:
	#undef	div_t0

	/* DROP t[012456] */
zgitci_frob_1_pwm_top:
	#define	SIVNI_TOP_OFFSET	0x10
	// metfo: andi	t0,	a2,	0xFFFF
	//        sh	t0,	SIVNI_TOP_OFFSET(pwm_j_t3)
	sh	a2,	SIVNI_TOP_OFFSET(pwm_j_t3)
zgitci_frob_1_pwm_csr:
	/* ni'o vajni fa ma pe la'oi .CSR.
	 * .i djica tu'a la'oi .A_INV. ji la'oi .PH_CORRECT. ji la'oi .DIVMODE. ji ma
	 * .i xu djica lo nu curmi tu'a lo me'oi .B. pijne  .i la .varik. cu jinvi le du'u zmadu fi le ka ce'u pluja kei kei fo zo'e joi le du'u sarcu fa lo nu cusku lo se du'u djica tu'a lo me'oi .B. pijne kei kei kei noi vo'a jinvi ke'a
	 * .i la .varik. cu jinvi le du'u frili cumki fa ko'a goi lo nu rejgau pe'a ro lo ze me'oi .bit.
	 * .i ku'i la .varik. na birti lo du'u xu kau ko'a banzuka lo ka ce'u tolmapti lo nu na'e binxo pe'a kei kei lo ka ce'u mapti
	 */

	#define	SIVNI_CSR_OFFSET	0
	// TODO

	// PWM_CHx_CC_OFFSET
	// ???
	// TODO
	// ???
zgitci_frob_1_pwm_fanmo:
	ret
/*
 * SANCE DATNYVEI PE'A
 * .i xu cadga fa lo nu pilno lo re moi be lo'i rucyca'a lo me'oi .PWM. co'e
 * .i la .varik. cu jinvi le du'u lo me'oi .PWM. co'e cu mapti tu'a lo sance datnyvei pe'a
 *
 * [23]
 *
 * [?: 0xXXXX 0bXXX][blackout: 0bX][sid: 0xXXX]
 * ^ .i lo se pilno cu meirmoi lo me'oi .sid. lo co'e be la'oi .sanceListe.
 *
 * ?
 *
 * ?
 *
 */
zgitci_frob_check_2:
	// | (a0 `elem` [2,3])?
	addi	t0,	a0,	-2
	li	t1,	1
	bgeu	t0,	t1,	zgitci_frob_mv

	#define	SIVNI_A1_SID_BIT	0
	#define	SIVNI_A1_SID_S	(4 * 3)
	#define	SIVNI_A1_BLACKOUT_BIT	SIVNI_A1_SID_BIT + SIVNI_A1_SID_S
	// todo	// TODO: .i cadga ma  .i na morji
	#define	zts_id_t0	t0
	BFEXTR(zts_id_t0, a1, SIVNI_A1_SID_BIT, SIVNI_A1_SID_S)
	#define	zts_j_t1	t1
	la	t2,	sanceListe
	sh2add	zts_j_t1,	t2,	zts_id_t0

	#define	zts_sance_idx_t2	t2
	// se morji: CUR_ZGITCI_SAMP_IDX(x)	(CUR_ZGITCI_SAMP_IDX_OFFSET + 4 * x)
	sh2add	t2,	vrc_s0,	zgitci_a4
	lw	zts_sance_idx_t2,	CUR_ZGITCI_SAMP_IDX_OFFSET(t2)

	// do it now, kid
	#define	pwmval_t0	t0
	#define	zts_a5	a5
	#define	pwm_csr_a6	a6
	/* .i la .varik. na birti lo du'u xu kau dukse le ka ce'u sampu
	   .i xu zmadu fa lo nu zmiku pe'a lo nu se meirmoi muvgau pe'a
	   TODO: FACKI */
	lw	zts_a5,	(zts_j_t1)
	li	a6,	PWM_BASE	// ZkpSV1O7.  lw opt
	add	t0,	zts_a5,	zts_sance_idx_t2
	lw	pwmval_t0,	(t0)

	// se morji: PWM_CHx_CSR_OFFSET(x)	x * 0x14
	li	t1,	0x14
	mul	t1,	zgitci_a4,	t1
	// li	a6,	PWM_BASE	// mv ZkpSV1O7
	add	pwm_csr_a6,	a6,	t1

	/* DROP t1 */

	sw	pwmval_t0,	(PWM_CHx_TOP_OFFSET(0) - PWM_CHx_CSR_OFFSET(0))(pwm_csr_a6)

	// TODO: PWM crap

	bexti	t1,	a1,	SIVNI_A1_BLACKOUT_BIT
	addi	zts_a5,	zts_a5,	1
	mul	zts_a5,	zts_a5,	t1 // commit f51350400945c75f36d95b19ed64b40ab9830d5b
	sw	zts_a5,	(zts_sance_idx_t2)
	#undef	SIVNI_A1_BLACKOUT_BIT
zgitci_frob_check_2_fanmo:
	ret
/*
 * DAMRI
 *
 * 0x00000004
 *
 * [cnino: 0bX][tonga: 0bXXX 0xXXX][nibarda: 0xXXXX]
 * ^ .i sa'u ga je...
 *   * la'oi .nibarda. ni cladu gi ga je
 *   * la'oi .tonga. se tonga gi
 *   * ga jonai co'e gi ga je du la'oi .cnino. gi pa moi lo'i nu zukte lo damri co'e
 *
 * [0xXXXXXXX 0bX][nlev: 0bXX][sha256_noise: 0bX]
 * ^ .i sa'u ga je...
 *   * ga jonai co'e gi ga je la'o zoi. sha256_noise .zoi. du li pa gi lo me'oi .SHA256. minji cu jai rinka tu'a lo cunso pe'a pagbu be le sance gi
 *   * ga la'oi .nlev. ni jdikygau pe'a lo cunso pe'a pagbu le ka ce'u jai li'armi
 *
 * ?
 */
zgitci_frob_damri:
	#define	SIVNI_A1_NIBARDA_BIT	0
	#define	SIVNI_A1_NIBARDA_S	(4 * 4)
	#define	SIVNI_A1_TONGA_BIT	(SIVNI_A1_NIBARDA_BIT + SIVNI_A1_NIBARDA_S)
	#define	SIVNI_A1_TONGA_S	15
	#define	SIVNI_A1_CNINO_BIT	(SIVNI_A1_TONGA_BIT + SIVNI_A1_TONGA_S)
	#define	SIVNI_A2_SHA256_NOISE_BIT	0
	#define	SIVNI_A2_SHA256_NOISE_S	1
	#define	SIVNI_A2_NLEV_BIT	(SIVNI_A2_SHA256_NOISE_BIT + SIVNI_A2_SHA256_NOISE_S)
	li	t0,	0x0000004
	bne	a0,	t0,	zgitci_frob_check_pio

	#define	A1_SIVNI_CNINO_BIT	31
	#define	curval_a5	a5
	#define	zgitci_t0	t0
	// se morji: CUR_ZGITCI_SAMP_IDX(x)	(CUR_ZGITCI_SAMP_IDX_OFFSET + 4 * x)
	sh2add	zgitci_t0,	vrc_s0,	zgitci_a4

	lw	t2,	(CUR_ZGITCI_SAMP_IDX_OFFSET)(zgitci_t0)
	bexti	t1,	a1,	A1_SIVNI_CNINO_BIT
	beqz	t1,	zgitci_frob_damri_sezvati_incr
zgitci_frob_damri_sezvati_reset:
	sw	x0,	(CUR_ZGITCI_SAMP_IDX_OFFSET)(zgitci_t0)
	j	zgitci_frob_damri_sezvati_incr_post
zgitci_frob_damri_sezvati_incr:
	addi	t2,	t2,	1
	sw	t2,	(CUR_ZGITCI_SAMP_IDX_OFFSET)(zgitci_t0)

	/* DROP t0 */

zgitci_frob_damri_sezvati_incr_post:
	/* DROP t2 */

	// TODO: curval_a5 = ?

zgitci_frob_damri_sha:
	bexti	t0,	a2,	SIVNI_A2_SHA256_NOISE_BIT
	beqz	t0,	zgitci_frob_damri_cusku

	li	t0,	1
	sw	t0,	CUR_SHA_EN(vrc_s0)

	#define	sha_t0	t0
	lw	sha_t0,	CUR_SHA_OFFSET(vrc_s0)

	#define	nlev_t2	t2
	BFEXTR(nlev_t2, a2, SIVNI_A2_NLEV_BIT, 2)
	clz	t1,	curval_a5
	add	t1,	t1,	nlev_t2
	srl	sha_t0,	sha_t0,	t1
	#undef	nlev_t2

	/* DROP t[12] */

	// | TODO: .i xu cadga fa lo nu frica
	bexti	t1,	sha_t0,	0
	slli	t1,	t1,	1
	addi	t1,	t1,	-1
	mul	t1,	sha_t0,	t1
	add	curval_a5,	curval_a5,	t1

	/* DROP t1 */

	min	curval_a5,	curval_a5,	x0	// TODO: .i ma krinu

	#undef	sha_t0

	/* DROP t0 */

zgitci_frob_damri_cusku:
	/* TODO: .i la .varik. cu jinvi le du'u mapti fa lo nu rinka tu'a lo mojri'a be tu'a lo damri */
	/* TODO: .i xu cadga fa lo nu pilno lo me'oi .PWM. co'e
	   .i xu mapti fa tu'a lo me'oi .jal. co'e
	   .i ma pu'u jdika pe'a tu'a zo'e je lo tonga pa'a tu'a lo damri
	   .i la .varik. na birti

	   .i xu cadga fa lo nu rinka fa lo me'oi .DMA. ja me'oi .PIO. minji
	   .i la .varik. na djuno le du'u tolmapti fa lo nu zmiku cusku lo se du'u lo me'oi .DMA. minji cu jai rinka ma kau kei ca zo'e je lo nu tolsti
	   .i la .varik. cu jijyji'i le du'u frili cumki fa lo nu cusku se pi'o lo me'oi .byte... ja lo me'oi .nybble.  .i la .varik. na jinvi le du'u mabla ke tolmapti ja barda */

	/* TODO: .i jinvi le du'u mapti fa lo nu vimcu pe'a lo me zo cnino co'e pu lo fanmo */

	ret
	#undef	SIVNI_A2_NLEV_BIT
	#undef	SIVNI_A2_SHA256_NOISE_S
	#undef	SIVNI_A2_SHA256_NOISE_BIT
	#undef	SIVNI_A1_TONGA_S
	#undef	SIVNI_A1_TONGA_BIT
	#undef	SIVNI_A1_CNINO_BIT
	#undef	SIVNI_A1_NIBARDA_S
	#undef	SIVNI_A1_NIBARDA_BIT
/*
 * PIO
 *
 * 0x0001000[12]
 *
 * [judri: 0xXXXXXXXX]
 * ^ .i judri zo'e poi djica lo nu lo me'oi .PIO. co'e cu zukte pe'a zo'e pe ke'a
 *
 * [?: 0xXXXXXX][?: 0bX][pioIdx: 0bXX][nibarda: 0bX 0xX]
 * ^ .i srana lo se meirmoi be lo me'oi .idx. bei lo'i me'oi .PIO.
 *   .i lo me'oi .nibarda. cu te sumji li pa lo ni barda fa lo'i velski be lo me'oi .PIO. co'e
 *
 * ?
 */
zgitci_frob_check_pio:
	// TODO: ni'o la .varik. cu tatpi  .i xu le me'oi .DMA. tadji cu jai rinka tu'a lo'i re me'oi .PIO. datnyvau lu'u jenai tu'a lo pa me'oi .PIO. datnyvau  .i la .varik. cu morji le du'u ro da poi ke'a me'oi .PIO. datnyvau zo'u na co'e ja ciksi tu'a lo barda pagbu be da
	#define	SIVNI_A2_NIBARDA_BIT	0
	#define	SIVNI_A2_NIBARDA_S	(1 + 4)
	#define	SIVNI_A2_PIOIDX_BIT	SIVNI_A2_NIBARDA_BIT + SIVNI_A2_NIBARDA_S
	#define	SIVNI_A2_PIOIDX_S	2
	/* a0 `elem` [0x00010001, 0x00010002]? */
	// | metfo: addi	t0,	a0,	-0x00010001
	bclri	t0,	a0,	4*4
	addi	t0,	t0,	-1
	// ^ metfo fanmo
	li	t1,	1
	bgtu	t0,	t1,	zgitci_frob_mv
zgitci_frob_check_pio_cont:
	#define	gpio_ctrl_j_t0	t0
	// se morji:	IO_BANK0_GPIOx_CTRL(x)	0x004 + 0x008 * x
	li	t1,	IO_BANK0_BASE
	sh3add	gpio_ctrl_j_t0,	t1,	zgitci_a4
	/*  DROP t1 */
	#define	pio_idx_t1	t1
	BFEXTR(pio_idx_t1, a2, SIVNI_A2_PIOIDX_BIT, SIVNI_A2_PIOIDX_S)
	addi	t2,	pio_idx_t1,	IO_BANK0_GPIO_CTRL_FUNCSEL_PIO0_0
	sw	t2,	(IO_BANK0_GPIOx_CTRL(0))(gpio_ctrl_j_t0)
	#undef	gpio_ctrl_j_t0

	/* DROP t[0] */
zgitci_frob_check_pio_gpio_post:
	#define	dma_t0	t0
	li	dma_t0,	DMA_BASE

	slli	t2,	pio_idx_t1,	20	// 0x00100000 = PIOx_BASE(1) - PIOx_BASE(0) = 1 << 20
	#undef	pio_idx_t1
	li	t1,	PIOx_BASE(0) + PIO_INSTR_MEMx_OFFSET(0)
	add	t1,	t2,	t1
	sw	t1,	(DMA_CHx_WRITE_ADDR_OFFSET(2))(dma_t0)

	/* DROP t[1-2] */

	#define	max_t1	t1
	andi	max_t1,	a2,	BITMASKL_I(SIVNI_A2_NIBARDA_S)	// .i la .varik. cu jinvi fo tu'a le velcki fe le du'u li ci re cu nilzilcmi lo'i me'oi .PIO. midnoi pe'a
	sw	max_t1,	(DMA_CHx_TRANS_COUNT_OFFSET(2))(dma_t0)
	#undef	max_t1

	/* DROP t1 */

	sw	a1,	(DMA_CHx_READ_ADDR_OFFSET(2))(dma_t0)

	/* DROP a1 */

	li	t1,	(1 << DMA_CHx_CTRL_TRIG_EN_BIT) | (1 << DMA_CHx_CTRL_TRIG_DATA_SIZE_BIT)
	sw	t1,	(DMA_CHx_CTRL_TRIG_OFFSET(2))(dma_t0)

	#undef	dma_t0

	ret
	#undef	SIVNI_A2_PIOIDX_S
	#undef	SIVNI_A2_PIOIDX_BIT
	#undef	SIVNI_A2_NIBARDA_S
	#undef	SIVNI_A2_NIBARDA_BIT

/*
 * MV
 *
 * 0xC0000001
 *
 * [patn: 0xXXXXXXXX]
 *
 * [sezvati: 0xXXXXXXXX]
 *
 * [?: 0xXXX 0bXXX][j: 0bX][ctr: 0xXXXX]
 */
zgitci_frob_mv:
	#define	patn_a1	a1
	#define	sezvati_a2	a2
	#define	SIVNI_A3_J_BIT	4 * 4
	li	t0,	0xC0000001
	bne	a0,	t0,	zgitci_frob_sutra

	// se morji:	CUR_PATN_SEZVATI(x)	(CUR_PATN_SEZVATI_OFFSET + 4 * x)
	//		CUR_PATN_JUDRI(x)	(CUR_PATN_JUDRI_OFFSET + 4 * x)
	#define	szx_j_a5	a5
	sh2add	szx_j_a5,	vrc_s0,	zgitci_a4
	#define	sezvati_t0	t0
	#define	judri_t1	t1
	lw	judri_t1,	(CUR_PATN_JUDRI_OFFSET)(szx_j_a5)
	lw	sezvati_t0,	(CUR_PATN_SEZVATI_OFFSET)(szx_j_a5)

	#define	ctr_t2	t2
	// | metfo: andi	ctr_t2,	a3,	0xFFFF
	//   SE MORJI: .i la'oi .ctr. bitni le tenfa be li re bei le pilji be li vo bei li vo
	zext.h	ctr_t2,	a3
.cont_cnino_ctr:
	// .i rinka lo nu binxo pe'a fa lo me'oi .note. fe lo mleca be fi tu'a lo namcu co su'u rapli
	// .i jinvi le du'u filri'a tu'a lo jai se rapli pe'a

	#define	note_j_t5	t5

	/*
	 * metfo: swi	[a3_vrici][ctr - 1],	(judri + sezvati + 0xC)
	 */
	#define	a3_vrici_t3	t3
	#define	cnino_vrici_t3	t3
	#define	ctr2_t4	t4
	add	t5,	judri_j_a1,	sezvati_a2
	lw	note_j_t5,	(t5)
	srli	a3_vrici_t3,	a3,	16
	addi	t4,	ctr2_t4,	-1
	pack	cnino_vrici_t3,	ctr2_t4,	a3_vrici_t3
	sw	cnino_vrici_t3,	(3 * 4)(note_j_t5)
	#undef	note_j_t5
	#undef	cnino_vrici_t3
	#undef	a3_vrici_t3
	#undef	ctr2_t4

	/* DROP t[345] */

	bnez	ctr_t2,	.fanmo
.tolcru_lo_suhu_rapli:
	sw	sezvati_a2,	(CUR_PATN_SEZVATI_OFFSET)(szx_j_a5)
	sw	patn_a1,	(CUR_PATN_JUDRI_OFFSET)(szx_j_a5)

	/* DROP t[01] */

	bexti	t0,	a3,	SIVNI_A3_J_BIT
	beqz	t0,	.fanmo
.frob:
	// If my calculations are correct, when this baby hits 88 miles per hour, you're going to see some serious shit.

	addi	sp,	sp,	-(2 * WSIZE)	// 5P2V2ym7 + BcDSLCtQ

	add	t0,	sezvati_a2,	patn_a1
	#define	ZT_DATNI_T0(n)	(WSIZE * n)(t0)
	lw	a0,	ZT_DATNI_T0(0)
	#undef	sezvati_a2
	#undef	patn_a1

	// smooth interlude
	#define	famvla_t1	t1
	li	famvla_t1,	FAMVLA
	beq	a0,	famvla_t1,	.selidne
.frob_cont:
	lw	a1,	ZT_DATNI_T0(1)
	lw	a2,	ZT_DATNI_T0(2)
	lw	a3,	ZT_DATNI_T0(3)
	#undef	ZT_DATNI_T0

	/* DROP t0 */

	// pt. deux
	// .i muvgau pe'a ki'u zo'e joi le su'u jinvi le du'u na sarcu fa lo nu rejgau pe'a va'o tu'a lo fanmo be lo porsi
	sw	szx_j_a5,	WSIZE(sp)	// BcDSLCtQ.
	sw	ra,	0(sp)	// 5P2V2ym7.

	jal	zgitci_frob

	lw	ra,	0(sp)	// NdICeQJh.  lw opt
	lw	szx_j_a5,	WSIZE(sp)
.selidne:

	#define	sezvati_t0	t0
	#define	cnino_sezvati_t0	t0
	lw	sezvati_t0,	(CUR_PATN_SEZVATI_OFFSET)(szx_j_a5)
	sltu	t1,	sezvati_t0,	famvla_t1
	#undef	famvla_t1

	mul	cnino_sezvati_t0,	sezvati_t0,	t1
	#undef	sezvati_t0

	/* DROP t1 */

	sw	cnino_sezvati_t0,	(CUR_PATN_SEZVATI_OFFSET)(szx_j_a5)
	#undef	cnino_sezvati_t0

	// .i la .varik. cu jinvi le du'u na mapti fa lo nu bixygau pe'a lo judri namcu kei kei fo zo'e joi le su'u vo'a jinvi le du'u lo fanmo be lo me'oi .pattern. cu jai rinka lo nu rapli pe'a

	// lw	ra,	0(sp)	// mv NdICeQJh
	addi	sp,	sp,	2 * WSIZE
.fanmo:
	ret
	#undef	SIVNI_A3_J_BIT

/*
 * SUTRA
 * .i la .varik. cu zu'edji tu'a lo nu la'oi .SUTRA. jai filri'a lo nu zi'o sutra tu'a lo'i zgitci co'e... noi la judri judri lo pa moi be lo'i co'e be ke'a je noi la'oi .nibarda. nilzilcmi ke'a
 * .i la'oi .SUTRA. smimlu zo'e pe la'oi .main. le ka lo co'e co me la judri cu judri lo co'e be lo zgike be'o poi ke'a mapti tu'a la'oi .zgitci_frob.
 *
 * ===== !!!!! =====
 * .i ku'i la .varik. cu kajde fi zo'e joi le su'u la'oi .SUTRA. panra la'oi .MV. le ka vo'a jinvi le du'u ke'a jai filri'a lo nu co'e ja spofu
 * ===== !!!!! =====
 *
 * == aX ==
 *
 * 0xC0000002
 *
 * [judri: 0xXXXXXXXX]
 *
 * [?: 0xXXX][?: 0bXXX][jog: 0bX][nibarda: 0xXXXX]
 *
 * ?
 */
zgitci_frob_sutra:
	#define	SIVNI_A2_NIBARDA_BIT	0
	#define	SIVNI_A2_NIBARDA_S	(4 * 4)
	#define	SIVNI_A2_JOG_BIT	SIVNI_A2_NIBARDA_S
	// se morji: t0 = 0xC0000000 + 1
	addi	t0,	t0,	1	// 0xC0000002
	bne	a0,	t0,	zgitci_frob_c000_denpa

	addi	sp,	sp,	-(3 * WSIZE)
	sw	ra,	0(sp)
	sw	s2,	WSIZE(sp)
	sw	s3,	(2 * WSIZE)(sp)

	#define	max_s3	s3
	#define	judri_s2	s2
	mv	judri_s2,	a1
	zext.h	t0,	a2	// nibarda
	slli	t0,	t0,	4	// 16; 4 * 4; ZGITCI_NILZILCMI * ZGITCI_DATNI_SIZE_W
	sh2add	max_s3,	judri_s2,	t0
	/* DROP t0 */
zgitci_frob_sutra_lupe:
	/* DROP t[0-7] */

	/* TODO: .i xu cadga fa tu'a la'oi .FAMVLA. */

	lw	t0,	(judri_s2)
	addi	judri_s2,	judri_s2,	ZGITCI_NILZILCMI * ZGITCI_DATNI_SIZE_W	// TODO: .i xu lo me'oi .SEZVATI. cu zmadu fi le ka ce'u mapti

	lw	a0,	0x0(t0)
	lw	a1,	0x4(t0)
	lw	a2,	0x8(t0)
	lw	a3,	0xC(t0)
	jal	zgitci_frob

	blt	judri_s2,	max_s3,	zgitci_frob_sutra_lupe

	#undef	max_s3
zgitci_frob_sutra_post:
	bexti	t0,	a2,	SIVNI_A2_JOG_BIT
	beqz	t0,	zgitci_frob_sutra_fanmo
zgitci_frob_sutra_rejgau:
	// se morji: CUR_PATN_SEZVATI(x)	(CUR_PATN_SEZVATI_OFFSET + 4 * x)
	sh2add	t0,	vrc_s0,	zgitci_a4
	sw	judri_s2,	(CUR_PATN_SEZVATI_OFFSET)(t0)
	#undef	judri_s2
zgitci_frob_sutra_fanmo:
	lw	ra,	0(sp)
	lw	s2,	WSIZE(sp)
	lw	s3,	(2 * WSIZE)(sp)
	addi	sp,	sp,	(3 * WSIZE)
	ret
	#undef	SIVNI_A2_JOG_BIT
	#undef	SIVNI_A2_NIBARDA_S
	#undef	SIVNI_A2_NIBARDA_BIT

/*
 * DENPA BIXYGAU PE'A
 *
 * 0xC0000010
 *
 * [nidenpa: 0xXXXXXXXX]
 *
 * [vrici1]
 *
 * [vrici2]
 */
zgitci_frob_c000_denpa:
	li	t0,	0xC0000010
	bne	a0,	t0,	zgitci_frob_deaf_xosc

	// se morji: CUR_DENPA_INST(x)	(CUR_DENPA_INST_OFFSET + 4 * x)
	#define	zt_j_t0	t0
	sh2add	zt_j_t0,	vrc_s0,	zgitci_a4
	sw	a1,	(CUR_DENPA_INST_OFFSET)(zt_j_t0)
	#undef	zt_j_t0

	/* DROP t0 a1 */

	addi	sp,	sp,	-WSIZE
	sw	ra,	(sp)

	// | TODO: .i xu lo su'o co'e cu zmadu fi le ka ce'u mapti
	mv	a5,	a2
	jal	vrici_frob

	lw	ra,	(sp)
	addi	sp,	sp,	WSIZE

	// .i jinvi le du'u la'oi .sw. na jai sarcu kei fo zo'e joi le du'u la'oi .vrici_frob. na jai rinka tu'a la'oi .a3.
	mv	a5,	a3
	j	vrici_frob

/*
 * XOSC BIXYGAU PE'A
 *
 * 0xDEAF0000
 *
 * [0xXXXX][dp: 0xXXXX]
 * ^ .i sa'u rinka lo nu lo me'oi .dp. cu snidu pe'a tu'a la'oi .XOSC.
 *
 * [0xXXX][?: 0bXXX][x1: 0bX][st: 0xXXX]
 * ^ .i sa'u lo me'oi .x1. srana lo du'u xu kau djica lo nu co'e co ni zilsutra
 *   .i sa'u lo me'oi .st. cu mu'oi zoi. FREQ_RANGE .zoi. namcu
 *
 * ?
 */
zgitci_frob_deaf_xosc:
	#define	SIVNI_A2_ST_BIT	0
	#define	SIVNI_A2_ST_S	(3 * 4)
	#define	SIVNI_A2_X1_BIT	1 + 4 * 3
	li	t0,	0xDEAF0000
	bne	a0,	t0,	zgitci_frob_deaf_bixygau

	sh	t0,	CUR_XOSC_SNIDU_OFFSET(vrc_s0)

	bexti	t0,	a2,	SIVNI_A2_X1_BIT	// temp
	beqz	t0,	zgitci_frob_deaf_xosc_fanmo

	// metfo: #define	SIVNI_A2_ST_MASK	0x00000FFF
	//        andi	t1,	a2,	SIVNI_A2_ST_MASK
	BFEXTR(t1, a2, SIVNI_A2_ST_BIT, SIVNI_A2_ST_S)
	li	t0,	XOSC_BASE
	sw	t1,	XOSC_CTRL_OFFSET(t0)
zgitci_frob_deaf_xosc_fanmo:
	ret

/*
 * BIXYGAU PE'A
 * .i zu'edji tu'a lo nu la'oi .BIXYGAU. jai filri'a lo nu basygau pe'a lo zgitci co'e
 *
 * 0xDEAF0001
 *
 * [judriP: 0xXXXXXXX][?: 0bX] [remoi: 0bX][flash: 0bX][idx: 0bX]
 *
 * [zt1: 0xXXXXXXXX]
 *
 * [zt2: 0xXXXXXXXX]
 */
zgitci_frob_deaf_bixygau:
	addi	t0,	t0,	1
	bne	t0,	a0,	zgitci_frob_deaf_setsivni

	#define	judri0_t0	t0
	#define	A1_SIVNI_JUDRIP_BIT	4
	#define	A1_SIVNI_JUDRIP_S	(7 * 4)
	#define	A1_SIVNI_FLASH_BIT	1
	#define	A1_SIVNI_REMOI_BIT	3

	srli	t0,	a1,	A1_SIVNI_JUDRIP_BIT

	// metfo: ga naja co'e gi...
	//        addi	t0,	t0,	0x10000000
	//
	// .i jinvi le du'u lo me'oi .idx. cu jai to'e filri'a tu'a lo barda judri
	// .i ku'i jinvi ga je le du'u lakne fa lo nu pilno lo me'oi .DATA. judri gi le du'u la'e zo'oi .0x10000000. pa moi lo'i me'oi .DATA. judri
	bexti	t1,	a1,	A1_SIVNI_FLASH_BIT
	slli	t1,	t1,	28	// 0x10000000 = (1<<28)
	// | .i jinvi le du'u jai filri'a tu'a lo me'oi .offset. kei joi le du'i baitni li bi fa loi re zgitci co'e
	sh3add	judri0_t0,	t1,	t0

	/* DROP t1 */

	sw	a2,	0(judri0_t0)
	bexti	t1,	a1,	A1_SIVNI_REMOI_BIT
	beqz	t1,	zgitci_frob_deaf_bixygau_fanmo
	sw	a3,	4(judri0_t0)
zgitci_frob_deaf_bixygau_fanmo:
	ret
	#undef	A1_SIVNI_REMOI_BIT
	#undef	A1_SIVNI_FLASH_BIT
	#undef	A1_SIVNI_JUDRIP_S
	#undef	A1_SIVNI_JUDRIP_BIT

/*
 * SET SIVNI
 *
 * 0xDEAF0002
 *
 * [?: 0xXXXXXXX][offset:0bXX][e: 0bXX]
 *
 * [sivni1]
 *
 * [sivni2]
 */
zgitci_frob_deaf_setsivni:
	/* TODO: .i xu ronsa la'oi .SW. */

	addi	t0,	t0,	1
	bne	t0,	a0,	zgitci_frob_slurp

	#define	A1_SIVNI_ENABLE_BIT_0	0
	#define	A1_SIVNI_ENABLE_BIT_1	1
	#define	A1_SIVNI_OFFSET_BIT_0	2
	#define	A1_SIVNI_OFFSET_BIT_1	3

	bexti	t0,	a1,	A1_SIVNI_ENABLE_BIT_0
	beqz	t0,	zgitci_frob_deaf_setsivni_i2
	// se morji: CUR_ZGITCI_SIVNI(x)	(CUR_ZGITCI_SIVNI_OFFSET + 4 * x)
	bexti	t0,	a1,	A1_SIVNI_OFFSET_BIT_0
	sh2add	t0,	vrc_s0,	t0
	sw	a2,	(CUR_ZGITCI_SIVNI_OFFSET)(t0)
zgitci_frob_deaf_setsivni_i2:
	bexti	t0,	a1,	A1_SIVNI_ENABLE_BIT_1
	beqz	t0,	zgitci_frob_deaf_setsivni_fanmo
	// se morji: CUR_ZGITCI_SIVNI(x)	(CUR_ZGITCI_SIVNI_OFFSET + 4 * x)
	bexti	t0,	a1,	A1_SIVNI_OFFSET_BIT_1
	//
	sh2add	t0,	vrc_s0,	t0
	sw	a3,	(CUR_ZGITCI_SIVNI_OFFSET + HSIZE)(t0)	// .i jinvi le du'u filri'a tu'a lo ci moi je lo vo moi
zgitci_frob_deaf_setsivni_fanmo:
	ret

/* SLURP
 *
 * 0xDEAF0003
 *
 * [judri_mem]
 *
 * [temuvdu_judri]
 *
 * [?: 0xXX][dmaIdx: 0xX][nibarda: 0xXXXXX]
 *
 * ?
 */
zgitci_frob_slurp:
	// TODO: .i xu mapti  .i simlu fi vy fe le ka ce'u sampu

	addi	t0,	t0,	1
	bne	t0,	a0,	zgitci_frob_sw

	#define	ram_j_a1	a1
	#define	temuvdu_j_a2	a2

	#define	A2_SIVNI_NIBARDA_BIT	0
	#define	A2_SIVNI_NIBARDA_S	(5 * 4)
	#define	A2_SIVNI_DMA_BIT	(A2_SIVNI_NIBARDA_BIT + A2_SIVNI_NIBARDA_S)
	#define	A2_SIVNI_DMA_S	4

	/*
	 * metfo: t0 = DMA_BASE + 0x40 * DMAIDX
	 *        DROP t2
	 */
	#define	dma_read_j_t0	t0
	#define	dma_idx_t1	t1
	BFEXTR(dma_idx_t1, a3, A2_SIVNI_DMA_BIT, A2_SIVNI_DMA_S)
	li	t0,	DMA_BASE
	// se morji: DMA_CHx_READ_ADDR_OFFSET(x)	0x000 + 0x40 * x
	//           1 << 6 = 0x40
	slli	t1,	dma_idx_t1,	6
	add	dma_read_j_t0,	t0,	t1
	#undef	dma_idx_t1

	/* DROP t1 */

	sw	temuvdu_j_a2,	(dma_read_j_t0)
	#undef	temuvdu_j_a2

	sw	ram_j_a1,	 (DMA_CHx_WRITE_ADDR_OFFSET(0) - DMA_CHx_READ_ADDR_OFFSET(0))(dma_read_j_t0)
	#undef	ram_j_a1

	BFEXTR(t1, a3, A2_SIVNI_NIBARDA_BIT, A2_SIVNI_NIBARDA_S)
	sw	t1,	(DMA_CHx_TRANS_COUNT_OFFSET(0) - DMA_CHx_READ_ADDR_OFFSET(0))(dma_read_j_t0)

	#define	DMA_CTRL_DATA_SIZE_WORD	(0x2 << DMA_CHx_CTRL_TRIG_DATA_SIZE_BIT)
	li	t1,	1 | DMA_CTRL_DATA_SIZE_WORD
	sw	t1,	(DMA_CHx_CTRL_TRIG_OFFSET(0) - DMA_CHx_READ_ADDR_OFFSET(0))(dma_read_j_t0)
	#undef	DMA_CTRL_DATA_SIZE_WORD

	ret
	#undef	A2_SIVNI_NIBARDA_BIT
	#undef	A2_SIVNI_NIBARDA_S
	#undef	A2_SIVNI_DMA_BIT
	#undef	A2_SIVNI_DMA_S

/*
 * SW
 *
 * [0xDEAF0004]
 *
 * [judri]
 *
 * [datni]
 *
 * [vriciDatni]
 */
zgitci_frob_sw:
	addi	t0,	t0,	1
	bne	t0,	a0,	zgitci_frob_sutcmaci

	#define	judri_a1	a1
	#define	datni_a2	a2

	sw	datni_a2,	(judri_a1)

	#undef	judri_a1
	#undef	datni_a2

	// | TODO: ni'o xu mapti fa lo nu co'e ja sruma lo du'u na datnyvau li no
	// .i la .varik. na kanpe lo nu zukte tu'a la'o zoi. zgitci_frob_sw .zoi. va'o tu'a li no
	beqz	a3,	zgitci_frob_sw_post

	mv	a5,	a3
	j	vrici_frob
zgitci_frob_sw_post:
	ret

/* QUICK MATHS
 * .i la .varik. cu jinvi le du'u ko'a goi le cmalu proga cu jai filri'a lo nu sampla lo cnino fi'o te zbasu lo zasti  .i ku'i la .varik. cu kajde fi zo'e joi le su'u vo'a jinvi le du'u ko'a jai filri'a lo ckape  .i ku'i la .varik. cu jinvi le du'u cumki fa lo nu mruli lo dinko ja lo stedu
 *
 * [0xDEAF00004]
 *
 * [?: 0xXXXXX][sectaipe: 0xXXX]
 *
 * [sivni]
 *
 * [nibarda: 0xXX][semuvdu_offset: 0xXXX][temuvdu_offset: 0xXXX]
 * ^ ni'o xu banzuka le ka ce'u mapti tu'a lo barda
 *   .i ji'a...
 *   TODO: .i ma mapti tu'a lo lidne je datni
 */
zgitci_frob_sutcmaci:
	addi	t0,	t0,	1
	bne	t0,	a0,	zgitci_frob_handoff

	/* DROP [at]0 */

	#define	SIVNI_A1_SECTAIPE_BIT	0
	#define	SIVNI_A1_SECTAIPE_S	(4 * 3)
	#define	SIVNI_A3_TEMUVDU_BIT	0
	#define	SIVNI_A3_TEMUVDU_S	(4 * 3)
	#define	SIVNI_A3_SEMUVDU_BIT	(SIVNI_A3_TEMUVDU_BIT + SIVNI_A3_TEMUVDU_S)
	#define	SIVNI_A3_SEMUVDU_S	(4 * 3)
	#define	SIVNI_A3_NIBARDA_BIT	(SIVNI_A3_SEMUVDU_BIT + SIVNI_A3_SEMUVDU_S)
	#define	SIVNI_A3_NIBARDA_S	(4 * 2)

	#define	sectaipe_t0	t0
	#define	SIVNI_SECTAIPE_NILZILCMI	8
	BFEXTR(t0, a1, SIVNI_A1_SECTAIPE_BIT, SIVNI_A1_SECTAIPE_S)
	//
	li	t1,	SIVNI_SECTAIPE_NILZILCMI
	sltu	t1,	t0,	t1
	// | .i jinvi le du'u mapti fa lo nu na'e zukte pe'a
	// va'o lo nu lo namcu na jai .indika
	mul	sectaipe_t0,	t0,	t1

	/* DROP t[1-6] a[5-7] */
.sumji:
	/*
	 * a1.  [sesumji: 0xXXXXX][na se pilno: 0xXXX]
	 *
	 * a2.  [?: 0xXXXX 0bXX][dir: 0bXX][diff: 0bXX][bit_nibarda: 0xX 0bX][slli: 0xX 0bX]
	 */

	#define	sesumjiX_a7	a7
	#define	clip_a5	a5
	#define	SIVNI_A1_SESUMJI_BIT	(4 * 3)
	#define	SIVNI_A1_SESUMJI_S	(4 * 5)
	#define SIVNI_A2_SLLI_BIT	0
	#define SIVNI_A2_SLLI_S	(4 + 1)
	#define	SIVNI_A2_BIT_NIBARDA_BIT	(SIVNI_A2_SLLI_BIT + SIVNI_A2_SLLI_S)
	#define SIVNI_A2_BIT_NIBARDA_S	(4 + 1)
	#define	SIVNI_A2_DIFF_BIT	(SIVNI_A2_BIT_NIBARDA_BIT + SIVNI_A2_BIT_NIBARDA_S)
	#define	SIVNI_A2_DIFF_S	2
	#define	SIVNI_A2_DIRx_BIT(x)	(x + SIVNI_A2_DIFF_BIT + SIVNI_A2_DIFF_S)

	la	t1,	.s_ops
	sh2add	t0,	t1,	sectaipe_t0
	lw	t1,	0(t0)
	//
	la	t0,	.sumji_lupe_op
	sw	t1,	0(t0)
	//
	fence.i

	/* DROP t[01] */

	#define	slli_t0	t0
	andi	slli_t0,	a2,	BITMASKL_I(SIVNI_A2_SLLI_S)

	/*
	 * metfo:	NIBARDA = popcnt	clip_a5
	 *              2 ^ (8 * WSIZE) - NIBARDA = clz	clip_a5
	 */
	#define	bit_nibarda_a5	a5
	BFEXTR(bit_nibarda_a5, a2, SIVNI_A2_BIT_NIBARDA_BIT, SIVNI_A2_BIT_NIBARDA_S)
	addi	a5,	bit_nibarda_a5,	1	// .i mapti tu'a li no
	bset	a5,	x0,	a5
	addi	a5,	a5,	-1	// ^00...1$
	sll	clip_a5,	a5,	slli_t0
	#undef bit_nibarda_a5

	srli	a7,	a1,	SIVNI_A1_SESUMJI_BIT
	sll	sesumjiX_a7,	a7,	slli_t0
	#undef slli_t0

	/* DROP t0 a1 */

	#define	vrcX_a0	a0
	sh2add	vrcX_a0,	vrc_s0,	zgitci_a4

	/* DROP a4 */

	#define	judri_t4	t4
	#define	sezvati_t5	t5
	#define	cur_j_a1	a1
	lw	judri_t4,	(CUR_PATN_JUDRI_OFFSET)(vrcX_a0)
	lw	sezvati_t5,	(CUR_PATN_SEZVATI_OFFSET)(vrcX_a0)
	add	cur_j_a1,	judri_t4,	sezvati_t5
	#undef	vrcX_a0
	#undef	judri_t4
	#undef	sezvati_t5
	// ^ TODO: .i xu frili cumki fa tu'a lo nu lo su'o co'e cu bitmu le me'oi .lw. pagbu je le me'oi .add. pagbu
	//         .i xu frili fa tu'a zoi zoi. srli	a3,	a3,	SIVNI_A3_NIBARDA_BIT .zoi.

	/* DROP a0 t[245] */

	#define	SIVNI_KANJI_DJ(destR,piljiR,offsetR,muvdu_bit,muvdu_s,dir_bit) \
		BFEXTR(offsetR, a3, muvdu_bit, muvdu_s);\
		\
		bexti	piljiR,	a2,	dir_bit;\
		slli	piljiR,	piljiR,	3;\
		addi	piljiR,	piljiR,	-4;	/* .du li vo ja li ni'u vo */ \
		mul	offsetR,	offsetR,	piljiR;\
		add	destR,	cur_j_a1,	offsetR

	#define	lwd_j_a0	a0
	#define	swd_j_a1	a1

	SIVNI_KANJI_DJ(lwd_j_a0, t2, t4, SIVNI_A3_TEMUVDU_BIT, SIVNI_A3_TEMUVDU_S, SIVNI_A2_DIRx_BIT(0))
	SIVNI_KANJI_DJ(swd_j_a1, t2, t4, SIVNI_A3_SEMUVDU_BIT, SIVNI_A3_SEMUVDU_S, SIVNI_A2_DIRx_BIT(1))

	#undef	SIVNI_A2_DIRx_BIT
	#undef	SIVNI_KANJI_DJ
	#undef	cur_j_a1

	/* DROP t[0-6] */

	#define	offset_t2	t2
	BFEXTR(t2, a2, SIVNI_A2_DIFF_BIT, SIVNI_A2_DIFF_S)
	addi	offset_t2,	t2,	2	// lw align	// TODO: .i xu mapti fa la'oi .addi. jenai la'oi .slli.

	#define	max_a3	a3
	// | .i romoi  .i jinvi le du'u zo'e ja la'oi .andi. na jai sarcu
	srli	a3,	a3,	SIVNI_A3_NIBARDA_BIT
	sll	a3,	a3,	offset_t2
	//
	add	max_a3,	lwd_j_a0,	a3

	#define	diff_a4	a4
	bset	diff_a4,	x0,	offset_t2
	#undef	offset_t2

	/* DROP t[0-6] */
.sumji_lupe:
	lw	t0,	0(lwd_j_a0)

	add	lwd_j_a0,	lwd_j_a0,	diff_a4	// Hy2gMlny.  lw opt

.sumji_lupe_op:
	.option norvc
	add	t1,	t0,	sesumjiX_a7
	.option rvc
	and	t1,	t1,	clip_a5
	andn	t0,	t0,	clip_a5
	or	t0,	t0,	t1
	//
	sw	t0,	0(swd_j_a1)

	// add	lwd_j_a0,	lwd_j_a0,	diff_a4	// mv Hy2gMlny
	add	swd_j_a1,	swd_j_a1,	diff_a4

	blt	lwd_j_a0,	max_a3,	.sumji_lupe

	#undef	diff_a4
	#undef	max_a3
	#undef	lwd_j_a0
	#undef	swd_j_a1

	/* DROP t[0-6] a[0-7] */

	ret
.s_ops:
	#define	SIVNI_SOPS_X3(op)	op	t1,	t0,	sesumjiX_a7
	#define	SIVNI_SOPS_X2(op)	op	t1,	sesumjiX_a7
	.option norvc
	nop	// 0
	SIVNI_SOPS_X3(add)
	SIVNI_SOPS_X3(sub)
	SIVNI_SOPS_X3(mul)
	SIVNI_SOPS_X3(div)
	SIVNI_SOPS_X3(rem)
	SIVNI_SOPS_X2(mv)
	SIVNI_SOPS_X3(xor)
	.option rvc
	#undef	SIVNI_SOPS_X3
	#undef	SIVNI_SOPS_X2
	#undef	sesumjiX_a7

/*
 * LE RE MOI BE LE'I BIXYGAU PE'A FANCU
 * .i zu'edji tu'a lo nu la'oi .BIXYGAU. jai filri'a lo nu basygau pe'a lo zgitci co'e
 * .i ji'a na pilno  .i krinu la'e di'u fa zo'e joi le su'u jinvi le du'u mapti lo su'o co'e jenai ku'i cu jai sarcu
 * .i la .varik. cu jinvi le du'u filri'a fa tu'a la'oi .07666161de31f8ecad0550eb9e6de32d36f00076.
 *
 * 0xDEAF0005
 *
 * [judriP: 0xXXXXXXX][?: 0bXX][flash: 0bX][idx: 0bX]
 *
 * [zt1: 0xXXXXXXXX]
 *
 * [vrc: 0xXXXXXXXX]
 */

/* HANDOFF
 * .i la .varik. cu jinvi le du'u cumki fa lo nu mapti lo co'e ja mutce be lo ka ce'u pluja
 *
 * 0xDEAF0006
 *
 * [sivni]
 *
 * [sivni]
 *
 * [judri1]
 *
 */
zgitci_frob_handoff:
	addi	t0,	t0,	2
	bne	t0,	a0,	zgitci_frob_dma_sync

	addi	sp,	sp,	-WSIZE
	sw	ra,	0(sp)

	jalr	a3

	lw	ra,	0(sp)
	addi	sp,	sp,	WSIZE

	ret

/* DMA SYNC
 * ni'o la .varik. cu zu'edji tu'a lo nu ko'a goi la'oi .zgitci_frob_dma_sync. jai filri'a tu'a lo me'oi .DMA. co'e
 * .i ku'i la .varik. cu jinvi le du'u jitfa fa le du'u ko'a mapti lo ro me'oi .bit. pe lo me'oi .DMA. minji
 * .i le re ze moi be lo mu'oi zoi. DMA_CHx_TRANS_COUNT .zoi. cu mupli le ka la .varik. cu jinvi le du'u na ko'a jai rinka tu'a ce'u
 *
 * 0xDEAF0006
 *
 * [judri co tcidu]
 *
 * [judri co rejgau pe'a]
 *
 * [trans_count: 0xXXXXXX][dma_idx: 0xX][data_size: 0bXX][trcnt_mode: 0bXX]
 */
zgitci_frob_dma_sync:
	addi	t0,	t0,	1
	bne	t0,	a0,	zgitci_frob_nope

	/* DROP t0 a0 */

	#define	SIVNI_A3_TRCNT_MODE_BIT	0
	#define	SIVNI_A3_TRCNT_MODE_S	2
	#define	SIVNI_A3_DATA_SIZE_BIT	(SIVNI_A3_TRCNT_MODE_BIT + SIVNI_A3_TRCNT_MODE_S)
	#define	SIVNI_A3_DATA_SIZE_S	2
	#define	SIVNI_A3_DMA_IDX_BIT	(SIVNI_A3_DATA_SIZE_BIT + SIVNI_A3_DATA_SIZE_S)
	#define	SIVNI_A3_DMA_IDX_S	4
	#define	SIVNI_A3_TRANS_COUNT_BIT	(SIVNI_A3_DMA_IDX_BIT + SIVNI_A3_DMA_IDX_S)
	#define	SIVNI_A3_TRANS_COUNT_S	(6 * 4)
	#define	tcidu_j_a1	a1
	#define	ciska_j_a2	a2

	#define	dma_read_addr_j_a0	a0
	// se morji: DMA_CHx_READ_ADDR_OFFSET(x)   0x000 + 0x40 * x
	li	t0,	DMA_BASE
	BFEXTR(t1, a3, SIVNI_A3_DMA_IDX_BIT, SIVNI_A3_DMA_IDX_S)
	slli	t1,	t1,	6	// 0x40 = 64 = (2 ^ 6)
	add	dma_read_addr_j_a0,	t0,	t1
	/* DROP t[01] */

	#define	WOFF(F)	(F(0) - DMA_CHx_READ_ADDR_OFFSET(0))(dma_read_addr_j_a0)

.read_addr:
	sw	tcidu_j_a1,	0x000(dma_read_addr_j_a0)
	#undef	tcidu_j_a1

	/* DROP a1 */
.write_addr:
	sw	ciska_j_a2,	WOFF(DMA_CHx_WRITE_ADDR_OFFSET)
	#undef	ciska_j_a2

	/* DROP a2 */
.trans_count:
	#define	trans_count_out_a1	a1

	/*
	 * metfo: #define	B	a3 & (BITMASKL_I(TRCNT_MODE_S))
	 *        trans_count_out_a1 = ((B == 0x2) ? 0xF : B) << 28
	 */
	#define	trcnt_mode_t0	t0
	andi	t0,	a3,	BITMASKL_I(SIVNI_A3_TRCNT_MODE_S)
	addi	t1,	x0,	0x2
	bge	t0,	t1,	.trans_count_post_0xF
	/* DROP t1 */
	addi	trcnt_mode_t0,	x0,	0xF
.p2align 2	// p300 DS
.trans_count_post_0xF:
	slli	trans_count_out_a1,	trcnt_mode_t0,	DMA_CHx_TRANS_COUNT_MODE_BIT
	#undef	trcnt_mode_t0
	/* DROP t0 */

	#define	trans_count_t0	t0
	srli	trans_count_t0,	a3,	SIVNI_A3_TRANS_COUNT_BIT
	or	trans_count_out_a1,	trans_count_out_a1,	trans_count_t0
	#undef	trans_count_t0
	/* DROP t0 */

	sw	trans_count_out_a1,	WOFF(DMA_CHx_TRANS_COUNT_OFFSET)
	#undef	trans_count_out_a1

	/* DROP a1 */
.ctrl_trig:
	#if	SIVNI_A3_DATA_SIZE_BIT != 2
		srli	t0,	a3,	SIVNI_A3_DATA_SIZE_BIT - 2
	#endif
	andi	t0,	t0,	(BITMASKL_I(SIVNI_A3_DATA_SIZE_S)) << SIVNI_A3_DATA_SIZE_BIT
	ori	t0,	t0,	(1 << DMA_CHx_CTRL_TRIG_EN_BIT)
	sw	t0,	WOFF(DMA_CHx_CTRL_TRIG_OFFSET)
	#undef	WOFF
	#undef	dma_read_addr_j_a0	// .i jinvi le du'u pagbu le velcki be la'oi .WOFF.
	/* DROP t0 */

	ret

/*
 * NOPE.AVI
 */
zgitci_frob_nope:
	ret

/*
 * VRICI
 * .i pilno lo me'oi .a5... tu'a lo vrici  .i go'i
 * .i sa'u nai ru'e la .varik. cu jinvi le du'u la'o zoi. vrici_frob .zoi. jai filri'a lo nu lo baitni be li vo cu jai rinka lo vrici noi mupli tu'a ke'a fa lo nu .akti fa lo me'oi .SIO. co'e
 *
 * [jaisteci: 0xXXXXXX][klesi: 0xFF]
 *
 * DROP t[0-7] a5
 */
vrici_frob:
	#define	SIVNI_A5_KLESI_BIT	0
	#define	SIVNI_A5_KLESI_S	(2 * 4)
	#define	SIVNI_A5_DATNI_BIT	SIVNI_A5_KLESI_S + SIVNI_A5_KLESI_BIT
	#define	SIVNI_NILZILCMI	9

	#define	klesi_t0	t0
	andi	klesi_t0,	a5,	BITMASKL_I(SIVNI_A5_KLESI_S)
	li	t1,	SIVNI_NILZILCMI
	bgt	klesi_t0,	t1,	vrici_frob_dispatch	// fanmo; ret

	#undef	SIVNI_NILZILCMI

	/* DROP t1 */

vrici_frob_dispatch_pre:
	#define	datni_a5	a5
	srli	datni_a5,	a5,	SIVNI_A5_DATNI_BIT
	#undef	SIVNI_A5_KLESI_S

	// TODO: .i xu mapti fa lo me'oi .j. co'e  .i la .varik. cu milxe le ka ce'u senpi
	la	t1,	vrici_frob_dispatch_pre
	sh1add	t1,	t1,	klesi_t0
	c.jr	t1
	#undef	klesi_t0
vrici_frob_dispatch:
	/* DROP t1 */

	ret	// 0
	c.j	vrici_frob_denpa
	c.j	vrici_frob_j
	c.j	vrici_frob_0
	c.j	vrici_frob_jog
	c.j	vrici_frob_sivni
	c.j	vrici_frob_denpaV
	c.j	vrici_frob_denpaWfi
	c.j	vrici_frob_sio
	c.j	vrici_frob_fnset
vrici_frob_denpa:
	#define	denpa_j_t0	t0
	// se morji: CUR_DENPA_INST(x)	(CUR_DENPA_INST_OFFSET + 4 * x)
	sh2add	denpa_j_t0,	vrc_s0,	zgitci_a4

	sw	datni_a5,	(CUR_DENPA_INST_OFFSET)(denpa_j_t0)
	#undef	denpa_j_t0

	ret
vrici_frob_j:
	// se morji: CUR_PATN_SEZVATI(x)	(CUR_PATN_SEZVATI_OFFSET + 4 * x)
	sh2add	t0,	vrc_s0,	zgitci_a4

	// .i xu cadga fa tu'a lo me'oi .slli. co'e
	sw	datni_a5,	(CUR_PATN_SEZVATI_OFFSET)(t0)

	ret

/*
 * RUB ONE OUT
 *
 * metfo: sw	x0,	(SEZVATI + JUDRI + (a5 << 2))
 */
vrici_frob_0:
	#define	sezvati_t0	t0
	#define	judri_t1	t1
	sh2add	t0,	vrc_s0,	zgitci_a4	// .i filri'a lo nu facki lo du'u ma kau srana lo zgtici je cu namcu

	lw	judri_t1,	(CUR_PATN_JUDRI_OFFSET)(t0)
	lw	sezvati_t0,	(CUR_PATN_SEZVATI_OFFSET)(t0)

	sh2add	judri_t1,	judri_t1,	datni_a5
	add	t0,	sezvati_t0,	judri_t1

	sw	x0,	(t0)

	ret
	#undef	judri_t1
	#undef	sezvati_t0
/* | [0x00][sign: 0bX] [rJudri: 0bXXX 0xXXXXX] */
/*
 * metfo: sw	((SEZVATI) + ((sign << 2) - 1) * rJudri),	(SEZVATI)
 */
vrici_frob_jog:
	#define	SIVNI_A5_RJUDRI_S	(3 + 5 * 4)
	#define	SIVNI_SIGN_BIT	SIVNI_A5_RJUDRI_S
	#define	ztx_j_t0	t0
	sh2add	ztx_j_t0,	vrc_s0,	zgitci_a4

	// .i la .varik. cu jinvi le du'u frili cumki fa lo nu muvgau pe'a fi le me'oi .sw. pagbu
	// .i ku'i la .varik. cu jinvi lo nu bitmu cu zmadu fi le ka frili fa lo nu sutra jimpe fi ce'u
	#define	sign_t1	t1
	bexti	sign_t1,	datni_a5,	SIVNI_SIGN_BIT
	bclri	datni_a5,	datni_a5,	SIVNI_SIGN_BIT
	#undef	SIVNI_SIGN_BIT

	/*
	 * metfo: swi	SEZVATI (+/-) datni_a5,	(SEZVATI_J)
	 */
	#define	sezvati_t2	t2
	lw	sezvati_t2,	(CUR_PATN_SEZVATI_OFFSET)(ztx_j_t0)
	slli	t1,	sign_t1,	1
	addi	t1,	t1,	-1
	mul	t1,	datni_a5,	t1	// s/add/sub/?
	/* DROP a5 */
	sh2add	sezvati_t2,	sezvati_t2,	t1
	sw	sezvati_t2,	(CUR_PATN_SEZVATI_OFFSET)(ztx_j_t0)
	#undef	sezvati_t2
	#undef	sign_t1

	ret
	#undef	SIVNI_A5_RJUDRI_S
	#undef	ztx_j_t0
// | TODO: .i xu mapti
vrici_frob_sivni:
	// se morji: CUR_ZGITCI_SIVNI(x)	(CUR_ZGITCI_SIVNI_OFFSET + 4 * x)
	sh2add	t0,	vrc_s0,	zgitci_a4
	sw	datni_a5,	(CUR_ZGITCI_SIVNI_OFFSET)(t0)
	ret
/* | [0x00][idx: 0bXX][datni: 0bXX + 0xXXXXX] */
vrici_frob_denpaV:
	#define	SIVNI_DATNI_B	0
	#define	SIVNI_DATNI_S	(2 + 5 * 4)
	#define	SIVNI_IDX_BIT_0	(SIVNI_DATNI_S + SIVNI_DATNI_B)
	#define	SIVNI_IDX_BIT_1	(1 + SIVNI_IDX_BIT_0)
	#define	zt_idx_t0	t0
	srli	zt_idx_t0,	datni_a5,	SIVNI_IDX_BIT_0
	bclri	datni_a5,	datni_a5,	SIVNI_IDX_BIT_1
	bclri	datni_a5,	datni_a5,	SIVNI_IDX_BIT_0

	// se morji: CUR_DENPA_INST(x)	(CUR_DENPA_INST_OFFSET + WSIZE * x)
	//           DEFINE	4
	//           4 = 2 ^ 2
	#define	denpa_j_t0	t0
	sh2add	denpa_j_t0,	vrc_s0,	zt_idx_t0

	sw	datni_a5,	(CUR_DENPA_INST_OFFSET)(denpa_j_t0)

	#undef	zt_idx_t0

	ret
	#undef	SIVNI_IDX_BIT_1
	#undef	SIVNI_IDX_BIT_0
	#undef	SIVNI_DATNI_S
	#undef	SIVNI_DATNI_B
/* ni'o la'o zoi. vrici_frob_denpaWfi .zoi. jai rinka lo nu denpa tu'a lo me'oi .interrupt. kei fo lo su'u rapli zukte pe'a la'o zoi. main_lupe .zoi. */
vrici_frob_denpaWfi:
	li	t1,	INS_C_NOP
	la	t0,	main_lupe_reset_denpa
	sh	t1,	0(t0)
	fence.i
	ret
/* [0x00][0xXXXX][0bX][init: 0bX][val: 0bX][pin: 0bXXXXX] */
/*
 * .i sa'u la'o zoi. vrici_frob_sio .zoi. jai rinka ga ce'o...
 *
 *	* ga jonai ga je la'oi .init. du li pa gi lo nu tolsti tu'a le me'oi .SIO. co'e be ko'a goi lo meirmoi be la'oi .pin. bei fo lo'i me'oi .GPIO. pagbu gi zi'o gi
 *	* lo nu pe'a cusku fi lo me'oi .SIO. minji fe lo se du'u djica lo nu ko'a co'e ja du la'oi .val.
 */
vrici_frob_sio:
	#define	SIVNI_VALUE_BIT	5
	#define	SIVNI_INIT_BIT	(1 + SIVNI_VALUE_BIT)
	#define	SIVNI_A5_PIN_BIT	0
	#define	SIVNI_A5_PIN_S	5
	#define	temp_t2	t2

	#define	pin_t0	t0
	#define	sio_j_t1	t1
	#define	pinmask_t3	t3
	andi	pin_t0,	a5,	BITMASKL_I(SIVNI_A5_PIN_S)
	li	sio_j_t1,	SIO_BASE
	bset	pinmask_t3,	x0,	pin_t0

	bexti	temp_t2,	a5,	SIVNI_INIT_BIT
	beqz	temp_t2,	vrici_frob_sio_post_init

	/* DROP t2 */

	// TODO: .i xu banuzka

	/*
	 * metfo:	swi	5,	IO_BANK0_GPIOx_CTRL(pin_t0)
	 */
	#define	gpio_j_t2	t2
	// se morji:	IO_BANK0_GPIOx_CTRL(x)	0x004 + 0x008 * x
	li	t2,	IO_BANK0_BASE
	sh3add	gpio_j_t2,	t2,	pin_t0	// 8 = 1<<3
	li	t5,	IO_BANK0_GPIO_CTRL_FUNCSEL_SIO_0
	sw	t5,	(IO_BANK0_GPIOx_CTRL(0))(gpio_j_t2)
	#undef	gpio_j_t2
	#undef	pin_t0

	/* DROP t[025] */

	sw	pinmask_t3,	GPIO_OE_SET_OFFSET(sio_j_t1)
vrici_frob_sio_post_init:
	/* DROP t[02456] */

	#define	isClr_t2	t2
	bexti	t2,	a5,	SIVNI_VALUE_BIT
	xori	isClr_t2,	t2,	1
	sh3add	sio_j_t1,	sio_j_t1,	isClr_t2	// 8 = GPIO_OUT_CLR_OFFSET - GPIO_OUT_SET_OFFSET
	#undef	isClr_t2

	sw	pinmask_t3,	GPIO_OUT_SET_OFFSET(sio_j_t1)

	#undef	sio_j_t1
	#undef	temp_t2
	#undef	pinmask_t3

	ret
	#undef	SIVNI_A5_PIN_S
	#undef	SIVNI_A5_PIN_BIT
	#undef	SIVNI_INIT_BIT
	#undef	SIVNI_VALUE_BIT
/* [0xXX][?: 0bXX][fn1: 0xX 0bX][pin1: 0xX 0bX][rel: 0bX][fn: 0xX 0bX][pin: 0xX 0bX] */
vrici_frob_fnset:
	#define	SIVNI_A5_PINx_BIT(x)	0 + (11 * x)
	#define	SIVNI_A5_PIN_S	(1 + 4)
	#define	SIVNI_A5_FNx_BIT(x)	(SIVNI_A5_PINx_BIT(0) + SIVNI_A5_PIN_S) + (11 * x)
	#define	SIVNI_A5_FN_S	(1 + 4)
	#define	SIVNI_A5_REL_BIT	(SIVNI_A5_FNx_BIT(0) + SIVNI_A5_FN_S)

	#define	io_base_t2	t2
	#define	ctrl_j_t0	t0
	#define	pin_t1	t1
	li	io_base_t2,	IO_BANK0_BASE
	// .i zukte tu'a la'oi .t2. lu'u jenai tu'a la'oi .t0. ki'u zo'e joi le su'u lo su'o nu zukte tu'a la'oi .0. cu jai rinka lo nu zi'o bixygau pe'a la'oi .a5. ce'o cu rapli zukte pe'a la'oi .0.
0:
	andi	pin_t1,	a5,	BITMASKL_I(SIVNI_A5_PIN_S)
	sh3add	ctrl_j_t0,	io_base_t2,	pin_t1
	#undef	pin_t1

	/* DROP t1 */
vrici_frob_fnset_ciksi:
	BFEXTR(t1, a5, SIVNI_A5_FNx_BIT(0), SIVNI_A5_FN_S)
	sb	t1,	(IO_BANK0_GPIOx_CTRL(0) + (IO_BANK0_GPIO_CTRL_FUNCSEL_BIT >> 2))(ctrl_j_t0)	// se morji:	IO_BANK0_GPIOx_CTRL(x)	0x004 + 0x008 * x
	// ^ .i zukte tu'a la'oi .sb. ki'u zo'e joi le su'u jinvi fo tu'a le xa pa pa moi be lo'i pelji pe le velcki fe le du'u li vo cu bitni je le du'u pa moi lo'i pagbu be lo me'oi .CTRL. namcu
	// .i ji'a la .varik. cu jinvi le du'u ternupcpe tu'a le srana je ke bitni jenai ke srana be lo me'oi .FUNCSEL.
	// .i la .varik. cu jinvi le du'u zo'oi .sb. mapti
	//
	// .i ji'a zukte tu'a zoi zoi >> 2 .zoi. ni'i zo'e joi le su'u batni
	#undef	ctrl_j_t0

	/* DROP t[01] */
vrici_frob_fnset_rapliP:
	bexti	t0,	a5,	SIVNI_A5_REL_BIT
	beqz	t0,	vrici_frob_fnset_fanmo	// TODO: .i xu la'oi .8af940e813a6a924f061a0e72ea5f5ea809358a5. mapti

	/* DROP t0 */

	srli	a5,	a5,	SIVNI_A5_PINx_BIT(1)
	j	0b
vrici_frob_fnset_fanmo:
	/* DROP t2 */
	ret

	#undef	SIVNI_A5_FN_S
	#undef	SIVNI_A5_FNx_BIT
	#undef	SIVNI_A5_PIN_S
	#undef	SIVNI_A5_PINx_BIT
	#undef	SIVNI_A5_REL_BIT

#undef	zgitci_a4
