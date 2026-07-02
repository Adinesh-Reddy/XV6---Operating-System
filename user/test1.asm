
user/_test1:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <all_non_negative>:
#include "user/user.h"


static int
all_non_negative(const struct vmstats *s)
{
   0:	1141                	addi	sp,sp,-16
   2:	e422                	sd	s0,8(sp)
   4:	0800                	addi	s0,sp,16
  return s->page_faults >= 0 &&
         s->pages_evicted >= 0 &&
         s->pages_swapped_in >= 0 &&
         s->pages_swapped_out >= 0 &&
   6:	4118                	lw	a4,0(a0)
   8:	02074363          	bltz	a4,2e <all_non_negative+0x2e>
   c:	87aa                	mv	a5,a0
  return s->page_faults >= 0 &&
   e:	4158                	lw	a4,4(a0)
         s->pages_swapped_out >= 0 &&
  10:	4501                	li	a0,0
  return s->page_faults >= 0 &&
  12:	00074f63          	bltz	a4,30 <all_non_negative+0x30>
         s->pages_evicted >= 0 &&
  16:	4798                	lw	a4,8(a5)
  18:	00074c63          	bltz	a4,30 <all_non_negative+0x30>
         s->pages_swapped_in >= 0 &&
  1c:	47d8                	lw	a4,12(a5)
  1e:	00074963          	bltz	a4,30 <all_non_negative+0x30>
         s->pages_swapped_out >= 0 &&
  22:	4b88                	lw	a0,16(a5)
  24:	fff54513          	not	a0,a0
  28:	01f5551b          	srliw	a0,a0,0x1f
  2c:	a011                	j	30 <all_non_negative+0x30>
  2e:	4501                	li	a0,0
         s->resident_pages >= 0;
}
  30:	6422                	ld	s0,8(sp)
  32:	0141                	addi	sp,sp,16
  34:	8082                	ret

0000000000000036 <main>:
// main
// ============================================================

int
main(void)
{
  36:	7175                	addi	sp,sp,-144
  38:	e506                	sd	ra,136(sp)
  3a:	e122                	sd	s0,128(sp)
  3c:	fca6                	sd	s1,120(sp)
  3e:	f8ca                	sd	s2,112(sp)
  40:	f4ce                	sd	s3,104(sp)
  42:	f0d2                	sd	s4,96(sp)
  44:	ecd6                	sd	s5,88(sp)
  46:	e8da                	sd	s6,80(sp)
  48:	e4de                	sd	s7,72(sp)
  4a:	0900                	addi	s0,sp,144
  printf("==============================\n");
  4c:	00001517          	auipc	a0,0x1
  50:	dc450513          	addi	a0,a0,-572 # e10 <malloc+0x102>
  54:	407000ef          	jal	c5a <printf>
  printf("PA4_A: vmstats syscall tests\n");
  58:	00001517          	auipc	a0,0x1
  5c:	dd850513          	addi	a0,a0,-552 # e30 <malloc+0x122>
  60:	3fb000ef          	jal	c5a <printf>
  printf("==============================\n\n");
  64:	00001517          	auipc	a0,0x1
  68:	dec50513          	addi	a0,a0,-532 # e50 <malloc+0x142>
  6c:	3ef000ef          	jal	c5a <printf>

  printf("--- PA4_1: getvmstats basic ---\n");
  70:	00001517          	auipc	a0,0x1
  74:	e0850513          	addi	a0,a0,-504 # e78 <malloc+0x16a>
  78:	3e3000ef          	jal	c5a <printf>
  struct vmstats before = {0};
  7c:	f6043823          	sd	zero,-144(s0)
  80:	f6043c23          	sd	zero,-136(s0)
  84:	f8043023          	sd	zero,-128(s0)
  88:	f8043423          	sd	zero,-120(s0)
  struct vmstats after = {0};
  8c:	f8043823          	sd	zero,-112(s0)
  90:	f8043c23          	sd	zero,-104(s0)
  94:	fa043023          	sd	zero,-96(s0)
  98:	fa043423          	sd	zero,-88(s0)
  int pid = getpid();
  9c:	7b2000ef          	jal	84e <getpid>
  a0:	84aa                	mv	s1,a0
  rc = getvmstats(pid, &before);
  a2:	f7040593          	addi	a1,s0,-144
  a6:	009000ef          	jal	8ae <getvmstats>
  if (rc != 0)
  aa:	e55d                	bnez	a0,158 <main+0x122>
  if (!all_non_negative(&before))
  ac:	f7040513          	addi	a0,s0,-144
  b0:	f51ff0ef          	jal	0 <all_non_negative>
  b4:	c955                	beqz	a0,168 <main+0x132>
  char *base = sbrk(2 * 4096);
  b6:	6509                	lui	a0,0x2
  b8:	6e2000ef          	jal	79a <sbrk>
  if (base == (char *)-1)
  bc:	57fd                	li	a5,-1
  be:	10f50f63          	beq	a0,a5,1dc <main+0x1a6>
  base[0] = 'x';
  c2:	07800793          	li	a5,120
  c6:	00f50023          	sb	a5,0(a0) # 2000 <freep>
  base[4096] = 'y';
  ca:	6785                	lui	a5,0x1
  cc:	97aa                	add	a5,a5,a0
  ce:	07900713          	li	a4,121
  d2:	00e78023          	sb	a4,0(a5) # 1000 <malloc+0x2f2>
  rc = getvmstats(pid, &after);
  d6:	f9040593          	addi	a1,s0,-112
  da:	8526                	mv	a0,s1
  dc:	7d2000ef          	jal	8ae <getvmstats>
  if (rc != 0)
  e0:	10051563          	bnez	a0,1ea <main+0x1b4>
  if (!all_non_negative(&after))
  e4:	f9040513          	addi	a0,s0,-112
  e8:	f19ff0ef          	jal	0 <all_non_negative>
  ec:	10050763          	beqz	a0,1fa <main+0x1c4>
  if (after.page_faults < before.page_faults)
  f0:	f9042603          	lw	a2,-112(s0)
  f4:	f7042583          	lw	a1,-144(s0)
  f8:	10b64863          	blt	a2,a1,208 <main+0x1d2>
  if (getvmstats(-1, &after) >= 0)
  fc:	f9040593          	addi	a1,s0,-112
 100:	557d                	li	a0,-1
 102:	7ac000ef          	jal	8ae <getvmstats>
 106:	10055863          	bgez	a0,216 <main+0x1e0>
  printf("PASS: getvmstats works\n");
 10a:	00001517          	auipc	a0,0x1
 10e:	ea650513          	addi	a0,a0,-346 # fb0 <malloc+0x2a2>
 112:	349000ef          	jal	c5a <printf>
  printf("before: pf=%d ev=%d in=%d out=%d res=%d\n",
 116:	f8042783          	lw	a5,-128(s0)
 11a:	f7c42703          	lw	a4,-132(s0)
 11e:	f7842683          	lw	a3,-136(s0)
 122:	f7442603          	lw	a2,-140(s0)
 126:	f7042583          	lw	a1,-144(s0)
 12a:	00001517          	auipc	a0,0x1
 12e:	e9e50513          	addi	a0,a0,-354 # fc8 <malloc+0x2ba>
 132:	329000ef          	jal	c5a <printf>
  printf("after : pf=%d ev=%d in=%d out=%d res=%d\n",
 136:	fa042783          	lw	a5,-96(s0)
 13a:	f9c42703          	lw	a4,-100(s0)
 13e:	f9842683          	lw	a3,-104(s0)
 142:	f9442603          	lw	a2,-108(s0)
 146:	f9042583          	lw	a1,-112(s0)
 14a:	00001517          	auipc	a0,0x1
 14e:	eae50513          	addi	a0,a0,-338 # ff8 <malloc+0x2ea>
 152:	309000ef          	jal	c5a <printf>
 156:	a839                	j	174 <main+0x13e>
    printf("FAIL: getvmstats(self) returned %d\n", rc);
 158:	85aa                	mv	a1,a0
 15a:	00001517          	auipc	a0,0x1
 15e:	d4650513          	addi	a0,a0,-698 # ea0 <malloc+0x192>
 162:	2f9000ef          	jal	c5a <printf>
    return;
 166:	a039                	j	174 <main+0x13e>
    printf("FAIL: negative counter in initial stats\n");
 168:	00001517          	auipc	a0,0x1
 16c:	d6050513          	addi	a0,a0,-672 # ec8 <malloc+0x1ba>
 170:	2eb000ef          	jal	c5a <printf>
  test_pa4_1();

  printf("\n--- PA4_2: basic page fault ---\n");
 174:	00001517          	auipc	a0,0x1
 178:	eb450513          	addi	a0,a0,-332 # 1028 <malloc+0x31a>
 17c:	2df000ef          	jal	c5a <printf>
    int pid = getpid();
 180:	6ce000ef          	jal	84e <getpid>
 184:	89aa                	mv	s3,a0
    printf("=== test_basic_pf: Basic Page Fault Test ===\n");
 186:	00001517          	auipc	a0,0x1
 18a:	eca50513          	addi	a0,a0,-310 # 1050 <malloc+0x342>
 18e:	2cd000ef          	jal	c5a <printf>
    printf("PID: %d\n", pid);
 192:	85ce                	mv	a1,s3
 194:	00001517          	auipc	a0,0x1
 198:	eec50513          	addi	a0,a0,-276 # 1080 <malloc+0x372>
 19c:	2bf000ef          	jal	c5a <printf>
    char *mem = sbrk(NUM_PAGES_2 * PAGE_SIZE_2);
 1a0:	00040537          	lui	a0,0x40
 1a4:	5f6000ef          	jal	79a <sbrk>
    if (mem == (char *)-1) {
 1a8:	55fd                	li	a1,-1
 1aa:	892a                	mv	s2,a0
 1ac:	872a                	mv	a4,a0
 1ae:	4785                	li	a5,1
    for (int i = 0; i < NUM_PAGES_2; i++) {
 1b0:	6605                	lui	a2,0x1
 1b2:	04100693          	li	a3,65
    if (mem == (char *)-1) {
 1b6:	06b50763          	beq	a0,a1,224 <main+0x1ee>
        mem[i * PAGE_SIZE_2] = (char)(i + 1);
 1ba:	00f70023          	sb	a5,0(a4)
    for (int i = 0; i < NUM_PAGES_2; i++) {
 1be:	0785                	addi	a5,a5,1
 1c0:	9732                	add	a4,a4,a2
 1c2:	fed79ce3          	bne	a5,a3,1ba <main+0x184>
    int ok = 1;
 1c6:	4685                	li	a3,1
    for (int i = 0; i < NUM_PAGES_2; i++) {
 1c8:	4481                	li	s1,0
            printf("FAIL: data mismatch at page %d\n", i);
 1ca:	00001b97          	auipc	s7,0x1
 1ce:	ec6b8b93          	addi	s7,s7,-314 # 1090 <malloc+0x382>
            ok = 0;
 1d2:	4b01                	li	s6,0
    for (int i = 0; i < NUM_PAGES_2; i++) {
 1d4:	6a85                	lui	s5,0x1
 1d6:	04000a13          	li	s4,64
 1da:	a085                	j	23a <main+0x204>
    printf("FAIL: sbrk failed\n");
 1dc:	00001517          	auipc	a0,0x1
 1e0:	d1c50513          	addi	a0,a0,-740 # ef8 <malloc+0x1ea>
 1e4:	277000ef          	jal	c5a <printf>
    return;
 1e8:	b771                	j	174 <main+0x13e>
    printf("FAIL: getvmstats(after touch) returned %d\n", rc);
 1ea:	85aa                	mv	a1,a0
 1ec:	00001517          	auipc	a0,0x1
 1f0:	d2450513          	addi	a0,a0,-732 # f10 <malloc+0x202>
 1f4:	267000ef          	jal	c5a <printf>
    return;
 1f8:	bfb5                	j	174 <main+0x13e>
    printf("FAIL: negative counter in final stats\n");
 1fa:	00001517          	auipc	a0,0x1
 1fe:	d4650513          	addi	a0,a0,-698 # f40 <malloc+0x232>
 202:	259000ef          	jal	c5a <printf>
    return;
 206:	b7bd                	j	174 <main+0x13e>
    printf("FAIL: page_faults decreased (%d -> %d)\n", before.page_faults, after.page_faults);
 208:	00001517          	auipc	a0,0x1
 20c:	d6050513          	addi	a0,a0,-672 # f68 <malloc+0x25a>
 210:	24b000ef          	jal	c5a <printf>
    return;
 214:	b785                	j	174 <main+0x13e>
    printf("FAIL: invalid pid should fail\n");
 216:	00001517          	auipc	a0,0x1
 21a:	d7a50513          	addi	a0,a0,-646 # f90 <malloc+0x282>
 21e:	23d000ef          	jal	c5a <printf>
    return;
 222:	bf89                	j	174 <main+0x13e>
        printf("FAIL: sbrk failed\n");
 224:	00001517          	auipc	a0,0x1
 228:	cd450513          	addi	a0,a0,-812 # ef8 <malloc+0x1ea>
 22c:	22f000ef          	jal	c5a <printf>
        return;
 230:	a8f9                	j	30e <main+0x2d8>
    for (int i = 0; i < NUM_PAGES_2; i++) {
 232:	2485                	addiw	s1,s1,1
 234:	9956                	add	s2,s2,s5
 236:	03448063          	beq	s1,s4,256 <main+0x220>
        if (mem[i * PAGE_SIZE_2] != (char)(i + 1)) {
 23a:	0014879b          	addiw	a5,s1,1
 23e:	00094703          	lbu	a4,0(s2)
 242:	0ff7f793          	zext.b	a5,a5
 246:	fef706e3          	beq	a4,a5,232 <main+0x1fc>
            printf("FAIL: data mismatch at page %d\n", i);
 24a:	85a6                	mv	a1,s1
 24c:	855e                	mv	a0,s7
 24e:	20d000ef          	jal	c5a <printf>
            ok = 0;
 252:	86da                	mv	a3,s6
 254:	bff9                	j	232 <main+0x1fc>
    if (ok)
 256:	22069b63          	bnez	a3,48c <main+0x456>
    if (getvmstats(pid, &st) != 0) {
 25a:	f9040593          	addi	a1,s0,-112
 25e:	854e                	mv	a0,s3
 260:	64e000ef          	jal	8ae <getvmstats>
 264:	22051d63          	bnez	a0,49e <main+0x468>
    printf("\n--- VM Stats for PID %d ---\n", pid);
 268:	85ce                	mv	a1,s3
 26a:	00001517          	auipc	a0,0x1
 26e:	ea650513          	addi	a0,a0,-346 # 1110 <malloc+0x402>
 272:	1e9000ef          	jal	c5a <printf>
    printf("  page_faults     : %d\n", st.page_faults);
 276:	f9042583          	lw	a1,-112(s0)
 27a:	00001517          	auipc	a0,0x1
 27e:	eb650513          	addi	a0,a0,-330 # 1130 <malloc+0x422>
 282:	1d9000ef          	jal	c5a <printf>
    printf("  pages_evicted   : %d\n", st.pages_evicted);
 286:	f9442583          	lw	a1,-108(s0)
 28a:	00001517          	auipc	a0,0x1
 28e:	ebe50513          	addi	a0,a0,-322 # 1148 <malloc+0x43a>
 292:	1c9000ef          	jal	c5a <printf>
    printf("  pages_swapped_in: %d\n", st.pages_swapped_in);
 296:	f9842583          	lw	a1,-104(s0)
 29a:	00001517          	auipc	a0,0x1
 29e:	ec650513          	addi	a0,a0,-314 # 1160 <malloc+0x452>
 2a2:	1b9000ef          	jal	c5a <printf>
    printf("  pages_swapped_out:%d\n", st.pages_swapped_out);
 2a6:	f9c42583          	lw	a1,-100(s0)
 2aa:	00001517          	auipc	a0,0x1
 2ae:	ece50513          	addi	a0,a0,-306 # 1178 <malloc+0x46a>
 2b2:	1a9000ef          	jal	c5a <printf>
    printf("  resident_pages  : %d\n", st.resident_pages);
 2b6:	fa042583          	lw	a1,-96(s0)
 2ba:	00001517          	auipc	a0,0x1
 2be:	ed650513          	addi	a0,a0,-298 # 1190 <malloc+0x482>
 2c2:	199000ef          	jal	c5a <printf>
    if (st.page_faults > 0 && st.page_faults <= NUM_PAGES_2)
 2c6:	f9042583          	lw	a1,-112(s0)
 2ca:	fff5871b          	addiw	a4,a1,-1
 2ce:	03f00793          	li	a5,63
 2d2:	1ce7ed63          	bltu	a5,a4,4ac <main+0x476>
        printf("PASS: page_faults (%d) in expected range [1, %d]\n",
 2d6:	04000613          	li	a2,64
 2da:	00001517          	auipc	a0,0x1
 2de:	ece50513          	addi	a0,a0,-306 # 11a8 <malloc+0x49a>
 2e2:	179000ef          	jal	c5a <printf>
    if (getvmstats(-1, &st) == -1)
 2e6:	f9040593          	addi	a1,s0,-112
 2ea:	557d                	li	a0,-1
 2ec:	5c2000ef          	jal	8ae <getvmstats>
 2f0:	57fd                	li	a5,-1
 2f2:	1cf50763          	beq	a0,a5,4c0 <main+0x48a>
        printf("FAIL: getvmstats(-1) should return -1\n");
 2f6:	00001517          	auipc	a0,0x1
 2fa:	f5250513          	addi	a0,a0,-174 # 1248 <malloc+0x53a>
 2fe:	15d000ef          	jal	c5a <printf>
    printf("=== test_basic_pf done ===\n");
 302:	00001517          	auipc	a0,0x1
 306:	f6e50513          	addi	a0,a0,-146 # 1270 <malloc+0x562>
 30a:	151000ef          	jal	c5a <printf>
  test_pa4_2();

  printf("\n--- PA4_7: vmstats correctness ---\n");
 30e:	00001517          	auipc	a0,0x1
 312:	f8250513          	addi	a0,a0,-126 # 1290 <malloc+0x582>
 316:	145000ef          	jal	c5a <printf>
    int pid = getpid();
 31a:	534000ef          	jal	84e <getpid>
 31e:	84aa                	mv	s1,a0
    printf("=== test_vmstats: System Call Correctness ===\n");
 320:	00001517          	auipc	a0,0x1
 324:	f9850513          	addi	a0,a0,-104 # 12b8 <malloc+0x5aa>
 328:	133000ef          	jal	c5a <printf>
    printf("[Test 1] Invalid PID\n");
 32c:	00001517          	auipc	a0,0x1
 330:	fbc50513          	addi	a0,a0,-68 # 12e8 <malloc+0x5da>
 334:	127000ef          	jal	c5a <printf>
    if (getvmstats(-1, &st1) == -1)
 338:	f7040593          	addi	a1,s0,-144
 33c:	557d                	li	a0,-1
 33e:	570000ef          	jal	8ae <getvmstats>
 342:	57fd                	li	a5,-1
 344:	18f50563          	beq	a0,a5,4ce <main+0x498>
        printf("  FAIL: getvmstats(-1) should return -1\n");
 348:	00001517          	auipc	a0,0x1
 34c:	fd850513          	addi	a0,a0,-40 # 1320 <malloc+0x612>
 350:	10b000ef          	jal	c5a <printf>
    if (getvmstats(99999, &st1) == -1)
 354:	f7040593          	addi	a1,s0,-144
 358:	6561                	lui	a0,0x18
 35a:	69f50513          	addi	a0,a0,1695 # 1869f <base+0x1668f>
 35e:	550000ef          	jal	8ae <getvmstats>
 362:	57fd                	li	a5,-1
 364:	16f50c63          	beq	a0,a5,4dc <main+0x4a6>
        printf("  FAIL: getvmstats(99999) should return -1\n");
 368:	00001517          	auipc	a0,0x1
 36c:	01050513          	addi	a0,a0,16 # 1378 <malloc+0x66a>
 370:	0eb000ef          	jal	c5a <printf>
    printf("[Test 2] Fresh process stats\n");
 374:	00001517          	auipc	a0,0x1
 378:	03450513          	addi	a0,a0,52 # 13a8 <malloc+0x69a>
 37c:	0df000ef          	jal	c5a <printf>
    getvmstats(pid, &st1);
 380:	f7040593          	addi	a1,s0,-144
 384:	8526                	mv	a0,s1
 386:	528000ef          	jal	8ae <getvmstats>
    printf("  Initial page_faults: %d\n", st1.page_faults);
 38a:	f7042583          	lw	a1,-144(s0)
 38e:	00001517          	auipc	a0,0x1
 392:	03a50513          	addi	a0,a0,58 # 13c8 <malloc+0x6ba>
 396:	0c5000ef          	jal	c5a <printf>
    printf("[Test 3] Monotonic increase\n");
 39a:	00001517          	auipc	a0,0x1
 39e:	04e50513          	addi	a0,a0,78 # 13e8 <malloc+0x6da>
 3a2:	0b9000ef          	jal	c5a <printf>
    char *mem = sbrk((uint64)PARENT_PAGES * PAGE_SIZE_7);
 3a6:	653d                	lui	a0,0xf
 3a8:	3f2000ef          	jal	79a <sbrk>
    for (int i = 0; i < PARENT_PAGES; i++)
 3ac:	4781                	li	a5,0
 3ae:	6685                	lui	a3,0x1
 3b0:	473d                	li	a4,15
        mem[i * PAGE_SIZE_7] = (char)i;
 3b2:	00f50023          	sb	a5,0(a0) # f000 <base+0xcff0>
    for (int i = 0; i < PARENT_PAGES; i++)
 3b6:	2785                	addiw	a5,a5,1
 3b8:	9536                	add	a0,a0,a3
 3ba:	fee79ce3          	bne	a5,a4,3b2 <main+0x37c>
    getvmstats(pid, &st2);
 3be:	f9040593          	addi	a1,s0,-112
 3c2:	8526                	mv	a0,s1
 3c4:	4ea000ef          	jal	8ae <getvmstats>
    if (st2.page_faults >= st1.page_faults)
 3c8:	f9042603          	lw	a2,-112(s0)
 3cc:	f7042583          	lw	a1,-144(s0)
 3d0:	10b64d63          	blt	a2,a1,4ea <main+0x4b4>
        printf("  PASS: page_faults non-decreasing (%d -> %d)\n",
 3d4:	00001517          	auipc	a0,0x1
 3d8:	03450513          	addi	a0,a0,52 # 1408 <malloc+0x6fa>
 3dc:	07f000ef          	jal	c5a <printf>
    if (st2.resident_pages <= FRAME_LIMIT_7)
 3e0:	fa042583          	lw	a1,-96(s0)
 3e4:	02000793          	li	a5,32
 3e8:	10b7c863          	blt	a5,a1,4f8 <main+0x4c2>
        printf("  PASS: resident_pages (%d) <= FRAME_LIMIT (%d)\n",
 3ec:	02000613          	li	a2,32
 3f0:	00001517          	auipc	a0,0x1
 3f4:	07050513          	addi	a0,a0,112 # 1460 <malloc+0x752>
 3f8:	063000ef          	jal	c5a <printf>
    printf("[Test 4] Per-process stat isolation\n");
 3fc:	00001517          	auipc	a0,0x1
 400:	0cc50513          	addi	a0,a0,204 # 14c8 <malloc+0x7ba>
 404:	057000ef          	jal	c5a <printf>
    getvmstats(pid, &st1); // parent baseline
 408:	f7040593          	addi	a1,s0,-144
 40c:	8526                	mv	a0,s1
 40e:	4a0000ef          	jal	8ae <getvmstats>
    int child_pid = fork();
 412:	3b4000ef          	jal	7c6 <fork>
 416:	892a                	mv	s2,a0
    if (child_pid == 0) {
 418:	0e050963          	beqz	a0,50a <main+0x4d4>
    wait(0); // wait for child
 41c:	4501                	li	a0,0
 41e:	3b8000ef          	jal	7d6 <wait>
    getvmstats(pid, &st2); // parent after child ran
 422:	f9040593          	addi	a1,s0,-112
 426:	8526                	mv	a0,s1
 428:	486000ef          	jal	8ae <getvmstats>
    int parent_delta = st2.page_faults - st1.page_faults;
 42c:	f9042583          	lw	a1,-112(s0)
 430:	f7042783          	lw	a5,-144(s0)
 434:	9d9d                	subw	a1,a1,a5
    if (parent_delta < CHILD_PAGES) // child's 20 faults shouldn't show in parent
 436:	47cd                	li	a5,19
 438:	0eb7ca63          	blt	a5,a1,52c <main+0x4f6>
        printf("  PASS: parent page_faults unchanged by child activity (delta=%d)\n",
 43c:	00001517          	auipc	a0,0x1
 440:	0b450513          	addi	a0,a0,180 # 14f0 <malloc+0x7e2>
 444:	017000ef          	jal	c5a <printf>
    printf("[Test 5] Dead child PID\n");
 448:	00001517          	auipc	a0,0x1
 44c:	13050513          	addi	a0,a0,304 # 1578 <malloc+0x86a>
 450:	00b000ef          	jal	c5a <printf>
    int ret = getvmstats(child_pid, &st1);
 454:	f7040593          	addi	a1,s0,-144
 458:	854a                	mv	a0,s2
 45a:	454000ef          	jal	8ae <getvmstats>
 45e:	862a                	mv	a2,a0
    printf("  getvmstats(dead child %d) returned %d (acceptable: -1 or 0)\n",
 460:	85ca                	mv	a1,s2
 462:	00001517          	auipc	a0,0x1
 466:	13650513          	addi	a0,a0,310 # 1598 <malloc+0x88a>
 46a:	7f0000ef          	jal	c5a <printf>
    printf("=== test_vmstats done ===\n");
 46e:	00001517          	auipc	a0,0x1
 472:	16a50513          	addi	a0,a0,362 # 15d8 <malloc+0x8ca>
 476:	7e4000ef          	jal	c5a <printf>
  test_pa4_7();

  printf("\nPA4_A done.\n");
 47a:	00001517          	auipc	a0,0x1
 47e:	17e50513          	addi	a0,a0,382 # 15f8 <malloc+0x8ea>
 482:	7d8000ef          	jal	c5a <printf>
  exit(0);
 486:	4501                	li	a0,0
 488:	346000ef          	jal	7ce <exit>
        printf("PASS: all %d pages written and read back correctly\n", NUM_PAGES_2);
 48c:	04000593          	li	a1,64
 490:	00001517          	auipc	a0,0x1
 494:	c2050513          	addi	a0,a0,-992 # 10b0 <malloc+0x3a2>
 498:	7c2000ef          	jal	c5a <printf>
 49c:	bb7d                	j	25a <main+0x224>
        printf("FAIL: getvmstats returned error\n");
 49e:	00001517          	auipc	a0,0x1
 4a2:	c4a50513          	addi	a0,a0,-950 # 10e8 <malloc+0x3da>
 4a6:	7b4000ef          	jal	c5a <printf>
        return;
 4aa:	b595                	j	30e <main+0x2d8>
        printf("FAIL: expected page_faults in range [1, %d], got %d\n",
 4ac:	862e                	mv	a2,a1
 4ae:	04000593          	li	a1,64
 4b2:	00001517          	auipc	a0,0x1
 4b6:	d2e50513          	addi	a0,a0,-722 # 11e0 <malloc+0x4d2>
 4ba:	7a0000ef          	jal	c5a <printf>
 4be:	b525                	j	2e6 <main+0x2b0>
        printf("PASS: getvmstats(-1) correctly returned -1\n");
 4c0:	00001517          	auipc	a0,0x1
 4c4:	d5850513          	addi	a0,a0,-680 # 1218 <malloc+0x50a>
 4c8:	792000ef          	jal	c5a <printf>
 4cc:	bd1d                	j	302 <main+0x2cc>
        printf("  PASS: getvmstats(-1) -> -1\n");
 4ce:	00001517          	auipc	a0,0x1
 4d2:	e3250513          	addi	a0,a0,-462 # 1300 <malloc+0x5f2>
 4d6:	784000ef          	jal	c5a <printf>
 4da:	bdad                	j	354 <main+0x31e>
        printf("  PASS: getvmstats(99999) -> -1\n");
 4dc:	00001517          	auipc	a0,0x1
 4e0:	e7450513          	addi	a0,a0,-396 # 1350 <malloc+0x642>
 4e4:	776000ef          	jal	c5a <printf>
 4e8:	b571                	j	374 <main+0x33e>
        printf("  FAIL: page_faults went backwards!\n");
 4ea:	00001517          	auipc	a0,0x1
 4ee:	f4e50513          	addi	a0,a0,-178 # 1438 <malloc+0x72a>
 4f2:	768000ef          	jal	c5a <printf>
 4f6:	b5ed                	j	3e0 <main+0x3aa>
        printf("  FAIL: resident_pages (%d) > FRAME_LIMIT (%d)\n",
 4f8:	02000613          	li	a2,32
 4fc:	00001517          	auipc	a0,0x1
 500:	f9c50513          	addi	a0,a0,-100 # 1498 <malloc+0x78a>
 504:	756000ef          	jal	c5a <printf>
 508:	bdd5                	j	3fc <main+0x3c6>
        char *cmem = sbrk((uint64)CHILD_PAGES * PAGE_SIZE_7);
 50a:	6551                	lui	a0,0x14
 50c:	28e000ef          	jal	79a <sbrk>
 510:	872a                	mv	a4,a0
 512:	4781                	li	a5,0
        for (int i = 0; i < CHILD_PAGES; i++)
 514:	4651                	li	a2,20
            cmem[i * PAGE_SIZE_7] = (char)i;
 516:	00c79693          	slli	a3,a5,0xc
 51a:	96ba                	add	a3,a3,a4
 51c:	00f68023          	sb	a5,0(a3) # 1000 <malloc+0x2f2>
        for (int i = 0; i < CHILD_PAGES; i++)
 520:	0785                	addi	a5,a5,1
 522:	fec79ae3          	bne	a5,a2,516 <main+0x4e0>
        exit(0);
 526:	4501                	li	a0,0
 528:	2a6000ef          	jal	7ce <exit>
        printf("  WARN: parent page_faults increased by %d — check isolation\n",
 52c:	00001517          	auipc	a0,0x1
 530:	00c50513          	addi	a0,a0,12 # 1538 <malloc+0x82a>
 534:	726000ef          	jal	c5a <printf>
 538:	bf01                	j	448 <main+0x412>

000000000000053a <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 53a:	1141                	addi	sp,sp,-16
 53c:	e406                	sd	ra,8(sp)
 53e:	e022                	sd	s0,0(sp)
 540:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 542:	af5ff0ef          	jal	36 <main>
  exit(r);
 546:	288000ef          	jal	7ce <exit>

000000000000054a <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
 54a:	1141                	addi	sp,sp,-16
 54c:	e422                	sd	s0,8(sp)
 54e:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
 550:	87aa                	mv	a5,a0
 552:	0585                	addi	a1,a1,1
 554:	0785                	addi	a5,a5,1
 556:	fff5c703          	lbu	a4,-1(a1)
 55a:	fee78fa3          	sb	a4,-1(a5)
 55e:	fb75                	bnez	a4,552 <strcpy+0x8>
    ;
  return os;
}
 560:	6422                	ld	s0,8(sp)
 562:	0141                	addi	sp,sp,16
 564:	8082                	ret

0000000000000566 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 566:	1141                	addi	sp,sp,-16
 568:	e422                	sd	s0,8(sp)
 56a:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
 56c:	00054783          	lbu	a5,0(a0)
 570:	cb91                	beqz	a5,584 <strcmp+0x1e>
 572:	0005c703          	lbu	a4,0(a1)
 576:	00f71763          	bne	a4,a5,584 <strcmp+0x1e>
    p++, q++;
 57a:	0505                	addi	a0,a0,1
 57c:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
 57e:	00054783          	lbu	a5,0(a0)
 582:	fbe5                	bnez	a5,572 <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
 584:	0005c503          	lbu	a0,0(a1)
}
 588:	40a7853b          	subw	a0,a5,a0
 58c:	6422                	ld	s0,8(sp)
 58e:	0141                	addi	sp,sp,16
 590:	8082                	ret

0000000000000592 <strlen>:

uint
strlen(const char *s)
{
 592:	1141                	addi	sp,sp,-16
 594:	e422                	sd	s0,8(sp)
 596:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
 598:	00054783          	lbu	a5,0(a0)
 59c:	cf91                	beqz	a5,5b8 <strlen+0x26>
 59e:	0505                	addi	a0,a0,1
 5a0:	87aa                	mv	a5,a0
 5a2:	86be                	mv	a3,a5
 5a4:	0785                	addi	a5,a5,1
 5a6:	fff7c703          	lbu	a4,-1(a5)
 5aa:	ff65                	bnez	a4,5a2 <strlen+0x10>
 5ac:	40a6853b          	subw	a0,a3,a0
 5b0:	2505                	addiw	a0,a0,1
    ;
  return n;
}
 5b2:	6422                	ld	s0,8(sp)
 5b4:	0141                	addi	sp,sp,16
 5b6:	8082                	ret
  for(n = 0; s[n]; n++)
 5b8:	4501                	li	a0,0
 5ba:	bfe5                	j	5b2 <strlen+0x20>

00000000000005bc <memset>:

void*
memset(void *dst, int c, uint n)
{
 5bc:	1141                	addi	sp,sp,-16
 5be:	e422                	sd	s0,8(sp)
 5c0:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
 5c2:	ca19                	beqz	a2,5d8 <memset+0x1c>
 5c4:	87aa                	mv	a5,a0
 5c6:	1602                	slli	a2,a2,0x20
 5c8:	9201                	srli	a2,a2,0x20
 5ca:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 5ce:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
 5d2:	0785                	addi	a5,a5,1
 5d4:	fee79de3          	bne	a5,a4,5ce <memset+0x12>
  }
  return dst;
}
 5d8:	6422                	ld	s0,8(sp)
 5da:	0141                	addi	sp,sp,16
 5dc:	8082                	ret

00000000000005de <strchr>:

char*
strchr(const char *s, char c)
{
 5de:	1141                	addi	sp,sp,-16
 5e0:	e422                	sd	s0,8(sp)
 5e2:	0800                	addi	s0,sp,16
  for(; *s; s++)
 5e4:	00054783          	lbu	a5,0(a0)
 5e8:	cb99                	beqz	a5,5fe <strchr+0x20>
    if(*s == c)
 5ea:	00f58763          	beq	a1,a5,5f8 <strchr+0x1a>
  for(; *s; s++)
 5ee:	0505                	addi	a0,a0,1
 5f0:	00054783          	lbu	a5,0(a0)
 5f4:	fbfd                	bnez	a5,5ea <strchr+0xc>
      return (char*)s;
  return 0;
 5f6:	4501                	li	a0,0
}
 5f8:	6422                	ld	s0,8(sp)
 5fa:	0141                	addi	sp,sp,16
 5fc:	8082                	ret
  return 0;
 5fe:	4501                	li	a0,0
 600:	bfe5                	j	5f8 <strchr+0x1a>

0000000000000602 <gets>:

char*
gets(char *buf, int max)
{
 602:	711d                	addi	sp,sp,-96
 604:	ec86                	sd	ra,88(sp)
 606:	e8a2                	sd	s0,80(sp)
 608:	e4a6                	sd	s1,72(sp)
 60a:	e0ca                	sd	s2,64(sp)
 60c:	fc4e                	sd	s3,56(sp)
 60e:	f852                	sd	s4,48(sp)
 610:	f456                	sd	s5,40(sp)
 612:	f05a                	sd	s6,32(sp)
 614:	ec5e                	sd	s7,24(sp)
 616:	1080                	addi	s0,sp,96
 618:	8baa                	mv	s7,a0
 61a:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 61c:	892a                	mv	s2,a0
 61e:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
 620:	4aa9                	li	s5,10
 622:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
 624:	89a6                	mv	s3,s1
 626:	2485                	addiw	s1,s1,1
 628:	0344d663          	bge	s1,s4,654 <gets+0x52>
    cc = read(0, &c, 1);
 62c:	4605                	li	a2,1
 62e:	faf40593          	addi	a1,s0,-81
 632:	4501                	li	a0,0
 634:	1b2000ef          	jal	7e6 <read>
    if(cc < 1)
 638:	00a05e63          	blez	a0,654 <gets+0x52>
    buf[i++] = c;
 63c:	faf44783          	lbu	a5,-81(s0)
 640:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
 644:	01578763          	beq	a5,s5,652 <gets+0x50>
 648:	0905                	addi	s2,s2,1
 64a:	fd679de3          	bne	a5,s6,624 <gets+0x22>
    buf[i++] = c;
 64e:	89a6                	mv	s3,s1
 650:	a011                	j	654 <gets+0x52>
 652:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
 654:	99de                	add	s3,s3,s7
 656:	00098023          	sb	zero,0(s3)
  return buf;
}
 65a:	855e                	mv	a0,s7
 65c:	60e6                	ld	ra,88(sp)
 65e:	6446                	ld	s0,80(sp)
 660:	64a6                	ld	s1,72(sp)
 662:	6906                	ld	s2,64(sp)
 664:	79e2                	ld	s3,56(sp)
 666:	7a42                	ld	s4,48(sp)
 668:	7aa2                	ld	s5,40(sp)
 66a:	7b02                	ld	s6,32(sp)
 66c:	6be2                	ld	s7,24(sp)
 66e:	6125                	addi	sp,sp,96
 670:	8082                	ret

0000000000000672 <stat>:

int
stat(const char *n, struct stat *st)
{
 672:	1101                	addi	sp,sp,-32
 674:	ec06                	sd	ra,24(sp)
 676:	e822                	sd	s0,16(sp)
 678:	e04a                	sd	s2,0(sp)
 67a:	1000                	addi	s0,sp,32
 67c:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 67e:	4581                	li	a1,0
 680:	18e000ef          	jal	80e <open>
  if(fd < 0)
 684:	02054263          	bltz	a0,6a8 <stat+0x36>
 688:	e426                	sd	s1,8(sp)
 68a:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 68c:	85ca                	mv	a1,s2
 68e:	198000ef          	jal	826 <fstat>
 692:	892a                	mv	s2,a0
  close(fd);
 694:	8526                	mv	a0,s1
 696:	160000ef          	jal	7f6 <close>
  return r;
 69a:	64a2                	ld	s1,8(sp)
}
 69c:	854a                	mv	a0,s2
 69e:	60e2                	ld	ra,24(sp)
 6a0:	6442                	ld	s0,16(sp)
 6a2:	6902                	ld	s2,0(sp)
 6a4:	6105                	addi	sp,sp,32
 6a6:	8082                	ret
    return -1;
 6a8:	597d                	li	s2,-1
 6aa:	bfcd                	j	69c <stat+0x2a>

00000000000006ac <atoi>:

int
atoi(const char *s)
{
 6ac:	1141                	addi	sp,sp,-16
 6ae:	e422                	sd	s0,8(sp)
 6b0:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 6b2:	00054683          	lbu	a3,0(a0)
 6b6:	fd06879b          	addiw	a5,a3,-48
 6ba:	0ff7f793          	zext.b	a5,a5
 6be:	4625                	li	a2,9
 6c0:	02f66863          	bltu	a2,a5,6f0 <atoi+0x44>
 6c4:	872a                	mv	a4,a0
  n = 0;
 6c6:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
 6c8:	0705                	addi	a4,a4,1
 6ca:	0025179b          	slliw	a5,a0,0x2
 6ce:	9fa9                	addw	a5,a5,a0
 6d0:	0017979b          	slliw	a5,a5,0x1
 6d4:	9fb5                	addw	a5,a5,a3
 6d6:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
 6da:	00074683          	lbu	a3,0(a4)
 6de:	fd06879b          	addiw	a5,a3,-48
 6e2:	0ff7f793          	zext.b	a5,a5
 6e6:	fef671e3          	bgeu	a2,a5,6c8 <atoi+0x1c>
  return n;
}
 6ea:	6422                	ld	s0,8(sp)
 6ec:	0141                	addi	sp,sp,16
 6ee:	8082                	ret
  n = 0;
 6f0:	4501                	li	a0,0
 6f2:	bfe5                	j	6ea <atoi+0x3e>

00000000000006f4 <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 6f4:	1141                	addi	sp,sp,-16
 6f6:	e422                	sd	s0,8(sp)
 6f8:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 6fa:	02b57463          	bgeu	a0,a1,722 <memmove+0x2e>
    while(n-- > 0)
 6fe:	00c05f63          	blez	a2,71c <memmove+0x28>
 702:	1602                	slli	a2,a2,0x20
 704:	9201                	srli	a2,a2,0x20
 706:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 70a:	872a                	mv	a4,a0
      *dst++ = *src++;
 70c:	0585                	addi	a1,a1,1
 70e:	0705                	addi	a4,a4,1
 710:	fff5c683          	lbu	a3,-1(a1)
 714:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
 718:	fef71ae3          	bne	a4,a5,70c <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 71c:	6422                	ld	s0,8(sp)
 71e:	0141                	addi	sp,sp,16
 720:	8082                	ret
    dst += n;
 722:	00c50733          	add	a4,a0,a2
    src += n;
 726:	95b2                	add	a1,a1,a2
    while(n-- > 0)
 728:	fec05ae3          	blez	a2,71c <memmove+0x28>
 72c:	fff6079b          	addiw	a5,a2,-1 # fff <malloc+0x2f1>
 730:	1782                	slli	a5,a5,0x20
 732:	9381                	srli	a5,a5,0x20
 734:	fff7c793          	not	a5,a5
 738:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 73a:	15fd                	addi	a1,a1,-1
 73c:	177d                	addi	a4,a4,-1
 73e:	0005c683          	lbu	a3,0(a1)
 742:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
 746:	fee79ae3          	bne	a5,a4,73a <memmove+0x46>
 74a:	bfc9                	j	71c <memmove+0x28>

000000000000074c <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 74c:	1141                	addi	sp,sp,-16
 74e:	e422                	sd	s0,8(sp)
 750:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 752:	ca05                	beqz	a2,782 <memcmp+0x36>
 754:	fff6069b          	addiw	a3,a2,-1
 758:	1682                	slli	a3,a3,0x20
 75a:	9281                	srli	a3,a3,0x20
 75c:	0685                	addi	a3,a3,1
 75e:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
 760:	00054783          	lbu	a5,0(a0)
 764:	0005c703          	lbu	a4,0(a1)
 768:	00e79863          	bne	a5,a4,778 <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
 76c:	0505                	addi	a0,a0,1
    p2++;
 76e:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 770:	fed518e3          	bne	a0,a3,760 <memcmp+0x14>
  }
  return 0;
 774:	4501                	li	a0,0
 776:	a019                	j	77c <memcmp+0x30>
      return *p1 - *p2;
 778:	40e7853b          	subw	a0,a5,a4
}
 77c:	6422                	ld	s0,8(sp)
 77e:	0141                	addi	sp,sp,16
 780:	8082                	ret
  return 0;
 782:	4501                	li	a0,0
 784:	bfe5                	j	77c <memcmp+0x30>

0000000000000786 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 786:	1141                	addi	sp,sp,-16
 788:	e406                	sd	ra,8(sp)
 78a:	e022                	sd	s0,0(sp)
 78c:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 78e:	f67ff0ef          	jal	6f4 <memmove>
}
 792:	60a2                	ld	ra,8(sp)
 794:	6402                	ld	s0,0(sp)
 796:	0141                	addi	sp,sp,16
 798:	8082                	ret

000000000000079a <sbrk>:

char *
sbrk(int n) {
 79a:	1141                	addi	sp,sp,-16
 79c:	e406                	sd	ra,8(sp)
 79e:	e022                	sd	s0,0(sp)
 7a0:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 7a2:	4585                	li	a1,1
 7a4:	0b2000ef          	jal	856 <sys_sbrk>
}
 7a8:	60a2                	ld	ra,8(sp)
 7aa:	6402                	ld	s0,0(sp)
 7ac:	0141                	addi	sp,sp,16
 7ae:	8082                	ret

00000000000007b0 <sbrklazy>:

char *
sbrklazy(int n) {
 7b0:	1141                	addi	sp,sp,-16
 7b2:	e406                	sd	ra,8(sp)
 7b4:	e022                	sd	s0,0(sp)
 7b6:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 7b8:	4589                	li	a1,2
 7ba:	09c000ef          	jal	856 <sys_sbrk>
}
 7be:	60a2                	ld	ra,8(sp)
 7c0:	6402                	ld	s0,0(sp)
 7c2:	0141                	addi	sp,sp,16
 7c4:	8082                	ret

00000000000007c6 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 7c6:	4885                	li	a7,1
 ecall
 7c8:	00000073          	ecall
 ret
 7cc:	8082                	ret

00000000000007ce <exit>:
.global exit
exit:
 li a7, SYS_exit
 7ce:	4889                	li	a7,2
 ecall
 7d0:	00000073          	ecall
 ret
 7d4:	8082                	ret

00000000000007d6 <wait>:
.global wait
wait:
 li a7, SYS_wait
 7d6:	488d                	li	a7,3
 ecall
 7d8:	00000073          	ecall
 ret
 7dc:	8082                	ret

00000000000007de <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 7de:	4891                	li	a7,4
 ecall
 7e0:	00000073          	ecall
 ret
 7e4:	8082                	ret

00000000000007e6 <read>:
.global read
read:
 li a7, SYS_read
 7e6:	4895                	li	a7,5
 ecall
 7e8:	00000073          	ecall
 ret
 7ec:	8082                	ret

00000000000007ee <write>:
.global write
write:
 li a7, SYS_write
 7ee:	48c1                	li	a7,16
 ecall
 7f0:	00000073          	ecall
 ret
 7f4:	8082                	ret

00000000000007f6 <close>:
.global close
close:
 li a7, SYS_close
 7f6:	48d5                	li	a7,21
 ecall
 7f8:	00000073          	ecall
 ret
 7fc:	8082                	ret

00000000000007fe <kill>:
.global kill
kill:
 li a7, SYS_kill
 7fe:	4899                	li	a7,6
 ecall
 800:	00000073          	ecall
 ret
 804:	8082                	ret

0000000000000806 <exec>:
.global exec
exec:
 li a7, SYS_exec
 806:	489d                	li	a7,7
 ecall
 808:	00000073          	ecall
 ret
 80c:	8082                	ret

000000000000080e <open>:
.global open
open:
 li a7, SYS_open
 80e:	48bd                	li	a7,15
 ecall
 810:	00000073          	ecall
 ret
 814:	8082                	ret

0000000000000816 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 816:	48c5                	li	a7,17
 ecall
 818:	00000073          	ecall
 ret
 81c:	8082                	ret

000000000000081e <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 81e:	48c9                	li	a7,18
 ecall
 820:	00000073          	ecall
 ret
 824:	8082                	ret

0000000000000826 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 826:	48a1                	li	a7,8
 ecall
 828:	00000073          	ecall
 ret
 82c:	8082                	ret

000000000000082e <link>:
.global link
link:
 li a7, SYS_link
 82e:	48cd                	li	a7,19
 ecall
 830:	00000073          	ecall
 ret
 834:	8082                	ret

0000000000000836 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 836:	48d1                	li	a7,20
 ecall
 838:	00000073          	ecall
 ret
 83c:	8082                	ret

000000000000083e <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 83e:	48a5                	li	a7,9
 ecall
 840:	00000073          	ecall
 ret
 844:	8082                	ret

0000000000000846 <dup>:
.global dup
dup:
 li a7, SYS_dup
 846:	48a9                	li	a7,10
 ecall
 848:	00000073          	ecall
 ret
 84c:	8082                	ret

000000000000084e <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 84e:	48ad                	li	a7,11
 ecall
 850:	00000073          	ecall
 ret
 854:	8082                	ret

0000000000000856 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 856:	48b1                	li	a7,12
 ecall
 858:	00000073          	ecall
 ret
 85c:	8082                	ret

000000000000085e <pause>:
.global pause
pause:
 li a7, SYS_pause
 85e:	48b5                	li	a7,13
 ecall
 860:	00000073          	ecall
 ret
 864:	8082                	ret

0000000000000866 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 866:	48b9                	li	a7,14
 ecall
 868:	00000073          	ecall
 ret
 86c:	8082                	ret

000000000000086e <hello>:
.global hello
hello:
 li a7, SYS_hello
 86e:	48d9                	li	a7,22
 ecall
 870:	00000073          	ecall
 ret
 874:	8082                	ret

0000000000000876 <getpid2>:
.global getpid2
getpid2:
 li a7, SYS_getpid2
 876:	48dd                	li	a7,23
 ecall
 878:	00000073          	ecall
 ret
 87c:	8082                	ret

000000000000087e <getppid>:
.global getppid
getppid:
 li a7, SYS_getppid
 87e:	48e1                	li	a7,24
 ecall
 880:	00000073          	ecall
 ret
 884:	8082                	ret

0000000000000886 <getnumchild>:
.global getnumchild
getnumchild:
 li a7, SYS_getnumchild
 886:	48e5                	li	a7,25
 ecall
 888:	00000073          	ecall
 ret
 88c:	8082                	ret

000000000000088e <getsyscount>:
.global getsyscount
getsyscount:
 li a7, SYS_getsyscount
 88e:	48e9                	li	a7,26
 ecall
 890:	00000073          	ecall
 ret
 894:	8082                	ret

0000000000000896 <getchildsyscount>:
.global getchildsyscount
getchildsyscount:
 li a7, SYS_getchildsyscount
 896:	48ed                	li	a7,27
 ecall
 898:	00000073          	ecall
 ret
 89c:	8082                	ret

000000000000089e <getlevel>:
.global getlevel
getlevel:
 li a7, SYS_getlevel
 89e:	48f1                	li	a7,28
 ecall
 8a0:	00000073          	ecall
 ret
 8a4:	8082                	ret

00000000000008a6 <getmlfqinfo>:
.global getmlfqinfo
getmlfqinfo:
 li a7, SYS_getmlfqinfo
 8a6:	48f5                	li	a7,29
 ecall
 8a8:	00000073          	ecall
 ret
 8ac:	8082                	ret

00000000000008ae <getvmstats>:
.global getvmstats
getvmstats:
 li a7, SYS_getvmstats
 8ae:	48f9                	li	a7,30
 ecall
 8b0:	00000073          	ecall
 ret
 8b4:	8082                	ret

00000000000008b6 <setdisksched>:
.global setdisksched
setdisksched:
 li a7, SYS_setdisksched
 8b6:	48fd                	li	a7,31
 ecall
 8b8:	00000073          	ecall
 ret
 8bc:	8082                	ret

00000000000008be <setfaileddisk>:
.global setfaileddisk
setfaileddisk:
 li a7, SYS_setfaileddisk
 8be:	02000893          	li	a7,32
 ecall
 8c2:	00000073          	ecall
 ret
 8c6:	8082                	ret

00000000000008c8 <setraidmode>:
.global setraidmode
setraidmode:
 li a7, SYS_setraidmode
 8c8:	02100893          	li	a7,33
 ecall
 8cc:	00000073          	ecall
 ret
 8d0:	8082                	ret

00000000000008d2 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 8d2:	1101                	addi	sp,sp,-32
 8d4:	ec06                	sd	ra,24(sp)
 8d6:	e822                	sd	s0,16(sp)
 8d8:	1000                	addi	s0,sp,32
 8da:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 8de:	4605                	li	a2,1
 8e0:	fef40593          	addi	a1,s0,-17
 8e4:	f0bff0ef          	jal	7ee <write>
}
 8e8:	60e2                	ld	ra,24(sp)
 8ea:	6442                	ld	s0,16(sp)
 8ec:	6105                	addi	sp,sp,32
 8ee:	8082                	ret

00000000000008f0 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 8f0:	715d                	addi	sp,sp,-80
 8f2:	e486                	sd	ra,72(sp)
 8f4:	e0a2                	sd	s0,64(sp)
 8f6:	f84a                	sd	s2,48(sp)
 8f8:	0880                	addi	s0,sp,80
 8fa:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if(sgn && xx < 0){
 8fc:	c299                	beqz	a3,902 <printint+0x12>
 8fe:	0805c363          	bltz	a1,984 <printint+0x94>
  neg = 0;
 902:	4881                	li	a7,0
 904:	fb840693          	addi	a3,s0,-72
    x = -xx;
  } else {
    x = xx;
  }

  i = 0;
 908:	4781                	li	a5,0
  do{
    buf[i++] = digits[x % base];
 90a:	00001517          	auipc	a0,0x1
 90e:	d0650513          	addi	a0,a0,-762 # 1610 <digits>
 912:	883e                	mv	a6,a5
 914:	2785                	addiw	a5,a5,1
 916:	02c5f733          	remu	a4,a1,a2
 91a:	972a                	add	a4,a4,a0
 91c:	00074703          	lbu	a4,0(a4)
 920:	00e68023          	sb	a4,0(a3)
  }while((x /= base) != 0);
 924:	872e                	mv	a4,a1
 926:	02c5d5b3          	divu	a1,a1,a2
 92a:	0685                	addi	a3,a3,1
 92c:	fec773e3          	bgeu	a4,a2,912 <printint+0x22>
  if(neg)
 930:	00088b63          	beqz	a7,946 <printint+0x56>
    buf[i++] = '-';
 934:	fd078793          	addi	a5,a5,-48
 938:	97a2                	add	a5,a5,s0
 93a:	02d00713          	li	a4,45
 93e:	fee78423          	sb	a4,-24(a5)
 942:	0028079b          	addiw	a5,a6,2

  while(--i >= 0)
 946:	02f05a63          	blez	a5,97a <printint+0x8a>
 94a:	fc26                	sd	s1,56(sp)
 94c:	f44e                	sd	s3,40(sp)
 94e:	fb840713          	addi	a4,s0,-72
 952:	00f704b3          	add	s1,a4,a5
 956:	fff70993          	addi	s3,a4,-1
 95a:	99be                	add	s3,s3,a5
 95c:	37fd                	addiw	a5,a5,-1
 95e:	1782                	slli	a5,a5,0x20
 960:	9381                	srli	a5,a5,0x20
 962:	40f989b3          	sub	s3,s3,a5
    putc(fd, buf[i]);
 966:	fff4c583          	lbu	a1,-1(s1)
 96a:	854a                	mv	a0,s2
 96c:	f67ff0ef          	jal	8d2 <putc>
  while(--i >= 0)
 970:	14fd                	addi	s1,s1,-1
 972:	ff349ae3          	bne	s1,s3,966 <printint+0x76>
 976:	74e2                	ld	s1,56(sp)
 978:	79a2                	ld	s3,40(sp)
}
 97a:	60a6                	ld	ra,72(sp)
 97c:	6406                	ld	s0,64(sp)
 97e:	7942                	ld	s2,48(sp)
 980:	6161                	addi	sp,sp,80
 982:	8082                	ret
    x = -xx;
 984:	40b005b3          	neg	a1,a1
    neg = 1;
 988:	4885                	li	a7,1
    x = -xx;
 98a:	bfad                	j	904 <printint+0x14>

000000000000098c <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 98c:	711d                	addi	sp,sp,-96
 98e:	ec86                	sd	ra,88(sp)
 990:	e8a2                	sd	s0,80(sp)
 992:	e0ca                	sd	s2,64(sp)
 994:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
 996:	0005c903          	lbu	s2,0(a1)
 99a:	28090663          	beqz	s2,c26 <vprintf+0x29a>
 99e:	e4a6                	sd	s1,72(sp)
 9a0:	fc4e                	sd	s3,56(sp)
 9a2:	f852                	sd	s4,48(sp)
 9a4:	f456                	sd	s5,40(sp)
 9a6:	f05a                	sd	s6,32(sp)
 9a8:	ec5e                	sd	s7,24(sp)
 9aa:	e862                	sd	s8,16(sp)
 9ac:	e466                	sd	s9,8(sp)
 9ae:	8b2a                	mv	s6,a0
 9b0:	8a2e                	mv	s4,a1
 9b2:	8bb2                	mv	s7,a2
  state = 0;
 9b4:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
 9b6:	4481                	li	s1,0
 9b8:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
 9ba:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
 9be:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
 9c2:	06c00c93          	li	s9,108
 9c6:	a005                	j	9e6 <vprintf+0x5a>
        putc(fd, c0);
 9c8:	85ca                	mv	a1,s2
 9ca:	855a                	mv	a0,s6
 9cc:	f07ff0ef          	jal	8d2 <putc>
 9d0:	a019                	j	9d6 <vprintf+0x4a>
    } else if(state == '%'){
 9d2:	03598263          	beq	s3,s5,9f6 <vprintf+0x6a>
  for(i = 0; fmt[i]; i++){
 9d6:	2485                	addiw	s1,s1,1
 9d8:	8726                	mv	a4,s1
 9da:	009a07b3          	add	a5,s4,s1
 9de:	0007c903          	lbu	s2,0(a5)
 9e2:	22090a63          	beqz	s2,c16 <vprintf+0x28a>
    c0 = fmt[i] & 0xff;
 9e6:	0009079b          	sext.w	a5,s2
    if(state == 0){
 9ea:	fe0994e3          	bnez	s3,9d2 <vprintf+0x46>
      if(c0 == '%'){
 9ee:	fd579de3          	bne	a5,s5,9c8 <vprintf+0x3c>
        state = '%';
 9f2:	89be                	mv	s3,a5
 9f4:	b7cd                	j	9d6 <vprintf+0x4a>
      if(c0) c1 = fmt[i+1] & 0xff;
 9f6:	00ea06b3          	add	a3,s4,a4
 9fa:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
 9fe:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
 a00:	c681                	beqz	a3,a08 <vprintf+0x7c>
 a02:	9752                	add	a4,a4,s4
 a04:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
 a08:	05878363          	beq	a5,s8,a4e <vprintf+0xc2>
      } else if(c0 == 'l' && c1 == 'd'){
 a0c:	05978d63          	beq	a5,s9,a66 <vprintf+0xda>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
 a10:	07500713          	li	a4,117
 a14:	0ee78763          	beq	a5,a4,b02 <vprintf+0x176>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
 a18:	07800713          	li	a4,120
 a1c:	12e78963          	beq	a5,a4,b4e <vprintf+0x1c2>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
 a20:	07000713          	li	a4,112
 a24:	14e78e63          	beq	a5,a4,b80 <vprintf+0x1f4>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 'c'){
 a28:	06300713          	li	a4,99
 a2c:	18e78e63          	beq	a5,a4,bc8 <vprintf+0x23c>
        putc(fd, va_arg(ap, uint32));
      } else if(c0 == 's'){
 a30:	07300713          	li	a4,115
 a34:	1ae78463          	beq	a5,a4,bdc <vprintf+0x250>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
 a38:	02500713          	li	a4,37
 a3c:	04e79563          	bne	a5,a4,a86 <vprintf+0xfa>
        putc(fd, '%');
 a40:	02500593          	li	a1,37
 a44:	855a                	mv	a0,s6
 a46:	e8dff0ef          	jal	8d2 <putc>
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 a4a:	4981                	li	s3,0
 a4c:	b769                	j	9d6 <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 10, 1);
 a4e:	008b8913          	addi	s2,s7,8
 a52:	4685                	li	a3,1
 a54:	4629                	li	a2,10
 a56:	000ba583          	lw	a1,0(s7)
 a5a:	855a                	mv	a0,s6
 a5c:	e95ff0ef          	jal	8f0 <printint>
 a60:	8bca                	mv	s7,s2
      state = 0;
 a62:	4981                	li	s3,0
 a64:	bf8d                	j	9d6 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'd'){
 a66:	06400793          	li	a5,100
 a6a:	02f68963          	beq	a3,a5,a9c <vprintf+0x110>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 a6e:	06c00793          	li	a5,108
 a72:	04f68263          	beq	a3,a5,ab6 <vprintf+0x12a>
      } else if(c0 == 'l' && c1 == 'u'){
 a76:	07500793          	li	a5,117
 a7a:	0af68063          	beq	a3,a5,b1a <vprintf+0x18e>
      } else if(c0 == 'l' && c1 == 'x'){
 a7e:	07800793          	li	a5,120
 a82:	0ef68263          	beq	a3,a5,b66 <vprintf+0x1da>
        putc(fd, '%');
 a86:	02500593          	li	a1,37
 a8a:	855a                	mv	a0,s6
 a8c:	e47ff0ef          	jal	8d2 <putc>
        putc(fd, c0);
 a90:	85ca                	mv	a1,s2
 a92:	855a                	mv	a0,s6
 a94:	e3fff0ef          	jal	8d2 <putc>
      state = 0;
 a98:	4981                	li	s3,0
 a9a:	bf35                	j	9d6 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 a9c:	008b8913          	addi	s2,s7,8
 aa0:	4685                	li	a3,1
 aa2:	4629                	li	a2,10
 aa4:	000bb583          	ld	a1,0(s7)
 aa8:	855a                	mv	a0,s6
 aaa:	e47ff0ef          	jal	8f0 <printint>
        i += 1;
 aae:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 ab0:	8bca                	mv	s7,s2
      state = 0;
 ab2:	4981                	li	s3,0
        i += 1;
 ab4:	b70d                	j	9d6 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 ab6:	06400793          	li	a5,100
 aba:	02f60763          	beq	a2,a5,ae8 <vprintf+0x15c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
 abe:	07500793          	li	a5,117
 ac2:	06f60963          	beq	a2,a5,b34 <vprintf+0x1a8>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
 ac6:	07800793          	li	a5,120
 aca:	faf61ee3          	bne	a2,a5,a86 <vprintf+0xfa>
        printint(fd, va_arg(ap, uint64), 16, 0);
 ace:	008b8913          	addi	s2,s7,8
 ad2:	4681                	li	a3,0
 ad4:	4641                	li	a2,16
 ad6:	000bb583          	ld	a1,0(s7)
 ada:	855a                	mv	a0,s6
 adc:	e15ff0ef          	jal	8f0 <printint>
        i += 2;
 ae0:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 ae2:	8bca                	mv	s7,s2
      state = 0;
 ae4:	4981                	li	s3,0
        i += 2;
 ae6:	bdc5                	j	9d6 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 ae8:	008b8913          	addi	s2,s7,8
 aec:	4685                	li	a3,1
 aee:	4629                	li	a2,10
 af0:	000bb583          	ld	a1,0(s7)
 af4:	855a                	mv	a0,s6
 af6:	dfbff0ef          	jal	8f0 <printint>
        i += 2;
 afa:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 afc:	8bca                	mv	s7,s2
      state = 0;
 afe:	4981                	li	s3,0
        i += 2;
 b00:	bdd9                	j	9d6 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 10, 0);
 b02:	008b8913          	addi	s2,s7,8
 b06:	4681                	li	a3,0
 b08:	4629                	li	a2,10
 b0a:	000be583          	lwu	a1,0(s7)
 b0e:	855a                	mv	a0,s6
 b10:	de1ff0ef          	jal	8f0 <printint>
 b14:	8bca                	mv	s7,s2
      state = 0;
 b16:	4981                	li	s3,0
 b18:	bd7d                	j	9d6 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 b1a:	008b8913          	addi	s2,s7,8
 b1e:	4681                	li	a3,0
 b20:	4629                	li	a2,10
 b22:	000bb583          	ld	a1,0(s7)
 b26:	855a                	mv	a0,s6
 b28:	dc9ff0ef          	jal	8f0 <printint>
        i += 1;
 b2c:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 b2e:	8bca                	mv	s7,s2
      state = 0;
 b30:	4981                	li	s3,0
        i += 1;
 b32:	b555                	j	9d6 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 b34:	008b8913          	addi	s2,s7,8
 b38:	4681                	li	a3,0
 b3a:	4629                	li	a2,10
 b3c:	000bb583          	ld	a1,0(s7)
 b40:	855a                	mv	a0,s6
 b42:	dafff0ef          	jal	8f0 <printint>
        i += 2;
 b46:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 b48:	8bca                	mv	s7,s2
      state = 0;
 b4a:	4981                	li	s3,0
        i += 2;
 b4c:	b569                	j	9d6 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 16, 0);
 b4e:	008b8913          	addi	s2,s7,8
 b52:	4681                	li	a3,0
 b54:	4641                	li	a2,16
 b56:	000be583          	lwu	a1,0(s7)
 b5a:	855a                	mv	a0,s6
 b5c:	d95ff0ef          	jal	8f0 <printint>
 b60:	8bca                	mv	s7,s2
      state = 0;
 b62:	4981                	li	s3,0
 b64:	bd8d                	j	9d6 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 16, 0);
 b66:	008b8913          	addi	s2,s7,8
 b6a:	4681                	li	a3,0
 b6c:	4641                	li	a2,16
 b6e:	000bb583          	ld	a1,0(s7)
 b72:	855a                	mv	a0,s6
 b74:	d7dff0ef          	jal	8f0 <printint>
        i += 1;
 b78:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 b7a:	8bca                	mv	s7,s2
      state = 0;
 b7c:	4981                	li	s3,0
        i += 1;
 b7e:	bda1                	j	9d6 <vprintf+0x4a>
 b80:	e06a                	sd	s10,0(sp)
        printptr(fd, va_arg(ap, uint64));
 b82:	008b8d13          	addi	s10,s7,8
 b86:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 b8a:	03000593          	li	a1,48
 b8e:	855a                	mv	a0,s6
 b90:	d43ff0ef          	jal	8d2 <putc>
  putc(fd, 'x');
 b94:	07800593          	li	a1,120
 b98:	855a                	mv	a0,s6
 b9a:	d39ff0ef          	jal	8d2 <putc>
 b9e:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 ba0:	00001b97          	auipc	s7,0x1
 ba4:	a70b8b93          	addi	s7,s7,-1424 # 1610 <digits>
 ba8:	03c9d793          	srli	a5,s3,0x3c
 bac:	97de                	add	a5,a5,s7
 bae:	0007c583          	lbu	a1,0(a5)
 bb2:	855a                	mv	a0,s6
 bb4:	d1fff0ef          	jal	8d2 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 bb8:	0992                	slli	s3,s3,0x4
 bba:	397d                	addiw	s2,s2,-1
 bbc:	fe0916e3          	bnez	s2,ba8 <vprintf+0x21c>
        printptr(fd, va_arg(ap, uint64));
 bc0:	8bea                	mv	s7,s10
      state = 0;
 bc2:	4981                	li	s3,0
 bc4:	6d02                	ld	s10,0(sp)
 bc6:	bd01                	j	9d6 <vprintf+0x4a>
        putc(fd, va_arg(ap, uint32));
 bc8:	008b8913          	addi	s2,s7,8
 bcc:	000bc583          	lbu	a1,0(s7)
 bd0:	855a                	mv	a0,s6
 bd2:	d01ff0ef          	jal	8d2 <putc>
 bd6:	8bca                	mv	s7,s2
      state = 0;
 bd8:	4981                	li	s3,0
 bda:	bbf5                	j	9d6 <vprintf+0x4a>
        if((s = va_arg(ap, char*)) == 0)
 bdc:	008b8993          	addi	s3,s7,8
 be0:	000bb903          	ld	s2,0(s7)
 be4:	00090f63          	beqz	s2,c02 <vprintf+0x276>
        for(; *s; s++)
 be8:	00094583          	lbu	a1,0(s2)
 bec:	c195                	beqz	a1,c10 <vprintf+0x284>
          putc(fd, *s);
 bee:	855a                	mv	a0,s6
 bf0:	ce3ff0ef          	jal	8d2 <putc>
        for(; *s; s++)
 bf4:	0905                	addi	s2,s2,1
 bf6:	00094583          	lbu	a1,0(s2)
 bfa:	f9f5                	bnez	a1,bee <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
 bfc:	8bce                	mv	s7,s3
      state = 0;
 bfe:	4981                	li	s3,0
 c00:	bbd9                	j	9d6 <vprintf+0x4a>
          s = "(null)";
 c02:	00001917          	auipc	s2,0x1
 c06:	a0690913          	addi	s2,s2,-1530 # 1608 <malloc+0x8fa>
        for(; *s; s++)
 c0a:	02800593          	li	a1,40
 c0e:	b7c5                	j	bee <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
 c10:	8bce                	mv	s7,s3
      state = 0;
 c12:	4981                	li	s3,0
 c14:	b3c9                	j	9d6 <vprintf+0x4a>
 c16:	64a6                	ld	s1,72(sp)
 c18:	79e2                	ld	s3,56(sp)
 c1a:	7a42                	ld	s4,48(sp)
 c1c:	7aa2                	ld	s5,40(sp)
 c1e:	7b02                	ld	s6,32(sp)
 c20:	6be2                	ld	s7,24(sp)
 c22:	6c42                	ld	s8,16(sp)
 c24:	6ca2                	ld	s9,8(sp)
    }
  }
}
 c26:	60e6                	ld	ra,88(sp)
 c28:	6446                	ld	s0,80(sp)
 c2a:	6906                	ld	s2,64(sp)
 c2c:	6125                	addi	sp,sp,96
 c2e:	8082                	ret

0000000000000c30 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 c30:	715d                	addi	sp,sp,-80
 c32:	ec06                	sd	ra,24(sp)
 c34:	e822                	sd	s0,16(sp)
 c36:	1000                	addi	s0,sp,32
 c38:	e010                	sd	a2,0(s0)
 c3a:	e414                	sd	a3,8(s0)
 c3c:	e818                	sd	a4,16(s0)
 c3e:	ec1c                	sd	a5,24(s0)
 c40:	03043023          	sd	a6,32(s0)
 c44:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 c48:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 c4c:	8622                	mv	a2,s0
 c4e:	d3fff0ef          	jal	98c <vprintf>
}
 c52:	60e2                	ld	ra,24(sp)
 c54:	6442                	ld	s0,16(sp)
 c56:	6161                	addi	sp,sp,80
 c58:	8082                	ret

0000000000000c5a <printf>:

void
printf(const char *fmt, ...)
{
 c5a:	711d                	addi	sp,sp,-96
 c5c:	ec06                	sd	ra,24(sp)
 c5e:	e822                	sd	s0,16(sp)
 c60:	1000                	addi	s0,sp,32
 c62:	e40c                	sd	a1,8(s0)
 c64:	e810                	sd	a2,16(s0)
 c66:	ec14                	sd	a3,24(s0)
 c68:	f018                	sd	a4,32(s0)
 c6a:	f41c                	sd	a5,40(s0)
 c6c:	03043823          	sd	a6,48(s0)
 c70:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 c74:	00840613          	addi	a2,s0,8
 c78:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 c7c:	85aa                	mv	a1,a0
 c7e:	4505                	li	a0,1
 c80:	d0dff0ef          	jal	98c <vprintf>
}
 c84:	60e2                	ld	ra,24(sp)
 c86:	6442                	ld	s0,16(sp)
 c88:	6125                	addi	sp,sp,96
 c8a:	8082                	ret

0000000000000c8c <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 c8c:	1141                	addi	sp,sp,-16
 c8e:	e422                	sd	s0,8(sp)
 c90:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
 c92:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 c96:	00001797          	auipc	a5,0x1
 c9a:	36a7b783          	ld	a5,874(a5) # 2000 <freep>
 c9e:	a02d                	j	cc8 <free+0x3c>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
 ca0:	4618                	lw	a4,8(a2)
 ca2:	9f2d                	addw	a4,a4,a1
 ca4:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 ca8:	6398                	ld	a4,0(a5)
 caa:	6310                	ld	a2,0(a4)
 cac:	a83d                	j	cea <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
 cae:	ff852703          	lw	a4,-8(a0)
 cb2:	9f31                	addw	a4,a4,a2
 cb4:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 cb6:	ff053683          	ld	a3,-16(a0)
 cba:	a091                	j	cfe <free+0x72>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 cbc:	6398                	ld	a4,0(a5)
 cbe:	00e7e463          	bltu	a5,a4,cc6 <free+0x3a>
 cc2:	00e6ea63          	bltu	a3,a4,cd6 <free+0x4a>
{
 cc6:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 cc8:	fed7fae3          	bgeu	a5,a3,cbc <free+0x30>
 ccc:	6398                	ld	a4,0(a5)
 cce:	00e6e463          	bltu	a3,a4,cd6 <free+0x4a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 cd2:	fee7eae3          	bltu	a5,a4,cc6 <free+0x3a>
  if(bp + bp->s.size == p->s.ptr){
 cd6:	ff852583          	lw	a1,-8(a0)
 cda:	6390                	ld	a2,0(a5)
 cdc:	02059813          	slli	a6,a1,0x20
 ce0:	01c85713          	srli	a4,a6,0x1c
 ce4:	9736                	add	a4,a4,a3
 ce6:	fae60de3          	beq	a2,a4,ca0 <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
 cea:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
 cee:	4790                	lw	a2,8(a5)
 cf0:	02061593          	slli	a1,a2,0x20
 cf4:	01c5d713          	srli	a4,a1,0x1c
 cf8:	973e                	add	a4,a4,a5
 cfa:	fae68ae3          	beq	a3,a4,cae <free+0x22>
    p->s.ptr = bp->s.ptr;
 cfe:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 d00:	00001717          	auipc	a4,0x1
 d04:	30f73023          	sd	a5,768(a4) # 2000 <freep>
}
 d08:	6422                	ld	s0,8(sp)
 d0a:	0141                	addi	sp,sp,16
 d0c:	8082                	ret

0000000000000d0e <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 d0e:	7139                	addi	sp,sp,-64
 d10:	fc06                	sd	ra,56(sp)
 d12:	f822                	sd	s0,48(sp)
 d14:	f426                	sd	s1,40(sp)
 d16:	ec4e                	sd	s3,24(sp)
 d18:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 d1a:	02051493          	slli	s1,a0,0x20
 d1e:	9081                	srli	s1,s1,0x20
 d20:	04bd                	addi	s1,s1,15
 d22:	8091                	srli	s1,s1,0x4
 d24:	0014899b          	addiw	s3,s1,1
 d28:	0485                	addi	s1,s1,1
  if((prevp = freep) == 0){
 d2a:	00001517          	auipc	a0,0x1
 d2e:	2d653503          	ld	a0,726(a0) # 2000 <freep>
 d32:	c915                	beqz	a0,d66 <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 d34:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 d36:	4798                	lw	a4,8(a5)
 d38:	08977a63          	bgeu	a4,s1,dcc <malloc+0xbe>
 d3c:	f04a                	sd	s2,32(sp)
 d3e:	e852                	sd	s4,16(sp)
 d40:	e456                	sd	s5,8(sp)
 d42:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
 d44:	8a4e                	mv	s4,s3
 d46:	0009871b          	sext.w	a4,s3
 d4a:	6685                	lui	a3,0x1
 d4c:	00d77363          	bgeu	a4,a3,d52 <malloc+0x44>
 d50:	6a05                	lui	s4,0x1
 d52:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 d56:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 d5a:	00001917          	auipc	s2,0x1
 d5e:	2a690913          	addi	s2,s2,678 # 2000 <freep>
  if(p == SBRK_ERROR)
 d62:	5afd                	li	s5,-1
 d64:	a081                	j	da4 <malloc+0x96>
 d66:	f04a                	sd	s2,32(sp)
 d68:	e852                	sd	s4,16(sp)
 d6a:	e456                	sd	s5,8(sp)
 d6c:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 d6e:	00001797          	auipc	a5,0x1
 d72:	2a278793          	addi	a5,a5,674 # 2010 <base>
 d76:	00001717          	auipc	a4,0x1
 d7a:	28f73523          	sd	a5,650(a4) # 2000 <freep>
 d7e:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 d80:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
 d84:	b7c1                	j	d44 <malloc+0x36>
        prevp->s.ptr = p->s.ptr;
 d86:	6398                	ld	a4,0(a5)
 d88:	e118                	sd	a4,0(a0)
 d8a:	a8a9                	j	de4 <malloc+0xd6>
  hp->s.size = nu;
 d8c:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
 d90:	0541                	addi	a0,a0,16
 d92:	efbff0ef          	jal	c8c <free>
  return freep;
 d96:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
 d9a:	c12d                	beqz	a0,dfc <malloc+0xee>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 d9c:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 d9e:	4798                	lw	a4,8(a5)
 da0:	02977263          	bgeu	a4,s1,dc4 <malloc+0xb6>
    if(p == freep)
 da4:	00093703          	ld	a4,0(s2)
 da8:	853e                	mv	a0,a5
 daa:	fef719e3          	bne	a4,a5,d9c <malloc+0x8e>
  p = sbrk(nu * sizeof(Header));
 dae:	8552                	mv	a0,s4
 db0:	9ebff0ef          	jal	79a <sbrk>
  if(p == SBRK_ERROR)
 db4:	fd551ce3          	bne	a0,s5,d8c <malloc+0x7e>
        return 0;
 db8:	4501                	li	a0,0
 dba:	7902                	ld	s2,32(sp)
 dbc:	6a42                	ld	s4,16(sp)
 dbe:	6aa2                	ld	s5,8(sp)
 dc0:	6b02                	ld	s6,0(sp)
 dc2:	a03d                	j	df0 <malloc+0xe2>
 dc4:	7902                	ld	s2,32(sp)
 dc6:	6a42                	ld	s4,16(sp)
 dc8:	6aa2                	ld	s5,8(sp)
 dca:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
 dcc:	fae48de3          	beq	s1,a4,d86 <malloc+0x78>
        p->s.size -= nunits;
 dd0:	4137073b          	subw	a4,a4,s3
 dd4:	c798                	sw	a4,8(a5)
        p += p->s.size;
 dd6:	02071693          	slli	a3,a4,0x20
 dda:	01c6d713          	srli	a4,a3,0x1c
 dde:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 de0:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 de4:	00001717          	auipc	a4,0x1
 de8:	20a73e23          	sd	a0,540(a4) # 2000 <freep>
      return (void*)(p + 1);
 dec:	01078513          	addi	a0,a5,16
  }
}
 df0:	70e2                	ld	ra,56(sp)
 df2:	7442                	ld	s0,48(sp)
 df4:	74a2                	ld	s1,40(sp)
 df6:	69e2                	ld	s3,24(sp)
 df8:	6121                	addi	sp,sp,64
 dfa:	8082                	ret
 dfc:	7902                	ld	s2,32(sp)
 dfe:	6a42                	ld	s4,16(sp)
 e00:	6aa2                	ld	s5,8(sp)
 e02:	6b02                	ld	s6,0(sp)
 e04:	b7f5                	j	df0 <malloc+0xe2>
