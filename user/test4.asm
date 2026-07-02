
user/_test4:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <trigger_swap_workload_11>:
#define PGSIZE_11 4096
#define NUM_PAGES_11 80 // 80 pages > 64 MAX_NFRAME, guaranteed to trigger swap
#define FCFS_11 0
#define SSTF_11 1

static void trigger_swap_workload_11(void) {
       0:	d4010113          	addi	sp,sp,-704
       4:	2a113c23          	sd	ra,696(sp)
       8:	2a813823          	sd	s0,688(sp)
       c:	2a913423          	sd	s1,680(sp)
      10:	2b213023          	sd	s2,672(sp)
      14:	29313c23          	sd	s3,664(sp)
      18:	29413823          	sd	s4,656(sp)
      1c:	29513423          	sd	s5,648(sp)
      20:	29613023          	sd	s6,640(sp)
      24:	0580                	addi	s0,sp,704
    char *pages[NUM_PAGES_11];

    printf("  [Test] Allocating %d pages to force swap-out...\n", NUM_PAGES_11);
      26:	05000593          	li	a1,80
      2a:	00001517          	auipc	a0,0x1
      2e:	0c650513          	addi	a0,a0,198 # 10f0 <malloc+0xfc>
      32:	70f000ef          	jal	f40 <printf>
    for(int i = 0; i < NUM_PAGES_11; i++) {
      36:	d4040913          	addi	s2,s0,-704
    printf("  [Test] Allocating %d pages to force swap-out...\n", NUM_PAGES_11);
      3a:	89ca                	mv	s3,s2
    for(int i = 0; i < NUM_PAGES_11; i++) {
      3c:	4481                	li	s1,0
            exit(1);
        }
        // Write to the first byte of the page. 
        // This forces the kernel to actually allocate a physical frame 
        // and triggers the page eviction logic when RAM runs out.
        pages[i][0] = 'A' + (i % 26);
      3e:	4ae9                	li	s5,26
    for(int i = 0; i < NUM_PAGES_11; i++) {
      40:	05000a13          	li	s4,80
        pages[i] = malloc(PGSIZE_11);
      44:	6505                	lui	a0,0x1
      46:	7af000ef          	jal	ff4 <malloc>
      4a:	00a9b023          	sd	a0,0(s3)
        if(pages[i] == 0) {
      4e:	c91d                	beqz	a0,84 <trigger_swap_workload_11+0x84>
        pages[i][0] = 'A' + (i % 26);
      50:	0354e7bb          	remw	a5,s1,s5
      54:	0417879b          	addiw	a5,a5,65
      58:	00f50023          	sb	a5,0(a0) # 1000 <malloc+0xc>
    for(int i = 0; i < NUM_PAGES_11; i++) {
      5c:	2485                	addiw	s1,s1,1
      5e:	09a1                	addi	s3,s3,8
      60:	ff4492e3          	bne	s1,s4,44 <trigger_swap_workload_11+0x44>
    }

    printf("  [Test] Reading back memory to force swap-in...\n");
      64:	00001517          	auipc	a0,0x1
      68:	0ec50513          	addi	a0,a0,236 # 1150 <malloc+0x15c>
      6c:	6d5000ef          	jal	f40 <printf>
      70:	89ca                	mv	s3,s2
    for(int i = 0; i < NUM_PAGES_11; i++) {
      72:	4481                	li	s1,0
        // Accessing the evicted pages will trigger page faults,
        // forcing the kernel to read them back from the simulated RAID disk.
        char val = pages[i][0];
        if (val != 'A' + (i % 26)) {
      74:	4ae9                	li	s5,26
            printf("  [Error] Data corruption on page %d!\n", i);
      76:	00001b17          	auipc	s6,0x1
      7a:	112b0b13          	addi	s6,s6,274 # 1188 <malloc+0x194>
    for(int i = 0; i < NUM_PAGES_11; i++) {
      7e:	05000a13          	li	s4,80
      82:	a839                	j	a0 <trigger_swap_workload_11+0xa0>
            printf("  [Error] malloc failed at page %d\n", i);
      84:	85a6                	mv	a1,s1
      86:	00001517          	auipc	a0,0x1
      8a:	0a250513          	addi	a0,a0,162 # 1128 <malloc+0x134>
      8e:	6b3000ef          	jal	f40 <printf>
            exit(1);
      92:	4505                	li	a0,1
      94:	221000ef          	jal	ab4 <exit>
    for(int i = 0; i < NUM_PAGES_11; i++) {
      98:	2485                	addiw	s1,s1,1
      9a:	09a1                	addi	s3,s3,8
      9c:	03448163          	beq	s1,s4,be <trigger_swap_workload_11+0xbe>
        char val = pages[i][0];
      a0:	0009b703          	ld	a4,0(s3)
        if (val != 'A' + (i % 26)) {
      a4:	0354e7bb          	remw	a5,s1,s5
      a8:	00074703          	lbu	a4,0(a4)
      ac:	0417879b          	addiw	a5,a5,65
      b0:	fef704e3          	beq	a4,a5,98 <trigger_swap_workload_11+0x98>
            printf("  [Error] Data corruption on page %d!\n", i);
      b4:	85a6                	mv	a1,s1
      b6:	855a                	mv	a0,s6
      b8:	689000ef          	jal	f40 <printf>
      bc:	bff1                	j	98 <trigger_swap_workload_11+0x98>
        }
    }

    printf("  [Test] Freeing memory...\n");
      be:	00001517          	auipc	a0,0x1
      c2:	0f250513          	addi	a0,a0,242 # 11b0 <malloc+0x1bc>
      c6:	67b000ef          	jal	f40 <printf>
    for(int i = 0; i < NUM_PAGES_11; i++) {
      ca:	28090493          	addi	s1,s2,640
        free(pages[i]);
      ce:	00093503          	ld	a0,0(s2)
      d2:	6a1000ef          	jal	f72 <free>
    for(int i = 0; i < NUM_PAGES_11; i++) {
      d6:	0921                	addi	s2,s2,8
      d8:	fe991be3          	bne	s2,s1,ce <trigger_swap_workload_11+0xce>
    }
}
      dc:	2b813083          	ld	ra,696(sp)
      e0:	2b013403          	ld	s0,688(sp)
      e4:	2a813483          	ld	s1,680(sp)
      e8:	2a013903          	ld	s2,672(sp)
      ec:	29813983          	ld	s3,664(sp)
      f0:	29013a03          	ld	s4,656(sp)
      f4:	28813a83          	ld	s5,648(sp)
      f8:	28013b03          	ld	s6,640(sp)
      fc:	2c010113          	addi	sp,sp,704
     100:	8082                	ret

0000000000000102 <strided_io_13>:
#define SSTF_13        1
// Larger set gives the scheduler more reordering opportunity
#define SWAP_PAGES_13  90

// Write to pages in a strided order so blocks are scattered
static void strided_io_13(void) {
     102:	d0010113          	addi	sp,sp,-768
     106:	2e113c23          	sd	ra,760(sp)
     10a:	2e813823          	sd	s0,752(sp)
     10e:	2e913423          	sd	s1,744(sp)
     112:	2f213023          	sd	s2,736(sp)
     116:	2d313c23          	sd	s3,728(sp)
     11a:	2d413823          	sd	s4,720(sp)
     11e:	0600                	addi	s0,sp,768
    char *mem[SWAP_PAGES_13];
    // Allocate all pages first
    for (int i = 0; i < SWAP_PAGES_13; i++) {
     120:	d0040493          	addi	s1,s0,-768
static void strided_io_13(void) {
     124:	89a6                	mv	s3,s1
    for (int i = 0; i < SWAP_PAGES_13; i++) {
     126:	4901                	li	s2,0
     128:	05a00a13          	li	s4,90
        mem[i] = malloc(PGSIZE_13);
     12c:	6505                	lui	a0,0x1
     12e:	6c7000ef          	jal	ff4 <malloc>
     132:	00a9b023          	sd	a0,0(s3)
        if (!mem[i]) { printf("  malloc failed\n"); return; }
     136:	cd11                	beqz	a0,152 <strided_io_13+0x50>
        mem[i][0] = (char)(i & 0xFF);
     138:	01250023          	sb	s2,0(a0) # 1000 <malloc+0xc>
    for (int i = 0; i < SWAP_PAGES_13; i++) {
     13c:	2905                	addiw	s2,s2,1
     13e:	09a1                	addi	s3,s3,8
     140:	ff4916e3          	bne	s2,s4,12c <strided_io_13+0x2a>
     144:	fc840713          	addi	a4,s0,-56
    }
    // Read back in reverse to maximise head movement for FCFS
    int errs = 0;
    for (int i = SWAP_PAGES_13 - 1; i >= 0; i--) {
     148:	05900793          	li	a5,89
    int errs = 0;
     14c:	4581                	li	a1,0
    for (int i = SWAP_PAGES_13 - 1; i >= 0; i--) {
     14e:	557d                	li	a0,-1
     150:	a81d                	j	186 <strided_io_13+0x84>
        if (!mem[i]) { printf("  malloc failed\n"); return; }
     152:	00001517          	auipc	a0,0x1
     156:	07e50513          	addi	a0,a0,126 # 11d0 <malloc+0x1dc>
     15a:	5e7000ef          	jal	f40 <printf>
    if (errs == 0)
        printf("  all %d pages verified correct\n", SWAP_PAGES_13);
    else
        printf("  WARN: %d mismatches\n", errs);
    for (int i = 0; i < SWAP_PAGES_13; i++) free(mem[i]);
}
     15e:	2f813083          	ld	ra,760(sp)
     162:	2f013403          	ld	s0,752(sp)
     166:	2e813483          	ld	s1,744(sp)
     16a:	2e013903          	ld	s2,736(sp)
     16e:	2d813983          	ld	s3,728(sp)
     172:	2d013a03          	ld	s4,720(sp)
     176:	30010113          	addi	sp,sp,768
     17a:	8082                	ret
        if (mem[i][0] != (char)(i & 0xFF)) errs++;
     17c:	2585                	addiw	a1,a1,1
    for (int i = SWAP_PAGES_13 - 1; i >= 0; i--) {
     17e:	37fd                	addiw	a5,a5,-1
     180:	1761                	addi	a4,a4,-8
     182:	00a78a63          	beq	a5,a0,196 <strided_io_13+0x94>
        if (mem[i][0] != (char)(i & 0xFF)) errs++;
     186:	6314                	ld	a3,0(a4)
     188:	0006c603          	lbu	a2,0(a3)
     18c:	0ff7f693          	zext.b	a3,a5
     190:	fed616e3          	bne	a2,a3,17c <strided_io_13+0x7a>
     194:	b7ed                	j	17e <strided_io_13+0x7c>
    if (errs == 0)
     196:	e195                	bnez	a1,1ba <strided_io_13+0xb8>
        printf("  all %d pages verified correct\n", SWAP_PAGES_13);
     198:	05a00593          	li	a1,90
     19c:	00001517          	auipc	a0,0x1
     1a0:	04c50513          	addi	a0,a0,76 # 11e8 <malloc+0x1f4>
     1a4:	59d000ef          	jal	f40 <printf>
    for (int i = 0; i < SWAP_PAGES_13; i++) free(mem[i]);
     1a8:	2d048913          	addi	s2,s1,720
     1ac:	6088                	ld	a0,0(s1)
     1ae:	5c5000ef          	jal	f72 <free>
     1b2:	04a1                	addi	s1,s1,8
     1b4:	ff249ce3          	bne	s1,s2,1ac <strided_io_13+0xaa>
     1b8:	b75d                	j	15e <strided_io_13+0x5c>
        printf("  WARN: %d mismatches\n", errs);
     1ba:	00001517          	auipc	a0,0x1
     1be:	05650513          	addi	a0,a0,86 # 1210 <malloc+0x21c>
     1c2:	57f000ef          	jal	f40 <printf>
     1c6:	b7cd                	j	1a8 <strided_io_13+0xa6>

00000000000001c8 <main>:
// main
// ============================================================

int
main(void)
{
     1c8:	d2010113          	addi	sp,sp,-736
     1cc:	2c113c23          	sd	ra,728(sp)
     1d0:	2c813823          	sd	s0,720(sp)
     1d4:	2c913423          	sd	s1,712(sp)
     1d8:	2d213023          	sd	s2,704(sp)
     1dc:	2b313c23          	sd	s3,696(sp)
     1e0:	2b413823          	sd	s4,688(sp)
     1e4:	2b513423          	sd	s5,680(sp)
     1e8:	2b613023          	sd	s6,672(sp)
     1ec:	1580                	addi	s0,sp,736
  printf("==============================\n");
     1ee:	00001517          	auipc	a0,0x1
     1f2:	03a50513          	addi	a0,a0,58 # 1228 <malloc+0x234>
     1f6:	54b000ef          	jal	f40 <printf>
  printf("PA4_D: Disk scheduling basics (FCFS/SSTF)\n");
     1fa:	00001517          	auipc	a0,0x1
     1fe:	04e50513          	addi	a0,a0,78 # 1248 <malloc+0x254>
     202:	53f000ef          	jal	f40 <printf>
  printf("==============================\n\n");
     206:	00001517          	auipc	a0,0x1
     20a:	07250513          	addi	a0,a0,114 # 1278 <malloc+0x284>
     20e:	533000ef          	jal	f40 <printf>

  printf("--- PA4_11: disk & swap basic test ---\n");
     212:	00001517          	auipc	a0,0x1
     216:	08e50513          	addi	a0,a0,142 # 12a0 <malloc+0x2ac>
     21a:	527000ef          	jal	f40 <printf>
    printf("=== Starting PA4 Disk & Swap Test ===\n");
     21e:	00001517          	auipc	a0,0x1
     222:	0aa50513          	addi	a0,a0,170 # 12c8 <malloc+0x2d4>
     226:	51b000ef          	jal	f40 <printf>
    struct vmstats vmstats = {0, 0, 0};
     22a:	d4043023          	sd	zero,-704(s0)
     22e:	d4043423          	sd	zero,-696(s0)
     232:	d4043823          	sd	zero,-688(s0)
     236:	d4043c23          	sd	zero,-680(s0)
    printf("\n--- Setting Policy: FCFS ---\n");
     23a:	00001517          	auipc	a0,0x1
     23e:	0b650513          	addi	a0,a0,182 # 12f0 <malloc+0x2fc>
     242:	4ff000ef          	jal	f40 <printf>
    if(setdisksched(FCFS_11) < 0) {
     246:	4501                	li	a0,0
     248:	155000ef          	jal	b9c <setdisksched>
     24c:	16054563          	bltz	a0,3b6 <main+0x1ee>
        trigger_swap_workload_11();
     250:	db1ff0ef          	jal	0 <trigger_swap_workload_11>
    getvmstats(getpid2(),&vmstats);
     254:	109000ef          	jal	b5c <getpid2>
     258:	d4040593          	addi	a1,s0,-704
     25c:	139000ef          	jal	b94 <getvmstats>
          vmstats.disk_reads,vmstats.disk_writes,vmstats.avg_disk_latency / 100,vmstats.avg_disk_latency % 100);
     260:	d5c42683          	lw	a3,-676(s0)
    printf("\nDisk Stats (FCFS): Reads=%d, Writes=%d, Avg Latency=%d.%d ticks\n",
     264:	06400793          	li	a5,100
     268:	02f6e73b          	remw	a4,a3,a5
     26c:	02f6c6bb          	divw	a3,a3,a5
     270:	d5842603          	lw	a2,-680(s0)
     274:	d5442583          	lw	a1,-684(s0)
     278:	00001517          	auipc	a0,0x1
     27c:	0b850513          	addi	a0,a0,184 # 1330 <malloc+0x33c>
     280:	4c1000ef          	jal	f40 <printf>
   vmstats.disk_reads =vmstats.disk_writes =vmstats.avg_disk_latency = 0; // reset stats
     284:	d4042e23          	sw	zero,-676(s0)
     288:	d4042c23          	sw	zero,-680(s0)
     28c:	d4042a23          	sw	zero,-684(s0)
    printf("\n--- Setting Policy: SSTF ---\n");
     290:	00001517          	auipc	a0,0x1
     294:	0e850513          	addi	a0,a0,232 # 1378 <malloc+0x384>
     298:	4a9000ef          	jal	f40 <printf>
    if(setdisksched(SSTF_11) < 0) {
     29c:	4505                	li	a0,1
     29e:	0ff000ef          	jal	b9c <setdisksched>
     2a2:	12054163          	bltz	a0,3c4 <main+0x1fc>
        trigger_swap_workload_11();
     2a6:	d5bff0ef          	jal	0 <trigger_swap_workload_11>
    getvmstats(getpid2(),&vmstats);
     2aa:	0b3000ef          	jal	b5c <getpid2>
     2ae:	d4040593          	addi	a1,s0,-704
     2b2:	0e3000ef          	jal	b94 <getvmstats>
          vmstats.disk_reads,vmstats.disk_writes,vmstats.avg_disk_latency / 100,vmstats.avg_disk_latency % 100);
     2b6:	d5c42683          	lw	a3,-676(s0)
    printf("\nDisk Stats (SSTF): Reads=%d, Writes=%d, Avg Latency=%d.%d ticks\n",
     2ba:	06400793          	li	a5,100
     2be:	02f6e73b          	remw	a4,a3,a5
     2c2:	02f6c6bb          	divw	a3,a3,a5
     2c6:	d5842603          	lw	a2,-680(s0)
     2ca:	d5442583          	lw	a1,-684(s0)
     2ce:	00001517          	auipc	a0,0x1
     2d2:	0ca50513          	addi	a0,a0,202 # 1398 <malloc+0x3a4>
     2d6:	46b000ef          	jal	f40 <printf>
    printf("\n=== Tests Completed ===\n");
     2da:	00001517          	auipc	a0,0x1
     2de:	10650513          	addi	a0,a0,262 # 13e0 <malloc+0x3ec>
     2e2:	45f000ef          	jal	f40 <printf>
  test_pa4_11();

  printf("\n--- PA4_12: disk scheduling syscall sanity ---\n");
     2e6:	00001517          	auipc	a0,0x1
     2ea:	11a50513          	addi	a0,a0,282 # 1400 <malloc+0x40c>
     2ee:	453000ef          	jal	f40 <printf>
    printf("=== Test l: Basic Disk Scheduling System Call Sanity ===\n");
     2f2:	00001517          	auipc	a0,0x1
     2f6:	14650513          	addi	a0,a0,326 # 1438 <malloc+0x444>
     2fa:	447000ef          	jal	f40 <printf>
    int pid = getpid2();
     2fe:	05f000ef          	jal	b5c <getpid2>
     302:	89aa                	mv	s3,a0
    printf("[1] setdisksched: invalid policies must be rejected\n");
     304:	00001517          	auipc	a0,0x1
     308:	17450513          	addi	a0,a0,372 # 1478 <malloc+0x484>
     30c:	435000ef          	jal	f40 <printf>
    if (setdisksched(99) < 0)
     310:	06300513          	li	a0,99
     314:	089000ef          	jal	b9c <setdisksched>
     318:	0a054d63          	bltz	a0,3d2 <main+0x20a>
        printf("  FAIL: policy 99 accepted\n");
     31c:	00001517          	auipc	a0,0x1
     320:	1b450513          	addi	a0,a0,436 # 14d0 <malloc+0x4dc>
     324:	41d000ef          	jal	f40 <printf>
    if (setdisksched(-1) < 0)
     328:	557d                	li	a0,-1
     32a:	073000ef          	jal	b9c <setdisksched>
     32e:	0a054963          	bltz	a0,3e0 <main+0x218>
        printf("  FAIL: policy -1 accepted\n");
     332:	00001517          	auipc	a0,0x1
     336:	1de50513          	addi	a0,a0,478 # 1510 <malloc+0x51c>
     33a:	407000ef          	jal	f40 <printf>
    if (setdisksched(2) < 0)
     33e:	4509                	li	a0,2
     340:	05d000ef          	jal	b9c <setdisksched>
     344:	0a054563          	bltz	a0,3ee <main+0x226>
        printf("  FAIL: policy 2 accepted\n");
     348:	00001517          	auipc	a0,0x1
     34c:	20850513          	addi	a0,a0,520 # 1550 <malloc+0x55c>
     350:	3f1000ef          	jal	f40 <printf>
    printf("[2] setdisksched(FCFS) then trigger swap I/O\n");
     354:	00001517          	auipc	a0,0x1
     358:	21c50513          	addi	a0,a0,540 # 1570 <malloc+0x57c>
     35c:	3e5000ef          	jal	f40 <printf>
    if (setdisksched(FCFS_12) == 0)
     360:	4501                	li	a0,0
     362:	03b000ef          	jal	b9c <setdisksched>
     366:	84aa                	mv	s1,a0
     368:	3c051663          	bnez	a0,734 <main+0x56c>
        printf("  PASS: FCFS accepted\n");
     36c:	00001517          	auipc	a0,0x1
     370:	23450513          	addi	a0,a0,564 # 15a0 <malloc+0x5ac>
     374:	3cd000ef          	jal	f40 <printf>
    for (int i = 0; i < SWAP_PAGES_12; i++) {
     378:	d4040913          	addi	s2,s0,-704
        printf("  PASS: FCFS accepted\n");
     37c:	8aca                	mv	s5,s2
    for (int i = 0; i < SWAP_PAGES_12; i++) {
     37e:	8a26                	mv	s4,s1
     380:	05000b13          	li	s6,80
        mem[i] = malloc(PGSIZE_12);
     384:	6505                	lui	a0,0x1
     386:	46f000ef          	jal	ff4 <malloc>
     38a:	00aab023          	sd	a0,0(s5)
        if (!mem[i]) { printf("  malloc failed at %d\n", i); return; }
     38e:	c53d                	beqz	a0,3fc <main+0x234>
        mem[i][0] = (char)(i & 0xFF);
     390:	0ffa7793          	zext.b	a5,s4
     394:	00f50023          	sb	a5,0(a0) # 1000 <malloc+0xc>
        mem[i][PGSIZE_12 - 1] = (char)((i + 1) & 0xFF);
     398:	6705                	lui	a4,0x1
     39a:	953a                	add	a0,a0,a4
     39c:	2785                	addiw	a5,a5,1
     39e:	fef50fa3          	sb	a5,-1(a0)
    for (int i = 0; i < SWAP_PAGES_12; i++) {
     3a2:	2a05                	addiw	s4,s4,1
     3a4:	0aa1                	addi	s5,s5,8
     3a6:	fd6a1fe3          	bne	s4,s6,384 <main+0x1bc>
     3aa:	86ca                	mv	a3,s2
    int errs = 0;
     3ac:	85a6                	mv	a1,s1
        if (mem[i][PGSIZE_12 - 1] != (char)((i + 1) & 0xFF)) errs++;
     3ae:	6805                	lui	a6,0x1
    for (int i = 0; i < SWAP_PAGES_12; i++) {
     3b0:	05000513          	li	a0,80
     3b4:	ae35                	j	6f0 <main+0x528>
        printf("Error: sys_setdisksched failed\n");
     3b6:	00001517          	auipc	a0,0x1
     3ba:	f5a50513          	addi	a0,a0,-166 # 1310 <malloc+0x31c>
     3be:	383000ef          	jal	f40 <printf>
     3c2:	bd49                	j	254 <main+0x8c>
        printf("Error: sys_setdisksched failed\n");
     3c4:	00001517          	auipc	a0,0x1
     3c8:	f4c50513          	addi	a0,a0,-180 # 1310 <malloc+0x31c>
     3cc:	375000ef          	jal	f40 <printf>
     3d0:	bde9                	j	2aa <main+0xe2>
        printf("  PASS: policy 99 rejected\n");
     3d2:	00001517          	auipc	a0,0x1
     3d6:	0de50513          	addi	a0,a0,222 # 14b0 <malloc+0x4bc>
     3da:	367000ef          	jal	f40 <printf>
     3de:	b7a9                	j	328 <main+0x160>
        printf("  PASS: policy -1 rejected\n");
     3e0:	00001517          	auipc	a0,0x1
     3e4:	11050513          	addi	a0,a0,272 # 14f0 <malloc+0x4fc>
     3e8:	359000ef          	jal	f40 <printf>
     3ec:	bf89                	j	33e <main+0x176>
        printf("  PASS: policy 2 rejected\n");
     3ee:	00001517          	auipc	a0,0x1
     3f2:	14250513          	addi	a0,a0,322 # 1530 <malloc+0x53c>
     3f6:	34b000ef          	jal	f40 <printf>
     3fa:	bfa9                	j	354 <main+0x18c>
        if (!mem[i]) { printf("  malloc failed at %d\n", i); return; }
     3fc:	85d2                	mv	a1,s4
     3fe:	00001517          	auipc	a0,0x1
     402:	1ba50513          	addi	a0,a0,442 # 15b8 <malloc+0x5c4>
     406:	33b000ef          	jal	f40 <printf>
    memset(&st, 0, sizeof(st));
     40a:	02000613          	li	a2,32
     40e:	4581                	li	a1,0
     410:	d2040513          	addi	a0,s0,-736
     414:	48e000ef          	jal	8a2 <memset>
    if (getvmstats(pid, &st) != 0) {
     418:	d2040593          	addi	a1,s0,-736
     41c:	854e                	mv	a0,s3
     41e:	776000ef          	jal	b94 <getvmstats>
     422:	32051063          	bnez	a0,742 <main+0x57a>
           st.disk_reads, st.disk_writes, st.avg_disk_latency / 100, st.avg_disk_latency % 100);
     426:	d3c42683          	lw	a3,-708(s0)
    printf("  FCFS stats -> reads=%d writes=%d avg_latency=%d.%d ticks\n",
     42a:	06400793          	li	a5,100
     42e:	02f6e73b          	remw	a4,a3,a5
     432:	02f6c6bb          	divw	a3,a3,a5
     436:	d3842603          	lw	a2,-712(s0)
     43a:	d3442583          	lw	a1,-716(s0)
     43e:	00001517          	auipc	a0,0x1
     442:	22250513          	addi	a0,a0,546 # 1660 <malloc+0x66c>
     446:	2fb000ef          	jal	f40 <printf>
    if (st.disk_writes > 0)
     44a:	d3842783          	lw	a5,-712(s0)
     44e:	30f05163          	blez	a5,750 <main+0x588>
        printf("  PASS: disk_writes > 0 (swap-out happened)\n");
     452:	00001517          	auipc	a0,0x1
     456:	24e50513          	addi	a0,a0,590 # 16a0 <malloc+0x6ac>
     45a:	2e7000ef          	jal	f40 <printf>
    if (st.disk_reads > 0)
     45e:	d3442783          	lw	a5,-716(s0)
     462:	2ef05e63          	blez	a5,75e <main+0x596>
        printf("  PASS: disk_reads > 0 (swap-in happened)\n");
     466:	00001517          	auipc	a0,0x1
     46a:	28a50513          	addi	a0,a0,650 # 16f0 <malloc+0x6fc>
     46e:	2d3000ef          	jal	f40 <printf>
    if (st.avg_disk_latency > 0)
     472:	d3c42783          	lw	a5,-708(s0)
     476:	2ef05b63          	blez	a5,76c <main+0x5a4>
        printf("  PASS: avg_latency > 0\n");
     47a:	00001517          	auipc	a0,0x1
     47e:	2c650513          	addi	a0,a0,710 # 1740 <malloc+0x74c>
     482:	2bf000ef          	jal	f40 <printf>
    printf("[3] setdisksched(SSTF)\n");
     486:	00001517          	auipc	a0,0x1
     48a:	31250513          	addi	a0,a0,786 # 1798 <malloc+0x7a4>
     48e:	2b3000ef          	jal	f40 <printf>
    if (setdisksched(SSTF_12) == 0)
     492:	4505                	li	a0,1
     494:	708000ef          	jal	b9c <setdisksched>
     498:	2e051163          	bnez	a0,77a <main+0x5b2>
        printf("  PASS: SSTF accepted\n");
     49c:	00001517          	auipc	a0,0x1
     4a0:	31450513          	addi	a0,a0,788 # 17b0 <malloc+0x7bc>
     4a4:	29d000ef          	jal	f40 <printf>
    printf("[4] getvmstats: invalid PID handling\n");
     4a8:	00001517          	auipc	a0,0x1
     4ac:	33850513          	addi	a0,a0,824 # 17e0 <malloc+0x7ec>
     4b0:	291000ef          	jal	f40 <printf>
    memset(&bad, 0, sizeof(bad));
     4b4:	02000613          	li	a2,32
     4b8:	4581                	li	a1,0
     4ba:	d4040513          	addi	a0,s0,-704
     4be:	3e4000ef          	jal	8a2 <memset>
    if (getvmstats(-1, &bad) < 0)
     4c2:	d4040593          	addi	a1,s0,-704
     4c6:	557d                	li	a0,-1
     4c8:	6cc000ef          	jal	b94 <getvmstats>
     4cc:	2a054e63          	bltz	a0,788 <main+0x5c0>
        printf("  FAIL: PID -1 accepted\n");
     4d0:	00001517          	auipc	a0,0x1
     4d4:	35850513          	addi	a0,a0,856 # 1828 <malloc+0x834>
     4d8:	269000ef          	jal	f40 <printf>
    if (getvmstats(99999, &bad) < 0)
     4dc:	d4040593          	addi	a1,s0,-704
     4e0:	6561                	lui	a0,0x18
     4e2:	69f50513          	addi	a0,a0,1695 # 1869f <base+0x1668f>
     4e6:	6ae000ef          	jal	b94 <getvmstats>
     4ea:	2a054663          	bltz	a0,796 <main+0x5ce>
        printf("  FAIL: PID 99999 accepted\n");
     4ee:	00001517          	auipc	a0,0x1
     4f2:	37a50513          	addi	a0,a0,890 # 1868 <malloc+0x874>
     4f6:	24b000ef          	jal	f40 <printf>
    printf("[5] stats are non-negative\n");
     4fa:	00001517          	auipc	a0,0x1
     4fe:	38e50513          	addi	a0,a0,910 # 1888 <malloc+0x894>
     502:	23f000ef          	jal	f40 <printf>
    if (st.disk_reads >= 0 && st.disk_writes >= 0 && st.avg_disk_latency >= 0)
     506:	d3442783          	lw	a5,-716(s0)
     50a:	d3842703          	lw	a4,-712(s0)
     50e:	8fd9                	or	a5,a5,a4
     510:	d3c42703          	lw	a4,-708(s0)
     514:	8fd9                	or	a5,a5,a4
     516:	2807d763          	bgez	a5,7a4 <main+0x5dc>
        printf("  FAIL: negative counter detected\n");
     51a:	00001517          	auipc	a0,0x1
     51e:	3b650513          	addi	a0,a0,950 # 18d0 <malloc+0x8dc>
     522:	21f000ef          	jal	f40 <printf>
    printf("=== Test l done ===\n");
     526:	00001517          	auipc	a0,0x1
     52a:	3d250513          	addi	a0,a0,978 # 18f8 <malloc+0x904>
     52e:	213000ef          	jal	f40 <printf>
  test_pa4_12();

  printf("\n--- PA4_13: FCFS vs SSTF latency ---\n");
     532:	00001517          	auipc	a0,0x1
     536:	3de50513          	addi	a0,a0,990 # 1910 <malloc+0x91c>
     53a:	207000ef          	jal	f40 <printf>
    printf("=== Test m: FCFS vs SSTF Latency Comparison ===\n");
     53e:	00001517          	auipc	a0,0x1
     542:	3fa50513          	addi	a0,a0,1018 # 1938 <malloc+0x944>
     546:	1fb000ef          	jal	f40 <printf>
    int pid = getpid2();
     54a:	612000ef          	jal	b5c <getpid2>
     54e:	84aa                	mv	s1,a0
    printf("[1] Running workload under FCFS...\n");
     550:	00001517          	auipc	a0,0x1
     554:	42050513          	addi	a0,a0,1056 # 1970 <malloc+0x97c>
     558:	1e9000ef          	jal	f40 <printf>
    int pid_fcfs = fork();
     55c:	550000ef          	jal	aac <fork>
    if (pid_fcfs == 0) {
     560:	24050963          	beqz	a0,7b2 <main+0x5ea>
    wait(0);
     564:	4501                	li	a0,0
     566:	556000ef          	jal	abc <wait>
    memset(&fcfs_st, 0, sizeof(fcfs_st));
     56a:	02000613          	li	a2,32
     56e:	4581                	li	a1,0
     570:	d2040513          	addi	a0,s0,-736
     574:	32e000ef          	jal	8a2 <memset>
    setdisksched(FCFS_13);
     578:	4501                	li	a0,0
     57a:	622000ef          	jal	b9c <setdisksched>
    strided_io_13();
     57e:	b85ff0ef          	jal	102 <strided_io_13>
    if (getvmstats(pid, &fcfs_st) != 0) {
     582:	d2040593          	addi	a1,s0,-736
     586:	8526                	mv	a0,s1
     588:	60c000ef          	jal	b94 <getvmstats>
     58c:	22051a63          	bnez	a0,7c0 <main+0x5f8>
           fcfs_st.avg_disk_latency / 100, fcfs_st.avg_disk_latency % 100);
     590:	d3c42683          	lw	a3,-708(s0)
    printf("  FCFS  -> reads=%d writes=%d avg_latency=%d.%d ticks\n",
     594:	06400793          	li	a5,100
     598:	02f6e73b          	remw	a4,a3,a5
     59c:	02f6c6bb          	divw	a3,a3,a5
     5a0:	d3842603          	lw	a2,-712(s0)
     5a4:	d3442583          	lw	a1,-716(s0)
     5a8:	00001517          	auipc	a0,0x1
     5ac:	41850513          	addi	a0,a0,1048 # 19c0 <malloc+0x9cc>
     5b0:	191000ef          	jal	f40 <printf>
    printf("[2] Running workload under SSTF...\n");
     5b4:	00001517          	auipc	a0,0x1
     5b8:	44450513          	addi	a0,a0,1092 # 19f8 <malloc+0xa04>
     5bc:	185000ef          	jal	f40 <printf>
    setdisksched(SSTF_13);
     5c0:	4505                	li	a0,1
     5c2:	5da000ef          	jal	b9c <setdisksched>
    strided_io_13();
     5c6:	b3dff0ef          	jal	102 <strided_io_13>
    memset(&after_sstf, 0, sizeof(after_sstf));
     5ca:	02000613          	li	a2,32
     5ce:	4581                	li	a1,0
     5d0:	d4040513          	addi	a0,s0,-704
     5d4:	2ce000ef          	jal	8a2 <memset>
    if (getvmstats(pid, &after_sstf) != 0) {
     5d8:	d4040593          	addi	a1,s0,-704
     5dc:	8526                	mv	a0,s1
     5de:	5b6000ef          	jal	b94 <getvmstats>
     5e2:	1e051663          	bnez	a0,7ce <main+0x606>
    sstf_st.avg_disk_latency = after_sstf.avg_disk_latency;
     5e6:	d5c42683          	lw	a3,-676(s0)
    printf("  SSTF  -> reads=%d writes=%d avg_disk_latency=%d.%d ticks\n",
     5ea:	06400793          	li	a5,100
    sstf_st.disk_writes      = after_sstf.disk_writes      - fcfs_st.disk_writes;
     5ee:	d5842803          	lw	a6,-680(s0)
     5f2:	d3842603          	lw	a2,-712(s0)
    sstf_st.disk_reads       = after_sstf.disk_reads       - fcfs_st.disk_reads;
     5f6:	d5442503          	lw	a0,-684(s0)
     5fa:	d3442583          	lw	a1,-716(s0)
    printf("  SSTF  -> reads=%d writes=%d avg_disk_latency=%d.%d ticks\n",
     5fe:	02f6e73b          	remw	a4,a3,a5
     602:	02f6c6bb          	divw	a3,a3,a5
     606:	40c8063b          	subw	a2,a6,a2
     60a:	40b505bb          	subw	a1,a0,a1
     60e:	00001517          	auipc	a0,0x1
     612:	43a50513          	addi	a0,a0,1082 # 1a48 <malloc+0xa54>
     616:	12b000ef          	jal	f40 <printf>
    printf("[3] Latency sanity checks\n");
     61a:	00001517          	auipc	a0,0x1
     61e:	46e50513          	addi	a0,a0,1134 # 1a88 <malloc+0xa94>
     622:	11f000ef          	jal	f40 <printf>
    if (fcfs_st.avg_disk_latency > 0)
     626:	d3c42783          	lw	a5,-708(s0)
     62a:	1af05963          	blez	a5,7dc <main+0x614>
        printf("  PASS: FCFS latency > 0\n");
     62e:	00001517          	auipc	a0,0x1
     632:	47a50513          	addi	a0,a0,1146 # 1aa8 <malloc+0xab4>
     636:	10b000ef          	jal	f40 <printf>
    if (after_sstf.avg_disk_latency > 0)
     63a:	d5c42783          	lw	a5,-676(s0)
     63e:	1af05663          	blez	a5,7ea <main+0x622>
        printf("  PASS: SSTF latency > 0\n");
     642:	00001517          	auipc	a0,0x1
     646:	4a650513          	addi	a0,a0,1190 # 1ae8 <malloc+0xaf4>
     64a:	0f7000ef          	jal	f40 <printf>
    if (after_sstf.avg_disk_latency <= fcfs_st.avg_disk_latency)
     64e:	d5c42783          	lw	a5,-676(s0)
     652:	d3c42683          	lw	a3,-708(s0)
     656:	1af6c163          	blt	a3,a5,7f8 <main+0x630>
        printf("  PASS: SSTF avg_latency <= FCFS avg_latency"
     65a:	06400593          	li	a1,100
     65e:	02b6e73b          	remw	a4,a3,a1
     662:	02b6c6bb          	divw	a3,a3,a1
     666:	02b7e63b          	remw	a2,a5,a1
     66a:	02b7c5bb          	divw	a1,a5,a1
     66e:	00001517          	auipc	a0,0x1
     672:	4ba50513          	addi	a0,a0,1210 # 1b28 <malloc+0xb34>
     676:	0cb000ef          	jal	f40 <printf>
    printf("[4] Data integrity after policy switch\n");
     67a:	00001517          	auipc	a0,0x1
     67e:	55e50513          	addi	a0,a0,1374 # 1bd8 <malloc+0xbe4>
     682:	0bf000ef          	jal	f40 <printf>
    printf("  PASS: process survived both scheduling policies\n");
     686:	00001517          	auipc	a0,0x1
     68a:	57a50513          	addi	a0,a0,1402 # 1c00 <malloc+0xc0c>
     68e:	0b3000ef          	jal	f40 <printf>
    printf("[5] Minimum latency >= rotational delay (C=7 ticks * 100)\n");
     692:	00001517          	auipc	a0,0x1
     696:	5a650513          	addi	a0,a0,1446 # 1c38 <malloc+0xc44>
     69a:	0a7000ef          	jal	f40 <printf>
    if (fcfs_st.avg_disk_latency >= 700)
     69e:	d3c42783          	lw	a5,-708(s0)
     6a2:	2bb00713          	li	a4,699
     6a6:	16f75063          	bge	a4,a5,806 <main+0x63e>
        printf("  PASS: FCFS avg_latency includes rotational delay\n");
     6aa:	00001517          	auipc	a0,0x1
     6ae:	5ce50513          	addi	a0,a0,1486 # 1c78 <malloc+0xc84>
     6b2:	08f000ef          	jal	f40 <printf>
    printf("=== Test m done ===\n");
     6b6:	00001517          	auipc	a0,0x1
     6ba:	63250513          	addi	a0,a0,1586 # 1ce8 <malloc+0xcf4>
     6be:	083000ef          	jal	f40 <printf>
  test_pa4_13();

  printf("\nPA4_D done.\n");
     6c2:	00001517          	auipc	a0,0x1
     6c6:	63e50513          	addi	a0,a0,1598 # 1d00 <malloc+0xd0c>
     6ca:	077000ef          	jal	f40 <printf>
  exit(0);
     6ce:	4501                	li	a0,0
     6d0:	3e4000ef          	jal	ab4 <exit>
        if (mem[i][0] != (char)(i & 0xFF)) errs++;
     6d4:	2585                	addiw	a1,a1,1
        if (mem[i][PGSIZE_12 - 1] != (char)((i + 1) & 0xFF)) errs++;
     6d6:	9742                	add	a4,a4,a6
     6d8:	2785                	addiw	a5,a5,1
     6da:	fff74703          	lbu	a4,-1(a4) # fff <malloc+0xb>
     6de:	0ff7f793          	zext.b	a5,a5
     6e2:	00f70363          	beq	a4,a5,6e8 <main+0x520>
     6e6:	2585                	addiw	a1,a1,1
    for (int i = 0; i < SWAP_PAGES_12; i++) {
     6e8:	2485                	addiw	s1,s1,1
     6ea:	06a1                	addi	a3,a3,8
     6ec:	00a48a63          	beq	s1,a0,700 <main+0x538>
        if (mem[i][0] != (char)(i & 0xFF)) errs++;
     6f0:	6298                	ld	a4,0(a3)
     6f2:	0ff4f793          	zext.b	a5,s1
     6f6:	00074603          	lbu	a2,0(a4)
     6fa:	fcf61de3          	bne	a2,a5,6d4 <main+0x50c>
     6fe:	bfe1                	j	6d6 <main+0x50e>
    if (errs == 0)
     700:	e19d                	bnez	a1,726 <main+0x55e>
        printf("  data integrity OK (%d pages)\n", SWAP_PAGES_12);
     702:	05000593          	li	a1,80
     706:	00001517          	auipc	a0,0x1
     70a:	eca50513          	addi	a0,a0,-310 # 15d0 <malloc+0x5dc>
     70e:	033000ef          	jal	f40 <printf>
    for (int i = 0; i < SWAP_PAGES_12; i++) free(mem[i]);
     712:	28090493          	addi	s1,s2,640
     716:	00093503          	ld	a0,0(s2)
     71a:	059000ef          	jal	f72 <free>
     71e:	0921                	addi	s2,s2,8
     720:	ff249be3          	bne	s1,s2,716 <main+0x54e>
     724:	b1dd                	j	40a <main+0x242>
        printf("  WARN: %d data mismatches\n", errs);
     726:	00001517          	auipc	a0,0x1
     72a:	eca50513          	addi	a0,a0,-310 # 15f0 <malloc+0x5fc>
     72e:	013000ef          	jal	f40 <printf>
     732:	b7c5                	j	712 <main+0x54a>
        printf("  FAIL: FCFS rejected — aborting\n");
     734:	00001517          	auipc	a0,0x1
     738:	edc50513          	addi	a0,a0,-292 # 1610 <malloc+0x61c>
     73c:	005000ef          	jal	f40 <printf>
        return;
     740:	bbcd                	j	532 <main+0x36a>
        printf("  FAIL: getvmstats returned error\n");
     742:	00001517          	auipc	a0,0x1
     746:	ef650513          	addi	a0,a0,-266 # 1638 <malloc+0x644>
     74a:	7f6000ef          	jal	f40 <printf>
        return;
     74e:	b3d5                	j	532 <main+0x36a>
        printf("  FAIL: disk_writes == 0\n");
     750:	00001517          	auipc	a0,0x1
     754:	f8050513          	addi	a0,a0,-128 # 16d0 <malloc+0x6dc>
     758:	7e8000ef          	jal	f40 <printf>
     75c:	b309                	j	45e <main+0x296>
        printf("  FAIL: disk_reads == 0\n");
     75e:	00001517          	auipc	a0,0x1
     762:	fc250513          	addi	a0,a0,-62 # 1720 <malloc+0x72c>
     766:	7da000ef          	jal	f40 <printf>
     76a:	b321                	j	472 <main+0x2aa>
        printf("  FAIL: avg_latency == 0 — latency model not running\n");
     76c:	00001517          	auipc	a0,0x1
     770:	ff450513          	addi	a0,a0,-12 # 1760 <malloc+0x76c>
     774:	7cc000ef          	jal	f40 <printf>
     778:	b339                	j	486 <main+0x2be>
        printf("  FAIL: SSTF rejected\n");
     77a:	00001517          	auipc	a0,0x1
     77e:	04e50513          	addi	a0,a0,78 # 17c8 <malloc+0x7d4>
     782:	7be000ef          	jal	f40 <printf>
     786:	b30d                	j	4a8 <main+0x2e0>
        printf("  PASS: PID -1 rejected\n");
     788:	00001517          	auipc	a0,0x1
     78c:	08050513          	addi	a0,a0,128 # 1808 <malloc+0x814>
     790:	7b0000ef          	jal	f40 <printf>
     794:	b3a1                	j	4dc <main+0x314>
        printf("  PASS: PID 99999 rejected\n");
     796:	00001517          	auipc	a0,0x1
     79a:	0b250513          	addi	a0,a0,178 # 1848 <malloc+0x854>
     79e:	7a2000ef          	jal	f40 <printf>
     7a2:	bba1                	j	4fa <main+0x332>
        printf("  PASS: all counters non-negative\n");
     7a4:	00001517          	auipc	a0,0x1
     7a8:	10450513          	addi	a0,a0,260 # 18a8 <malloc+0x8b4>
     7ac:	794000ef          	jal	f40 <printf>
     7b0:	bb9d                	j	526 <main+0x35e>
        setdisksched(FCFS_13);
     7b2:	3ea000ef          	jal	b9c <setdisksched>
        strided_io_13();
     7b6:	94dff0ef          	jal	102 <strided_io_13>
        exit(0);
     7ba:	4501                	li	a0,0
     7bc:	2f8000ef          	jal	ab4 <exit>
        printf("  FAIL: getvmstats (FCFS) error\n");
     7c0:	00001517          	auipc	a0,0x1
     7c4:	1d850513          	addi	a0,a0,472 # 1998 <malloc+0x9a4>
     7c8:	778000ef          	jal	f40 <printf>
        return;
     7cc:	bddd                	j	6c2 <main+0x4fa>
        printf("  FAIL: getvmstats (SSTF) error\n");
     7ce:	00001517          	auipc	a0,0x1
     7d2:	25250513          	addi	a0,a0,594 # 1a20 <malloc+0xa2c>
     7d6:	76a000ef          	jal	f40 <printf>
        return;
     7da:	b5e5                	j	6c2 <main+0x4fa>
        printf("  FAIL: FCFS latency == 0\n");
     7dc:	00001517          	auipc	a0,0x1
     7e0:	2ec50513          	addi	a0,a0,748 # 1ac8 <malloc+0xad4>
     7e4:	75c000ef          	jal	f40 <printf>
     7e8:	bd89                	j	63a <main+0x472>
        printf("  FAIL: SSTF latency == 0\n");
     7ea:	00001517          	auipc	a0,0x1
     7ee:	31e50513          	addi	a0,a0,798 # 1b08 <malloc+0xb14>
     7f2:	74e000ef          	jal	f40 <printf>
     7f6:	bda1                	j	64e <main+0x486>
        printf("  NOTE: SSTF avg_latency > FCFS avg_latency — workload"
     7f8:	00001517          	auipc	a0,0x1
     7fc:	37050513          	addi	a0,a0,880 # 1b68 <malloc+0xb74>
     800:	740000ef          	jal	f40 <printf>
     804:	bd9d                	j	67a <main+0x4b2>
        printf("  FAIL: FCFS avg_disk_latency %d.%d < 7.00 ticks\n",
     806:	06400593          	li	a1,100
     80a:	02b7e63b          	remw	a2,a5,a1
     80e:	02b7c5bb          	divw	a1,a5,a1
     812:	00001517          	auipc	a0,0x1
     816:	49e50513          	addi	a0,a0,1182 # 1cb0 <malloc+0xcbc>
     81a:	726000ef          	jal	f40 <printf>
     81e:	bd61                	j	6b6 <main+0x4ee>

0000000000000820 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
     820:	1141                	addi	sp,sp,-16
     822:	e406                	sd	ra,8(sp)
     824:	e022                	sd	s0,0(sp)
     826:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
     828:	9a1ff0ef          	jal	1c8 <main>
  exit(r);
     82c:	288000ef          	jal	ab4 <exit>

0000000000000830 <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
     830:	1141                	addi	sp,sp,-16
     832:	e422                	sd	s0,8(sp)
     834:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
     836:	87aa                	mv	a5,a0
     838:	0585                	addi	a1,a1,1
     83a:	0785                	addi	a5,a5,1
     83c:	fff5c703          	lbu	a4,-1(a1)
     840:	fee78fa3          	sb	a4,-1(a5)
     844:	fb75                	bnez	a4,838 <strcpy+0x8>
    ;
  return os;
}
     846:	6422                	ld	s0,8(sp)
     848:	0141                	addi	sp,sp,16
     84a:	8082                	ret

000000000000084c <strcmp>:

int
strcmp(const char *p, const char *q)
{
     84c:	1141                	addi	sp,sp,-16
     84e:	e422                	sd	s0,8(sp)
     850:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
     852:	00054783          	lbu	a5,0(a0)
     856:	cb91                	beqz	a5,86a <strcmp+0x1e>
     858:	0005c703          	lbu	a4,0(a1)
     85c:	00f71763          	bne	a4,a5,86a <strcmp+0x1e>
    p++, q++;
     860:	0505                	addi	a0,a0,1
     862:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
     864:	00054783          	lbu	a5,0(a0)
     868:	fbe5                	bnez	a5,858 <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
     86a:	0005c503          	lbu	a0,0(a1)
}
     86e:	40a7853b          	subw	a0,a5,a0
     872:	6422                	ld	s0,8(sp)
     874:	0141                	addi	sp,sp,16
     876:	8082                	ret

0000000000000878 <strlen>:

uint
strlen(const char *s)
{
     878:	1141                	addi	sp,sp,-16
     87a:	e422                	sd	s0,8(sp)
     87c:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
     87e:	00054783          	lbu	a5,0(a0)
     882:	cf91                	beqz	a5,89e <strlen+0x26>
     884:	0505                	addi	a0,a0,1
     886:	87aa                	mv	a5,a0
     888:	86be                	mv	a3,a5
     88a:	0785                	addi	a5,a5,1
     88c:	fff7c703          	lbu	a4,-1(a5)
     890:	ff65                	bnez	a4,888 <strlen+0x10>
     892:	40a6853b          	subw	a0,a3,a0
     896:	2505                	addiw	a0,a0,1
    ;
  return n;
}
     898:	6422                	ld	s0,8(sp)
     89a:	0141                	addi	sp,sp,16
     89c:	8082                	ret
  for(n = 0; s[n]; n++)
     89e:	4501                	li	a0,0
     8a0:	bfe5                	j	898 <strlen+0x20>

00000000000008a2 <memset>:

void*
memset(void *dst, int c, uint n)
{
     8a2:	1141                	addi	sp,sp,-16
     8a4:	e422                	sd	s0,8(sp)
     8a6:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
     8a8:	ca19                	beqz	a2,8be <memset+0x1c>
     8aa:	87aa                	mv	a5,a0
     8ac:	1602                	slli	a2,a2,0x20
     8ae:	9201                	srli	a2,a2,0x20
     8b0:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
     8b4:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
     8b8:	0785                	addi	a5,a5,1
     8ba:	fee79de3          	bne	a5,a4,8b4 <memset+0x12>
  }
  return dst;
}
     8be:	6422                	ld	s0,8(sp)
     8c0:	0141                	addi	sp,sp,16
     8c2:	8082                	ret

00000000000008c4 <strchr>:

char*
strchr(const char *s, char c)
{
     8c4:	1141                	addi	sp,sp,-16
     8c6:	e422                	sd	s0,8(sp)
     8c8:	0800                	addi	s0,sp,16
  for(; *s; s++)
     8ca:	00054783          	lbu	a5,0(a0)
     8ce:	cb99                	beqz	a5,8e4 <strchr+0x20>
    if(*s == c)
     8d0:	00f58763          	beq	a1,a5,8de <strchr+0x1a>
  for(; *s; s++)
     8d4:	0505                	addi	a0,a0,1
     8d6:	00054783          	lbu	a5,0(a0)
     8da:	fbfd                	bnez	a5,8d0 <strchr+0xc>
      return (char*)s;
  return 0;
     8dc:	4501                	li	a0,0
}
     8de:	6422                	ld	s0,8(sp)
     8e0:	0141                	addi	sp,sp,16
     8e2:	8082                	ret
  return 0;
     8e4:	4501                	li	a0,0
     8e6:	bfe5                	j	8de <strchr+0x1a>

00000000000008e8 <gets>:

char*
gets(char *buf, int max)
{
     8e8:	711d                	addi	sp,sp,-96
     8ea:	ec86                	sd	ra,88(sp)
     8ec:	e8a2                	sd	s0,80(sp)
     8ee:	e4a6                	sd	s1,72(sp)
     8f0:	e0ca                	sd	s2,64(sp)
     8f2:	fc4e                	sd	s3,56(sp)
     8f4:	f852                	sd	s4,48(sp)
     8f6:	f456                	sd	s5,40(sp)
     8f8:	f05a                	sd	s6,32(sp)
     8fa:	ec5e                	sd	s7,24(sp)
     8fc:	1080                	addi	s0,sp,96
     8fe:	8baa                	mv	s7,a0
     900:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
     902:	892a                	mv	s2,a0
     904:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
     906:	4aa9                	li	s5,10
     908:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
     90a:	89a6                	mv	s3,s1
     90c:	2485                	addiw	s1,s1,1
     90e:	0344d663          	bge	s1,s4,93a <gets+0x52>
    cc = read(0, &c, 1);
     912:	4605                	li	a2,1
     914:	faf40593          	addi	a1,s0,-81
     918:	4501                	li	a0,0
     91a:	1b2000ef          	jal	acc <read>
    if(cc < 1)
     91e:	00a05e63          	blez	a0,93a <gets+0x52>
    buf[i++] = c;
     922:	faf44783          	lbu	a5,-81(s0)
     926:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
     92a:	01578763          	beq	a5,s5,938 <gets+0x50>
     92e:	0905                	addi	s2,s2,1
     930:	fd679de3          	bne	a5,s6,90a <gets+0x22>
    buf[i++] = c;
     934:	89a6                	mv	s3,s1
     936:	a011                	j	93a <gets+0x52>
     938:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
     93a:	99de                	add	s3,s3,s7
     93c:	00098023          	sb	zero,0(s3)
  return buf;
}
     940:	855e                	mv	a0,s7
     942:	60e6                	ld	ra,88(sp)
     944:	6446                	ld	s0,80(sp)
     946:	64a6                	ld	s1,72(sp)
     948:	6906                	ld	s2,64(sp)
     94a:	79e2                	ld	s3,56(sp)
     94c:	7a42                	ld	s4,48(sp)
     94e:	7aa2                	ld	s5,40(sp)
     950:	7b02                	ld	s6,32(sp)
     952:	6be2                	ld	s7,24(sp)
     954:	6125                	addi	sp,sp,96
     956:	8082                	ret

0000000000000958 <stat>:

int
stat(const char *n, struct stat *st)
{
     958:	1101                	addi	sp,sp,-32
     95a:	ec06                	sd	ra,24(sp)
     95c:	e822                	sd	s0,16(sp)
     95e:	e04a                	sd	s2,0(sp)
     960:	1000                	addi	s0,sp,32
     962:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
     964:	4581                	li	a1,0
     966:	18e000ef          	jal	af4 <open>
  if(fd < 0)
     96a:	02054263          	bltz	a0,98e <stat+0x36>
     96e:	e426                	sd	s1,8(sp)
     970:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
     972:	85ca                	mv	a1,s2
     974:	198000ef          	jal	b0c <fstat>
     978:	892a                	mv	s2,a0
  close(fd);
     97a:	8526                	mv	a0,s1
     97c:	160000ef          	jal	adc <close>
  return r;
     980:	64a2                	ld	s1,8(sp)
}
     982:	854a                	mv	a0,s2
     984:	60e2                	ld	ra,24(sp)
     986:	6442                	ld	s0,16(sp)
     988:	6902                	ld	s2,0(sp)
     98a:	6105                	addi	sp,sp,32
     98c:	8082                	ret
    return -1;
     98e:	597d                	li	s2,-1
     990:	bfcd                	j	982 <stat+0x2a>

0000000000000992 <atoi>:

int
atoi(const char *s)
{
     992:	1141                	addi	sp,sp,-16
     994:	e422                	sd	s0,8(sp)
     996:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
     998:	00054683          	lbu	a3,0(a0)
     99c:	fd06879b          	addiw	a5,a3,-48
     9a0:	0ff7f793          	zext.b	a5,a5
     9a4:	4625                	li	a2,9
     9a6:	02f66863          	bltu	a2,a5,9d6 <atoi+0x44>
     9aa:	872a                	mv	a4,a0
  n = 0;
     9ac:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
     9ae:	0705                	addi	a4,a4,1
     9b0:	0025179b          	slliw	a5,a0,0x2
     9b4:	9fa9                	addw	a5,a5,a0
     9b6:	0017979b          	slliw	a5,a5,0x1
     9ba:	9fb5                	addw	a5,a5,a3
     9bc:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
     9c0:	00074683          	lbu	a3,0(a4)
     9c4:	fd06879b          	addiw	a5,a3,-48
     9c8:	0ff7f793          	zext.b	a5,a5
     9cc:	fef671e3          	bgeu	a2,a5,9ae <atoi+0x1c>
  return n;
}
     9d0:	6422                	ld	s0,8(sp)
     9d2:	0141                	addi	sp,sp,16
     9d4:	8082                	ret
  n = 0;
     9d6:	4501                	li	a0,0
     9d8:	bfe5                	j	9d0 <atoi+0x3e>

00000000000009da <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
     9da:	1141                	addi	sp,sp,-16
     9dc:	e422                	sd	s0,8(sp)
     9de:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
     9e0:	02b57463          	bgeu	a0,a1,a08 <memmove+0x2e>
    while(n-- > 0)
     9e4:	00c05f63          	blez	a2,a02 <memmove+0x28>
     9e8:	1602                	slli	a2,a2,0x20
     9ea:	9201                	srli	a2,a2,0x20
     9ec:	00c507b3          	add	a5,a0,a2
  dst = vdst;
     9f0:	872a                	mv	a4,a0
      *dst++ = *src++;
     9f2:	0585                	addi	a1,a1,1
     9f4:	0705                	addi	a4,a4,1
     9f6:	fff5c683          	lbu	a3,-1(a1)
     9fa:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
     9fe:	fef71ae3          	bne	a4,a5,9f2 <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
     a02:	6422                	ld	s0,8(sp)
     a04:	0141                	addi	sp,sp,16
     a06:	8082                	ret
    dst += n;
     a08:	00c50733          	add	a4,a0,a2
    src += n;
     a0c:	95b2                	add	a1,a1,a2
    while(n-- > 0)
     a0e:	fec05ae3          	blez	a2,a02 <memmove+0x28>
     a12:	fff6079b          	addiw	a5,a2,-1
     a16:	1782                	slli	a5,a5,0x20
     a18:	9381                	srli	a5,a5,0x20
     a1a:	fff7c793          	not	a5,a5
     a1e:	97ba                	add	a5,a5,a4
      *--dst = *--src;
     a20:	15fd                	addi	a1,a1,-1
     a22:	177d                	addi	a4,a4,-1
     a24:	0005c683          	lbu	a3,0(a1)
     a28:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
     a2c:	fee79ae3          	bne	a5,a4,a20 <memmove+0x46>
     a30:	bfc9                	j	a02 <memmove+0x28>

0000000000000a32 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
     a32:	1141                	addi	sp,sp,-16
     a34:	e422                	sd	s0,8(sp)
     a36:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
     a38:	ca05                	beqz	a2,a68 <memcmp+0x36>
     a3a:	fff6069b          	addiw	a3,a2,-1
     a3e:	1682                	slli	a3,a3,0x20
     a40:	9281                	srli	a3,a3,0x20
     a42:	0685                	addi	a3,a3,1
     a44:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
     a46:	00054783          	lbu	a5,0(a0)
     a4a:	0005c703          	lbu	a4,0(a1)
     a4e:	00e79863          	bne	a5,a4,a5e <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
     a52:	0505                	addi	a0,a0,1
    p2++;
     a54:	0585                	addi	a1,a1,1
  while (n-- > 0) {
     a56:	fed518e3          	bne	a0,a3,a46 <memcmp+0x14>
  }
  return 0;
     a5a:	4501                	li	a0,0
     a5c:	a019                	j	a62 <memcmp+0x30>
      return *p1 - *p2;
     a5e:	40e7853b          	subw	a0,a5,a4
}
     a62:	6422                	ld	s0,8(sp)
     a64:	0141                	addi	sp,sp,16
     a66:	8082                	ret
  return 0;
     a68:	4501                	li	a0,0
     a6a:	bfe5                	j	a62 <memcmp+0x30>

0000000000000a6c <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
     a6c:	1141                	addi	sp,sp,-16
     a6e:	e406                	sd	ra,8(sp)
     a70:	e022                	sd	s0,0(sp)
     a72:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
     a74:	f67ff0ef          	jal	9da <memmove>
}
     a78:	60a2                	ld	ra,8(sp)
     a7a:	6402                	ld	s0,0(sp)
     a7c:	0141                	addi	sp,sp,16
     a7e:	8082                	ret

0000000000000a80 <sbrk>:

char *
sbrk(int n) {
     a80:	1141                	addi	sp,sp,-16
     a82:	e406                	sd	ra,8(sp)
     a84:	e022                	sd	s0,0(sp)
     a86:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
     a88:	4585                	li	a1,1
     a8a:	0b2000ef          	jal	b3c <sys_sbrk>
}
     a8e:	60a2                	ld	ra,8(sp)
     a90:	6402                	ld	s0,0(sp)
     a92:	0141                	addi	sp,sp,16
     a94:	8082                	ret

0000000000000a96 <sbrklazy>:

char *
sbrklazy(int n) {
     a96:	1141                	addi	sp,sp,-16
     a98:	e406                	sd	ra,8(sp)
     a9a:	e022                	sd	s0,0(sp)
     a9c:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
     a9e:	4589                	li	a1,2
     aa0:	09c000ef          	jal	b3c <sys_sbrk>
}
     aa4:	60a2                	ld	ra,8(sp)
     aa6:	6402                	ld	s0,0(sp)
     aa8:	0141                	addi	sp,sp,16
     aaa:	8082                	ret

0000000000000aac <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
     aac:	4885                	li	a7,1
 ecall
     aae:	00000073          	ecall
 ret
     ab2:	8082                	ret

0000000000000ab4 <exit>:
.global exit
exit:
 li a7, SYS_exit
     ab4:	4889                	li	a7,2
 ecall
     ab6:	00000073          	ecall
 ret
     aba:	8082                	ret

0000000000000abc <wait>:
.global wait
wait:
 li a7, SYS_wait
     abc:	488d                	li	a7,3
 ecall
     abe:	00000073          	ecall
 ret
     ac2:	8082                	ret

0000000000000ac4 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
     ac4:	4891                	li	a7,4
 ecall
     ac6:	00000073          	ecall
 ret
     aca:	8082                	ret

0000000000000acc <read>:
.global read
read:
 li a7, SYS_read
     acc:	4895                	li	a7,5
 ecall
     ace:	00000073          	ecall
 ret
     ad2:	8082                	ret

0000000000000ad4 <write>:
.global write
write:
 li a7, SYS_write
     ad4:	48c1                	li	a7,16
 ecall
     ad6:	00000073          	ecall
 ret
     ada:	8082                	ret

0000000000000adc <close>:
.global close
close:
 li a7, SYS_close
     adc:	48d5                	li	a7,21
 ecall
     ade:	00000073          	ecall
 ret
     ae2:	8082                	ret

0000000000000ae4 <kill>:
.global kill
kill:
 li a7, SYS_kill
     ae4:	4899                	li	a7,6
 ecall
     ae6:	00000073          	ecall
 ret
     aea:	8082                	ret

0000000000000aec <exec>:
.global exec
exec:
 li a7, SYS_exec
     aec:	489d                	li	a7,7
 ecall
     aee:	00000073          	ecall
 ret
     af2:	8082                	ret

0000000000000af4 <open>:
.global open
open:
 li a7, SYS_open
     af4:	48bd                	li	a7,15
 ecall
     af6:	00000073          	ecall
 ret
     afa:	8082                	ret

0000000000000afc <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
     afc:	48c5                	li	a7,17
 ecall
     afe:	00000073          	ecall
 ret
     b02:	8082                	ret

0000000000000b04 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
     b04:	48c9                	li	a7,18
 ecall
     b06:	00000073          	ecall
 ret
     b0a:	8082                	ret

0000000000000b0c <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
     b0c:	48a1                	li	a7,8
 ecall
     b0e:	00000073          	ecall
 ret
     b12:	8082                	ret

0000000000000b14 <link>:
.global link
link:
 li a7, SYS_link
     b14:	48cd                	li	a7,19
 ecall
     b16:	00000073          	ecall
 ret
     b1a:	8082                	ret

0000000000000b1c <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
     b1c:	48d1                	li	a7,20
 ecall
     b1e:	00000073          	ecall
 ret
     b22:	8082                	ret

0000000000000b24 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
     b24:	48a5                	li	a7,9
 ecall
     b26:	00000073          	ecall
 ret
     b2a:	8082                	ret

0000000000000b2c <dup>:
.global dup
dup:
 li a7, SYS_dup
     b2c:	48a9                	li	a7,10
 ecall
     b2e:	00000073          	ecall
 ret
     b32:	8082                	ret

0000000000000b34 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
     b34:	48ad                	li	a7,11
 ecall
     b36:	00000073          	ecall
 ret
     b3a:	8082                	ret

0000000000000b3c <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
     b3c:	48b1                	li	a7,12
 ecall
     b3e:	00000073          	ecall
 ret
     b42:	8082                	ret

0000000000000b44 <pause>:
.global pause
pause:
 li a7, SYS_pause
     b44:	48b5                	li	a7,13
 ecall
     b46:	00000073          	ecall
 ret
     b4a:	8082                	ret

0000000000000b4c <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
     b4c:	48b9                	li	a7,14
 ecall
     b4e:	00000073          	ecall
 ret
     b52:	8082                	ret

0000000000000b54 <hello>:
.global hello
hello:
 li a7, SYS_hello
     b54:	48d9                	li	a7,22
 ecall
     b56:	00000073          	ecall
 ret
     b5a:	8082                	ret

0000000000000b5c <getpid2>:
.global getpid2
getpid2:
 li a7, SYS_getpid2
     b5c:	48dd                	li	a7,23
 ecall
     b5e:	00000073          	ecall
 ret
     b62:	8082                	ret

0000000000000b64 <getppid>:
.global getppid
getppid:
 li a7, SYS_getppid
     b64:	48e1                	li	a7,24
 ecall
     b66:	00000073          	ecall
 ret
     b6a:	8082                	ret

0000000000000b6c <getnumchild>:
.global getnumchild
getnumchild:
 li a7, SYS_getnumchild
     b6c:	48e5                	li	a7,25
 ecall
     b6e:	00000073          	ecall
 ret
     b72:	8082                	ret

0000000000000b74 <getsyscount>:
.global getsyscount
getsyscount:
 li a7, SYS_getsyscount
     b74:	48e9                	li	a7,26
 ecall
     b76:	00000073          	ecall
 ret
     b7a:	8082                	ret

0000000000000b7c <getchildsyscount>:
.global getchildsyscount
getchildsyscount:
 li a7, SYS_getchildsyscount
     b7c:	48ed                	li	a7,27
 ecall
     b7e:	00000073          	ecall
 ret
     b82:	8082                	ret

0000000000000b84 <getlevel>:
.global getlevel
getlevel:
 li a7, SYS_getlevel
     b84:	48f1                	li	a7,28
 ecall
     b86:	00000073          	ecall
 ret
     b8a:	8082                	ret

0000000000000b8c <getmlfqinfo>:
.global getmlfqinfo
getmlfqinfo:
 li a7, SYS_getmlfqinfo
     b8c:	48f5                	li	a7,29
 ecall
     b8e:	00000073          	ecall
 ret
     b92:	8082                	ret

0000000000000b94 <getvmstats>:
.global getvmstats
getvmstats:
 li a7, SYS_getvmstats
     b94:	48f9                	li	a7,30
 ecall
     b96:	00000073          	ecall
 ret
     b9a:	8082                	ret

0000000000000b9c <setdisksched>:
.global setdisksched
setdisksched:
 li a7, SYS_setdisksched
     b9c:	48fd                	li	a7,31
 ecall
     b9e:	00000073          	ecall
 ret
     ba2:	8082                	ret

0000000000000ba4 <setfaileddisk>:
.global setfaileddisk
setfaileddisk:
 li a7, SYS_setfaileddisk
     ba4:	02000893          	li	a7,32
 ecall
     ba8:	00000073          	ecall
 ret
     bac:	8082                	ret

0000000000000bae <setraidmode>:
.global setraidmode
setraidmode:
 li a7, SYS_setraidmode
     bae:	02100893          	li	a7,33
 ecall
     bb2:	00000073          	ecall
 ret
     bb6:	8082                	ret

0000000000000bb8 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
     bb8:	1101                	addi	sp,sp,-32
     bba:	ec06                	sd	ra,24(sp)
     bbc:	e822                	sd	s0,16(sp)
     bbe:	1000                	addi	s0,sp,32
     bc0:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
     bc4:	4605                	li	a2,1
     bc6:	fef40593          	addi	a1,s0,-17
     bca:	f0bff0ef          	jal	ad4 <write>
}
     bce:	60e2                	ld	ra,24(sp)
     bd0:	6442                	ld	s0,16(sp)
     bd2:	6105                	addi	sp,sp,32
     bd4:	8082                	ret

0000000000000bd6 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
     bd6:	715d                	addi	sp,sp,-80
     bd8:	e486                	sd	ra,72(sp)
     bda:	e0a2                	sd	s0,64(sp)
     bdc:	f84a                	sd	s2,48(sp)
     bde:	0880                	addi	s0,sp,80
     be0:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if(sgn && xx < 0){
     be2:	c299                	beqz	a3,be8 <printint+0x12>
     be4:	0805c363          	bltz	a1,c6a <printint+0x94>
  neg = 0;
     be8:	4881                	li	a7,0
     bea:	fb840693          	addi	a3,s0,-72
    x = -xx;
  } else {
    x = xx;
  }

  i = 0;
     bee:	4781                	li	a5,0
  do{
    buf[i++] = digits[x % base];
     bf0:	00001517          	auipc	a0,0x1
     bf4:	12850513          	addi	a0,a0,296 # 1d18 <digits>
     bf8:	883e                	mv	a6,a5
     bfa:	2785                	addiw	a5,a5,1
     bfc:	02c5f733          	remu	a4,a1,a2
     c00:	972a                	add	a4,a4,a0
     c02:	00074703          	lbu	a4,0(a4)
     c06:	00e68023          	sb	a4,0(a3)
  }while((x /= base) != 0);
     c0a:	872e                	mv	a4,a1
     c0c:	02c5d5b3          	divu	a1,a1,a2
     c10:	0685                	addi	a3,a3,1
     c12:	fec773e3          	bgeu	a4,a2,bf8 <printint+0x22>
  if(neg)
     c16:	00088b63          	beqz	a7,c2c <printint+0x56>
    buf[i++] = '-';
     c1a:	fd078793          	addi	a5,a5,-48
     c1e:	97a2                	add	a5,a5,s0
     c20:	02d00713          	li	a4,45
     c24:	fee78423          	sb	a4,-24(a5)
     c28:	0028079b          	addiw	a5,a6,2 # 1002 <malloc+0xe>

  while(--i >= 0)
     c2c:	02f05a63          	blez	a5,c60 <printint+0x8a>
     c30:	fc26                	sd	s1,56(sp)
     c32:	f44e                	sd	s3,40(sp)
     c34:	fb840713          	addi	a4,s0,-72
     c38:	00f704b3          	add	s1,a4,a5
     c3c:	fff70993          	addi	s3,a4,-1
     c40:	99be                	add	s3,s3,a5
     c42:	37fd                	addiw	a5,a5,-1
     c44:	1782                	slli	a5,a5,0x20
     c46:	9381                	srli	a5,a5,0x20
     c48:	40f989b3          	sub	s3,s3,a5
    putc(fd, buf[i]);
     c4c:	fff4c583          	lbu	a1,-1(s1)
     c50:	854a                	mv	a0,s2
     c52:	f67ff0ef          	jal	bb8 <putc>
  while(--i >= 0)
     c56:	14fd                	addi	s1,s1,-1
     c58:	ff349ae3          	bne	s1,s3,c4c <printint+0x76>
     c5c:	74e2                	ld	s1,56(sp)
     c5e:	79a2                	ld	s3,40(sp)
}
     c60:	60a6                	ld	ra,72(sp)
     c62:	6406                	ld	s0,64(sp)
     c64:	7942                	ld	s2,48(sp)
     c66:	6161                	addi	sp,sp,80
     c68:	8082                	ret
    x = -xx;
     c6a:	40b005b3          	neg	a1,a1
    neg = 1;
     c6e:	4885                	li	a7,1
    x = -xx;
     c70:	bfad                	j	bea <printint+0x14>

0000000000000c72 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
     c72:	711d                	addi	sp,sp,-96
     c74:	ec86                	sd	ra,88(sp)
     c76:	e8a2                	sd	s0,80(sp)
     c78:	e0ca                	sd	s2,64(sp)
     c7a:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
     c7c:	0005c903          	lbu	s2,0(a1)
     c80:	28090663          	beqz	s2,f0c <vprintf+0x29a>
     c84:	e4a6                	sd	s1,72(sp)
     c86:	fc4e                	sd	s3,56(sp)
     c88:	f852                	sd	s4,48(sp)
     c8a:	f456                	sd	s5,40(sp)
     c8c:	f05a                	sd	s6,32(sp)
     c8e:	ec5e                	sd	s7,24(sp)
     c90:	e862                	sd	s8,16(sp)
     c92:	e466                	sd	s9,8(sp)
     c94:	8b2a                	mv	s6,a0
     c96:	8a2e                	mv	s4,a1
     c98:	8bb2                	mv	s7,a2
  state = 0;
     c9a:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
     c9c:	4481                	li	s1,0
     c9e:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
     ca0:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
     ca4:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
     ca8:	06c00c93          	li	s9,108
     cac:	a005                	j	ccc <vprintf+0x5a>
        putc(fd, c0);
     cae:	85ca                	mv	a1,s2
     cb0:	855a                	mv	a0,s6
     cb2:	f07ff0ef          	jal	bb8 <putc>
     cb6:	a019                	j	cbc <vprintf+0x4a>
    } else if(state == '%'){
     cb8:	03598263          	beq	s3,s5,cdc <vprintf+0x6a>
  for(i = 0; fmt[i]; i++){
     cbc:	2485                	addiw	s1,s1,1
     cbe:	8726                	mv	a4,s1
     cc0:	009a07b3          	add	a5,s4,s1
     cc4:	0007c903          	lbu	s2,0(a5)
     cc8:	22090a63          	beqz	s2,efc <vprintf+0x28a>
    c0 = fmt[i] & 0xff;
     ccc:	0009079b          	sext.w	a5,s2
    if(state == 0){
     cd0:	fe0994e3          	bnez	s3,cb8 <vprintf+0x46>
      if(c0 == '%'){
     cd4:	fd579de3          	bne	a5,s5,cae <vprintf+0x3c>
        state = '%';
     cd8:	89be                	mv	s3,a5
     cda:	b7cd                	j	cbc <vprintf+0x4a>
      if(c0) c1 = fmt[i+1] & 0xff;
     cdc:	00ea06b3          	add	a3,s4,a4
     ce0:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
     ce4:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
     ce6:	c681                	beqz	a3,cee <vprintf+0x7c>
     ce8:	9752                	add	a4,a4,s4
     cea:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
     cee:	05878363          	beq	a5,s8,d34 <vprintf+0xc2>
      } else if(c0 == 'l' && c1 == 'd'){
     cf2:	05978d63          	beq	a5,s9,d4c <vprintf+0xda>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
     cf6:	07500713          	li	a4,117
     cfa:	0ee78763          	beq	a5,a4,de8 <vprintf+0x176>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
     cfe:	07800713          	li	a4,120
     d02:	12e78963          	beq	a5,a4,e34 <vprintf+0x1c2>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
     d06:	07000713          	li	a4,112
     d0a:	14e78e63          	beq	a5,a4,e66 <vprintf+0x1f4>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 'c'){
     d0e:	06300713          	li	a4,99
     d12:	18e78e63          	beq	a5,a4,eae <vprintf+0x23c>
        putc(fd, va_arg(ap, uint32));
      } else if(c0 == 's'){
     d16:	07300713          	li	a4,115
     d1a:	1ae78463          	beq	a5,a4,ec2 <vprintf+0x250>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
     d1e:	02500713          	li	a4,37
     d22:	04e79563          	bne	a5,a4,d6c <vprintf+0xfa>
        putc(fd, '%');
     d26:	02500593          	li	a1,37
     d2a:	855a                	mv	a0,s6
     d2c:	e8dff0ef          	jal	bb8 <putc>
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
     d30:	4981                	li	s3,0
     d32:	b769                	j	cbc <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 10, 1);
     d34:	008b8913          	addi	s2,s7,8
     d38:	4685                	li	a3,1
     d3a:	4629                	li	a2,10
     d3c:	000ba583          	lw	a1,0(s7)
     d40:	855a                	mv	a0,s6
     d42:	e95ff0ef          	jal	bd6 <printint>
     d46:	8bca                	mv	s7,s2
      state = 0;
     d48:	4981                	li	s3,0
     d4a:	bf8d                	j	cbc <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'd'){
     d4c:	06400793          	li	a5,100
     d50:	02f68963          	beq	a3,a5,d82 <vprintf+0x110>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
     d54:	06c00793          	li	a5,108
     d58:	04f68263          	beq	a3,a5,d9c <vprintf+0x12a>
      } else if(c0 == 'l' && c1 == 'u'){
     d5c:	07500793          	li	a5,117
     d60:	0af68063          	beq	a3,a5,e00 <vprintf+0x18e>
      } else if(c0 == 'l' && c1 == 'x'){
     d64:	07800793          	li	a5,120
     d68:	0ef68263          	beq	a3,a5,e4c <vprintf+0x1da>
        putc(fd, '%');
     d6c:	02500593          	li	a1,37
     d70:	855a                	mv	a0,s6
     d72:	e47ff0ef          	jal	bb8 <putc>
        putc(fd, c0);
     d76:	85ca                	mv	a1,s2
     d78:	855a                	mv	a0,s6
     d7a:	e3fff0ef          	jal	bb8 <putc>
      state = 0;
     d7e:	4981                	li	s3,0
     d80:	bf35                	j	cbc <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
     d82:	008b8913          	addi	s2,s7,8
     d86:	4685                	li	a3,1
     d88:	4629                	li	a2,10
     d8a:	000bb583          	ld	a1,0(s7)
     d8e:	855a                	mv	a0,s6
     d90:	e47ff0ef          	jal	bd6 <printint>
        i += 1;
     d94:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
     d96:	8bca                	mv	s7,s2
      state = 0;
     d98:	4981                	li	s3,0
        i += 1;
     d9a:	b70d                	j	cbc <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
     d9c:	06400793          	li	a5,100
     da0:	02f60763          	beq	a2,a5,dce <vprintf+0x15c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
     da4:	07500793          	li	a5,117
     da8:	06f60963          	beq	a2,a5,e1a <vprintf+0x1a8>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
     dac:	07800793          	li	a5,120
     db0:	faf61ee3          	bne	a2,a5,d6c <vprintf+0xfa>
        printint(fd, va_arg(ap, uint64), 16, 0);
     db4:	008b8913          	addi	s2,s7,8
     db8:	4681                	li	a3,0
     dba:	4641                	li	a2,16
     dbc:	000bb583          	ld	a1,0(s7)
     dc0:	855a                	mv	a0,s6
     dc2:	e15ff0ef          	jal	bd6 <printint>
        i += 2;
     dc6:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
     dc8:	8bca                	mv	s7,s2
      state = 0;
     dca:	4981                	li	s3,0
        i += 2;
     dcc:	bdc5                	j	cbc <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
     dce:	008b8913          	addi	s2,s7,8
     dd2:	4685                	li	a3,1
     dd4:	4629                	li	a2,10
     dd6:	000bb583          	ld	a1,0(s7)
     dda:	855a                	mv	a0,s6
     ddc:	dfbff0ef          	jal	bd6 <printint>
        i += 2;
     de0:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
     de2:	8bca                	mv	s7,s2
      state = 0;
     de4:	4981                	li	s3,0
        i += 2;
     de6:	bdd9                	j	cbc <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 10, 0);
     de8:	008b8913          	addi	s2,s7,8
     dec:	4681                	li	a3,0
     dee:	4629                	li	a2,10
     df0:	000be583          	lwu	a1,0(s7)
     df4:	855a                	mv	a0,s6
     df6:	de1ff0ef          	jal	bd6 <printint>
     dfa:	8bca                	mv	s7,s2
      state = 0;
     dfc:	4981                	li	s3,0
     dfe:	bd7d                	j	cbc <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
     e00:	008b8913          	addi	s2,s7,8
     e04:	4681                	li	a3,0
     e06:	4629                	li	a2,10
     e08:	000bb583          	ld	a1,0(s7)
     e0c:	855a                	mv	a0,s6
     e0e:	dc9ff0ef          	jal	bd6 <printint>
        i += 1;
     e12:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
     e14:	8bca                	mv	s7,s2
      state = 0;
     e16:	4981                	li	s3,0
        i += 1;
     e18:	b555                	j	cbc <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
     e1a:	008b8913          	addi	s2,s7,8
     e1e:	4681                	li	a3,0
     e20:	4629                	li	a2,10
     e22:	000bb583          	ld	a1,0(s7)
     e26:	855a                	mv	a0,s6
     e28:	dafff0ef          	jal	bd6 <printint>
        i += 2;
     e2c:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
     e2e:	8bca                	mv	s7,s2
      state = 0;
     e30:	4981                	li	s3,0
        i += 2;
     e32:	b569                	j	cbc <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 16, 0);
     e34:	008b8913          	addi	s2,s7,8
     e38:	4681                	li	a3,0
     e3a:	4641                	li	a2,16
     e3c:	000be583          	lwu	a1,0(s7)
     e40:	855a                	mv	a0,s6
     e42:	d95ff0ef          	jal	bd6 <printint>
     e46:	8bca                	mv	s7,s2
      state = 0;
     e48:	4981                	li	s3,0
     e4a:	bd8d                	j	cbc <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 16, 0);
     e4c:	008b8913          	addi	s2,s7,8
     e50:	4681                	li	a3,0
     e52:	4641                	li	a2,16
     e54:	000bb583          	ld	a1,0(s7)
     e58:	855a                	mv	a0,s6
     e5a:	d7dff0ef          	jal	bd6 <printint>
        i += 1;
     e5e:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
     e60:	8bca                	mv	s7,s2
      state = 0;
     e62:	4981                	li	s3,0
        i += 1;
     e64:	bda1                	j	cbc <vprintf+0x4a>
     e66:	e06a                	sd	s10,0(sp)
        printptr(fd, va_arg(ap, uint64));
     e68:	008b8d13          	addi	s10,s7,8
     e6c:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
     e70:	03000593          	li	a1,48
     e74:	855a                	mv	a0,s6
     e76:	d43ff0ef          	jal	bb8 <putc>
  putc(fd, 'x');
     e7a:	07800593          	li	a1,120
     e7e:	855a                	mv	a0,s6
     e80:	d39ff0ef          	jal	bb8 <putc>
     e84:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
     e86:	00001b97          	auipc	s7,0x1
     e8a:	e92b8b93          	addi	s7,s7,-366 # 1d18 <digits>
     e8e:	03c9d793          	srli	a5,s3,0x3c
     e92:	97de                	add	a5,a5,s7
     e94:	0007c583          	lbu	a1,0(a5)
     e98:	855a                	mv	a0,s6
     e9a:	d1fff0ef          	jal	bb8 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
     e9e:	0992                	slli	s3,s3,0x4
     ea0:	397d                	addiw	s2,s2,-1
     ea2:	fe0916e3          	bnez	s2,e8e <vprintf+0x21c>
        printptr(fd, va_arg(ap, uint64));
     ea6:	8bea                	mv	s7,s10
      state = 0;
     ea8:	4981                	li	s3,0
     eaa:	6d02                	ld	s10,0(sp)
     eac:	bd01                	j	cbc <vprintf+0x4a>
        putc(fd, va_arg(ap, uint32));
     eae:	008b8913          	addi	s2,s7,8
     eb2:	000bc583          	lbu	a1,0(s7)
     eb6:	855a                	mv	a0,s6
     eb8:	d01ff0ef          	jal	bb8 <putc>
     ebc:	8bca                	mv	s7,s2
      state = 0;
     ebe:	4981                	li	s3,0
     ec0:	bbf5                	j	cbc <vprintf+0x4a>
        if((s = va_arg(ap, char*)) == 0)
     ec2:	008b8993          	addi	s3,s7,8
     ec6:	000bb903          	ld	s2,0(s7)
     eca:	00090f63          	beqz	s2,ee8 <vprintf+0x276>
        for(; *s; s++)
     ece:	00094583          	lbu	a1,0(s2)
     ed2:	c195                	beqz	a1,ef6 <vprintf+0x284>
          putc(fd, *s);
     ed4:	855a                	mv	a0,s6
     ed6:	ce3ff0ef          	jal	bb8 <putc>
        for(; *s; s++)
     eda:	0905                	addi	s2,s2,1
     edc:	00094583          	lbu	a1,0(s2)
     ee0:	f9f5                	bnez	a1,ed4 <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
     ee2:	8bce                	mv	s7,s3
      state = 0;
     ee4:	4981                	li	s3,0
     ee6:	bbd9                	j	cbc <vprintf+0x4a>
          s = "(null)";
     ee8:	00001917          	auipc	s2,0x1
     eec:	e2890913          	addi	s2,s2,-472 # 1d10 <malloc+0xd1c>
        for(; *s; s++)
     ef0:	02800593          	li	a1,40
     ef4:	b7c5                	j	ed4 <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
     ef6:	8bce                	mv	s7,s3
      state = 0;
     ef8:	4981                	li	s3,0
     efa:	b3c9                	j	cbc <vprintf+0x4a>
     efc:	64a6                	ld	s1,72(sp)
     efe:	79e2                	ld	s3,56(sp)
     f00:	7a42                	ld	s4,48(sp)
     f02:	7aa2                	ld	s5,40(sp)
     f04:	7b02                	ld	s6,32(sp)
     f06:	6be2                	ld	s7,24(sp)
     f08:	6c42                	ld	s8,16(sp)
     f0a:	6ca2                	ld	s9,8(sp)
    }
  }
}
     f0c:	60e6                	ld	ra,88(sp)
     f0e:	6446                	ld	s0,80(sp)
     f10:	6906                	ld	s2,64(sp)
     f12:	6125                	addi	sp,sp,96
     f14:	8082                	ret

0000000000000f16 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
     f16:	715d                	addi	sp,sp,-80
     f18:	ec06                	sd	ra,24(sp)
     f1a:	e822                	sd	s0,16(sp)
     f1c:	1000                	addi	s0,sp,32
     f1e:	e010                	sd	a2,0(s0)
     f20:	e414                	sd	a3,8(s0)
     f22:	e818                	sd	a4,16(s0)
     f24:	ec1c                	sd	a5,24(s0)
     f26:	03043023          	sd	a6,32(s0)
     f2a:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
     f2e:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
     f32:	8622                	mv	a2,s0
     f34:	d3fff0ef          	jal	c72 <vprintf>
}
     f38:	60e2                	ld	ra,24(sp)
     f3a:	6442                	ld	s0,16(sp)
     f3c:	6161                	addi	sp,sp,80
     f3e:	8082                	ret

0000000000000f40 <printf>:

void
printf(const char *fmt, ...)
{
     f40:	711d                	addi	sp,sp,-96
     f42:	ec06                	sd	ra,24(sp)
     f44:	e822                	sd	s0,16(sp)
     f46:	1000                	addi	s0,sp,32
     f48:	e40c                	sd	a1,8(s0)
     f4a:	e810                	sd	a2,16(s0)
     f4c:	ec14                	sd	a3,24(s0)
     f4e:	f018                	sd	a4,32(s0)
     f50:	f41c                	sd	a5,40(s0)
     f52:	03043823          	sd	a6,48(s0)
     f56:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
     f5a:	00840613          	addi	a2,s0,8
     f5e:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
     f62:	85aa                	mv	a1,a0
     f64:	4505                	li	a0,1
     f66:	d0dff0ef          	jal	c72 <vprintf>
}
     f6a:	60e2                	ld	ra,24(sp)
     f6c:	6442                	ld	s0,16(sp)
     f6e:	6125                	addi	sp,sp,96
     f70:	8082                	ret

0000000000000f72 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
     f72:	1141                	addi	sp,sp,-16
     f74:	e422                	sd	s0,8(sp)
     f76:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
     f78:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
     f7c:	00001797          	auipc	a5,0x1
     f80:	0847b783          	ld	a5,132(a5) # 2000 <freep>
     f84:	a02d                	j	fae <free+0x3c>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
     f86:	4618                	lw	a4,8(a2)
     f88:	9f2d                	addw	a4,a4,a1
     f8a:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
     f8e:	6398                	ld	a4,0(a5)
     f90:	6310                	ld	a2,0(a4)
     f92:	a83d                	j	fd0 <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
     f94:	ff852703          	lw	a4,-8(a0)
     f98:	9f31                	addw	a4,a4,a2
     f9a:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
     f9c:	ff053683          	ld	a3,-16(a0)
     fa0:	a091                	j	fe4 <free+0x72>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
     fa2:	6398                	ld	a4,0(a5)
     fa4:	00e7e463          	bltu	a5,a4,fac <free+0x3a>
     fa8:	00e6ea63          	bltu	a3,a4,fbc <free+0x4a>
{
     fac:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
     fae:	fed7fae3          	bgeu	a5,a3,fa2 <free+0x30>
     fb2:	6398                	ld	a4,0(a5)
     fb4:	00e6e463          	bltu	a3,a4,fbc <free+0x4a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
     fb8:	fee7eae3          	bltu	a5,a4,fac <free+0x3a>
  if(bp + bp->s.size == p->s.ptr){
     fbc:	ff852583          	lw	a1,-8(a0)
     fc0:	6390                	ld	a2,0(a5)
     fc2:	02059813          	slli	a6,a1,0x20
     fc6:	01c85713          	srli	a4,a6,0x1c
     fca:	9736                	add	a4,a4,a3
     fcc:	fae60de3          	beq	a2,a4,f86 <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
     fd0:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
     fd4:	4790                	lw	a2,8(a5)
     fd6:	02061593          	slli	a1,a2,0x20
     fda:	01c5d713          	srli	a4,a1,0x1c
     fde:	973e                	add	a4,a4,a5
     fe0:	fae68ae3          	beq	a3,a4,f94 <free+0x22>
    p->s.ptr = bp->s.ptr;
     fe4:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
     fe6:	00001717          	auipc	a4,0x1
     fea:	00f73d23          	sd	a5,26(a4) # 2000 <freep>
}
     fee:	6422                	ld	s0,8(sp)
     ff0:	0141                	addi	sp,sp,16
     ff2:	8082                	ret

0000000000000ff4 <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
     ff4:	7139                	addi	sp,sp,-64
     ff6:	fc06                	sd	ra,56(sp)
     ff8:	f822                	sd	s0,48(sp)
     ffa:	f426                	sd	s1,40(sp)
     ffc:	ec4e                	sd	s3,24(sp)
     ffe:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
    1000:	02051493          	slli	s1,a0,0x20
    1004:	9081                	srli	s1,s1,0x20
    1006:	04bd                	addi	s1,s1,15
    1008:	8091                	srli	s1,s1,0x4
    100a:	0014899b          	addiw	s3,s1,1
    100e:	0485                	addi	s1,s1,1
  if((prevp = freep) == 0){
    1010:	00001517          	auipc	a0,0x1
    1014:	ff053503          	ld	a0,-16(a0) # 2000 <freep>
    1018:	c915                	beqz	a0,104c <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
    101a:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
    101c:	4798                	lw	a4,8(a5)
    101e:	08977a63          	bgeu	a4,s1,10b2 <malloc+0xbe>
    1022:	f04a                	sd	s2,32(sp)
    1024:	e852                	sd	s4,16(sp)
    1026:	e456                	sd	s5,8(sp)
    1028:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
    102a:	8a4e                	mv	s4,s3
    102c:	0009871b          	sext.w	a4,s3
    1030:	6685                	lui	a3,0x1
    1032:	00d77363          	bgeu	a4,a3,1038 <malloc+0x44>
    1036:	6a05                	lui	s4,0x1
    1038:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    103c:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
    1040:	00001917          	auipc	s2,0x1
    1044:	fc090913          	addi	s2,s2,-64 # 2000 <freep>
  if(p == SBRK_ERROR)
    1048:	5afd                	li	s5,-1
    104a:	a081                	j	108a <malloc+0x96>
    104c:	f04a                	sd	s2,32(sp)
    104e:	e852                	sd	s4,16(sp)
    1050:	e456                	sd	s5,8(sp)
    1052:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    1054:	00001797          	auipc	a5,0x1
    1058:	fbc78793          	addi	a5,a5,-68 # 2010 <base>
    105c:	00001717          	auipc	a4,0x1
    1060:	faf73223          	sd	a5,-92(a4) # 2000 <freep>
    1064:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    1066:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
    106a:	b7c1                	j	102a <malloc+0x36>
        prevp->s.ptr = p->s.ptr;
    106c:	6398                	ld	a4,0(a5)
    106e:	e118                	sd	a4,0(a0)
    1070:	a8a9                	j	10ca <malloc+0xd6>
  hp->s.size = nu;
    1072:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
    1076:	0541                	addi	a0,a0,16
    1078:	efbff0ef          	jal	f72 <free>
  return freep;
    107c:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
    1080:	c12d                	beqz	a0,10e2 <malloc+0xee>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
    1082:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
    1084:	4798                	lw	a4,8(a5)
    1086:	02977263          	bgeu	a4,s1,10aa <malloc+0xb6>
    if(p == freep)
    108a:	00093703          	ld	a4,0(s2)
    108e:	853e                	mv	a0,a5
    1090:	fef719e3          	bne	a4,a5,1082 <malloc+0x8e>
  p = sbrk(nu * sizeof(Header));
    1094:	8552                	mv	a0,s4
    1096:	9ebff0ef          	jal	a80 <sbrk>
  if(p == SBRK_ERROR)
    109a:	fd551ce3          	bne	a0,s5,1072 <malloc+0x7e>
        return 0;
    109e:	4501                	li	a0,0
    10a0:	7902                	ld	s2,32(sp)
    10a2:	6a42                	ld	s4,16(sp)
    10a4:	6aa2                	ld	s5,8(sp)
    10a6:	6b02                	ld	s6,0(sp)
    10a8:	a03d                	j	10d6 <malloc+0xe2>
    10aa:	7902                	ld	s2,32(sp)
    10ac:	6a42                	ld	s4,16(sp)
    10ae:	6aa2                	ld	s5,8(sp)
    10b0:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
    10b2:	fae48de3          	beq	s1,a4,106c <malloc+0x78>
        p->s.size -= nunits;
    10b6:	4137073b          	subw	a4,a4,s3
    10ba:	c798                	sw	a4,8(a5)
        p += p->s.size;
    10bc:	02071693          	slli	a3,a4,0x20
    10c0:	01c6d713          	srli	a4,a3,0x1c
    10c4:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    10c6:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    10ca:	00001717          	auipc	a4,0x1
    10ce:	f2a73b23          	sd	a0,-202(a4) # 2000 <freep>
      return (void*)(p + 1);
    10d2:	01078513          	addi	a0,a5,16
  }
}
    10d6:	70e2                	ld	ra,56(sp)
    10d8:	7442                	ld	s0,48(sp)
    10da:	74a2                	ld	s1,40(sp)
    10dc:	69e2                	ld	s3,24(sp)
    10de:	6121                	addi	sp,sp,64
    10e0:	8082                	ret
    10e2:	7902                	ld	s2,32(sp)
    10e4:	6a42                	ld	s4,16(sp)
    10e6:	6aa2                	ld	s5,8(sp)
    10e8:	6b02                	ld	s6,0(sp)
    10ea:	b7f5                	j	10d6 <malloc+0xe2>
