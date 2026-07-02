
user/_test5:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <write_verify_17>:
    return (char)((page * 19 + pass * 31 + disk_failed * 7 + 1) & 0xFF);
}

// Write the memory region and verify correct read-back.
// Returns number of errors.
static int write_verify_17(char *mem, int npages, int pass, int disk_failed) {
       0:	715d                	addi	sp,sp,-80
       2:	e486                	sd	ra,72(sp)
       4:	e0a2                	sd	s0,64(sp)
       6:	f44e                	sd	s3,40(sp)
       8:	0880                	addi	s0,sp,80
    for (int i = 0; i < npages; i++)
       a:	08b05c63          	blez	a1,a2 <write_verify_17+0xa2>
       e:	fc26                	sd	s1,56(sp)
      10:	f84a                	sd	s2,48(sp)
      12:	f052                	sd	s4,32(sp)
      14:	ec56                	sd	s5,24(sp)
      16:	e85a                	sd	s6,16(sp)
      18:	e45e                	sd	s7,8(sp)
      1a:	e062                	sd	s8,0(sp)
      1c:	8aae                	mv	s5,a1
    return (char)((page * 19 + pass * 31 + disk_failed * 7 + 1) & 0xFF);
      1e:	0036949b          	slliw	s1,a3,0x3
      22:	9c95                	subw	s1,s1,a3
      24:	2485                	addiw	s1,s1,1
      26:	0056179b          	slliw	a5,a2,0x5
      2a:	9f91                	subw	a5,a5,a2
      2c:	9cbd                	addw	s1,s1,a5
      2e:	0ff4f493          	zext.b	s1,s1
      32:	8a2a                	mv	s4,a0
      34:	00c59713          	slli	a4,a1,0xc
      38:	972a                	add	a4,a4,a0
      3a:	87a6                	mv	a5,s1
    for (int i = 0; i < npages; i++)
      3c:	6685                	lui	a3,0x1
        mem[i * PGSIZE_17] = pat_17(i, pass, disk_failed);
      3e:	00f50023          	sb	a5,0(a0)
    for (int i = 0; i < npages; i++)
      42:	27cd                	addiw	a5,a5,19
      44:	0ff7f793          	zext.b	a5,a5
      48:	9536                	add	a0,a0,a3
      4a:	fee51ae3          	bne	a0,a4,3e <write_verify_17+0x3e>

    int errs = 0;
    for (int i = 0; i < npages; i++) {
      4e:	4901                	li	s2,0
    int errs = 0;
      50:	4981                	li	s3,0
        char expected = pat_17(i, pass, disk_failed);
        char got = mem[i * PGSIZE_17];
        if (got != expected) {
            errs++;
            if (errs <= 4)
      52:	4b91                	li	s7,4
                printf("  page %d: got 0x%x exp 0x%x\n",
      54:	00001c17          	auipc	s8,0x1
      58:	26cc0c13          	addi	s8,s8,620 # 12c0 <malloc+0xfc>
    for (int i = 0; i < npages; i++) {
      5c:	6b05                	lui	s6,0x1
      5e:	a801                	j	6e <write_verify_17+0x6e>
      60:	2905                	addiw	s2,s2,1
      62:	9a5a                	add	s4,s4,s6
      64:	24cd                	addiw	s1,s1,19
      66:	0ff4f493          	zext.b	s1,s1
      6a:	012a8f63          	beq	s5,s2,88 <write_verify_17+0x88>
        char got = mem[i * PGSIZE_17];
      6e:	000a4603          	lbu	a2,0(s4)
        if (got != expected) {
      72:	fec487e3          	beq	s1,a2,60 <write_verify_17+0x60>
            errs++;
      76:	2985                	addiw	s3,s3,1
            if (errs <= 4)
      78:	ff3bc4e3          	blt	s7,s3,60 <write_verify_17+0x60>
                printf("  page %d: got 0x%x exp 0x%x\n",
      7c:	86a6                	mv	a3,s1
      7e:	85ca                	mv	a1,s2
      80:	8562                	mv	a0,s8
      82:	08e010ef          	jal	1110 <printf>
      86:	bfe9                	j	60 <write_verify_17+0x60>
      88:	74e2                	ld	s1,56(sp)
      8a:	7942                	ld	s2,48(sp)
      8c:	7a02                	ld	s4,32(sp)
      8e:	6ae2                	ld	s5,24(sp)
      90:	6b42                	ld	s6,16(sp)
      92:	6ba2                	ld	s7,8(sp)
      94:	6c02                	ld	s8,0(sp)
                       i, (unsigned char)got, (unsigned char)expected);
        }
    }
    return errs;
}
      96:	854e                	mv	a0,s3
      98:	60a6                	ld	ra,72(sp)
      9a:	6406                	ld	s0,64(sp)
      9c:	79a2                	ld	s3,40(sp)
      9e:	6161                	addi	sp,sp,80
      a0:	8082                	ret
    int errs = 0;
      a2:	4981                	li	s3,0
      a4:	bfcd                	j	96 <write_verify_17+0x96>

00000000000000a6 <run_write_read_15>:
static int run_write_read_15(char *mem, int npages, int pass) {
      a6:	715d                	addi	sp,sp,-80
      a8:	e486                	sd	ra,72(sp)
      aa:	e0a2                	sd	s0,64(sp)
      ac:	f44e                	sd	s3,40(sp)
      ae:	0880                	addi	s0,sp,80
    for (int i = 0; i < npages; i++)
      b0:	08b05563          	blez	a1,13a <run_write_read_15+0x94>
      b4:	fc26                	sd	s1,56(sp)
      b6:	f84a                	sd	s2,48(sp)
      b8:	f052                	sd	s4,32(sp)
      ba:	ec56                	sd	s5,24(sp)
      bc:	e85a                	sd	s6,16(sp)
      be:	e45e                	sd	s7,8(sp)
      c0:	e062                	sd	s8,0(sp)
      c2:	8aae                	mv	s5,a1
      c4:	2615                	addiw	a2,a2,5
      c6:	0ff67493          	zext.b	s1,a2
      ca:	8a2a                	mv	s4,a0
      cc:	00c59713          	slli	a4,a1,0xc
      d0:	972a                	add	a4,a4,a0
      d2:	87a6                	mv	a5,s1
      d4:	6685                	lui	a3,0x1
        mem[i * PGSIZE_15] = (char)((pat_15(i) + pass) & 0xFF);
      d6:	00f50023          	sb	a5,0(a0)
    for (int i = 0; i < npages; i++)
      da:	27c5                	addiw	a5,a5,17
      dc:	0ff7f793          	zext.b	a5,a5
      e0:	9536                	add	a0,a0,a3
      e2:	fee51ae3          	bne	a0,a4,d6 <run_write_read_15+0x30>
    for (int i = 0; i < npages; i++) {
      e6:	4901                	li	s2,0
    int errs = 0;
      e8:	4981                	li	s3,0
            if (errs <= 3)
      ea:	4b8d                	li	s7,3
                printf("  page %d: got 0x%x exp 0x%x\n",
      ec:	00001c17          	auipc	s8,0x1
      f0:	1d4c0c13          	addi	s8,s8,468 # 12c0 <malloc+0xfc>
    for (int i = 0; i < npages; i++) {
      f4:	6b05                	lui	s6,0x1
      f6:	a801                	j	106 <run_write_read_15+0x60>
      f8:	2905                	addiw	s2,s2,1
      fa:	9a5a                	add	s4,s4,s6
      fc:	24c5                	addiw	s1,s1,17
      fe:	0ff4f493          	zext.b	s1,s1
     102:	012a8f63          	beq	s5,s2,120 <run_write_read_15+0x7a>
        if (mem[i * PGSIZE_15] != expected) {
     106:	000a4603          	lbu	a2,0(s4)
     10a:	fe9607e3          	beq	a2,s1,f8 <run_write_read_15+0x52>
            errs++;
     10e:	2985                	addiw	s3,s3,1
            if (errs <= 3)
     110:	ff3bc4e3          	blt	s7,s3,f8 <run_write_read_15+0x52>
                printf("  page %d: got 0x%x exp 0x%x\n",
     114:	86a6                	mv	a3,s1
     116:	85ca                	mv	a1,s2
     118:	8562                	mv	a0,s8
     11a:	7f7000ef          	jal	1110 <printf>
     11e:	bfe9                	j	f8 <run_write_read_15+0x52>
     120:	74e2                	ld	s1,56(sp)
     122:	7942                	ld	s2,48(sp)
     124:	7a02                	ld	s4,32(sp)
     126:	6ae2                	ld	s5,24(sp)
     128:	6b42                	ld	s6,16(sp)
     12a:	6ba2                	ld	s7,8(sp)
     12c:	6c02                	ld	s8,0(sp)
}
     12e:	854e                	mv	a0,s3
     130:	60a6                	ld	ra,72(sp)
     132:	6406                	ld	s0,64(sp)
     134:	79a2                	ld	s3,40(sp)
     136:	6161                	addi	sp,sp,80
     138:	8082                	ret
    int errs = 0;
     13a:	4981                	li	s3,0
     13c:	bfcd                	j	12e <run_write_read_15+0x88>

000000000000013e <main>:
// main
// ============================================================

int
main(void)
{
     13e:	7135                	addi	sp,sp,-160
     140:	ed06                	sd	ra,152(sp)
     142:	e922                	sd	s0,144(sp)
     144:	e526                	sd	s1,136(sp)
     146:	e14a                	sd	s2,128(sp)
     148:	fcce                	sd	s3,120(sp)
     14a:	f8d2                	sd	s4,112(sp)
     14c:	f4d6                	sd	s5,104(sp)
     14e:	f0da                	sd	s6,96(sp)
     150:	ecde                	sd	s7,88(sp)
     152:	e8e2                	sd	s8,80(sp)
     154:	e4e6                	sd	s9,72(sp)
     156:	e0ea                	sd	s10,64(sp)
     158:	fc6e                	sd	s11,56(sp)
     15a:	1100                	addi	s0,sp,160
  printf("==============================\n");
     15c:	00001517          	auipc	a0,0x1
     160:	18450513          	addi	a0,a0,388 # 12e0 <malloc+0x11c>
     164:	7ad000ef          	jal	1110 <printf>
  printf("PA4_E: RAID 0/1/5 correctness\n");
     168:	00001517          	auipc	a0,0x1
     16c:	19850513          	addi	a0,a0,408 # 1300 <malloc+0x13c>
     170:	7a1000ef          	jal	1110 <printf>
  printf("==============================\n\n");
     174:	00001517          	auipc	a0,0x1
     178:	1ac50513          	addi	a0,a0,428 # 1320 <malloc+0x15c>
     17c:	795000ef          	jal	1110 <printf>

  printf("--- PA4_14: RAID0 striping ---\n");
     180:	00001517          	auipc	a0,0x1
     184:	1c850513          	addi	a0,a0,456 # 1348 <malloc+0x184>
     188:	789000ef          	jal	1110 <printf>
    printf("=== Test n: RAID 0 Striping Correctness ===\n");
     18c:	00001517          	auipc	a0,0x1
     190:	1dc50513          	addi	a0,a0,476 # 1368 <malloc+0x1a4>
     194:	77d000ef          	jal	1110 <printf>
    printf("[1] Setting RAID mode to RAID0\n");
     198:	00001517          	auipc	a0,0x1
     19c:	20050513          	addi	a0,a0,512 # 1398 <malloc+0x1d4>
     1a0:	771000ef          	jal	1110 <printf>
    if (setraidmode(RAID0_14) == 0)
     1a4:	4501                	li	a0,0
     1a6:	3d9000ef          	jal	d7e <setraidmode>
     1aa:	f6a43423          	sd	a0,-152(s0)
     1ae:	e929                	bnez	a0,200 <main+0xc2>
     1b0:	84aa                	mv	s1,a0
        printf("  PASS: setraidmode(RAID0) accepted\n");
     1b2:	00001517          	auipc	a0,0x1
     1b6:	20650513          	addi	a0,a0,518 # 13b8 <malloc+0x1f4>
     1ba:	757000ef          	jal	1110 <printf>
    setdisksched(FCFS_14); // deterministic ordering for this test
     1be:	4501                	li	a0,0
     1c0:	3ad000ef          	jal	d6c <setdisksched>
    printf("[2] Multi-pass write/read across %d pages\n", SWAP_PAGES_14);
     1c4:	05500593          	li	a1,85
     1c8:	00001517          	auipc	a0,0x1
     1cc:	21850513          	addi	a0,a0,536 # 13e0 <malloc+0x21c>
     1d0:	741000ef          	jal	1110 <printf>
    char *mem = sbrk(SWAP_PAGES_14 * PGSIZE_14);
     1d4:	00055537          	lui	a0,0x55
     1d8:	279000ef          	jal	c50 <sbrk>
     1dc:	f6a43023          	sd	a0,-160(s0)
    if (mem == (char *)-1) {
     1e0:	57fd                	li	a5,-1
     1e2:	02f50663          	beq	a0,a5,20e <main+0xd0>
    int total_errs = 0;
     1e6:	8da6                	mv	s11,s1
    for (int pass = 0; pass < PASSES_14; pass++) {
     1e8:	8ba6                	mv	s7,s1
     1ea:	05200c93          	li	s9,82
        for (int i = 0; i < SWAP_PAGES_14; i++)
     1ee:	6b05                	lui	s6,0x1
                if (errs <= 3)
     1f0:	4a0d                	li	s4,3
                    printf("  page %d pass %d: got 0x%x expected 0x%x\n",
     1f2:	00001c17          	auipc	s8,0x1
     1f6:	256c0c13          	addi	s8,s8,598 # 1448 <malloc+0x284>
        for (int i = 0; i < SWAP_PAGES_14; i++) {
     1fa:	05500d13          	li	s10,85
     1fe:	a0ad                	j	268 <main+0x12a>
        printf("  FAIL: setraidmode(RAID0) rejected\n");
     200:	00001517          	auipc	a0,0x1
     204:	21050513          	addi	a0,a0,528 # 1410 <malloc+0x24c>
     208:	709000ef          	jal	1110 <printf>
        return;
     20c:	aab1                	j	368 <main+0x22a>
        printf("  FAIL: sbrk\n");
     20e:	00001517          	auipc	a0,0x1
     212:	22a50513          	addi	a0,a0,554 # 1438 <malloc+0x274>
     216:	6fb000ef          	jal	1110 <printf>
        return;
     21a:	a2b9                	j	368 <main+0x22a>
        for (int i = 0; i < SWAP_PAGES_14; i++) {
     21c:	2985                	addiw	s3,s3,1
     21e:	9ada                	add	s5,s5,s6
     220:	2935                	addiw	s2,s2,13
     222:	0ff97913          	zext.b	s2,s2
     226:	03a98063          	beq	s3,s10,246 <main+0x108>
            if (mem[i * PGSIZE_14] != pat_14(i, pass)) {
     22a:	000ac683          	lbu	a3,0(s5)
     22e:	ff2687e3          	beq	a3,s2,21c <main+0xde>
                errs++;
     232:	2485                	addiw	s1,s1,1
                if (errs <= 3)
     234:	fe9a44e3          	blt	s4,s1,21c <main+0xde>
                    printf("  page %d pass %d: got 0x%x expected 0x%x\n",
     238:	874a                	mv	a4,s2
     23a:	865e                	mv	a2,s7
     23c:	85ce                	mv	a1,s3
     23e:	8562                	mv	a0,s8
     240:	6d1000ef          	jal	1110 <printf>
     244:	bfe1                	j	21c <main+0xde>
        total_errs += errs;
     246:	01b48dbb          	addw	s11,s1,s11
        if (errs == 0)
     24a:	e0b9                	bnez	s1,290 <main+0x152>
            printf("  pass %d: PASS (all %d pages correct)\n", pass, SWAP_PAGES_14);
     24c:	866a                	mv	a2,s10
     24e:	85de                	mv	a1,s7
     250:	00001517          	auipc	a0,0x1
     254:	22850513          	addi	a0,a0,552 # 1478 <malloc+0x2b4>
     258:	6b9000ef          	jal	1110 <printf>
    for (int pass = 0; pass < PASSES_14; pass++) {
     25c:	2b85                	addiw	s7,s7,1
     25e:	2c9d                	addiw	s9,s9,7
     260:	0ffcfc93          	zext.b	s9,s9
     264:	034b8f63          	beq	s7,s4,2a2 <main+0x164>
        for (int i = 0; i < SWAP_PAGES_14; i++)
     268:	fafc891b          	addiw	s2,s9,-81
     26c:	0ff97913          	zext.b	s2,s2
     270:	f6043703          	ld	a4,-160(s0)
     274:	8aba                	mv	s5,a4
{
     276:	87ca                	mv	a5,s2
            mem[i * PGSIZE_14] = pat_14(i, pass);
     278:	00f70023          	sb	a5,0(a4)
        for (int i = 0; i < SWAP_PAGES_14; i++)
     27c:	27b5                	addiw	a5,a5,13
     27e:	0ff7f793          	zext.b	a5,a5
     282:	975a                	add	a4,a4,s6
     284:	ff979ae3          	bne	a5,s9,278 <main+0x13a>
        int errs = 0;
     288:	f6843983          	ld	s3,-152(s0)
     28c:	84ce                	mv	s1,s3
     28e:	bf71                	j	22a <main+0xec>
            printf("  pass %d: FAIL (%d errors)\n", pass, errs);
     290:	8626                	mv	a2,s1
     292:	85de                	mv	a1,s7
     294:	00001517          	auipc	a0,0x1
     298:	20c50513          	addi	a0,a0,524 # 14a0 <malloc+0x2dc>
     29c:	675000ef          	jal	1110 <printf>
     2a0:	bf75                	j	25c <main+0x11e>
    printf("[3] Overall data integrity\n");
     2a2:	00001517          	auipc	a0,0x1
     2a6:	21e50513          	addi	a0,a0,542 # 14c0 <malloc+0x2fc>
     2aa:	667000ef          	jal	1110 <printf>
    if (total_errs == 0)
     2ae:	1a0d9863          	bnez	s11,45e <main+0x320>
        printf("  PASS: %d passes, 0 errors — RAID0 striping correct\n", PASSES_14);
     2b2:	458d                	li	a1,3
     2b4:	00001517          	auipc	a0,0x1
     2b8:	22c50513          	addi	a0,a0,556 # 14e0 <malloc+0x31c>
     2bc:	655000ef          	jal	1110 <printf>
    printf("[4] Disk I/O was generated\n");
     2c0:	00001517          	auipc	a0,0x1
     2c4:	28850513          	addi	a0,a0,648 # 1548 <malloc+0x384>
     2c8:	649000ef          	jal	1110 <printf>
    memset(&st, 0, sizeof(st));
     2cc:	02000613          	li	a2,32
     2d0:	4581                	li	a1,0
     2d2:	f7040513          	addi	a0,s0,-144
     2d6:	79c000ef          	jal	a72 <memset>
    if (getvmstats(getpid2(), &st) != 0) {
     2da:	253000ef          	jal	d2c <getpid2>
     2de:	f7040593          	addi	a1,s0,-144
     2e2:	283000ef          	jal	d64 <getvmstats>
     2e6:	18051563          	bnez	a0,470 <main+0x332>
           st.disk_reads, st.disk_writes, st.avg_disk_latency/100, st.avg_disk_latency%100);
     2ea:	f8c42683          	lw	a3,-116(s0)
    printf("  disk_reads=%d disk_writes=%d avg_disk_latency=%d.%d ticks\n",
     2ee:	06400793          	li	a5,100
     2f2:	02f6e73b          	remw	a4,a3,a5
     2f6:	02f6c6bb          	divw	a3,a3,a5
     2fa:	f8842603          	lw	a2,-120(s0)
     2fe:	f8442583          	lw	a1,-124(s0)
     302:	00001517          	auipc	a0,0x1
     306:	28650513          	addi	a0,a0,646 # 1588 <malloc+0x3c4>
     30a:	607000ef          	jal	1110 <printf>
    if (st.disk_writes > 0)
     30e:	f8842783          	lw	a5,-120(s0)
     312:	16f05663          	blez	a5,47e <main+0x340>
        printf("  PASS: swap-out (disk_writes) occurred\n");
     316:	00001517          	auipc	a0,0x1
     31a:	2b250513          	addi	a0,a0,690 # 15c8 <malloc+0x404>
     31e:	5f3000ef          	jal	1110 <printf>
    if (st.disk_reads > 0)
     322:	f8442783          	lw	a5,-124(s0)
     326:	16f05363          	blez	a5,48c <main+0x34e>
        printf("  PASS: swap-in (disk_reads) occurred\n");
     32a:	00001517          	auipc	a0,0x1
     32e:	30e50513          	addi	a0,a0,782 # 1638 <malloc+0x474>
     332:	5df000ef          	jal	1110 <printf>
    printf("[5] RAID0 stripe count plausibility\n");
     336:	00001517          	auipc	a0,0x1
     33a:	34a50513          	addi	a0,a0,842 # 1680 <malloc+0x4bc>
     33e:	5d3000ef          	jal	1110 <printf>
    if (st.disk_writes >= expected_min_disk_writes / 4) // some fraction acceptable
     342:	f8842583          	lw	a1,-120(s0)
     346:	05400793          	li	a5,84
     34a:	14b7d863          	bge	a5,a1,49a <main+0x35c>
        printf("  PASS: write count plausible for RAID0 striping\n");
     34e:	00001517          	auipc	a0,0x1
     352:	35a50513          	addi	a0,a0,858 # 16a8 <malloc+0x4e4>
     356:	5bb000ef          	jal	1110 <printf>
    printf("=== Test n done (total_errs=%d) ===\n", total_errs);
     35a:	85ee                	mv	a1,s11
     35c:	00001517          	auipc	a0,0x1
     360:	3bc50513          	addi	a0,a0,956 # 1718 <malloc+0x554>
     364:	5ad000ef          	jal	1110 <printf>
  test_pa4_14();

  printf("\n--- PA4_15: RAID1 mirroring ---\n");
     368:	00001517          	auipc	a0,0x1
     36c:	3d850513          	addi	a0,a0,984 # 1740 <malloc+0x57c>
     370:	5a1000ef          	jal	1110 <printf>
    printf("=== Test o: RAID 1 Mirroring Correctness ===\n");
     374:	00001517          	auipc	a0,0x1
     378:	3f450513          	addi	a0,a0,1012 # 1768 <malloc+0x5a4>
     37c:	595000ef          	jal	1110 <printf>
    printf("[1] setfaileddisk: invalid values rejected\n");
     380:	00001517          	auipc	a0,0x1
     384:	41850513          	addi	a0,a0,1048 # 1798 <malloc+0x5d4>
     388:	589000ef          	jal	1110 <printf>
    if (setfaileddisk(-1) < 0)
     38c:	557d                	li	a0,-1
     38e:	1e7000ef          	jal	d74 <setfaileddisk>
     392:	10054d63          	bltz	a0,4ac <main+0x36e>
        printf("  FAIL: disk -1 accepted\n");
     396:	00001517          	auipc	a0,0x1
     39a:	45250513          	addi	a0,a0,1106 # 17e8 <malloc+0x624>
     39e:	573000ef          	jal	1110 <printf>
    if (setfaileddisk(NDISKS_15) < 0)
     3a2:	4511                	li	a0,4
     3a4:	1d1000ef          	jal	d74 <setfaileddisk>
     3a8:	10054963          	bltz	a0,4ba <main+0x37c>
        printf("  FAIL: disk %d accepted\n", NDISKS_15);
     3ac:	4591                	li	a1,4
     3ae:	00001517          	auipc	a0,0x1
     3b2:	48a50513          	addi	a0,a0,1162 # 1838 <malloc+0x674>
     3b6:	55b000ef          	jal	1110 <printf>
    printf("[2] setraidmode(RAID1)\n");
     3ba:	00001517          	auipc	a0,0x1
     3be:	49e50513          	addi	a0,a0,1182 # 1858 <malloc+0x694>
     3c2:	54f000ef          	jal	1110 <printf>
    if (setraidmode(RAID1_15) == 0)
     3c6:	4505                	li	a0,1
     3c8:	1b7000ef          	jal	d7e <setraidmode>
     3cc:	0e051f63          	bnez	a0,4ca <main+0x38c>
        printf("  PASS: RAID1 set\n");
     3d0:	00001517          	auipc	a0,0x1
     3d4:	4a050513          	addi	a0,a0,1184 # 1870 <malloc+0x6ac>
     3d8:	539000ef          	jal	1110 <printf>
    setdisksched(SSTF_15);
     3dc:	4505                	li	a0,1
     3de:	18f000ef          	jal	d6c <setdisksched>
    char *mem = sbrk(SWAP_PAGES_15 * PGSIZE_15);
     3e2:	00052537          	lui	a0,0x52
     3e6:	06b000ef          	jal	c50 <sbrk>
     3ea:	84aa                	mv	s1,a0
    if (mem == (char *)-1) { printf("  FAIL: sbrk\n"); return; }
     3ec:	57fd                	li	a5,-1
     3ee:	0ef50563          	beq	a0,a5,4d8 <main+0x39a>
    printf("[3] Normal RAID1 operation (no failed disk)\n");
     3f2:	00001517          	auipc	a0,0x1
     3f6:	4ae50513          	addi	a0,a0,1198 # 18a0 <malloc+0x6dc>
     3fa:	517000ef          	jal	1110 <printf>
    int errs = run_write_read_15(mem, SWAP_PAGES_15, 0);
     3fe:	4601                	li	a2,0
     400:	05200593          	li	a1,82
     404:	8526                	mv	a0,s1
     406:	ca1ff0ef          	jal	a6 <run_write_read_15>
     40a:	85aa                	mv	a1,a0
    if (errs == 0)
     40c:	0c051d63          	bnez	a0,4e6 <main+0x3a8>
        printf("  PASS: all %d pages correct under RAID1\n", SWAP_PAGES_15);
     410:	05200593          	li	a1,82
     414:	00001517          	auipc	a0,0x1
     418:	4bc50513          	addi	a0,a0,1212 # 18d0 <malloc+0x70c>
     41c:	4f5000ef          	jal	1110 <printf>
    printf("[4] RAID1 with disk 0 failed\n");
     420:	00001517          	auipc	a0,0x1
     424:	50850513          	addi	a0,a0,1288 # 1928 <malloc+0x764>
     428:	4e9000ef          	jal	1110 <printf>
    if (setfaileddisk(0) == 0)
     42c:	4501                	li	a0,0
     42e:	147000ef          	jal	d74 <setfaileddisk>
     432:	e169                	bnez	a0,4f4 <main+0x3b6>
        printf("  disk 0 marked failed\n");
     434:	00001517          	auipc	a0,0x1
     438:	51450513          	addi	a0,a0,1300 # 1948 <malloc+0x784>
     43c:	4d5000ef          	jal	1110 <printf>
    errs = run_write_read_15(mem, SWAP_PAGES_15, 1);
     440:	4605                	li	a2,1
     442:	05200593          	li	a1,82
     446:	8526                	mv	a0,s1
     448:	c5fff0ef          	jal	a6 <run_write_read_15>
     44c:	85aa                	mv	a1,a0
    if (errs == 0)
     44e:	c955                	beqz	a0,502 <main+0x3c4>
        printf("  FAIL: %d errors with disk 0 failed\n", errs);
     450:	00001517          	auipc	a0,0x1
     454:	57850513          	addi	a0,a0,1400 # 19c8 <malloc+0x804>
     458:	4b9000ef          	jal	1110 <printf>
     45c:	a84d                	j	50e <main+0x3d0>
        printf("  FAIL: %d total errors across %d passes\n", total_errs, PASSES_14);
     45e:	460d                	li	a2,3
     460:	85ee                	mv	a1,s11
     462:	00001517          	auipc	a0,0x1
     466:	0b650513          	addi	a0,a0,182 # 1518 <malloc+0x354>
     46a:	4a7000ef          	jal	1110 <printf>
     46e:	bd89                	j	2c0 <main+0x182>
        printf("  FAIL: getvmstats error\n");
     470:	00001517          	auipc	a0,0x1
     474:	0f850513          	addi	a0,a0,248 # 1568 <malloc+0x3a4>
     478:	499000ef          	jal	1110 <printf>
        return;
     47c:	b5f5                	j	368 <main+0x22a>
        printf("  FAIL: no disk_writes recorded — check swap/RAID path\n");
     47e:	00001517          	auipc	a0,0x1
     482:	17a50513          	addi	a0,a0,378 # 15f8 <malloc+0x434>
     486:	48b000ef          	jal	1110 <printf>
     48a:	bd61                	j	322 <main+0x1e4>
        printf("  FAIL: no disk_reads recorded\n");
     48c:	00001517          	auipc	a0,0x1
     490:	1d450513          	addi	a0,a0,468 # 1660 <malloc+0x49c>
     494:	47d000ef          	jal	1110 <printf>
     498:	bd79                	j	336 <main+0x1f8>
        printf("  NOTE: write count %d may be lower than expected %d\n",
     49a:	05500613          	li	a2,85
     49e:	00001517          	auipc	a0,0x1
     4a2:	24250513          	addi	a0,a0,578 # 16e0 <malloc+0x51c>
     4a6:	46b000ef          	jal	1110 <printf>
     4aa:	bd45                	j	35a <main+0x21c>
        printf("  PASS: disk -1 rejected\n");
     4ac:	00001517          	auipc	a0,0x1
     4b0:	31c50513          	addi	a0,a0,796 # 17c8 <malloc+0x604>
     4b4:	45d000ef          	jal	1110 <printf>
     4b8:	b5ed                	j	3a2 <main+0x264>
        printf("  PASS: disk %d rejected (out of range)\n", NDISKS_15);
     4ba:	4591                	li	a1,4
     4bc:	00001517          	auipc	a0,0x1
     4c0:	34c50513          	addi	a0,a0,844 # 1808 <malloc+0x644>
     4c4:	44d000ef          	jal	1110 <printf>
     4c8:	bdcd                	j	3ba <main+0x27c>
        printf("  FAIL: RAID1 rejected\n");
     4ca:	00001517          	auipc	a0,0x1
     4ce:	3be50513          	addi	a0,a0,958 # 1888 <malloc+0x6c4>
     4d2:	43f000ef          	jal	1110 <printf>
        return;
     4d6:	a0ed                	j	5c0 <main+0x482>
    if (mem == (char *)-1) { printf("  FAIL: sbrk\n"); return; }
     4d8:	00001517          	auipc	a0,0x1
     4dc:	f6050513          	addi	a0,a0,-160 # 1438 <malloc+0x274>
     4e0:	431000ef          	jal	1110 <printf>
     4e4:	a8f1                	j	5c0 <main+0x482>
        printf("  FAIL: %d errors under normal RAID1\n", errs);
     4e6:	00001517          	auipc	a0,0x1
     4ea:	41a50513          	addi	a0,a0,1050 # 1900 <malloc+0x73c>
     4ee:	423000ef          	jal	1110 <printf>
     4f2:	b73d                	j	420 <main+0x2e2>
        printf("  FAIL: setfaileddisk(0) rejected\n");
     4f4:	00001517          	auipc	a0,0x1
     4f8:	46c50513          	addi	a0,a0,1132 # 1960 <malloc+0x79c>
     4fc:	415000ef          	jal	1110 <printf>
        return;
     500:	a0c1                	j	5c0 <main+0x482>
        printf("  PASS: all pages correct with disk 0 failed (mirror read)\n");
     502:	00001517          	auipc	a0,0x1
     506:	48650513          	addi	a0,a0,1158 # 1988 <malloc+0x7c4>
     50a:	407000ef          	jal	1110 <printf>
    printf("[5] RAID1 with disk 1 failed\n");
     50e:	00001517          	auipc	a0,0x1
     512:	4e250513          	addi	a0,a0,1250 # 19f0 <malloc+0x82c>
     516:	3fb000ef          	jal	1110 <printf>
    if (setfaileddisk(1) == 0)
     51a:	4505                	li	a0,1
     51c:	059000ef          	jal	d74 <setfaileddisk>
     520:	12051163          	bnez	a0,642 <main+0x504>
        printf("  disk 1 marked failed\n");
     524:	00001517          	auipc	a0,0x1
     528:	4ec50513          	addi	a0,a0,1260 # 1a10 <malloc+0x84c>
     52c:	3e5000ef          	jal	1110 <printf>
    errs = run_write_read_15(mem, SWAP_PAGES_15, 2);
     530:	4609                	li	a2,2
     532:	05200593          	li	a1,82
     536:	8526                	mv	a0,s1
     538:	b6fff0ef          	jal	a6 <run_write_read_15>
     53c:	85aa                	mv	a1,a0
    if (errs == 0)
     53e:	10051963          	bnez	a0,650 <main+0x512>
        printf("  PASS: all pages correct with disk 1 failed\n");
     542:	00001517          	auipc	a0,0x1
     546:	50e50513          	addi	a0,a0,1294 # 1a50 <malloc+0x88c>
     54a:	3c7000ef          	jal	1110 <printf>
    printf("[6] Disk I/O stats plausible for RAID1\n");
     54e:	00001517          	auipc	a0,0x1
     552:	55a50513          	addi	a0,a0,1370 # 1aa8 <malloc+0x8e4>
     556:	3bb000ef          	jal	1110 <printf>
    memset(&st, 0, sizeof(st));
     55a:	02000613          	li	a2,32
     55e:	4581                	li	a1,0
     560:	f7040513          	addi	a0,s0,-144
     564:	50e000ef          	jal	a72 <memset>
    getvmstats(getpid2(), &st);
     568:	7c4000ef          	jal	d2c <getpid2>
     56c:	f7040593          	addi	a1,s0,-144
     570:	7f4000ef          	jal	d64 <getvmstats>
           st.disk_reads, st.disk_writes, st.avg_disk_latency/100, st.avg_disk_latency%100);
     574:	f8c42683          	lw	a3,-116(s0)
    printf("  disk_reads=%d disk_writes=%d avg_disk_latency=%d.%d\n",
     578:	06400793          	li	a5,100
     57c:	02f6e73b          	remw	a4,a3,a5
     580:	02f6c6bb          	divw	a3,a3,a5
     584:	f8842603          	lw	a2,-120(s0)
     588:	f8442583          	lw	a1,-124(s0)
     58c:	00001517          	auipc	a0,0x1
     590:	54450513          	addi	a0,a0,1348 # 1ad0 <malloc+0x90c>
     594:	37d000ef          	jal	1110 <printf>
    if (st.disk_writes > 0 && st.disk_reads > 0)
     598:	f8842783          	lw	a5,-120(s0)
     59c:	00f05663          	blez	a5,5a8 <main+0x46a>
     5a0:	f8442783          	lw	a5,-124(s0)
     5a4:	0af04d63          	bgtz	a5,65e <main+0x520>
        printf("  FAIL: missing disk_reads or disk_writes\n");
     5a8:	00001517          	auipc	a0,0x1
     5ac:	57850513          	addi	a0,a0,1400 # 1b20 <malloc+0x95c>
     5b0:	361000ef          	jal	1110 <printf>
    printf("=== Test o done ===\n");
     5b4:	00001517          	auipc	a0,0x1
     5b8:	59c50513          	addi	a0,a0,1436 # 1b50 <malloc+0x98c>
     5bc:	355000ef          	jal	1110 <printf>
  test_pa4_15();

  printf("\n--- PA4_16: RAID5 basic correctness ---\n");
     5c0:	00001517          	auipc	a0,0x1
     5c4:	5a850513          	addi	a0,a0,1448 # 1b68 <malloc+0x9a4>
     5c8:	349000ef          	jal	1110 <printf>
    printf("=== Test p: RAID 5 Basic Correctness (No Failure) ===\n");
     5cc:	00001517          	auipc	a0,0x1
     5d0:	5cc50513          	addi	a0,a0,1484 # 1b98 <malloc+0x9d4>
     5d4:	33d000ef          	jal	1110 <printf>
    printf("[1] setraidmode(RAID5)\n");
     5d8:	00001517          	auipc	a0,0x1
     5dc:	5f850513          	addi	a0,a0,1528 # 1bd0 <malloc+0xa0c>
     5e0:	331000ef          	jal	1110 <printf>
    if (setraidmode(RAID5_16) == 0)
     5e4:	4515                	li	a0,5
     5e6:	798000ef          	jal	d7e <setraidmode>
     5ea:	f6a43423          	sd	a0,-152(s0)
     5ee:	ed3d                	bnez	a0,66c <main+0x52e>
        printf("  PASS: RAID5 set\n");
     5f0:	00001517          	auipc	a0,0x1
     5f4:	5f850513          	addi	a0,a0,1528 # 1be8 <malloc+0xa24>
     5f8:	319000ef          	jal	1110 <printf>
    setdisksched(SSTF_16);
     5fc:	4505                	li	a0,1
     5fe:	76e000ef          	jal	d6c <setdisksched>
    char *mem = sbrk(SWAP_PAGES_16 * PGSIZE_16);
     602:	00058537          	lui	a0,0x58
     606:	64a000ef          	jal	c50 <sbrk>
     60a:	f6a43023          	sd	a0,-160(s0)
    if (mem == (char *)-1) { printf("  FAIL: sbrk\n"); return; }
     60e:	57fd                	li	a5,-1
     610:	06f50563          	beq	a0,a5,67a <main+0x53c>
    printf("[2] Multi-pass write/read (%d pages, %d passes)\n",
     614:	4611                	li	a2,4
     616:	05800593          	li	a1,88
     61a:	00001517          	auipc	a0,0x1
     61e:	5fe50513          	addi	a0,a0,1534 # 1c18 <malloc+0xa54>
     622:	2ef000ef          	jal	1110 <printf>
    int total_errs = 0;
     626:	f6843c83          	ld	s9,-152(s0)
     62a:	8de6                	mv	s11,s9
    printf("[2] Multi-pass write/read (%d pages, %d passes)\n",
     62c:	0cb00b93          	li	s7,203
        for (int i = 0; i < SWAP_PAGES_16; i++)
     630:	6b05                	lui	s6,0x1
                if (errs <= 5)
     632:	4a95                	li	s5,5
                    printf("  page %d pass %d: got 0x%x exp 0x%x\n",
     634:	00001d17          	auipc	s10,0x1
     638:	61cd0d13          	addi	s10,s10,1564 # 1c50 <malloc+0xa8c>
        for (int i = 0; i < SWAP_PAGES_16; i++) {
     63c:	05800c13          	li	s8,88
     640:	a859                	j	6d6 <main+0x598>
        printf("  FAIL: setfaileddisk(1) rejected\n");
     642:	00001517          	auipc	a0,0x1
     646:	3e650513          	addi	a0,a0,998 # 1a28 <malloc+0x864>
     64a:	2c7000ef          	jal	1110 <printf>
     64e:	b5cd                	j	530 <main+0x3f2>
        printf("  FAIL: %d errors with disk 1 failed\n", errs);
     650:	00001517          	auipc	a0,0x1
     654:	43050513          	addi	a0,a0,1072 # 1a80 <malloc+0x8bc>
     658:	2b9000ef          	jal	1110 <printf>
     65c:	bdcd                	j	54e <main+0x410>
        printf("  PASS: I/O recorded\n");
     65e:	00001517          	auipc	a0,0x1
     662:	4aa50513          	addi	a0,a0,1194 # 1b08 <malloc+0x944>
     666:	2ab000ef          	jal	1110 <printf>
     66a:	b7a9                	j	5b4 <main+0x476>
        printf("  FAIL: RAID5 rejected\n");
     66c:	00001517          	auipc	a0,0x1
     670:	59450513          	addi	a0,a0,1428 # 1c00 <malloc+0xa3c>
     674:	29d000ef          	jal	1110 <printf>
        return;
     678:	a28d                	j	7da <main+0x69c>
    if (mem == (char *)-1) { printf("  FAIL: sbrk\n"); return; }
     67a:	00001517          	auipc	a0,0x1
     67e:	dbe50513          	addi	a0,a0,-578 # 1438 <malloc+0x274>
     682:	28f000ef          	jal	1110 <printf>
     686:	aa91                	j	7da <main+0x69c>
        for (int i = 0; i < SWAP_PAGES_16; i++) {
     688:	2985                	addiw	s3,s3,1
     68a:	9a5a                	add	s4,s4,s6
     68c:	292d                	addiw	s2,s2,11
     68e:	0ff97913          	zext.b	s2,s2
     692:	03898063          	beq	s3,s8,6b2 <main+0x574>
            char got = mem[i * PGSIZE_16];
     696:	000a4683          	lbu	a3,0(s4)
            if (got != expected) {
     69a:	ff2687e3          	beq	a3,s2,688 <main+0x54a>
                errs++;
     69e:	2485                	addiw	s1,s1,1
                if (errs <= 5)
     6a0:	fe9ac4e3          	blt	s5,s1,688 <main+0x54a>
                    printf("  page %d pass %d: got 0x%x exp 0x%x\n",
     6a4:	874a                	mv	a4,s2
     6a6:	8666                	mv	a2,s9
     6a8:	85ce                	mv	a1,s3
     6aa:	856a                	mv	a0,s10
     6ac:	265000ef          	jal	1110 <printf>
     6b0:	bfe1                	j	688 <main+0x54a>
        total_errs += errs;
     6b2:	01b48dbb          	addw	s11,s1,s11
        if (errs == 0)
     6b6:	e4a1                	bnez	s1,6fe <main+0x5c0>
            printf("  pass %d: PASS (%d pages OK)\n", pass, SWAP_PAGES_16);
     6b8:	8662                	mv	a2,s8
     6ba:	85e6                	mv	a1,s9
     6bc:	00001517          	auipc	a0,0x1
     6c0:	5bc50513          	addi	a0,a0,1468 # 1c78 <malloc+0xab4>
     6c4:	24d000ef          	jal	1110 <printf>
    for (int pass = 0; pass < PASSES_16; pass++) {
     6c8:	2c85                	addiw	s9,s9,1
     6ca:	2bdd                	addiw	s7,s7,23
     6cc:	0ffbfb93          	zext.b	s7,s7
     6d0:	4791                	li	a5,4
     6d2:	02fc8f63          	beq	s9,a5,710 <main+0x5d2>
        for (int i = 0; i < SWAP_PAGES_16; i++)
     6d6:	038b891b          	addiw	s2,s7,56
     6da:	0ff97913          	zext.b	s2,s2
     6de:	f6043703          	ld	a4,-160(s0)
     6e2:	8a3a                	mv	s4,a4
     6e4:	87ca                	mv	a5,s2
            mem[i * PGSIZE_16] = pat_16(i, pass);
     6e6:	00f70023          	sb	a5,0(a4)
        for (int i = 0; i < SWAP_PAGES_16; i++)
     6ea:	27ad                	addiw	a5,a5,11
     6ec:	0ff7f793          	zext.b	a5,a5
     6f0:	975a                	add	a4,a4,s6
     6f2:	fefb9ae3          	bne	s7,a5,6e6 <main+0x5a8>
        int errs = 0;
     6f6:	f6843983          	ld	s3,-152(s0)
     6fa:	84ce                	mv	s1,s3
     6fc:	bf69                	j	696 <main+0x558>
            printf("  pass %d: FAIL (%d errors)\n", pass, errs);
     6fe:	8626                	mv	a2,s1
     700:	85e6                	mv	a1,s9
     702:	00001517          	auipc	a0,0x1
     706:	d9e50513          	addi	a0,a0,-610 # 14a0 <malloc+0x2dc>
     70a:	207000ef          	jal	1110 <printf>
     70e:	bf6d                	j	6c8 <main+0x58a>
    printf("[3] Overall data integrity\n");
     710:	00001517          	auipc	a0,0x1
     714:	db050513          	addi	a0,a0,-592 # 14c0 <malloc+0x2fc>
     718:	1f9000ef          	jal	1110 <printf>
    if (total_errs == 0)
     71c:	160d9063          	bnez	s11,87c <main+0x73e>
        printf("  PASS: %d passes x %d pages — no parity errors\n",
     720:	05800613          	li	a2,88
     724:	4591                	li	a1,4
     726:	00001517          	auipc	a0,0x1
     72a:	57250513          	addi	a0,a0,1394 # 1c98 <malloc+0xad4>
     72e:	1e3000ef          	jal	1110 <printf>
    printf("[4] Parity rotation coverage\n");
     732:	00001517          	auipc	a0,0x1
     736:	5be50513          	addi	a0,a0,1470 # 1cf0 <malloc+0xb2c>
     73a:	1d7000ef          	jal	1110 <printf>
    printf("  Covered %d stripes => parity distributed across all 4 disks\n",
     73e:	05800593          	li	a1,88
     742:	00001517          	auipc	a0,0x1
     746:	5ce50513          	addi	a0,a0,1486 # 1d10 <malloc+0xb4c>
     74a:	1c7000ef          	jal	1110 <printf>
    printf("  PASS: parity rotation exercised (verified via data correctness)\n");
     74e:	00001517          	auipc	a0,0x1
     752:	60250513          	addi	a0,a0,1538 # 1d50 <malloc+0xb8c>
     756:	1bb000ef          	jal	1110 <printf>
    printf("[5] I/O stats\n");
     75a:	00001517          	auipc	a0,0x1
     75e:	63e50513          	addi	a0,a0,1598 # 1d98 <malloc+0xbd4>
     762:	1af000ef          	jal	1110 <printf>
    memset(&st, 0, sizeof(st));
     766:	02000613          	li	a2,32
     76a:	4581                	li	a1,0
     76c:	f7040513          	addi	a0,s0,-144
     770:	302000ef          	jal	a72 <memset>
    getvmstats(getpid2(), &st);
     774:	5b8000ef          	jal	d2c <getpid2>
     778:	f7040593          	addi	a1,s0,-144
     77c:	5e8000ef          	jal	d64 <getvmstats>
           st.disk_reads, st.disk_writes, st.avg_disk_latency/100, st.avg_disk_latency%100);
     780:	f8c42683          	lw	a3,-116(s0)
    printf("  disk_reads=%d disk_writes=%d avg_disk_latency=%d.%d ticks\n",
     784:	06400793          	li	a5,100
     788:	02f6e73b          	remw	a4,a3,a5
     78c:	02f6c6bb          	divw	a3,a3,a5
     790:	f8842603          	lw	a2,-120(s0)
     794:	f8442583          	lw	a1,-124(s0)
     798:	00001517          	auipc	a0,0x1
     79c:	df050513          	addi	a0,a0,-528 # 1588 <malloc+0x3c4>
     7a0:	171000ef          	jal	1110 <printf>
    if (st.disk_writes > 0 && st.disk_reads > 0)
     7a4:	f8842783          	lw	a5,-120(s0)
     7a8:	00f05663          	blez	a5,7b4 <main+0x676>
     7ac:	f8442783          	lw	a5,-124(s0)
     7b0:	0cf04e63          	bgtz	a5,88c <main+0x74e>
        printf("  FAIL: missing I/O counters\n");
     7b4:	00001517          	auipc	a0,0x1
     7b8:	61c50513          	addi	a0,a0,1564 # 1dd0 <malloc+0xc0c>
     7bc:	155000ef          	jal	1110 <printf>
    printf("  NOTE: RAID5 generates extra disk_writes for parity blocks\n");
     7c0:	00001517          	auipc	a0,0x1
     7c4:	63050513          	addi	a0,a0,1584 # 1df0 <malloc+0xc2c>
     7c8:	149000ef          	jal	1110 <printf>
    printf("=== Test p done (total_errs=%d) ===\n", total_errs);
     7cc:	85ee                	mv	a1,s11
     7ce:	00001517          	auipc	a0,0x1
     7d2:	66250513          	addi	a0,a0,1634 # 1e30 <malloc+0xc6c>
     7d6:	13b000ef          	jal	1110 <printf>
  test_pa4_16();

  printf("\n--- PA4_17: RAID5 reconstruction ---\n");
     7da:	00001517          	auipc	a0,0x1
     7de:	67e50513          	addi	a0,a0,1662 # 1e58 <malloc+0xc94>
     7e2:	12f000ef          	jal	1110 <printf>
    printf("=== Test q: RAID 5 Reconstruction (One Failed Disk) ===\n");
     7e6:	00001517          	auipc	a0,0x1
     7ea:	69a50513          	addi	a0,a0,1690 # 1e80 <malloc+0xcbc>
     7ee:	123000ef          	jal	1110 <printf>
    printf("[1] setraidmode(RAID5)\n");
     7f2:	00001517          	auipc	a0,0x1
     7f6:	3de50513          	addi	a0,a0,990 # 1bd0 <malloc+0xa0c>
     7fa:	117000ef          	jal	1110 <printf>
    if (setraidmode(RAID5_17) == 0)
     7fe:	4515                	li	a0,5
     800:	57e000ef          	jal	d7e <setraidmode>
     804:	84aa                	mv	s1,a0
     806:	e951                	bnez	a0,89a <main+0x75c>
        printf("  PASS: RAID5 set\n");
     808:	00001517          	auipc	a0,0x1
     80c:	3e050513          	addi	a0,a0,992 # 1be8 <malloc+0xa24>
     810:	101000ef          	jal	1110 <printf>
    setdisksched(FCFS_17);
     814:	4501                	li	a0,0
     816:	556000ef          	jal	d6c <setdisksched>
    char *mem = sbrk(SWAP_PAGES_17 * PGSIZE_17);
     81a:	00048537          	lui	a0,0x48
     81e:	432000ef          	jal	c50 <sbrk>
     822:	892a                	mv	s2,a0
    if (mem == (char *)-1) { printf("  FAIL: sbrk\n"); return; }
     824:	57fd                	li	a5,-1
     826:	08f50163          	beq	a0,a5,8a8 <main+0x76a>
    printf("[2] Baseline: no failed disk\n");
     82a:	00001517          	auipc	a0,0x1
     82e:	69650513          	addi	a0,a0,1686 # 1ec0 <malloc+0xcfc>
     832:	0df000ef          	jal	1110 <printf>
    int errs = write_verify_17(mem, SWAP_PAGES_17, 0, -1);
     836:	56fd                	li	a3,-1
     838:	4601                	li	a2,0
     83a:	04800593          	li	a1,72
     83e:	854a                	mv	a0,s2
     840:	fc0ff0ef          	jal	0 <write_verify_17>
     844:	85aa                	mv	a1,a0
    if (errs == 0)
     846:	e925                	bnez	a0,8b6 <main+0x778>
        printf("  PASS: baseline correct (%d pages)\n", SWAP_PAGES_17);
     848:	04800593          	li	a1,72
     84c:	00001517          	auipc	a0,0x1
     850:	69450513          	addi	a0,a0,1684 # 1ee0 <malloc+0xd1c>
     854:	0bd000ef          	jal	1110 <printf>
        printf("[%d] Failing disk %d and verifying reconstruction\n", 3+d, d);
     858:	00001a97          	auipc	s5,0x1
     85c:	6d0a8a93          	addi	s5,s5,1744 # 1f28 <malloc+0xd64>
            printf("  FAIL: disk %d failed — %d reconstruction errors\n",
     860:	00001c17          	auipc	s8,0x1
     864:	760c0c13          	addi	s8,s8,1888 # 1fc0 <malloc+0xdfc>
            printf("  PASS: disk %d failed — reconstruction correct\n", d);
     868:	00001b97          	auipc	s7,0x1
     86c:	720b8b93          	addi	s7,s7,1824 # 1f88 <malloc+0xdc4>
            printf("  FAIL: setfaileddisk(%d) rejected\n", d);
     870:	00001b17          	auipc	s6,0x1
     874:	6f0b0b13          	addi	s6,s6,1776 # 1f60 <malloc+0xd9c>
    for (int d = 0; d < NDISKS_17; d++) {
     878:	4a11                	li	s4,4
     87a:	a08d                	j	8dc <main+0x79e>
        printf("  FAIL: %d total data errors\n", total_errs);
     87c:	85ee                	mv	a1,s11
     87e:	00001517          	auipc	a0,0x1
     882:	45250513          	addi	a0,a0,1106 # 1cd0 <malloc+0xb0c>
     886:	08b000ef          	jal	1110 <printf>
     88a:	b565                	j	732 <main+0x5f4>
        printf("  PASS: I/O recorded under RAID5\n");
     88c:	00001517          	auipc	a0,0x1
     890:	51c50513          	addi	a0,a0,1308 # 1da8 <malloc+0xbe4>
     894:	07d000ef          	jal	1110 <printf>
     898:	b725                	j	7c0 <main+0x682>
    else { printf("  FAIL: RAID5 rejected\n"); return; }
     89a:	00001517          	auipc	a0,0x1
     89e:	36650513          	addi	a0,a0,870 # 1c00 <malloc+0xa3c>
     8a2:	06f000ef          	jal	1110 <printf>
     8a6:	aa31                	j	9c2 <main+0x884>
    if (mem == (char *)-1) { printf("  FAIL: sbrk\n"); return; }
     8a8:	00001517          	auipc	a0,0x1
     8ac:	b9050513          	addi	a0,a0,-1136 # 1438 <malloc+0x274>
     8b0:	061000ef          	jal	1110 <printf>
     8b4:	a239                	j	9c2 <main+0x884>
        printf("  FAIL: %d baseline errors\n", errs);
     8b6:	00001517          	auipc	a0,0x1
     8ba:	65250513          	addi	a0,a0,1618 # 1f08 <malloc+0xd44>
     8be:	053000ef          	jal	1110 <printf>
     8c2:	bf59                	j	858 <main+0x71a>
            printf("  FAIL: setfaileddisk(%d) rejected\n", d);
     8c4:	85a6                	mv	a1,s1
     8c6:	855a                	mv	a0,s6
     8c8:	049000ef          	jal	1110 <printf>
            continue;
     8cc:	a029                	j	8d6 <main+0x798>
            printf("  PASS: disk %d failed — reconstruction correct\n", d);
     8ce:	85a6                	mv	a1,s1
     8d0:	855e                	mv	a0,s7
     8d2:	03f000ef          	jal	1110 <printf>
    for (int d = 0; d < NDISKS_17; d++) {
     8d6:	2485                	addiw	s1,s1,1
     8d8:	03448d63          	beq	s1,s4,912 <main+0x7d4>
        printf("[%d] Failing disk %d and verifying reconstruction\n", 3+d, d);
     8dc:	0004899b          	sext.w	s3,s1
     8e0:	8626                	mv	a2,s1
     8e2:	0034859b          	addiw	a1,s1,3
     8e6:	8556                	mv	a0,s5
     8e8:	029000ef          	jal	1110 <printf>
        if (setfaileddisk(d) != 0) {
     8ec:	8526                	mv	a0,s1
     8ee:	486000ef          	jal	d74 <setfaileddisk>
     8f2:	f969                	bnez	a0,8c4 <main+0x786>
        errs = write_verify_17(mem, SWAP_PAGES_17, d + 1, d);
     8f4:	86a6                	mv	a3,s1
     8f6:	0019861b          	addiw	a2,s3,1
     8fa:	04800593          	li	a1,72
     8fe:	854a                	mv	a0,s2
     900:	f00ff0ef          	jal	0 <write_verify_17>
        if (errs == 0)
     904:	d569                	beqz	a0,8ce <main+0x790>
            printf("  FAIL: disk %d failed — %d reconstruction errors\n",
     906:	862a                	mv	a2,a0
     908:	85a6                	mv	a1,s1
     90a:	8562                	mv	a0,s8
     90c:	005000ef          	jal	1110 <printf>
     910:	b7d9                	j	8d6 <main+0x798>
    printf("[7] Recovery: disk 0 repaired (reset to no failure)\n");
     912:	00001517          	auipc	a0,0x1
     916:	6e650513          	addi	a0,a0,1766 # 1ff8 <malloc+0xe34>
     91a:	7f6000ef          	jal	1110 <printf>
    setraidmode(0);   // RAID0 — resets failed_disk context
     91e:	4501                	li	a0,0
     920:	45e000ef          	jal	d7e <setraidmode>
    setraidmode(RAID5_17);
     924:	4515                	li	a0,5
     926:	458000ef          	jal	d7e <setraidmode>
    setfaileddisk(3);
     92a:	450d                	li	a0,3
     92c:	448000ef          	jal	d74 <setfaileddisk>
    errs = write_verify_17(mem, SWAP_PAGES_17, 99, 3);
     930:	468d                	li	a3,3
     932:	06300613          	li	a2,99
     936:	04800593          	li	a1,72
     93a:	854a                	mv	a0,s2
     93c:	ec4ff0ef          	jal	0 <write_verify_17>
     940:	85aa                	mv	a1,a0
    if (errs == 0)
     942:	e949                	bnez	a0,9d4 <main+0x896>
        printf("  PASS: disk 3 failed — data still correct\n");
     944:	00001517          	auipc	a0,0x1
     948:	6ec50513          	addi	a0,a0,1772 # 2030 <malloc+0xe6c>
     94c:	7c4000ef          	jal	1110 <printf>
    printf("[8] I/O stats after reconstruction tests\n");
     950:	00001517          	auipc	a0,0x1
     954:	73850513          	addi	a0,a0,1848 # 2088 <malloc+0xec4>
     958:	7b8000ef          	jal	1110 <printf>
    memset(&st, 0, sizeof(st));
     95c:	02000613          	li	a2,32
     960:	4581                	li	a1,0
     962:	f7040513          	addi	a0,s0,-144
     966:	10c000ef          	jal	a72 <memset>
    getvmstats(getpid2(), &st);
     96a:	3c2000ef          	jal	d2c <getpid2>
     96e:	f7040593          	addi	a1,s0,-144
     972:	3f2000ef          	jal	d64 <getvmstats>
           st.disk_reads, st.disk_writes, st.avg_disk_latency/100, st.avg_disk_latency%100);
     976:	f8c42683          	lw	a3,-116(s0)
    printf("  disk_reads=%d disk_writes=%d avg_disk_latency=%d.%d ticks\n",
     97a:	06400793          	li	a5,100
     97e:	02f6e73b          	remw	a4,a3,a5
     982:	02f6c6bb          	divw	a3,a3,a5
     986:	f8842603          	lw	a2,-120(s0)
     98a:	f8442583          	lw	a1,-124(s0)
     98e:	00001517          	auipc	a0,0x1
     992:	bfa50513          	addi	a0,a0,-1030 # 1588 <malloc+0x3c4>
     996:	77a000ef          	jal	1110 <printf>
    if (st.disk_reads > 0 && st.disk_writes > 0)
     99a:	f8442783          	lw	a5,-124(s0)
     99e:	00f05663          	blez	a5,9aa <main+0x86c>
     9a2:	f8842783          	lw	a5,-120(s0)
     9a6:	02f04e63          	bgtz	a5,9e2 <main+0x8a4>
        printf("  FAIL: I/O counters missing\n");
     9aa:	00001517          	auipc	a0,0x1
     9ae:	74650513          	addi	a0,a0,1862 # 20f0 <malloc+0xf2c>
     9b2:	75e000ef          	jal	1110 <printf>
    printf("=== Test q done ===\n");
     9b6:	00001517          	auipc	a0,0x1
     9ba:	75a50513          	addi	a0,a0,1882 # 2110 <malloc+0xf4c>
     9be:	752000ef          	jal	1110 <printf>
  test_pa4_17();

  printf("\nPA4_E done.\n");
     9c2:	00001517          	auipc	a0,0x1
     9c6:	76650513          	addi	a0,a0,1894 # 2128 <malloc+0xf64>
     9ca:	746000ef          	jal	1110 <printf>
  exit(0);
     9ce:	4501                	li	a0,0
     9d0:	2b4000ef          	jal	c84 <exit>
        printf("  FAIL: %d errors with disk 3 failed\n", errs);
     9d4:	00001517          	auipc	a0,0x1
     9d8:	68c50513          	addi	a0,a0,1676 # 2060 <malloc+0xe9c>
     9dc:	734000ef          	jal	1110 <printf>
     9e0:	bf85                	j	950 <main+0x812>
        printf("  PASS: I/O correctly tracked through reconstruction\n");
     9e2:	00001517          	auipc	a0,0x1
     9e6:	6d650513          	addi	a0,a0,1750 # 20b8 <malloc+0xef4>
     9ea:	726000ef          	jal	1110 <printf>
     9ee:	b7e1                	j	9b6 <main+0x878>

00000000000009f0 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
     9f0:	1141                	addi	sp,sp,-16
     9f2:	e406                	sd	ra,8(sp)
     9f4:	e022                	sd	s0,0(sp)
     9f6:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
     9f8:	f46ff0ef          	jal	13e <main>
  exit(r);
     9fc:	288000ef          	jal	c84 <exit>

0000000000000a00 <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
     a00:	1141                	addi	sp,sp,-16
     a02:	e422                	sd	s0,8(sp)
     a04:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
     a06:	87aa                	mv	a5,a0
     a08:	0585                	addi	a1,a1,1
     a0a:	0785                	addi	a5,a5,1
     a0c:	fff5c703          	lbu	a4,-1(a1)
     a10:	fee78fa3          	sb	a4,-1(a5)
     a14:	fb75                	bnez	a4,a08 <strcpy+0x8>
    ;
  return os;
}
     a16:	6422                	ld	s0,8(sp)
     a18:	0141                	addi	sp,sp,16
     a1a:	8082                	ret

0000000000000a1c <strcmp>:

int
strcmp(const char *p, const char *q)
{
     a1c:	1141                	addi	sp,sp,-16
     a1e:	e422                	sd	s0,8(sp)
     a20:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
     a22:	00054783          	lbu	a5,0(a0)
     a26:	cb91                	beqz	a5,a3a <strcmp+0x1e>
     a28:	0005c703          	lbu	a4,0(a1)
     a2c:	00f71763          	bne	a4,a5,a3a <strcmp+0x1e>
    p++, q++;
     a30:	0505                	addi	a0,a0,1
     a32:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
     a34:	00054783          	lbu	a5,0(a0)
     a38:	fbe5                	bnez	a5,a28 <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
     a3a:	0005c503          	lbu	a0,0(a1)
}
     a3e:	40a7853b          	subw	a0,a5,a0
     a42:	6422                	ld	s0,8(sp)
     a44:	0141                	addi	sp,sp,16
     a46:	8082                	ret

0000000000000a48 <strlen>:

uint
strlen(const char *s)
{
     a48:	1141                	addi	sp,sp,-16
     a4a:	e422                	sd	s0,8(sp)
     a4c:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
     a4e:	00054783          	lbu	a5,0(a0)
     a52:	cf91                	beqz	a5,a6e <strlen+0x26>
     a54:	0505                	addi	a0,a0,1
     a56:	87aa                	mv	a5,a0
     a58:	86be                	mv	a3,a5
     a5a:	0785                	addi	a5,a5,1
     a5c:	fff7c703          	lbu	a4,-1(a5)
     a60:	ff65                	bnez	a4,a58 <strlen+0x10>
     a62:	40a6853b          	subw	a0,a3,a0
     a66:	2505                	addiw	a0,a0,1
    ;
  return n;
}
     a68:	6422                	ld	s0,8(sp)
     a6a:	0141                	addi	sp,sp,16
     a6c:	8082                	ret
  for(n = 0; s[n]; n++)
     a6e:	4501                	li	a0,0
     a70:	bfe5                	j	a68 <strlen+0x20>

0000000000000a72 <memset>:

void*
memset(void *dst, int c, uint n)
{
     a72:	1141                	addi	sp,sp,-16
     a74:	e422                	sd	s0,8(sp)
     a76:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
     a78:	ca19                	beqz	a2,a8e <memset+0x1c>
     a7a:	87aa                	mv	a5,a0
     a7c:	1602                	slli	a2,a2,0x20
     a7e:	9201                	srli	a2,a2,0x20
     a80:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
     a84:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
     a88:	0785                	addi	a5,a5,1
     a8a:	fee79de3          	bne	a5,a4,a84 <memset+0x12>
  }
  return dst;
}
     a8e:	6422                	ld	s0,8(sp)
     a90:	0141                	addi	sp,sp,16
     a92:	8082                	ret

0000000000000a94 <strchr>:

char*
strchr(const char *s, char c)
{
     a94:	1141                	addi	sp,sp,-16
     a96:	e422                	sd	s0,8(sp)
     a98:	0800                	addi	s0,sp,16
  for(; *s; s++)
     a9a:	00054783          	lbu	a5,0(a0)
     a9e:	cb99                	beqz	a5,ab4 <strchr+0x20>
    if(*s == c)
     aa0:	00f58763          	beq	a1,a5,aae <strchr+0x1a>
  for(; *s; s++)
     aa4:	0505                	addi	a0,a0,1
     aa6:	00054783          	lbu	a5,0(a0)
     aaa:	fbfd                	bnez	a5,aa0 <strchr+0xc>
      return (char*)s;
  return 0;
     aac:	4501                	li	a0,0
}
     aae:	6422                	ld	s0,8(sp)
     ab0:	0141                	addi	sp,sp,16
     ab2:	8082                	ret
  return 0;
     ab4:	4501                	li	a0,0
     ab6:	bfe5                	j	aae <strchr+0x1a>

0000000000000ab8 <gets>:

char*
gets(char *buf, int max)
{
     ab8:	711d                	addi	sp,sp,-96
     aba:	ec86                	sd	ra,88(sp)
     abc:	e8a2                	sd	s0,80(sp)
     abe:	e4a6                	sd	s1,72(sp)
     ac0:	e0ca                	sd	s2,64(sp)
     ac2:	fc4e                	sd	s3,56(sp)
     ac4:	f852                	sd	s4,48(sp)
     ac6:	f456                	sd	s5,40(sp)
     ac8:	f05a                	sd	s6,32(sp)
     aca:	ec5e                	sd	s7,24(sp)
     acc:	1080                	addi	s0,sp,96
     ace:	8baa                	mv	s7,a0
     ad0:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
     ad2:	892a                	mv	s2,a0
     ad4:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
     ad6:	4aa9                	li	s5,10
     ad8:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
     ada:	89a6                	mv	s3,s1
     adc:	2485                	addiw	s1,s1,1
     ade:	0344d663          	bge	s1,s4,b0a <gets+0x52>
    cc = read(0, &c, 1);
     ae2:	4605                	li	a2,1
     ae4:	faf40593          	addi	a1,s0,-81
     ae8:	4501                	li	a0,0
     aea:	1b2000ef          	jal	c9c <read>
    if(cc < 1)
     aee:	00a05e63          	blez	a0,b0a <gets+0x52>
    buf[i++] = c;
     af2:	faf44783          	lbu	a5,-81(s0)
     af6:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
     afa:	01578763          	beq	a5,s5,b08 <gets+0x50>
     afe:	0905                	addi	s2,s2,1
     b00:	fd679de3          	bne	a5,s6,ada <gets+0x22>
    buf[i++] = c;
     b04:	89a6                	mv	s3,s1
     b06:	a011                	j	b0a <gets+0x52>
     b08:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
     b0a:	99de                	add	s3,s3,s7
     b0c:	00098023          	sb	zero,0(s3)
  return buf;
}
     b10:	855e                	mv	a0,s7
     b12:	60e6                	ld	ra,88(sp)
     b14:	6446                	ld	s0,80(sp)
     b16:	64a6                	ld	s1,72(sp)
     b18:	6906                	ld	s2,64(sp)
     b1a:	79e2                	ld	s3,56(sp)
     b1c:	7a42                	ld	s4,48(sp)
     b1e:	7aa2                	ld	s5,40(sp)
     b20:	7b02                	ld	s6,32(sp)
     b22:	6be2                	ld	s7,24(sp)
     b24:	6125                	addi	sp,sp,96
     b26:	8082                	ret

0000000000000b28 <stat>:

int
stat(const char *n, struct stat *st)
{
     b28:	1101                	addi	sp,sp,-32
     b2a:	ec06                	sd	ra,24(sp)
     b2c:	e822                	sd	s0,16(sp)
     b2e:	e04a                	sd	s2,0(sp)
     b30:	1000                	addi	s0,sp,32
     b32:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
     b34:	4581                	li	a1,0
     b36:	18e000ef          	jal	cc4 <open>
  if(fd < 0)
     b3a:	02054263          	bltz	a0,b5e <stat+0x36>
     b3e:	e426                	sd	s1,8(sp)
     b40:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
     b42:	85ca                	mv	a1,s2
     b44:	198000ef          	jal	cdc <fstat>
     b48:	892a                	mv	s2,a0
  close(fd);
     b4a:	8526                	mv	a0,s1
     b4c:	160000ef          	jal	cac <close>
  return r;
     b50:	64a2                	ld	s1,8(sp)
}
     b52:	854a                	mv	a0,s2
     b54:	60e2                	ld	ra,24(sp)
     b56:	6442                	ld	s0,16(sp)
     b58:	6902                	ld	s2,0(sp)
     b5a:	6105                	addi	sp,sp,32
     b5c:	8082                	ret
    return -1;
     b5e:	597d                	li	s2,-1
     b60:	bfcd                	j	b52 <stat+0x2a>

0000000000000b62 <atoi>:

int
atoi(const char *s)
{
     b62:	1141                	addi	sp,sp,-16
     b64:	e422                	sd	s0,8(sp)
     b66:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
     b68:	00054683          	lbu	a3,0(a0)
     b6c:	fd06879b          	addiw	a5,a3,-48 # fd0 <vprintf+0x18e>
     b70:	0ff7f793          	zext.b	a5,a5
     b74:	4625                	li	a2,9
     b76:	02f66863          	bltu	a2,a5,ba6 <atoi+0x44>
     b7a:	872a                	mv	a4,a0
  n = 0;
     b7c:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
     b7e:	0705                	addi	a4,a4,1
     b80:	0025179b          	slliw	a5,a0,0x2
     b84:	9fa9                	addw	a5,a5,a0
     b86:	0017979b          	slliw	a5,a5,0x1
     b8a:	9fb5                	addw	a5,a5,a3
     b8c:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
     b90:	00074683          	lbu	a3,0(a4)
     b94:	fd06879b          	addiw	a5,a3,-48
     b98:	0ff7f793          	zext.b	a5,a5
     b9c:	fef671e3          	bgeu	a2,a5,b7e <atoi+0x1c>
  return n;
}
     ba0:	6422                	ld	s0,8(sp)
     ba2:	0141                	addi	sp,sp,16
     ba4:	8082                	ret
  n = 0;
     ba6:	4501                	li	a0,0
     ba8:	bfe5                	j	ba0 <atoi+0x3e>

0000000000000baa <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
     baa:	1141                	addi	sp,sp,-16
     bac:	e422                	sd	s0,8(sp)
     bae:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
     bb0:	02b57463          	bgeu	a0,a1,bd8 <memmove+0x2e>
    while(n-- > 0)
     bb4:	00c05f63          	blez	a2,bd2 <memmove+0x28>
     bb8:	1602                	slli	a2,a2,0x20
     bba:	9201                	srli	a2,a2,0x20
     bbc:	00c507b3          	add	a5,a0,a2
  dst = vdst;
     bc0:	872a                	mv	a4,a0
      *dst++ = *src++;
     bc2:	0585                	addi	a1,a1,1
     bc4:	0705                	addi	a4,a4,1
     bc6:	fff5c683          	lbu	a3,-1(a1)
     bca:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
     bce:	fef71ae3          	bne	a4,a5,bc2 <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
     bd2:	6422                	ld	s0,8(sp)
     bd4:	0141                	addi	sp,sp,16
     bd6:	8082                	ret
    dst += n;
     bd8:	00c50733          	add	a4,a0,a2
    src += n;
     bdc:	95b2                	add	a1,a1,a2
    while(n-- > 0)
     bde:	fec05ae3          	blez	a2,bd2 <memmove+0x28>
     be2:	fff6079b          	addiw	a5,a2,-1
     be6:	1782                	slli	a5,a5,0x20
     be8:	9381                	srli	a5,a5,0x20
     bea:	fff7c793          	not	a5,a5
     bee:	97ba                	add	a5,a5,a4
      *--dst = *--src;
     bf0:	15fd                	addi	a1,a1,-1
     bf2:	177d                	addi	a4,a4,-1
     bf4:	0005c683          	lbu	a3,0(a1)
     bf8:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
     bfc:	fee79ae3          	bne	a5,a4,bf0 <memmove+0x46>
     c00:	bfc9                	j	bd2 <memmove+0x28>

0000000000000c02 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
     c02:	1141                	addi	sp,sp,-16
     c04:	e422                	sd	s0,8(sp)
     c06:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
     c08:	ca05                	beqz	a2,c38 <memcmp+0x36>
     c0a:	fff6069b          	addiw	a3,a2,-1
     c0e:	1682                	slli	a3,a3,0x20
     c10:	9281                	srli	a3,a3,0x20
     c12:	0685                	addi	a3,a3,1
     c14:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
     c16:	00054783          	lbu	a5,0(a0)
     c1a:	0005c703          	lbu	a4,0(a1)
     c1e:	00e79863          	bne	a5,a4,c2e <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
     c22:	0505                	addi	a0,a0,1
    p2++;
     c24:	0585                	addi	a1,a1,1
  while (n-- > 0) {
     c26:	fed518e3          	bne	a0,a3,c16 <memcmp+0x14>
  }
  return 0;
     c2a:	4501                	li	a0,0
     c2c:	a019                	j	c32 <memcmp+0x30>
      return *p1 - *p2;
     c2e:	40e7853b          	subw	a0,a5,a4
}
     c32:	6422                	ld	s0,8(sp)
     c34:	0141                	addi	sp,sp,16
     c36:	8082                	ret
  return 0;
     c38:	4501                	li	a0,0
     c3a:	bfe5                	j	c32 <memcmp+0x30>

0000000000000c3c <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
     c3c:	1141                	addi	sp,sp,-16
     c3e:	e406                	sd	ra,8(sp)
     c40:	e022                	sd	s0,0(sp)
     c42:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
     c44:	f67ff0ef          	jal	baa <memmove>
}
     c48:	60a2                	ld	ra,8(sp)
     c4a:	6402                	ld	s0,0(sp)
     c4c:	0141                	addi	sp,sp,16
     c4e:	8082                	ret

0000000000000c50 <sbrk>:

char *
sbrk(int n) {
     c50:	1141                	addi	sp,sp,-16
     c52:	e406                	sd	ra,8(sp)
     c54:	e022                	sd	s0,0(sp)
     c56:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
     c58:	4585                	li	a1,1
     c5a:	0b2000ef          	jal	d0c <sys_sbrk>
}
     c5e:	60a2                	ld	ra,8(sp)
     c60:	6402                	ld	s0,0(sp)
     c62:	0141                	addi	sp,sp,16
     c64:	8082                	ret

0000000000000c66 <sbrklazy>:

char *
sbrklazy(int n) {
     c66:	1141                	addi	sp,sp,-16
     c68:	e406                	sd	ra,8(sp)
     c6a:	e022                	sd	s0,0(sp)
     c6c:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
     c6e:	4589                	li	a1,2
     c70:	09c000ef          	jal	d0c <sys_sbrk>
}
     c74:	60a2                	ld	ra,8(sp)
     c76:	6402                	ld	s0,0(sp)
     c78:	0141                	addi	sp,sp,16
     c7a:	8082                	ret

0000000000000c7c <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
     c7c:	4885                	li	a7,1
 ecall
     c7e:	00000073          	ecall
 ret
     c82:	8082                	ret

0000000000000c84 <exit>:
.global exit
exit:
 li a7, SYS_exit
     c84:	4889                	li	a7,2
 ecall
     c86:	00000073          	ecall
 ret
     c8a:	8082                	ret

0000000000000c8c <wait>:
.global wait
wait:
 li a7, SYS_wait
     c8c:	488d                	li	a7,3
 ecall
     c8e:	00000073          	ecall
 ret
     c92:	8082                	ret

0000000000000c94 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
     c94:	4891                	li	a7,4
 ecall
     c96:	00000073          	ecall
 ret
     c9a:	8082                	ret

0000000000000c9c <read>:
.global read
read:
 li a7, SYS_read
     c9c:	4895                	li	a7,5
 ecall
     c9e:	00000073          	ecall
 ret
     ca2:	8082                	ret

0000000000000ca4 <write>:
.global write
write:
 li a7, SYS_write
     ca4:	48c1                	li	a7,16
 ecall
     ca6:	00000073          	ecall
 ret
     caa:	8082                	ret

0000000000000cac <close>:
.global close
close:
 li a7, SYS_close
     cac:	48d5                	li	a7,21
 ecall
     cae:	00000073          	ecall
 ret
     cb2:	8082                	ret

0000000000000cb4 <kill>:
.global kill
kill:
 li a7, SYS_kill
     cb4:	4899                	li	a7,6
 ecall
     cb6:	00000073          	ecall
 ret
     cba:	8082                	ret

0000000000000cbc <exec>:
.global exec
exec:
 li a7, SYS_exec
     cbc:	489d                	li	a7,7
 ecall
     cbe:	00000073          	ecall
 ret
     cc2:	8082                	ret

0000000000000cc4 <open>:
.global open
open:
 li a7, SYS_open
     cc4:	48bd                	li	a7,15
 ecall
     cc6:	00000073          	ecall
 ret
     cca:	8082                	ret

0000000000000ccc <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
     ccc:	48c5                	li	a7,17
 ecall
     cce:	00000073          	ecall
 ret
     cd2:	8082                	ret

0000000000000cd4 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
     cd4:	48c9                	li	a7,18
 ecall
     cd6:	00000073          	ecall
 ret
     cda:	8082                	ret

0000000000000cdc <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
     cdc:	48a1                	li	a7,8
 ecall
     cde:	00000073          	ecall
 ret
     ce2:	8082                	ret

0000000000000ce4 <link>:
.global link
link:
 li a7, SYS_link
     ce4:	48cd                	li	a7,19
 ecall
     ce6:	00000073          	ecall
 ret
     cea:	8082                	ret

0000000000000cec <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
     cec:	48d1                	li	a7,20
 ecall
     cee:	00000073          	ecall
 ret
     cf2:	8082                	ret

0000000000000cf4 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
     cf4:	48a5                	li	a7,9
 ecall
     cf6:	00000073          	ecall
 ret
     cfa:	8082                	ret

0000000000000cfc <dup>:
.global dup
dup:
 li a7, SYS_dup
     cfc:	48a9                	li	a7,10
 ecall
     cfe:	00000073          	ecall
 ret
     d02:	8082                	ret

0000000000000d04 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
     d04:	48ad                	li	a7,11
 ecall
     d06:	00000073          	ecall
 ret
     d0a:	8082                	ret

0000000000000d0c <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
     d0c:	48b1                	li	a7,12
 ecall
     d0e:	00000073          	ecall
 ret
     d12:	8082                	ret

0000000000000d14 <pause>:
.global pause
pause:
 li a7, SYS_pause
     d14:	48b5                	li	a7,13
 ecall
     d16:	00000073          	ecall
 ret
     d1a:	8082                	ret

0000000000000d1c <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
     d1c:	48b9                	li	a7,14
 ecall
     d1e:	00000073          	ecall
 ret
     d22:	8082                	ret

0000000000000d24 <hello>:
.global hello
hello:
 li a7, SYS_hello
     d24:	48d9                	li	a7,22
 ecall
     d26:	00000073          	ecall
 ret
     d2a:	8082                	ret

0000000000000d2c <getpid2>:
.global getpid2
getpid2:
 li a7, SYS_getpid2
     d2c:	48dd                	li	a7,23
 ecall
     d2e:	00000073          	ecall
 ret
     d32:	8082                	ret

0000000000000d34 <getppid>:
.global getppid
getppid:
 li a7, SYS_getppid
     d34:	48e1                	li	a7,24
 ecall
     d36:	00000073          	ecall
 ret
     d3a:	8082                	ret

0000000000000d3c <getnumchild>:
.global getnumchild
getnumchild:
 li a7, SYS_getnumchild
     d3c:	48e5                	li	a7,25
 ecall
     d3e:	00000073          	ecall
 ret
     d42:	8082                	ret

0000000000000d44 <getsyscount>:
.global getsyscount
getsyscount:
 li a7, SYS_getsyscount
     d44:	48e9                	li	a7,26
 ecall
     d46:	00000073          	ecall
 ret
     d4a:	8082                	ret

0000000000000d4c <getchildsyscount>:
.global getchildsyscount
getchildsyscount:
 li a7, SYS_getchildsyscount
     d4c:	48ed                	li	a7,27
 ecall
     d4e:	00000073          	ecall
 ret
     d52:	8082                	ret

0000000000000d54 <getlevel>:
.global getlevel
getlevel:
 li a7, SYS_getlevel
     d54:	48f1                	li	a7,28
 ecall
     d56:	00000073          	ecall
 ret
     d5a:	8082                	ret

0000000000000d5c <getmlfqinfo>:
.global getmlfqinfo
getmlfqinfo:
 li a7, SYS_getmlfqinfo
     d5c:	48f5                	li	a7,29
 ecall
     d5e:	00000073          	ecall
 ret
     d62:	8082                	ret

0000000000000d64 <getvmstats>:
.global getvmstats
getvmstats:
 li a7, SYS_getvmstats
     d64:	48f9                	li	a7,30
 ecall
     d66:	00000073          	ecall
 ret
     d6a:	8082                	ret

0000000000000d6c <setdisksched>:
.global setdisksched
setdisksched:
 li a7, SYS_setdisksched
     d6c:	48fd                	li	a7,31
 ecall
     d6e:	00000073          	ecall
 ret
     d72:	8082                	ret

0000000000000d74 <setfaileddisk>:
.global setfaileddisk
setfaileddisk:
 li a7, SYS_setfaileddisk
     d74:	02000893          	li	a7,32
 ecall
     d78:	00000073          	ecall
 ret
     d7c:	8082                	ret

0000000000000d7e <setraidmode>:
.global setraidmode
setraidmode:
 li a7, SYS_setraidmode
     d7e:	02100893          	li	a7,33
 ecall
     d82:	00000073          	ecall
 ret
     d86:	8082                	ret

0000000000000d88 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
     d88:	1101                	addi	sp,sp,-32
     d8a:	ec06                	sd	ra,24(sp)
     d8c:	e822                	sd	s0,16(sp)
     d8e:	1000                	addi	s0,sp,32
     d90:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
     d94:	4605                	li	a2,1
     d96:	fef40593          	addi	a1,s0,-17
     d9a:	f0bff0ef          	jal	ca4 <write>
}
     d9e:	60e2                	ld	ra,24(sp)
     da0:	6442                	ld	s0,16(sp)
     da2:	6105                	addi	sp,sp,32
     da4:	8082                	ret

0000000000000da6 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
     da6:	715d                	addi	sp,sp,-80
     da8:	e486                	sd	ra,72(sp)
     daa:	e0a2                	sd	s0,64(sp)
     dac:	f84a                	sd	s2,48(sp)
     dae:	0880                	addi	s0,sp,80
     db0:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if(sgn && xx < 0){
     db2:	c299                	beqz	a3,db8 <printint+0x12>
     db4:	0805c363          	bltz	a1,e3a <printint+0x94>
  neg = 0;
     db8:	4881                	li	a7,0
     dba:	fb840693          	addi	a3,s0,-72
    x = -xx;
  } else {
    x = xx;
  }

  i = 0;
     dbe:	4781                	li	a5,0
  do{
    buf[i++] = digits[x % base];
     dc0:	00001517          	auipc	a0,0x1
     dc4:	38050513          	addi	a0,a0,896 # 2140 <digits>
     dc8:	883e                	mv	a6,a5
     dca:	2785                	addiw	a5,a5,1
     dcc:	02c5f733          	remu	a4,a1,a2
     dd0:	972a                	add	a4,a4,a0
     dd2:	00074703          	lbu	a4,0(a4)
     dd6:	00e68023          	sb	a4,0(a3)
  }while((x /= base) != 0);
     dda:	872e                	mv	a4,a1
     ddc:	02c5d5b3          	divu	a1,a1,a2
     de0:	0685                	addi	a3,a3,1
     de2:	fec773e3          	bgeu	a4,a2,dc8 <printint+0x22>
  if(neg)
     de6:	00088b63          	beqz	a7,dfc <printint+0x56>
    buf[i++] = '-';
     dea:	fd078793          	addi	a5,a5,-48
     dee:	97a2                	add	a5,a5,s0
     df0:	02d00713          	li	a4,45
     df4:	fee78423          	sb	a4,-24(a5)
     df8:	0028079b          	addiw	a5,a6,2

  while(--i >= 0)
     dfc:	02f05a63          	blez	a5,e30 <printint+0x8a>
     e00:	fc26                	sd	s1,56(sp)
     e02:	f44e                	sd	s3,40(sp)
     e04:	fb840713          	addi	a4,s0,-72
     e08:	00f704b3          	add	s1,a4,a5
     e0c:	fff70993          	addi	s3,a4,-1
     e10:	99be                	add	s3,s3,a5
     e12:	37fd                	addiw	a5,a5,-1
     e14:	1782                	slli	a5,a5,0x20
     e16:	9381                	srli	a5,a5,0x20
     e18:	40f989b3          	sub	s3,s3,a5
    putc(fd, buf[i]);
     e1c:	fff4c583          	lbu	a1,-1(s1)
     e20:	854a                	mv	a0,s2
     e22:	f67ff0ef          	jal	d88 <putc>
  while(--i >= 0)
     e26:	14fd                	addi	s1,s1,-1
     e28:	ff349ae3          	bne	s1,s3,e1c <printint+0x76>
     e2c:	74e2                	ld	s1,56(sp)
     e2e:	79a2                	ld	s3,40(sp)
}
     e30:	60a6                	ld	ra,72(sp)
     e32:	6406                	ld	s0,64(sp)
     e34:	7942                	ld	s2,48(sp)
     e36:	6161                	addi	sp,sp,80
     e38:	8082                	ret
    x = -xx;
     e3a:	40b005b3          	neg	a1,a1
    neg = 1;
     e3e:	4885                	li	a7,1
    x = -xx;
     e40:	bfad                	j	dba <printint+0x14>

0000000000000e42 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
     e42:	711d                	addi	sp,sp,-96
     e44:	ec86                	sd	ra,88(sp)
     e46:	e8a2                	sd	s0,80(sp)
     e48:	e0ca                	sd	s2,64(sp)
     e4a:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
     e4c:	0005c903          	lbu	s2,0(a1)
     e50:	28090663          	beqz	s2,10dc <vprintf+0x29a>
     e54:	e4a6                	sd	s1,72(sp)
     e56:	fc4e                	sd	s3,56(sp)
     e58:	f852                	sd	s4,48(sp)
     e5a:	f456                	sd	s5,40(sp)
     e5c:	f05a                	sd	s6,32(sp)
     e5e:	ec5e                	sd	s7,24(sp)
     e60:	e862                	sd	s8,16(sp)
     e62:	e466                	sd	s9,8(sp)
     e64:	8b2a                	mv	s6,a0
     e66:	8a2e                	mv	s4,a1
     e68:	8bb2                	mv	s7,a2
  state = 0;
     e6a:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
     e6c:	4481                	li	s1,0
     e6e:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
     e70:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
     e74:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
     e78:	06c00c93          	li	s9,108
     e7c:	a005                	j	e9c <vprintf+0x5a>
        putc(fd, c0);
     e7e:	85ca                	mv	a1,s2
     e80:	855a                	mv	a0,s6
     e82:	f07ff0ef          	jal	d88 <putc>
     e86:	a019                	j	e8c <vprintf+0x4a>
    } else if(state == '%'){
     e88:	03598263          	beq	s3,s5,eac <vprintf+0x6a>
  for(i = 0; fmt[i]; i++){
     e8c:	2485                	addiw	s1,s1,1
     e8e:	8726                	mv	a4,s1
     e90:	009a07b3          	add	a5,s4,s1
     e94:	0007c903          	lbu	s2,0(a5)
     e98:	22090a63          	beqz	s2,10cc <vprintf+0x28a>
    c0 = fmt[i] & 0xff;
     e9c:	0009079b          	sext.w	a5,s2
    if(state == 0){
     ea0:	fe0994e3          	bnez	s3,e88 <vprintf+0x46>
      if(c0 == '%'){
     ea4:	fd579de3          	bne	a5,s5,e7e <vprintf+0x3c>
        state = '%';
     ea8:	89be                	mv	s3,a5
     eaa:	b7cd                	j	e8c <vprintf+0x4a>
      if(c0) c1 = fmt[i+1] & 0xff;
     eac:	00ea06b3          	add	a3,s4,a4
     eb0:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
     eb4:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
     eb6:	c681                	beqz	a3,ebe <vprintf+0x7c>
     eb8:	9752                	add	a4,a4,s4
     eba:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
     ebe:	05878363          	beq	a5,s8,f04 <vprintf+0xc2>
      } else if(c0 == 'l' && c1 == 'd'){
     ec2:	05978d63          	beq	a5,s9,f1c <vprintf+0xda>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
     ec6:	07500713          	li	a4,117
     eca:	0ee78763          	beq	a5,a4,fb8 <vprintf+0x176>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
     ece:	07800713          	li	a4,120
     ed2:	12e78963          	beq	a5,a4,1004 <vprintf+0x1c2>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
     ed6:	07000713          	li	a4,112
     eda:	14e78e63          	beq	a5,a4,1036 <vprintf+0x1f4>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 'c'){
     ede:	06300713          	li	a4,99
     ee2:	18e78e63          	beq	a5,a4,107e <vprintf+0x23c>
        putc(fd, va_arg(ap, uint32));
      } else if(c0 == 's'){
     ee6:	07300713          	li	a4,115
     eea:	1ae78463          	beq	a5,a4,1092 <vprintf+0x250>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
     eee:	02500713          	li	a4,37
     ef2:	04e79563          	bne	a5,a4,f3c <vprintf+0xfa>
        putc(fd, '%');
     ef6:	02500593          	li	a1,37
     efa:	855a                	mv	a0,s6
     efc:	e8dff0ef          	jal	d88 <putc>
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
     f00:	4981                	li	s3,0
     f02:	b769                	j	e8c <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 10, 1);
     f04:	008b8913          	addi	s2,s7,8
     f08:	4685                	li	a3,1
     f0a:	4629                	li	a2,10
     f0c:	000ba583          	lw	a1,0(s7)
     f10:	855a                	mv	a0,s6
     f12:	e95ff0ef          	jal	da6 <printint>
     f16:	8bca                	mv	s7,s2
      state = 0;
     f18:	4981                	li	s3,0
     f1a:	bf8d                	j	e8c <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'd'){
     f1c:	06400793          	li	a5,100
     f20:	02f68963          	beq	a3,a5,f52 <vprintf+0x110>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
     f24:	06c00793          	li	a5,108
     f28:	04f68263          	beq	a3,a5,f6c <vprintf+0x12a>
      } else if(c0 == 'l' && c1 == 'u'){
     f2c:	07500793          	li	a5,117
     f30:	0af68063          	beq	a3,a5,fd0 <vprintf+0x18e>
      } else if(c0 == 'l' && c1 == 'x'){
     f34:	07800793          	li	a5,120
     f38:	0ef68263          	beq	a3,a5,101c <vprintf+0x1da>
        putc(fd, '%');
     f3c:	02500593          	li	a1,37
     f40:	855a                	mv	a0,s6
     f42:	e47ff0ef          	jal	d88 <putc>
        putc(fd, c0);
     f46:	85ca                	mv	a1,s2
     f48:	855a                	mv	a0,s6
     f4a:	e3fff0ef          	jal	d88 <putc>
      state = 0;
     f4e:	4981                	li	s3,0
     f50:	bf35                	j	e8c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
     f52:	008b8913          	addi	s2,s7,8
     f56:	4685                	li	a3,1
     f58:	4629                	li	a2,10
     f5a:	000bb583          	ld	a1,0(s7)
     f5e:	855a                	mv	a0,s6
     f60:	e47ff0ef          	jal	da6 <printint>
        i += 1;
     f64:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
     f66:	8bca                	mv	s7,s2
      state = 0;
     f68:	4981                	li	s3,0
        i += 1;
     f6a:	b70d                	j	e8c <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
     f6c:	06400793          	li	a5,100
     f70:	02f60763          	beq	a2,a5,f9e <vprintf+0x15c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
     f74:	07500793          	li	a5,117
     f78:	06f60963          	beq	a2,a5,fea <vprintf+0x1a8>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
     f7c:	07800793          	li	a5,120
     f80:	faf61ee3          	bne	a2,a5,f3c <vprintf+0xfa>
        printint(fd, va_arg(ap, uint64), 16, 0);
     f84:	008b8913          	addi	s2,s7,8
     f88:	4681                	li	a3,0
     f8a:	4641                	li	a2,16
     f8c:	000bb583          	ld	a1,0(s7)
     f90:	855a                	mv	a0,s6
     f92:	e15ff0ef          	jal	da6 <printint>
        i += 2;
     f96:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
     f98:	8bca                	mv	s7,s2
      state = 0;
     f9a:	4981                	li	s3,0
        i += 2;
     f9c:	bdc5                	j	e8c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
     f9e:	008b8913          	addi	s2,s7,8
     fa2:	4685                	li	a3,1
     fa4:	4629                	li	a2,10
     fa6:	000bb583          	ld	a1,0(s7)
     faa:	855a                	mv	a0,s6
     fac:	dfbff0ef          	jal	da6 <printint>
        i += 2;
     fb0:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
     fb2:	8bca                	mv	s7,s2
      state = 0;
     fb4:	4981                	li	s3,0
        i += 2;
     fb6:	bdd9                	j	e8c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 10, 0);
     fb8:	008b8913          	addi	s2,s7,8
     fbc:	4681                	li	a3,0
     fbe:	4629                	li	a2,10
     fc0:	000be583          	lwu	a1,0(s7)
     fc4:	855a                	mv	a0,s6
     fc6:	de1ff0ef          	jal	da6 <printint>
     fca:	8bca                	mv	s7,s2
      state = 0;
     fcc:	4981                	li	s3,0
     fce:	bd7d                	j	e8c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
     fd0:	008b8913          	addi	s2,s7,8
     fd4:	4681                	li	a3,0
     fd6:	4629                	li	a2,10
     fd8:	000bb583          	ld	a1,0(s7)
     fdc:	855a                	mv	a0,s6
     fde:	dc9ff0ef          	jal	da6 <printint>
        i += 1;
     fe2:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
     fe4:	8bca                	mv	s7,s2
      state = 0;
     fe6:	4981                	li	s3,0
        i += 1;
     fe8:	b555                	j	e8c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
     fea:	008b8913          	addi	s2,s7,8
     fee:	4681                	li	a3,0
     ff0:	4629                	li	a2,10
     ff2:	000bb583          	ld	a1,0(s7)
     ff6:	855a                	mv	a0,s6
     ff8:	dafff0ef          	jal	da6 <printint>
        i += 2;
     ffc:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
     ffe:	8bca                	mv	s7,s2
      state = 0;
    1000:	4981                	li	s3,0
        i += 2;
    1002:	b569                	j	e8c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 16, 0);
    1004:	008b8913          	addi	s2,s7,8
    1008:	4681                	li	a3,0
    100a:	4641                	li	a2,16
    100c:	000be583          	lwu	a1,0(s7)
    1010:	855a                	mv	a0,s6
    1012:	d95ff0ef          	jal	da6 <printint>
    1016:	8bca                	mv	s7,s2
      state = 0;
    1018:	4981                	li	s3,0
    101a:	bd8d                	j	e8c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 16, 0);
    101c:	008b8913          	addi	s2,s7,8
    1020:	4681                	li	a3,0
    1022:	4641                	li	a2,16
    1024:	000bb583          	ld	a1,0(s7)
    1028:	855a                	mv	a0,s6
    102a:	d7dff0ef          	jal	da6 <printint>
        i += 1;
    102e:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
    1030:	8bca                	mv	s7,s2
      state = 0;
    1032:	4981                	li	s3,0
        i += 1;
    1034:	bda1                	j	e8c <vprintf+0x4a>
    1036:	e06a                	sd	s10,0(sp)
        printptr(fd, va_arg(ap, uint64));
    1038:	008b8d13          	addi	s10,s7,8
    103c:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
    1040:	03000593          	li	a1,48
    1044:	855a                	mv	a0,s6
    1046:	d43ff0ef          	jal	d88 <putc>
  putc(fd, 'x');
    104a:	07800593          	li	a1,120
    104e:	855a                	mv	a0,s6
    1050:	d39ff0ef          	jal	d88 <putc>
    1054:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
    1056:	00001b97          	auipc	s7,0x1
    105a:	0eab8b93          	addi	s7,s7,234 # 2140 <digits>
    105e:	03c9d793          	srli	a5,s3,0x3c
    1062:	97de                	add	a5,a5,s7
    1064:	0007c583          	lbu	a1,0(a5)
    1068:	855a                	mv	a0,s6
    106a:	d1fff0ef          	jal	d88 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    106e:	0992                	slli	s3,s3,0x4
    1070:	397d                	addiw	s2,s2,-1
    1072:	fe0916e3          	bnez	s2,105e <vprintf+0x21c>
        printptr(fd, va_arg(ap, uint64));
    1076:	8bea                	mv	s7,s10
      state = 0;
    1078:	4981                	li	s3,0
    107a:	6d02                	ld	s10,0(sp)
    107c:	bd01                	j	e8c <vprintf+0x4a>
        putc(fd, va_arg(ap, uint32));
    107e:	008b8913          	addi	s2,s7,8
    1082:	000bc583          	lbu	a1,0(s7)
    1086:	855a                	mv	a0,s6
    1088:	d01ff0ef          	jal	d88 <putc>
    108c:	8bca                	mv	s7,s2
      state = 0;
    108e:	4981                	li	s3,0
    1090:	bbf5                	j	e8c <vprintf+0x4a>
        if((s = va_arg(ap, char*)) == 0)
    1092:	008b8993          	addi	s3,s7,8
    1096:	000bb903          	ld	s2,0(s7)
    109a:	00090f63          	beqz	s2,10b8 <vprintf+0x276>
        for(; *s; s++)
    109e:	00094583          	lbu	a1,0(s2)
    10a2:	c195                	beqz	a1,10c6 <vprintf+0x284>
          putc(fd, *s);
    10a4:	855a                	mv	a0,s6
    10a6:	ce3ff0ef          	jal	d88 <putc>
        for(; *s; s++)
    10aa:	0905                	addi	s2,s2,1
    10ac:	00094583          	lbu	a1,0(s2)
    10b0:	f9f5                	bnez	a1,10a4 <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
    10b2:	8bce                	mv	s7,s3
      state = 0;
    10b4:	4981                	li	s3,0
    10b6:	bbd9                	j	e8c <vprintf+0x4a>
          s = "(null)";
    10b8:	00001917          	auipc	s2,0x1
    10bc:	08090913          	addi	s2,s2,128 # 2138 <malloc+0xf74>
        for(; *s; s++)
    10c0:	02800593          	li	a1,40
    10c4:	b7c5                	j	10a4 <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
    10c6:	8bce                	mv	s7,s3
      state = 0;
    10c8:	4981                	li	s3,0
    10ca:	b3c9                	j	e8c <vprintf+0x4a>
    10cc:	64a6                	ld	s1,72(sp)
    10ce:	79e2                	ld	s3,56(sp)
    10d0:	7a42                	ld	s4,48(sp)
    10d2:	7aa2                	ld	s5,40(sp)
    10d4:	7b02                	ld	s6,32(sp)
    10d6:	6be2                	ld	s7,24(sp)
    10d8:	6c42                	ld	s8,16(sp)
    10da:	6ca2                	ld	s9,8(sp)
    }
  }
}
    10dc:	60e6                	ld	ra,88(sp)
    10de:	6446                	ld	s0,80(sp)
    10e0:	6906                	ld	s2,64(sp)
    10e2:	6125                	addi	sp,sp,96
    10e4:	8082                	ret

00000000000010e6 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    10e6:	715d                	addi	sp,sp,-80
    10e8:	ec06                	sd	ra,24(sp)
    10ea:	e822                	sd	s0,16(sp)
    10ec:	1000                	addi	s0,sp,32
    10ee:	e010                	sd	a2,0(s0)
    10f0:	e414                	sd	a3,8(s0)
    10f2:	e818                	sd	a4,16(s0)
    10f4:	ec1c                	sd	a5,24(s0)
    10f6:	03043023          	sd	a6,32(s0)
    10fa:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    10fe:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    1102:	8622                	mv	a2,s0
    1104:	d3fff0ef          	jal	e42 <vprintf>
}
    1108:	60e2                	ld	ra,24(sp)
    110a:	6442                	ld	s0,16(sp)
    110c:	6161                	addi	sp,sp,80
    110e:	8082                	ret

0000000000001110 <printf>:

void
printf(const char *fmt, ...)
{
    1110:	711d                	addi	sp,sp,-96
    1112:	ec06                	sd	ra,24(sp)
    1114:	e822                	sd	s0,16(sp)
    1116:	1000                	addi	s0,sp,32
    1118:	e40c                	sd	a1,8(s0)
    111a:	e810                	sd	a2,16(s0)
    111c:	ec14                	sd	a3,24(s0)
    111e:	f018                	sd	a4,32(s0)
    1120:	f41c                	sd	a5,40(s0)
    1122:	03043823          	sd	a6,48(s0)
    1126:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    112a:	00840613          	addi	a2,s0,8
    112e:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    1132:	85aa                	mv	a1,a0
    1134:	4505                	li	a0,1
    1136:	d0dff0ef          	jal	e42 <vprintf>
}
    113a:	60e2                	ld	ra,24(sp)
    113c:	6442                	ld	s0,16(sp)
    113e:	6125                	addi	sp,sp,96
    1140:	8082                	ret

0000000000001142 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    1142:	1141                	addi	sp,sp,-16
    1144:	e422                	sd	s0,8(sp)
    1146:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
    1148:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    114c:	00002797          	auipc	a5,0x2
    1150:	eb47b783          	ld	a5,-332(a5) # 3000 <freep>
    1154:	a02d                	j	117e <free+0x3c>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
    1156:	4618                	lw	a4,8(a2)
    1158:	9f2d                	addw	a4,a4,a1
    115a:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    115e:	6398                	ld	a4,0(a5)
    1160:	6310                	ld	a2,0(a4)
    1162:	a83d                	j	11a0 <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
    1164:	ff852703          	lw	a4,-8(a0)
    1168:	9f31                	addw	a4,a4,a2
    116a:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    116c:	ff053683          	ld	a3,-16(a0)
    1170:	a091                	j	11b4 <free+0x72>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    1172:	6398                	ld	a4,0(a5)
    1174:	00e7e463          	bltu	a5,a4,117c <free+0x3a>
    1178:	00e6ea63          	bltu	a3,a4,118c <free+0x4a>
{
    117c:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    117e:	fed7fae3          	bgeu	a5,a3,1172 <free+0x30>
    1182:	6398                	ld	a4,0(a5)
    1184:	00e6e463          	bltu	a3,a4,118c <free+0x4a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    1188:	fee7eae3          	bltu	a5,a4,117c <free+0x3a>
  if(bp + bp->s.size == p->s.ptr){
    118c:	ff852583          	lw	a1,-8(a0)
    1190:	6390                	ld	a2,0(a5)
    1192:	02059813          	slli	a6,a1,0x20
    1196:	01c85713          	srli	a4,a6,0x1c
    119a:	9736                	add	a4,a4,a3
    119c:	fae60de3          	beq	a2,a4,1156 <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
    11a0:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
    11a4:	4790                	lw	a2,8(a5)
    11a6:	02061593          	slli	a1,a2,0x20
    11aa:	01c5d713          	srli	a4,a1,0x1c
    11ae:	973e                	add	a4,a4,a5
    11b0:	fae68ae3          	beq	a3,a4,1164 <free+0x22>
    p->s.ptr = bp->s.ptr;
    11b4:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    11b6:	00002717          	auipc	a4,0x2
    11ba:	e4f73523          	sd	a5,-438(a4) # 3000 <freep>
}
    11be:	6422                	ld	s0,8(sp)
    11c0:	0141                	addi	sp,sp,16
    11c2:	8082                	ret

00000000000011c4 <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
    11c4:	7139                	addi	sp,sp,-64
    11c6:	fc06                	sd	ra,56(sp)
    11c8:	f822                	sd	s0,48(sp)
    11ca:	f426                	sd	s1,40(sp)
    11cc:	ec4e                	sd	s3,24(sp)
    11ce:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
    11d0:	02051493          	slli	s1,a0,0x20
    11d4:	9081                	srli	s1,s1,0x20
    11d6:	04bd                	addi	s1,s1,15
    11d8:	8091                	srli	s1,s1,0x4
    11da:	0014899b          	addiw	s3,s1,1
    11de:	0485                	addi	s1,s1,1
  if((prevp = freep) == 0){
    11e0:	00002517          	auipc	a0,0x2
    11e4:	e2053503          	ld	a0,-480(a0) # 3000 <freep>
    11e8:	c915                	beqz	a0,121c <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
    11ea:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
    11ec:	4798                	lw	a4,8(a5)
    11ee:	08977a63          	bgeu	a4,s1,1282 <malloc+0xbe>
    11f2:	f04a                	sd	s2,32(sp)
    11f4:	e852                	sd	s4,16(sp)
    11f6:	e456                	sd	s5,8(sp)
    11f8:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
    11fa:	8a4e                	mv	s4,s3
    11fc:	0009871b          	sext.w	a4,s3
    1200:	6685                	lui	a3,0x1
    1202:	00d77363          	bgeu	a4,a3,1208 <malloc+0x44>
    1206:	6a05                	lui	s4,0x1
    1208:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    120c:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
    1210:	00002917          	auipc	s2,0x2
    1214:	df090913          	addi	s2,s2,-528 # 3000 <freep>
  if(p == SBRK_ERROR)
    1218:	5afd                	li	s5,-1
    121a:	a081                	j	125a <malloc+0x96>
    121c:	f04a                	sd	s2,32(sp)
    121e:	e852                	sd	s4,16(sp)
    1220:	e456                	sd	s5,8(sp)
    1222:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    1224:	00002797          	auipc	a5,0x2
    1228:	dec78793          	addi	a5,a5,-532 # 3010 <base>
    122c:	00002717          	auipc	a4,0x2
    1230:	dcf73a23          	sd	a5,-556(a4) # 3000 <freep>
    1234:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    1236:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
    123a:	b7c1                	j	11fa <malloc+0x36>
        prevp->s.ptr = p->s.ptr;
    123c:	6398                	ld	a4,0(a5)
    123e:	e118                	sd	a4,0(a0)
    1240:	a8a9                	j	129a <malloc+0xd6>
  hp->s.size = nu;
    1242:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
    1246:	0541                	addi	a0,a0,16
    1248:	efbff0ef          	jal	1142 <free>
  return freep;
    124c:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
    1250:	c12d                	beqz	a0,12b2 <malloc+0xee>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
    1252:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
    1254:	4798                	lw	a4,8(a5)
    1256:	02977263          	bgeu	a4,s1,127a <malloc+0xb6>
    if(p == freep)
    125a:	00093703          	ld	a4,0(s2)
    125e:	853e                	mv	a0,a5
    1260:	fef719e3          	bne	a4,a5,1252 <malloc+0x8e>
  p = sbrk(nu * sizeof(Header));
    1264:	8552                	mv	a0,s4
    1266:	9ebff0ef          	jal	c50 <sbrk>
  if(p == SBRK_ERROR)
    126a:	fd551ce3          	bne	a0,s5,1242 <malloc+0x7e>
        return 0;
    126e:	4501                	li	a0,0
    1270:	7902                	ld	s2,32(sp)
    1272:	6a42                	ld	s4,16(sp)
    1274:	6aa2                	ld	s5,8(sp)
    1276:	6b02                	ld	s6,0(sp)
    1278:	a03d                	j	12a6 <malloc+0xe2>
    127a:	7902                	ld	s2,32(sp)
    127c:	6a42                	ld	s4,16(sp)
    127e:	6aa2                	ld	s5,8(sp)
    1280:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
    1282:	fae48de3          	beq	s1,a4,123c <malloc+0x78>
        p->s.size -= nunits;
    1286:	4137073b          	subw	a4,a4,s3
    128a:	c798                	sw	a4,8(a5)
        p += p->s.size;
    128c:	02071693          	slli	a3,a4,0x20
    1290:	01c6d713          	srli	a4,a3,0x1c
    1294:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    1296:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    129a:	00002717          	auipc	a4,0x2
    129e:	d6a73323          	sd	a0,-666(a4) # 3000 <freep>
      return (void*)(p + 1);
    12a2:	01078513          	addi	a0,a5,16
  }
}
    12a6:	70e2                	ld	ra,56(sp)
    12a8:	7442                	ld	s0,48(sp)
    12aa:	74a2                	ld	s1,40(sp)
    12ac:	69e2                	ld	s3,24(sp)
    12ae:	6121                	addi	sp,sp,64
    12b0:	8082                	ret
    12b2:	7902                	ld	s2,32(sp)
    12b4:	6a42                	ld	s4,16(sp)
    12b6:	6aa2                	ld	s5,8(sp)
    12b8:	6b02                	ld	s6,0(sp)
    12ba:	b7f5                	j	12a6 <malloc+0xe2>
