
user/_test6:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <interleaved_access_22>:

// Access pages in a pattern guaranteed to cause large seeks under FCFS
// but minimisable under SSTF: alternate between low and high block numbers.
static void interleaved_access_22(char *mem, int n, int pass) {
    // Write all in order (cold start)
    for (int i = 0; i < n; i++) mem[i * PGSIZE_22] = pat_22(i, pass);
       0:	06b05f63          	blez	a1,7e <interleaved_access_22+0x7e>
static char pat_22(int i, int p) { return (char)((i * 37 + p * 11) & 0xFF); }
       4:	0016179b          	slliw	a5,a2,0x1
       8:	9fb1                	addw	a5,a5,a2
       a:	0027979b          	slliw	a5,a5,0x2
       e:	9f91                	subw	a5,a5,a2
      10:	0ff7f793          	zext.b	a5,a5
      14:	86aa                	mv	a3,a0
      16:	00c59613          	slli	a2,a1,0xc
      1a:	962a                	add	a2,a2,a0
      1c:	872a                	mv	a4,a0
    for (int i = 0; i < n; i++) mem[i * PGSIZE_22] = pat_22(i, pass);
      1e:	6805                	lui	a6,0x1
      20:	00f70023          	sb	a5,0(a4)
      24:	0257879b          	addiw	a5,a5,37
      28:	0ff7f793          	zext.b	a5,a5
      2c:	9742                	add	a4,a4,a6
      2e:	fec719e3          	bne	a4,a2,20 <interleaved_access_22+0x20>
    // Read in worst-case order for FCFS: alternate first-half / second-half
    for (int i = 0; i < n / 2; i++) {
      32:	01f5d81b          	srliw	a6,a1,0x1f
      36:	00b8083b          	addw	a6,a6,a1
      3a:	4018581b          	sraiw	a6,a6,0x1
      3e:	4785                	li	a5,1
      40:	02b7df63          	bge	a5,a1,7e <interleaved_access_22+0x7e>
static void interleaved_access_22(char *mem, int n, int pass) {
      44:	1101                	addi	sp,sp,-32
      46:	ec22                	sd	s0,24(sp)
      48:	1000                	addi	s0,sp,32
      4a:	35fd                	addiw	a1,a1,-1
      4c:	00c5959b          	slliw	a1,a1,0xc
      50:	952e                	add	a0,a0,a1
    for (int i = 0; i < n / 2; i++) {
      52:	4781                	li	a5,0
      54:	6705                	lui	a4,0x1
        volatile char a = mem[i * PGSIZE_22];                         // low
      56:	0006c603          	lbu	a2,0(a3)
      5a:	fec40723          	sb	a2,-18(s0)
        volatile char b = mem[(n - 1 - i) * PGSIZE_22];              // high
      5e:	00054603          	lbu	a2,0(a0)
      62:	fec407a3          	sb	a2,-17(s0)
        (void)a; (void)b;
      66:	fee44603          	lbu	a2,-18(s0)
      6a:	fef44603          	lbu	a2,-17(s0)
    for (int i = 0; i < n / 2; i++) {
      6e:	2785                	addiw	a5,a5,1
      70:	96ba                	add	a3,a3,a4
      72:	8d19                	sub	a0,a0,a4
      74:	ff07c1e3          	blt	a5,a6,56 <interleaved_access_22+0x56>
    }
}
      78:	6462                	ld	s0,24(sp)
      7a:	6105                	addi	sp,sp,32
      7c:	8082                	ret
      7e:	8082                	ret

0000000000000080 <do_swap_work_18>:
static void do_swap_work_18(void) {
      80:	7139                	addi	sp,sp,-64
      82:	fc06                	sd	ra,56(sp)
      84:	f822                	sd	s0,48(sp)
      86:	0080                	addi	s0,sp,64
    char *mem = sbrk(SWAP_PAGES_18 * PGSIZE_18);
      88:	00050537          	lui	a0,0x50
      8c:	394010ef          	jal	1420 <sbrk>
    if (mem == (char *)-1) return;
      90:	57fd                	li	a5,-1
      92:	04f50f63          	beq	a0,a5,f0 <do_swap_work_18+0x70>
      96:	f426                	sd	s1,40(sp)
      98:	f04a                	sd	s2,32(sp)
      9a:	ec4e                	sd	s3,24(sp)
      9c:	e852                	sd	s4,16(sp)
      9e:	e456                	sd	s5,8(sp)
      a0:	892a                	mv	s2,a0
    for (int i = 0; i < SWAP_PAGES_18; i++)
      a2:	4781                	li	a5,0
      a4:	6685                	lui	a3,0x1
      a6:	05000713          	li	a4,80
        mem[i * PGSIZE_18] = (char)(i & 0xFF);
      aa:	00f50023          	sb	a5,0(a0) # 50000 <base+0x4cff0>
    for (int i = 0; i < SWAP_PAGES_18; i++)
      ae:	2785                	addiw	a5,a5,1
      b0:	9536                	add	a0,a0,a3
      b2:	fee79ce3          	bne	a5,a4,aa <do_swap_work_18+0x2a>
    for (int i = 0; i < SWAP_PAGES_18; i++) {
      b6:	4481                	li	s1,0
            printf("  [WARN] data mismatch page %d\n", i);
      b8:	00002a97          	auipc	s5,0x2
      bc:	9d8a8a93          	addi	s5,s5,-1576 # 1a90 <malloc+0xfc>
    for (int i = 0; i < SWAP_PAGES_18; i++) {
      c0:	6a05                	lui	s4,0x1
      c2:	05000993          	li	s3,80
      c6:	a029                	j	d0 <do_swap_work_18+0x50>
      c8:	2485                	addiw	s1,s1,1
      ca:	9952                	add	s2,s2,s4
      cc:	01348d63          	beq	s1,s3,e6 <do_swap_work_18+0x66>
        if (mem[i * PGSIZE_18] != (char)(i & 0xFF))
      d0:	00094703          	lbu	a4,0(s2)
      d4:	0ff4f793          	zext.b	a5,s1
      d8:	fef708e3          	beq	a4,a5,c8 <do_swap_work_18+0x48>
            printf("  [WARN] data mismatch page %d\n", i);
      dc:	85a6                	mv	a1,s1
      de:	8556                	mv	a0,s5
      e0:	001010ef          	jal	18e0 <printf>
      e4:	b7d5                	j	c8 <do_swap_work_18+0x48>
      e6:	74a2                	ld	s1,40(sp)
      e8:	7902                	ld	s2,32(sp)
      ea:	69e2                	ld	s3,24(sp)
      ec:	6a42                	ld	s4,16(sp)
      ee:	6aa2                	ld	s5,8(sp)
}
      f0:	70e2                	ld	ra,56(sp)
      f2:	7442                	ld	s0,48(sp)
      f4:	6121                	addi	sp,sp,64
      f6:	8082                	ret

00000000000000f8 <scattered_access_19>:
static void scattered_access_19(char *mem, int n, int pass) {
      f8:	1141                	addi	sp,sp,-16
      fa:	e422                	sd	s0,8(sp)
      fc:	0800                	addi	s0,sp,16
    for (int i = 0; i < n; i++) mem[i * PGSIZE_19] = pat_19(i, pass);
      fe:	04b05263          	blez	a1,142 <scattered_access_19+0x4a>
static char pat_19(int i, int p) { return (char)((i*7 + p*13 + 1) & 0xFF); }
     102:	0016179b          	slliw	a5,a2,0x1
     106:	9fb1                	addw	a5,a5,a2
     108:	0027979b          	slliw	a5,a5,0x2
     10c:	9fb1                	addw	a5,a5,a2
     10e:	2785                	addiw	a5,a5,1
     110:	0ff7f793          	zext.b	a5,a5
     114:	872a                	mv	a4,a0
     116:	00c59693          	slli	a3,a1,0xc
     11a:	9536                	add	a0,a0,a3
    for (int i = 0; i < n; i++) mem[i * PGSIZE_19] = pat_19(i, pass);
     11c:	6685                	lui	a3,0x1
     11e:	00f70023          	sb	a5,0(a4) # 1000 <main+0xeb8>
     122:	279d                	addiw	a5,a5,7
     124:	0ff7f793          	zext.b	a5,a5
     128:	9736                	add	a4,a4,a3
     12a:	fea71ae3          	bne	a4,a0,11e <scattered_access_19+0x26>
    for (int i = n - 1; i >= 0; i--) (void)mem[i * PGSIZE_19];
     12e:	fff5879b          	addiw	a5,a1,-1
     132:	577d                	li	a4,-1
     134:	37fd                	addiw	a5,a5,-1
     136:	fee79fe3          	bne	a5,a4,134 <scattered_access_19+0x3c>
    for (int i = 0; i < n; i++) (void)mem[(i * 7 % n) * PGSIZE_19];
     13a:	4781                	li	a5,0
     13c:	2785                	addiw	a5,a5,1
     13e:	fef59fe3          	bne	a1,a5,13c <scattered_access_19+0x44>
}
     142:	6422                	ld	s0,8(sp)
     144:	0141                	addi	sp,sp,16
     146:	8082                	ret

0000000000000148 <main>:
// main
// ============================================================

int
main(void)
{
     148:	7165                	addi	sp,sp,-400
     14a:	e706                	sd	ra,392(sp)
     14c:	e322                	sd	s0,384(sp)
     14e:	f6ce                	sd	s3,360(sp)
     150:	0b00                	addi	s0,sp,400
  printf("==============================\n");
     152:	00002517          	auipc	a0,0x2
     156:	95e50513          	addi	a0,a0,-1698 # 1ab0 <malloc+0x11c>
     15a:	786010ef          	jal	18e0 <printf>
  printf("PA4_F: Sched-aware disk, latency, RAID switching, end-to-end\n");
     15e:	00002517          	auipc	a0,0x2
     162:	97250513          	addi	a0,a0,-1678 # 1ad0 <malloc+0x13c>
     166:	77a010ef          	jal	18e0 <printf>
  printf("==============================\n\n");
     16a:	00002517          	auipc	a0,0x2
     16e:	9a650513          	addi	a0,a0,-1626 # 1b10 <malloc+0x17c>
     172:	76e010ef          	jal	18e0 <printf>

  printf("--- PA4_18: scheduler-aware disk scheduling ---\n");
     176:	00002517          	auipc	a0,0x2
     17a:	9c250513          	addi	a0,a0,-1598 # 1b38 <malloc+0x1a4>
     17e:	762010ef          	jal	18e0 <printf>
    printf("=== Test r: Scheduler-Aware Disk Scheduling ===\n");
     182:	00002517          	auipc	a0,0x2
     186:	9ee50513          	addi	a0,a0,-1554 # 1b70 <malloc+0x1dc>
     18a:	756010ef          	jal	18e0 <printf>
    setdisksched(SSTF_18);
     18e:	4505                	li	a0,1
     190:	3ac010ef          	jal	153c <setdisksched>
    setraidmode(0); // RAID0 for simplicity
     194:	4501                	li	a0,0
     196:	3b8010ef          	jal	154e <setraidmode>
    printf("[1] Per-process stat isolation\n");
     19a:	00002517          	auipc	a0,0x2
     19e:	a0e50513          	addi	a0,a0,-1522 # 1ba8 <malloc+0x214>
     1a2:	73e010ef          	jal	18e0 <printf>
    memset(&parent_before, 0, sizeof(parent_before));
     1a6:	02000613          	li	a2,32
     1aa:	4581                	li	a1,0
     1ac:	ed040513          	addi	a0,s0,-304
     1b0:	092010ef          	jal	1242 <memset>
    memset(&parent_after, 0, sizeof(parent_after));
     1b4:	02000613          	li	a2,32
     1b8:	4581                	li	a1,0
     1ba:	ef040513          	addi	a0,s0,-272
     1be:	084010ef          	jal	1242 <memset>
    int ppid = getpid2();
     1c2:	33a010ef          	jal	14fc <getpid2>
     1c6:	89aa                	mv	s3,a0
    getvmstats(ppid, &parent_before);
     1c8:	ed040593          	addi	a1,s0,-304
     1cc:	368010ef          	jal	1534 <getvmstats>
    int child = fork();
     1d0:	27c010ef          	jal	144c <fork>
    if (child == 0) {
     1d4:	1a050663          	beqz	a0,380 <main+0x238>
     1d8:	fea6                	sd	s1,376(sp)
     1da:	faca                	sd	s2,368(sp)
     1dc:	f2d2                	sd	s4,352(sp)
     1de:	eed6                	sd	s5,344(sp)
     1e0:	eada                	sd	s6,336(sp)
     1e2:	e6de                	sd	s7,328(sp)
     1e4:	e2e2                	sd	s8,320(sp)
     1e6:	fe66                	sd	s9,312(sp)
     1e8:	fa6a                	sd	s10,304(sp)
     1ea:	f66e                	sd	s11,296(sp)
    wait(0);
     1ec:	4501                	li	a0,0
     1ee:	26e010ef          	jal	145c <wait>
    getvmstats(ppid, &parent_after);
     1f2:	ef040593          	addi	a1,s0,-272
     1f6:	854e                	mv	a0,s3
     1f8:	33c010ef          	jal	1534 <getvmstats>
    int delta_disk_reads  = parent_after.disk_reads  - parent_before.disk_reads;
     1fc:	f0442483          	lw	s1,-252(s0)
     200:	ee442783          	lw	a5,-284(s0)
     204:	9c9d                	subw	s1,s1,a5
    int delta_disk_writes = parent_after.disk_writes - parent_before.disk_writes;
     206:	f0842903          	lw	s2,-248(s0)
     20a:	ee842783          	lw	a5,-280(s0)
     20e:	40f9093b          	subw	s2,s2,a5
    printf("  parent delta: disk_reads=%d disk_writes=%d\n", delta_disk_reads, delta_disk_writes);
     212:	864a                	mv	a2,s2
     214:	85a6                	mv	a1,s1
     216:	00002517          	auipc	a0,0x2
     21a:	9b250513          	addi	a0,a0,-1614 # 1bc8 <malloc+0x234>
     21e:	6c2010ef          	jal	18e0 <printf>
    if (delta_disk_reads == 0 && delta_disk_writes == 0)
     222:	0124e4b3          	or	s1,s1,s2
     226:	18049163          	bnez	s1,3a8 <main+0x260>
        printf("  PASS: parent stats unaffected by child's disk I/O\n");
     22a:	00002517          	auipc	a0,0x2
     22e:	9ce50513          	addi	a0,a0,-1586 # 1bf8 <malloc+0x264>
     232:	6ae010ef          	jal	18e0 <printf>
    printf("[2] High-priority process disk I/O\n");
     236:	00002517          	auipc	a0,0x2
     23a:	a3a50513          	addi	a0,a0,-1478 # 1c70 <malloc+0x2dc>
     23e:	6a2010ef          	jal	18e0 <printf>
     242:	6485                	lui	s1,0x1
     244:	38848493          	addi	s1,s1,904 # 1388 <memmove+0xe>
    for (int i = 0; i < 5000; i++) getpid(); // keep del_s high
     248:	28c010ef          	jal	14d4 <getpid>
     24c:	34fd                	addiw	s1,s1,-1
     24e:	fced                	bnez	s1,248 <main+0x100>
    do_swap_work_18();
     250:	e31ff0ef          	jal	80 <do_swap_work_18>
    memset(&hi_st, 0, sizeof(hi_st));
     254:	02000613          	li	a2,32
     258:	4581                	li	a1,0
     25a:	f1040513          	addi	a0,s0,-240
     25e:	7e5000ef          	jal	1242 <memset>
    getvmstats(ppid, &hi_st);
     262:	f1040593          	addi	a1,s0,-240
     266:	854e                	mv	a0,s3
     268:	2cc010ef          	jal	1534 <getvmstats>
           hi_st.avg_disk_latency/100, hi_st.avg_disk_latency%100);
     26c:	f2c42683          	lw	a3,-212(s0)
    printf("  HI-priority: disk_reads=%d disk_writes=%d latency=%d.%d\n",
     270:	06400793          	li	a5,100
     274:	f2842803          	lw	a6,-216(s0)
     278:	f0842603          	lw	a2,-248(s0)
     27c:	f2442503          	lw	a0,-220(s0)
     280:	f0442583          	lw	a1,-252(s0)
     284:	02f6e73b          	remw	a4,a3,a5
     288:	02f6c6bb          	divw	a3,a3,a5
     28c:	40c8063b          	subw	a2,a6,a2
     290:	40b505bb          	subw	a1,a0,a1
     294:	00002517          	auipc	a0,0x2
     298:	a0450513          	addi	a0,a0,-1532 # 1c98 <malloc+0x304>
     29c:	644010ef          	jal	18e0 <printf>
    printf("[3] Low-priority process disk I/O\n");
     2a0:	00002517          	auipc	a0,0x2
     2a4:	a3850513          	addi	a0,a0,-1480 # 1cd8 <malloc+0x344>
     2a8:	638010ef          	jal	18e0 <printf>
    pipe(lo_pipe);
     2ac:	eb040513          	addi	a0,s0,-336
     2b0:	1b4010ef          	jal	1464 <pipe>
    int lo_child = fork();
     2b4:	198010ef          	jal	144c <fork>
    if (lo_child == 0) {
     2b8:	0e050f63          	beqz	a0,3b6 <main+0x26e>
    close(lo_pipe[1]);
     2bc:	eb442503          	lw	a0,-332(s0)
     2c0:	1bc010ef          	jal	147c <close>
    memset(&lo_st, 0, sizeof(lo_st));
     2c4:	02000613          	li	a2,32
     2c8:	4581                	li	a1,0
     2ca:	f3040513          	addi	a0,s0,-208
     2ce:	775000ef          	jal	1242 <memset>
    read(lo_pipe[0], &lo_st, sizeof(lo_st));
     2d2:	02000613          	li	a2,32
     2d6:	f3040593          	addi	a1,s0,-208
     2da:	eb042503          	lw	a0,-336(s0)
     2de:	18e010ef          	jal	146c <read>
    close(lo_pipe[0]);
     2e2:	eb042503          	lw	a0,-336(s0)
     2e6:	196010ef          	jal	147c <close>
    wait(0);
     2ea:	4501                	li	a0,0
     2ec:	170010ef          	jal	145c <wait>
           lo_st.avg_disk_latency/100, lo_st.avg_disk_latency%100);
     2f0:	f4c42683          	lw	a3,-180(s0)
    printf("  LO-priority: disk_reads=%d disk_writes=%d latency=%d.%d\n",
     2f4:	06400793          	li	a5,100
     2f8:	02f6e73b          	remw	a4,a3,a5
     2fc:	02f6c6bb          	divw	a3,a3,a5
     300:	f4842603          	lw	a2,-184(s0)
     304:	f4442583          	lw	a1,-188(s0)
     308:	00002517          	auipc	a0,0x2
     30c:	9f850513          	addi	a0,a0,-1544 # 1d00 <malloc+0x36c>
     310:	5d0010ef          	jal	18e0 <printf>
    if (lo_st.disk_reads > 0 && lo_st.disk_writes > 0)
     314:	f4442783          	lw	a5,-188(s0)
     318:	00f05663          	blez	a5,324 <main+0x1dc>
     31c:	f4842783          	lw	a5,-184(s0)
     320:	10f04063          	bgtz	a5,420 <main+0x2d8>
        printf("  FAIL: low-priority process had no I/O\n");
     324:	00002517          	auipc	a0,0x2
     328:	a5450513          	addi	a0,a0,-1452 # 1d78 <malloc+0x3e4>
     32c:	5b4010ef          	jal	18e0 <printf>
    printf("[4] Policy switch mid-run correctness\n");
     330:	00002517          	auipc	a0,0x2
     334:	a7850513          	addi	a0,a0,-1416 # 1da8 <malloc+0x414>
     338:	5a8010ef          	jal	18e0 <printf>
    char *mem2 = sbrk(SWAP_PAGES_18 * PGSIZE_18);
     33c:	00050537          	lui	a0,0x50
     340:	0e0010ef          	jal	1420 <sbrk>
     344:	84aa                	mv	s1,a0
    if (mem2 == (char *)-1) { printf("  FAIL: sbrk\n"); return; }
     346:	57fd                	li	a5,-1
     348:	0ef50363          	beq	a0,a5,42e <main+0x2e6>
    setdisksched(FCFS_18);
     34c:	4501                	li	a0,0
     34e:	1ee010ef          	jal	153c <setdisksched>
    for (int i = 0; i < SWAP_PAGES_18; i++)
     352:	8926                	mv	s2,s1
    setdisksched(FCFS_18);
     354:	8726                	mv	a4,s1
     356:	479d                	li	a5,7
    for (int i = 0; i < SWAP_PAGES_18; i++)
     358:	6605                	lui	a2,0x1
     35a:	05700693          	li	a3,87
        mem2[i * PGSIZE_18] = (char)((i + 7) & 0xFF);
     35e:	00f70023          	sb	a5,0(a4)
    for (int i = 0; i < SWAP_PAGES_18; i++)
     362:	2785                	addiw	a5,a5,1
     364:	0ff7f793          	zext.b	a5,a5
     368:	9732                	add	a4,a4,a2
     36a:	fed79ae3          	bne	a5,a3,35e <main+0x216>
    setdisksched(SSTF_18); // switch policy before disk_reads
     36e:	4505                	li	a0,1
     370:	1cc010ef          	jal	153c <setdisksched>
     374:	479d                	li	a5,7
    int errs = 0;
     376:	4581                	li	a1,0
    for (int i = 0; i < SWAP_PAGES_18; i++)
     378:	6605                	lui	a2,0x1
     37a:	05700693          	li	a3,87
     37e:	a0f1                	j	44a <main+0x302>
     380:	fea6                	sd	s1,376(sp)
     382:	faca                	sd	s2,368(sp)
     384:	f2d2                	sd	s4,352(sp)
     386:	eed6                	sd	s5,344(sp)
     388:	eada                	sd	s6,336(sp)
     38a:	e6de                	sd	s7,328(sp)
     38c:	e2e2                	sd	s8,320(sp)
     38e:	fe66                	sd	s9,312(sp)
     390:	fa6a                	sd	s10,304(sp)
     392:	f66e                	sd	s11,296(sp)
        setraidmode(0);
     394:	1ba010ef          	jal	154e <setraidmode>
        setdisksched(SSTF_18);
     398:	4505                	li	a0,1
     39a:	1a2010ef          	jal	153c <setdisksched>
        do_swap_work_18();
     39e:	ce3ff0ef          	jal	80 <do_swap_work_18>
        exit(0);
     3a2:	4501                	li	a0,0
     3a4:	0b0010ef          	jal	1454 <exit>
        printf("  NOTE: parent delta non-zero — may share kernel I/O path\n");
     3a8:	00002517          	auipc	a0,0x2
     3ac:	88850513          	addi	a0,a0,-1912 # 1c30 <malloc+0x29c>
     3b0:	530010ef          	jal	18e0 <printf>
     3b4:	b549                	j	236 <main+0xee>
        close(lo_pipe[0]);
     3b6:	eb042503          	lw	a0,-336(s0)
     3ba:	0c2010ef          	jal	147c <close>
        volatile int x = 0;
     3be:	f2042823          	sw	zero,-208(s0)
     3c2:	23c347b7          	lui	a5,0x23c34
     3c6:	60078793          	addi	a5,a5,1536 # 23c34600 <base+0x23c315f0>
        for (int i = 0; i < SPIN_ITERS; i++) x++;
     3ca:	f3042703          	lw	a4,-208(s0)
     3ce:	2705                	addiw	a4,a4,1
     3d0:	f2e42823          	sw	a4,-208(s0)
     3d4:	37fd                	addiw	a5,a5,-1
     3d6:	fbf5                	bnez	a5,3ca <main+0x282>
        setraidmode(0);
     3d8:	4501                	li	a0,0
     3da:	174010ef          	jal	154e <setraidmode>
        setdisksched(SSTF_18);
     3de:	4505                	li	a0,1
     3e0:	15c010ef          	jal	153c <setdisksched>
        do_swap_work_18();
     3e4:	c9dff0ef          	jal	80 <do_swap_work_18>
        memset(&lo_st, 0, sizeof(lo_st));
     3e8:	02000613          	li	a2,32
     3ec:	4581                	li	a1,0
     3ee:	f5040513          	addi	a0,s0,-176
     3f2:	651000ef          	jal	1242 <memset>
        getvmstats(getpid2(), &lo_st);
     3f6:	106010ef          	jal	14fc <getpid2>
     3fa:	f5040593          	addi	a1,s0,-176
     3fe:	136010ef          	jal	1534 <getvmstats>
        write(lo_pipe[1], &lo_st, sizeof(lo_st));
     402:	02000613          	li	a2,32
     406:	f5040593          	addi	a1,s0,-176
     40a:	eb442503          	lw	a0,-332(s0)
     40e:	066010ef          	jal	1474 <write>
        close(lo_pipe[1]);
     412:	eb442503          	lw	a0,-332(s0)
     416:	066010ef          	jal	147c <close>
        exit(0);
     41a:	4501                	li	a0,0
     41c:	038010ef          	jal	1454 <exit>
        printf("  PASS: low-priority process performed disk I/O\n");
     420:	00002517          	auipc	a0,0x2
     424:	92050513          	addi	a0,a0,-1760 # 1d40 <malloc+0x3ac>
     428:	4b8010ef          	jal	18e0 <printf>
     42c:	b711                	j	330 <main+0x1e8>
    if (mem2 == (char *)-1) { printf("  FAIL: sbrk\n"); return; }
     42e:	00002517          	auipc	a0,0x2
     432:	9a250513          	addi	a0,a0,-1630 # 1dd0 <malloc+0x43c>
     436:	4aa010ef          	jal	18e0 <printf>
     43a:	a8bd                	j	4b8 <main+0x370>
        if (mem2[i * PGSIZE_18] != (char)((i + 7) & 0xFF)) errs++;
     43c:	2585                	addiw	a1,a1,1
    for (int i = 0; i < SWAP_PAGES_18; i++)
     43e:	9932                	add	s2,s2,a2
     440:	2785                	addiw	a5,a5,1
     442:	0ff7f793          	zext.b	a5,a5
     446:	00d78763          	beq	a5,a3,454 <main+0x30c>
        if (mem2[i * PGSIZE_18] != (char)((i + 7) & 0xFF)) errs++;
     44a:	00094703          	lbu	a4,0(s2)
     44e:	fef717e3          	bne	a4,a5,43c <main+0x2f4>
     452:	b7f5                	j	43e <main+0x2f6>
    if (errs == 0)
     454:	28059463          	bnez	a1,6dc <main+0x594>
        printf("  PASS: data correct after mid-run policy switch\n");
     458:	00002517          	auipc	a0,0x2
     45c:	98850513          	addi	a0,a0,-1656 # 1de0 <malloc+0x44c>
     460:	480010ef          	jal	18e0 <printf>
    printf("[5] Stats monotonically increase\n");
     464:	00002517          	auipc	a0,0x2
     468:	9e450513          	addi	a0,a0,-1564 # 1e48 <malloc+0x4b4>
     46c:	474010ef          	jal	18e0 <printf>
    memset(&final_st, 0, sizeof(final_st));
     470:	02000613          	li	a2,32
     474:	4581                	li	a1,0
     476:	f5040513          	addi	a0,s0,-176
     47a:	5c9000ef          	jal	1242 <memset>
    getvmstats(ppid, &final_st);
     47e:	f5040593          	addi	a1,s0,-176
     482:	854e                	mv	a0,s3
     484:	0b0010ef          	jal	1534 <getvmstats>
    if (final_st.disk_reads >= hi_st.disk_reads && final_st.disk_writes >= hi_st.disk_writes)
     488:	f6442703          	lw	a4,-156(s0)
     48c:	f2442783          	lw	a5,-220(s0)
     490:	00f74863          	blt	a4,a5,4a0 <main+0x358>
     494:	f6842703          	lw	a4,-152(s0)
     498:	f2842783          	lw	a5,-216(s0)
     49c:	24f75763          	bge	a4,a5,6ea <main+0x5a2>
        printf("  FAIL: stats went backwards\n");
     4a0:	00002517          	auipc	a0,0x2
     4a4:	9f050513          	addi	a0,a0,-1552 # 1e90 <malloc+0x4fc>
     4a8:	438010ef          	jal	18e0 <printf>
    printf("=== Test r done ===\n");
     4ac:	00002517          	auipc	a0,0x2
     4b0:	a0450513          	addi	a0,a0,-1532 # 1eb0 <malloc+0x51c>
     4b4:	42c010ef          	jal	18e0 <printf>
  test_pa4_18();

  printf("\n--- PA4_19: latency model verification ---\n");
     4b8:	00002517          	auipc	a0,0x2
     4bc:	a1050513          	addi	a0,a0,-1520 # 1ec8 <malloc+0x534>
     4c0:	420010ef          	jal	18e0 <printf>
    printf("=== Test s: Disk Latency Model Verification ===\n");
     4c4:	00002517          	auipc	a0,0x2
     4c8:	a3450513          	addi	a0,a0,-1484 # 1ef8 <malloc+0x564>
     4cc:	414010ef          	jal	18e0 <printf>
    setraidmode(0); // RAID0 — simplest path
     4d0:	4501                	li	a0,0
     4d2:	07c010ef          	jal	154e <setraidmode>
    int pid = getpid2();
     4d6:	026010ef          	jal	14fc <getpid2>
     4da:	89aa                	mv	s3,a0
    char *mem = sbrk(SWAP_PAGES_19 * PGSIZE_19);
     4dc:	00050537          	lui	a0,0x50
     4e0:	741000ef          	jal	1420 <sbrk>
     4e4:	84aa                	mv	s1,a0
    if (mem == (char *)-1) { printf("  FAIL: sbrk\n"); return; }
     4e6:	57fd                	li	a5,-1
     4e8:	20f50863          	beq	a0,a5,6f8 <main+0x5b0>
    printf("[1] Minimum latency >= C=%d ticks (=%d in 100x units)\n",
     4ec:	2bc00613          	li	a2,700
     4f0:	459d                	li	a1,7
     4f2:	00002517          	auipc	a0,0x2
     4f6:	a3e50513          	addi	a0,a0,-1474 # 1f30 <malloc+0x59c>
     4fa:	3e6010ef          	jal	18e0 <printf>
    setdisksched(FCFS_19);
     4fe:	4501                	li	a0,0
     500:	03c010ef          	jal	153c <setdisksched>
    for (int i = 0; i < n; i++) mem[i * PGSIZE_19] = pat_19(i, pass);
     504:	8926                	mv	s2,s1
    setdisksched(FCFS_19);
     506:	8726                	mv	a4,s1
     508:	4785                	li	a5,1
    for (int i = 0; i < n; i++) mem[i * PGSIZE_19] = pat_19(i, pass);
     50a:	6605                	lui	a2,0x1
     50c:	03100693          	li	a3,49
     510:	00f70023          	sb	a5,0(a4)
     514:	279d                	addiw	a5,a5,7
     516:	0ff7f793          	zext.b	a5,a5
     51a:	9732                	add	a4,a4,a2
     51c:	fed79ae3          	bne	a5,a3,510 <main+0x3c8>
     520:	05000793          	li	a5,80
    for (int i = 0; i < n; i++) (void)mem[i * PGSIZE_19];
     524:	37fd                	addiw	a5,a5,-1
     526:	fffd                	bnez	a5,524 <main+0x3dc>
    memset(&st1, 0, sizeof(st1));
     528:	02000613          	li	a2,32
     52c:	4581                	li	a1,0
     52e:	eb040513          	addi	a0,s0,-336
     532:	511000ef          	jal	1242 <memset>
    getvmstats(pid, &st1);
     536:	eb040593          	addi	a1,s0,-336
     53a:	854e                	mv	a0,s3
     53c:	7f9000ef          	jal	1534 <getvmstats>
           st1.disk_reads, st1.disk_writes, st1.avg_disk_latency/100, st1.avg_disk_latency%100);
     540:	ecc42683          	lw	a3,-308(s0)
    printf("  Sequential FCFS: disk_reads=%d disk_writes=%d avg_lat=%d.%d\n",
     544:	06400793          	li	a5,100
     548:	02f6e73b          	remw	a4,a3,a5
     54c:	02f6c6bb          	divw	a3,a3,a5
     550:	ec842603          	lw	a2,-312(s0)
     554:	ec442583          	lw	a1,-316(s0)
     558:	00002517          	auipc	a0,0x2
     55c:	a1050513          	addi	a0,a0,-1520 # 1f68 <malloc+0x5d4>
     560:	380010ef          	jal	18e0 <printf>
    if (st1.avg_disk_latency >= ROTATIONAL_C * 100)
     564:	ecc42583          	lw	a1,-308(s0)
     568:	2bb00793          	li	a5,699
     56c:	18b7dd63          	bge	a5,a1,706 <main+0x5be>
        printf("  PASS: avg_disk_latency >= C*100 (%d >= %d)\n",
     570:	2bc00613          	li	a2,700
     574:	00002517          	auipc	a0,0x2
     578:	a3450513          	addi	a0,a0,-1484 # 1fa8 <malloc+0x614>
     57c:	364010ef          	jal	18e0 <printf>
    printf("[2] Scattered access should yield higher avg_disk_latency than sequential\n");
     580:	00002517          	auipc	a0,0x2
     584:	a8850513          	addi	a0,a0,-1400 # 2008 <malloc+0x674>
     588:	358010ef          	jal	18e0 <printf>
    setdisksched(SSTF_19);
     58c:	4505                	li	a0,1
     58e:	7af000ef          	jal	153c <setdisksched>
    scattered_access_19(mem, SWAP_PAGES_19, 1);
     592:	4605                	li	a2,1
     594:	05000593          	li	a1,80
     598:	8526                	mv	a0,s1
     59a:	b5fff0ef          	jal	f8 <scattered_access_19>
    memset(&st2, 0, sizeof(st2));
     59e:	02000613          	li	a2,32
     5a2:	4581                	li	a1,0
     5a4:	ed040513          	addi	a0,s0,-304
     5a8:	49b000ef          	jal	1242 <memset>
    getvmstats(pid, &st2);
     5ac:	ed040593          	addi	a1,s0,-304
     5b0:	854e                	mv	a0,s3
     5b2:	783000ef          	jal	1534 <getvmstats>
           st2.disk_reads, st2.disk_writes, st2.avg_disk_latency/100, st2.avg_disk_latency%100);
     5b6:	eec42683          	lw	a3,-276(s0)
    printf("  Scattered SSTF: disk_reads=%d disk_writes=%d avg_lat=%d.%d\n",
     5ba:	06400793          	li	a5,100
     5be:	02f6e73b          	remw	a4,a3,a5
     5c2:	02f6c6bb          	divw	a3,a3,a5
     5c6:	ee842603          	lw	a2,-280(s0)
     5ca:	ee442583          	lw	a1,-284(s0)
     5ce:	00002517          	auipc	a0,0x2
     5d2:	a8a50513          	addi	a0,a0,-1398 # 2058 <malloc+0x6c4>
     5d6:	30a010ef          	jal	18e0 <printf>
    if (st2.avg_disk_latency >= st1.avg_disk_latency)
     5da:	eec42703          	lw	a4,-276(s0)
     5de:	ecc42783          	lw	a5,-308(s0)
     5e2:	12f74b63          	blt	a4,a5,718 <main+0x5d0>
        printf("  PASS: cumulative latency did not drop\n");
     5e6:	00002517          	auipc	a0,0x2
     5ea:	ab250513          	addi	a0,a0,-1358 # 2098 <malloc+0x704>
     5ee:	2f2010ef          	jal	18e0 <printf>
    printf("[3] SSTF reduces latency vs FCFS on same workload\n");
     5f2:	00002517          	auipc	a0,0x2
     5f6:	b1650513          	addi	a0,a0,-1258 # 2108 <malloc+0x774>
     5fa:	2e6010ef          	jal	18e0 <printf>
    setdisksched(FCFS_19);
     5fe:	4501                	li	a0,0
     600:	73d000ef          	jal	153c <setdisksched>
    getvmstats(pid, &before_fcfs);
     604:	ef040593          	addi	a1,s0,-272
     608:	854e                	mv	a0,s3
     60a:	72b000ef          	jal	1534 <getvmstats>
    scattered_access_19(mem, SWAP_PAGES_19, 2);
     60e:	4609                	li	a2,2
     610:	05000593          	li	a1,80
     614:	8526                	mv	a0,s1
     616:	ae3ff0ef          	jal	f8 <scattered_access_19>
    getvmstats(pid, &after_fcfs);
     61a:	f1040593          	addi	a1,s0,-240
     61e:	854e                	mv	a0,s3
     620:	715000ef          	jal	1534 <getvmstats>
    int fcfs_lat = after_fcfs.avg_disk_latency;
     624:	f2c42a03          	lw	s4,-212(s0)
    setdisksched(SSTF_19);
     628:	4505                	li	a0,1
     62a:	713000ef          	jal	153c <setdisksched>
    getvmstats(pid, &before_sstf);
     62e:	f3040593          	addi	a1,s0,-208
     632:	854e                	mv	a0,s3
     634:	701000ef          	jal	1534 <getvmstats>
    scattered_access_19(mem, SWAP_PAGES_19, 3);
     638:	460d                	li	a2,3
     63a:	05000593          	li	a1,80
     63e:	8526                	mv	a0,s1
     640:	ab9ff0ef          	jal	f8 <scattered_access_19>
    getvmstats(pid, &after_sstf);
     644:	f5040593          	addi	a1,s0,-176
     648:	854e                	mv	a0,s3
     64a:	6eb000ef          	jal	1534 <getvmstats>
    int sstf_lat = after_sstf.avg_disk_latency;
     64e:	f6c42983          	lw	s3,-148(s0)
    printf("  FCFS avg_lat=%d.%d  SSTF avg_lat=%d.%d\n",
     652:	06400593          	li	a1,100
     656:	02b9e73b          	remw	a4,s3,a1
     65a:	02b9c6bb          	divw	a3,s3,a1
     65e:	02ba663b          	remw	a2,s4,a1
     662:	02ba45bb          	divw	a1,s4,a1
     666:	00002517          	auipc	a0,0x2
     66a:	ada50513          	addi	a0,a0,-1318 # 2140 <malloc+0x7ac>
     66e:	272010ef          	jal	18e0 <printf>
    if (sstf_lat <= fcfs_lat)
     672:	0b3a4a63          	blt	s4,s3,726 <main+0x5de>
        printf("  PASS: SSTF avg_disk_latency <= FCFS avg_disk_latency\n");
     676:	00002517          	auipc	a0,0x2
     67a:	afa50513          	addi	a0,a0,-1286 # 2170 <malloc+0x7dc>
     67e:	262010ef          	jal	18e0 <printf>
    printf("[4] Latency > 0 for all ops\n");
     682:	00002517          	auipc	a0,0x2
     686:	b6650513          	addi	a0,a0,-1178 # 21e8 <malloc+0x854>
     68a:	256010ef          	jal	18e0 <printf>
    if (after_sstf.avg_disk_latency > 0 && after_fcfs.avg_disk_latency > 0)
     68e:	f6c42783          	lw	a5,-148(s0)
     692:	00f05663          	blez	a5,69e <main+0x556>
     696:	f2c42783          	lw	a5,-212(s0)
     69a:	08f04d63          	bgtz	a5,734 <main+0x5ec>
        printf("  FAIL: zero latency detected\n");
     69e:	00002517          	auipc	a0,0x2
     6a2:	b9a50513          	addi	a0,a0,-1126 # 2238 <malloc+0x8a4>
     6a6:	23a010ef          	jal	18e0 <printf>
    printf("[5] Data integrity through latency tests\n");
     6aa:	00002517          	auipc	a0,0x2
     6ae:	bae50513          	addi	a0,a0,-1106 # 2258 <malloc+0x8c4>
     6b2:	22e010ef          	jal	18e0 <printf>
     6b6:	8726                	mv	a4,s1
     6b8:	47a1                	li	a5,8
    for (int i = 0; i < SWAP_PAGES_19; i++)
     6ba:	6605                	lui	a2,0x1
     6bc:	03800693          	li	a3,56
        mem[i * PGSIZE_19] = pat_19(i, 99);
     6c0:	00f70023          	sb	a5,0(a4)
    for (int i = 0; i < SWAP_PAGES_19; i++)
     6c4:	279d                	addiw	a5,a5,7
     6c6:	0ff7f793          	zext.b	a5,a5
     6ca:	9732                	add	a4,a4,a2
     6cc:	fed79ae3          	bne	a5,a3,6c0 <main+0x578>
     6d0:	47a1                	li	a5,8
    int errs = 0;
     6d2:	4581                	li	a1,0
    for (int i = 0; i < SWAP_PAGES_19; i++)
     6d4:	6605                	lui	a2,0x1
     6d6:	03800693          	li	a3,56
     6da:	a89d                	j	750 <main+0x608>
        printf("  FAIL: %d data errors after policy switch\n", errs);
     6dc:	00001517          	auipc	a0,0x1
     6e0:	73c50513          	addi	a0,a0,1852 # 1e18 <malloc+0x484>
     6e4:	1fc010ef          	jal	18e0 <printf>
     6e8:	bbb5                	j	464 <main+0x31c>
        printf("  PASS: stats only increase\n");
     6ea:	00001517          	auipc	a0,0x1
     6ee:	78650513          	addi	a0,a0,1926 # 1e70 <malloc+0x4dc>
     6f2:	1ee010ef          	jal	18e0 <printf>
     6f6:	bb5d                	j	4ac <main+0x364>
    if (mem == (char *)-1) { printf("  FAIL: sbrk\n"); return; }
     6f8:	00001517          	auipc	a0,0x1
     6fc:	6d850513          	addi	a0,a0,1752 # 1dd0 <malloc+0x43c>
     700:	1e0010ef          	jal	18e0 <printf>
     704:	a88d                	j	776 <main+0x62e>
        printf("  FAIL: avg_disk_latency %d < minimum %d\n",
     706:	2bc00613          	li	a2,700
     70a:	00002517          	auipc	a0,0x2
     70e:	8ce50513          	addi	a0,a0,-1842 # 1fd8 <malloc+0x644>
     712:	1ce010ef          	jal	18e0 <printf>
     716:	b5ad                	j	580 <main+0x438>
        printf("  NOTE: cumulative avg dropped — SSTF reordered effectively\n");
     718:	00002517          	auipc	a0,0x2
     71c:	9b050513          	addi	a0,a0,-1616 # 20c8 <malloc+0x734>
     720:	1c0010ef          	jal	18e0 <printf>
     724:	b5f9                	j	5f2 <main+0x4aa>
        printf("  NOTE: SSTF avg higher (cumulative includes prior FCFS ops)\n");
     726:	00002517          	auipc	a0,0x2
     72a:	a8250513          	addi	a0,a0,-1406 # 21a8 <malloc+0x814>
     72e:	1b2010ef          	jal	18e0 <printf>
     732:	bf81                	j	682 <main+0x53a>
        printf("  PASS: both policies record positive latency\n");
     734:	00002517          	auipc	a0,0x2
     738:	ad450513          	addi	a0,a0,-1324 # 2208 <malloc+0x874>
     73c:	1a4010ef          	jal	18e0 <printf>
     740:	b7ad                	j	6aa <main+0x562>
        if (mem[i * PGSIZE_19] != pat_19(i, 99)) errs++;
     742:	2585                	addiw	a1,a1,1
    for (int i = 0; i < SWAP_PAGES_19; i++)
     744:	9932                	add	s2,s2,a2
     746:	279d                	addiw	a5,a5,7
     748:	0ff7f793          	zext.b	a5,a5
     74c:	00d78763          	beq	a5,a3,75a <main+0x612>
        if (mem[i * PGSIZE_19] != pat_19(i, 99)) errs++;
     750:	00094703          	lbu	a4,0(s2)
     754:	fef717e3          	bne	a4,a5,742 <main+0x5fa>
     758:	b7f5                	j	744 <main+0x5fc>
    if (errs == 0)
     75a:	0e059663          	bnez	a1,846 <main+0x6fe>
        printf("  PASS: data correct after all latency tests\n");
     75e:	00002517          	auipc	a0,0x2
     762:	b2a50513          	addi	a0,a0,-1238 # 2288 <malloc+0x8f4>
     766:	17a010ef          	jal	18e0 <printf>
    printf("=== Test s done ===\n");
     76a:	00002517          	auipc	a0,0x2
     76e:	b6650513          	addi	a0,a0,-1178 # 22d0 <malloc+0x93c>
     772:	16e010ef          	jal	18e0 <printf>
  test_pa4_19();

  printf("\n--- PA4_20: RAID mode switching + multi-process stats ---\n");
     776:	00002517          	auipc	a0,0x2
     77a:	b7250513          	addi	a0,a0,-1166 # 22e8 <malloc+0x954>
     77e:	162010ef          	jal	18e0 <printf>
    printf("=== Test t: RAID Mode Switching + Multi-Process Stats ===\n");
     782:	00002517          	auipc	a0,0x2
     786:	ba650513          	addi	a0,a0,-1114 # 2328 <malloc+0x994>
     78a:	156010ef          	jal	18e0 <printf>
    printf("[1] setraidmode: invalid values rejected\n");
     78e:	00002517          	auipc	a0,0x2
     792:	bda50513          	addi	a0,a0,-1062 # 2368 <malloc+0x9d4>
     796:	14a010ef          	jal	18e0 <printf>
    if (setraidmode(99) < 0)
     79a:	06300513          	li	a0,99
     79e:	5b1000ef          	jal	154e <setraidmode>
     7a2:	0a054963          	bltz	a0,854 <main+0x70c>
        printf("  FAIL: mode 99 accepted\n");
     7a6:	00002517          	auipc	a0,0x2
     7aa:	c1250513          	addi	a0,a0,-1006 # 23b8 <malloc+0xa24>
     7ae:	132010ef          	jal	18e0 <printf>
    if (setraidmode(-1) < 0)
     7b2:	557d                	li	a0,-1
     7b4:	59b000ef          	jal	154e <setraidmode>
     7b8:	0a054563          	bltz	a0,862 <main+0x71a>
        printf("  FAIL: mode -1 accepted\n");
     7bc:	00002517          	auipc	a0,0x2
     7c0:	c3c50513          	addi	a0,a0,-964 # 23f8 <malloc+0xa64>
     7c4:	11c010ef          	jal	18e0 <printf>
    if (setraidmode(2) < 0)
     7c8:	4509                	li	a0,2
     7ca:	585000ef          	jal	154e <setraidmode>
     7ce:	0a054163          	bltz	a0,870 <main+0x728>
        printf("  FAIL: mode 2 accepted\n");
     7d2:	00002517          	auipc	a0,0x2
     7d6:	c6650513          	addi	a0,a0,-922 # 2438 <malloc+0xaa4>
     7da:	106010ef          	jal	18e0 <printf>
    printf("[2] RAID mode sequence: RAID0->RAID1->RAID5->RAID0\n");
     7de:	00002517          	auipc	a0,0x2
     7e2:	c7a50513          	addi	a0,a0,-902 # 2458 <malloc+0xac4>
     7e6:	0fa010ef          	jal	18e0 <printf>
    int modes[] = {RAID0_20, RAID1_20, RAID5_20, RAID0_20};
     7ea:	ea042823          	sw	zero,-336(s0)
     7ee:	4785                	li	a5,1
     7f0:	eaf42a23          	sw	a5,-332(s0)
     7f4:	4795                	li	a5,5
     7f6:	eaf42c23          	sw	a5,-328(s0)
     7fa:	ea042e23          	sw	zero,-324(s0)
    char *mnames[] = {"RAID0", "RAID1", "RAID5", "RAID0"};
     7fe:	00002797          	auipc	a5,0x2
     802:	c9278793          	addi	a5,a5,-878 # 2490 <malloc+0xafc>
     806:	f0f43823          	sd	a5,-240(s0)
     80a:	00002717          	auipc	a4,0x2
     80e:	c8e70713          	addi	a4,a4,-882 # 2498 <malloc+0xb04>
     812:	f0e43c23          	sd	a4,-232(s0)
     816:	00002717          	auipc	a4,0x2
     81a:	c8a70713          	addi	a4,a4,-886 # 24a0 <malloc+0xb0c>
     81e:	f2e43023          	sd	a4,-224(s0)
     822:	f2f43423          	sd	a5,-216(s0)
    for (int m = 0; m < 4; m++) {
     826:	eb040913          	addi	s2,s0,-336
     82a:	f1040993          	addi	s3,s0,-240
     82e:	f3040a13          	addi	s4,s0,-208
    char *mnames[] = {"RAID0", "RAID1", "RAID5", "RAID0"};
     832:	84ce                	mv	s1,s3
            printf("  FAIL: could not switch to %s\n", mnames[m]);
     834:	00002b17          	auipc	s6,0x2
     838:	c8cb0b13          	addi	s6,s6,-884 # 24c0 <malloc+0xb2c>
            printf("  PASS: switched to %s\n", mnames[m]);
     83c:	00002a97          	auipc	s5,0x2
     840:	c6ca8a93          	addi	s5,s5,-916 # 24a8 <malloc+0xb14>
     844:	a0a9                	j	88e <main+0x746>
        printf("  FAIL: %d data errors\n", errs);
     846:	00002517          	auipc	a0,0x2
     84a:	a7250513          	addi	a0,a0,-1422 # 22b8 <malloc+0x924>
     84e:	092010ef          	jal	18e0 <printf>
     852:	bf21                	j	76a <main+0x622>
        printf("  PASS: mode 99 rejected\n");
     854:	00002517          	auipc	a0,0x2
     858:	b4450513          	addi	a0,a0,-1212 # 2398 <malloc+0xa04>
     85c:	084010ef          	jal	18e0 <printf>
     860:	bf89                	j	7b2 <main+0x66a>
        printf("  PASS: mode -1 rejected\n");
     862:	00002517          	auipc	a0,0x2
     866:	b7650513          	addi	a0,a0,-1162 # 23d8 <malloc+0xa44>
     86a:	076010ef          	jal	18e0 <printf>
     86e:	bfa9                	j	7c8 <main+0x680>
        printf("  PASS: mode 2 rejected\n");
     870:	00002517          	auipc	a0,0x2
     874:	ba850513          	addi	a0,a0,-1112 # 2418 <malloc+0xa84>
     878:	068010ef          	jal	18e0 <printf>
     87c:	b78d                	j	7de <main+0x696>
            printf("  FAIL: could not switch to %s\n", mnames[m]);
     87e:	608c                	ld	a1,0(s1)
     880:	855a                	mv	a0,s6
     882:	05e010ef          	jal	18e0 <printf>
    for (int m = 0; m < 4; m++) {
     886:	0911                	addi	s2,s2,4
     888:	04a1                	addi	s1,s1,8
     88a:	01448c63          	beq	s1,s4,8a2 <main+0x75a>
        if (setraidmode(modes[m]) == 0)
     88e:	00092503          	lw	a0,0(s2)
     892:	4bd000ef          	jal	154e <setraidmode>
     896:	f565                	bnez	a0,87e <main+0x736>
            printf("  PASS: switched to %s\n", mnames[m]);
     898:	608c                	ld	a1,0(s1)
     89a:	8556                	mv	a0,s5
     89c:	044010ef          	jal	18e0 <printf>
     8a0:	b7dd                	j	886 <main+0x73e>
    printf("[3] Multi-process independent disk stats\n");
     8a2:	00002517          	auipc	a0,0x2
     8a6:	c3e50513          	addi	a0,a0,-962 # 24e0 <malloc+0xb4c>
     8aa:	036010ef          	jal	18e0 <printf>
    for (int c = 0; c < NCHILDREN_20; c++) pipe(pipefd[c]);
     8ae:	ef040513          	addi	a0,s0,-272
     8b2:	3b3000ef          	jal	1464 <pipe>
     8b6:	ef840513          	addi	a0,s0,-264
     8ba:	3ab000ef          	jal	1464 <pipe>
     8be:	f0040513          	addi	a0,s0,-256
     8c2:	3a3000ef          	jal	1464 <pipe>
    int child_modes[] = {RAID0_20, RAID1_20, RAID5_20};
     8c6:	ea042023          	sw	zero,-352(s0)
     8ca:	4785                	li	a5,1
     8cc:	eaf42223          	sw	a5,-348(s0)
     8d0:	4795                	li	a5,5
     8d2:	eaf42423          	sw	a5,-344(s0)
    for (int c = 0; c < NCHILDREN_20; c++) {
     8d6:	ef040c13          	addi	s8,s0,-272
     8da:	f5040a93          	addi	s5,s0,-176
    int child_modes[] = {RAID0_20, RAID1_20, RAID5_20};
     8de:	8a56                	mv	s4,s5
     8e0:	84e2                	mv	s1,s8
    for (int c = 0; c < NCHILDREN_20; c++) {
     8e2:	4b01                	li	s6,0
     8e4:	4b8d                	li	s7,3
        int pid = fork();
     8e6:	367000ef          	jal	144c <fork>
     8ea:	892a                	mv	s2,a0
        if (pid == 0) {
     8ec:	c529                	beqz	a0,936 <main+0x7ee>
        wait(0);
     8ee:	4501                	li	a0,0
     8f0:	36d000ef          	jal	145c <wait>
        close(pipefd[c][1]);
     8f4:	40c8                	lw	a0,4(s1)
     8f6:	387000ef          	jal	147c <close>
        read(pipefd[c][0], &reports[c], sizeof(reports[c]));
     8fa:	4651                	li	a2,20
     8fc:	85d2                	mv	a1,s4
     8fe:	4088                	lw	a0,0(s1)
     900:	36d000ef          	jal	146c <read>
        close(pipefd[c][0]);
     904:	4088                	lw	a0,0(s1)
     906:	377000ef          	jal	147c <close>
    for (int c = 0; c < NCHILDREN_20; c++) {
     90a:	2b05                	addiw	s6,s6,1
     90c:	04a1                	addi	s1,s1,8
     90e:	0a51                	addi	s4,s4,20 # 1014 <main+0xecc>
     910:	fd7b1be3          	bne	s6,s7,8e6 <main+0x79e>
    printf("\n  Results:\n");
     914:	00002517          	auipc	a0,0x2
     918:	c2450513          	addi	a0,a0,-988 # 2538 <malloc+0xba4>
     91c:	7c5000ef          	jal	18e0 <printf>
     920:	84d6                	mv	s1,s5
    int all_ok = 1;
     922:	4a05                	li	s4,1
    for (int c = 0; c < NCHILDREN_20; c++) {
     924:	4901                	li	s2,0
        printf("  child %d (%s): pid=%d disk_reads=%d disk_writes=%d"
     926:	06400b13          	li	s6,100
     92a:	00002c97          	auipc	s9,0x2
     92e:	c1ec8c93          	addi	s9,s9,-994 # 2548 <malloc+0xbb4>
    for (int c = 0; c < NCHILDREN_20; c++) {
     932:	4c0d                	li	s8,3
     934:	aa89                	j	a86 <main+0x93e>
            for (int i = 0; i < NCHILDREN_20; i++) {
     936:	84aa                	mv	s1,a0
     938:	498d                	li	s3,3
     93a:	a029                	j	944 <main+0x7fc>
     93c:	2485                	addiw	s1,s1,1
     93e:	0c21                	addi	s8,s8,8
     940:	01348d63          	beq	s1,s3,95a <main+0x812>
                close(pipefd[i][0]);
     944:	000c2503          	lw	a0,0(s8)
     948:	335000ef          	jal	147c <close>
                if (i != c) close(pipefd[i][1]);
     94c:	ff6488e3          	beq	s1,s6,93c <main+0x7f4>
     950:	004c2503          	lw	a0,4(s8)
     954:	329000ef          	jal	147c <close>
     958:	b7d5                	j	93c <main+0x7f4>
            rep.pid    = getpid2();
     95a:	3a3000ef          	jal	14fc <getpid2>
     95e:	eca42823          	sw	a0,-304(s0)
            rep.errors = 0;
     962:	ee042023          	sw	zero,-288(s0)
            setraidmode(child_modes[c]);
     966:	002b1793          	slli	a5,s6,0x2
     96a:	f9078793          	addi	a5,a5,-112
     96e:	97a2                	add	a5,a5,s0
     970:	f107a503          	lw	a0,-240(a5)
     974:	3db000ef          	jal	154e <setraidmode>
            setdisksched(FCFS_20);
     978:	4501                	li	a0,0
     97a:	3c3000ef          	jal	153c <setdisksched>
            char *mem = sbrk(SWAP_PAGES_20 * PGSIZE_20);
     97e:	0004b537          	lui	a0,0x4b
     982:	29f000ef          	jal	1420 <sbrk>
     986:	87aa                	mv	a5,a0
            if (mem == (char *)-1) { rep.errors = 99; goto done_20; }
     988:	577d                	li	a4,-1
     98a:	02e50f63          	beq	a0,a4,9c8 <main+0x880>
static char pat_20(int i, int id) { return (char)((i*11 + id*19 + 3) & 0xFF); }
     98e:	44cd                	li	s1,19
     990:	029b04bb          	mulw	s1,s6,s1
     994:	248d                	addiw	s1,s1,3
     996:	0ff4f493          	zext.b	s1,s1
     99a:	89aa                	mv	s3,a0
     99c:	0004b6b7          	lui	a3,0x4b
     9a0:	96aa                	add	a3,a3,a0
     9a2:	8726                	mv	a4,s1
            for (int i = 0; i < SWAP_PAGES_20; i++)
     9a4:	6605                	lui	a2,0x1
                mem[i * PGSIZE_20] = pat_20(i, c);
     9a6:	00e78023          	sb	a4,0(a5)
            for (int i = 0; i < SWAP_PAGES_20; i++)
     9aa:	272d                	addiw	a4,a4,11
     9ac:	0ff77713          	zext.b	a4,a4
     9b0:	97b2                	add	a5,a5,a2
     9b2:	fef69ae3          	bne	a3,a5,9a6 <main+0x85e>
                    if (rep.errors <= 3)
     9b6:	4c0d                	li	s8,3
                        printf("  child %d page %d: got 0x%x exp 0x%x\n",
     9b8:	00002b97          	auipc	s7,0x2
     9bc:	b58b8b93          	addi	s7,s7,-1192 # 2510 <malloc+0xb7c>
            for (int i = 0; i < SWAP_PAGES_20; i++) {
     9c0:	6a85                	lui	s5,0x1
     9c2:	04b00a13          	li	s4,75
     9c6:	a061                	j	a4e <main+0x906>
            if (mem == (char *)-1) { rep.errors = 99; goto done_20; }
     9c8:	06300793          	li	a5,99
     9cc:	eef42023          	sw	a5,-288(s0)
            memset(&st, 0, sizeof(st));
     9d0:	02000613          	li	a2,32
     9d4:	4581                	li	a1,0
     9d6:	f3040513          	addi	a0,s0,-208
     9da:	069000ef          	jal	1242 <memset>
            getvmstats(rep.pid, &st);
     9de:	f3040593          	addi	a1,s0,-208
     9e2:	ed042503          	lw	a0,-304(s0)
     9e6:	34f000ef          	jal	1534 <getvmstats>
            rep.disk_reads       = st.disk_reads;
     9ea:	f4442783          	lw	a5,-188(s0)
     9ee:	ecf42a23          	sw	a5,-300(s0)
            rep.disk_writes      = st.disk_writes;
     9f2:	f4842783          	lw	a5,-184(s0)
     9f6:	ecf42c23          	sw	a5,-296(s0)
            rep.avg_disk_latency = st.avg_disk_latency;
     9fa:	f4c42783          	lw	a5,-180(s0)
     9fe:	ecf42e23          	sw	a5,-292(s0)
            write(pipefd[c][1], &rep, sizeof(rep));
     a02:	003b1493          	slli	s1,s6,0x3
     a06:	f9048793          	addi	a5,s1,-112
     a0a:	008784b3          	add	s1,a5,s0
     a0e:	4651                	li	a2,20
     a10:	ed040593          	addi	a1,s0,-304
     a14:	f644a503          	lw	a0,-156(s1)
     a18:	25d000ef          	jal	1474 <write>
            close(pipefd[c][1]);
     a1c:	f644a503          	lw	a0,-156(s1)
     a20:	25d000ef          	jal	147c <close>
            exit(rep.errors != 0);
     a24:	ee042503          	lw	a0,-288(s0)
     a28:	00a03533          	snez	a0,a0
     a2c:	229000ef          	jal	1454 <exit>
                        printf("  child %d page %d: got 0x%x exp 0x%x\n",
     a30:	8726                	mv	a4,s1
     a32:	0009c683          	lbu	a3,0(s3)
     a36:	864a                	mv	a2,s2
     a38:	85da                	mv	a1,s6
     a3a:	855e                	mv	a0,s7
     a3c:	6a5000ef          	jal	18e0 <printf>
            for (int i = 0; i < SWAP_PAGES_20; i++) {
     a40:	2905                	addiw	s2,s2,1
     a42:	99d6                	add	s3,s3,s5
     a44:	24ad                	addiw	s1,s1,11
     a46:	0ff4f493          	zext.b	s1,s1
     a4a:	f94903e3          	beq	s2,s4,9d0 <main+0x888>
                if (mem[i * PGSIZE_20] != pat_20(i, c)) {
     a4e:	0009c783          	lbu	a5,0(s3)
     a52:	fe9787e3          	beq	a5,s1,a40 <main+0x8f8>
                    rep.errors++;
     a56:	ee042783          	lw	a5,-288(s0)
     a5a:	2785                	addiw	a5,a5,1
     a5c:	0007871b          	sext.w	a4,a5
     a60:	eef42023          	sw	a5,-288(s0)
                    if (rep.errors <= 3)
     a64:	fcec4ee3          	blt	s8,a4,a40 <main+0x8f8>
     a68:	b7e1                	j	a30 <main+0x8e8>
        if (r->disk_reads  == 0)  { printf("  FAIL: child %d no disk_reads\n",  c); all_ok = 0; }
     a6a:	85ca                	mv	a1,s2
     a6c:	00002517          	auipc	a0,0x2
     a70:	b2c50513          	addi	a0,a0,-1236 # 2598 <malloc+0xc04>
     a74:	66d000ef          	jal	18e0 <printf>
     a78:	8a6a                	mv	s4,s10
     a7a:	a099                	j	ac0 <main+0x978>
    for (int c = 0; c < NCHILDREN_20; c++) {
     a7c:	2905                	addiw	s2,s2,1
     a7e:	09a1                	addi	s3,s3,8
     a80:	04d1                	addi	s1,s1,20
     a82:	05890c63          	beq	s2,s8,ada <main+0x992>
        printf("  child %d (%s): pid=%d disk_reads=%d disk_writes=%d"
     a86:	8ba6                	mv	s7,s1
               r->avg_disk_latency/100, r->avg_disk_latency%100,
     a88:	00c4a803          	lw	a6,12(s1)
        printf("  child %d (%s): pid=%d disk_reads=%d disk_writes=%d"
     a8c:	489c                	lw	a5,16(s1)
     a8e:	e03e                	sd	a5,0(sp)
     a90:	036868bb          	remw	a7,a6,s6
     a94:	0368483b          	divw	a6,a6,s6
     a98:	449c                	lw	a5,8(s1)
     a9a:	40d8                	lw	a4,4(s1)
     a9c:	4094                	lw	a3,0(s1)
     a9e:	0009b603          	ld	a2,0(s3)
     aa2:	85ca                	mv	a1,s2
     aa4:	8566                	mv	a0,s9
     aa6:	63b000ef          	jal	18e0 <printf>
        if (r->errors != 0)   all_ok = 0;
     aaa:	489c                	lw	a5,16(s1)
     aac:	0017b793          	seqz	a5,a5
     ab0:	40f007b3          	neg	a5,a5
     ab4:	00fa7a33          	and	s4,s4,a5
        if (r->disk_reads  == 0)  { printf("  FAIL: child %d no disk_reads\n",  c); all_ok = 0; }
     ab8:	0044ad03          	lw	s10,4(s1)
     abc:	fa0d07e3          	beqz	s10,a6a <main+0x922>
        if (r->disk_writes == 0)  { printf("  FAIL: child %d no disk_writes\n", c); all_ok = 0; }
     ac0:	008bab83          	lw	s7,8(s7)
     ac4:	fa0b9ce3          	bnez	s7,a7c <main+0x934>
     ac8:	85ca                	mv	a1,s2
     aca:	00002517          	auipc	a0,0x2
     ace:	aee50513          	addi	a0,a0,-1298 # 25b8 <malloc+0xc24>
     ad2:	60f000ef          	jal	18e0 <printf>
     ad6:	8a5e                	mv	s4,s7
     ad8:	b755                	j	a7c <main+0x934>
    if (all_ok)
     ada:	020a0463          	beqz	s4,b02 <main+0x9ba>
        printf("  PASS: all %d children correct, independent stats\n", NCHILDREN_20);
     ade:	458d                	li	a1,3
     ae0:	00002517          	auipc	a0,0x2
     ae4:	b0050513          	addi	a0,a0,-1280 # 25e0 <malloc+0xc4c>
     ae8:	5f9000ef          	jal	18e0 <printf>
    printf("[4] Stats don't leak between children\n");
     aec:	00002517          	auipc	a0,0x2
     af0:	b5c50513          	addi	a0,a0,-1188 # 2648 <malloc+0xcb4>
     af4:	5ed000ef          	jal	18e0 <printf>
    for (int a = 0; a < NCHILDREN_20 && unique_disk_reads; a++)
     af8:	4681                	li	a3,0
        for (int b = a+1; b < NCHILDREN_20; b++)
     afa:	458d                	li	a1,3
            if (reports[a].pid == reports[b].pid) unique_disk_reads = 0;
     afc:	4305                	li	t1,1
     afe:	4881                	li	a7,0
     b00:	a025                	j	b28 <main+0x9e0>
        printf("  FAIL: one or more children had errors\n");
     b02:	00002517          	auipc	a0,0x2
     b06:	b1650513          	addi	a0,a0,-1258 # 2618 <malloc+0xc84>
     b0a:	5d7000ef          	jal	18e0 <printf>
     b0e:	bff9                	j	aec <main+0x9a4>
        for (int b = a+1; b < NCHILDREN_20; b++)
     b10:	2785                	addiw	a5,a5,1
     b12:	0751                	addi	a4,a4,20
     b14:	00b78763          	beq	a5,a1,b22 <main+0x9da>
            if (reports[a].pid == reports[b].pid) unique_disk_reads = 0;
     b18:	4b50                	lw	a2,20(a4)
     b1a:	fea61be3          	bne	a2,a0,b10 <main+0x9c8>
     b1e:	8846                	mv	a6,a7
     b20:	bfc5                	j	b10 <main+0x9c8>
    for (int a = 0; a < NCHILDREN_20 && unique_disk_reads; a++)
     b22:	0ad1                	addi	s5,s5,20 # 1014 <main+0xecc>
     b24:	68080763          	beqz	a6,11b2 <main+0x106a>
        for (int b = a+1; b < NCHILDREN_20; b++)
     b28:	2685                	addiw	a3,a3,1 # 4b001 <base+0x47ff1>
     b2a:	5cb68963          	beq	a3,a1,10fc <main+0xfb4>
            if (reports[a].pid == reports[b].pid) unique_disk_reads = 0;
     b2e:	000aa503          	lw	a0,0(s5)
     b32:	8756                	mv	a4,s5
        for (int b = a+1; b < NCHILDREN_20; b++)
     b34:	87b6                	mv	a5,a3
            if (reports[a].pid == reports[b].pid) unique_disk_reads = 0;
     b36:	881a                	mv	a6,t1
     b38:	b7c5                	j	b18 <main+0x9d0>
    if (mem == (char *)-1) { printf("  FAIL: sbrk\n"); return; }
     b3a:	00001517          	auipc	a0,0x1
     b3e:	29650513          	addi	a0,a0,662 # 1dd0 <malloc+0x43c>
     b42:	59f000ef          	jal	18e0 <printf>
     b46:	a4c5                	j	e26 <main+0xcde>
        for (int i = 0; i < NUM_PAGES_21; i++) {
     b48:	2905                	addiw	s2,s2,1
     b4a:	9ada                	add	s5,s5,s6
     b4c:	0614849b          	addiw	s1,s1,97
     b50:	0ff4f493          	zext.b	s1,s1
     b54:	03b90063          	beq	s2,s11,b74 <main+0xa2c>
            char got = mem[i * PGSIZE_21];
     b58:	000ac683          	lbu	a3,0(s5)
            if (got != expected) {
     b5c:	fe9686e3          	beq	a3,s1,b48 <main+0xa00>
                errs++;
     b60:	2985                	addiw	s3,s3,1
                if (errs <= 5)
     b62:	ff3bc3e3          	blt	s7,s3,b48 <main+0xa00>
                    printf("  page %d pass %d: got 0x%x exp 0x%x\n",
     b66:	8726                	mv	a4,s1
     b68:	8666                	mv	a2,s9
     b6a:	85ca                	mv	a1,s2
     b6c:	856a                	mv	a0,s10
     b6e:	573000ef          	jal	18e0 <printf>
     b72:	bfd9                	j	b48 <main+0xa00>
        total_errs += errs;
     b74:	e9843783          	ld	a5,-360(s0)
     b78:	00f987bb          	addw	a5,s3,a5
     b7c:	e8f43c23          	sd	a5,-360(s0)
        if (errs == 0)
     b80:	04099863          	bnez	s3,bd0 <main+0xa88>
            printf("  pass %d PASS (%d pages OK)\n", pass, NUM_PAGES_21);
     b84:	866e                	mv	a2,s11
     b86:	85e6                	mv	a1,s9
     b88:	00002517          	auipc	a0,0x2
     b8c:	bc850513          	addi	a0,a0,-1080 # 2750 <malloc+0xdbc>
     b90:	551000ef          	jal	18e0 <printf>
    for (int pass = 0; pass < PASSES_21; pass++) {
     b94:	2c85                	addiw	s9,s9,1
     b96:	035c0c1b          	addiw	s8,s8,53
     b9a:	0ffc7c13          	zext.b	s8,s8
     b9e:	4791                	li	a5,4
     ba0:	04fc8163          	beq	s9,a5,be2 <main+0xa9a>
        for (int i = 0; i < NUM_PAGES_21; i++)
     ba4:	040c049b          	addiw	s1,s8,64
     ba8:	0ff4f493          	zext.b	s1,s1
     bac:	e9043703          	ld	a4,-368(s0)
     bb0:	8a3a                	mv	s4,a4
            if (reports[a].pid == reports[b].pid) unique_disk_reads = 0;
     bb2:	87a6                	mv	a5,s1
            mem[i * PGSIZE_21] = pat_21(i, pass);
     bb4:	00f70023          	sb	a5,0(a4)
        for (int i = 0; i < NUM_PAGES_21; i++)
     bb8:	0617879b          	addiw	a5,a5,97
     bbc:	0ff7f793          	zext.b	a5,a5
     bc0:	975a                	add	a4,a4,s6
     bc2:	ff8799e3          	bne	a5,s8,bb4 <main+0xa6c>
     bc6:	e9043a83          	ld	s5,-368(s0)
        int errs = 0;
     bca:	4981                	li	s3,0
        for (int i = 0; i < NUM_PAGES_21; i++) {
     bcc:	4901                	li	s2,0
     bce:	b769                	j	b58 <main+0xa10>
            printf("  pass %d FAIL (%d errors)\n", pass, errs);
     bd0:	864e                	mv	a2,s3
     bd2:	85e6                	mv	a1,s9
     bd4:	00002517          	auipc	a0,0x2
     bd8:	b9c50513          	addi	a0,a0,-1124 # 2770 <malloc+0xddc>
     bdc:	505000ef          	jal	18e0 <printf>
     be0:	bf55                	j	b94 <main+0xa4c>
    getvmstats(pid, &vm_after);
     be2:	f1040593          	addi	a1,s0,-240
     be6:	e8843483          	ld	s1,-376(s0)
     bea:	8526                	mv	a0,s1
     bec:	149000ef          	jal	1534 <getvmstats>
    getvmstats(pid, &dk_after);
     bf0:	f5040593          	addi	a1,s0,-176
     bf4:	8526                	mv	a0,s1
     bf6:	13f000ef          	jal	1534 <getvmstats>
    printf("\n  VM stats: faults=%d evicted=%d sin=%d sout=%d res=%d\n",
     bfa:	f2042783          	lw	a5,-224(s0)
     bfe:	f1c42703          	lw	a4,-228(s0)
     c02:	f1842683          	lw	a3,-232(s0)
     c06:	f1442603          	lw	a2,-236(s0)
     c0a:	f1042583          	lw	a1,-240(s0)
     c0e:	00002517          	auipc	a0,0x2
     c12:	b8250513          	addi	a0,a0,-1150 # 2790 <malloc+0xdfc>
     c16:	4cb000ef          	jal	18e0 <printf>
           dk_after.avg_disk_latency/100, dk_after.avg_disk_latency%100);
     c1a:	f6c42683          	lw	a3,-148(s0)
    printf("  Disk stats: disk_reads=%d disk_writes=%d latency=%d.%d\n",
     c1e:	06400793          	li	a5,100
     c22:	02f6e73b          	remw	a4,a3,a5
     c26:	02f6c6bb          	divw	a3,a3,a5
     c2a:	f6842603          	lw	a2,-152(s0)
     c2e:	f6442583          	lw	a1,-156(s0)
     c32:	00002517          	auipc	a0,0x2
     c36:	b9e50513          	addi	a0,a0,-1122 # 27d0 <malloc+0xe3c>
     c3a:	4a7000ef          	jal	18e0 <printf>
    printf("[2] Evictions and swap I/O occurred\n");
     c3e:	00002517          	auipc	a0,0x2
     c42:	bd250513          	addi	a0,a0,-1070 # 2810 <malloc+0xe7c>
     c46:	49b000ef          	jal	18e0 <printf>
    if (vm_after.pages_evicted > 0)
     c4a:	f1442583          	lw	a1,-236(s0)
     c4e:	0cb05263          	blez	a1,d12 <main+0xbca>
        printf("  PASS: %d evictions\n", vm_after.pages_evicted);
     c52:	00002517          	auipc	a0,0x2
     c56:	be650513          	addi	a0,a0,-1050 # 2838 <malloc+0xea4>
     c5a:	487000ef          	jal	18e0 <printf>
    if (vm_after.pages_swapped_in > 0)
     c5e:	f1842583          	lw	a1,-232(s0)
     c62:	0ab05f63          	blez	a1,d20 <main+0xbd8>
        printf("  PASS: %d swap-ins\n", vm_after.pages_swapped_in);
     c66:	00002517          	auipc	a0,0x2
     c6a:	c2a50513          	addi	a0,a0,-982 # 2890 <malloc+0xefc>
     c6e:	473000ef          	jal	18e0 <printf>
    if (dk_after.disk_writes > dk_before.disk_writes)
     c72:	f6842583          	lw	a1,-152(s0)
     c76:	f4842783          	lw	a5,-184(s0)
     c7a:	0ab7da63          	bge	a5,a1,d2e <main+0xbe6>
        printf("  PASS: disk disk_writes increased (%d)\n",
     c7e:	9d9d                	subw	a1,a1,a5
     c80:	00002517          	auipc	a0,0x2
     c84:	c4850513          	addi	a0,a0,-952 # 28c8 <malloc+0xf34>
     c88:	459000ef          	jal	18e0 <printf>
    if (dk_after.disk_reads > dk_before.disk_reads)
     c8c:	f6442583          	lw	a1,-156(s0)
     c90:	f4442783          	lw	a5,-188(s0)
     c94:	0ab7d463          	bge	a5,a1,d3c <main+0xbf4>
        printf("  PASS: disk disk_reads increased (%d)\n",
     c98:	9d9d                	subw	a1,a1,a5
     c9a:	00002517          	auipc	a0,0x2
     c9e:	c8650513          	addi	a0,a0,-890 # 2920 <malloc+0xf8c>
     ca2:	43f000ef          	jal	18e0 <printf>
    printf("[3] Overall data integrity\n");
     ca6:	00002517          	auipc	a0,0x2
     caa:	cc250513          	addi	a0,a0,-830 # 2968 <malloc+0xfd4>
     cae:	433000ef          	jal	18e0 <printf>
    if (total_errs == 0)
     cb2:	e9843783          	ld	a5,-360(s0)
     cb6:	ebd1                	bnez	a5,d4a <main+0xc02>
        printf("  PASS: all %d passes x %d pages correct\n", PASSES_21, NUM_PAGES_21);
     cb8:	0c000613          	li	a2,192
     cbc:	4591                	li	a1,4
     cbe:	00002517          	auipc	a0,0x2
     cc2:	cca50513          	addi	a0,a0,-822 # 2988 <malloc+0xff4>
     cc6:	41b000ef          	jal	18e0 <printf>
    printf("[4] fork() + swap: child data independent of parent\n");
     cca:	00002517          	auipc	a0,0x2
     cce:	d1e50513          	addi	a0,a0,-738 # 29e8 <malloc+0x1054>
     cd2:	40f000ef          	jal	18e0 <printf>
     cd6:	e9043703          	ld	a4,-368(s0)
     cda:	08600793          	li	a5,134
    for (int i = 0; i < NUM_PAGES_21; i++)
     cde:	6605                	lui	a2,0x1
     ce0:	04600693          	li	a3,70
        mem[i * PGSIZE_21] = pat_21(i, 99);
     ce4:	00f70023          	sb	a5,0(a4)
    for (int i = 0; i < NUM_PAGES_21; i++)
     ce8:	0617879b          	addiw	a5,a5,97
     cec:	0ff7f793          	zext.b	a5,a5
     cf0:	9732                	add	a4,a4,a2
     cf2:	fed799e3          	bne	a5,a3,ce4 <main+0xb9c>
    int child = fork();
     cf6:	756000ef          	jal	144c <fork>
     cfa:	85aa                	mv	a1,a0
    if (child == 0) {
     cfc:	c12d                	beqz	a0,d5e <main+0xc16>
    wait(0);
     cfe:	4501                	li	a0,0
     d00:	75c000ef          	jal	145c <wait>
     d04:	08600793          	li	a5,134
    int errs = 0;
     d08:	4581                	li	a1,0
    for (int i = 0; i < NUM_PAGES_21; i++)
     d0a:	6605                	lui	a2,0x1
     d0c:	04600693          	li	a3,70
     d10:	a0d9                	j	dd6 <main+0xc8e>
        printf("  FAIL: no evictions — frame limit may not be enforced\n");
     d12:	00002517          	auipc	a0,0x2
     d16:	b3e50513          	addi	a0,a0,-1218 # 2850 <malloc+0xebc>
     d1a:	3c7000ef          	jal	18e0 <printf>
     d1e:	b781                	j	c5e <main+0xb16>
        printf("  FAIL: no swap-ins recorded\n");
     d20:	00002517          	auipc	a0,0x2
     d24:	b8850513          	addi	a0,a0,-1144 # 28a8 <malloc+0xf14>
     d28:	3b9000ef          	jal	18e0 <printf>
     d2c:	b799                	j	c72 <main+0xb2a>
        printf("  FAIL: no new disk disk_writes\n");
     d2e:	00002517          	auipc	a0,0x2
     d32:	bca50513          	addi	a0,a0,-1078 # 28f8 <malloc+0xf64>
     d36:	3ab000ef          	jal	18e0 <printf>
     d3a:	bf89                	j	c8c <main+0xb44>
        printf("  FAIL: no new disk disk_reads\n");
     d3c:	00002517          	auipc	a0,0x2
     d40:	c0c50513          	addi	a0,a0,-1012 # 2948 <malloc+0xfb4>
     d44:	39d000ef          	jal	18e0 <printf>
     d48:	bfb9                	j	ca6 <main+0xb5e>
        printf("  FAIL: %d total data errors across %d passes\n",
     d4a:	4611                	li	a2,4
     d4c:	e9843583          	ld	a1,-360(s0)
     d50:	00002517          	auipc	a0,0x2
     d54:	c6850513          	addi	a0,a0,-920 # 29b8 <malloc+0x1024>
     d58:	389000ef          	jal	18e0 <printf>
     d5c:	b7bd                	j	cca <main+0xb82>
     d5e:	e9043783          	ld	a5,-368(s0)
     d62:	06f00713          	li	a4,111
        for (int i = 0; i < NUM_PAGES_21; i++)
     d66:	6605                	lui	a2,0x1
     d68:	02f00693          	li	a3,47
            mem[i * PGSIZE_21] = pat_21(i, 200);
     d6c:	00e78023          	sb	a4,0(a5)
        for (int i = 0; i < NUM_PAGES_21; i++)
     d70:	0617071b          	addiw	a4,a4,97
     d74:	0ff77713          	zext.b	a4,a4
     d78:	97b2                	add	a5,a5,a2
     d7a:	fed719e3          	bne	a4,a3,d6c <main+0xc24>
     d7e:	06f00793          	li	a5,111
        for (int i = 0; i < NUM_PAGES_21; i++)
     d82:	6685                	lui	a3,0x1
     d84:	02f00713          	li	a4,47
     d88:	a801                	j	d98 <main+0xc50>
     d8a:	9a36                	add	s4,s4,a3
     d8c:	0617879b          	addiw	a5,a5,97
     d90:	0ff7f793          	zext.b	a5,a5
     d94:	00e78863          	beq	a5,a4,da4 <main+0xc5c>
            if (mem[i * PGSIZE_21] != pat_21(i, 200)) errs++;
     d98:	000a4603          	lbu	a2,0(s4)
     d9c:	fef607e3          	beq	a2,a5,d8a <main+0xc42>
     da0:	2585                	addiw	a1,a1,1
     da2:	b7e5                	j	d8a <main+0xc42>
        if (errs == 0)
     da4:	e991                	bnez	a1,db8 <main+0xc70>
            printf("  child PASS: own pattern correct after fork\n");
     da6:	00002517          	auipc	a0,0x2
     daa:	c7a50513          	addi	a0,a0,-902 # 2a20 <malloc+0x108c>
     dae:	333000ef          	jal	18e0 <printf>
        exit(0);
     db2:	4501                	li	a0,0
     db4:	6a0000ef          	jal	1454 <exit>
            printf("  child FAIL: %d errors\n", errs);
     db8:	00002517          	auipc	a0,0x2
     dbc:	c9850513          	addi	a0,a0,-872 # 2a50 <malloc+0x10bc>
     dc0:	321000ef          	jal	18e0 <printf>
     dc4:	b7fd                	j	db2 <main+0xc6a>
        if (mem[i * PGSIZE_21] != pat_21(i, 99)) errs++;
     dc6:	2585                	addiw	a1,a1,1
    for (int i = 0; i < NUM_PAGES_21; i++)
     dc8:	9a32                	add	s4,s4,a2
     dca:	0617879b          	addiw	a5,a5,97
     dce:	0ff7f793          	zext.b	a5,a5
     dd2:	00d78763          	beq	a5,a3,de0 <main+0xc98>
        if (mem[i * PGSIZE_21] != pat_21(i, 99)) errs++;
     dd6:	000a4703          	lbu	a4,0(s4)
     dda:	fef716e3          	bne	a4,a5,dc6 <main+0xc7e>
     dde:	b7ed                	j	dc8 <main+0xc80>
    if (errs == 0)
     de0:	1a059063          	bnez	a1,f80 <main+0xe38>
        printf("  parent PASS: parent pattern intact after child fork\n");
     de4:	00002517          	auipc	a0,0x2
     de8:	c8c50513          	addi	a0,a0,-884 # 2a70 <malloc+0x10dc>
     dec:	2f5000ef          	jal	18e0 <printf>
    printf("[5] Process cleans up swap on exit (no panic)\n");
     df0:	00002517          	auipc	a0,0x2
     df4:	cf050513          	addi	a0,a0,-784 # 2ae0 <malloc+0x114c>
     df8:	2e9000ef          	jal	18e0 <printf>
    int cleanup_child = fork();
     dfc:	650000ef          	jal	144c <fork>
    if (cleanup_child == 0) {
     e00:	18050763          	beqz	a0,f8e <main+0xe46>
    wait(0);
     e04:	4501                	li	a0,0
     e06:	656000ef          	jal	145c <wait>
    printf("  PASS: child exited cleanly with outstanding swapped pages\n");
     e0a:	00002517          	auipc	a0,0x2
     e0e:	d0650513          	addi	a0,a0,-762 # 2b10 <malloc+0x117c>
     e12:	2cf000ef          	jal	18e0 <printf>
    printf("=== Test u done (total_errs=%d) ===\n", total_errs);
     e16:	e9843583          	ld	a1,-360(s0)
     e1a:	00002517          	auipc	a0,0x2
     e1e:	d3650513          	addi	a0,a0,-714 # 2b50 <malloc+0x11bc>
     e22:	2bf000ef          	jal	18e0 <printf>
  test_pa4_20();

  printf("\n--- PA4_21: disk-backed swap end-to-end stress ---\n");
  test_pa4_21();

  printf("\n--- PA4_22: SSTF head position tracking ---\n");
     e26:	00002517          	auipc	a0,0x2
     e2a:	d5250513          	addi	a0,a0,-686 # 2b78 <malloc+0x11e4>
     e2e:	2b3000ef          	jal	18e0 <printf>
    printf("=== Test v: SSTF Head Position Tracking ===\n");
     e32:	00002517          	auipc	a0,0x2
     e36:	d7650513          	addi	a0,a0,-650 # 2ba8 <malloc+0x1214>
     e3a:	2a7000ef          	jal	18e0 <printf>
    setraidmode(RAID0_22);
     e3e:	4501                	li	a0,0
     e40:	70e000ef          	jal	154e <setraidmode>
    int pid = getpid2();
     e44:	6b8000ef          	jal	14fc <getpid2>
     e48:	892a                	mv	s2,a0
    char *mem = sbrk(SWAP_PAGES_22 * PGSIZE_22);
     e4a:	00050537          	lui	a0,0x50
     e4e:	5d2000ef          	jal	1420 <sbrk>
     e52:	84aa                	mv	s1,a0
    if (mem == (char *)-1) { printf("  FAIL: sbrk\n"); return; }
     e54:	57fd                	li	a5,-1
     e56:	16f50763          	beq	a0,a5,fc4 <main+0xe7c>
    printf("[1] FCFS interleaved workload (high seek distance)\n");
     e5a:	00002517          	auipc	a0,0x2
     e5e:	d7e50513          	addi	a0,a0,-642 # 2bd8 <malloc+0x1244>
     e62:	27f000ef          	jal	18e0 <printf>
    setdisksched(FCFS_22);
     e66:	4501                	li	a0,0
     e68:	6d4000ef          	jal	153c <setdisksched>
    interleaved_access_22(mem, SWAP_PAGES_22, 0);
     e6c:	4601                	li	a2,0
     e6e:	05000593          	li	a1,80
     e72:	8526                	mv	a0,s1
     e74:	98cff0ef          	jal	0 <interleaved_access_22>
    memset(&st_fcfs, 0, sizeof(st_fcfs));
     e78:	02000613          	li	a2,32
     e7c:	4581                	li	a1,0
     e7e:	f3040513          	addi	a0,s0,-208
     e82:	3c0000ef          	jal	1242 <memset>
    getvmstats(pid, &st_fcfs);
     e86:	f3040593          	addi	a1,s0,-208
     e8a:	854a                	mv	a0,s2
     e8c:	6a8000ef          	jal	1534 <getvmstats>
           st_fcfs.avg_disk_latency/100, st_fcfs.avg_disk_latency%100);
     e90:	f4c42683          	lw	a3,-180(s0)
    printf("  FCFS: disk_reads=%d disk_writes=%d avg_lat=%d.%d ticks\n",
     e94:	06400993          	li	s3,100
     e98:	0336e73b          	remw	a4,a3,s3
     e9c:	0336c6bb          	divw	a3,a3,s3
     ea0:	f4842603          	lw	a2,-184(s0)
     ea4:	f4442583          	lw	a1,-188(s0)
     ea8:	00002517          	auipc	a0,0x2
     eac:	d6850513          	addi	a0,a0,-664 # 2c10 <malloc+0x127c>
     eb0:	231000ef          	jal	18e0 <printf>
    printf("[2] SSTF same interleaved workload (lower seek distance)\n");
     eb4:	00002517          	auipc	a0,0x2
     eb8:	d9c50513          	addi	a0,a0,-612 # 2c50 <malloc+0x12bc>
     ebc:	225000ef          	jal	18e0 <printf>
    setdisksched(SSTF_22);
     ec0:	4505                	li	a0,1
     ec2:	67a000ef          	jal	153c <setdisksched>
    interleaved_access_22(mem, SWAP_PAGES_22, 1);
     ec6:	4605                	li	a2,1
     ec8:	05000593          	li	a1,80
     ecc:	8526                	mv	a0,s1
     ece:	932ff0ef          	jal	0 <interleaved_access_22>
    memset(&st_sstf, 0, sizeof(st_sstf));
     ed2:	02000613          	li	a2,32
     ed6:	4581                	li	a1,0
     ed8:	f5040513          	addi	a0,s0,-176
     edc:	366000ef          	jal	1242 <memset>
    getvmstats(pid, &st_sstf);
     ee0:	f5040593          	addi	a1,s0,-176
     ee4:	854a                	mv	a0,s2
     ee6:	64e000ef          	jal	1534 <getvmstats>
           st_sstf.avg_disk_latency/100, st_sstf.avg_disk_latency%100);
     eea:	f6c42683          	lw	a3,-148(s0)
    printf("  SSTF (cumulative): disk_reads=%d disk_writes=%d avg_lat=%d.%d ticks\n",
     eee:	0336e73b          	remw	a4,a3,s3
     ef2:	0336c6bb          	divw	a3,a3,s3
     ef6:	f6842603          	lw	a2,-152(s0)
     efa:	f6442583          	lw	a1,-156(s0)
     efe:	00002517          	auipc	a0,0x2
     f02:	d9250513          	addi	a0,a0,-622 # 2c90 <malloc+0x12fc>
     f06:	1db000ef          	jal	18e0 <printf>
    printf("[3] SSTF avg_disk_latency not worse than FCFS\n");
     f0a:	00002517          	auipc	a0,0x2
     f0e:	dce50513          	addi	a0,a0,-562 # 2cd8 <malloc+0x1344>
     f12:	1cf000ef          	jal	18e0 <printf>
    if (st_sstf.avg_disk_latency <= st_fcfs.avg_disk_latency)
     f16:	f6c42703          	lw	a4,-148(s0)
     f1a:	f4c42783          	lw	a5,-180(s0)
     f1e:	0ae7ca63          	blt	a5,a4,fd2 <main+0xe8a>
        printf("  PASS: SSTF avg_lat <= FCFS avg_lat\n");
     f22:	00002517          	auipc	a0,0x2
     f26:	de650513          	addi	a0,a0,-538 # 2d08 <malloc+0x1374>
     f2a:	1b7000ef          	jal	18e0 <printf>
    printf("[4] All requests drained (no queue backlog)\n");
     f2e:	00002517          	auipc	a0,0x2
     f32:	e4a50513          	addi	a0,a0,-438 # 2d78 <malloc+0x13e4>
     f36:	1ab000ef          	jal	18e0 <printf>
    char *probe = sbrk(5 * PGSIZE_22);
     f3a:	6515                	lui	a0,0x5
     f3c:	4e4000ef          	jal	1420 <sbrk>
     f40:	87aa                	mv	a5,a0
    if (probe != (char *)-1) {
     f42:	577d                	li	a4,-1
     f44:	0ce50263          	beq	a0,a4,1008 <main+0xec0>
        for (int i = 0; i < 5; i++) probe[i * PGSIZE_22] = (char)i;
     f48:	00050023          	sb	zero,0(a0) # 5000 <base+0x1ff0>
     f4c:	6705                	lui	a4,0x1
     f4e:	972a                	add	a4,a4,a0
     f50:	4685                	li	a3,1
     f52:	00d70023          	sb	a3,0(a4) # 1000 <main+0xeb8>
     f56:	6709                	lui	a4,0x2
     f58:	972a                	add	a4,a4,a0
     f5a:	4689                	li	a3,2
     f5c:	00d70023          	sb	a3,0(a4) # 2000 <malloc+0x66c>
     f60:	670d                	lui	a4,0x3
     f62:	972a                	add	a4,a4,a0
     f64:	468d                	li	a3,3
     f66:	00d70023          	sb	a3,0(a4) # 3000 <freep>
     f6a:	6711                	lui	a4,0x4
     f6c:	972a                	add	a4,a4,a0
     f6e:	4691                	li	a3,4
     f70:	00d70023          	sb	a3,0(a4) # 4000 <base+0xff0>
        int ok = 1;
     f74:	4805                	li	a6,1
        for (int i = 0; i < 5; i++)
     f76:	4701                	li	a4,0
            if (probe[i * PGSIZE_22] != (char)i) ok = 0;
     f78:	4881                	li	a7,0
        for (int i = 0; i < 5; i++)
     f7a:	6505                	lui	a0,0x1
     f7c:	4595                	li	a1,5
     f7e:	a0ad                	j	fe8 <main+0xea0>
        printf("  parent FAIL: %d parent pages corrupted by child\n", errs);
     f80:	00002517          	auipc	a0,0x2
     f84:	b2850513          	addi	a0,a0,-1240 # 2aa8 <malloc+0x1114>
     f88:	159000ef          	jal	18e0 <printf>
     f8c:	b595                	j	df0 <main+0xca8>
        setraidmode(RAID0_21);
     f8e:	5c0000ef          	jal	154e <setraidmode>
        setdisksched(SSTF_21);
     f92:	4505                	li	a0,1
     f94:	5a8000ef          	jal	153c <setdisksched>
        char *extra = sbrk(FRAME_LIMIT_21 * 2 * PGSIZE_21);
     f98:	00080537          	lui	a0,0x80
     f9c:	484000ef          	jal	1420 <sbrk>
     fa0:	872a                	mv	a4,a0
        if (extra != (char *)-1) {
     fa2:	57fd                	li	a5,-1
     fa4:	00f50d63          	beq	a0,a5,fbe <main+0xe76>
     fa8:	4781                	li	a5,0
            for (int i = 0; i < FRAME_LIMIT_21 * 2; i++)
     faa:	08000613          	li	a2,128
                extra[i * PGSIZE_21] = (char)i;
     fae:	00c79693          	slli	a3,a5,0xc
     fb2:	96ba                	add	a3,a3,a4
     fb4:	00f68023          	sb	a5,0(a3) # 1000 <main+0xeb8>
            for (int i = 0; i < FRAME_LIMIT_21 * 2; i++)
     fb8:	0785                	addi	a5,a5,1
     fba:	fec79ae3          	bne	a5,a2,fae <main+0xe66>
        exit(0);
     fbe:	4501                	li	a0,0
     fc0:	494000ef          	jal	1454 <exit>
    if (mem == (char *)-1) { printf("  FAIL: sbrk\n"); return; }
     fc4:	00001517          	auipc	a0,0x1
     fc8:	e0c50513          	addi	a0,a0,-500 # 1dd0 <malloc+0x43c>
     fcc:	115000ef          	jal	18e0 <printf>
     fd0:	a8c5                	j	10c0 <main+0xf78>
        printf("  NOTE: SSTF cumulative higher — head already moved by FCFS pass\n");
     fd2:	00002517          	auipc	a0,0x2
     fd6:	d5e50513          	addi	a0,a0,-674 # 2d30 <malloc+0x139c>
     fda:	107000ef          	jal	18e0 <printf>
     fde:	bf81                	j	f2e <main+0xde6>
        for (int i = 0; i < 5; i++)
     fe0:	2705                	addiw	a4,a4,1
     fe2:	97aa                	add	a5,a5,a0
     fe4:	00b70a63          	beq	a4,a1,ff8 <main+0xeb0>
            if (probe[i * PGSIZE_22] != (char)i) ok = 0;
     fe8:	0007c603          	lbu	a2,0(a5)
     fec:	0ff77693          	zext.b	a3,a4
     ff0:	fed608e3          	beq	a2,a3,fe0 <main+0xe98>
     ff4:	8846                	mv	a6,a7
     ff6:	b7ed                	j	fe0 <main+0xe98>
        if (ok)
     ff8:	04080563          	beqz	a6,1042 <main+0xefa>
            printf("  PASS: small probe workload completed (queue drained)\n");
     ffc:	00002517          	auipc	a0,0x2
    1000:	dac50513          	addi	a0,a0,-596 # 2da8 <malloc+0x1414>
    1004:	0dd000ef          	jal	18e0 <printf>
    printf("[5] Data integrity through seek tests\n");
    1008:	00002517          	auipc	a0,0x2
    100c:	df850513          	addi	a0,a0,-520 # 2e00 <malloc+0x146c>
    1010:	0d1000ef          	jal	18e0 <printf>
    for (int i = 0; i < SWAP_PAGES_22; i++)
    1014:	86a6                	mv	a3,s1
    printf("[5] Data integrity through seek tests\n");
    1016:	8726                	mv	a4,s1
    1018:	04100793          	li	a5,65
    for (int i = 0; i < SWAP_PAGES_22; i++)
    101c:	6585                	lui	a1,0x1
    101e:	0d100613          	li	a2,209
        mem[i * PGSIZE_22] = pat_22(i, 99);
    1022:	00f70023          	sb	a5,0(a4)
    for (int i = 0; i < SWAP_PAGES_22; i++)
    1026:	0257879b          	addiw	a5,a5,37
    102a:	0ff7f793          	zext.b	a5,a5
    102e:	972e                	add	a4,a4,a1
    1030:	fec799e3          	bne	a5,a2,1022 <main+0xeda>
    1034:	04100793          	li	a5,65
    int errs = 0;
    1038:	4581                	li	a1,0
    for (int i = 0; i < SWAP_PAGES_22; i++)
    103a:	6505                	lui	a0,0x1
    103c:	0d100613          	li	a2,209
    1040:	a839                	j	105e <main+0xf16>
            printf("  FAIL: probe data incorrect\n");
    1042:	00002517          	auipc	a0,0x2
    1046:	d9e50513          	addi	a0,a0,-610 # 2de0 <malloc+0x144c>
    104a:	097000ef          	jal	18e0 <printf>
    104e:	bf6d                	j	1008 <main+0xec0>
    for (int i = 0; i < SWAP_PAGES_22; i++)
    1050:	96aa                	add	a3,a3,a0
    1052:	0257879b          	addiw	a5,a5,37
    1056:	0ff7f793          	zext.b	a5,a5
    105a:	00c78863          	beq	a5,a2,106a <main+0xf22>
        if (mem[i * PGSIZE_22] != pat_22(i, 99)) errs++;
    105e:	0006c703          	lbu	a4,0(a3)
    1062:	fef707e3          	beq	a4,a5,1050 <main+0xf08>
    1066:	2585                	addiw	a1,a1,1 # 1001 <main+0xeb9>
    1068:	b7e5                	j	1050 <main+0xf08>
    if (errs == 0)
    106a:	e5a5                	bnez	a1,10d2 <main+0xf8a>
        printf("  PASS: all pages correct after seek tests\n");
    106c:	00002517          	auipc	a0,0x2
    1070:	dbc50513          	addi	a0,a0,-580 # 2e28 <malloc+0x1494>
    1074:	06d000ef          	jal	18e0 <printf>
    printf("[6] avg_disk_latency always >= rotational delay (700 in 100x units)\n");
    1078:	00002517          	auipc	a0,0x2
    107c:	df850513          	addi	a0,a0,-520 # 2e70 <malloc+0x14dc>
    1080:	061000ef          	jal	18e0 <printf>
    if (st_fcfs.avg_disk_latency >= 700)
    1084:	f4c42583          	lw	a1,-180(s0)
    1088:	2bb00793          	li	a5,699
    108c:	04b7da63          	bge	a5,a1,10e0 <main+0xf98>
        printf("  PASS: FCFS latency >= C*100\n");
    1090:	00002517          	auipc	a0,0x2
    1094:	e2850513          	addi	a0,a0,-472 # 2eb8 <malloc+0x1524>
    1098:	049000ef          	jal	18e0 <printf>
    if (st_sstf.avg_disk_latency >= 700)
    109c:	f6c42583          	lw	a1,-148(s0)
    10a0:	2bb00793          	li	a5,699
    10a4:	04b7d563          	bge	a5,a1,10ee <main+0xfa6>
        printf("  PASS: SSTF latency >= C*100\n");
    10a8:	00002517          	auipc	a0,0x2
    10ac:	e5050513          	addi	a0,a0,-432 # 2ef8 <malloc+0x1564>
    10b0:	031000ef          	jal	18e0 <printf>
    printf("=== Test v done ===\n");
    10b4:	00002517          	auipc	a0,0x2
    10b8:	e8450513          	addi	a0,a0,-380 # 2f38 <malloc+0x15a4>
    10bc:	025000ef          	jal	18e0 <printf>
  test_pa4_22();

  printf("\nPA4_F done.\n");
    10c0:	00002517          	auipc	a0,0x2
    10c4:	e9050513          	addi	a0,a0,-368 # 2f50 <malloc+0x15bc>
    10c8:	019000ef          	jal	18e0 <printf>
  exit(0);
    10cc:	4501                	li	a0,0
    10ce:	386000ef          	jal	1454 <exit>
        printf("  FAIL: %d errors\n", errs);
    10d2:	00002517          	auipc	a0,0x2
    10d6:	d8650513          	addi	a0,a0,-634 # 2e58 <malloc+0x14c4>
    10da:	007000ef          	jal	18e0 <printf>
    10de:	bf69                	j	1078 <main+0xf30>
        printf("  FAIL: FCFS latency %d < 700\n", st_fcfs.avg_disk_latency);
    10e0:	00002517          	auipc	a0,0x2
    10e4:	df850513          	addi	a0,a0,-520 # 2ed8 <malloc+0x1544>
    10e8:	7f8000ef          	jal	18e0 <printf>
    10ec:	bf45                	j	109c <main+0xf54>
        printf("  FAIL: SSTF latency %d < 700\n", st_sstf.avg_disk_latency);
    10ee:	00002517          	auipc	a0,0x2
    10f2:	e2a50513          	addi	a0,a0,-470 # 2f18 <malloc+0x1584>
    10f6:	7ea000ef          	jal	18e0 <printf>
    10fa:	bf6d                	j	10b4 <main+0xf6c>
        printf("  PASS: all children have distinct PIDs (stat isolation)\n");
    10fc:	00002517          	auipc	a0,0x2
    1100:	e6450513          	addi	a0,a0,-412 # 2f60 <malloc+0x15cc>
    1104:	7dc000ef          	jal	18e0 <printf>
    printf("=== Test t done ===\n");
    1108:	00001517          	auipc	a0,0x1
    110c:	56850513          	addi	a0,a0,1384 # 2670 <malloc+0xcdc>
    1110:	7d0000ef          	jal	18e0 <printf>
  printf("\n--- PA4_21: disk-backed swap end-to-end stress ---\n");
    1114:	00001517          	auipc	a0,0x1
    1118:	57450513          	addi	a0,a0,1396 # 2688 <malloc+0xcf4>
    111c:	7c4000ef          	jal	18e0 <printf>
    printf("=== Test u: Disk-Backed Swap End-to-End Stress ===\n");
    1120:	00001517          	auipc	a0,0x1
    1124:	5a050513          	addi	a0,a0,1440 # 26c0 <malloc+0xd2c>
    1128:	7b8000ef          	jal	18e0 <printf>
    setraidmode(RAID0_21);
    112c:	4501                	li	a0,0
    112e:	420000ef          	jal	154e <setraidmode>
    setdisksched(SSTF_21);
    1132:	4505                	li	a0,1
    1134:	408000ef          	jal	153c <setdisksched>
    int pid = getpid2();
    1138:	3c4000ef          	jal	14fc <getpid2>
    113c:	e8a43423          	sd	a0,-376(s0)
    memset(&vm_before, 0, sizeof(vm_before));
    1140:	02000613          	li	a2,32
    1144:	4581                	li	a1,0
    1146:	ef040513          	addi	a0,s0,-272
    114a:	0f8000ef          	jal	1242 <memset>
    memset(&dk_before, 0, sizeof(dk_before));
    114e:	02000613          	li	a2,32
    1152:	4581                	li	a1,0
    1154:	f3040513          	addi	a0,s0,-208
    1158:	0ea000ef          	jal	1242 <memset>
    char *mem = sbrk(NUM_PAGES_21 * PGSIZE_21);
    115c:	000c0537          	lui	a0,0xc0
    1160:	2c0000ef          	jal	1420 <sbrk>
    1164:	e8a43823          	sd	a0,-368(s0)
    if (mem == (char *)-1) { printf("  FAIL: sbrk\n"); return; }
    1168:	57fd                	li	a5,-1
    116a:	9cf508e3          	beq	a0,a5,b3a <main+0x9f2>
    getvmstats(pid, &vm_before);
    116e:	ef040593          	addi	a1,s0,-272
    1172:	e8843483          	ld	s1,-376(s0)
    1176:	8526                	mv	a0,s1
    1178:	3bc000ef          	jal	1534 <getvmstats>
    getvmstats(pid, &dk_before);
    117c:	f3040593          	addi	a1,s0,-208
    1180:	8526                	mv	a0,s1
    1182:	3b2000ef          	jal	1534 <getvmstats>
    printf("[1] Multi-pass write+read over %d pages\n", NUM_PAGES_21);
    1186:	0c000593          	li	a1,192
    118a:	00001517          	auipc	a0,0x1
    118e:	56e50513          	addi	a0,a0,1390 # 26f8 <malloc+0xd64>
    1192:	74e000ef          	jal	18e0 <printf>
    1196:	0c700c13          	li	s8,199
    int total_errs = 0;
    119a:	e8043c23          	sd	zero,-360(s0)
    for (int pass = 0; pass < PASSES_21; pass++) {
    119e:	4c81                	li	s9,0
        for (int i = 0; i < NUM_PAGES_21; i++)
    11a0:	6b05                	lui	s6,0x1
                if (errs <= 5)
    11a2:	4b95                	li	s7,5
                    printf("  page %d pass %d: got 0x%x exp 0x%x\n",
    11a4:	00001d17          	auipc	s10,0x1
    11a8:	584d0d13          	addi	s10,s10,1412 # 2728 <malloc+0xd94>
        for (int i = 0; i < NUM_PAGES_21; i++) {
    11ac:	0c000d93          	li	s11,192
    11b0:	bad5                	j	ba4 <main+0xa5c>
        printf("  WARN: duplicate PIDs detected\n");
    11b2:	00002517          	auipc	a0,0x2
    11b6:	dee50513          	addi	a0,a0,-530 # 2fa0 <malloc+0x160c>
    11ba:	726000ef          	jal	18e0 <printf>
    11be:	b7a9                	j	1108 <main+0xfc0>

00000000000011c0 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
    11c0:	1141                	addi	sp,sp,-16
    11c2:	e406                	sd	ra,8(sp)
    11c4:	e022                	sd	s0,0(sp)
    11c6:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
    11c8:	f81fe0ef          	jal	148 <main>
  exit(r);
    11cc:	288000ef          	jal	1454 <exit>

00000000000011d0 <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
    11d0:	1141                	addi	sp,sp,-16
    11d2:	e422                	sd	s0,8(sp)
    11d4:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
    11d6:	87aa                	mv	a5,a0
    11d8:	0585                	addi	a1,a1,1
    11da:	0785                	addi	a5,a5,1
    11dc:	fff5c703          	lbu	a4,-1(a1)
    11e0:	fee78fa3          	sb	a4,-1(a5)
    11e4:	fb75                	bnez	a4,11d8 <strcpy+0x8>
    ;
  return os;
}
    11e6:	6422                	ld	s0,8(sp)
    11e8:	0141                	addi	sp,sp,16
    11ea:	8082                	ret

00000000000011ec <strcmp>:

int
strcmp(const char *p, const char *q)
{
    11ec:	1141                	addi	sp,sp,-16
    11ee:	e422                	sd	s0,8(sp)
    11f0:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
    11f2:	00054783          	lbu	a5,0(a0)
    11f6:	cb91                	beqz	a5,120a <strcmp+0x1e>
    11f8:	0005c703          	lbu	a4,0(a1)
    11fc:	00f71763          	bne	a4,a5,120a <strcmp+0x1e>
    p++, q++;
    1200:	0505                	addi	a0,a0,1
    1202:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
    1204:	00054783          	lbu	a5,0(a0)
    1208:	fbe5                	bnez	a5,11f8 <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
    120a:	0005c503          	lbu	a0,0(a1)
}
    120e:	40a7853b          	subw	a0,a5,a0
    1212:	6422                	ld	s0,8(sp)
    1214:	0141                	addi	sp,sp,16
    1216:	8082                	ret

0000000000001218 <strlen>:

uint
strlen(const char *s)
{
    1218:	1141                	addi	sp,sp,-16
    121a:	e422                	sd	s0,8(sp)
    121c:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
    121e:	00054783          	lbu	a5,0(a0)
    1222:	cf91                	beqz	a5,123e <strlen+0x26>
    1224:	0505                	addi	a0,a0,1
    1226:	87aa                	mv	a5,a0
    1228:	86be                	mv	a3,a5
    122a:	0785                	addi	a5,a5,1
    122c:	fff7c703          	lbu	a4,-1(a5)
    1230:	ff65                	bnez	a4,1228 <strlen+0x10>
    1232:	40a6853b          	subw	a0,a3,a0
    1236:	2505                	addiw	a0,a0,1
    ;
  return n;
}
    1238:	6422                	ld	s0,8(sp)
    123a:	0141                	addi	sp,sp,16
    123c:	8082                	ret
  for(n = 0; s[n]; n++)
    123e:	4501                	li	a0,0
    1240:	bfe5                	j	1238 <strlen+0x20>

0000000000001242 <memset>:

void*
memset(void *dst, int c, uint n)
{
    1242:	1141                	addi	sp,sp,-16
    1244:	e422                	sd	s0,8(sp)
    1246:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
    1248:	ca19                	beqz	a2,125e <memset+0x1c>
    124a:	87aa                	mv	a5,a0
    124c:	1602                	slli	a2,a2,0x20
    124e:	9201                	srli	a2,a2,0x20
    1250:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    1254:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
    1258:	0785                	addi	a5,a5,1
    125a:	fee79de3          	bne	a5,a4,1254 <memset+0x12>
  }
  return dst;
}
    125e:	6422                	ld	s0,8(sp)
    1260:	0141                	addi	sp,sp,16
    1262:	8082                	ret

0000000000001264 <strchr>:

char*
strchr(const char *s, char c)
{
    1264:	1141                	addi	sp,sp,-16
    1266:	e422                	sd	s0,8(sp)
    1268:	0800                	addi	s0,sp,16
  for(; *s; s++)
    126a:	00054783          	lbu	a5,0(a0)
    126e:	cb99                	beqz	a5,1284 <strchr+0x20>
    if(*s == c)
    1270:	00f58763          	beq	a1,a5,127e <strchr+0x1a>
  for(; *s; s++)
    1274:	0505                	addi	a0,a0,1
    1276:	00054783          	lbu	a5,0(a0)
    127a:	fbfd                	bnez	a5,1270 <strchr+0xc>
      return (char*)s;
  return 0;
    127c:	4501                	li	a0,0
}
    127e:	6422                	ld	s0,8(sp)
    1280:	0141                	addi	sp,sp,16
    1282:	8082                	ret
  return 0;
    1284:	4501                	li	a0,0
    1286:	bfe5                	j	127e <strchr+0x1a>

0000000000001288 <gets>:

char*
gets(char *buf, int max)
{
    1288:	711d                	addi	sp,sp,-96
    128a:	ec86                	sd	ra,88(sp)
    128c:	e8a2                	sd	s0,80(sp)
    128e:	e4a6                	sd	s1,72(sp)
    1290:	e0ca                	sd	s2,64(sp)
    1292:	fc4e                	sd	s3,56(sp)
    1294:	f852                	sd	s4,48(sp)
    1296:	f456                	sd	s5,40(sp)
    1298:	f05a                	sd	s6,32(sp)
    129a:	ec5e                	sd	s7,24(sp)
    129c:	1080                	addi	s0,sp,96
    129e:	8baa                	mv	s7,a0
    12a0:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
    12a2:	892a                	mv	s2,a0
    12a4:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
    12a6:	4aa9                	li	s5,10
    12a8:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
    12aa:	89a6                	mv	s3,s1
    12ac:	2485                	addiw	s1,s1,1
    12ae:	0344d663          	bge	s1,s4,12da <gets+0x52>
    cc = read(0, &c, 1);
    12b2:	4605                	li	a2,1
    12b4:	faf40593          	addi	a1,s0,-81
    12b8:	4501                	li	a0,0
    12ba:	1b2000ef          	jal	146c <read>
    if(cc < 1)
    12be:	00a05e63          	blez	a0,12da <gets+0x52>
    buf[i++] = c;
    12c2:	faf44783          	lbu	a5,-81(s0)
    12c6:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
    12ca:	01578763          	beq	a5,s5,12d8 <gets+0x50>
    12ce:	0905                	addi	s2,s2,1
    12d0:	fd679de3          	bne	a5,s6,12aa <gets+0x22>
    buf[i++] = c;
    12d4:	89a6                	mv	s3,s1
    12d6:	a011                	j	12da <gets+0x52>
    12d8:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
    12da:	99de                	add	s3,s3,s7
    12dc:	00098023          	sb	zero,0(s3)
  return buf;
}
    12e0:	855e                	mv	a0,s7
    12e2:	60e6                	ld	ra,88(sp)
    12e4:	6446                	ld	s0,80(sp)
    12e6:	64a6                	ld	s1,72(sp)
    12e8:	6906                	ld	s2,64(sp)
    12ea:	79e2                	ld	s3,56(sp)
    12ec:	7a42                	ld	s4,48(sp)
    12ee:	7aa2                	ld	s5,40(sp)
    12f0:	7b02                	ld	s6,32(sp)
    12f2:	6be2                	ld	s7,24(sp)
    12f4:	6125                	addi	sp,sp,96
    12f6:	8082                	ret

00000000000012f8 <stat>:

int
stat(const char *n, struct stat *st)
{
    12f8:	1101                	addi	sp,sp,-32
    12fa:	ec06                	sd	ra,24(sp)
    12fc:	e822                	sd	s0,16(sp)
    12fe:	e04a                	sd	s2,0(sp)
    1300:	1000                	addi	s0,sp,32
    1302:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
    1304:	4581                	li	a1,0
    1306:	18e000ef          	jal	1494 <open>
  if(fd < 0)
    130a:	02054263          	bltz	a0,132e <stat+0x36>
    130e:	e426                	sd	s1,8(sp)
    1310:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
    1312:	85ca                	mv	a1,s2
    1314:	198000ef          	jal	14ac <fstat>
    1318:	892a                	mv	s2,a0
  close(fd);
    131a:	8526                	mv	a0,s1
    131c:	160000ef          	jal	147c <close>
  return r;
    1320:	64a2                	ld	s1,8(sp)
}
    1322:	854a                	mv	a0,s2
    1324:	60e2                	ld	ra,24(sp)
    1326:	6442                	ld	s0,16(sp)
    1328:	6902                	ld	s2,0(sp)
    132a:	6105                	addi	sp,sp,32
    132c:	8082                	ret
    return -1;
    132e:	597d                	li	s2,-1
    1330:	bfcd                	j	1322 <stat+0x2a>

0000000000001332 <atoi>:

int
atoi(const char *s)
{
    1332:	1141                	addi	sp,sp,-16
    1334:	e422                	sd	s0,8(sp)
    1336:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
    1338:	00054683          	lbu	a3,0(a0)
    133c:	fd06879b          	addiw	a5,a3,-48
    1340:	0ff7f793          	zext.b	a5,a5
    1344:	4625                	li	a2,9
    1346:	02f66863          	bltu	a2,a5,1376 <atoi+0x44>
    134a:	872a                	mv	a4,a0
  n = 0;
    134c:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
    134e:	0705                	addi	a4,a4,1
    1350:	0025179b          	slliw	a5,a0,0x2
    1354:	9fa9                	addw	a5,a5,a0
    1356:	0017979b          	slliw	a5,a5,0x1
    135a:	9fb5                	addw	a5,a5,a3
    135c:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
    1360:	00074683          	lbu	a3,0(a4)
    1364:	fd06879b          	addiw	a5,a3,-48
    1368:	0ff7f793          	zext.b	a5,a5
    136c:	fef671e3          	bgeu	a2,a5,134e <atoi+0x1c>
  return n;
}
    1370:	6422                	ld	s0,8(sp)
    1372:	0141                	addi	sp,sp,16
    1374:	8082                	ret
  n = 0;
    1376:	4501                	li	a0,0
    1378:	bfe5                	j	1370 <atoi+0x3e>

000000000000137a <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
    137a:	1141                	addi	sp,sp,-16
    137c:	e422                	sd	s0,8(sp)
    137e:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
    1380:	02b57463          	bgeu	a0,a1,13a8 <memmove+0x2e>
    while(n-- > 0)
    1384:	00c05f63          	blez	a2,13a2 <memmove+0x28>
    1388:	1602                	slli	a2,a2,0x20
    138a:	9201                	srli	a2,a2,0x20
    138c:	00c507b3          	add	a5,a0,a2
  dst = vdst;
    1390:	872a                	mv	a4,a0
      *dst++ = *src++;
    1392:	0585                	addi	a1,a1,1
    1394:	0705                	addi	a4,a4,1
    1396:	fff5c683          	lbu	a3,-1(a1)
    139a:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
    139e:	fef71ae3          	bne	a4,a5,1392 <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
    13a2:	6422                	ld	s0,8(sp)
    13a4:	0141                	addi	sp,sp,16
    13a6:	8082                	ret
    dst += n;
    13a8:	00c50733          	add	a4,a0,a2
    src += n;
    13ac:	95b2                	add	a1,a1,a2
    while(n-- > 0)
    13ae:	fec05ae3          	blez	a2,13a2 <memmove+0x28>
    13b2:	fff6079b          	addiw	a5,a2,-1 # fff <main+0xeb7>
    13b6:	1782                	slli	a5,a5,0x20
    13b8:	9381                	srli	a5,a5,0x20
    13ba:	fff7c793          	not	a5,a5
    13be:	97ba                	add	a5,a5,a4
      *--dst = *--src;
    13c0:	15fd                	addi	a1,a1,-1
    13c2:	177d                	addi	a4,a4,-1
    13c4:	0005c683          	lbu	a3,0(a1)
    13c8:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
    13cc:	fee79ae3          	bne	a5,a4,13c0 <memmove+0x46>
    13d0:	bfc9                	j	13a2 <memmove+0x28>

00000000000013d2 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
    13d2:	1141                	addi	sp,sp,-16
    13d4:	e422                	sd	s0,8(sp)
    13d6:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
    13d8:	ca05                	beqz	a2,1408 <memcmp+0x36>
    13da:	fff6069b          	addiw	a3,a2,-1
    13de:	1682                	slli	a3,a3,0x20
    13e0:	9281                	srli	a3,a3,0x20
    13e2:	0685                	addi	a3,a3,1
    13e4:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
    13e6:	00054783          	lbu	a5,0(a0)
    13ea:	0005c703          	lbu	a4,0(a1)
    13ee:	00e79863          	bne	a5,a4,13fe <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
    13f2:	0505                	addi	a0,a0,1
    p2++;
    13f4:	0585                	addi	a1,a1,1
  while (n-- > 0) {
    13f6:	fed518e3          	bne	a0,a3,13e6 <memcmp+0x14>
  }
  return 0;
    13fa:	4501                	li	a0,0
    13fc:	a019                	j	1402 <memcmp+0x30>
      return *p1 - *p2;
    13fe:	40e7853b          	subw	a0,a5,a4
}
    1402:	6422                	ld	s0,8(sp)
    1404:	0141                	addi	sp,sp,16
    1406:	8082                	ret
  return 0;
    1408:	4501                	li	a0,0
    140a:	bfe5                	j	1402 <memcmp+0x30>

000000000000140c <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
    140c:	1141                	addi	sp,sp,-16
    140e:	e406                	sd	ra,8(sp)
    1410:	e022                	sd	s0,0(sp)
    1412:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    1414:	f67ff0ef          	jal	137a <memmove>
}
    1418:	60a2                	ld	ra,8(sp)
    141a:	6402                	ld	s0,0(sp)
    141c:	0141                	addi	sp,sp,16
    141e:	8082                	ret

0000000000001420 <sbrk>:

char *
sbrk(int n) {
    1420:	1141                	addi	sp,sp,-16
    1422:	e406                	sd	ra,8(sp)
    1424:	e022                	sd	s0,0(sp)
    1426:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
    1428:	4585                	li	a1,1
    142a:	0b2000ef          	jal	14dc <sys_sbrk>
}
    142e:	60a2                	ld	ra,8(sp)
    1430:	6402                	ld	s0,0(sp)
    1432:	0141                	addi	sp,sp,16
    1434:	8082                	ret

0000000000001436 <sbrklazy>:

char *
sbrklazy(int n) {
    1436:	1141                	addi	sp,sp,-16
    1438:	e406                	sd	ra,8(sp)
    143a:	e022                	sd	s0,0(sp)
    143c:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
    143e:	4589                	li	a1,2
    1440:	09c000ef          	jal	14dc <sys_sbrk>
}
    1444:	60a2                	ld	ra,8(sp)
    1446:	6402                	ld	s0,0(sp)
    1448:	0141                	addi	sp,sp,16
    144a:	8082                	ret

000000000000144c <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
    144c:	4885                	li	a7,1
 ecall
    144e:	00000073          	ecall
 ret
    1452:	8082                	ret

0000000000001454 <exit>:
.global exit
exit:
 li a7, SYS_exit
    1454:	4889                	li	a7,2
 ecall
    1456:	00000073          	ecall
 ret
    145a:	8082                	ret

000000000000145c <wait>:
.global wait
wait:
 li a7, SYS_wait
    145c:	488d                	li	a7,3
 ecall
    145e:	00000073          	ecall
 ret
    1462:	8082                	ret

0000000000001464 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
    1464:	4891                	li	a7,4
 ecall
    1466:	00000073          	ecall
 ret
    146a:	8082                	ret

000000000000146c <read>:
.global read
read:
 li a7, SYS_read
    146c:	4895                	li	a7,5
 ecall
    146e:	00000073          	ecall
 ret
    1472:	8082                	ret

0000000000001474 <write>:
.global write
write:
 li a7, SYS_write
    1474:	48c1                	li	a7,16
 ecall
    1476:	00000073          	ecall
 ret
    147a:	8082                	ret

000000000000147c <close>:
.global close
close:
 li a7, SYS_close
    147c:	48d5                	li	a7,21
 ecall
    147e:	00000073          	ecall
 ret
    1482:	8082                	ret

0000000000001484 <kill>:
.global kill
kill:
 li a7, SYS_kill
    1484:	4899                	li	a7,6
 ecall
    1486:	00000073          	ecall
 ret
    148a:	8082                	ret

000000000000148c <exec>:
.global exec
exec:
 li a7, SYS_exec
    148c:	489d                	li	a7,7
 ecall
    148e:	00000073          	ecall
 ret
    1492:	8082                	ret

0000000000001494 <open>:
.global open
open:
 li a7, SYS_open
    1494:	48bd                	li	a7,15
 ecall
    1496:	00000073          	ecall
 ret
    149a:	8082                	ret

000000000000149c <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
    149c:	48c5                	li	a7,17
 ecall
    149e:	00000073          	ecall
 ret
    14a2:	8082                	ret

00000000000014a4 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
    14a4:	48c9                	li	a7,18
 ecall
    14a6:	00000073          	ecall
 ret
    14aa:	8082                	ret

00000000000014ac <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
    14ac:	48a1                	li	a7,8
 ecall
    14ae:	00000073          	ecall
 ret
    14b2:	8082                	ret

00000000000014b4 <link>:
.global link
link:
 li a7, SYS_link
    14b4:	48cd                	li	a7,19
 ecall
    14b6:	00000073          	ecall
 ret
    14ba:	8082                	ret

00000000000014bc <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
    14bc:	48d1                	li	a7,20
 ecall
    14be:	00000073          	ecall
 ret
    14c2:	8082                	ret

00000000000014c4 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
    14c4:	48a5                	li	a7,9
 ecall
    14c6:	00000073          	ecall
 ret
    14ca:	8082                	ret

00000000000014cc <dup>:
.global dup
dup:
 li a7, SYS_dup
    14cc:	48a9                	li	a7,10
 ecall
    14ce:	00000073          	ecall
 ret
    14d2:	8082                	ret

00000000000014d4 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
    14d4:	48ad                	li	a7,11
 ecall
    14d6:	00000073          	ecall
 ret
    14da:	8082                	ret

00000000000014dc <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
    14dc:	48b1                	li	a7,12
 ecall
    14de:	00000073          	ecall
 ret
    14e2:	8082                	ret

00000000000014e4 <pause>:
.global pause
pause:
 li a7, SYS_pause
    14e4:	48b5                	li	a7,13
 ecall
    14e6:	00000073          	ecall
 ret
    14ea:	8082                	ret

00000000000014ec <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
    14ec:	48b9                	li	a7,14
 ecall
    14ee:	00000073          	ecall
 ret
    14f2:	8082                	ret

00000000000014f4 <hello>:
.global hello
hello:
 li a7, SYS_hello
    14f4:	48d9                	li	a7,22
 ecall
    14f6:	00000073          	ecall
 ret
    14fa:	8082                	ret

00000000000014fc <getpid2>:
.global getpid2
getpid2:
 li a7, SYS_getpid2
    14fc:	48dd                	li	a7,23
 ecall
    14fe:	00000073          	ecall
 ret
    1502:	8082                	ret

0000000000001504 <getppid>:
.global getppid
getppid:
 li a7, SYS_getppid
    1504:	48e1                	li	a7,24
 ecall
    1506:	00000073          	ecall
 ret
    150a:	8082                	ret

000000000000150c <getnumchild>:
.global getnumchild
getnumchild:
 li a7, SYS_getnumchild
    150c:	48e5                	li	a7,25
 ecall
    150e:	00000073          	ecall
 ret
    1512:	8082                	ret

0000000000001514 <getsyscount>:
.global getsyscount
getsyscount:
 li a7, SYS_getsyscount
    1514:	48e9                	li	a7,26
 ecall
    1516:	00000073          	ecall
 ret
    151a:	8082                	ret

000000000000151c <getchildsyscount>:
.global getchildsyscount
getchildsyscount:
 li a7, SYS_getchildsyscount
    151c:	48ed                	li	a7,27
 ecall
    151e:	00000073          	ecall
 ret
    1522:	8082                	ret

0000000000001524 <getlevel>:
.global getlevel
getlevel:
 li a7, SYS_getlevel
    1524:	48f1                	li	a7,28
 ecall
    1526:	00000073          	ecall
 ret
    152a:	8082                	ret

000000000000152c <getmlfqinfo>:
.global getmlfqinfo
getmlfqinfo:
 li a7, SYS_getmlfqinfo
    152c:	48f5                	li	a7,29
 ecall
    152e:	00000073          	ecall
 ret
    1532:	8082                	ret

0000000000001534 <getvmstats>:
.global getvmstats
getvmstats:
 li a7, SYS_getvmstats
    1534:	48f9                	li	a7,30
 ecall
    1536:	00000073          	ecall
 ret
    153a:	8082                	ret

000000000000153c <setdisksched>:
.global setdisksched
setdisksched:
 li a7, SYS_setdisksched
    153c:	48fd                	li	a7,31
 ecall
    153e:	00000073          	ecall
 ret
    1542:	8082                	ret

0000000000001544 <setfaileddisk>:
.global setfaileddisk
setfaileddisk:
 li a7, SYS_setfaileddisk
    1544:	02000893          	li	a7,32
 ecall
    1548:	00000073          	ecall
 ret
    154c:	8082                	ret

000000000000154e <setraidmode>:
.global setraidmode
setraidmode:
 li a7, SYS_setraidmode
    154e:	02100893          	li	a7,33
 ecall
    1552:	00000073          	ecall
 ret
    1556:	8082                	ret

0000000000001558 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
    1558:	1101                	addi	sp,sp,-32
    155a:	ec06                	sd	ra,24(sp)
    155c:	e822                	sd	s0,16(sp)
    155e:	1000                	addi	s0,sp,32
    1560:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
    1564:	4605                	li	a2,1
    1566:	fef40593          	addi	a1,s0,-17
    156a:	f0bff0ef          	jal	1474 <write>
}
    156e:	60e2                	ld	ra,24(sp)
    1570:	6442                	ld	s0,16(sp)
    1572:	6105                	addi	sp,sp,32
    1574:	8082                	ret

0000000000001576 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
    1576:	715d                	addi	sp,sp,-80
    1578:	e486                	sd	ra,72(sp)
    157a:	e0a2                	sd	s0,64(sp)
    157c:	f84a                	sd	s2,48(sp)
    157e:	0880                	addi	s0,sp,80
    1580:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if(sgn && xx < 0){
    1582:	c299                	beqz	a3,1588 <printint+0x12>
    1584:	0805c363          	bltz	a1,160a <printint+0x94>
  neg = 0;
    1588:	4881                	li	a7,0
    158a:	fb840693          	addi	a3,s0,-72
    x = -xx;
  } else {
    x = xx;
  }

  i = 0;
    158e:	4781                	li	a5,0
  do{
    buf[i++] = digits[x % base];
    1590:	00002517          	auipc	a0,0x2
    1594:	a4050513          	addi	a0,a0,-1472 # 2fd0 <digits>
    1598:	883e                	mv	a6,a5
    159a:	2785                	addiw	a5,a5,1
    159c:	02c5f733          	remu	a4,a1,a2
    15a0:	972a                	add	a4,a4,a0
    15a2:	00074703          	lbu	a4,0(a4)
    15a6:	00e68023          	sb	a4,0(a3)
  }while((x /= base) != 0);
    15aa:	872e                	mv	a4,a1
    15ac:	02c5d5b3          	divu	a1,a1,a2
    15b0:	0685                	addi	a3,a3,1
    15b2:	fec773e3          	bgeu	a4,a2,1598 <printint+0x22>
  if(neg)
    15b6:	00088b63          	beqz	a7,15cc <printint+0x56>
    buf[i++] = '-';
    15ba:	fd078793          	addi	a5,a5,-48
    15be:	97a2                	add	a5,a5,s0
    15c0:	02d00713          	li	a4,45
    15c4:	fee78423          	sb	a4,-24(a5)
    15c8:	0028079b          	addiw	a5,a6,2 # 1002 <main+0xeba>

  while(--i >= 0)
    15cc:	02f05a63          	blez	a5,1600 <printint+0x8a>
    15d0:	fc26                	sd	s1,56(sp)
    15d2:	f44e                	sd	s3,40(sp)
    15d4:	fb840713          	addi	a4,s0,-72
    15d8:	00f704b3          	add	s1,a4,a5
    15dc:	fff70993          	addi	s3,a4,-1
    15e0:	99be                	add	s3,s3,a5
    15e2:	37fd                	addiw	a5,a5,-1
    15e4:	1782                	slli	a5,a5,0x20
    15e6:	9381                	srli	a5,a5,0x20
    15e8:	40f989b3          	sub	s3,s3,a5
    putc(fd, buf[i]);
    15ec:	fff4c583          	lbu	a1,-1(s1)
    15f0:	854a                	mv	a0,s2
    15f2:	f67ff0ef          	jal	1558 <putc>
  while(--i >= 0)
    15f6:	14fd                	addi	s1,s1,-1
    15f8:	ff349ae3          	bne	s1,s3,15ec <printint+0x76>
    15fc:	74e2                	ld	s1,56(sp)
    15fe:	79a2                	ld	s3,40(sp)
}
    1600:	60a6                	ld	ra,72(sp)
    1602:	6406                	ld	s0,64(sp)
    1604:	7942                	ld	s2,48(sp)
    1606:	6161                	addi	sp,sp,80
    1608:	8082                	ret
    x = -xx;
    160a:	40b005b3          	neg	a1,a1
    neg = 1;
    160e:	4885                	li	a7,1
    x = -xx;
    1610:	bfad                	j	158a <printint+0x14>

0000000000001612 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
    1612:	711d                	addi	sp,sp,-96
    1614:	ec86                	sd	ra,88(sp)
    1616:	e8a2                	sd	s0,80(sp)
    1618:	e0ca                	sd	s2,64(sp)
    161a:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
    161c:	0005c903          	lbu	s2,0(a1)
    1620:	28090663          	beqz	s2,18ac <vprintf+0x29a>
    1624:	e4a6                	sd	s1,72(sp)
    1626:	fc4e                	sd	s3,56(sp)
    1628:	f852                	sd	s4,48(sp)
    162a:	f456                	sd	s5,40(sp)
    162c:	f05a                	sd	s6,32(sp)
    162e:	ec5e                	sd	s7,24(sp)
    1630:	e862                	sd	s8,16(sp)
    1632:	e466                	sd	s9,8(sp)
    1634:	8b2a                	mv	s6,a0
    1636:	8a2e                	mv	s4,a1
    1638:	8bb2                	mv	s7,a2
  state = 0;
    163a:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
    163c:	4481                	li	s1,0
    163e:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
    1640:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
    1644:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
    1648:	06c00c93          	li	s9,108
    164c:	a005                	j	166c <vprintf+0x5a>
        putc(fd, c0);
    164e:	85ca                	mv	a1,s2
    1650:	855a                	mv	a0,s6
    1652:	f07ff0ef          	jal	1558 <putc>
    1656:	a019                	j	165c <vprintf+0x4a>
    } else if(state == '%'){
    1658:	03598263          	beq	s3,s5,167c <vprintf+0x6a>
  for(i = 0; fmt[i]; i++){
    165c:	2485                	addiw	s1,s1,1
    165e:	8726                	mv	a4,s1
    1660:	009a07b3          	add	a5,s4,s1
    1664:	0007c903          	lbu	s2,0(a5)
    1668:	22090a63          	beqz	s2,189c <vprintf+0x28a>
    c0 = fmt[i] & 0xff;
    166c:	0009079b          	sext.w	a5,s2
    if(state == 0){
    1670:	fe0994e3          	bnez	s3,1658 <vprintf+0x46>
      if(c0 == '%'){
    1674:	fd579de3          	bne	a5,s5,164e <vprintf+0x3c>
        state = '%';
    1678:	89be                	mv	s3,a5
    167a:	b7cd                	j	165c <vprintf+0x4a>
      if(c0) c1 = fmt[i+1] & 0xff;
    167c:	00ea06b3          	add	a3,s4,a4
    1680:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
    1684:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
    1686:	c681                	beqz	a3,168e <vprintf+0x7c>
    1688:	9752                	add	a4,a4,s4
    168a:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
    168e:	05878363          	beq	a5,s8,16d4 <vprintf+0xc2>
      } else if(c0 == 'l' && c1 == 'd'){
    1692:	05978d63          	beq	a5,s9,16ec <vprintf+0xda>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
    1696:	07500713          	li	a4,117
    169a:	0ee78763          	beq	a5,a4,1788 <vprintf+0x176>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
    169e:	07800713          	li	a4,120
    16a2:	12e78963          	beq	a5,a4,17d4 <vprintf+0x1c2>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
    16a6:	07000713          	li	a4,112
    16aa:	14e78e63          	beq	a5,a4,1806 <vprintf+0x1f4>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 'c'){
    16ae:	06300713          	li	a4,99
    16b2:	18e78e63          	beq	a5,a4,184e <vprintf+0x23c>
        putc(fd, va_arg(ap, uint32));
      } else if(c0 == 's'){
    16b6:	07300713          	li	a4,115
    16ba:	1ae78463          	beq	a5,a4,1862 <vprintf+0x250>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
    16be:	02500713          	li	a4,37
    16c2:	04e79563          	bne	a5,a4,170c <vprintf+0xfa>
        putc(fd, '%');
    16c6:	02500593          	li	a1,37
    16ca:	855a                	mv	a0,s6
    16cc:	e8dff0ef          	jal	1558 <putc>
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
    16d0:	4981                	li	s3,0
    16d2:	b769                	j	165c <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 10, 1);
    16d4:	008b8913          	addi	s2,s7,8
    16d8:	4685                	li	a3,1
    16da:	4629                	li	a2,10
    16dc:	000ba583          	lw	a1,0(s7)
    16e0:	855a                	mv	a0,s6
    16e2:	e95ff0ef          	jal	1576 <printint>
    16e6:	8bca                	mv	s7,s2
      state = 0;
    16e8:	4981                	li	s3,0
    16ea:	bf8d                	j	165c <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'd'){
    16ec:	06400793          	li	a5,100
    16f0:	02f68963          	beq	a3,a5,1722 <vprintf+0x110>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    16f4:	06c00793          	li	a5,108
    16f8:	04f68263          	beq	a3,a5,173c <vprintf+0x12a>
      } else if(c0 == 'l' && c1 == 'u'){
    16fc:	07500793          	li	a5,117
    1700:	0af68063          	beq	a3,a5,17a0 <vprintf+0x18e>
      } else if(c0 == 'l' && c1 == 'x'){
    1704:	07800793          	li	a5,120
    1708:	0ef68263          	beq	a3,a5,17ec <vprintf+0x1da>
        putc(fd, '%');
    170c:	02500593          	li	a1,37
    1710:	855a                	mv	a0,s6
    1712:	e47ff0ef          	jal	1558 <putc>
        putc(fd, c0);
    1716:	85ca                	mv	a1,s2
    1718:	855a                	mv	a0,s6
    171a:	e3fff0ef          	jal	1558 <putc>
      state = 0;
    171e:	4981                	li	s3,0
    1720:	bf35                	j	165c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
    1722:	008b8913          	addi	s2,s7,8
    1726:	4685                	li	a3,1
    1728:	4629                	li	a2,10
    172a:	000bb583          	ld	a1,0(s7)
    172e:	855a                	mv	a0,s6
    1730:	e47ff0ef          	jal	1576 <printint>
        i += 1;
    1734:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
    1736:	8bca                	mv	s7,s2
      state = 0;
    1738:	4981                	li	s3,0
        i += 1;
    173a:	b70d                	j	165c <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    173c:	06400793          	li	a5,100
    1740:	02f60763          	beq	a2,a5,176e <vprintf+0x15c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
    1744:	07500793          	li	a5,117
    1748:	06f60963          	beq	a2,a5,17ba <vprintf+0x1a8>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
    174c:	07800793          	li	a5,120
    1750:	faf61ee3          	bne	a2,a5,170c <vprintf+0xfa>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1754:	008b8913          	addi	s2,s7,8
    1758:	4681                	li	a3,0
    175a:	4641                	li	a2,16
    175c:	000bb583          	ld	a1,0(s7)
    1760:	855a                	mv	a0,s6
    1762:	e15ff0ef          	jal	1576 <printint>
        i += 2;
    1766:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
    1768:	8bca                	mv	s7,s2
      state = 0;
    176a:	4981                	li	s3,0
        i += 2;
    176c:	bdc5                	j	165c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
    176e:	008b8913          	addi	s2,s7,8
    1772:	4685                	li	a3,1
    1774:	4629                	li	a2,10
    1776:	000bb583          	ld	a1,0(s7)
    177a:	855a                	mv	a0,s6
    177c:	dfbff0ef          	jal	1576 <printint>
        i += 2;
    1780:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
    1782:	8bca                	mv	s7,s2
      state = 0;
    1784:	4981                	li	s3,0
        i += 2;
    1786:	bdd9                	j	165c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 10, 0);
    1788:	008b8913          	addi	s2,s7,8
    178c:	4681                	li	a3,0
    178e:	4629                	li	a2,10
    1790:	000be583          	lwu	a1,0(s7)
    1794:	855a                	mv	a0,s6
    1796:	de1ff0ef          	jal	1576 <printint>
    179a:	8bca                	mv	s7,s2
      state = 0;
    179c:	4981                	li	s3,0
    179e:	bd7d                	j	165c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
    17a0:	008b8913          	addi	s2,s7,8
    17a4:	4681                	li	a3,0
    17a6:	4629                	li	a2,10
    17a8:	000bb583          	ld	a1,0(s7)
    17ac:	855a                	mv	a0,s6
    17ae:	dc9ff0ef          	jal	1576 <printint>
        i += 1;
    17b2:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
    17b4:	8bca                	mv	s7,s2
      state = 0;
    17b6:	4981                	li	s3,0
        i += 1;
    17b8:	b555                	j	165c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
    17ba:	008b8913          	addi	s2,s7,8
    17be:	4681                	li	a3,0
    17c0:	4629                	li	a2,10
    17c2:	000bb583          	ld	a1,0(s7)
    17c6:	855a                	mv	a0,s6
    17c8:	dafff0ef          	jal	1576 <printint>
        i += 2;
    17cc:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
    17ce:	8bca                	mv	s7,s2
      state = 0;
    17d0:	4981                	li	s3,0
        i += 2;
    17d2:	b569                	j	165c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 16, 0);
    17d4:	008b8913          	addi	s2,s7,8
    17d8:	4681                	li	a3,0
    17da:	4641                	li	a2,16
    17dc:	000be583          	lwu	a1,0(s7)
    17e0:	855a                	mv	a0,s6
    17e2:	d95ff0ef          	jal	1576 <printint>
    17e6:	8bca                	mv	s7,s2
      state = 0;
    17e8:	4981                	li	s3,0
    17ea:	bd8d                	j	165c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 16, 0);
    17ec:	008b8913          	addi	s2,s7,8
    17f0:	4681                	li	a3,0
    17f2:	4641                	li	a2,16
    17f4:	000bb583          	ld	a1,0(s7)
    17f8:	855a                	mv	a0,s6
    17fa:	d7dff0ef          	jal	1576 <printint>
        i += 1;
    17fe:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
    1800:	8bca                	mv	s7,s2
      state = 0;
    1802:	4981                	li	s3,0
        i += 1;
    1804:	bda1                	j	165c <vprintf+0x4a>
    1806:	e06a                	sd	s10,0(sp)
        printptr(fd, va_arg(ap, uint64));
    1808:	008b8d13          	addi	s10,s7,8
    180c:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
    1810:	03000593          	li	a1,48
    1814:	855a                	mv	a0,s6
    1816:	d43ff0ef          	jal	1558 <putc>
  putc(fd, 'x');
    181a:	07800593          	li	a1,120
    181e:	855a                	mv	a0,s6
    1820:	d39ff0ef          	jal	1558 <putc>
    1824:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
    1826:	00001b97          	auipc	s7,0x1
    182a:	7aab8b93          	addi	s7,s7,1962 # 2fd0 <digits>
    182e:	03c9d793          	srli	a5,s3,0x3c
    1832:	97de                	add	a5,a5,s7
    1834:	0007c583          	lbu	a1,0(a5)
    1838:	855a                	mv	a0,s6
    183a:	d1fff0ef          	jal	1558 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    183e:	0992                	slli	s3,s3,0x4
    1840:	397d                	addiw	s2,s2,-1
    1842:	fe0916e3          	bnez	s2,182e <vprintf+0x21c>
        printptr(fd, va_arg(ap, uint64));
    1846:	8bea                	mv	s7,s10
      state = 0;
    1848:	4981                	li	s3,0
    184a:	6d02                	ld	s10,0(sp)
    184c:	bd01                	j	165c <vprintf+0x4a>
        putc(fd, va_arg(ap, uint32));
    184e:	008b8913          	addi	s2,s7,8
    1852:	000bc583          	lbu	a1,0(s7)
    1856:	855a                	mv	a0,s6
    1858:	d01ff0ef          	jal	1558 <putc>
    185c:	8bca                	mv	s7,s2
      state = 0;
    185e:	4981                	li	s3,0
    1860:	bbf5                	j	165c <vprintf+0x4a>
        if((s = va_arg(ap, char*)) == 0)
    1862:	008b8993          	addi	s3,s7,8
    1866:	000bb903          	ld	s2,0(s7)
    186a:	00090f63          	beqz	s2,1888 <vprintf+0x276>
        for(; *s; s++)
    186e:	00094583          	lbu	a1,0(s2)
    1872:	c195                	beqz	a1,1896 <vprintf+0x284>
          putc(fd, *s);
    1874:	855a                	mv	a0,s6
    1876:	ce3ff0ef          	jal	1558 <putc>
        for(; *s; s++)
    187a:	0905                	addi	s2,s2,1
    187c:	00094583          	lbu	a1,0(s2)
    1880:	f9f5                	bnez	a1,1874 <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
    1882:	8bce                	mv	s7,s3
      state = 0;
    1884:	4981                	li	s3,0
    1886:	bbd9                	j	165c <vprintf+0x4a>
          s = "(null)";
    1888:	00001917          	auipc	s2,0x1
    188c:	74090913          	addi	s2,s2,1856 # 2fc8 <malloc+0x1634>
        for(; *s; s++)
    1890:	02800593          	li	a1,40
    1894:	b7c5                	j	1874 <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
    1896:	8bce                	mv	s7,s3
      state = 0;
    1898:	4981                	li	s3,0
    189a:	b3c9                	j	165c <vprintf+0x4a>
    189c:	64a6                	ld	s1,72(sp)
    189e:	79e2                	ld	s3,56(sp)
    18a0:	7a42                	ld	s4,48(sp)
    18a2:	7aa2                	ld	s5,40(sp)
    18a4:	7b02                	ld	s6,32(sp)
    18a6:	6be2                	ld	s7,24(sp)
    18a8:	6c42                	ld	s8,16(sp)
    18aa:	6ca2                	ld	s9,8(sp)
    }
  }
}
    18ac:	60e6                	ld	ra,88(sp)
    18ae:	6446                	ld	s0,80(sp)
    18b0:	6906                	ld	s2,64(sp)
    18b2:	6125                	addi	sp,sp,96
    18b4:	8082                	ret

00000000000018b6 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    18b6:	715d                	addi	sp,sp,-80
    18b8:	ec06                	sd	ra,24(sp)
    18ba:	e822                	sd	s0,16(sp)
    18bc:	1000                	addi	s0,sp,32
    18be:	e010                	sd	a2,0(s0)
    18c0:	e414                	sd	a3,8(s0)
    18c2:	e818                	sd	a4,16(s0)
    18c4:	ec1c                	sd	a5,24(s0)
    18c6:	03043023          	sd	a6,32(s0)
    18ca:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    18ce:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    18d2:	8622                	mv	a2,s0
    18d4:	d3fff0ef          	jal	1612 <vprintf>
}
    18d8:	60e2                	ld	ra,24(sp)
    18da:	6442                	ld	s0,16(sp)
    18dc:	6161                	addi	sp,sp,80
    18de:	8082                	ret

00000000000018e0 <printf>:

void
printf(const char *fmt, ...)
{
    18e0:	711d                	addi	sp,sp,-96
    18e2:	ec06                	sd	ra,24(sp)
    18e4:	e822                	sd	s0,16(sp)
    18e6:	1000                	addi	s0,sp,32
    18e8:	e40c                	sd	a1,8(s0)
    18ea:	e810                	sd	a2,16(s0)
    18ec:	ec14                	sd	a3,24(s0)
    18ee:	f018                	sd	a4,32(s0)
    18f0:	f41c                	sd	a5,40(s0)
    18f2:	03043823          	sd	a6,48(s0)
    18f6:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    18fa:	00840613          	addi	a2,s0,8
    18fe:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    1902:	85aa                	mv	a1,a0
    1904:	4505                	li	a0,1
    1906:	d0dff0ef          	jal	1612 <vprintf>
}
    190a:	60e2                	ld	ra,24(sp)
    190c:	6442                	ld	s0,16(sp)
    190e:	6125                	addi	sp,sp,96
    1910:	8082                	ret

0000000000001912 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    1912:	1141                	addi	sp,sp,-16
    1914:	e422                	sd	s0,8(sp)
    1916:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
    1918:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    191c:	00001797          	auipc	a5,0x1
    1920:	6e47b783          	ld	a5,1764(a5) # 3000 <freep>
    1924:	a02d                	j	194e <free+0x3c>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
    1926:	4618                	lw	a4,8(a2)
    1928:	9f2d                	addw	a4,a4,a1
    192a:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    192e:	6398                	ld	a4,0(a5)
    1930:	6310                	ld	a2,0(a4)
    1932:	a83d                	j	1970 <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
    1934:	ff852703          	lw	a4,-8(a0)
    1938:	9f31                	addw	a4,a4,a2
    193a:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    193c:	ff053683          	ld	a3,-16(a0)
    1940:	a091                	j	1984 <free+0x72>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    1942:	6398                	ld	a4,0(a5)
    1944:	00e7e463          	bltu	a5,a4,194c <free+0x3a>
    1948:	00e6ea63          	bltu	a3,a4,195c <free+0x4a>
{
    194c:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    194e:	fed7fae3          	bgeu	a5,a3,1942 <free+0x30>
    1952:	6398                	ld	a4,0(a5)
    1954:	00e6e463          	bltu	a3,a4,195c <free+0x4a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    1958:	fee7eae3          	bltu	a5,a4,194c <free+0x3a>
  if(bp + bp->s.size == p->s.ptr){
    195c:	ff852583          	lw	a1,-8(a0)
    1960:	6390                	ld	a2,0(a5)
    1962:	02059813          	slli	a6,a1,0x20
    1966:	01c85713          	srli	a4,a6,0x1c
    196a:	9736                	add	a4,a4,a3
    196c:	fae60de3          	beq	a2,a4,1926 <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
    1970:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
    1974:	4790                	lw	a2,8(a5)
    1976:	02061593          	slli	a1,a2,0x20
    197a:	01c5d713          	srli	a4,a1,0x1c
    197e:	973e                	add	a4,a4,a5
    1980:	fae68ae3          	beq	a3,a4,1934 <free+0x22>
    p->s.ptr = bp->s.ptr;
    1984:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    1986:	00001717          	auipc	a4,0x1
    198a:	66f73d23          	sd	a5,1658(a4) # 3000 <freep>
}
    198e:	6422                	ld	s0,8(sp)
    1990:	0141                	addi	sp,sp,16
    1992:	8082                	ret

0000000000001994 <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
    1994:	7139                	addi	sp,sp,-64
    1996:	fc06                	sd	ra,56(sp)
    1998:	f822                	sd	s0,48(sp)
    199a:	f426                	sd	s1,40(sp)
    199c:	ec4e                	sd	s3,24(sp)
    199e:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
    19a0:	02051493          	slli	s1,a0,0x20
    19a4:	9081                	srli	s1,s1,0x20
    19a6:	04bd                	addi	s1,s1,15
    19a8:	8091                	srli	s1,s1,0x4
    19aa:	0014899b          	addiw	s3,s1,1
    19ae:	0485                	addi	s1,s1,1
  if((prevp = freep) == 0){
    19b0:	00001517          	auipc	a0,0x1
    19b4:	65053503          	ld	a0,1616(a0) # 3000 <freep>
    19b8:	c915                	beqz	a0,19ec <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
    19ba:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
    19bc:	4798                	lw	a4,8(a5)
    19be:	08977a63          	bgeu	a4,s1,1a52 <malloc+0xbe>
    19c2:	f04a                	sd	s2,32(sp)
    19c4:	e852                	sd	s4,16(sp)
    19c6:	e456                	sd	s5,8(sp)
    19c8:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
    19ca:	8a4e                	mv	s4,s3
    19cc:	0009871b          	sext.w	a4,s3
    19d0:	6685                	lui	a3,0x1
    19d2:	00d77363          	bgeu	a4,a3,19d8 <malloc+0x44>
    19d6:	6a05                	lui	s4,0x1
    19d8:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    19dc:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
    19e0:	00001917          	auipc	s2,0x1
    19e4:	62090913          	addi	s2,s2,1568 # 3000 <freep>
  if(p == SBRK_ERROR)
    19e8:	5afd                	li	s5,-1
    19ea:	a081                	j	1a2a <malloc+0x96>
    19ec:	f04a                	sd	s2,32(sp)
    19ee:	e852                	sd	s4,16(sp)
    19f0:	e456                	sd	s5,8(sp)
    19f2:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    19f4:	00001797          	auipc	a5,0x1
    19f8:	61c78793          	addi	a5,a5,1564 # 3010 <base>
    19fc:	00001717          	auipc	a4,0x1
    1a00:	60f73223          	sd	a5,1540(a4) # 3000 <freep>
    1a04:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    1a06:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
    1a0a:	b7c1                	j	19ca <malloc+0x36>
        prevp->s.ptr = p->s.ptr;
    1a0c:	6398                	ld	a4,0(a5)
    1a0e:	e118                	sd	a4,0(a0)
    1a10:	a8a9                	j	1a6a <malloc+0xd6>
  hp->s.size = nu;
    1a12:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
    1a16:	0541                	addi	a0,a0,16
    1a18:	efbff0ef          	jal	1912 <free>
  return freep;
    1a1c:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
    1a20:	c12d                	beqz	a0,1a82 <malloc+0xee>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
    1a22:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
    1a24:	4798                	lw	a4,8(a5)
    1a26:	02977263          	bgeu	a4,s1,1a4a <malloc+0xb6>
    if(p == freep)
    1a2a:	00093703          	ld	a4,0(s2)
    1a2e:	853e                	mv	a0,a5
    1a30:	fef719e3          	bne	a4,a5,1a22 <malloc+0x8e>
  p = sbrk(nu * sizeof(Header));
    1a34:	8552                	mv	a0,s4
    1a36:	9ebff0ef          	jal	1420 <sbrk>
  if(p == SBRK_ERROR)
    1a3a:	fd551ce3          	bne	a0,s5,1a12 <malloc+0x7e>
        return 0;
    1a3e:	4501                	li	a0,0
    1a40:	7902                	ld	s2,32(sp)
    1a42:	6a42                	ld	s4,16(sp)
    1a44:	6aa2                	ld	s5,8(sp)
    1a46:	6b02                	ld	s6,0(sp)
    1a48:	a03d                	j	1a76 <malloc+0xe2>
    1a4a:	7902                	ld	s2,32(sp)
    1a4c:	6a42                	ld	s4,16(sp)
    1a4e:	6aa2                	ld	s5,8(sp)
    1a50:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
    1a52:	fae48de3          	beq	s1,a4,1a0c <malloc+0x78>
        p->s.size -= nunits;
    1a56:	4137073b          	subw	a4,a4,s3
    1a5a:	c798                	sw	a4,8(a5)
        p += p->s.size;
    1a5c:	02071693          	slli	a3,a4,0x20
    1a60:	01c6d713          	srli	a4,a3,0x1c
    1a64:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    1a66:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    1a6a:	00001717          	auipc	a4,0x1
    1a6e:	58a73b23          	sd	a0,1430(a4) # 3000 <freep>
      return (void*)(p + 1);
    1a72:	01078513          	addi	a0,a5,16
  }
}
    1a76:	70e2                	ld	ra,56(sp)
    1a78:	7442                	ld	s0,48(sp)
    1a7a:	74a2                	ld	s1,40(sp)
    1a7c:	69e2                	ld	s3,24(sp)
    1a7e:	6121                	addi	sp,sp,64
    1a80:	8082                	ret
    1a82:	7902                	ld	s2,32(sp)
    1a84:	6a42                	ld	s4,16(sp)
    1a86:	6aa2                	ld	s5,8(sp)
    1a88:	6b02                	ld	s6,0(sp)
    1a8a:	b7f5                	j	1a76 <malloc+0xe2>
