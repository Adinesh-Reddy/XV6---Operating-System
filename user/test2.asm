
user/_test2:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <main>:
// main
// ============================================================

int
main(void)
{
       0:	7155                	addi	sp,sp,-208
       2:	e586                	sd	ra,200(sp)
       4:	e1a2                	sd	s0,192(sp)
       6:	fd26                	sd	s1,184(sp)
       8:	f94a                	sd	s2,176(sp)
       a:	f54e                	sd	s3,168(sp)
       c:	f152                	sd	s4,160(sp)
       e:	ed56                	sd	s5,152(sp)
      10:	e95a                	sd	s6,144(sp)
      12:	e55e                	sd	s7,136(sp)
      14:	e162                	sd	s8,128(sp)
      16:	fce6                	sd	s9,120(sp)
      18:	f8ea                	sd	s10,112(sp)
      1a:	f4ee                	sd	s11,104(sp)
      1c:	0980                	addi	s0,sp,208
  printf("==============================\n");
      1e:	00001517          	auipc	a0,0x1
      22:	12250513          	addi	a0,a0,290 # 1140 <malloc+0x106>
      26:	761000ef          	jal	f86 <printf>
  printf("PA4_B: Clock eviction & swap correctness\n");
      2a:	00001517          	auipc	a0,0x1
      2e:	13650513          	addi	a0,a0,310 # 1160 <malloc+0x126>
      32:	755000ef          	jal	f86 <printf>
  printf("==============================\n\n");
      36:	00001517          	auipc	a0,0x1
      3a:	15a50513          	addi	a0,a0,346 # 1190 <malloc+0x156>
      3e:	749000ef          	jal	f86 <printf>

  printf("--- PA4_3: clock reference bit ---\n");
      42:	00001517          	auipc	a0,0x1
      46:	17650513          	addi	a0,a0,374 # 11b8 <malloc+0x17e>
      4a:	73d000ef          	jal	f86 <printf>
    int pid = getpid();
      4e:	32d000ef          	jal	b7a <getpid>
      52:	892a                	mv	s2,a0
    printf("=== test_clock: Clock Reference Bit Behavior ===\n");
      54:	00001517          	auipc	a0,0x1
      58:	18c50513          	addi	a0,a0,396 # 11e0 <malloc+0x1a6>
      5c:	72b000ef          	jal	f86 <printf>
    char *hot  = sbrk((uint64)HOT_PAGES * PAGE_SIZE_3);
      60:	6529                	lui	a0,0xa
      62:	265000ef          	jal	ac6 <sbrk>
      66:	89aa                	mv	s3,a0
    char *cold = sbrk((uint64)COLD_PAGES * PAGE_SIZE_3);
      68:	653d                	lui	a0,0xf
      6a:	25d000ef          	jal	ac6 <sbrk>
    if (hot == (char *)-1 || cold == (char *)-1) {
      6e:	57fd                	li	a5,-1
      70:	08f98f63          	beq	s3,a5,10e <main+0x10e>
      74:	872a                	mv	a4,a0
      76:	08f50c63          	beq	a0,a5,10e <main+0x10e>
      7a:	84ce                	mv	s1,s3
      7c:	66a9                	lui	a3,0xa
      7e:	96ce                	add	a3,a3,s3
      80:	87ce                	mv	a5,s3
        hot[i * PAGE_SIZE_3] = (char)(0xAA);
      82:	faa00593          	li	a1,-86
    for (int i = 0; i < HOT_PAGES; i++)
      86:	6605                	lui	a2,0x1
        hot[i * PAGE_SIZE_3] = (char)(0xAA);
      88:	00b78023          	sb	a1,0(a5)
    for (int i = 0; i < HOT_PAGES; i++)
      8c:	97b2                	add	a5,a5,a2
      8e:	fed79de3          	bne	a5,a3,88 <main+0x88>
      92:	87ba                	mv	a5,a4
      94:	663d                	lui	a2,0xf
      96:	9732                	add	a4,a4,a2
        cold[i * PAGE_SIZE_3] = (char)(0xBB);
      98:	fbb00593          	li	a1,-69
    for (int i = 0; i < COLD_PAGES; i++)
      9c:	6605                	lui	a2,0x1
        cold[i * PAGE_SIZE_3] = (char)(0xBB);
      9e:	00b78023          	sb	a1,0(a5)
    for (int i = 0; i < COLD_PAGES; i++)
      a2:	97b2                	add	a5,a5,a2
      a4:	fee79de3          	bne	a5,a4,9e <main+0x9e>
      a8:	0aa00713          	li	a4,170
        for (int i = 0; i < HOT_PAGES; i++)
      ac:	6605                	lui	a2,0x1
    for (int round = 0; round < 5; round++) {
      ae:	0af00593          	li	a1,175
    if (hot == (char *)-1 || cold == (char *)-1) {
      b2:	87a6                	mv	a5,s1
            hot[i * PAGE_SIZE_3] = (char)(0xAA + round);
      b4:	00e78023          	sb	a4,0(a5)
        for (int i = 0; i < HOT_PAGES; i++)
      b8:	97b2                	add	a5,a5,a2
      ba:	fed79de3          	bne	a5,a3,b4 <main+0xb4>
    for (int round = 0; round < 5; round++) {
      be:	2705                	addiw	a4,a4,1
      c0:	0ff77713          	zext.b	a4,a4
      c4:	feb717e3          	bne	a4,a1,b2 <main+0xb2>
    char *pressure = sbrk((uint64)PRESSURE_PAGES * PAGE_SIZE_3);
      c8:	00040537          	lui	a0,0x40
      cc:	1fb000ef          	jal	ac6 <sbrk>
    if (pressure == (char *)-1) {
      d0:	55fd                	li	a1,-1
      d2:	872a                	mv	a4,a0
    for (int i = 0; i < PRESSURE_PAGES; i++)
      d4:	4781                	li	a5,0
      d6:	6605                	lui	a2,0x1
      d8:	04000693          	li	a3,64
    if (pressure == (char *)-1) {
      dc:	04b50063          	beq	a0,a1,11c <main+0x11c>
        pressure[i * PAGE_SIZE_3] = (char)i;
      e0:	00f70023          	sb	a5,0(a4)
    for (int i = 0; i < PRESSURE_PAGES; i++)
      e4:	2785                	addiw	a5,a5,1
      e6:	9732                	add	a4,a4,a2
      e8:	fed79ce3          	bne	a5,a3,e0 <main+0xe0>
    printf("[Verifying HOT pages]\n");
      ec:	00001517          	auipc	a0,0x1
      f0:	15c50513          	addi	a0,a0,348 # 1248 <malloc+0x20e>
      f4:	693000ef          	jal	f86 <printf>
    int hot_errs = 0;
      f8:	4a81                	li	s5,0
    for (int i = 0; i < HOT_PAGES; i++) {
      fa:	4981                	li	s3,0
        if (hot[i * PAGE_SIZE_3] != expected_hot) {
      fc:	0ae00a13          	li	s4,174
            printf("  FAIL: hot page %d corrupted (got 0x%x expected 0x%x)\n",
     100:	00001c17          	auipc	s8,0x1
     104:	160c0c13          	addi	s8,s8,352 # 1260 <malloc+0x226>
    for (int i = 0; i < HOT_PAGES; i++) {
     108:	6b85                	lui	s7,0x1
     10a:	4b29                	li	s6,10
     10c:	a80d                	j	13e <main+0x13e>
        printf("FAIL: sbrk\n");
     10e:	00001517          	auipc	a0,0x1
     112:	10a50513          	addi	a0,a0,266 # 1218 <malloc+0x1de>
     116:	671000ef          	jal	f86 <printf>
        return;
     11a:	a0d9                	j	1e0 <main+0x1e0>
        printf("FAIL: sbrk for pressure\n");
     11c:	00001517          	auipc	a0,0x1
     120:	10c50513          	addi	a0,a0,268 # 1228 <malloc+0x1ee>
     124:	663000ef          	jal	f86 <printf>
        return;
     128:	a865                	j	1e0 <main+0x1e0>
            printf("  FAIL: hot page %d corrupted (got 0x%x expected 0x%x)\n",
     12a:	86d2                	mv	a3,s4
     12c:	85ce                	mv	a1,s3
     12e:	8562                	mv	a0,s8
     130:	657000ef          	jal	f86 <printf>
            hot_errs++;
     134:	2a85                	addiw	s5,s5,1
    for (int i = 0; i < HOT_PAGES; i++) {
     136:	2985                	addiw	s3,s3,1
     138:	94de                	add	s1,s1,s7
     13a:	01698763          	beq	s3,s6,148 <main+0x148>
        if (hot[i * PAGE_SIZE_3] != expected_hot) {
     13e:	0004c603          	lbu	a2,0(s1)
     142:	ff460ae3          	beq	a2,s4,136 <main+0x136>
     146:	b7d5                	j	12a <main+0x12a>
    if (hot_errs == 0)
     148:	1a0a9263          	bnez	s5,2ec <main+0x2ec>
        printf("  PASS: all %d hot pages intact\n", HOT_PAGES);
     14c:	45a9                	li	a1,10
     14e:	00001517          	auipc	a0,0x1
     152:	14a50513          	addi	a0,a0,330 # 1298 <malloc+0x25e>
     156:	631000ef          	jal	f86 <printf>
    getvmstats(pid, &st);
     15a:	f7040593          	addi	a1,s0,-144
     15e:	854a                	mv	a0,s2
     160:	27b000ef          	jal	bda <getvmstats>
    printf("\n--- VM Stats ---\n");
     164:	00001517          	auipc	a0,0x1
     168:	1b450513          	addi	a0,a0,436 # 1318 <malloc+0x2de>
     16c:	61b000ef          	jal	f86 <printf>
    printf("  page_faults      : %d\n", st.page_faults);
     170:	f7042583          	lw	a1,-144(s0)
     174:	00001517          	auipc	a0,0x1
     178:	1bc50513          	addi	a0,a0,444 # 1330 <malloc+0x2f6>
     17c:	60b000ef          	jal	f86 <printf>
    printf("  pages_evicted    : %d\n", st.pages_evicted);
     180:	f7442583          	lw	a1,-140(s0)
     184:	00001517          	auipc	a0,0x1
     188:	1cc50513          	addi	a0,a0,460 # 1350 <malloc+0x316>
     18c:	5fb000ef          	jal	f86 <printf>
    printf("  pages_swapped_out: %d\n", st.pages_swapped_out);
     190:	f7c42583          	lw	a1,-132(s0)
     194:	00001517          	auipc	a0,0x1
     198:	1dc50513          	addi	a0,a0,476 # 1370 <malloc+0x336>
     19c:	5eb000ef          	jal	f86 <printf>
    printf("  pages_swapped_in : %d\n", st.pages_swapped_in);
     1a0:	f7842583          	lw	a1,-136(s0)
     1a4:	00001517          	auipc	a0,0x1
     1a8:	1ec50513          	addi	a0,a0,492 # 1390 <malloc+0x356>
     1ac:	5db000ef          	jal	f86 <printf>
    printf("  resident_pages   : %d\n", st.resident_pages);
     1b0:	f8042583          	lw	a1,-128(s0)
     1b4:	00001517          	auipc	a0,0x1
     1b8:	1fc50513          	addi	a0,a0,508 # 13b0 <malloc+0x376>
     1bc:	5cb000ef          	jal	f86 <printf>
    if (st.pages_evicted > 0)
     1c0:	f7442783          	lw	a5,-140(s0)
     1c4:	12f05c63          	blez	a5,2fc <main+0x2fc>
        printf("PASS: evictions occurred — Clock algorithm is running\n");
     1c8:	00001517          	auipc	a0,0x1
     1cc:	20850513          	addi	a0,a0,520 # 13d0 <malloc+0x396>
     1d0:	5b7000ef          	jal	f86 <printf>
    printf("=== test_clock done ===\n");
     1d4:	00001517          	auipc	a0,0x1
     1d8:	28450513          	addi	a0,a0,644 # 1458 <malloc+0x41e>
     1dc:	5ab000ef          	jal	f86 <printf>
  test_pa4_3();

  printf("\n--- PA4_4: clock page replacement ---\n");
     1e0:	00001517          	auipc	a0,0x1
     1e4:	29850513          	addi	a0,a0,664 # 1478 <malloc+0x43e>
     1e8:	59f000ef          	jal	f86 <printf>
    int pid = getpid();
     1ec:	18f000ef          	jal	b7a <getpid>
     1f0:	89aa                	mv	s3,a0
    printf("=== test_replacement: Clock Page Replacement Test ===\n");
     1f2:	00001517          	auipc	a0,0x1
     1f6:	2ae50513          	addi	a0,a0,686 # 14a0 <malloc+0x466>
     1fa:	58d000ef          	jal	f86 <printf>
    printf("PID: %d | Frame limit: %d | Allocating: %d pages\n",
     1fe:	0c000693          	li	a3,192
     202:	04000613          	li	a2,64
     206:	85ce                	mv	a1,s3
     208:	00001517          	auipc	a0,0x1
     20c:	2d050513          	addi	a0,a0,720 # 14d8 <malloc+0x49e>
     210:	577000ef          	jal	f86 <printf>
    char *mem = sbrk((uint64)NUM_PAGES_4 * PAGE_SIZE_4);
     214:	000c0537          	lui	a0,0xc0
     218:	0af000ef          	jal	ac6 <sbrk>
     21c:	84aa                	mv	s1,a0
    if (mem == (char *)-1) {
     21e:	57fd                	li	a5,-1
     220:	0ef50563          	beq	a0,a5,30a <main+0x30a>
    getvmstats(pid, &before);
     224:	f5040593          	addi	a1,s0,-176
     228:	854e                	mv	a0,s3
     22a:	1b1000ef          	jal	bda <getvmstats>
    printf("[Phase 1] Writing %d pages sequentially...\n", NUM_PAGES_4);
     22e:	0c000593          	li	a1,192
     232:	00001517          	auipc	a0,0x1
     236:	2f650513          	addi	a0,a0,758 # 1528 <malloc+0x4ee>
     23a:	54d000ef          	jal	f86 <printf>
    for (int i = 0; i < NUM_PAGES_4; i++) {
     23e:	8926                	mv	s2,s1
    printf("[Phase 1] Writing %d pages sequentially...\n", NUM_PAGES_4);
     240:	8726                	mv	a4,s1
    for (int i = 0; i < NUM_PAGES_4; i++) {
     242:	4781                	li	a5,0
     244:	6605                	lui	a2,0x1
     246:	0c000693          	li	a3,192
        mem[i * PAGE_SIZE_4] = (char)(i & 0xFF);
     24a:	00f70023          	sb	a5,0(a4)
    for (int i = 0; i < NUM_PAGES_4; i++) {
     24e:	2785                	addiw	a5,a5,1
     250:	9732                	add	a4,a4,a2
     252:	fed79ce3          	bne	a5,a3,24a <main+0x24a>
    getvmstats(pid, &after);
     256:	f7040593          	addi	a1,s0,-144
     25a:	854e                	mv	a0,s3
     25c:	17f000ef          	jal	bda <getvmstats>
    printf("  page_faults      : %d\n", after.page_faults - before.page_faults);
     260:	f7042583          	lw	a1,-144(s0)
     264:	f5042783          	lw	a5,-176(s0)
     268:	9d9d                	subw	a1,a1,a5
     26a:	00001517          	auipc	a0,0x1
     26e:	0c650513          	addi	a0,a0,198 # 1330 <malloc+0x2f6>
     272:	515000ef          	jal	f86 <printf>
    printf("  pages_evicted    : %d\n", after.pages_evicted - before.pages_evicted);
     276:	f7442583          	lw	a1,-140(s0)
     27a:	f5442783          	lw	a5,-172(s0)
     27e:	9d9d                	subw	a1,a1,a5
     280:	00001517          	auipc	a0,0x1
     284:	0d050513          	addi	a0,a0,208 # 1350 <malloc+0x316>
     288:	4ff000ef          	jal	f86 <printf>
    printf("  pages_swapped_out: %d\n", after.pages_swapped_out - before.pages_swapped_out);
     28c:	f7c42583          	lw	a1,-132(s0)
     290:	f5c42783          	lw	a5,-164(s0)
     294:	9d9d                	subw	a1,a1,a5
     296:	00001517          	auipc	a0,0x1
     29a:	0da50513          	addi	a0,a0,218 # 1370 <malloc+0x336>
     29e:	4e9000ef          	jal	f86 <printf>
    printf("  resident_pages   : %d\n", after.resident_pages);
     2a2:	f8042583          	lw	a1,-128(s0)
     2a6:	00001517          	auipc	a0,0x1
     2aa:	10a50513          	addi	a0,a0,266 # 13b0 <malloc+0x376>
     2ae:	4d9000ef          	jal	f86 <printf>
    if (after.pages_evicted > 0)
     2b2:	f7442583          	lw	a1,-140(s0)
     2b6:	06b05163          	blez	a1,318 <main+0x318>
        printf("PASS: evictions occurred (%d)\n", after.pages_evicted);
     2ba:	00001517          	auipc	a0,0x1
     2be:	29e50513          	addi	a0,a0,670 # 1558 <malloc+0x51e>
     2c2:	4c5000ef          	jal	f86 <printf>
    printf("[Phase 2] Reading back all %d pages...\n", NUM_PAGES_4);
     2c6:	0c000593          	li	a1,192
     2ca:	00001517          	auipc	a0,0x1
     2ce:	2f650513          	addi	a0,a0,758 # 15c0 <malloc+0x586>
     2d2:	4b5000ef          	jal	f86 <printf>
    int errs = 0;
     2d6:	4a01                	li	s4,0
    for (int i = 0; i < NUM_PAGES_4; i++) {
     2d8:	4481                	li	s1,0
            printf("FAIL: page %d: expected %d got %d\n",
     2da:	00001c17          	auipc	s8,0x1
     2de:	30ec0c13          	addi	s8,s8,782 # 15e8 <malloc+0x5ae>
            if (errs > 5) { printf("  (too many errors, stopping)\n"); break; }
     2e2:	4b95                	li	s7,5
    for (int i = 0; i < NUM_PAGES_4; i++) {
     2e4:	6b05                	lui	s6,0x1
     2e6:	0c000a93          	li	s5,192
     2ea:	a091                	j	32e <main+0x32e>
        printf("  FAIL: %d hot pages corrupted — Clock may not be protecting recently used pages\n",
     2ec:	85d6                	mv	a1,s5
     2ee:	00001517          	auipc	a0,0x1
     2f2:	fd250513          	addi	a0,a0,-46 # 12c0 <malloc+0x286>
     2f6:	491000ef          	jal	f86 <printf>
     2fa:	b585                	j	15a <main+0x15a>
        printf("WARN: no evictions — increase PRESSURE_PAGES or lower FRAME_LIMIT\n");
     2fc:	00001517          	auipc	a0,0x1
     300:	11450513          	addi	a0,a0,276 # 1410 <malloc+0x3d6>
     304:	483000ef          	jal	f86 <printf>
     308:	b5f1                	j	1d4 <main+0x1d4>
        printf("FAIL: sbrk failed\n");
     30a:	00001517          	auipc	a0,0x1
     30e:	20650513          	addi	a0,a0,518 # 1510 <malloc+0x4d6>
     312:	475000ef          	jal	f86 <printf>
        return;
     316:	a859                	j	3ac <main+0x3ac>
        printf("WARN: no evictions yet — increase NUM_PAGES or lower FRAME_LIMIT\n");
     318:	00001517          	auipc	a0,0x1
     31c:	26050513          	addi	a0,a0,608 # 1578 <malloc+0x53e>
     320:	467000ef          	jal	f86 <printf>
     324:	b74d                	j	2c6 <main+0x2c6>
    for (int i = 0; i < NUM_PAGES_4; i++) {
     326:	2485                	addiw	s1,s1,1
     328:	995a                	add	s2,s2,s6
     32a:	0f548263          	beq	s1,s5,40e <main+0x40e>
        if (mem[i * PAGE_SIZE_4] != expected) {
     32e:	00094683          	lbu	a3,0(s2)
     332:	0ff4f793          	zext.b	a5,s1
     336:	fef688e3          	beq	a3,a5,326 <main+0x326>
            printf("FAIL: page %d: expected %d got %d\n",
     33a:	8626                	mv	a2,s1
     33c:	85a6                	mv	a1,s1
     33e:	8562                	mv	a0,s8
     340:	447000ef          	jal	f86 <printf>
            errs++;
     344:	2a05                	addiw	s4,s4,1
            if (errs > 5) { printf("  (too many errors, stopping)\n"); break; }
     346:	ff4bd0e3          	bge	s7,s4,326 <main+0x326>
     34a:	00001517          	auipc	a0,0x1
     34e:	2c650513          	addi	a0,a0,710 # 1610 <malloc+0x5d6>
     352:	435000ef          	jal	f86 <printf>
    getvmstats(pid, &after);
     356:	f7040593          	addi	a1,s0,-144
     35a:	854e                	mv	a0,s3
     35c:	07f000ef          	jal	bda <getvmstats>
    printf("[Phase 2 stats]\n");
     360:	00001517          	auipc	a0,0x1
     364:	31050513          	addi	a0,a0,784 # 1670 <malloc+0x636>
     368:	41f000ef          	jal	f86 <printf>
    printf("  pages_swapped_in : %d\n", after.pages_swapped_in);
     36c:	f7842583          	lw	a1,-136(s0)
     370:	00001517          	auipc	a0,0x1
     374:	02050513          	addi	a0,a0,32 # 1390 <malloc+0x356>
     378:	40f000ef          	jal	f86 <printf>
    printf("  resident_pages   : %d\n", after.resident_pages);
     37c:	f8042583          	lw	a1,-128(s0)
     380:	00001517          	auipc	a0,0x1
     384:	03050513          	addi	a0,a0,48 # 13b0 <malloc+0x376>
     388:	3ff000ef          	jal	f86 <printf>
    if (after.pages_swapped_in > 0)
     38c:	f7842583          	lw	a1,-136(s0)
     390:	08b05a63          	blez	a1,424 <main+0x424>
        printf("PASS: swap-ins occurred (%d)\n", after.pages_swapped_in);
     394:	00001517          	auipc	a0,0x1
     398:	2f450513          	addi	a0,a0,756 # 1688 <malloc+0x64e>
     39c:	3eb000ef          	jal	f86 <printf>
    printf("=== test_replacement done ===\n");
     3a0:	00001517          	auipc	a0,0x1
     3a4:	32850513          	addi	a0,a0,808 # 16c8 <malloc+0x68e>
     3a8:	3df000ef          	jal	f86 <printf>
  test_pa4_4();

  printf("\n--- PA4_6: swap correctness stress ---\n");
     3ac:	00001517          	auipc	a0,0x1
     3b0:	33c50513          	addi	a0,a0,828 # 16e8 <malloc+0x6ae>
     3b4:	3d3000ef          	jal	f86 <printf>
    int pid = getpid();
     3b8:	7c2000ef          	jal	b7a <getpid>
     3bc:	84aa                	mv	s1,a0
     3be:	f4a43023          	sd	a0,-192(s0)
    printf("=== test_swap: Swap Correctness Stress Test ===\n");
     3c2:	00001517          	auipc	a0,0x1
     3c6:	35650513          	addi	a0,a0,854 # 1718 <malloc+0x6de>
     3ca:	3bd000ef          	jal	f86 <printf>
    printf("PID: %d | %d pages | %d passes\n", pid, NUM_PAGES_6, NUM_PASSES_6);
     3ce:	468d                	li	a3,3
     3d0:	08000613          	li	a2,128
     3d4:	85a6                	mv	a1,s1
     3d6:	00001517          	auipc	a0,0x1
     3da:	37a50513          	addi	a0,a0,890 # 1750 <malloc+0x716>
     3de:	3a9000ef          	jal	f86 <printf>
    char *mem = sbrk((uint64)NUM_PAGES_6 * PAGE_SIZE_6);
     3e2:	00080537          	lui	a0,0x80
     3e6:	6e0000ef          	jal	ac6 <sbrk>
     3ea:	f2a43c23          	sd	a0,-200(s0)
    if (mem == (char *)-1) {
     3ee:	57fd                	li	a5,-1
     3f0:	08000d13          	li	s10,128
    int total_errs = 0;
     3f4:	f4043423          	sd	zero,-184(s0)
    for (int pass = 0; pass < NUM_PASSES_6; pass++) {
     3f8:	4d81                	li	s11,0
    if (mem == (char *)-1) {
     3fa:	02f50c63          	beq	a0,a5,432 <main+0x432>
        for (int i = 0; i < NUM_PAGES_6; i++)
     3fe:	6a85                	lui	s5,0x1
                printf("  ERR page %d: expected 0x%x got 0x%x\n",
     400:	00001c97          	auipc	s9,0x1
     404:	3b8c8c93          	addi	s9,s9,952 # 17b8 <malloc+0x77e>
        for (int i = 0; i < NUM_PAGES_6; i++) {
     408:	08000b93          	li	s7,128
     40c:	a28d                	j	56e <main+0x56e>
    if (errs == 0)
     40e:	f40a14e3          	bnez	s4,356 <main+0x356>
        printf("PASS: all %d pages read back correctly after eviction/swap-in\n",
     412:	0c000593          	li	a1,192
     416:	00001517          	auipc	a0,0x1
     41a:	21a50513          	addi	a0,a0,538 # 1630 <malloc+0x5f6>
     41e:	369000ef          	jal	f86 <printf>
     422:	bf15                	j	356 <main+0x356>
        printf("WARN: no swap-ins recorded\n");
     424:	00001517          	auipc	a0,0x1
     428:	28450513          	addi	a0,a0,644 # 16a8 <malloc+0x66e>
     42c:	35b000ef          	jal	f86 <printf>
     430:	bf85                	j	3a0 <main+0x3a0>
        printf("FAIL: sbrk\n");
     432:	00001517          	auipc	a0,0x1
     436:	de650513          	addi	a0,a0,-538 # 1218 <malloc+0x1de>
     43a:	34d000ef          	jal	f86 <printf>
        return;
     43e:	a2cd                	j	620 <main+0x620>
        for (int i = 0; i < NUM_PAGES_6; i++) {
     440:	2905                	addiw	s2,s2,1
     442:	99d6                	add	s3,s3,s5
     444:	249d                	addiw	s1,s1,7
     446:	0ff4f493          	zext.b	s1,s1
     44a:	0b790463          	beq	s2,s7,4f2 <main+0x4f2>
            char got = mem[i * PAGE_SIZE_6];
     44e:	0009c683          	lbu	a3,0(s3)
            if (got != expected) {
     452:	fe9687e3          	beq	a3,s1,440 <main+0x440>
                printf("  ERR page %d: expected 0x%x got 0x%x\n",
     456:	8626                	mv	a2,s1
     458:	85ca                	mv	a1,s2
     45a:	8566                	mv	a0,s9
     45c:	32b000ef          	jal	f86 <printf>
                errs++;
     460:	001a0b1b          	addiw	s6,s4,1
     464:	000b0a1b          	sext.w	s4,s6
                if (errs > 10) { printf("  (stopping early)\n"); break; }
     468:	fd4c5ce3          	bge	s8,s4,440 <main+0x440>
     46c:	00001517          	auipc	a0,0x1
     470:	37450513          	addi	a0,a0,884 # 17e0 <malloc+0x7a6>
     474:	313000ef          	jal	f86 <printf>
        total_errs += errs;
     478:	f4843783          	ld	a5,-184(s0)
     47c:	00fb07bb          	addw	a5,s6,a5
     480:	f4f43423          	sd	a5,-184(s0)
        getvmstats(pid, &st);
     484:	f7040593          	addi	a1,s0,-144
     488:	f4043503          	ld	a0,-192(s0)
     48c:	74e000ef          	jal	bda <getvmstats>
        printf("  page_faults      : %d\n", st.page_faults);
     490:	f7042583          	lw	a1,-144(s0)
     494:	00001517          	auipc	a0,0x1
     498:	e9c50513          	addi	a0,a0,-356 # 1330 <malloc+0x2f6>
     49c:	2eb000ef          	jal	f86 <printf>
        printf("  pages_evicted    : %d\n", st.pages_evicted);
     4a0:	f7442583          	lw	a1,-140(s0)
     4a4:	00001517          	auipc	a0,0x1
     4a8:	eac50513          	addi	a0,a0,-340 # 1350 <malloc+0x316>
     4ac:	2db000ef          	jal	f86 <printf>
        printf("  pages_swapped_out: %d\n", st.pages_swapped_out);
     4b0:	f7c42583          	lw	a1,-132(s0)
     4b4:	00001517          	auipc	a0,0x1
     4b8:	ebc50513          	addi	a0,a0,-324 # 1370 <malloc+0x336>
     4bc:	2cb000ef          	jal	f86 <printf>
        printf("  pages_swapped_in : %d\n", st.pages_swapped_in);
     4c0:	f7842583          	lw	a1,-136(s0)
     4c4:	00001517          	auipc	a0,0x1
     4c8:	ecc50513          	addi	a0,a0,-308 # 1390 <malloc+0x356>
     4cc:	2bb000ef          	jal	f86 <printf>
        printf("  resident_pages   : %d\n", st.resident_pages);
     4d0:	f8042583          	lw	a1,-128(s0)
     4d4:	00001517          	auipc	a0,0x1
     4d8:	edc50513          	addi	a0,a0,-292 # 13b0 <malloc+0x376>
     4dc:	2ab000ef          	jal	f86 <printf>
            printf("FAIL: pass %d had %d data errors\n", pass, errs);
     4e0:	8652                	mv	a2,s4
     4e2:	85ee                	mv	a1,s11
     4e4:	00001517          	auipc	a0,0x1
     4e8:	33c50513          	addi	a0,a0,828 # 1820 <malloc+0x7e6>
     4ec:	29b000ef          	jal	f86 <printf>
     4f0:	a885                	j	560 <main+0x560>
        getvmstats(pid, &st);
     4f2:	f7040593          	addi	a1,s0,-144
     4f6:	f4043503          	ld	a0,-192(s0)
     4fa:	6e0000ef          	jal	bda <getvmstats>
        printf("  page_faults      : %d\n", st.page_faults);
     4fe:	f7042583          	lw	a1,-144(s0)
     502:	00001517          	auipc	a0,0x1
     506:	e2e50513          	addi	a0,a0,-466 # 1330 <malloc+0x2f6>
     50a:	27d000ef          	jal	f86 <printf>
        printf("  pages_evicted    : %d\n", st.pages_evicted);
     50e:	f7442583          	lw	a1,-140(s0)
     512:	00001517          	auipc	a0,0x1
     516:	e3e50513          	addi	a0,a0,-450 # 1350 <malloc+0x316>
     51a:	26d000ef          	jal	f86 <printf>
        printf("  pages_swapped_out: %d\n", st.pages_swapped_out);
     51e:	f7c42583          	lw	a1,-132(s0)
     522:	00001517          	auipc	a0,0x1
     526:	e4e50513          	addi	a0,a0,-434 # 1370 <malloc+0x336>
     52a:	25d000ef          	jal	f86 <printf>
        printf("  pages_swapped_in : %d\n", st.pages_swapped_in);
     52e:	f7842583          	lw	a1,-136(s0)
     532:	00001517          	auipc	a0,0x1
     536:	e5e50513          	addi	a0,a0,-418 # 1390 <malloc+0x356>
     53a:	24d000ef          	jal	f86 <printf>
        printf("  resident_pages   : %d\n", st.resident_pages);
     53e:	f8042583          	lw	a1,-128(s0)
     542:	00001517          	auipc	a0,0x1
     546:	e6e50513          	addi	a0,a0,-402 # 13b0 <malloc+0x376>
     54a:	23d000ef          	jal	f86 <printf>
        if (errs == 0)
     54e:	060a1263          	bnez	s4,5b2 <main+0x5b2>
            printf("PASS: pass %d data integrity OK\n", pass);
     552:	85ee                	mv	a1,s11
     554:	00001517          	auipc	a0,0x1
     558:	2a450513          	addi	a0,a0,676 # 17f8 <malloc+0x7be>
     55c:	22b000ef          	jal	f86 <printf>
    for (int pass = 0; pass < NUM_PASSES_6; pass++) {
     560:	2d85                	addiw	s11,s11,1
     562:	2d35                	addiw	s10,s10,13
     564:	0ffd7d13          	zext.b	s10,s10
     568:	478d                	li	a5,3
     56a:	04fd8b63          	beq	s11,a5,5c0 <main+0x5c0>
        printf("\n--- Pass %d: writing patterns ---\n", pass);
     56e:	85ee                	mv	a1,s11
     570:	00001517          	auipc	a0,0x1
     574:	20050513          	addi	a0,a0,512 # 1770 <malloc+0x736>
     578:	20f000ef          	jal	f86 <printf>
        for (int i = 0; i < NUM_PAGES_6; i++)
     57c:	f80d049b          	addiw	s1,s10,-128
     580:	0ff4f493          	zext.b	s1,s1
     584:	f3843703          	ld	a4,-200(s0)
     588:	89ba                	mv	s3,a4
        printf("\n--- Pass %d: writing patterns ---\n", pass);
     58a:	87a6                	mv	a5,s1
            mem[i * PAGE_SIZE_6] = pattern_6(i, pass);
     58c:	00f70023          	sb	a5,0(a4)
        for (int i = 0; i < NUM_PAGES_6; i++)
     590:	279d                	addiw	a5,a5,7
     592:	0ff7f793          	zext.b	a5,a5
     596:	9756                	add	a4,a4,s5
     598:	ffa79ae3          	bne	a5,s10,58c <main+0x58c>
        printf("--- Pass %d: reading back ---\n", pass);
     59c:	85ee                	mv	a1,s11
     59e:	00001517          	auipc	a0,0x1
     5a2:	1fa50513          	addi	a0,a0,506 # 1798 <malloc+0x75e>
     5a6:	1e1000ef          	jal	f86 <printf>
        int errs = 0;
     5aa:	4a01                	li	s4,0
        for (int i = 0; i < NUM_PAGES_6; i++) {
     5ac:	4901                	li	s2,0
                if (errs > 10) { printf("  (stopping early)\n"); break; }
     5ae:	4c29                	li	s8,10
     5b0:	bd79                	j	44e <main+0x44e>
        total_errs += errs;
     5b2:	f4843783          	ld	a5,-184(s0)
     5b6:	00fa07bb          	addw	a5,s4,a5
     5ba:	f4f43423          	sd	a5,-184(s0)
     5be:	b70d                	j	4e0 <main+0x4e0>
    printf("\n=== Summary ===\n");
     5c0:	00001517          	auipc	a0,0x1
     5c4:	28850513          	addi	a0,a0,648 # 1848 <malloc+0x80e>
     5c8:	1bf000ef          	jal	f86 <printf>
    if (total_errs == 0)
     5cc:	f4843783          	ld	a5,-184(s0)
     5d0:	14079463          	bnez	a5,718 <main+0x718>
        printf("PASS: all passes completed with correct data\n");
     5d4:	00001517          	auipc	a0,0x1
     5d8:	28c50513          	addi	a0,a0,652 # 1860 <malloc+0x826>
     5dc:	1ab000ef          	jal	f86 <printf>
    getvmstats(pid, &st);
     5e0:	f7040593          	addi	a1,s0,-144
     5e4:	f4043503          	ld	a0,-192(s0)
     5e8:	5f2000ef          	jal	bda <getvmstats>
    if (st.pages_swapped_in > 0)
     5ec:	f7842583          	lw	a1,-136(s0)
     5f0:	12b05d63          	blez	a1,72a <main+0x72a>
        printf("PASS: pages_swapped_in = %d (swap-in works)\n", st.pages_swapped_in);
     5f4:	00001517          	auipc	a0,0x1
     5f8:	2cc50513          	addi	a0,a0,716 # 18c0 <malloc+0x886>
     5fc:	18b000ef          	jal	f86 <printf>
    if (st.pages_swapped_out > 0)
     600:	f7c42583          	lw	a1,-132(s0)
     604:	12b05a63          	blez	a1,738 <main+0x738>
        printf("PASS: pages_swapped_out = %d (swap-out works)\n", st.pages_swapped_out);
     608:	00001517          	auipc	a0,0x1
     60c:	32850513          	addi	a0,a0,808 # 1930 <malloc+0x8f6>
     610:	177000ef          	jal	f86 <printf>
    printf("=== test_swap done ===\n");
     614:	00001517          	auipc	a0,0x1
     618:	36c50513          	addi	a0,a0,876 # 1980 <malloc+0x946>
     61c:	16b000ef          	jal	f86 <printf>
  test_pa4_6();

  printf("\n--- PA4_8: page replacement sentinels ---\n");
     620:	00001517          	auipc	a0,0x1
     624:	37850513          	addi	a0,a0,888 # 1998 <malloc+0x95e>
     628:	15f000ef          	jal	f86 <printf>
    printf("=== Test 3: Page replacement (MAXFRAMES=%d, TOTAL=%d) ===\n",
     62c:	04800613          	li	a2,72
     630:	04000593          	li	a1,64
     634:	00001517          	auipc	a0,0x1
     638:	39450513          	addi	a0,a0,916 # 19c8 <malloc+0x98e>
     63c:	14b000ef          	jal	f86 <printf>
    int pid = getpid();
     640:	53a000ef          	jal	b7a <getpid>
     644:	8aaa                	mv	s5,a0
    char *mem = sbrklazy(TOTAL_PAGES_8 * PAGE_SIZE_8);
     646:	00048537          	lui	a0,0x48
     64a:	492000ef          	jal	adc <sbrklazy>
     64e:	84aa                	mv	s1,a0
    if (mem == (char *)-1) { printf("FAIL: sbrk\n"); return; }
     650:	57fd                	li	a5,-1
     652:	0ef50a63          	beq	a0,a5,746 <main+0x746>
    getvmstats(pid, &s0);
     656:	f5040593          	addi	a1,s0,-176
     65a:	8556                	mv	a0,s5
     65c:	57e000ef          	jal	bda <getvmstats>
    printf("Writing %d pages...\n", TOTAL_PAGES_8);
     660:	04800593          	li	a1,72
     664:	00001517          	auipc	a0,0x1
     668:	3a450513          	addi	a0,a0,932 # 1a08 <malloc+0x9ce>
     66c:	11b000ef          	jal	f86 <printf>
    for (int i = 0; i < TOTAL_PAGES_8; i++) {
     670:	8926                	mv	s2,s1
    printf("Writing %d pages...\n", TOTAL_PAGES_8);
     672:	8726                	mv	a4,s1
     674:	4785                	li	a5,1
    for (int i = 0; i < TOTAL_PAGES_8; i++) {
     676:	6605                	lui	a2,0x1
     678:	04900693          	li	a3,73
        mem[i * PAGE_SIZE_8] = (char)(i + 1);   // sentinel = page_index+1
     67c:	00f70023          	sb	a5,0(a4)
    for (int i = 0; i < TOTAL_PAGES_8; i++) {
     680:	0785                	addi	a5,a5,1
     682:	9732                	add	a4,a4,a2
     684:	fed79ce3          	bne	a5,a3,67c <main+0x67c>
    getvmstats(pid, &s1);
     688:	f7040593          	addi	a1,s0,-144
     68c:	8556                	mv	a0,s5
     68e:	54c000ef          	jal	bda <getvmstats>
    printf("[repl] %s faults=%d evicted=%d sout=%d sin=%d resident=%d\n",
     692:	f8042803          	lw	a6,-128(s0)
     696:	f7842783          	lw	a5,-136(s0)
     69a:	f7c42703          	lw	a4,-132(s0)
     69e:	f7442683          	lw	a3,-140(s0)
     6a2:	f7042603          	lw	a2,-144(s0)
     6a6:	00001597          	auipc	a1,0x1
     6aa:	37a58593          	addi	a1,a1,890 # 1a20 <malloc+0x9e6>
     6ae:	00001517          	auipc	a0,0x1
     6b2:	38a50513          	addi	a0,a0,906 # 1a38 <malloc+0x9fe>
     6b6:	0d1000ef          	jal	f86 <printf>
    int evictions = s1.pages_evicted - s0.pages_evicted;
     6ba:	f7442483          	lw	s1,-140(s0)
     6be:	f5442783          	lw	a5,-172(s0)
     6c2:	9c9d                	subw	s1,s1,a5
    if (evictions >= EXTRA_8)
     6c4:	479d                	li	a5,7
     6c6:	0897d763          	bge	a5,s1,754 <main+0x754>
        printf("  PASS: at least %d evictions occurred (%d)\n", EXTRA_8, evictions);
     6ca:	8626                	mv	a2,s1
     6cc:	45a1                	li	a1,8
     6ce:	00001517          	auipc	a0,0x1
     6d2:	3aa50513          	addi	a0,a0,938 # 1a78 <malloc+0xa3e>
     6d6:	0b1000ef          	jal	f86 <printf>
    if (s1.pages_swapped_out >= evictions)
     6da:	f7c42583          	lw	a1,-132(s0)
     6de:	0895c463          	blt	a1,s1,766 <main+0x766>
        printf("  PASS: pages_swapped_out=%d >= evictions=%d\n",
     6e2:	8626                	mv	a2,s1
     6e4:	00001517          	auipc	a0,0x1
     6e8:	3f450513          	addi	a0,a0,1012 # 1ad8 <malloc+0xa9e>
     6ec:	09b000ef          	jal	f86 <printf>
    printf("Re-reading all %d pages (checking sentinels)...\n", TOTAL_PAGES_8);
     6f0:	04800593          	li	a1,72
     6f4:	00001517          	auipc	a0,0x1
     6f8:	43c50513          	addi	a0,a0,1084 # 1b30 <malloc+0xaf6>
     6fc:	08b000ef          	jal	f86 <printf>
    int swap_in_before = s1.pages_swapped_in;
     700:	f7842c03          	lw	s8,-136(s0)
     704:	4485                	li	s1,1
    int errors = 0;
     706:	4981                	li	s3,0
            printf("  FAIL: page %d: expected %d got %d\n", i, (int)expected, (int)got);
     708:	00001b97          	auipc	s7,0x1
     70c:	460b8b93          	addi	s7,s7,1120 # 1b68 <malloc+0xb2e>
    for (int i = 0; i < TOTAL_PAGES_8; i++) {
     710:	6b05                	lui	s6,0x1
     712:	04900a13          	li	s4,73
     716:	a8a5                	j	78e <main+0x78e>
        printf("FAIL: total data errors across all passes: %d\n", total_errs);
     718:	f4843583          	ld	a1,-184(s0)
     71c:	00001517          	auipc	a0,0x1
     720:	17450513          	addi	a0,a0,372 # 1890 <malloc+0x856>
     724:	063000ef          	jal	f86 <printf>
     728:	bd65                	j	5e0 <main+0x5e0>
        printf("FAIL: pages_swapped_in == 0 — swap-in not being tracked\n");
     72a:	00001517          	auipc	a0,0x1
     72e:	1c650513          	addi	a0,a0,454 # 18f0 <malloc+0x8b6>
     732:	055000ef          	jal	f86 <printf>
     736:	b5e9                	j	600 <main+0x600>
        printf("FAIL: pages_swapped_out == 0\n");
     738:	00001517          	auipc	a0,0x1
     73c:	22850513          	addi	a0,a0,552 # 1960 <malloc+0x926>
     740:	047000ef          	jal	f86 <printf>
     744:	bdc1                	j	614 <main+0x614>
    if (mem == (char *)-1) { printf("FAIL: sbrk\n"); return; }
     746:	00001517          	auipc	a0,0x1
     74a:	ad250513          	addi	a0,a0,-1326 # 1218 <malloc+0x1de>
     74e:	039000ef          	jal	f86 <printf>
     752:	a8c9                	j	824 <main+0x824>
        printf("  FAIL: expected >= %d evictions, got %d\n", EXTRA_8, evictions);
     754:	8626                	mv	a2,s1
     756:	45a1                	li	a1,8
     758:	00001517          	auipc	a0,0x1
     75c:	35050513          	addi	a0,a0,848 # 1aa8 <malloc+0xa6e>
     760:	027000ef          	jal	f86 <printf>
     764:	bf9d                	j	6da <main+0x6da>
        printf("  WARN: swapped_out=%d < evictions=%d\n",
     766:	8626                	mv	a2,s1
     768:	00001517          	auipc	a0,0x1
     76c:	3a050513          	addi	a0,a0,928 # 1b08 <malloc+0xace>
     770:	017000ef          	jal	f86 <printf>
     774:	bfb5                	j	6f0 <main+0x6f0>
            printf("  FAIL: page %d: expected %d got %d\n", i, (int)expected, (int)got);
     776:	0004861b          	sext.w	a2,s1
     77a:	fff4859b          	addiw	a1,s1,-1
     77e:	855e                	mv	a0,s7
     780:	007000ef          	jal	f86 <printf>
            errors++;
     784:	2985                	addiw	s3,s3,1
    for (int i = 0; i < TOTAL_PAGES_8; i++) {
     786:	0485                	addi	s1,s1,1
     788:	995a                	add	s2,s2,s6
     78a:	01448963          	beq	s1,s4,79c <main+0x79c>
        char got = mem[i * PAGE_SIZE_8];
     78e:	00094683          	lbu	a3,0(s2)
        if (got != expected) {
     792:	0ff4f793          	zext.b	a5,s1
     796:	fef688e3          	beq	a3,a5,786 <main+0x786>
     79a:	bff1                	j	776 <main+0x776>
    getvmstats(pid, &s1);
     79c:	f7040593          	addi	a1,s0,-144
     7a0:	8556                	mv	a0,s5
     7a2:	438000ef          	jal	bda <getvmstats>
    printf("[repl] %s faults=%d evicted=%d sout=%d sin=%d resident=%d\n",
     7a6:	f8042803          	lw	a6,-128(s0)
     7aa:	f7842783          	lw	a5,-136(s0)
     7ae:	f7c42703          	lw	a4,-132(s0)
     7b2:	f7442683          	lw	a3,-140(s0)
     7b6:	f7042603          	lw	a2,-144(s0)
     7ba:	00001597          	auipc	a1,0x1
     7be:	3d658593          	addi	a1,a1,982 # 1b90 <malloc+0xb56>
     7c2:	00001517          	auipc	a0,0x1
     7c6:	27650513          	addi	a0,a0,630 # 1a38 <malloc+0x9fe>
     7ca:	7bc000ef          	jal	f86 <printf>
    int swap_ins = s1.pages_swapped_in - swap_in_before;
     7ce:	f7842583          	lw	a1,-136(s0)
     7d2:	418585bb          	subw	a1,a1,s8
    if (swap_ins > 0)
     7d6:	06b05063          	blez	a1,836 <main+0x836>
        printf("  PASS: %d swap-ins occurred during re-read\n", swap_ins);
     7da:	00001517          	auipc	a0,0x1
     7de:	3d650513          	addi	a0,a0,982 # 1bb0 <malloc+0xb76>
     7e2:	7a4000ef          	jal	f86 <printf>
    if (errors == 0)
     7e6:	04099f63          	bnez	s3,844 <main+0x844>
        printf("  PASS: all %d page sentinels intact (data survives eviction)\n", TOTAL_PAGES_8);
     7ea:	04800593          	li	a1,72
     7ee:	00001517          	auipc	a0,0x1
     7f2:	43a50513          	addi	a0,a0,1082 # 1c28 <malloc+0xbee>
     7f6:	790000ef          	jal	f86 <printf>
    if (s1.resident_pages <= MAXFRAMES_8)
     7fa:	f8042583          	lw	a1,-128(s0)
     7fe:	04000793          	li	a5,64
     802:	04b7c963          	blt	a5,a1,854 <main+0x854>
        printf("  PASS: resident_pages=%d <= MAXFRAMES=%d\n",
     806:	04000613          	li	a2,64
     80a:	00001517          	auipc	a0,0x1
     80e:	48650513          	addi	a0,a0,1158 # 1c90 <malloc+0xc56>
     812:	774000ef          	jal	f86 <printf>
    printf("=== Test 3 done (errors=%d) ===\n", errors);
     816:	85ce                	mv	a1,s3
     818:	00001517          	auipc	a0,0x1
     81c:	4e850513          	addi	a0,a0,1256 # 1d00 <malloc+0xcc6>
     820:	766000ef          	jal	f86 <printf>
  test_pa4_8();

  printf("\nPA4_B done.\n");
     824:	00001517          	auipc	a0,0x1
     828:	50450513          	addi	a0,a0,1284 # 1d28 <malloc+0xcee>
     82c:	75a000ef          	jal	f86 <printf>
  exit(0);
     830:	4501                	li	a0,0
     832:	2c8000ef          	jal	afa <exit>
        printf("  WARN: 0 swap-ins – either pages still resident or stat not updated\n");
     836:	00001517          	auipc	a0,0x1
     83a:	3aa50513          	addi	a0,a0,938 # 1be0 <malloc+0xba6>
     83e:	748000ef          	jal	f86 <printf>
     842:	b755                	j	7e6 <main+0x7e6>
        printf("  FAIL: %d data corruption(s) detected\n", errors);
     844:	85ce                	mv	a1,s3
     846:	00001517          	auipc	a0,0x1
     84a:	42250513          	addi	a0,a0,1058 # 1c68 <malloc+0xc2e>
     84e:	738000ef          	jal	f86 <printf>
     852:	b765                	j	7fa <main+0x7fa>
        printf("  FAIL: resident_pages=%d > MAXFRAMES=%d (over-committed)\n",
     854:	04000613          	li	a2,64
     858:	00001517          	auipc	a0,0x1
     85c:	46850513          	addi	a0,a0,1128 # 1cc0 <malloc+0xc86>
     860:	726000ef          	jal	f86 <printf>
     864:	bf4d                	j	816 <main+0x816>

0000000000000866 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
     866:	1141                	addi	sp,sp,-16
     868:	e406                	sd	ra,8(sp)
     86a:	e022                	sd	s0,0(sp)
     86c:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
     86e:	f92ff0ef          	jal	0 <main>
  exit(r);
     872:	288000ef          	jal	afa <exit>

0000000000000876 <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
     876:	1141                	addi	sp,sp,-16
     878:	e422                	sd	s0,8(sp)
     87a:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
     87c:	87aa                	mv	a5,a0
     87e:	0585                	addi	a1,a1,1
     880:	0785                	addi	a5,a5,1
     882:	fff5c703          	lbu	a4,-1(a1)
     886:	fee78fa3          	sb	a4,-1(a5)
     88a:	fb75                	bnez	a4,87e <strcpy+0x8>
    ;
  return os;
}
     88c:	6422                	ld	s0,8(sp)
     88e:	0141                	addi	sp,sp,16
     890:	8082                	ret

0000000000000892 <strcmp>:

int
strcmp(const char *p, const char *q)
{
     892:	1141                	addi	sp,sp,-16
     894:	e422                	sd	s0,8(sp)
     896:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
     898:	00054783          	lbu	a5,0(a0)
     89c:	cb91                	beqz	a5,8b0 <strcmp+0x1e>
     89e:	0005c703          	lbu	a4,0(a1)
     8a2:	00f71763          	bne	a4,a5,8b0 <strcmp+0x1e>
    p++, q++;
     8a6:	0505                	addi	a0,a0,1
     8a8:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
     8aa:	00054783          	lbu	a5,0(a0)
     8ae:	fbe5                	bnez	a5,89e <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
     8b0:	0005c503          	lbu	a0,0(a1)
}
     8b4:	40a7853b          	subw	a0,a5,a0
     8b8:	6422                	ld	s0,8(sp)
     8ba:	0141                	addi	sp,sp,16
     8bc:	8082                	ret

00000000000008be <strlen>:

uint
strlen(const char *s)
{
     8be:	1141                	addi	sp,sp,-16
     8c0:	e422                	sd	s0,8(sp)
     8c2:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
     8c4:	00054783          	lbu	a5,0(a0)
     8c8:	cf91                	beqz	a5,8e4 <strlen+0x26>
     8ca:	0505                	addi	a0,a0,1
     8cc:	87aa                	mv	a5,a0
     8ce:	86be                	mv	a3,a5
     8d0:	0785                	addi	a5,a5,1
     8d2:	fff7c703          	lbu	a4,-1(a5)
     8d6:	ff65                	bnez	a4,8ce <strlen+0x10>
     8d8:	40a6853b          	subw	a0,a3,a0
     8dc:	2505                	addiw	a0,a0,1
    ;
  return n;
}
     8de:	6422                	ld	s0,8(sp)
     8e0:	0141                	addi	sp,sp,16
     8e2:	8082                	ret
  for(n = 0; s[n]; n++)
     8e4:	4501                	li	a0,0
     8e6:	bfe5                	j	8de <strlen+0x20>

00000000000008e8 <memset>:

void*
memset(void *dst, int c, uint n)
{
     8e8:	1141                	addi	sp,sp,-16
     8ea:	e422                	sd	s0,8(sp)
     8ec:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
     8ee:	ca19                	beqz	a2,904 <memset+0x1c>
     8f0:	87aa                	mv	a5,a0
     8f2:	1602                	slli	a2,a2,0x20
     8f4:	9201                	srli	a2,a2,0x20
     8f6:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
     8fa:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
     8fe:	0785                	addi	a5,a5,1
     900:	fee79de3          	bne	a5,a4,8fa <memset+0x12>
  }
  return dst;
}
     904:	6422                	ld	s0,8(sp)
     906:	0141                	addi	sp,sp,16
     908:	8082                	ret

000000000000090a <strchr>:

char*
strchr(const char *s, char c)
{
     90a:	1141                	addi	sp,sp,-16
     90c:	e422                	sd	s0,8(sp)
     90e:	0800                	addi	s0,sp,16
  for(; *s; s++)
     910:	00054783          	lbu	a5,0(a0)
     914:	cb99                	beqz	a5,92a <strchr+0x20>
    if(*s == c)
     916:	00f58763          	beq	a1,a5,924 <strchr+0x1a>
  for(; *s; s++)
     91a:	0505                	addi	a0,a0,1
     91c:	00054783          	lbu	a5,0(a0)
     920:	fbfd                	bnez	a5,916 <strchr+0xc>
      return (char*)s;
  return 0;
     922:	4501                	li	a0,0
}
     924:	6422                	ld	s0,8(sp)
     926:	0141                	addi	sp,sp,16
     928:	8082                	ret
  return 0;
     92a:	4501                	li	a0,0
     92c:	bfe5                	j	924 <strchr+0x1a>

000000000000092e <gets>:

char*
gets(char *buf, int max)
{
     92e:	711d                	addi	sp,sp,-96
     930:	ec86                	sd	ra,88(sp)
     932:	e8a2                	sd	s0,80(sp)
     934:	e4a6                	sd	s1,72(sp)
     936:	e0ca                	sd	s2,64(sp)
     938:	fc4e                	sd	s3,56(sp)
     93a:	f852                	sd	s4,48(sp)
     93c:	f456                	sd	s5,40(sp)
     93e:	f05a                	sd	s6,32(sp)
     940:	ec5e                	sd	s7,24(sp)
     942:	1080                	addi	s0,sp,96
     944:	8baa                	mv	s7,a0
     946:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
     948:	892a                	mv	s2,a0
     94a:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
     94c:	4aa9                	li	s5,10
     94e:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
     950:	89a6                	mv	s3,s1
     952:	2485                	addiw	s1,s1,1
     954:	0344d663          	bge	s1,s4,980 <gets+0x52>
    cc = read(0, &c, 1);
     958:	4605                	li	a2,1
     95a:	faf40593          	addi	a1,s0,-81
     95e:	4501                	li	a0,0
     960:	1b2000ef          	jal	b12 <read>
    if(cc < 1)
     964:	00a05e63          	blez	a0,980 <gets+0x52>
    buf[i++] = c;
     968:	faf44783          	lbu	a5,-81(s0)
     96c:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
     970:	01578763          	beq	a5,s5,97e <gets+0x50>
     974:	0905                	addi	s2,s2,1
     976:	fd679de3          	bne	a5,s6,950 <gets+0x22>
    buf[i++] = c;
     97a:	89a6                	mv	s3,s1
     97c:	a011                	j	980 <gets+0x52>
     97e:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
     980:	99de                	add	s3,s3,s7
     982:	00098023          	sb	zero,0(s3)
  return buf;
}
     986:	855e                	mv	a0,s7
     988:	60e6                	ld	ra,88(sp)
     98a:	6446                	ld	s0,80(sp)
     98c:	64a6                	ld	s1,72(sp)
     98e:	6906                	ld	s2,64(sp)
     990:	79e2                	ld	s3,56(sp)
     992:	7a42                	ld	s4,48(sp)
     994:	7aa2                	ld	s5,40(sp)
     996:	7b02                	ld	s6,32(sp)
     998:	6be2                	ld	s7,24(sp)
     99a:	6125                	addi	sp,sp,96
     99c:	8082                	ret

000000000000099e <stat>:

int
stat(const char *n, struct stat *st)
{
     99e:	1101                	addi	sp,sp,-32
     9a0:	ec06                	sd	ra,24(sp)
     9a2:	e822                	sd	s0,16(sp)
     9a4:	e04a                	sd	s2,0(sp)
     9a6:	1000                	addi	s0,sp,32
     9a8:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
     9aa:	4581                	li	a1,0
     9ac:	18e000ef          	jal	b3a <open>
  if(fd < 0)
     9b0:	02054263          	bltz	a0,9d4 <stat+0x36>
     9b4:	e426                	sd	s1,8(sp)
     9b6:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
     9b8:	85ca                	mv	a1,s2
     9ba:	198000ef          	jal	b52 <fstat>
     9be:	892a                	mv	s2,a0
  close(fd);
     9c0:	8526                	mv	a0,s1
     9c2:	160000ef          	jal	b22 <close>
  return r;
     9c6:	64a2                	ld	s1,8(sp)
}
     9c8:	854a                	mv	a0,s2
     9ca:	60e2                	ld	ra,24(sp)
     9cc:	6442                	ld	s0,16(sp)
     9ce:	6902                	ld	s2,0(sp)
     9d0:	6105                	addi	sp,sp,32
     9d2:	8082                	ret
    return -1;
     9d4:	597d                	li	s2,-1
     9d6:	bfcd                	j	9c8 <stat+0x2a>

00000000000009d8 <atoi>:

int
atoi(const char *s)
{
     9d8:	1141                	addi	sp,sp,-16
     9da:	e422                	sd	s0,8(sp)
     9dc:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
     9de:	00054683          	lbu	a3,0(a0)
     9e2:	fd06879b          	addiw	a5,a3,-48 # 9fd0 <base+0x7fc0>
     9e6:	0ff7f793          	zext.b	a5,a5
     9ea:	4625                	li	a2,9
     9ec:	02f66863          	bltu	a2,a5,a1c <atoi+0x44>
     9f0:	872a                	mv	a4,a0
  n = 0;
     9f2:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
     9f4:	0705                	addi	a4,a4,1
     9f6:	0025179b          	slliw	a5,a0,0x2
     9fa:	9fa9                	addw	a5,a5,a0
     9fc:	0017979b          	slliw	a5,a5,0x1
     a00:	9fb5                	addw	a5,a5,a3
     a02:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
     a06:	00074683          	lbu	a3,0(a4)
     a0a:	fd06879b          	addiw	a5,a3,-48
     a0e:	0ff7f793          	zext.b	a5,a5
     a12:	fef671e3          	bgeu	a2,a5,9f4 <atoi+0x1c>
  return n;
}
     a16:	6422                	ld	s0,8(sp)
     a18:	0141                	addi	sp,sp,16
     a1a:	8082                	ret
  n = 0;
     a1c:	4501                	li	a0,0
     a1e:	bfe5                	j	a16 <atoi+0x3e>

0000000000000a20 <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
     a20:	1141                	addi	sp,sp,-16
     a22:	e422                	sd	s0,8(sp)
     a24:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
     a26:	02b57463          	bgeu	a0,a1,a4e <memmove+0x2e>
    while(n-- > 0)
     a2a:	00c05f63          	blez	a2,a48 <memmove+0x28>
     a2e:	1602                	slli	a2,a2,0x20
     a30:	9201                	srli	a2,a2,0x20
     a32:	00c507b3          	add	a5,a0,a2
  dst = vdst;
     a36:	872a                	mv	a4,a0
      *dst++ = *src++;
     a38:	0585                	addi	a1,a1,1
     a3a:	0705                	addi	a4,a4,1
     a3c:	fff5c683          	lbu	a3,-1(a1)
     a40:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
     a44:	fef71ae3          	bne	a4,a5,a38 <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
     a48:	6422                	ld	s0,8(sp)
     a4a:	0141                	addi	sp,sp,16
     a4c:	8082                	ret
    dst += n;
     a4e:	00c50733          	add	a4,a0,a2
    src += n;
     a52:	95b2                	add	a1,a1,a2
    while(n-- > 0)
     a54:	fec05ae3          	blez	a2,a48 <memmove+0x28>
     a58:	fff6079b          	addiw	a5,a2,-1 # fff <free+0x47>
     a5c:	1782                	slli	a5,a5,0x20
     a5e:	9381                	srli	a5,a5,0x20
     a60:	fff7c793          	not	a5,a5
     a64:	97ba                	add	a5,a5,a4
      *--dst = *--src;
     a66:	15fd                	addi	a1,a1,-1
     a68:	177d                	addi	a4,a4,-1
     a6a:	0005c683          	lbu	a3,0(a1)
     a6e:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
     a72:	fee79ae3          	bne	a5,a4,a66 <memmove+0x46>
     a76:	bfc9                	j	a48 <memmove+0x28>

0000000000000a78 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
     a78:	1141                	addi	sp,sp,-16
     a7a:	e422                	sd	s0,8(sp)
     a7c:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
     a7e:	ca05                	beqz	a2,aae <memcmp+0x36>
     a80:	fff6069b          	addiw	a3,a2,-1
     a84:	1682                	slli	a3,a3,0x20
     a86:	9281                	srli	a3,a3,0x20
     a88:	0685                	addi	a3,a3,1
     a8a:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
     a8c:	00054783          	lbu	a5,0(a0)
     a90:	0005c703          	lbu	a4,0(a1)
     a94:	00e79863          	bne	a5,a4,aa4 <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
     a98:	0505                	addi	a0,a0,1
    p2++;
     a9a:	0585                	addi	a1,a1,1
  while (n-- > 0) {
     a9c:	fed518e3          	bne	a0,a3,a8c <memcmp+0x14>
  }
  return 0;
     aa0:	4501                	li	a0,0
     aa2:	a019                	j	aa8 <memcmp+0x30>
      return *p1 - *p2;
     aa4:	40e7853b          	subw	a0,a5,a4
}
     aa8:	6422                	ld	s0,8(sp)
     aaa:	0141                	addi	sp,sp,16
     aac:	8082                	ret
  return 0;
     aae:	4501                	li	a0,0
     ab0:	bfe5                	j	aa8 <memcmp+0x30>

0000000000000ab2 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
     ab2:	1141                	addi	sp,sp,-16
     ab4:	e406                	sd	ra,8(sp)
     ab6:	e022                	sd	s0,0(sp)
     ab8:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
     aba:	f67ff0ef          	jal	a20 <memmove>
}
     abe:	60a2                	ld	ra,8(sp)
     ac0:	6402                	ld	s0,0(sp)
     ac2:	0141                	addi	sp,sp,16
     ac4:	8082                	ret

0000000000000ac6 <sbrk>:

char *
sbrk(int n) {
     ac6:	1141                	addi	sp,sp,-16
     ac8:	e406                	sd	ra,8(sp)
     aca:	e022                	sd	s0,0(sp)
     acc:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
     ace:	4585                	li	a1,1
     ad0:	0b2000ef          	jal	b82 <sys_sbrk>
}
     ad4:	60a2                	ld	ra,8(sp)
     ad6:	6402                	ld	s0,0(sp)
     ad8:	0141                	addi	sp,sp,16
     ada:	8082                	ret

0000000000000adc <sbrklazy>:

char *
sbrklazy(int n) {
     adc:	1141                	addi	sp,sp,-16
     ade:	e406                	sd	ra,8(sp)
     ae0:	e022                	sd	s0,0(sp)
     ae2:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
     ae4:	4589                	li	a1,2
     ae6:	09c000ef          	jal	b82 <sys_sbrk>
}
     aea:	60a2                	ld	ra,8(sp)
     aec:	6402                	ld	s0,0(sp)
     aee:	0141                	addi	sp,sp,16
     af0:	8082                	ret

0000000000000af2 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
     af2:	4885                	li	a7,1
 ecall
     af4:	00000073          	ecall
 ret
     af8:	8082                	ret

0000000000000afa <exit>:
.global exit
exit:
 li a7, SYS_exit
     afa:	4889                	li	a7,2
 ecall
     afc:	00000073          	ecall
 ret
     b00:	8082                	ret

0000000000000b02 <wait>:
.global wait
wait:
 li a7, SYS_wait
     b02:	488d                	li	a7,3
 ecall
     b04:	00000073          	ecall
 ret
     b08:	8082                	ret

0000000000000b0a <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
     b0a:	4891                	li	a7,4
 ecall
     b0c:	00000073          	ecall
 ret
     b10:	8082                	ret

0000000000000b12 <read>:
.global read
read:
 li a7, SYS_read
     b12:	4895                	li	a7,5
 ecall
     b14:	00000073          	ecall
 ret
     b18:	8082                	ret

0000000000000b1a <write>:
.global write
write:
 li a7, SYS_write
     b1a:	48c1                	li	a7,16
 ecall
     b1c:	00000073          	ecall
 ret
     b20:	8082                	ret

0000000000000b22 <close>:
.global close
close:
 li a7, SYS_close
     b22:	48d5                	li	a7,21
 ecall
     b24:	00000073          	ecall
 ret
     b28:	8082                	ret

0000000000000b2a <kill>:
.global kill
kill:
 li a7, SYS_kill
     b2a:	4899                	li	a7,6
 ecall
     b2c:	00000073          	ecall
 ret
     b30:	8082                	ret

0000000000000b32 <exec>:
.global exec
exec:
 li a7, SYS_exec
     b32:	489d                	li	a7,7
 ecall
     b34:	00000073          	ecall
 ret
     b38:	8082                	ret

0000000000000b3a <open>:
.global open
open:
 li a7, SYS_open
     b3a:	48bd                	li	a7,15
 ecall
     b3c:	00000073          	ecall
 ret
     b40:	8082                	ret

0000000000000b42 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
     b42:	48c5                	li	a7,17
 ecall
     b44:	00000073          	ecall
 ret
     b48:	8082                	ret

0000000000000b4a <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
     b4a:	48c9                	li	a7,18
 ecall
     b4c:	00000073          	ecall
 ret
     b50:	8082                	ret

0000000000000b52 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
     b52:	48a1                	li	a7,8
 ecall
     b54:	00000073          	ecall
 ret
     b58:	8082                	ret

0000000000000b5a <link>:
.global link
link:
 li a7, SYS_link
     b5a:	48cd                	li	a7,19
 ecall
     b5c:	00000073          	ecall
 ret
     b60:	8082                	ret

0000000000000b62 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
     b62:	48d1                	li	a7,20
 ecall
     b64:	00000073          	ecall
 ret
     b68:	8082                	ret

0000000000000b6a <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
     b6a:	48a5                	li	a7,9
 ecall
     b6c:	00000073          	ecall
 ret
     b70:	8082                	ret

0000000000000b72 <dup>:
.global dup
dup:
 li a7, SYS_dup
     b72:	48a9                	li	a7,10
 ecall
     b74:	00000073          	ecall
 ret
     b78:	8082                	ret

0000000000000b7a <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
     b7a:	48ad                	li	a7,11
 ecall
     b7c:	00000073          	ecall
 ret
     b80:	8082                	ret

0000000000000b82 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
     b82:	48b1                	li	a7,12
 ecall
     b84:	00000073          	ecall
 ret
     b88:	8082                	ret

0000000000000b8a <pause>:
.global pause
pause:
 li a7, SYS_pause
     b8a:	48b5                	li	a7,13
 ecall
     b8c:	00000073          	ecall
 ret
     b90:	8082                	ret

0000000000000b92 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
     b92:	48b9                	li	a7,14
 ecall
     b94:	00000073          	ecall
 ret
     b98:	8082                	ret

0000000000000b9a <hello>:
.global hello
hello:
 li a7, SYS_hello
     b9a:	48d9                	li	a7,22
 ecall
     b9c:	00000073          	ecall
 ret
     ba0:	8082                	ret

0000000000000ba2 <getpid2>:
.global getpid2
getpid2:
 li a7, SYS_getpid2
     ba2:	48dd                	li	a7,23
 ecall
     ba4:	00000073          	ecall
 ret
     ba8:	8082                	ret

0000000000000baa <getppid>:
.global getppid
getppid:
 li a7, SYS_getppid
     baa:	48e1                	li	a7,24
 ecall
     bac:	00000073          	ecall
 ret
     bb0:	8082                	ret

0000000000000bb2 <getnumchild>:
.global getnumchild
getnumchild:
 li a7, SYS_getnumchild
     bb2:	48e5                	li	a7,25
 ecall
     bb4:	00000073          	ecall
 ret
     bb8:	8082                	ret

0000000000000bba <getsyscount>:
.global getsyscount
getsyscount:
 li a7, SYS_getsyscount
     bba:	48e9                	li	a7,26
 ecall
     bbc:	00000073          	ecall
 ret
     bc0:	8082                	ret

0000000000000bc2 <getchildsyscount>:
.global getchildsyscount
getchildsyscount:
 li a7, SYS_getchildsyscount
     bc2:	48ed                	li	a7,27
 ecall
     bc4:	00000073          	ecall
 ret
     bc8:	8082                	ret

0000000000000bca <getlevel>:
.global getlevel
getlevel:
 li a7, SYS_getlevel
     bca:	48f1                	li	a7,28
 ecall
     bcc:	00000073          	ecall
 ret
     bd0:	8082                	ret

0000000000000bd2 <getmlfqinfo>:
.global getmlfqinfo
getmlfqinfo:
 li a7, SYS_getmlfqinfo
     bd2:	48f5                	li	a7,29
 ecall
     bd4:	00000073          	ecall
 ret
     bd8:	8082                	ret

0000000000000bda <getvmstats>:
.global getvmstats
getvmstats:
 li a7, SYS_getvmstats
     bda:	48f9                	li	a7,30
 ecall
     bdc:	00000073          	ecall
 ret
     be0:	8082                	ret

0000000000000be2 <setdisksched>:
.global setdisksched
setdisksched:
 li a7, SYS_setdisksched
     be2:	48fd                	li	a7,31
 ecall
     be4:	00000073          	ecall
 ret
     be8:	8082                	ret

0000000000000bea <setfaileddisk>:
.global setfaileddisk
setfaileddisk:
 li a7, SYS_setfaileddisk
     bea:	02000893          	li	a7,32
 ecall
     bee:	00000073          	ecall
 ret
     bf2:	8082                	ret

0000000000000bf4 <setraidmode>:
.global setraidmode
setraidmode:
 li a7, SYS_setraidmode
     bf4:	02100893          	li	a7,33
 ecall
     bf8:	00000073          	ecall
 ret
     bfc:	8082                	ret

0000000000000bfe <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
     bfe:	1101                	addi	sp,sp,-32
     c00:	ec06                	sd	ra,24(sp)
     c02:	e822                	sd	s0,16(sp)
     c04:	1000                	addi	s0,sp,32
     c06:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
     c0a:	4605                	li	a2,1
     c0c:	fef40593          	addi	a1,s0,-17
     c10:	f0bff0ef          	jal	b1a <write>
}
     c14:	60e2                	ld	ra,24(sp)
     c16:	6442                	ld	s0,16(sp)
     c18:	6105                	addi	sp,sp,32
     c1a:	8082                	ret

0000000000000c1c <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
     c1c:	715d                	addi	sp,sp,-80
     c1e:	e486                	sd	ra,72(sp)
     c20:	e0a2                	sd	s0,64(sp)
     c22:	f84a                	sd	s2,48(sp)
     c24:	0880                	addi	s0,sp,80
     c26:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if(sgn && xx < 0){
     c28:	c299                	beqz	a3,c2e <printint+0x12>
     c2a:	0805c363          	bltz	a1,cb0 <printint+0x94>
  neg = 0;
     c2e:	4881                	li	a7,0
     c30:	fb840693          	addi	a3,s0,-72
    x = -xx;
  } else {
    x = xx;
  }

  i = 0;
     c34:	4781                	li	a5,0
  do{
    buf[i++] = digits[x % base];
     c36:	00001517          	auipc	a0,0x1
     c3a:	10a50513          	addi	a0,a0,266 # 1d40 <digits>
     c3e:	883e                	mv	a6,a5
     c40:	2785                	addiw	a5,a5,1
     c42:	02c5f733          	remu	a4,a1,a2
     c46:	972a                	add	a4,a4,a0
     c48:	00074703          	lbu	a4,0(a4)
     c4c:	00e68023          	sb	a4,0(a3)
  }while((x /= base) != 0);
     c50:	872e                	mv	a4,a1
     c52:	02c5d5b3          	divu	a1,a1,a2
     c56:	0685                	addi	a3,a3,1
     c58:	fec773e3          	bgeu	a4,a2,c3e <printint+0x22>
  if(neg)
     c5c:	00088b63          	beqz	a7,c72 <printint+0x56>
    buf[i++] = '-';
     c60:	fd078793          	addi	a5,a5,-48
     c64:	97a2                	add	a5,a5,s0
     c66:	02d00713          	li	a4,45
     c6a:	fee78423          	sb	a4,-24(a5)
     c6e:	0028079b          	addiw	a5,a6,2

  while(--i >= 0)
     c72:	02f05a63          	blez	a5,ca6 <printint+0x8a>
     c76:	fc26                	sd	s1,56(sp)
     c78:	f44e                	sd	s3,40(sp)
     c7a:	fb840713          	addi	a4,s0,-72
     c7e:	00f704b3          	add	s1,a4,a5
     c82:	fff70993          	addi	s3,a4,-1
     c86:	99be                	add	s3,s3,a5
     c88:	37fd                	addiw	a5,a5,-1
     c8a:	1782                	slli	a5,a5,0x20
     c8c:	9381                	srli	a5,a5,0x20
     c8e:	40f989b3          	sub	s3,s3,a5
    putc(fd, buf[i]);
     c92:	fff4c583          	lbu	a1,-1(s1)
     c96:	854a                	mv	a0,s2
     c98:	f67ff0ef          	jal	bfe <putc>
  while(--i >= 0)
     c9c:	14fd                	addi	s1,s1,-1
     c9e:	ff349ae3          	bne	s1,s3,c92 <printint+0x76>
     ca2:	74e2                	ld	s1,56(sp)
     ca4:	79a2                	ld	s3,40(sp)
}
     ca6:	60a6                	ld	ra,72(sp)
     ca8:	6406                	ld	s0,64(sp)
     caa:	7942                	ld	s2,48(sp)
     cac:	6161                	addi	sp,sp,80
     cae:	8082                	ret
    x = -xx;
     cb0:	40b005b3          	neg	a1,a1
    neg = 1;
     cb4:	4885                	li	a7,1
    x = -xx;
     cb6:	bfad                	j	c30 <printint+0x14>

0000000000000cb8 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
     cb8:	711d                	addi	sp,sp,-96
     cba:	ec86                	sd	ra,88(sp)
     cbc:	e8a2                	sd	s0,80(sp)
     cbe:	e0ca                	sd	s2,64(sp)
     cc0:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
     cc2:	0005c903          	lbu	s2,0(a1)
     cc6:	28090663          	beqz	s2,f52 <vprintf+0x29a>
     cca:	e4a6                	sd	s1,72(sp)
     ccc:	fc4e                	sd	s3,56(sp)
     cce:	f852                	sd	s4,48(sp)
     cd0:	f456                	sd	s5,40(sp)
     cd2:	f05a                	sd	s6,32(sp)
     cd4:	ec5e                	sd	s7,24(sp)
     cd6:	e862                	sd	s8,16(sp)
     cd8:	e466                	sd	s9,8(sp)
     cda:	8b2a                	mv	s6,a0
     cdc:	8a2e                	mv	s4,a1
     cde:	8bb2                	mv	s7,a2
  state = 0;
     ce0:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
     ce2:	4481                	li	s1,0
     ce4:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
     ce6:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
     cea:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
     cee:	06c00c93          	li	s9,108
     cf2:	a005                	j	d12 <vprintf+0x5a>
        putc(fd, c0);
     cf4:	85ca                	mv	a1,s2
     cf6:	855a                	mv	a0,s6
     cf8:	f07ff0ef          	jal	bfe <putc>
     cfc:	a019                	j	d02 <vprintf+0x4a>
    } else if(state == '%'){
     cfe:	03598263          	beq	s3,s5,d22 <vprintf+0x6a>
  for(i = 0; fmt[i]; i++){
     d02:	2485                	addiw	s1,s1,1
     d04:	8726                	mv	a4,s1
     d06:	009a07b3          	add	a5,s4,s1
     d0a:	0007c903          	lbu	s2,0(a5)
     d0e:	22090a63          	beqz	s2,f42 <vprintf+0x28a>
    c0 = fmt[i] & 0xff;
     d12:	0009079b          	sext.w	a5,s2
    if(state == 0){
     d16:	fe0994e3          	bnez	s3,cfe <vprintf+0x46>
      if(c0 == '%'){
     d1a:	fd579de3          	bne	a5,s5,cf4 <vprintf+0x3c>
        state = '%';
     d1e:	89be                	mv	s3,a5
     d20:	b7cd                	j	d02 <vprintf+0x4a>
      if(c0) c1 = fmt[i+1] & 0xff;
     d22:	00ea06b3          	add	a3,s4,a4
     d26:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
     d2a:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
     d2c:	c681                	beqz	a3,d34 <vprintf+0x7c>
     d2e:	9752                	add	a4,a4,s4
     d30:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
     d34:	05878363          	beq	a5,s8,d7a <vprintf+0xc2>
      } else if(c0 == 'l' && c1 == 'd'){
     d38:	05978d63          	beq	a5,s9,d92 <vprintf+0xda>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
     d3c:	07500713          	li	a4,117
     d40:	0ee78763          	beq	a5,a4,e2e <vprintf+0x176>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
     d44:	07800713          	li	a4,120
     d48:	12e78963          	beq	a5,a4,e7a <vprintf+0x1c2>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
     d4c:	07000713          	li	a4,112
     d50:	14e78e63          	beq	a5,a4,eac <vprintf+0x1f4>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 'c'){
     d54:	06300713          	li	a4,99
     d58:	18e78e63          	beq	a5,a4,ef4 <vprintf+0x23c>
        putc(fd, va_arg(ap, uint32));
      } else if(c0 == 's'){
     d5c:	07300713          	li	a4,115
     d60:	1ae78463          	beq	a5,a4,f08 <vprintf+0x250>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
     d64:	02500713          	li	a4,37
     d68:	04e79563          	bne	a5,a4,db2 <vprintf+0xfa>
        putc(fd, '%');
     d6c:	02500593          	li	a1,37
     d70:	855a                	mv	a0,s6
     d72:	e8dff0ef          	jal	bfe <putc>
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
     d76:	4981                	li	s3,0
     d78:	b769                	j	d02 <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 10, 1);
     d7a:	008b8913          	addi	s2,s7,8
     d7e:	4685                	li	a3,1
     d80:	4629                	li	a2,10
     d82:	000ba583          	lw	a1,0(s7)
     d86:	855a                	mv	a0,s6
     d88:	e95ff0ef          	jal	c1c <printint>
     d8c:	8bca                	mv	s7,s2
      state = 0;
     d8e:	4981                	li	s3,0
     d90:	bf8d                	j	d02 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'd'){
     d92:	06400793          	li	a5,100
     d96:	02f68963          	beq	a3,a5,dc8 <vprintf+0x110>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
     d9a:	06c00793          	li	a5,108
     d9e:	04f68263          	beq	a3,a5,de2 <vprintf+0x12a>
      } else if(c0 == 'l' && c1 == 'u'){
     da2:	07500793          	li	a5,117
     da6:	0af68063          	beq	a3,a5,e46 <vprintf+0x18e>
      } else if(c0 == 'l' && c1 == 'x'){
     daa:	07800793          	li	a5,120
     dae:	0ef68263          	beq	a3,a5,e92 <vprintf+0x1da>
        putc(fd, '%');
     db2:	02500593          	li	a1,37
     db6:	855a                	mv	a0,s6
     db8:	e47ff0ef          	jal	bfe <putc>
        putc(fd, c0);
     dbc:	85ca                	mv	a1,s2
     dbe:	855a                	mv	a0,s6
     dc0:	e3fff0ef          	jal	bfe <putc>
      state = 0;
     dc4:	4981                	li	s3,0
     dc6:	bf35                	j	d02 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
     dc8:	008b8913          	addi	s2,s7,8
     dcc:	4685                	li	a3,1
     dce:	4629                	li	a2,10
     dd0:	000bb583          	ld	a1,0(s7)
     dd4:	855a                	mv	a0,s6
     dd6:	e47ff0ef          	jal	c1c <printint>
        i += 1;
     dda:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
     ddc:	8bca                	mv	s7,s2
      state = 0;
     dde:	4981                	li	s3,0
        i += 1;
     de0:	b70d                	j	d02 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
     de2:	06400793          	li	a5,100
     de6:	02f60763          	beq	a2,a5,e14 <vprintf+0x15c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
     dea:	07500793          	li	a5,117
     dee:	06f60963          	beq	a2,a5,e60 <vprintf+0x1a8>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
     df2:	07800793          	li	a5,120
     df6:	faf61ee3          	bne	a2,a5,db2 <vprintf+0xfa>
        printint(fd, va_arg(ap, uint64), 16, 0);
     dfa:	008b8913          	addi	s2,s7,8
     dfe:	4681                	li	a3,0
     e00:	4641                	li	a2,16
     e02:	000bb583          	ld	a1,0(s7)
     e06:	855a                	mv	a0,s6
     e08:	e15ff0ef          	jal	c1c <printint>
        i += 2;
     e0c:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
     e0e:	8bca                	mv	s7,s2
      state = 0;
     e10:	4981                	li	s3,0
        i += 2;
     e12:	bdc5                	j	d02 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
     e14:	008b8913          	addi	s2,s7,8
     e18:	4685                	li	a3,1
     e1a:	4629                	li	a2,10
     e1c:	000bb583          	ld	a1,0(s7)
     e20:	855a                	mv	a0,s6
     e22:	dfbff0ef          	jal	c1c <printint>
        i += 2;
     e26:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
     e28:	8bca                	mv	s7,s2
      state = 0;
     e2a:	4981                	li	s3,0
        i += 2;
     e2c:	bdd9                	j	d02 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 10, 0);
     e2e:	008b8913          	addi	s2,s7,8
     e32:	4681                	li	a3,0
     e34:	4629                	li	a2,10
     e36:	000be583          	lwu	a1,0(s7)
     e3a:	855a                	mv	a0,s6
     e3c:	de1ff0ef          	jal	c1c <printint>
     e40:	8bca                	mv	s7,s2
      state = 0;
     e42:	4981                	li	s3,0
     e44:	bd7d                	j	d02 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
     e46:	008b8913          	addi	s2,s7,8
     e4a:	4681                	li	a3,0
     e4c:	4629                	li	a2,10
     e4e:	000bb583          	ld	a1,0(s7)
     e52:	855a                	mv	a0,s6
     e54:	dc9ff0ef          	jal	c1c <printint>
        i += 1;
     e58:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
     e5a:	8bca                	mv	s7,s2
      state = 0;
     e5c:	4981                	li	s3,0
        i += 1;
     e5e:	b555                	j	d02 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
     e60:	008b8913          	addi	s2,s7,8
     e64:	4681                	li	a3,0
     e66:	4629                	li	a2,10
     e68:	000bb583          	ld	a1,0(s7)
     e6c:	855a                	mv	a0,s6
     e6e:	dafff0ef          	jal	c1c <printint>
        i += 2;
     e72:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
     e74:	8bca                	mv	s7,s2
      state = 0;
     e76:	4981                	li	s3,0
        i += 2;
     e78:	b569                	j	d02 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 16, 0);
     e7a:	008b8913          	addi	s2,s7,8
     e7e:	4681                	li	a3,0
     e80:	4641                	li	a2,16
     e82:	000be583          	lwu	a1,0(s7)
     e86:	855a                	mv	a0,s6
     e88:	d95ff0ef          	jal	c1c <printint>
     e8c:	8bca                	mv	s7,s2
      state = 0;
     e8e:	4981                	li	s3,0
     e90:	bd8d                	j	d02 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 16, 0);
     e92:	008b8913          	addi	s2,s7,8
     e96:	4681                	li	a3,0
     e98:	4641                	li	a2,16
     e9a:	000bb583          	ld	a1,0(s7)
     e9e:	855a                	mv	a0,s6
     ea0:	d7dff0ef          	jal	c1c <printint>
        i += 1;
     ea4:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
     ea6:	8bca                	mv	s7,s2
      state = 0;
     ea8:	4981                	li	s3,0
        i += 1;
     eaa:	bda1                	j	d02 <vprintf+0x4a>
     eac:	e06a                	sd	s10,0(sp)
        printptr(fd, va_arg(ap, uint64));
     eae:	008b8d13          	addi	s10,s7,8
     eb2:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
     eb6:	03000593          	li	a1,48
     eba:	855a                	mv	a0,s6
     ebc:	d43ff0ef          	jal	bfe <putc>
  putc(fd, 'x');
     ec0:	07800593          	li	a1,120
     ec4:	855a                	mv	a0,s6
     ec6:	d39ff0ef          	jal	bfe <putc>
     eca:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
     ecc:	00001b97          	auipc	s7,0x1
     ed0:	e74b8b93          	addi	s7,s7,-396 # 1d40 <digits>
     ed4:	03c9d793          	srli	a5,s3,0x3c
     ed8:	97de                	add	a5,a5,s7
     eda:	0007c583          	lbu	a1,0(a5)
     ede:	855a                	mv	a0,s6
     ee0:	d1fff0ef          	jal	bfe <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
     ee4:	0992                	slli	s3,s3,0x4
     ee6:	397d                	addiw	s2,s2,-1
     ee8:	fe0916e3          	bnez	s2,ed4 <vprintf+0x21c>
        printptr(fd, va_arg(ap, uint64));
     eec:	8bea                	mv	s7,s10
      state = 0;
     eee:	4981                	li	s3,0
     ef0:	6d02                	ld	s10,0(sp)
     ef2:	bd01                	j	d02 <vprintf+0x4a>
        putc(fd, va_arg(ap, uint32));
     ef4:	008b8913          	addi	s2,s7,8
     ef8:	000bc583          	lbu	a1,0(s7)
     efc:	855a                	mv	a0,s6
     efe:	d01ff0ef          	jal	bfe <putc>
     f02:	8bca                	mv	s7,s2
      state = 0;
     f04:	4981                	li	s3,0
     f06:	bbf5                	j	d02 <vprintf+0x4a>
        if((s = va_arg(ap, char*)) == 0)
     f08:	008b8993          	addi	s3,s7,8
     f0c:	000bb903          	ld	s2,0(s7)
     f10:	00090f63          	beqz	s2,f2e <vprintf+0x276>
        for(; *s; s++)
     f14:	00094583          	lbu	a1,0(s2)
     f18:	c195                	beqz	a1,f3c <vprintf+0x284>
          putc(fd, *s);
     f1a:	855a                	mv	a0,s6
     f1c:	ce3ff0ef          	jal	bfe <putc>
        for(; *s; s++)
     f20:	0905                	addi	s2,s2,1
     f22:	00094583          	lbu	a1,0(s2)
     f26:	f9f5                	bnez	a1,f1a <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
     f28:	8bce                	mv	s7,s3
      state = 0;
     f2a:	4981                	li	s3,0
     f2c:	bbd9                	j	d02 <vprintf+0x4a>
          s = "(null)";
     f2e:	00001917          	auipc	s2,0x1
     f32:	e0a90913          	addi	s2,s2,-502 # 1d38 <malloc+0xcfe>
        for(; *s; s++)
     f36:	02800593          	li	a1,40
     f3a:	b7c5                	j	f1a <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
     f3c:	8bce                	mv	s7,s3
      state = 0;
     f3e:	4981                	li	s3,0
     f40:	b3c9                	j	d02 <vprintf+0x4a>
     f42:	64a6                	ld	s1,72(sp)
     f44:	79e2                	ld	s3,56(sp)
     f46:	7a42                	ld	s4,48(sp)
     f48:	7aa2                	ld	s5,40(sp)
     f4a:	7b02                	ld	s6,32(sp)
     f4c:	6be2                	ld	s7,24(sp)
     f4e:	6c42                	ld	s8,16(sp)
     f50:	6ca2                	ld	s9,8(sp)
    }
  }
}
     f52:	60e6                	ld	ra,88(sp)
     f54:	6446                	ld	s0,80(sp)
     f56:	6906                	ld	s2,64(sp)
     f58:	6125                	addi	sp,sp,96
     f5a:	8082                	ret

0000000000000f5c <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
     f5c:	715d                	addi	sp,sp,-80
     f5e:	ec06                	sd	ra,24(sp)
     f60:	e822                	sd	s0,16(sp)
     f62:	1000                	addi	s0,sp,32
     f64:	e010                	sd	a2,0(s0)
     f66:	e414                	sd	a3,8(s0)
     f68:	e818                	sd	a4,16(s0)
     f6a:	ec1c                	sd	a5,24(s0)
     f6c:	03043023          	sd	a6,32(s0)
     f70:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
     f74:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
     f78:	8622                	mv	a2,s0
     f7a:	d3fff0ef          	jal	cb8 <vprintf>
}
     f7e:	60e2                	ld	ra,24(sp)
     f80:	6442                	ld	s0,16(sp)
     f82:	6161                	addi	sp,sp,80
     f84:	8082                	ret

0000000000000f86 <printf>:

void
printf(const char *fmt, ...)
{
     f86:	711d                	addi	sp,sp,-96
     f88:	ec06                	sd	ra,24(sp)
     f8a:	e822                	sd	s0,16(sp)
     f8c:	1000                	addi	s0,sp,32
     f8e:	e40c                	sd	a1,8(s0)
     f90:	e810                	sd	a2,16(s0)
     f92:	ec14                	sd	a3,24(s0)
     f94:	f018                	sd	a4,32(s0)
     f96:	f41c                	sd	a5,40(s0)
     f98:	03043823          	sd	a6,48(s0)
     f9c:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
     fa0:	00840613          	addi	a2,s0,8
     fa4:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
     fa8:	85aa                	mv	a1,a0
     faa:	4505                	li	a0,1
     fac:	d0dff0ef          	jal	cb8 <vprintf>
}
     fb0:	60e2                	ld	ra,24(sp)
     fb2:	6442                	ld	s0,16(sp)
     fb4:	6125                	addi	sp,sp,96
     fb6:	8082                	ret

0000000000000fb8 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
     fb8:	1141                	addi	sp,sp,-16
     fba:	e422                	sd	s0,8(sp)
     fbc:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
     fbe:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
     fc2:	00001797          	auipc	a5,0x1
     fc6:	03e7b783          	ld	a5,62(a5) # 2000 <freep>
     fca:	a02d                	j	ff4 <free+0x3c>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
     fcc:	4618                	lw	a4,8(a2)
     fce:	9f2d                	addw	a4,a4,a1
     fd0:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
     fd4:	6398                	ld	a4,0(a5)
     fd6:	6310                	ld	a2,0(a4)
     fd8:	a83d                	j	1016 <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
     fda:	ff852703          	lw	a4,-8(a0)
     fde:	9f31                	addw	a4,a4,a2
     fe0:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
     fe2:	ff053683          	ld	a3,-16(a0)
     fe6:	a091                	j	102a <free+0x72>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
     fe8:	6398                	ld	a4,0(a5)
     fea:	00e7e463          	bltu	a5,a4,ff2 <free+0x3a>
     fee:	00e6ea63          	bltu	a3,a4,1002 <free+0x4a>
{
     ff2:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
     ff4:	fed7fae3          	bgeu	a5,a3,fe8 <free+0x30>
     ff8:	6398                	ld	a4,0(a5)
     ffa:	00e6e463          	bltu	a3,a4,1002 <free+0x4a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
     ffe:	fee7eae3          	bltu	a5,a4,ff2 <free+0x3a>
  if(bp + bp->s.size == p->s.ptr){
    1002:	ff852583          	lw	a1,-8(a0)
    1006:	6390                	ld	a2,0(a5)
    1008:	02059813          	slli	a6,a1,0x20
    100c:	01c85713          	srli	a4,a6,0x1c
    1010:	9736                	add	a4,a4,a3
    1012:	fae60de3          	beq	a2,a4,fcc <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
    1016:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
    101a:	4790                	lw	a2,8(a5)
    101c:	02061593          	slli	a1,a2,0x20
    1020:	01c5d713          	srli	a4,a1,0x1c
    1024:	973e                	add	a4,a4,a5
    1026:	fae68ae3          	beq	a3,a4,fda <free+0x22>
    p->s.ptr = bp->s.ptr;
    102a:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    102c:	00001717          	auipc	a4,0x1
    1030:	fcf73a23          	sd	a5,-44(a4) # 2000 <freep>
}
    1034:	6422                	ld	s0,8(sp)
    1036:	0141                	addi	sp,sp,16
    1038:	8082                	ret

000000000000103a <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
    103a:	7139                	addi	sp,sp,-64
    103c:	fc06                	sd	ra,56(sp)
    103e:	f822                	sd	s0,48(sp)
    1040:	f426                	sd	s1,40(sp)
    1042:	ec4e                	sd	s3,24(sp)
    1044:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
    1046:	02051493          	slli	s1,a0,0x20
    104a:	9081                	srli	s1,s1,0x20
    104c:	04bd                	addi	s1,s1,15
    104e:	8091                	srli	s1,s1,0x4
    1050:	0014899b          	addiw	s3,s1,1
    1054:	0485                	addi	s1,s1,1
  if((prevp = freep) == 0){
    1056:	00001517          	auipc	a0,0x1
    105a:	faa53503          	ld	a0,-86(a0) # 2000 <freep>
    105e:	c915                	beqz	a0,1092 <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
    1060:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
    1062:	4798                	lw	a4,8(a5)
    1064:	08977a63          	bgeu	a4,s1,10f8 <malloc+0xbe>
    1068:	f04a                	sd	s2,32(sp)
    106a:	e852                	sd	s4,16(sp)
    106c:	e456                	sd	s5,8(sp)
    106e:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
    1070:	8a4e                	mv	s4,s3
    1072:	0009871b          	sext.w	a4,s3
    1076:	6685                	lui	a3,0x1
    1078:	00d77363          	bgeu	a4,a3,107e <malloc+0x44>
    107c:	6a05                	lui	s4,0x1
    107e:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    1082:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
    1086:	00001917          	auipc	s2,0x1
    108a:	f7a90913          	addi	s2,s2,-134 # 2000 <freep>
  if(p == SBRK_ERROR)
    108e:	5afd                	li	s5,-1
    1090:	a081                	j	10d0 <malloc+0x96>
    1092:	f04a                	sd	s2,32(sp)
    1094:	e852                	sd	s4,16(sp)
    1096:	e456                	sd	s5,8(sp)
    1098:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    109a:	00001797          	auipc	a5,0x1
    109e:	f7678793          	addi	a5,a5,-138 # 2010 <base>
    10a2:	00001717          	auipc	a4,0x1
    10a6:	f4f73f23          	sd	a5,-162(a4) # 2000 <freep>
    10aa:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    10ac:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
    10b0:	b7c1                	j	1070 <malloc+0x36>
        prevp->s.ptr = p->s.ptr;
    10b2:	6398                	ld	a4,0(a5)
    10b4:	e118                	sd	a4,0(a0)
    10b6:	a8a9                	j	1110 <malloc+0xd6>
  hp->s.size = nu;
    10b8:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
    10bc:	0541                	addi	a0,a0,16
    10be:	efbff0ef          	jal	fb8 <free>
  return freep;
    10c2:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
    10c6:	c12d                	beqz	a0,1128 <malloc+0xee>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
    10c8:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
    10ca:	4798                	lw	a4,8(a5)
    10cc:	02977263          	bgeu	a4,s1,10f0 <malloc+0xb6>
    if(p == freep)
    10d0:	00093703          	ld	a4,0(s2)
    10d4:	853e                	mv	a0,a5
    10d6:	fef719e3          	bne	a4,a5,10c8 <malloc+0x8e>
  p = sbrk(nu * sizeof(Header));
    10da:	8552                	mv	a0,s4
    10dc:	9ebff0ef          	jal	ac6 <sbrk>
  if(p == SBRK_ERROR)
    10e0:	fd551ce3          	bne	a0,s5,10b8 <malloc+0x7e>
        return 0;
    10e4:	4501                	li	a0,0
    10e6:	7902                	ld	s2,32(sp)
    10e8:	6a42                	ld	s4,16(sp)
    10ea:	6aa2                	ld	s5,8(sp)
    10ec:	6b02                	ld	s6,0(sp)
    10ee:	a03d                	j	111c <malloc+0xe2>
    10f0:	7902                	ld	s2,32(sp)
    10f2:	6a42                	ld	s4,16(sp)
    10f4:	6aa2                	ld	s5,8(sp)
    10f6:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
    10f8:	fae48de3          	beq	s1,a4,10b2 <malloc+0x78>
        p->s.size -= nunits;
    10fc:	4137073b          	subw	a4,a4,s3
    1100:	c798                	sw	a4,8(a5)
        p += p->s.size;
    1102:	02071693          	slli	a3,a4,0x20
    1106:	01c6d713          	srli	a4,a3,0x1c
    110a:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    110c:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    1110:	00001717          	auipc	a4,0x1
    1114:	eea73823          	sd	a0,-272(a4) # 2000 <freep>
      return (void*)(p + 1);
    1118:	01078513          	addi	a0,a5,16
  }
}
    111c:	70e2                	ld	ra,56(sp)
    111e:	7442                	ld	s0,48(sp)
    1120:	74a2                	ld	s1,40(sp)
    1122:	69e2                	ld	s3,24(sp)
    1124:	6121                	addi	sp,sp,64
    1126:	8082                	ret
    1128:	7902                	ld	s2,32(sp)
    112a:	6a42                	ld	s4,16(sp)
    112c:	6aa2                	ld	s5,8(sp)
    112e:	6b02                	ld	s6,0(sp)
    1130:	b7f5                	j	111c <malloc+0xe2>
