
user/_test3:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <main>:
// main
// ============================================================

int
main(void)
{
       0:	7151                	addi	sp,sp,-240
       2:	f586                	sd	ra,232(sp)
       4:	f1a2                	sd	s0,224(sp)
       6:	1980                	addi	s0,sp,240
  printf("==============================\n");
       8:	00001517          	auipc	a0,0x1
       c:	15850513          	addi	a0,a0,344 # 1160 <malloc+0x102>
      10:	79b000ef          	jal	faa <printf>
  printf("PA4_C: Multi-process pressure & stat isolation\n");
      14:	00001517          	auipc	a0,0x1
      18:	16c50513          	addi	a0,a0,364 # 1180 <malloc+0x122>
      1c:	78f000ef          	jal	faa <printf>
  printf("==============================\n\n");
      20:	00001517          	auipc	a0,0x1
      24:	19050513          	addi	a0,a0,400 # 11b0 <malloc+0x152>
      28:	783000ef          	jal	faa <printf>

  printf("--- PA4_5: scheduler-aware eviction ---\n");
      2c:	00001517          	auipc	a0,0x1
      30:	1ac50513          	addi	a0,a0,428 # 11d8 <malloc+0x17a>
      34:	777000ef          	jal	faa <printf>
    pipe(pipe_lo);
      38:	f1840513          	addi	a0,s0,-232
      3c:	2f3000ef          	jal	b2e <pipe>
    pipe(pipe_hi);
      40:	f2040513          	addi	a0,s0,-224
      44:	2eb000ef          	jal	b2e <pipe>
    printf("=== test_sched_aware: Scheduler-Aware Eviction Test ===\n");
      48:	00001517          	auipc	a0,0x1
      4c:	1c050513          	addi	a0,a0,448 # 1208 <malloc+0x1aa>
      50:	75b000ef          	jal	faa <printf>
    int pid_lo = fork();
      54:	2c3000ef          	jal	b16 <fork>
    if (pid_lo == 0) {
      58:	14050663          	beqz	a0,1a4 <main+0x1a4>
      5c:	eda6                	sd	s1,216(sp)
    int pid_hi = fork();
      5e:	2b9000ef          	jal	b16 <fork>
      62:	84aa                	mv	s1,a0
    if (pid_hi == 0) {
      64:	20050863          	beqz	a0,274 <main+0x274>
      68:	e9ca                	sd	s2,208(sp)
      6a:	e5ce                	sd	s3,200(sp)
    close(pipe_lo[1]); close(pipe_hi[1]);
      6c:	f1c42503          	lw	a0,-228(s0)
      70:	2d7000ef          	jal	b46 <close>
      74:	f2442503          	lw	a0,-220(s0)
      78:	2cf000ef          	jal	b46 <close>
    read(pipe_lo[0], &cpid_lo, sizeof(cpid_lo));
      7c:	4611                	li	a2,4
      7e:	f1040593          	addi	a1,s0,-240
      82:	f1842503          	lw	a0,-232(s0)
      86:	2b1000ef          	jal	b36 <read>
    read(pipe_hi[0], &cpid_hi, sizeof(cpid_hi));
      8a:	4611                	li	a2,4
      8c:	f1440593          	addi	a1,s0,-236
      90:	f2042503          	lw	a0,-224(s0)
      94:	2a3000ef          	jal	b36 <read>
    close(pipe_lo[0]); close(pipe_hi[0]);
      98:	f1842503          	lw	a0,-232(s0)
      9c:	2ab000ef          	jal	b46 <close>
      a0:	f2042503          	lw	a0,-224(s0)
      a4:	2a3000ef          	jal	b46 <close>
    printf("LO-priority child PID: %d\n", cpid_lo);
      a8:	f1042583          	lw	a1,-240(s0)
      ac:	00001517          	auipc	a0,0x1
      b0:	24c50513          	addi	a0,a0,588 # 12f8 <malloc+0x29a>
      b4:	6f7000ef          	jal	faa <printf>
    printf("HI-priority child PID: %d\n", cpid_hi);
      b8:	f1442583          	lw	a1,-236(s0)
      bc:	00001517          	auipc	a0,0x1
      c0:	25c50513          	addi	a0,a0,604 # 1318 <malloc+0x2ba>
      c4:	6e7000ef          	jal	faa <printf>
    char *pressure = sbrk((uint64)pressure_pages * PAGE_SIZE_5);
      c8:	00050537          	lui	a0,0x50
      cc:	21f000ef          	jal	aea <sbrk>
    for (int i = 0; i < pressure_pages; i++)
      d0:	4781                	li	a5,0
      d2:	6685                	lui	a3,0x1
      d4:	05000713          	li	a4,80
        pressure[i * PAGE_SIZE_5] = (char)i;
      d8:	00f50023          	sb	a5,0(a0) # 50000 <base+0x4dff0>
    for (int i = 0; i < pressure_pages; i++)
      dc:	2785                	addiw	a5,a5,1
      de:	9536                	add	a0,a0,a3
      e0:	fee79ce3          	bne	a5,a4,d8 <main+0xd8>
    pause(5); // let eviction settle
      e4:	4515                	li	a0,5
      e6:	2c9000ef          	jal	bae <pause>
    if (getvmstats(cpid_lo, &st_lo) != 0) {
      ea:	f3840593          	addi	a1,s0,-200
      ee:	f1042503          	lw	a0,-240(s0)
      f2:	30d000ef          	jal	bfe <getvmstats>
      f6:	22050b63          	beqz	a0,32c <main+0x32c>
        printf("FAIL: getvmstats for lo-child %d failed\n", cpid_lo);
      fa:	f1042583          	lw	a1,-240(s0)
      fe:	00001517          	auipc	a0,0x1
     102:	23a50513          	addi	a0,a0,570 # 1338 <malloc+0x2da>
     106:	6a5000ef          	jal	faa <printf>
    if (getvmstats(cpid_hi, &st_hi) != 0) {
     10a:	f5840593          	addi	a1,s0,-168
     10e:	f1442503          	lw	a0,-236(s0)
     112:	2ed000ef          	jal	bfe <getvmstats>
     116:	24050c63          	beqz	a0,36e <main+0x36e>
        printf("FAIL: getvmstats for hi-child %d failed\n", cpid_hi);
     11a:	f1442583          	lw	a1,-236(s0)
     11e:	00001517          	auipc	a0,0x1
     122:	2b250513          	addi	a0,a0,690 # 13d0 <malloc+0x372>
     126:	685000ef          	jal	faa <printf>
    if (st_lo.pages_evicted >= st_hi.pages_evicted)
     12a:	f3c42703          	lw	a4,-196(s0)
     12e:	f5c42783          	lw	a5,-164(s0)
     132:	26f74f63          	blt	a4,a5,3b0 <main+0x3b0>
        printf("\nPASS: LO-priority process lost >= pages than HI-priority\n");
     136:	00001517          	auipc	a0,0x1
     13a:	2e250513          	addi	a0,a0,738 # 1418 <malloc+0x3ba>
     13e:	66d000ef          	jal	faa <printf>
    wait(0); wait(0);
     142:	4501                	li	a0,0
     144:	1e3000ef          	jal	b26 <wait>
     148:	4501                	li	a0,0
     14a:	1dd000ef          	jal	b26 <wait>
    printf("=== test_sched_aware done ===\n");
     14e:	00001517          	auipc	a0,0x1
     152:	36250513          	addi	a0,a0,866 # 14b0 <malloc+0x452>
     156:	655000ef          	jal	faa <printf>
  test_pa4_5();

  printf("\n--- PA4_9: multi-process memory pressure ---\n");
     15a:	00001517          	auipc	a0,0x1
     15e:	37650513          	addi	a0,a0,886 # 14d0 <malloc+0x472>
     162:	649000ef          	jal	faa <printf>
    printf("=== vmswap5: Multi-Process Memory Pressure ===\n");
     166:	00001517          	auipc	a0,0x1
     16a:	39a50513          	addi	a0,a0,922 # 1500 <malloc+0x4a2>
     16e:	63d000ef          	jal	faa <printf>
    for (int i = 0; i < NCHILDREN_9; i++) {
     172:	4901                	li	s2,0
     174:	498d                	li	s3,3
        pids[i] = fork();
     176:	1a1000ef          	jal	b16 <fork>
     17a:	84aa                	mv	s1,a0
        if (pids[i] < 0) {
     17c:	24054163          	bltz	a0,3be <main+0x3be>
        if (pids[i] == 0) {
     180:	24050e63          	beqz	a0,3dc <main+0x3dc>
    for (int i = 0; i < NCHILDREN_9; i++) {
     184:	2905                	addiw	s2,s2,1
     186:	ff3918e3          	bne	s2,s3,176 <main+0x176>
     18a:	e1d2                	sd	s4,192(sp)
     18c:	fd56                	sd	s5,184(sp)
     18e:	f95a                	sd	s6,176(sp)
    int all_ok = 1;
     190:	4a05                	li	s4,1
    for (int i = 0; i < NCHILDREN_9; i++) {
     192:	4481                	li	s1,0
        int status = -1;
     194:	59fd                	li	s3,-1
            printf("FAIL: child %d exited with status %d\n", i, status);
     196:	00001b17          	auipc	s6,0x1
     19a:	4c2b0b13          	addi	s6,s6,1218 # 1658 <malloc+0x5fa>
            all_ok = 0;
     19e:	4a81                	li	s5,0
    for (int i = 0; i < NCHILDREN_9; i++) {
     1a0:	490d                	li	s2,3
     1a2:	ae15                	j	4d6 <main+0x4d6>
     1a4:	eda6                	sd	s1,216(sp)
     1a6:	e9ca                	sd	s2,208(sp)
     1a8:	e5ce                	sd	s3,200(sp)
     1aa:	e1d2                	sd	s4,192(sp)
     1ac:	fd56                	sd	s5,184(sp)
     1ae:	f95a                	sd	s6,176(sp)
     1b0:	f55e                	sd	s7,168(sp)
     1b2:	f162                	sd	s8,160(sp)
     1b4:	84aa                	mv	s1,a0
        close(pipe_lo[0]);
     1b6:	f1842503          	lw	a0,-232(s0)
     1ba:	18d000ef          	jal	b46 <close>
        close(pipe_hi[0]); close(pipe_hi[1]);
     1be:	f2042503          	lw	a0,-224(s0)
     1c2:	185000ef          	jal	b46 <close>
     1c6:	f2442503          	lw	a0,-220(s0)
     1ca:	17d000ef          	jal	b46 <close>
        volatile int x = 0;
     1ce:	f2042c23          	sw	zero,-200(s0)
     1d2:	2faf17b7          	lui	a5,0x2faf1
     1d6:	80078793          	addi	a5,a5,-2048 # 2faf0800 <base+0x2faee7f0>
        for (int i = 0; i < SPIN_ITERS; i++) x++;
     1da:	f3842703          	lw	a4,-200(s0)
     1de:	2705                	addiw	a4,a4,1
     1e0:	f2e42c23          	sw	a4,-200(s0)
     1e4:	37fd                	addiw	a5,a5,-1
     1e6:	fbf5                	bnez	a5,1da <main+0x1da>
        char *mem = sbrk((uint64)WORK_PAGES * PAGE_SIZE_5);
     1e8:	00028537          	lui	a0,0x28
     1ec:	0ff000ef          	jal	aea <sbrk>
     1f0:	892a                	mv	s2,a0
     1f2:	4781                	li	a5,0
        for (int i = 0; i < WORK_PAGES; i++)
     1f4:	02800693          	li	a3,40
            mem[i * PAGE_SIZE_5] = (char)i;
     1f8:	00c79713          	slli	a4,a5,0xc
     1fc:	974a                	add	a4,a4,s2
     1fe:	00f70023          	sb	a5,0(a4)
        for (int i = 0; i < WORK_PAGES; i++)
     202:	0785                	addi	a5,a5,1
     204:	fed79ae3          	bne	a5,a3,1f8 <main+0x1f8>
        int mypid = getpid();
     208:	197000ef          	jal	b9e <getpid>
     20c:	f4a42c23          	sw	a0,-168(s0)
        write(pipe_lo[1], &mypid, sizeof(mypid));
     210:	4611                	li	a2,4
     212:	f5840593          	addi	a1,s0,-168
     216:	f1c42503          	lw	a0,-228(s0)
     21a:	125000ef          	jal	b3e <write>
        close(pipe_lo[1]);
     21e:	f1c42503          	lw	a0,-228(s0)
     222:	125000ef          	jal	b46 <close>
        pause(20);
     226:	4551                	li	a0,20
     228:	187000ef          	jal	bae <pause>
     22c:	4781                	li	a5,0
        for (int i = 0; i < WORK_PAGES; i++)
     22e:	02800693          	li	a3,40
     232:	a021                	j	23a <main+0x23a>
     234:	0785                	addi	a5,a5,1
     236:	00d78d63          	beq	a5,a3,250 <main+0x250>
            if (mem[i * PAGE_SIZE_5] != (char)i) errs++;
     23a:	00c79713          	slli	a4,a5,0xc
     23e:	974a                	add	a4,a4,s2
     240:	00074603          	lbu	a2,0(a4)
     244:	0ff7f713          	zext.b	a4,a5
     248:	fee606e3          	beq	a2,a4,234 <main+0x234>
     24c:	2485                	addiw	s1,s1,1
     24e:	b7dd                	j	234 <main+0x234>
        if (errs == 0)
     250:	e891                	bnez	s1,264 <main+0x264>
            printf("[LO-child] PASS: data intact after pressure\n");
     252:	00001517          	auipc	a0,0x1
     256:	ff650513          	addi	a0,a0,-10 # 1248 <malloc+0x1ea>
     25a:	551000ef          	jal	faa <printf>
        exit(0);
     25e:	4501                	li	a0,0
     260:	0bf000ef          	jal	b1e <exit>
            printf("[LO-child] WARN: %d pages corrupted\n", errs);
     264:	85a6                	mv	a1,s1
     266:	00001517          	auipc	a0,0x1
     26a:	01250513          	addi	a0,a0,18 # 1278 <malloc+0x21a>
     26e:	53d000ef          	jal	faa <printf>
     272:	b7f5                	j	25e <main+0x25e>
     274:	e9ca                	sd	s2,208(sp)
     276:	e5ce                	sd	s3,200(sp)
     278:	e1d2                	sd	s4,192(sp)
     27a:	fd56                	sd	s5,184(sp)
     27c:	f95a                	sd	s6,176(sp)
     27e:	f55e                	sd	s7,168(sp)
     280:	f162                	sd	s8,160(sp)
        close(pipe_hi[0]);
     282:	f2042503          	lw	a0,-224(s0)
     286:	0c1000ef          	jal	b46 <close>
        close(pipe_lo[0]); close(pipe_lo[1]);
     28a:	f1842503          	lw	a0,-232(s0)
     28e:	0b9000ef          	jal	b46 <close>
     292:	f1c42503          	lw	a0,-228(s0)
     296:	0b1000ef          	jal	b46 <close>
        char *mem = sbrk((uint64)WORK_PAGES * PAGE_SIZE_5);
     29a:	00028537          	lui	a0,0x28
     29e:	04d000ef          	jal	aea <sbrk>
     2a2:	892a                	mv	s2,a0
     2a4:	872a                	mv	a4,a0
     2a6:	06400793          	li	a5,100
        for (int i = 0; i < WORK_PAGES; i++)
     2aa:	6605                	lui	a2,0x1
     2ac:	08c00693          	li	a3,140
            mem[i * PAGE_SIZE_5] = (char)(i + 100);
     2b0:	00f70023          	sb	a5,0(a4)
        for (int i = 0; i < WORK_PAGES; i++)
     2b4:	2785                	addiw	a5,a5,1
     2b6:	0ff7f793          	zext.b	a5,a5
     2ba:	9732                	add	a4,a4,a2
     2bc:	fed79ae3          	bne	a5,a3,2b0 <main+0x2b0>
        int mypid = getpid();
     2c0:	0df000ef          	jal	b9e <getpid>
     2c4:	f4a42c23          	sw	a0,-168(s0)
        write(pipe_hi[1], &mypid, sizeof(mypid));
     2c8:	4611                	li	a2,4
     2ca:	f5840593          	addi	a1,s0,-168
     2ce:	f2442503          	lw	a0,-220(s0)
     2d2:	06d000ef          	jal	b3e <write>
        close(pipe_hi[1]);
     2d6:	f2442503          	lw	a0,-220(s0)
     2da:	06d000ef          	jal	b46 <close>
        pause(20);
     2de:	4551                	li	a0,20
     2e0:	0cf000ef          	jal	bae <pause>
     2e4:	06400793          	li	a5,100
        for (int i = 0; i < WORK_PAGES; i++)
     2e8:	6685                	lui	a3,0x1
     2ea:	08c00713          	li	a4,140
     2ee:	a801                	j	2fe <main+0x2fe>
            if (mem[i * PAGE_SIZE_5] != (char)(i + 100)) errs++;
     2f0:	2485                	addiw	s1,s1,1
        for (int i = 0; i < WORK_PAGES; i++)
     2f2:	9936                	add	s2,s2,a3
     2f4:	2785                	addiw	a5,a5,1
     2f6:	0ff7f793          	zext.b	a5,a5
     2fa:	00e78763          	beq	a5,a4,308 <main+0x308>
            if (mem[i * PAGE_SIZE_5] != (char)(i + 100)) errs++;
     2fe:	00094603          	lbu	a2,0(s2)
     302:	fef617e3          	bne	a2,a5,2f0 <main+0x2f0>
     306:	b7f5                	j	2f2 <main+0x2f2>
        if (errs == 0)
     308:	e891                	bnez	s1,31c <main+0x31c>
            printf("[HI-child] PASS: data intact after pressure\n");
     30a:	00001517          	auipc	a0,0x1
     30e:	f9650513          	addi	a0,a0,-106 # 12a0 <malloc+0x242>
     312:	499000ef          	jal	faa <printf>
        exit(0);
     316:	4501                	li	a0,0
     318:	007000ef          	jal	b1e <exit>
            printf("[HI-child] WARN: %d pages corrupted\n", errs);
     31c:	85a6                	mv	a1,s1
     31e:	00001517          	auipc	a0,0x1
     322:	fb250513          	addi	a0,a0,-78 # 12d0 <malloc+0x272>
     326:	485000ef          	jal	faa <printf>
     32a:	b7f5                	j	316 <main+0x316>
        printf("\n[LO-priority child %d]\n", cpid_lo);
     32c:	f1042583          	lw	a1,-240(s0)
     330:	00001517          	auipc	a0,0x1
     334:	03850513          	addi	a0,a0,56 # 1368 <malloc+0x30a>
     338:	473000ef          	jal	faa <printf>
        printf("  pages_evicted   : %d\n", st_lo.pages_evicted);
     33c:	f3c42583          	lw	a1,-196(s0)
     340:	00001517          	auipc	a0,0x1
     344:	04850513          	addi	a0,a0,72 # 1388 <malloc+0x32a>
     348:	463000ef          	jal	faa <printf>
        printf("  pages_swapped_out:%d\n", st_lo.pages_swapped_out);
     34c:	f4442583          	lw	a1,-188(s0)
     350:	00001517          	auipc	a0,0x1
     354:	05050513          	addi	a0,a0,80 # 13a0 <malloc+0x342>
     358:	453000ef          	jal	faa <printf>
        printf("  resident_pages  : %d\n", st_lo.resident_pages);
     35c:	f4842583          	lw	a1,-184(s0)
     360:	00001517          	auipc	a0,0x1
     364:	05850513          	addi	a0,a0,88 # 13b8 <malloc+0x35a>
     368:	443000ef          	jal	faa <printf>
     36c:	bb79                	j	10a <main+0x10a>
        printf("[HI-priority child %d]\n", cpid_hi);
     36e:	f1442583          	lw	a1,-236(s0)
     372:	00001517          	auipc	a0,0x1
     376:	08e50513          	addi	a0,a0,142 # 1400 <malloc+0x3a2>
     37a:	431000ef          	jal	faa <printf>
        printf("  pages_evicted   : %d\n", st_hi.pages_evicted);
     37e:	f5c42583          	lw	a1,-164(s0)
     382:	00001517          	auipc	a0,0x1
     386:	00650513          	addi	a0,a0,6 # 1388 <malloc+0x32a>
     38a:	421000ef          	jal	faa <printf>
        printf("  pages_swapped_out:%d\n", st_hi.pages_swapped_out);
     38e:	f6442583          	lw	a1,-156(s0)
     392:	00001517          	auipc	a0,0x1
     396:	00e50513          	addi	a0,a0,14 # 13a0 <malloc+0x342>
     39a:	411000ef          	jal	faa <printf>
        printf("  resident_pages  : %d\n", st_hi.resident_pages);
     39e:	f6842583          	lw	a1,-152(s0)
     3a2:	00001517          	auipc	a0,0x1
     3a6:	01650513          	addi	a0,a0,22 # 13b8 <malloc+0x35a>
     3aa:	401000ef          	jal	faa <printf>
     3ae:	bbb5                	j	12a <main+0x12a>
        printf("\nFAIL: HI-priority process lost more pages than LO — check scheduler-aware eviction\n");
     3b0:	00001517          	auipc	a0,0x1
     3b4:	0a850513          	addi	a0,a0,168 # 1458 <malloc+0x3fa>
     3b8:	3f3000ef          	jal	faa <printf>
     3bc:	b359                	j	142 <main+0x142>
     3be:	e1d2                	sd	s4,192(sp)
     3c0:	fd56                	sd	s5,184(sp)
     3c2:	f95a                	sd	s6,176(sp)
     3c4:	f55e                	sd	s7,168(sp)
     3c6:	f162                	sd	s8,160(sp)
            printf("FAIL: fork %d failed\n", i);
     3c8:	85ca                	mv	a1,s2
     3ca:	00001517          	auipc	a0,0x1
     3ce:	16650513          	addi	a0,a0,358 # 1530 <malloc+0x4d2>
     3d2:	3d9000ef          	jal	faa <printf>
            exit(1);
     3d6:	4505                	li	a0,1
     3d8:	746000ef          	jal	b1e <exit>
     3dc:	e1d2                	sd	s4,192(sp)
     3de:	fd56                	sd	s5,184(sp)
     3e0:	f95a                	sd	s6,176(sp)
     3e2:	f55e                	sd	s7,168(sp)
     3e4:	f162                	sd	s8,160(sp)
    char *mem = sbrklazy(NPAGES_9 * PGSIZE_9);
     3e6:	00040537          	lui	a0,0x40
     3ea:	716000ef          	jal	b00 <sbrklazy>
     3ee:	8b2a                	mv	s6,a0
    if (mem == SBRK_ERROR) {
     3f0:	57fd                	li	a5,-1
     3f2:	04f50063          	beq	a0,a5,432 <main+0x432>
        mem[i * PGSIZE_9] = PATTERN_9(id, i);
     3f6:	02500993          	li	s3,37
     3fa:	033909bb          	mulw	s3,s2,s3
     3fe:	2985                	addiw	s3,s3,1
     400:	0ff9f993          	zext.b	s3,s3
     404:	872a                	mv	a4,a0
     406:	000406b7          	lui	a3,0x40
     40a:	96aa                	add	a3,a3,a0
     40c:	87ce                	mv	a5,s3
    for (int i = 0; i < NPAGES_9; i++) {
     40e:	6605                	lui	a2,0x1
        mem[i * PGSIZE_9] = PATTERN_9(id, i);
     410:	00f70023          	sb	a5,0(a4)
    for (int i = 0; i < NPAGES_9; i++) {
     414:	27ad                	addiw	a5,a5,11
     416:	0ff7f793          	zext.b	a5,a5
     41a:	9732                	add	a4,a4,a2
     41c:	fed71ae3          	bne	a4,a3,410 <main+0x410>
     420:	4a81                	li	s5,0
    int ok = 1;
     422:	4a05                	li	s4,1
            printf("FAIL: child %d page %d: expected 0x%x got 0x%x\n",
     424:	00001c17          	auipc	s8,0x1
     428:	144c0c13          	addi	s8,s8,324 # 1568 <malloc+0x50a>
    for (int i = 0; i < NPAGES_9; i++) {
     42c:	04000b93          	li	s7,64
     430:	a805                	j	460 <main+0x460>
        printf("FAIL: child %d sbrklazy failed\n", id);
     432:	85ca                	mv	a1,s2
     434:	00001517          	auipc	a0,0x1
     438:	11450513          	addi	a0,a0,276 # 1548 <malloc+0x4ea>
     43c:	36f000ef          	jal	faa <printf>
        return 1;
     440:	4505                	li	a0,1
     442:	a899                	j	498 <main+0x498>
            printf("FAIL: child %d page %d: expected 0x%x got 0x%x\n",
     444:	86ce                	mv	a3,s3
     446:	000a861b          	sext.w	a2,s5
     44a:	85ca                	mv	a1,s2
     44c:	8562                	mv	a0,s8
     44e:	35d000ef          	jal	faa <printf>
            ok = 0;
     452:	8a26                	mv	s4,s1
    for (int i = 0; i < NPAGES_9; i++) {
     454:	0a85                	addi	s5,s5,1
     456:	29ad                	addiw	s3,s3,11
     458:	0ff9f993          	zext.b	s3,s3
     45c:	017a8a63          	beq	s5,s7,470 <main+0x470>
        char got = mem[i * PGSIZE_9];
     460:	00ca9793          	slli	a5,s5,0xc
     464:	97da                	add	a5,a5,s6
     466:	0007c703          	lbu	a4,0(a5)
        if (got != PATTERN_9(id, i)) {
     46a:	fee985e3          	beq	s3,a4,454 <main+0x454>
     46e:	bfd9                	j	444 <main+0x444>
    if (ok)
     470:	020a0663          	beqz	s4,49c <main+0x49c>
        printf("PASS: child %d all %d pages correct under pressure\n",
     474:	04000613          	li	a2,64
     478:	85ca                	mv	a1,s2
     47a:	00001517          	auipc	a0,0x1
     47e:	11e50513          	addi	a0,a0,286 # 1598 <malloc+0x53a>
     482:	329000ef          	jal	faa <printf>
    if (getvmstats(getpid(), &s) == 0) {
     486:	718000ef          	jal	b9e <getpid>
     48a:	f5840593          	addi	a1,s0,-168
     48e:	770000ef          	jal	bfe <getvmstats>
     492:	cd09                	beqz	a0,4ac <main+0x4ac>
    return ok ? 0 : 1;
     494:	001a3513          	seqz	a0,s4
            exit(child_work_9(i));
     498:	686000ef          	jal	b1e <exit>
        printf("FAIL: child %d data corrupted under pressure\n", id);
     49c:	85ca                	mv	a1,s2
     49e:	00001517          	auipc	a0,0x1
     4a2:	13250513          	addi	a0,a0,306 # 15d0 <malloc+0x572>
     4a6:	305000ef          	jal	faa <printf>
     4aa:	bff1                	j	486 <main+0x486>
        printf("INFO: child %d -- faults=%d evicted=%d swapped_out=%d swapped_in=%d resident=%d\n",
     4ac:	f6842803          	lw	a6,-152(s0)
     4b0:	f6042783          	lw	a5,-160(s0)
     4b4:	f6442703          	lw	a4,-156(s0)
     4b8:	f5c42683          	lw	a3,-164(s0)
     4bc:	f5842603          	lw	a2,-168(s0)
     4c0:	85ca                	mv	a1,s2
     4c2:	00001517          	auipc	a0,0x1
     4c6:	13e50513          	addi	a0,a0,318 # 1600 <malloc+0x5a2>
     4ca:	2e1000ef          	jal	faa <printf>
     4ce:	b7d9                	j	494 <main+0x494>
    for (int i = 0; i < NCHILDREN_9; i++) {
     4d0:	2485                	addiw	s1,s1,1
     4d2:	03248163          	beq	s1,s2,4f4 <main+0x4f4>
        int status = -1;
     4d6:	f5342c23          	sw	s3,-168(s0)
        wait(&status);
     4da:	f5840513          	addi	a0,s0,-168
     4de:	648000ef          	jal	b26 <wait>
        if (status != 0) {
     4e2:	f5842603          	lw	a2,-168(s0)
     4e6:	d66d                	beqz	a2,4d0 <main+0x4d0>
            printf("FAIL: child %d exited with status %d\n", i, status);
     4e8:	85a6                	mv	a1,s1
     4ea:	855a                	mv	a0,s6
     4ec:	2bf000ef          	jal	faa <printf>
            all_ok = 0;
     4f0:	8a56                	mv	s4,s5
     4f2:	bff9                	j	4d0 <main+0x4d0>
    if (all_ok)
     4f4:	140a0163          	beqz	s4,636 <main+0x636>
        printf("PASS: all %d children survived memory pressure with correct data\n",
     4f8:	458d                	li	a1,3
     4fa:	00001517          	auipc	a0,0x1
     4fe:	18650513          	addi	a0,a0,390 # 1680 <malloc+0x622>
     502:	2a9000ef          	jal	faa <printf>
    if (getvmstats(getpid(), &ps) == 0) {
     506:	698000ef          	jal	b9e <getpid>
     50a:	f5840593          	addi	a1,s0,-168
     50e:	6f0000ef          	jal	bfe <getvmstats>
     512:	12050963          	beqz	a0,644 <main+0x644>
    printf("=== vmswap5 done ===\n");
     516:	00001517          	auipc	a0,0x1
     51a:	24250513          	addi	a0,a0,578 # 1758 <malloc+0x6fa>
     51e:	28d000ef          	jal	faa <printf>
  test_pa4_9();

  printf("\n--- PA4_10: PTE isolation across children ---\n");
     522:	00001517          	auipc	a0,0x1
     526:	24e50513          	addi	a0,a0,590 # 1770 <malloc+0x712>
     52a:	281000ef          	jal	faa <printf>
    printf("=== Test 7: PTE update isolation across %d children ===\n", N_CHILDREN_10);
     52e:	458d                	li	a1,3
     530:	00001517          	auipc	a0,0x1
     534:	27050513          	addi	a0,a0,624 # 17a0 <malloc+0x742>
     538:	273000ef          	jal	faa <printf>
    printf("    PAGES_EACH=%d  MAXFRAMES=%d\n", PAGES_EACH, MAXFRAMES_10);
     53c:	04000613          	li	a2,64
     540:	45f9                	li	a1,30
     542:	00001517          	auipc	a0,0x1
     546:	29e50513          	addi	a0,a0,670 # 17e0 <malloc+0x782>
     54a:	261000ef          	jal	faa <printf>
        pipe(pipes[i]);
     54e:	f2040513          	addi	a0,s0,-224
     552:	5dc000ef          	jal	b2e <pipe>
     556:	f2840513          	addi	a0,s0,-216
     55a:	5d4000ef          	jal	b2e <pipe>
     55e:	f3040513          	addi	a0,s0,-208
     562:	5cc000ef          	jal	b2e <pipe>
        int pid = fork();
     566:	5b0000ef          	jal	b16 <fork>
     56a:	84aa                	mv	s1,a0
        if (pid == 0)
     56c:	0e050e63          	beqz	a0,668 <main+0x668>
        int pid = fork();
     570:	5a6000ef          	jal	b16 <fork>
        if (pid == 0)
     574:	0e050963          	beqz	a0,666 <main+0x666>
        int pid = fork();
     578:	59e000ef          	jal	b16 <fork>
        if (pid == 0)
     57c:	4489                	li	s1,2
     57e:	0e050563          	beqz	a0,668 <main+0x668>
     582:	f55e                	sd	s7,168(sp)
     584:	f162                	sd	s8,160(sp)
    for (int c = 0; c < N_CHILDREN_10; c++)
     586:	f2040493          	addi	s1,s0,-224
     58a:	f5840993          	addi	s3,s0,-168
     58e:	f3840a13          	addi	s4,s0,-200
        if (pid == 0)
     592:	894e                	mv	s2,s3
        close(pipes[c][1]);
     594:	40c8                	lw	a0,4(s1)
     596:	5b0000ef          	jal	b46 <close>
        read(pipes[c][0], &reports[c], sizeof(ChildReport_10));
     59a:	4671                	li	a2,28
     59c:	85ca                	mv	a1,s2
     59e:	4088                	lw	a0,0(s1)
     5a0:	596000ef          	jal	b36 <read>
        close(pipes[c][0]);
     5a4:	4088                	lw	a0,0(s1)
     5a6:	5a0000ef          	jal	b46 <close>
    for (int c = 0; c < N_CHILDREN_10; c++)
     5aa:	04a1                	addi	s1,s1,8
     5ac:	0971                	addi	s2,s2,28
     5ae:	ff4493e3          	bne	s1,s4,594 <main+0x594>
        wait(0);
     5b2:	4501                	li	a0,0
     5b4:	572000ef          	jal	b26 <wait>
     5b8:	4501                	li	a0,0
     5ba:	56c000ef          	jal	b26 <wait>
     5be:	4501                	li	a0,0
     5c0:	566000ef          	jal	b26 <wait>
    printf("\n[results]\n");
     5c4:	00001517          	auipc	a0,0x1
     5c8:	30450513          	addi	a0,a0,772 # 18c8 <malloc+0x86a>
     5cc:	1df000ef          	jal	faa <printf>
     5d0:	84ce                	mv	s1,s3
    int all_ok = 1;
     5d2:	4a05                	li	s4,1
    for (int c = 0; c < N_CHILDREN_10; c++)
     5d4:	4901                	li	s2,0
        printf("  child %d (pid=%d): faults=%d evicted=%d sout=%d sin=%d ",
     5d6:	00001b97          	auipc	s7,0x1
     5da:	302b8b93          	addi	s7,s7,770 # 18d8 <malloc+0x87a>
        printf("res=%d errors=%d\n",
     5de:	00001b17          	auipc	s6,0x1
     5e2:	33ab0b13          	addi	s6,s6,826 # 1918 <malloc+0x8ba>
    for (int c = 0; c < N_CHILDREN_10; c++)
     5e6:	4a8d                	li	s5,3
        printf("  child %d (pid=%d): faults=%d evicted=%d sout=%d sin=%d ",
     5e8:	0104a803          	lw	a6,16(s1)
     5ec:	44dc                	lw	a5,12(s1)
     5ee:	4498                	lw	a4,8(s1)
     5f0:	40d4                	lw	a3,4(s1)
     5f2:	4090                	lw	a2,0(s1)
     5f4:	85ca                	mv	a1,s2
     5f6:	855e                	mv	a0,s7
     5f8:	1b3000ef          	jal	faa <printf>
        printf("res=%d errors=%d\n",
     5fc:	4c90                	lw	a2,24(s1)
     5fe:	48cc                	lw	a1,20(s1)
     600:	855a                	mv	a0,s6
     602:	1a9000ef          	jal	faa <printf>
        if (r->errors != 0)
     606:	4c9c                	lw	a5,24(s1)
            all_ok = 0;
     608:	0017b793          	seqz	a5,a5
     60c:	40f007b3          	neg	a5,a5
     610:	00fa7a33          	and	s4,s4,a5
    for (int c = 0; c < N_CHILDREN_10; c++)
     614:	2905                	addiw	s2,s2,1
     616:	04f1                	addi	s1,s1,28
     618:	fd5918e3          	bne	s2,s5,5e8 <main+0x5e8>
     61c:	894e                	mv	s2,s3
    for (int c = 0; c < N_CHILDREN_10; c++)
     61e:	4481                	li	s1,0
        if (reports[c].page_faults < PAGES_EACH)
     620:	4b75                	li	s6,29
            printf("  PASS: child %d faults=%d >= %d\n",
     622:	00001c17          	auipc	s8,0x1
     626:	33ec0c13          	addi	s8,s8,830 # 1960 <malloc+0x902>
            printf("  FAIL: child %d faults=%d < expected %d\n",
     62a:	00001b97          	auipc	s7,0x1
     62e:	306b8b93          	addi	s7,s7,774 # 1930 <malloc+0x8d2>
    for (int c = 0; c < N_CHILDREN_10; c++)
     632:	4a8d                	li	s5,3
     634:	a2e1                	j	7fc <main+0x7fc>
        printf("FAIL: one or more children reported corruption under pressure\n");
     636:	00001517          	auipc	a0,0x1
     63a:	09250513          	addi	a0,a0,146 # 16c8 <malloc+0x66a>
     63e:	16d000ef          	jal	faa <printf>
     642:	b5d1                	j	506 <main+0x506>
        printf("INFO: parent -- faults=%d evicted=%d swapped_out=%d swapped_in=%d resident=%d\n",
     644:	f6842783          	lw	a5,-152(s0)
     648:	f6042703          	lw	a4,-160(s0)
     64c:	f6442683          	lw	a3,-156(s0)
     650:	f5c42603          	lw	a2,-164(s0)
     654:	f5842583          	lw	a1,-168(s0)
     658:	00001517          	auipc	a0,0x1
     65c:	0b050513          	addi	a0,a0,176 # 1708 <malloc+0x6aa>
     660:	14b000ef          	jal	faa <printf>
     664:	bd4d                	j	516 <main+0x516>
    for (int c = 0; c < N_CHILDREN_10; c++)
     666:	4485                	li	s1,1
     668:	f55e                	sd	s7,168(sp)
     66a:	f162                	sd	s8,160(sp)
     66c:	f2040993          	addi	s3,s0,-224
            for (int i = 0; i < N_CHILDREN_10; i++)
     670:	4901                	li	s2,0
     672:	4a0d                	li	s4,3
     674:	a029                	j	67e <main+0x67e>
     676:	2905                	addiw	s2,s2,1
     678:	09a1                	addi	s3,s3,8
     67a:	01490d63          	beq	s2,s4,694 <main+0x694>
                close(pipes[i][0]);
     67e:	0009a503          	lw	a0,0(s3)
     682:	4c4000ef          	jal	b46 <close>
                if (i != c)
     686:	ff2488e3          	beq	s1,s2,676 <main+0x676>
                    close(pipes[i][1]);
     68a:	0049a503          	lw	a0,4(s3)
     68e:	4b8000ef          	jal	b46 <close>
     692:	b7d5                	j	676 <main+0x676>
            rep.pid = getpid();
     694:	50a000ef          	jal	b9e <getpid>
     698:	f2a42c23          	sw	a0,-200(s0)
            rep.errors = 0;
     69c:	f4042823          	sw	zero,-176(s0)
            char *mem = sbrklazy((long)PAGES_EACH * PAGE_SIZE_10);
     6a0:	6579                	lui	a0,0x1e
     6a2:	45e000ef          	jal	b00 <sbrklazy>
     6a6:	8a2a                	mv	s4,a0
            if (mem == (char *)-1)
     6a8:	57fd                	li	a5,-1
     6aa:	04f50f63          	beq	a0,a5,708 <main+0x708>
                mem[i * PAGE_SIZE_10] = (char)((c * 100 + i) & 0xFF);
     6ae:	06400793          	li	a5,100
     6b2:	02f487bb          	mulw	a5,s1,a5
     6b6:	0ff7f793          	zext.b	a5,a5
     6ba:	862a                	mv	a2,a0
     6bc:	65f9                	lui	a1,0x1e
     6be:	95aa                	add	a1,a1,a0
     6c0:	86aa                	mv	a3,a0
     6c2:	873e                	mv	a4,a5
            for (int i = 0; i < PAGES_EACH; i++)
     6c4:	6505                	lui	a0,0x1
                mem[i * PAGE_SIZE_10] = (char)((c * 100 + i) & 0xFF);
     6c6:	00e68023          	sb	a4,0(a3) # 40000 <base+0x3dff0>
            for (int i = 0; i < PAGES_EACH; i++)
     6ca:	2705                	addiw	a4,a4,1
     6cc:	0ff77713          	zext.b	a4,a4
     6d0:	96aa                	add	a3,a3,a0
     6d2:	feb69ae3          	bne	a3,a1,6c6 <main+0x6c6>
     6d6:	4705                	li	a4,1
            for (int i = 0; i < PAGES_EACH; i++)
     6d8:	6585                	lui	a1,0x1
     6da:	46fd                	li	a3,31
                mem[i * PAGE_SIZE_10] = (char)((c * 100 + i + 1) & 0xFF);
     6dc:	00f7053b          	addw	a0,a4,a5
     6e0:	00a60023          	sb	a0,0(a2) # 1000 <free+0x24>
            for (int i = 0; i < PAGES_EACH; i++)
     6e4:	0705                	addi	a4,a4,1
     6e6:	962e                	add	a2,a2,a1
     6e8:	fed71ae3          	bne	a4,a3,6dc <main+0x6dc>
     6ec:	2785                	addiw	a5,a5,1
     6ee:	0ff7f913          	zext.b	s2,a5
     6f2:	4981                	li	s3,0
                    printf("  child %d ERROR: mem[%d*PAGE_SIZE] = %d != expected %d\n",
     6f4:	00001b97          	auipc	s7,0x1
     6f8:	114b8b93          	addi	s7,s7,276 # 1808 <malloc+0x7aa>
                    printf("hello world\n");
     6fc:	00001b17          	auipc	s6,0x1
     700:	14cb0b13          	addi	s6,s6,332 # 1848 <malloc+0x7ea>
            for (int i = 0; i < PAGES_EACH; i++)
     704:	4af9                	li	s5,30
     706:	a81d                	j	73c <main+0x73c>
                rep.errors = 99;
     708:	06300793          	li	a5,99
     70c:	f4f42823          	sw	a5,-176(s0)
                goto done_10;
     710:	a8b9                	j	76e <main+0x76e>
                    printf("  child %d ERROR: mem[%d*PAGE_SIZE] = %d != expected %d\n",
     712:	874a                	mv	a4,s2
     714:	0009861b          	sext.w	a2,s3
     718:	85a6                	mv	a1,s1
     71a:	855e                	mv	a0,s7
     71c:	08f000ef          	jal	faa <printf>
                    printf("hello world\n");
     720:	855a                	mv	a0,s6
     722:	089000ef          	jal	faa <printf>
                    rep.errors++;
     726:	f5042783          	lw	a5,-176(s0)
     72a:	2785                	addiw	a5,a5,1
     72c:	f4f42823          	sw	a5,-176(s0)
            for (int i = 0; i < PAGES_EACH; i++)
     730:	0985                	addi	s3,s3,1
     732:	2905                	addiw	s2,s2,1
     734:	0ff97913          	zext.b	s2,s2
     738:	01598a63          	beq	s3,s5,74c <main+0x74c>
                if (mem[i * PAGE_SIZE_10] != exp)
     73c:	00c99793          	slli	a5,s3,0xc
     740:	97d2                	add	a5,a5,s4
     742:	0007c683          	lbu	a3,0(a5)
     746:	ff2685e3          	beq	a3,s2,730 <main+0x730>
     74a:	b7e1                	j	712 <main+0x712>
            if (getvmstats(rep.pid, &s) != 0)
     74c:	f5840593          	addi	a1,s0,-168
     750:	f3842503          	lw	a0,-200(s0)
     754:	4aa000ef          	jal	bfe <getvmstats>
     758:	c939                	beqz	a0,7ae <main+0x7ae>
                rep.errors++;
     75a:	f5042783          	lw	a5,-176(s0)
     75e:	2785                	addiw	a5,a5,1
     760:	f4f42823          	sw	a5,-176(s0)
            if (s.page_faults < PAGES_EACH)
     764:	f5842603          	lw	a2,-168(s0)
     768:	47f5                	li	a5,29
     76a:	06c7d763          	bge	a5,a2,7d8 <main+0x7d8>
            printf("child %d writing rep: pid=%d faults=%d evicted=%d\n",
     76e:	f4042703          	lw	a4,-192(s0)
     772:	f3c42683          	lw	a3,-196(s0)
     776:	f3842603          	lw	a2,-200(s0)
     77a:	85a6                	mv	a1,s1
     77c:	00001517          	auipc	a0,0x1
     780:	11450513          	addi	a0,a0,276 # 1890 <malloc+0x832>
     784:	027000ef          	jal	faa <printf>
            write(pipes[c][1], &rep, sizeof(rep));
     788:	048e                	slli	s1,s1,0x3
     78a:	fb048793          	addi	a5,s1,-80
     78e:	008784b3          	add	s1,a5,s0
     792:	4671                	li	a2,28
     794:	f3840593          	addi	a1,s0,-200
     798:	f744a503          	lw	a0,-140(s1)
     79c:	3a2000ef          	jal	b3e <write>
            close(pipes[c][1]);
     7a0:	f744a503          	lw	a0,-140(s1)
     7a4:	3a2000ef          	jal	b46 <close>
            exit(0);
     7a8:	4501                	li	a0,0
     7aa:	374000ef          	jal	b1e <exit>
                rep.page_faults = s.page_faults;
     7ae:	f5842783          	lw	a5,-168(s0)
     7b2:	f2f42e23          	sw	a5,-196(s0)
                rep.pages_evicted = s.pages_evicted;
     7b6:	f5c42783          	lw	a5,-164(s0)
     7ba:	f4f42023          	sw	a5,-192(s0)
                rep.pages_swapped_out = s.pages_swapped_out;
     7be:	f6442783          	lw	a5,-156(s0)
     7c2:	f4f42223          	sw	a5,-188(s0)
                rep.pages_swapped_in = s.pages_swapped_in;
     7c6:	f6042783          	lw	a5,-160(s0)
     7ca:	f4f42423          	sw	a5,-184(s0)
                rep.resident_pages = s.resident_pages;
     7ce:	f6842783          	lw	a5,-152(s0)
     7d2:	f4f42623          	sw	a5,-180(s0)
     7d6:	b779                	j	764 <main+0x764>
                printf("  child %d WARN: page_faults=%d < PAGES_EACH=%d\n",
     7d8:	46f9                	li	a3,30
     7da:	85a6                	mv	a1,s1
     7dc:	00001517          	auipc	a0,0x1
     7e0:	07c50513          	addi	a0,a0,124 # 1858 <malloc+0x7fa>
     7e4:	7c6000ef          	jal	faa <printf>
     7e8:	b759                	j	76e <main+0x76e>
            printf("  PASS: child %d faults=%d >= %d\n",
     7ea:	46f9                	li	a3,30
     7ec:	85a6                	mv	a1,s1
     7ee:	8562                	mv	a0,s8
     7f0:	7ba000ef          	jal	faa <printf>
    for (int c = 0; c < N_CHILDREN_10; c++)
     7f4:	2485                	addiw	s1,s1,1
     7f6:	0971                	addi	s2,s2,28
     7f8:	01548d63          	beq	s1,s5,812 <main+0x812>
        if (reports[c].page_faults < PAGES_EACH)
     7fc:	00492603          	lw	a2,4(s2)
     800:	fecb45e3          	blt	s6,a2,7ea <main+0x7ea>
            printf("  FAIL: child %d faults=%d < expected %d\n",
     804:	46f9                	li	a3,30
     806:	85a6                	mv	a1,s1
     808:	855e                	mv	a0,s7
     80a:	7a0000ef          	jal	faa <printf>
            all_ok = 0;
     80e:	4a01                	li	s4,0
     810:	b7d5                	j	7f4 <main+0x7f4>
    for (int a = 0; a < N_CHILDREN_10; a++)
     812:	4b81                	li	s7,0
        for (int b = a + 1; b < N_CHILDREN_10; b++)
     814:	4b0d                	li	s6,3
                reports[a].page_faults > 0 &&
     816:	4c79                	li	s8,30
     818:	a815                	j	84c <main+0x84c>
                printf("  WARN: child %d and %d have identical fault counts – check isolation\n",
     81a:	8626                	mv	a2,s1
     81c:	85de                	mv	a1,s7
     81e:	00001517          	auipc	a0,0x1
     822:	16a50513          	addi	a0,a0,362 # 1988 <malloc+0x92a>
     826:	784000ef          	jal	faa <printf>
        for (int b = a + 1; b < N_CHILDREN_10; b++)
     82a:	2485                	addiw	s1,s1,1
     82c:	0971                	addi	s2,s2,28
     82e:	01648d63          	beq	s1,s6,848 <main+0x848>
            if (reports[a].page_faults == reports[b].page_faults &&
     832:	0049a783          	lw	a5,4(s3)
     836:	02092703          	lw	a4,32(s2)
     83a:	fef718e3          	bne	a4,a5,82a <main+0x82a>
     83e:	fef056e3          	blez	a5,82a <main+0x82a>
                reports[a].page_faults > 0 &&
     842:	ff8784e3          	beq	a5,s8,82a <main+0x82a>
     846:	bfd1                	j	81a <main+0x81a>
    for (int a = 0; a < N_CHILDREN_10; a++)
     848:	09f1                	addi	s3,s3,28
     84a:	8bd6                	mv	s7,s5
        for (int b = a + 1; b < N_CHILDREN_10; b++)
     84c:	001b8a9b          	addiw	s5,s7,1
     850:	016a8563          	beq	s5,s6,85a <main+0x85a>
     854:	894e                	mv	s2,s3
     856:	84d6                	mv	s1,s5
     858:	bfe9                	j	832 <main+0x832>
    if (all_ok)
     85a:	020a1163          	bnez	s4,87c <main+0x87c>
    printf("=== Test 7 done ===\n");
     85e:	00001517          	auipc	a0,0x1
     862:	1aa50513          	addi	a0,a0,426 # 1a08 <malloc+0x9aa>
     866:	744000ef          	jal	faa <printf>
  test_pa4_10();

  printf("\nPA4_C done.\n");
     86a:	00001517          	auipc	a0,0x1
     86e:	1b650513          	addi	a0,a0,438 # 1a20 <malloc+0x9c2>
     872:	738000ef          	jal	faa <printf>
  exit(0);
     876:	4501                	li	a0,0
     878:	2a6000ef          	jal	b1e <exit>
        printf("  PASS: all children verified correctly\n");
     87c:	00001517          	auipc	a0,0x1
     880:	15c50513          	addi	a0,a0,348 # 19d8 <malloc+0x97a>
     884:	726000ef          	jal	faa <printf>
     888:	bfd9                	j	85e <main+0x85e>

000000000000088a <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
     88a:	1141                	addi	sp,sp,-16
     88c:	e406                	sd	ra,8(sp)
     88e:	e022                	sd	s0,0(sp)
     890:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
     892:	f6eff0ef          	jal	0 <main>
  exit(r);
     896:	288000ef          	jal	b1e <exit>

000000000000089a <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
     89a:	1141                	addi	sp,sp,-16
     89c:	e422                	sd	s0,8(sp)
     89e:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
     8a0:	87aa                	mv	a5,a0
     8a2:	0585                	addi	a1,a1,1 # 1001 <free+0x25>
     8a4:	0785                	addi	a5,a5,1
     8a6:	fff5c703          	lbu	a4,-1(a1)
     8aa:	fee78fa3          	sb	a4,-1(a5)
     8ae:	fb75                	bnez	a4,8a2 <strcpy+0x8>
    ;
  return os;
}
     8b0:	6422                	ld	s0,8(sp)
     8b2:	0141                	addi	sp,sp,16
     8b4:	8082                	ret

00000000000008b6 <strcmp>:

int
strcmp(const char *p, const char *q)
{
     8b6:	1141                	addi	sp,sp,-16
     8b8:	e422                	sd	s0,8(sp)
     8ba:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
     8bc:	00054783          	lbu	a5,0(a0)
     8c0:	cb91                	beqz	a5,8d4 <strcmp+0x1e>
     8c2:	0005c703          	lbu	a4,0(a1)
     8c6:	00f71763          	bne	a4,a5,8d4 <strcmp+0x1e>
    p++, q++;
     8ca:	0505                	addi	a0,a0,1
     8cc:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
     8ce:	00054783          	lbu	a5,0(a0)
     8d2:	fbe5                	bnez	a5,8c2 <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
     8d4:	0005c503          	lbu	a0,0(a1)
}
     8d8:	40a7853b          	subw	a0,a5,a0
     8dc:	6422                	ld	s0,8(sp)
     8de:	0141                	addi	sp,sp,16
     8e0:	8082                	ret

00000000000008e2 <strlen>:

uint
strlen(const char *s)
{
     8e2:	1141                	addi	sp,sp,-16
     8e4:	e422                	sd	s0,8(sp)
     8e6:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
     8e8:	00054783          	lbu	a5,0(a0)
     8ec:	cf91                	beqz	a5,908 <strlen+0x26>
     8ee:	0505                	addi	a0,a0,1
     8f0:	87aa                	mv	a5,a0
     8f2:	86be                	mv	a3,a5
     8f4:	0785                	addi	a5,a5,1
     8f6:	fff7c703          	lbu	a4,-1(a5)
     8fa:	ff65                	bnez	a4,8f2 <strlen+0x10>
     8fc:	40a6853b          	subw	a0,a3,a0
     900:	2505                	addiw	a0,a0,1
    ;
  return n;
}
     902:	6422                	ld	s0,8(sp)
     904:	0141                	addi	sp,sp,16
     906:	8082                	ret
  for(n = 0; s[n]; n++)
     908:	4501                	li	a0,0
     90a:	bfe5                	j	902 <strlen+0x20>

000000000000090c <memset>:

void*
memset(void *dst, int c, uint n)
{
     90c:	1141                	addi	sp,sp,-16
     90e:	e422                	sd	s0,8(sp)
     910:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
     912:	ca19                	beqz	a2,928 <memset+0x1c>
     914:	87aa                	mv	a5,a0
     916:	1602                	slli	a2,a2,0x20
     918:	9201                	srli	a2,a2,0x20
     91a:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
     91e:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
     922:	0785                	addi	a5,a5,1
     924:	fee79de3          	bne	a5,a4,91e <memset+0x12>
  }
  return dst;
}
     928:	6422                	ld	s0,8(sp)
     92a:	0141                	addi	sp,sp,16
     92c:	8082                	ret

000000000000092e <strchr>:

char*
strchr(const char *s, char c)
{
     92e:	1141                	addi	sp,sp,-16
     930:	e422                	sd	s0,8(sp)
     932:	0800                	addi	s0,sp,16
  for(; *s; s++)
     934:	00054783          	lbu	a5,0(a0)
     938:	cb99                	beqz	a5,94e <strchr+0x20>
    if(*s == c)
     93a:	00f58763          	beq	a1,a5,948 <strchr+0x1a>
  for(; *s; s++)
     93e:	0505                	addi	a0,a0,1
     940:	00054783          	lbu	a5,0(a0)
     944:	fbfd                	bnez	a5,93a <strchr+0xc>
      return (char*)s;
  return 0;
     946:	4501                	li	a0,0
}
     948:	6422                	ld	s0,8(sp)
     94a:	0141                	addi	sp,sp,16
     94c:	8082                	ret
  return 0;
     94e:	4501                	li	a0,0
     950:	bfe5                	j	948 <strchr+0x1a>

0000000000000952 <gets>:

char*
gets(char *buf, int max)
{
     952:	711d                	addi	sp,sp,-96
     954:	ec86                	sd	ra,88(sp)
     956:	e8a2                	sd	s0,80(sp)
     958:	e4a6                	sd	s1,72(sp)
     95a:	e0ca                	sd	s2,64(sp)
     95c:	fc4e                	sd	s3,56(sp)
     95e:	f852                	sd	s4,48(sp)
     960:	f456                	sd	s5,40(sp)
     962:	f05a                	sd	s6,32(sp)
     964:	ec5e                	sd	s7,24(sp)
     966:	1080                	addi	s0,sp,96
     968:	8baa                	mv	s7,a0
     96a:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
     96c:	892a                	mv	s2,a0
     96e:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
     970:	4aa9                	li	s5,10
     972:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
     974:	89a6                	mv	s3,s1
     976:	2485                	addiw	s1,s1,1
     978:	0344d663          	bge	s1,s4,9a4 <gets+0x52>
    cc = read(0, &c, 1);
     97c:	4605                	li	a2,1
     97e:	faf40593          	addi	a1,s0,-81
     982:	4501                	li	a0,0
     984:	1b2000ef          	jal	b36 <read>
    if(cc < 1)
     988:	00a05e63          	blez	a0,9a4 <gets+0x52>
    buf[i++] = c;
     98c:	faf44783          	lbu	a5,-81(s0)
     990:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
     994:	01578763          	beq	a5,s5,9a2 <gets+0x50>
     998:	0905                	addi	s2,s2,1
     99a:	fd679de3          	bne	a5,s6,974 <gets+0x22>
    buf[i++] = c;
     99e:	89a6                	mv	s3,s1
     9a0:	a011                	j	9a4 <gets+0x52>
     9a2:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
     9a4:	99de                	add	s3,s3,s7
     9a6:	00098023          	sb	zero,0(s3)
  return buf;
}
     9aa:	855e                	mv	a0,s7
     9ac:	60e6                	ld	ra,88(sp)
     9ae:	6446                	ld	s0,80(sp)
     9b0:	64a6                	ld	s1,72(sp)
     9b2:	6906                	ld	s2,64(sp)
     9b4:	79e2                	ld	s3,56(sp)
     9b6:	7a42                	ld	s4,48(sp)
     9b8:	7aa2                	ld	s5,40(sp)
     9ba:	7b02                	ld	s6,32(sp)
     9bc:	6be2                	ld	s7,24(sp)
     9be:	6125                	addi	sp,sp,96
     9c0:	8082                	ret

00000000000009c2 <stat>:

int
stat(const char *n, struct stat *st)
{
     9c2:	1101                	addi	sp,sp,-32
     9c4:	ec06                	sd	ra,24(sp)
     9c6:	e822                	sd	s0,16(sp)
     9c8:	e04a                	sd	s2,0(sp)
     9ca:	1000                	addi	s0,sp,32
     9cc:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
     9ce:	4581                	li	a1,0
     9d0:	18e000ef          	jal	b5e <open>
  if(fd < 0)
     9d4:	02054263          	bltz	a0,9f8 <stat+0x36>
     9d8:	e426                	sd	s1,8(sp)
     9da:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
     9dc:	85ca                	mv	a1,s2
     9de:	198000ef          	jal	b76 <fstat>
     9e2:	892a                	mv	s2,a0
  close(fd);
     9e4:	8526                	mv	a0,s1
     9e6:	160000ef          	jal	b46 <close>
  return r;
     9ea:	64a2                	ld	s1,8(sp)
}
     9ec:	854a                	mv	a0,s2
     9ee:	60e2                	ld	ra,24(sp)
     9f0:	6442                	ld	s0,16(sp)
     9f2:	6902                	ld	s2,0(sp)
     9f4:	6105                	addi	sp,sp,32
     9f6:	8082                	ret
    return -1;
     9f8:	597d                	li	s2,-1
     9fa:	bfcd                	j	9ec <stat+0x2a>

00000000000009fc <atoi>:

int
atoi(const char *s)
{
     9fc:	1141                	addi	sp,sp,-16
     9fe:	e422                	sd	s0,8(sp)
     a00:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
     a02:	00054683          	lbu	a3,0(a0)
     a06:	fd06879b          	addiw	a5,a3,-48
     a0a:	0ff7f793          	zext.b	a5,a5
     a0e:	4625                	li	a2,9
     a10:	02f66863          	bltu	a2,a5,a40 <atoi+0x44>
     a14:	872a                	mv	a4,a0
  n = 0;
     a16:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
     a18:	0705                	addi	a4,a4,1
     a1a:	0025179b          	slliw	a5,a0,0x2
     a1e:	9fa9                	addw	a5,a5,a0
     a20:	0017979b          	slliw	a5,a5,0x1
     a24:	9fb5                	addw	a5,a5,a3
     a26:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
     a2a:	00074683          	lbu	a3,0(a4)
     a2e:	fd06879b          	addiw	a5,a3,-48
     a32:	0ff7f793          	zext.b	a5,a5
     a36:	fef671e3          	bgeu	a2,a5,a18 <atoi+0x1c>
  return n;
}
     a3a:	6422                	ld	s0,8(sp)
     a3c:	0141                	addi	sp,sp,16
     a3e:	8082                	ret
  n = 0;
     a40:	4501                	li	a0,0
     a42:	bfe5                	j	a3a <atoi+0x3e>

0000000000000a44 <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
     a44:	1141                	addi	sp,sp,-16
     a46:	e422                	sd	s0,8(sp)
     a48:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
     a4a:	02b57463          	bgeu	a0,a1,a72 <memmove+0x2e>
    while(n-- > 0)
     a4e:	00c05f63          	blez	a2,a6c <memmove+0x28>
     a52:	1602                	slli	a2,a2,0x20
     a54:	9201                	srli	a2,a2,0x20
     a56:	00c507b3          	add	a5,a0,a2
  dst = vdst;
     a5a:	872a                	mv	a4,a0
      *dst++ = *src++;
     a5c:	0585                	addi	a1,a1,1
     a5e:	0705                	addi	a4,a4,1
     a60:	fff5c683          	lbu	a3,-1(a1)
     a64:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
     a68:	fef71ae3          	bne	a4,a5,a5c <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
     a6c:	6422                	ld	s0,8(sp)
     a6e:	0141                	addi	sp,sp,16
     a70:	8082                	ret
    dst += n;
     a72:	00c50733          	add	a4,a0,a2
    src += n;
     a76:	95b2                	add	a1,a1,a2
    while(n-- > 0)
     a78:	fec05ae3          	blez	a2,a6c <memmove+0x28>
     a7c:	fff6079b          	addiw	a5,a2,-1
     a80:	1782                	slli	a5,a5,0x20
     a82:	9381                	srli	a5,a5,0x20
     a84:	fff7c793          	not	a5,a5
     a88:	97ba                	add	a5,a5,a4
      *--dst = *--src;
     a8a:	15fd                	addi	a1,a1,-1
     a8c:	177d                	addi	a4,a4,-1
     a8e:	0005c683          	lbu	a3,0(a1)
     a92:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
     a96:	fee79ae3          	bne	a5,a4,a8a <memmove+0x46>
     a9a:	bfc9                	j	a6c <memmove+0x28>

0000000000000a9c <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
     a9c:	1141                	addi	sp,sp,-16
     a9e:	e422                	sd	s0,8(sp)
     aa0:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
     aa2:	ca05                	beqz	a2,ad2 <memcmp+0x36>
     aa4:	fff6069b          	addiw	a3,a2,-1
     aa8:	1682                	slli	a3,a3,0x20
     aaa:	9281                	srli	a3,a3,0x20
     aac:	0685                	addi	a3,a3,1
     aae:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
     ab0:	00054783          	lbu	a5,0(a0)
     ab4:	0005c703          	lbu	a4,0(a1)
     ab8:	00e79863          	bne	a5,a4,ac8 <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
     abc:	0505                	addi	a0,a0,1
    p2++;
     abe:	0585                	addi	a1,a1,1
  while (n-- > 0) {
     ac0:	fed518e3          	bne	a0,a3,ab0 <memcmp+0x14>
  }
  return 0;
     ac4:	4501                	li	a0,0
     ac6:	a019                	j	acc <memcmp+0x30>
      return *p1 - *p2;
     ac8:	40e7853b          	subw	a0,a5,a4
}
     acc:	6422                	ld	s0,8(sp)
     ace:	0141                	addi	sp,sp,16
     ad0:	8082                	ret
  return 0;
     ad2:	4501                	li	a0,0
     ad4:	bfe5                	j	acc <memcmp+0x30>

0000000000000ad6 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
     ad6:	1141                	addi	sp,sp,-16
     ad8:	e406                	sd	ra,8(sp)
     ada:	e022                	sd	s0,0(sp)
     adc:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
     ade:	f67ff0ef          	jal	a44 <memmove>
}
     ae2:	60a2                	ld	ra,8(sp)
     ae4:	6402                	ld	s0,0(sp)
     ae6:	0141                	addi	sp,sp,16
     ae8:	8082                	ret

0000000000000aea <sbrk>:

char *
sbrk(int n) {
     aea:	1141                	addi	sp,sp,-16
     aec:	e406                	sd	ra,8(sp)
     aee:	e022                	sd	s0,0(sp)
     af0:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
     af2:	4585                	li	a1,1
     af4:	0b2000ef          	jal	ba6 <sys_sbrk>
}
     af8:	60a2                	ld	ra,8(sp)
     afa:	6402                	ld	s0,0(sp)
     afc:	0141                	addi	sp,sp,16
     afe:	8082                	ret

0000000000000b00 <sbrklazy>:

char *
sbrklazy(int n) {
     b00:	1141                	addi	sp,sp,-16
     b02:	e406                	sd	ra,8(sp)
     b04:	e022                	sd	s0,0(sp)
     b06:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
     b08:	4589                	li	a1,2
     b0a:	09c000ef          	jal	ba6 <sys_sbrk>
}
     b0e:	60a2                	ld	ra,8(sp)
     b10:	6402                	ld	s0,0(sp)
     b12:	0141                	addi	sp,sp,16
     b14:	8082                	ret

0000000000000b16 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
     b16:	4885                	li	a7,1
 ecall
     b18:	00000073          	ecall
 ret
     b1c:	8082                	ret

0000000000000b1e <exit>:
.global exit
exit:
 li a7, SYS_exit
     b1e:	4889                	li	a7,2
 ecall
     b20:	00000073          	ecall
 ret
     b24:	8082                	ret

0000000000000b26 <wait>:
.global wait
wait:
 li a7, SYS_wait
     b26:	488d                	li	a7,3
 ecall
     b28:	00000073          	ecall
 ret
     b2c:	8082                	ret

0000000000000b2e <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
     b2e:	4891                	li	a7,4
 ecall
     b30:	00000073          	ecall
 ret
     b34:	8082                	ret

0000000000000b36 <read>:
.global read
read:
 li a7, SYS_read
     b36:	4895                	li	a7,5
 ecall
     b38:	00000073          	ecall
 ret
     b3c:	8082                	ret

0000000000000b3e <write>:
.global write
write:
 li a7, SYS_write
     b3e:	48c1                	li	a7,16
 ecall
     b40:	00000073          	ecall
 ret
     b44:	8082                	ret

0000000000000b46 <close>:
.global close
close:
 li a7, SYS_close
     b46:	48d5                	li	a7,21
 ecall
     b48:	00000073          	ecall
 ret
     b4c:	8082                	ret

0000000000000b4e <kill>:
.global kill
kill:
 li a7, SYS_kill
     b4e:	4899                	li	a7,6
 ecall
     b50:	00000073          	ecall
 ret
     b54:	8082                	ret

0000000000000b56 <exec>:
.global exec
exec:
 li a7, SYS_exec
     b56:	489d                	li	a7,7
 ecall
     b58:	00000073          	ecall
 ret
     b5c:	8082                	ret

0000000000000b5e <open>:
.global open
open:
 li a7, SYS_open
     b5e:	48bd                	li	a7,15
 ecall
     b60:	00000073          	ecall
 ret
     b64:	8082                	ret

0000000000000b66 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
     b66:	48c5                	li	a7,17
 ecall
     b68:	00000073          	ecall
 ret
     b6c:	8082                	ret

0000000000000b6e <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
     b6e:	48c9                	li	a7,18
 ecall
     b70:	00000073          	ecall
 ret
     b74:	8082                	ret

0000000000000b76 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
     b76:	48a1                	li	a7,8
 ecall
     b78:	00000073          	ecall
 ret
     b7c:	8082                	ret

0000000000000b7e <link>:
.global link
link:
 li a7, SYS_link
     b7e:	48cd                	li	a7,19
 ecall
     b80:	00000073          	ecall
 ret
     b84:	8082                	ret

0000000000000b86 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
     b86:	48d1                	li	a7,20
 ecall
     b88:	00000073          	ecall
 ret
     b8c:	8082                	ret

0000000000000b8e <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
     b8e:	48a5                	li	a7,9
 ecall
     b90:	00000073          	ecall
 ret
     b94:	8082                	ret

0000000000000b96 <dup>:
.global dup
dup:
 li a7, SYS_dup
     b96:	48a9                	li	a7,10
 ecall
     b98:	00000073          	ecall
 ret
     b9c:	8082                	ret

0000000000000b9e <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
     b9e:	48ad                	li	a7,11
 ecall
     ba0:	00000073          	ecall
 ret
     ba4:	8082                	ret

0000000000000ba6 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
     ba6:	48b1                	li	a7,12
 ecall
     ba8:	00000073          	ecall
 ret
     bac:	8082                	ret

0000000000000bae <pause>:
.global pause
pause:
 li a7, SYS_pause
     bae:	48b5                	li	a7,13
 ecall
     bb0:	00000073          	ecall
 ret
     bb4:	8082                	ret

0000000000000bb6 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
     bb6:	48b9                	li	a7,14
 ecall
     bb8:	00000073          	ecall
 ret
     bbc:	8082                	ret

0000000000000bbe <hello>:
.global hello
hello:
 li a7, SYS_hello
     bbe:	48d9                	li	a7,22
 ecall
     bc0:	00000073          	ecall
 ret
     bc4:	8082                	ret

0000000000000bc6 <getpid2>:
.global getpid2
getpid2:
 li a7, SYS_getpid2
     bc6:	48dd                	li	a7,23
 ecall
     bc8:	00000073          	ecall
 ret
     bcc:	8082                	ret

0000000000000bce <getppid>:
.global getppid
getppid:
 li a7, SYS_getppid
     bce:	48e1                	li	a7,24
 ecall
     bd0:	00000073          	ecall
 ret
     bd4:	8082                	ret

0000000000000bd6 <getnumchild>:
.global getnumchild
getnumchild:
 li a7, SYS_getnumchild
     bd6:	48e5                	li	a7,25
 ecall
     bd8:	00000073          	ecall
 ret
     bdc:	8082                	ret

0000000000000bde <getsyscount>:
.global getsyscount
getsyscount:
 li a7, SYS_getsyscount
     bde:	48e9                	li	a7,26
 ecall
     be0:	00000073          	ecall
 ret
     be4:	8082                	ret

0000000000000be6 <getchildsyscount>:
.global getchildsyscount
getchildsyscount:
 li a7, SYS_getchildsyscount
     be6:	48ed                	li	a7,27
 ecall
     be8:	00000073          	ecall
 ret
     bec:	8082                	ret

0000000000000bee <getlevel>:
.global getlevel
getlevel:
 li a7, SYS_getlevel
     bee:	48f1                	li	a7,28
 ecall
     bf0:	00000073          	ecall
 ret
     bf4:	8082                	ret

0000000000000bf6 <getmlfqinfo>:
.global getmlfqinfo
getmlfqinfo:
 li a7, SYS_getmlfqinfo
     bf6:	48f5                	li	a7,29
 ecall
     bf8:	00000073          	ecall
 ret
     bfc:	8082                	ret

0000000000000bfe <getvmstats>:
.global getvmstats
getvmstats:
 li a7, SYS_getvmstats
     bfe:	48f9                	li	a7,30
 ecall
     c00:	00000073          	ecall
 ret
     c04:	8082                	ret

0000000000000c06 <setdisksched>:
.global setdisksched
setdisksched:
 li a7, SYS_setdisksched
     c06:	48fd                	li	a7,31
 ecall
     c08:	00000073          	ecall
 ret
     c0c:	8082                	ret

0000000000000c0e <setfaileddisk>:
.global setfaileddisk
setfaileddisk:
 li a7, SYS_setfaileddisk
     c0e:	02000893          	li	a7,32
 ecall
     c12:	00000073          	ecall
 ret
     c16:	8082                	ret

0000000000000c18 <setraidmode>:
.global setraidmode
setraidmode:
 li a7, SYS_setraidmode
     c18:	02100893          	li	a7,33
 ecall
     c1c:	00000073          	ecall
 ret
     c20:	8082                	ret

0000000000000c22 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
     c22:	1101                	addi	sp,sp,-32
     c24:	ec06                	sd	ra,24(sp)
     c26:	e822                	sd	s0,16(sp)
     c28:	1000                	addi	s0,sp,32
     c2a:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
     c2e:	4605                	li	a2,1
     c30:	fef40593          	addi	a1,s0,-17
     c34:	f0bff0ef          	jal	b3e <write>
}
     c38:	60e2                	ld	ra,24(sp)
     c3a:	6442                	ld	s0,16(sp)
     c3c:	6105                	addi	sp,sp,32
     c3e:	8082                	ret

0000000000000c40 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
     c40:	715d                	addi	sp,sp,-80
     c42:	e486                	sd	ra,72(sp)
     c44:	e0a2                	sd	s0,64(sp)
     c46:	f84a                	sd	s2,48(sp)
     c48:	0880                	addi	s0,sp,80
     c4a:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if(sgn && xx < 0){
     c4c:	c299                	beqz	a3,c52 <printint+0x12>
     c4e:	0805c363          	bltz	a1,cd4 <printint+0x94>
  neg = 0;
     c52:	4881                	li	a7,0
     c54:	fb840693          	addi	a3,s0,-72
    x = -xx;
  } else {
    x = xx;
  }

  i = 0;
     c58:	4781                	li	a5,0
  do{
    buf[i++] = digits[x % base];
     c5a:	00001517          	auipc	a0,0x1
     c5e:	dde50513          	addi	a0,a0,-546 # 1a38 <digits>
     c62:	883e                	mv	a6,a5
     c64:	2785                	addiw	a5,a5,1
     c66:	02c5f733          	remu	a4,a1,a2
     c6a:	972a                	add	a4,a4,a0
     c6c:	00074703          	lbu	a4,0(a4)
     c70:	00e68023          	sb	a4,0(a3)
  }while((x /= base) != 0);
     c74:	872e                	mv	a4,a1
     c76:	02c5d5b3          	divu	a1,a1,a2
     c7a:	0685                	addi	a3,a3,1
     c7c:	fec773e3          	bgeu	a4,a2,c62 <printint+0x22>
  if(neg)
     c80:	00088b63          	beqz	a7,c96 <printint+0x56>
    buf[i++] = '-';
     c84:	fd078793          	addi	a5,a5,-48
     c88:	97a2                	add	a5,a5,s0
     c8a:	02d00713          	li	a4,45
     c8e:	fee78423          	sb	a4,-24(a5)
     c92:	0028079b          	addiw	a5,a6,2

  while(--i >= 0)
     c96:	02f05a63          	blez	a5,cca <printint+0x8a>
     c9a:	fc26                	sd	s1,56(sp)
     c9c:	f44e                	sd	s3,40(sp)
     c9e:	fb840713          	addi	a4,s0,-72
     ca2:	00f704b3          	add	s1,a4,a5
     ca6:	fff70993          	addi	s3,a4,-1
     caa:	99be                	add	s3,s3,a5
     cac:	37fd                	addiw	a5,a5,-1
     cae:	1782                	slli	a5,a5,0x20
     cb0:	9381                	srli	a5,a5,0x20
     cb2:	40f989b3          	sub	s3,s3,a5
    putc(fd, buf[i]);
     cb6:	fff4c583          	lbu	a1,-1(s1)
     cba:	854a                	mv	a0,s2
     cbc:	f67ff0ef          	jal	c22 <putc>
  while(--i >= 0)
     cc0:	14fd                	addi	s1,s1,-1
     cc2:	ff349ae3          	bne	s1,s3,cb6 <printint+0x76>
     cc6:	74e2                	ld	s1,56(sp)
     cc8:	79a2                	ld	s3,40(sp)
}
     cca:	60a6                	ld	ra,72(sp)
     ccc:	6406                	ld	s0,64(sp)
     cce:	7942                	ld	s2,48(sp)
     cd0:	6161                	addi	sp,sp,80
     cd2:	8082                	ret
    x = -xx;
     cd4:	40b005b3          	neg	a1,a1
    neg = 1;
     cd8:	4885                	li	a7,1
    x = -xx;
     cda:	bfad                	j	c54 <printint+0x14>

0000000000000cdc <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
     cdc:	711d                	addi	sp,sp,-96
     cde:	ec86                	sd	ra,88(sp)
     ce0:	e8a2                	sd	s0,80(sp)
     ce2:	e0ca                	sd	s2,64(sp)
     ce4:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
     ce6:	0005c903          	lbu	s2,0(a1)
     cea:	28090663          	beqz	s2,f76 <vprintf+0x29a>
     cee:	e4a6                	sd	s1,72(sp)
     cf0:	fc4e                	sd	s3,56(sp)
     cf2:	f852                	sd	s4,48(sp)
     cf4:	f456                	sd	s5,40(sp)
     cf6:	f05a                	sd	s6,32(sp)
     cf8:	ec5e                	sd	s7,24(sp)
     cfa:	e862                	sd	s8,16(sp)
     cfc:	e466                	sd	s9,8(sp)
     cfe:	8b2a                	mv	s6,a0
     d00:	8a2e                	mv	s4,a1
     d02:	8bb2                	mv	s7,a2
  state = 0;
     d04:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
     d06:	4481                	li	s1,0
     d08:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
     d0a:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
     d0e:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
     d12:	06c00c93          	li	s9,108
     d16:	a005                	j	d36 <vprintf+0x5a>
        putc(fd, c0);
     d18:	85ca                	mv	a1,s2
     d1a:	855a                	mv	a0,s6
     d1c:	f07ff0ef          	jal	c22 <putc>
     d20:	a019                	j	d26 <vprintf+0x4a>
    } else if(state == '%'){
     d22:	03598263          	beq	s3,s5,d46 <vprintf+0x6a>
  for(i = 0; fmt[i]; i++){
     d26:	2485                	addiw	s1,s1,1
     d28:	8726                	mv	a4,s1
     d2a:	009a07b3          	add	a5,s4,s1
     d2e:	0007c903          	lbu	s2,0(a5)
     d32:	22090a63          	beqz	s2,f66 <vprintf+0x28a>
    c0 = fmt[i] & 0xff;
     d36:	0009079b          	sext.w	a5,s2
    if(state == 0){
     d3a:	fe0994e3          	bnez	s3,d22 <vprintf+0x46>
      if(c0 == '%'){
     d3e:	fd579de3          	bne	a5,s5,d18 <vprintf+0x3c>
        state = '%';
     d42:	89be                	mv	s3,a5
     d44:	b7cd                	j	d26 <vprintf+0x4a>
      if(c0) c1 = fmt[i+1] & 0xff;
     d46:	00ea06b3          	add	a3,s4,a4
     d4a:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
     d4e:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
     d50:	c681                	beqz	a3,d58 <vprintf+0x7c>
     d52:	9752                	add	a4,a4,s4
     d54:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
     d58:	05878363          	beq	a5,s8,d9e <vprintf+0xc2>
      } else if(c0 == 'l' && c1 == 'd'){
     d5c:	05978d63          	beq	a5,s9,db6 <vprintf+0xda>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
     d60:	07500713          	li	a4,117
     d64:	0ee78763          	beq	a5,a4,e52 <vprintf+0x176>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
     d68:	07800713          	li	a4,120
     d6c:	12e78963          	beq	a5,a4,e9e <vprintf+0x1c2>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
     d70:	07000713          	li	a4,112
     d74:	14e78e63          	beq	a5,a4,ed0 <vprintf+0x1f4>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 'c'){
     d78:	06300713          	li	a4,99
     d7c:	18e78e63          	beq	a5,a4,f18 <vprintf+0x23c>
        putc(fd, va_arg(ap, uint32));
      } else if(c0 == 's'){
     d80:	07300713          	li	a4,115
     d84:	1ae78463          	beq	a5,a4,f2c <vprintf+0x250>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
     d88:	02500713          	li	a4,37
     d8c:	04e79563          	bne	a5,a4,dd6 <vprintf+0xfa>
        putc(fd, '%');
     d90:	02500593          	li	a1,37
     d94:	855a                	mv	a0,s6
     d96:	e8dff0ef          	jal	c22 <putc>
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
     d9a:	4981                	li	s3,0
     d9c:	b769                	j	d26 <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 10, 1);
     d9e:	008b8913          	addi	s2,s7,8
     da2:	4685                	li	a3,1
     da4:	4629                	li	a2,10
     da6:	000ba583          	lw	a1,0(s7)
     daa:	855a                	mv	a0,s6
     dac:	e95ff0ef          	jal	c40 <printint>
     db0:	8bca                	mv	s7,s2
      state = 0;
     db2:	4981                	li	s3,0
     db4:	bf8d                	j	d26 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'd'){
     db6:	06400793          	li	a5,100
     dba:	02f68963          	beq	a3,a5,dec <vprintf+0x110>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
     dbe:	06c00793          	li	a5,108
     dc2:	04f68263          	beq	a3,a5,e06 <vprintf+0x12a>
      } else if(c0 == 'l' && c1 == 'u'){
     dc6:	07500793          	li	a5,117
     dca:	0af68063          	beq	a3,a5,e6a <vprintf+0x18e>
      } else if(c0 == 'l' && c1 == 'x'){
     dce:	07800793          	li	a5,120
     dd2:	0ef68263          	beq	a3,a5,eb6 <vprintf+0x1da>
        putc(fd, '%');
     dd6:	02500593          	li	a1,37
     dda:	855a                	mv	a0,s6
     ddc:	e47ff0ef          	jal	c22 <putc>
        putc(fd, c0);
     de0:	85ca                	mv	a1,s2
     de2:	855a                	mv	a0,s6
     de4:	e3fff0ef          	jal	c22 <putc>
      state = 0;
     de8:	4981                	li	s3,0
     dea:	bf35                	j	d26 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
     dec:	008b8913          	addi	s2,s7,8
     df0:	4685                	li	a3,1
     df2:	4629                	li	a2,10
     df4:	000bb583          	ld	a1,0(s7)
     df8:	855a                	mv	a0,s6
     dfa:	e47ff0ef          	jal	c40 <printint>
        i += 1;
     dfe:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
     e00:	8bca                	mv	s7,s2
      state = 0;
     e02:	4981                	li	s3,0
        i += 1;
     e04:	b70d                	j	d26 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
     e06:	06400793          	li	a5,100
     e0a:	02f60763          	beq	a2,a5,e38 <vprintf+0x15c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
     e0e:	07500793          	li	a5,117
     e12:	06f60963          	beq	a2,a5,e84 <vprintf+0x1a8>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
     e16:	07800793          	li	a5,120
     e1a:	faf61ee3          	bne	a2,a5,dd6 <vprintf+0xfa>
        printint(fd, va_arg(ap, uint64), 16, 0);
     e1e:	008b8913          	addi	s2,s7,8
     e22:	4681                	li	a3,0
     e24:	4641                	li	a2,16
     e26:	000bb583          	ld	a1,0(s7)
     e2a:	855a                	mv	a0,s6
     e2c:	e15ff0ef          	jal	c40 <printint>
        i += 2;
     e30:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
     e32:	8bca                	mv	s7,s2
      state = 0;
     e34:	4981                	li	s3,0
        i += 2;
     e36:	bdc5                	j	d26 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
     e38:	008b8913          	addi	s2,s7,8
     e3c:	4685                	li	a3,1
     e3e:	4629                	li	a2,10
     e40:	000bb583          	ld	a1,0(s7)
     e44:	855a                	mv	a0,s6
     e46:	dfbff0ef          	jal	c40 <printint>
        i += 2;
     e4a:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
     e4c:	8bca                	mv	s7,s2
      state = 0;
     e4e:	4981                	li	s3,0
        i += 2;
     e50:	bdd9                	j	d26 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 10, 0);
     e52:	008b8913          	addi	s2,s7,8
     e56:	4681                	li	a3,0
     e58:	4629                	li	a2,10
     e5a:	000be583          	lwu	a1,0(s7)
     e5e:	855a                	mv	a0,s6
     e60:	de1ff0ef          	jal	c40 <printint>
     e64:	8bca                	mv	s7,s2
      state = 0;
     e66:	4981                	li	s3,0
     e68:	bd7d                	j	d26 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
     e6a:	008b8913          	addi	s2,s7,8
     e6e:	4681                	li	a3,0
     e70:	4629                	li	a2,10
     e72:	000bb583          	ld	a1,0(s7)
     e76:	855a                	mv	a0,s6
     e78:	dc9ff0ef          	jal	c40 <printint>
        i += 1;
     e7c:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
     e7e:	8bca                	mv	s7,s2
      state = 0;
     e80:	4981                	li	s3,0
        i += 1;
     e82:	b555                	j	d26 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
     e84:	008b8913          	addi	s2,s7,8
     e88:	4681                	li	a3,0
     e8a:	4629                	li	a2,10
     e8c:	000bb583          	ld	a1,0(s7)
     e90:	855a                	mv	a0,s6
     e92:	dafff0ef          	jal	c40 <printint>
        i += 2;
     e96:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
     e98:	8bca                	mv	s7,s2
      state = 0;
     e9a:	4981                	li	s3,0
        i += 2;
     e9c:	b569                	j	d26 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 16, 0);
     e9e:	008b8913          	addi	s2,s7,8
     ea2:	4681                	li	a3,0
     ea4:	4641                	li	a2,16
     ea6:	000be583          	lwu	a1,0(s7)
     eaa:	855a                	mv	a0,s6
     eac:	d95ff0ef          	jal	c40 <printint>
     eb0:	8bca                	mv	s7,s2
      state = 0;
     eb2:	4981                	li	s3,0
     eb4:	bd8d                	j	d26 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 16, 0);
     eb6:	008b8913          	addi	s2,s7,8
     eba:	4681                	li	a3,0
     ebc:	4641                	li	a2,16
     ebe:	000bb583          	ld	a1,0(s7)
     ec2:	855a                	mv	a0,s6
     ec4:	d7dff0ef          	jal	c40 <printint>
        i += 1;
     ec8:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
     eca:	8bca                	mv	s7,s2
      state = 0;
     ecc:	4981                	li	s3,0
        i += 1;
     ece:	bda1                	j	d26 <vprintf+0x4a>
     ed0:	e06a                	sd	s10,0(sp)
        printptr(fd, va_arg(ap, uint64));
     ed2:	008b8d13          	addi	s10,s7,8
     ed6:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
     eda:	03000593          	li	a1,48
     ede:	855a                	mv	a0,s6
     ee0:	d43ff0ef          	jal	c22 <putc>
  putc(fd, 'x');
     ee4:	07800593          	li	a1,120
     ee8:	855a                	mv	a0,s6
     eea:	d39ff0ef          	jal	c22 <putc>
     eee:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
     ef0:	00001b97          	auipc	s7,0x1
     ef4:	b48b8b93          	addi	s7,s7,-1208 # 1a38 <digits>
     ef8:	03c9d793          	srli	a5,s3,0x3c
     efc:	97de                	add	a5,a5,s7
     efe:	0007c583          	lbu	a1,0(a5)
     f02:	855a                	mv	a0,s6
     f04:	d1fff0ef          	jal	c22 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
     f08:	0992                	slli	s3,s3,0x4
     f0a:	397d                	addiw	s2,s2,-1
     f0c:	fe0916e3          	bnez	s2,ef8 <vprintf+0x21c>
        printptr(fd, va_arg(ap, uint64));
     f10:	8bea                	mv	s7,s10
      state = 0;
     f12:	4981                	li	s3,0
     f14:	6d02                	ld	s10,0(sp)
     f16:	bd01                	j	d26 <vprintf+0x4a>
        putc(fd, va_arg(ap, uint32));
     f18:	008b8913          	addi	s2,s7,8
     f1c:	000bc583          	lbu	a1,0(s7)
     f20:	855a                	mv	a0,s6
     f22:	d01ff0ef          	jal	c22 <putc>
     f26:	8bca                	mv	s7,s2
      state = 0;
     f28:	4981                	li	s3,0
     f2a:	bbf5                	j	d26 <vprintf+0x4a>
        if((s = va_arg(ap, char*)) == 0)
     f2c:	008b8993          	addi	s3,s7,8
     f30:	000bb903          	ld	s2,0(s7)
     f34:	00090f63          	beqz	s2,f52 <vprintf+0x276>
        for(; *s; s++)
     f38:	00094583          	lbu	a1,0(s2)
     f3c:	c195                	beqz	a1,f60 <vprintf+0x284>
          putc(fd, *s);
     f3e:	855a                	mv	a0,s6
     f40:	ce3ff0ef          	jal	c22 <putc>
        for(; *s; s++)
     f44:	0905                	addi	s2,s2,1
     f46:	00094583          	lbu	a1,0(s2)
     f4a:	f9f5                	bnez	a1,f3e <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
     f4c:	8bce                	mv	s7,s3
      state = 0;
     f4e:	4981                	li	s3,0
     f50:	bbd9                	j	d26 <vprintf+0x4a>
          s = "(null)";
     f52:	00001917          	auipc	s2,0x1
     f56:	ade90913          	addi	s2,s2,-1314 # 1a30 <malloc+0x9d2>
        for(; *s; s++)
     f5a:	02800593          	li	a1,40
     f5e:	b7c5                	j	f3e <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
     f60:	8bce                	mv	s7,s3
      state = 0;
     f62:	4981                	li	s3,0
     f64:	b3c9                	j	d26 <vprintf+0x4a>
     f66:	64a6                	ld	s1,72(sp)
     f68:	79e2                	ld	s3,56(sp)
     f6a:	7a42                	ld	s4,48(sp)
     f6c:	7aa2                	ld	s5,40(sp)
     f6e:	7b02                	ld	s6,32(sp)
     f70:	6be2                	ld	s7,24(sp)
     f72:	6c42                	ld	s8,16(sp)
     f74:	6ca2                	ld	s9,8(sp)
    }
  }
}
     f76:	60e6                	ld	ra,88(sp)
     f78:	6446                	ld	s0,80(sp)
     f7a:	6906                	ld	s2,64(sp)
     f7c:	6125                	addi	sp,sp,96
     f7e:	8082                	ret

0000000000000f80 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
     f80:	715d                	addi	sp,sp,-80
     f82:	ec06                	sd	ra,24(sp)
     f84:	e822                	sd	s0,16(sp)
     f86:	1000                	addi	s0,sp,32
     f88:	e010                	sd	a2,0(s0)
     f8a:	e414                	sd	a3,8(s0)
     f8c:	e818                	sd	a4,16(s0)
     f8e:	ec1c                	sd	a5,24(s0)
     f90:	03043023          	sd	a6,32(s0)
     f94:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
     f98:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
     f9c:	8622                	mv	a2,s0
     f9e:	d3fff0ef          	jal	cdc <vprintf>
}
     fa2:	60e2                	ld	ra,24(sp)
     fa4:	6442                	ld	s0,16(sp)
     fa6:	6161                	addi	sp,sp,80
     fa8:	8082                	ret

0000000000000faa <printf>:

void
printf(const char *fmt, ...)
{
     faa:	711d                	addi	sp,sp,-96
     fac:	ec06                	sd	ra,24(sp)
     fae:	e822                	sd	s0,16(sp)
     fb0:	1000                	addi	s0,sp,32
     fb2:	e40c                	sd	a1,8(s0)
     fb4:	e810                	sd	a2,16(s0)
     fb6:	ec14                	sd	a3,24(s0)
     fb8:	f018                	sd	a4,32(s0)
     fba:	f41c                	sd	a5,40(s0)
     fbc:	03043823          	sd	a6,48(s0)
     fc0:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
     fc4:	00840613          	addi	a2,s0,8
     fc8:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
     fcc:	85aa                	mv	a1,a0
     fce:	4505                	li	a0,1
     fd0:	d0dff0ef          	jal	cdc <vprintf>
}
     fd4:	60e2                	ld	ra,24(sp)
     fd6:	6442                	ld	s0,16(sp)
     fd8:	6125                	addi	sp,sp,96
     fda:	8082                	ret

0000000000000fdc <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
     fdc:	1141                	addi	sp,sp,-16
     fde:	e422                	sd	s0,8(sp)
     fe0:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
     fe2:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
     fe6:	00001797          	auipc	a5,0x1
     fea:	01a7b783          	ld	a5,26(a5) # 2000 <freep>
     fee:	a02d                	j	1018 <free+0x3c>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
     ff0:	4618                	lw	a4,8(a2)
     ff2:	9f2d                	addw	a4,a4,a1
     ff4:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
     ff8:	6398                	ld	a4,0(a5)
     ffa:	6310                	ld	a2,0(a4)
     ffc:	a83d                	j	103a <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
     ffe:	ff852703          	lw	a4,-8(a0)
    1002:	9f31                	addw	a4,a4,a2
    1004:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    1006:	ff053683          	ld	a3,-16(a0)
    100a:	a091                	j	104e <free+0x72>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    100c:	6398                	ld	a4,0(a5)
    100e:	00e7e463          	bltu	a5,a4,1016 <free+0x3a>
    1012:	00e6ea63          	bltu	a3,a4,1026 <free+0x4a>
{
    1016:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    1018:	fed7fae3          	bgeu	a5,a3,100c <free+0x30>
    101c:	6398                	ld	a4,0(a5)
    101e:	00e6e463          	bltu	a3,a4,1026 <free+0x4a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    1022:	fee7eae3          	bltu	a5,a4,1016 <free+0x3a>
  if(bp + bp->s.size == p->s.ptr){
    1026:	ff852583          	lw	a1,-8(a0)
    102a:	6390                	ld	a2,0(a5)
    102c:	02059813          	slli	a6,a1,0x20
    1030:	01c85713          	srli	a4,a6,0x1c
    1034:	9736                	add	a4,a4,a3
    1036:	fae60de3          	beq	a2,a4,ff0 <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
    103a:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
    103e:	4790                	lw	a2,8(a5)
    1040:	02061593          	slli	a1,a2,0x20
    1044:	01c5d713          	srli	a4,a1,0x1c
    1048:	973e                	add	a4,a4,a5
    104a:	fae68ae3          	beq	a3,a4,ffe <free+0x22>
    p->s.ptr = bp->s.ptr;
    104e:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    1050:	00001717          	auipc	a4,0x1
    1054:	faf73823          	sd	a5,-80(a4) # 2000 <freep>
}
    1058:	6422                	ld	s0,8(sp)
    105a:	0141                	addi	sp,sp,16
    105c:	8082                	ret

000000000000105e <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
    105e:	7139                	addi	sp,sp,-64
    1060:	fc06                	sd	ra,56(sp)
    1062:	f822                	sd	s0,48(sp)
    1064:	f426                	sd	s1,40(sp)
    1066:	ec4e                	sd	s3,24(sp)
    1068:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
    106a:	02051493          	slli	s1,a0,0x20
    106e:	9081                	srli	s1,s1,0x20
    1070:	04bd                	addi	s1,s1,15
    1072:	8091                	srli	s1,s1,0x4
    1074:	0014899b          	addiw	s3,s1,1
    1078:	0485                	addi	s1,s1,1
  if((prevp = freep) == 0){
    107a:	00001517          	auipc	a0,0x1
    107e:	f8653503          	ld	a0,-122(a0) # 2000 <freep>
    1082:	c915                	beqz	a0,10b6 <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
    1084:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
    1086:	4798                	lw	a4,8(a5)
    1088:	08977a63          	bgeu	a4,s1,111c <malloc+0xbe>
    108c:	f04a                	sd	s2,32(sp)
    108e:	e852                	sd	s4,16(sp)
    1090:	e456                	sd	s5,8(sp)
    1092:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
    1094:	8a4e                	mv	s4,s3
    1096:	0009871b          	sext.w	a4,s3
    109a:	6685                	lui	a3,0x1
    109c:	00d77363          	bgeu	a4,a3,10a2 <malloc+0x44>
    10a0:	6a05                	lui	s4,0x1
    10a2:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    10a6:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
    10aa:	00001917          	auipc	s2,0x1
    10ae:	f5690913          	addi	s2,s2,-170 # 2000 <freep>
  if(p == SBRK_ERROR)
    10b2:	5afd                	li	s5,-1
    10b4:	a081                	j	10f4 <malloc+0x96>
    10b6:	f04a                	sd	s2,32(sp)
    10b8:	e852                	sd	s4,16(sp)
    10ba:	e456                	sd	s5,8(sp)
    10bc:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    10be:	00001797          	auipc	a5,0x1
    10c2:	f5278793          	addi	a5,a5,-174 # 2010 <base>
    10c6:	00001717          	auipc	a4,0x1
    10ca:	f2f73d23          	sd	a5,-198(a4) # 2000 <freep>
    10ce:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    10d0:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
    10d4:	b7c1                	j	1094 <malloc+0x36>
        prevp->s.ptr = p->s.ptr;
    10d6:	6398                	ld	a4,0(a5)
    10d8:	e118                	sd	a4,0(a0)
    10da:	a8a9                	j	1134 <malloc+0xd6>
  hp->s.size = nu;
    10dc:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
    10e0:	0541                	addi	a0,a0,16
    10e2:	efbff0ef          	jal	fdc <free>
  return freep;
    10e6:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
    10ea:	c12d                	beqz	a0,114c <malloc+0xee>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
    10ec:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
    10ee:	4798                	lw	a4,8(a5)
    10f0:	02977263          	bgeu	a4,s1,1114 <malloc+0xb6>
    if(p == freep)
    10f4:	00093703          	ld	a4,0(s2)
    10f8:	853e                	mv	a0,a5
    10fa:	fef719e3          	bne	a4,a5,10ec <malloc+0x8e>
  p = sbrk(nu * sizeof(Header));
    10fe:	8552                	mv	a0,s4
    1100:	9ebff0ef          	jal	aea <sbrk>
  if(p == SBRK_ERROR)
    1104:	fd551ce3          	bne	a0,s5,10dc <malloc+0x7e>
        return 0;
    1108:	4501                	li	a0,0
    110a:	7902                	ld	s2,32(sp)
    110c:	6a42                	ld	s4,16(sp)
    110e:	6aa2                	ld	s5,8(sp)
    1110:	6b02                	ld	s6,0(sp)
    1112:	a03d                	j	1140 <malloc+0xe2>
    1114:	7902                	ld	s2,32(sp)
    1116:	6a42                	ld	s4,16(sp)
    1118:	6aa2                	ld	s5,8(sp)
    111a:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
    111c:	fae48de3          	beq	s1,a4,10d6 <malloc+0x78>
        p->s.size -= nunits;
    1120:	4137073b          	subw	a4,a4,s3
    1124:	c798                	sw	a4,8(a5)
        p += p->s.size;
    1126:	02071693          	slli	a3,a4,0x20
    112a:	01c6d713          	srli	a4,a3,0x1c
    112e:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    1130:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    1134:	00001717          	auipc	a4,0x1
    1138:	eca73623          	sd	a0,-308(a4) # 2000 <freep>
      return (void*)(p + 1);
    113c:	01078513          	addi	a0,a5,16
  }
}
    1140:	70e2                	ld	ra,56(sp)
    1142:	7442                	ld	s0,48(sp)
    1144:	74a2                	ld	s1,40(sp)
    1146:	69e2                	ld	s3,24(sp)
    1148:	6121                	addi	sp,sp,64
    114a:	8082                	ret
    114c:	7902                	ld	s2,32(sp)
    114e:	6a42                	ld	s4,16(sp)
    1150:	6aa2                	ld	s5,8(sp)
    1152:	6b02                	ld	s6,0(sp)
    1154:	b7f5                	j	1140 <malloc+0xe2>
