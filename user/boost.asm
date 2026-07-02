
user/_boost:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <run_cpu>:
#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

void run_cpu() {
   0:	1101                	addi	sp,sp,-32
   2:	ec22                	sd	s0,24(sp)
   4:	1000                	addi	s0,sp,32
    volatile int x = 0;
   6:	fe042623          	sw	zero,-20(s0)
    // pure CPU work
    while(1){
        x += 1;
   a:	fec42783          	lw	a5,-20(s0)
   e:	2785                	addiw	a5,a5,1
  10:	fef42623          	sw	a5,-20(s0)
    while(1){
  14:	bfdd                	j	a <run_cpu+0xa>

0000000000000016 <run_interactive>:
    }
    exit(0);
}

void run_interactive() {
  16:	1101                	addi	sp,sp,-32
  18:	ec06                	sd	ra,24(sp)
  1a:	e822                	sd	s0,16(sp)
  1c:	e426                	sd	s1,8(sp)
  1e:	1000                	addi	s0,sp,32
         while(1){
        getpid();
        getppid();
        int mlfq_level = getlevel();
        if(mlfq_level!=0){
            printf("Error\n");
  20:	00001497          	auipc	s1,0x1
  24:	ad048493          	addi	s1,s1,-1328 # af0 <malloc+0xf8>
        getpid();
  28:	510000ef          	jal	538 <getpid>
        getppid();
  2c:	53c000ef          	jal	568 <getppid>
        int mlfq_level = getlevel();
  30:	558000ef          	jal	588 <getlevel>
        if(mlfq_level!=0){
  34:	d975                	beqz	a0,28 <run_interactive+0x12>
            printf("Error\n");
  36:	8526                	mv	a0,s1
  38:	10d000ef          	jal	944 <printf>
  3c:	b7f5                	j	28 <run_interactive+0x12>

000000000000003e <main>:

    exit(0);
    
}

int main(void) {
  3e:	7171                	addi	sp,sp,-176
  40:	f506                	sd	ra,168(sp)
  42:	f122                	sd	s0,160(sp)
  44:	ed26                	sd	s1,152(sp)
  46:	e94a                	sd	s2,144(sp)
  48:	1900                	addi	s0,sp,176

    printf("Spawning MIXED workload processes...\n");
  4a:	00001517          	auipc	a0,0x1
  4e:	aae50513          	addi	a0,a0,-1362 # af8 <malloc+0x100>
  52:	0f3000ef          	jal	944 <printf>

    int cpu_pids[3];
    int io_pids[3];

    // spawn CPU-bound processes
    for(int i=0;i<3;i++){
  56:	f8c40913          	addi	s2,s0,-116
    printf("Spawning MIXED workload processes...\n");
  5a:	f8040493          	addi	s1,s0,-128

        int pid = fork();
  5e:	452000ef          	jal	4b0 <fork>

        if(pid < 0){
  62:	06054c63          	bltz	a0,da <main+0x9c>
            printf("fork failed\n");
            exit(1);
        }

        if(pid == 0){
  66:	cd41                	beqz	a0,fe <main+0xc0>
            run_cpu();
        }

        cpu_pids[i] = pid;
  68:	c088                	sw	a0,0(s1)
    for(int i=0;i<3;i++){
  6a:	0491                	addi	s1,s1,4
  6c:	ff2499e3          	bne	s1,s2,5e <main+0x20>
  70:	e54e                	sd	s3,136(sp)
  72:	e152                	sd	s4,128(sp)
  74:	fcd6                	sd	s5,120(sp)
  76:	f8da                	sd	s6,112(sp)
  78:	f4de                	sd	s7,104(sp)
  7a:	f0e2                	sd	s8,96(sp)
  7c:	ece6                	sd	s9,88(sp)
  7e:	e8ea                	sd	s10,80(sp)
  80:	e4ee                	sd	s11,72(sp)
  82:	f7c40913          	addi	s2,s0,-132
  86:	f7040493          	addi	s1,s0,-144
    }

    // spawn interactive processes
    for(int i=0;i<3;i++){

        int pid =fork();
  8a:	426000ef          	jal	4b0 <fork>

        if(pid < 0){
  8e:	08054363          	bltz	a0,114 <main+0xd6>
            printf("fork failed\n");
            exit(1);
        }

        if(pid == 0){
  92:	c951                	beqz	a0,126 <main+0xe8>
            run_interactive();
        }

        io_pids[i] =pid;
  94:	c088                	sw	a0,0(s1)
    for(int i=0;i<3;i++){
  96:	0491                	addi	s1,s1,4
  98:	fe9919e3          	bne	s2,s1,8a <main+0x4c>
    }
    pause(200);
  9c:	0c800513          	li	a0,200
  a0:	4a8000ef          	jal	548 <pause>
    

    struct mlfqinfo info;

    // observe scheduler behaviour
    for(int j=0;j<3;j++){
  a4:	4a01                	li	s4,0

        printf("\nObservation %d\n", j+1);
  a6:	00001b17          	auipc	s6,0x1
  aa:	a8ab0b13          	addi	s6,s6,-1398 # b30 <malloc+0x138>

        // CPU-bound processes
        for(int i=0;i<3;i++){
  ae:	4991                	li	s3,4

            if(getmlfqinfo(cpu_pids[i], &info) == 0){

                printf("\nCPU PROCESS %d (PID %d)\n", i+1, cpu_pids[i]);
  b0:	00001d17          	auipc	s10,0x1
  b4:	a98d0d13          	addi	s10,s10,-1384 # b48 <malloc+0x150>

                printf("Level: %d (Expected: 0 or 1)\n", info.level);
  b8:	00001c97          	auipc	s9,0x1
  bc:	ab0c8c93          	addi	s9,s9,-1360 # b68 <malloc+0x170>

                printf("Ticks [L0:%d L1:%d L2:%d L3:%d]\n",
  c0:	00001a97          	auipc	s5,0x1
  c4:	ac8a8a93          	addi	s5,s5,-1336 # b88 <malloc+0x190>
        // interactive processes
        for(int i=0;i<3;i++){

            if(getmlfqinfo(io_pids[i], &info) == 0){

                printf("\nINTERACTIVE PROCESS %d (PID %d)\n", i+1, io_pids[i]);
  c8:	00001c17          	auipc	s8,0x1
  cc:	ae8c0c13          	addi	s8,s8,-1304 # bb0 <malloc+0x1b8>

                printf("Level: %d (Expected: 0)\n", info.level);
  d0:	00001b97          	auipc	s7,0x1
  d4:	b08b8b93          	addi	s7,s7,-1272 # bd8 <malloc+0x1e0>
  d8:	a0f5                	j	1c4 <main+0x186>
  da:	e54e                	sd	s3,136(sp)
  dc:	e152                	sd	s4,128(sp)
  de:	fcd6                	sd	s5,120(sp)
  e0:	f8da                	sd	s6,112(sp)
  e2:	f4de                	sd	s7,104(sp)
  e4:	f0e2                	sd	s8,96(sp)
  e6:	ece6                	sd	s9,88(sp)
  e8:	e8ea                	sd	s10,80(sp)
  ea:	e4ee                	sd	s11,72(sp)
            printf("fork failed\n");
  ec:	00001517          	auipc	a0,0x1
  f0:	a3450513          	addi	a0,a0,-1484 # b20 <malloc+0x128>
  f4:	051000ef          	jal	944 <printf>
            exit(1);
  f8:	4505                	li	a0,1
  fa:	3be000ef          	jal	4b8 <exit>
  fe:	e54e                	sd	s3,136(sp)
 100:	e152                	sd	s4,128(sp)
 102:	fcd6                	sd	s5,120(sp)
 104:	f8da                	sd	s6,112(sp)
 106:	f4de                	sd	s7,104(sp)
 108:	f0e2                	sd	s8,96(sp)
 10a:	ece6                	sd	s9,88(sp)
 10c:	e8ea                	sd	s10,80(sp)
 10e:	e4ee                	sd	s11,72(sp)
            run_cpu();
 110:	ef1ff0ef          	jal	0 <run_cpu>
            printf("fork failed\n");
 114:	00001517          	auipc	a0,0x1
 118:	a0c50513          	addi	a0,a0,-1524 # b20 <malloc+0x128>
 11c:	029000ef          	jal	944 <printf>
            exit(1);
 120:	4505                	li	a0,1
 122:	396000ef          	jal	4b8 <exit>
            run_interactive();
 126:	ef1ff0ef          	jal	16 <run_interactive>
        for(int i=0;i<3;i++){
 12a:	0485                	addi	s1,s1,1
 12c:	0911                	addi	s2,s2,4
 12e:	05348163          	beq	s1,s3,170 <main+0x132>
            if(getmlfqinfo(cpu_pids[i], &info) == 0){
 132:	00092d83          	lw	s11,0(s2)
 136:	f5040593          	addi	a1,s0,-176
 13a:	856e                	mv	a0,s11
 13c:	454000ef          	jal	590 <getmlfqinfo>
 140:	f56d                	bnez	a0,12a <main+0xec>
                printf("\nCPU PROCESS %d (PID %d)\n", i+1, cpu_pids[i]);
 142:	866e                	mv	a2,s11
 144:	0004859b          	sext.w	a1,s1
 148:	856a                	mv	a0,s10
 14a:	7fa000ef          	jal	944 <printf>
                printf("Level: %d (Expected: 0 or 1)\n", info.level);
 14e:	f5042583          	lw	a1,-176(s0)
 152:	8566                	mv	a0,s9
 154:	7f0000ef          	jal	944 <printf>
                printf("Ticks [L0:%d L1:%d L2:%d L3:%d]\n",
 158:	f6042703          	lw	a4,-160(s0)
 15c:	f5c42683          	lw	a3,-164(s0)
 160:	f5842603          	lw	a2,-168(s0)
 164:	f5442583          	lw	a1,-172(s0)
 168:	8556                	mv	a0,s5
 16a:	7da000ef          	jal	944 <printf>
 16e:	bf75                	j	12a <main+0xec>
 170:	f7040913          	addi	s2,s0,-144
 174:	4485                	li	s1,1
 176:	a029                	j	180 <main+0x142>
        for(int i=0;i<3;i++){
 178:	0485                	addi	s1,s1,1
 17a:	0911                	addi	s2,s2,4
 17c:	05348163          	beq	s1,s3,1be <main+0x180>
            if(getmlfqinfo(io_pids[i], &info) == 0){
 180:	00092d83          	lw	s11,0(s2)
 184:	f5040593          	addi	a1,s0,-176
 188:	856e                	mv	a0,s11
 18a:	406000ef          	jal	590 <getmlfqinfo>
 18e:	f56d                	bnez	a0,178 <main+0x13a>
                printf("\nINTERACTIVE PROCESS %d (PID %d)\n", i+1, io_pids[i]);
 190:	866e                	mv	a2,s11
 192:	0004859b          	sext.w	a1,s1
 196:	8562                	mv	a0,s8
 198:	7ac000ef          	jal	944 <printf>
                printf("Level: %d (Expected: 0)\n", info.level);
 19c:	f5042583          	lw	a1,-176(s0)
 1a0:	855e                	mv	a0,s7
 1a2:	7a2000ef          	jal	944 <printf>

                printf("Ticks [L0:%d L1:%d L2:%d L3:%d]\n",
 1a6:	f6042703          	lw	a4,-160(s0)
 1aa:	f5c42683          	lw	a3,-164(s0)
 1ae:	f5842603          	lw	a2,-168(s0)
 1b2:	f5442583          	lw	a1,-172(s0)
 1b6:	8556                	mv	a0,s5
 1b8:	78c000ef          	jal	944 <printf>
 1bc:	bf75                	j	178 <main+0x13a>
    for(int j=0;j<3;j++){
 1be:	478d                	li	a5,3
 1c0:	00fa0b63          	beq	s4,a5,1d6 <main+0x198>
        printf("\nObservation %d\n", j+1);
 1c4:	2a05                	addiw	s4,s4,1
 1c6:	85d2                	mv	a1,s4
 1c8:	855a                	mv	a0,s6
 1ca:	77a000ef          	jal	944 <printf>
 1ce:	f8040913          	addi	s2,s0,-128
 1d2:	4485                	li	s1,1
 1d4:	bfb9                	j	132 <main+0xf4>
        
    }

    // kill all children
    for(int i=0;i<3;i++)
        kill(cpu_pids[i]);
 1d6:	f8042503          	lw	a0,-128(s0)
 1da:	30e000ef          	jal	4e8 <kill>
 1de:	f8442503          	lw	a0,-124(s0)
 1e2:	306000ef          	jal	4e8 <kill>
 1e6:	f8842503          	lw	a0,-120(s0)
 1ea:	2fe000ef          	jal	4e8 <kill>

    for(int i=0;i<3;i++)
        kill(io_pids[i]);
 1ee:	f7042503          	lw	a0,-144(s0)
 1f2:	2f6000ef          	jal	4e8 <kill>
 1f6:	f7442503          	lw	a0,-140(s0)
 1fa:	2ee000ef          	jal	4e8 <kill>
 1fe:	f7842503          	lw	a0,-136(s0)
 202:	2e6000ef          	jal	4e8 <kill>
 206:	4499                	li	s1,6

    for(int i=0;i<6;i++)
        wait(0);
 208:	4501                	li	a0,0
 20a:	2b6000ef          	jal	4c0 <wait>
    for(int i=0;i<6;i++)
 20e:	34fd                	addiw	s1,s1,-1
 210:	fce5                	bnez	s1,208 <main+0x1ca>

    printf("\nMixed workload experiment finished.\n");
 212:	00001517          	auipc	a0,0x1
 216:	9e650513          	addi	a0,a0,-1562 # bf8 <malloc+0x200>
 21a:	72a000ef          	jal	944 <printf>

    exit(0);
 21e:	4501                	li	a0,0
 220:	298000ef          	jal	4b8 <exit>

0000000000000224 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 224:	1141                	addi	sp,sp,-16
 226:	e406                	sd	ra,8(sp)
 228:	e022                	sd	s0,0(sp)
 22a:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 22c:	e13ff0ef          	jal	3e <main>
  exit(r);
 230:	288000ef          	jal	4b8 <exit>

0000000000000234 <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
 234:	1141                	addi	sp,sp,-16
 236:	e422                	sd	s0,8(sp)
 238:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
 23a:	87aa                	mv	a5,a0
 23c:	0585                	addi	a1,a1,1
 23e:	0785                	addi	a5,a5,1
 240:	fff5c703          	lbu	a4,-1(a1)
 244:	fee78fa3          	sb	a4,-1(a5)
 248:	fb75                	bnez	a4,23c <strcpy+0x8>
    ;
  return os;
}
 24a:	6422                	ld	s0,8(sp)
 24c:	0141                	addi	sp,sp,16
 24e:	8082                	ret

0000000000000250 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 250:	1141                	addi	sp,sp,-16
 252:	e422                	sd	s0,8(sp)
 254:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
 256:	00054783          	lbu	a5,0(a0)
 25a:	cb91                	beqz	a5,26e <strcmp+0x1e>
 25c:	0005c703          	lbu	a4,0(a1)
 260:	00f71763          	bne	a4,a5,26e <strcmp+0x1e>
    p++, q++;
 264:	0505                	addi	a0,a0,1
 266:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
 268:	00054783          	lbu	a5,0(a0)
 26c:	fbe5                	bnez	a5,25c <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
 26e:	0005c503          	lbu	a0,0(a1)
}
 272:	40a7853b          	subw	a0,a5,a0
 276:	6422                	ld	s0,8(sp)
 278:	0141                	addi	sp,sp,16
 27a:	8082                	ret

000000000000027c <strlen>:

uint
strlen(const char *s)
{
 27c:	1141                	addi	sp,sp,-16
 27e:	e422                	sd	s0,8(sp)
 280:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
 282:	00054783          	lbu	a5,0(a0)
 286:	cf91                	beqz	a5,2a2 <strlen+0x26>
 288:	0505                	addi	a0,a0,1
 28a:	87aa                	mv	a5,a0
 28c:	86be                	mv	a3,a5
 28e:	0785                	addi	a5,a5,1
 290:	fff7c703          	lbu	a4,-1(a5)
 294:	ff65                	bnez	a4,28c <strlen+0x10>
 296:	40a6853b          	subw	a0,a3,a0
 29a:	2505                	addiw	a0,a0,1
    ;
  return n;
}
 29c:	6422                	ld	s0,8(sp)
 29e:	0141                	addi	sp,sp,16
 2a0:	8082                	ret
  for(n = 0; s[n]; n++)
 2a2:	4501                	li	a0,0
 2a4:	bfe5                	j	29c <strlen+0x20>

00000000000002a6 <memset>:

void*
memset(void *dst, int c, uint n)
{
 2a6:	1141                	addi	sp,sp,-16
 2a8:	e422                	sd	s0,8(sp)
 2aa:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
 2ac:	ca19                	beqz	a2,2c2 <memset+0x1c>
 2ae:	87aa                	mv	a5,a0
 2b0:	1602                	slli	a2,a2,0x20
 2b2:	9201                	srli	a2,a2,0x20
 2b4:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 2b8:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
 2bc:	0785                	addi	a5,a5,1
 2be:	fee79de3          	bne	a5,a4,2b8 <memset+0x12>
  }
  return dst;
}
 2c2:	6422                	ld	s0,8(sp)
 2c4:	0141                	addi	sp,sp,16
 2c6:	8082                	ret

00000000000002c8 <strchr>:

char*
strchr(const char *s, char c)
{
 2c8:	1141                	addi	sp,sp,-16
 2ca:	e422                	sd	s0,8(sp)
 2cc:	0800                	addi	s0,sp,16
  for(; *s; s++)
 2ce:	00054783          	lbu	a5,0(a0)
 2d2:	cb99                	beqz	a5,2e8 <strchr+0x20>
    if(*s == c)
 2d4:	00f58763          	beq	a1,a5,2e2 <strchr+0x1a>
  for(; *s; s++)
 2d8:	0505                	addi	a0,a0,1
 2da:	00054783          	lbu	a5,0(a0)
 2de:	fbfd                	bnez	a5,2d4 <strchr+0xc>
      return (char*)s;
  return 0;
 2e0:	4501                	li	a0,0
}
 2e2:	6422                	ld	s0,8(sp)
 2e4:	0141                	addi	sp,sp,16
 2e6:	8082                	ret
  return 0;
 2e8:	4501                	li	a0,0
 2ea:	bfe5                	j	2e2 <strchr+0x1a>

00000000000002ec <gets>:

char*
gets(char *buf, int max)
{
 2ec:	711d                	addi	sp,sp,-96
 2ee:	ec86                	sd	ra,88(sp)
 2f0:	e8a2                	sd	s0,80(sp)
 2f2:	e4a6                	sd	s1,72(sp)
 2f4:	e0ca                	sd	s2,64(sp)
 2f6:	fc4e                	sd	s3,56(sp)
 2f8:	f852                	sd	s4,48(sp)
 2fa:	f456                	sd	s5,40(sp)
 2fc:	f05a                	sd	s6,32(sp)
 2fe:	ec5e                	sd	s7,24(sp)
 300:	1080                	addi	s0,sp,96
 302:	8baa                	mv	s7,a0
 304:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 306:	892a                	mv	s2,a0
 308:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
 30a:	4aa9                	li	s5,10
 30c:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
 30e:	89a6                	mv	s3,s1
 310:	2485                	addiw	s1,s1,1
 312:	0344d663          	bge	s1,s4,33e <gets+0x52>
    cc = read(0, &c, 1);
 316:	4605                	li	a2,1
 318:	faf40593          	addi	a1,s0,-81
 31c:	4501                	li	a0,0
 31e:	1b2000ef          	jal	4d0 <read>
    if(cc < 1)
 322:	00a05e63          	blez	a0,33e <gets+0x52>
    buf[i++] = c;
 326:	faf44783          	lbu	a5,-81(s0)
 32a:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
 32e:	01578763          	beq	a5,s5,33c <gets+0x50>
 332:	0905                	addi	s2,s2,1
 334:	fd679de3          	bne	a5,s6,30e <gets+0x22>
    buf[i++] = c;
 338:	89a6                	mv	s3,s1
 33a:	a011                	j	33e <gets+0x52>
 33c:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
 33e:	99de                	add	s3,s3,s7
 340:	00098023          	sb	zero,0(s3)
  return buf;
}
 344:	855e                	mv	a0,s7
 346:	60e6                	ld	ra,88(sp)
 348:	6446                	ld	s0,80(sp)
 34a:	64a6                	ld	s1,72(sp)
 34c:	6906                	ld	s2,64(sp)
 34e:	79e2                	ld	s3,56(sp)
 350:	7a42                	ld	s4,48(sp)
 352:	7aa2                	ld	s5,40(sp)
 354:	7b02                	ld	s6,32(sp)
 356:	6be2                	ld	s7,24(sp)
 358:	6125                	addi	sp,sp,96
 35a:	8082                	ret

000000000000035c <stat>:

int
stat(const char *n, struct stat *st)
{
 35c:	1101                	addi	sp,sp,-32
 35e:	ec06                	sd	ra,24(sp)
 360:	e822                	sd	s0,16(sp)
 362:	e04a                	sd	s2,0(sp)
 364:	1000                	addi	s0,sp,32
 366:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 368:	4581                	li	a1,0
 36a:	18e000ef          	jal	4f8 <open>
  if(fd < 0)
 36e:	02054263          	bltz	a0,392 <stat+0x36>
 372:	e426                	sd	s1,8(sp)
 374:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 376:	85ca                	mv	a1,s2
 378:	198000ef          	jal	510 <fstat>
 37c:	892a                	mv	s2,a0
  close(fd);
 37e:	8526                	mv	a0,s1
 380:	160000ef          	jal	4e0 <close>
  return r;
 384:	64a2                	ld	s1,8(sp)
}
 386:	854a                	mv	a0,s2
 388:	60e2                	ld	ra,24(sp)
 38a:	6442                	ld	s0,16(sp)
 38c:	6902                	ld	s2,0(sp)
 38e:	6105                	addi	sp,sp,32
 390:	8082                	ret
    return -1;
 392:	597d                	li	s2,-1
 394:	bfcd                	j	386 <stat+0x2a>

0000000000000396 <atoi>:

int
atoi(const char *s)
{
 396:	1141                	addi	sp,sp,-16
 398:	e422                	sd	s0,8(sp)
 39a:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 39c:	00054683          	lbu	a3,0(a0)
 3a0:	fd06879b          	addiw	a5,a3,-48
 3a4:	0ff7f793          	zext.b	a5,a5
 3a8:	4625                	li	a2,9
 3aa:	02f66863          	bltu	a2,a5,3da <atoi+0x44>
 3ae:	872a                	mv	a4,a0
  n = 0;
 3b0:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
 3b2:	0705                	addi	a4,a4,1
 3b4:	0025179b          	slliw	a5,a0,0x2
 3b8:	9fa9                	addw	a5,a5,a0
 3ba:	0017979b          	slliw	a5,a5,0x1
 3be:	9fb5                	addw	a5,a5,a3
 3c0:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
 3c4:	00074683          	lbu	a3,0(a4)
 3c8:	fd06879b          	addiw	a5,a3,-48
 3cc:	0ff7f793          	zext.b	a5,a5
 3d0:	fef671e3          	bgeu	a2,a5,3b2 <atoi+0x1c>
  return n;
}
 3d4:	6422                	ld	s0,8(sp)
 3d6:	0141                	addi	sp,sp,16
 3d8:	8082                	ret
  n = 0;
 3da:	4501                	li	a0,0
 3dc:	bfe5                	j	3d4 <atoi+0x3e>

00000000000003de <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 3de:	1141                	addi	sp,sp,-16
 3e0:	e422                	sd	s0,8(sp)
 3e2:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 3e4:	02b57463          	bgeu	a0,a1,40c <memmove+0x2e>
    while(n-- > 0)
 3e8:	00c05f63          	blez	a2,406 <memmove+0x28>
 3ec:	1602                	slli	a2,a2,0x20
 3ee:	9201                	srli	a2,a2,0x20
 3f0:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 3f4:	872a                	mv	a4,a0
      *dst++ = *src++;
 3f6:	0585                	addi	a1,a1,1
 3f8:	0705                	addi	a4,a4,1
 3fa:	fff5c683          	lbu	a3,-1(a1)
 3fe:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
 402:	fef71ae3          	bne	a4,a5,3f6 <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 406:	6422                	ld	s0,8(sp)
 408:	0141                	addi	sp,sp,16
 40a:	8082                	ret
    dst += n;
 40c:	00c50733          	add	a4,a0,a2
    src += n;
 410:	95b2                	add	a1,a1,a2
    while(n-- > 0)
 412:	fec05ae3          	blez	a2,406 <memmove+0x28>
 416:	fff6079b          	addiw	a5,a2,-1
 41a:	1782                	slli	a5,a5,0x20
 41c:	9381                	srli	a5,a5,0x20
 41e:	fff7c793          	not	a5,a5
 422:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 424:	15fd                	addi	a1,a1,-1
 426:	177d                	addi	a4,a4,-1
 428:	0005c683          	lbu	a3,0(a1)
 42c:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
 430:	fee79ae3          	bne	a5,a4,424 <memmove+0x46>
 434:	bfc9                	j	406 <memmove+0x28>

0000000000000436 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 436:	1141                	addi	sp,sp,-16
 438:	e422                	sd	s0,8(sp)
 43a:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 43c:	ca05                	beqz	a2,46c <memcmp+0x36>
 43e:	fff6069b          	addiw	a3,a2,-1
 442:	1682                	slli	a3,a3,0x20
 444:	9281                	srli	a3,a3,0x20
 446:	0685                	addi	a3,a3,1
 448:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
 44a:	00054783          	lbu	a5,0(a0)
 44e:	0005c703          	lbu	a4,0(a1)
 452:	00e79863          	bne	a5,a4,462 <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
 456:	0505                	addi	a0,a0,1
    p2++;
 458:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 45a:	fed518e3          	bne	a0,a3,44a <memcmp+0x14>
  }
  return 0;
 45e:	4501                	li	a0,0
 460:	a019                	j	466 <memcmp+0x30>
      return *p1 - *p2;
 462:	40e7853b          	subw	a0,a5,a4
}
 466:	6422                	ld	s0,8(sp)
 468:	0141                	addi	sp,sp,16
 46a:	8082                	ret
  return 0;
 46c:	4501                	li	a0,0
 46e:	bfe5                	j	466 <memcmp+0x30>

0000000000000470 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 470:	1141                	addi	sp,sp,-16
 472:	e406                	sd	ra,8(sp)
 474:	e022                	sd	s0,0(sp)
 476:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 478:	f67ff0ef          	jal	3de <memmove>
}
 47c:	60a2                	ld	ra,8(sp)
 47e:	6402                	ld	s0,0(sp)
 480:	0141                	addi	sp,sp,16
 482:	8082                	ret

0000000000000484 <sbrk>:

char *
sbrk(int n) {
 484:	1141                	addi	sp,sp,-16
 486:	e406                	sd	ra,8(sp)
 488:	e022                	sd	s0,0(sp)
 48a:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 48c:	4585                	li	a1,1
 48e:	0b2000ef          	jal	540 <sys_sbrk>
}
 492:	60a2                	ld	ra,8(sp)
 494:	6402                	ld	s0,0(sp)
 496:	0141                	addi	sp,sp,16
 498:	8082                	ret

000000000000049a <sbrklazy>:

char *
sbrklazy(int n) {
 49a:	1141                	addi	sp,sp,-16
 49c:	e406                	sd	ra,8(sp)
 49e:	e022                	sd	s0,0(sp)
 4a0:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 4a2:	4589                	li	a1,2
 4a4:	09c000ef          	jal	540 <sys_sbrk>
}
 4a8:	60a2                	ld	ra,8(sp)
 4aa:	6402                	ld	s0,0(sp)
 4ac:	0141                	addi	sp,sp,16
 4ae:	8082                	ret

00000000000004b0 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 4b0:	4885                	li	a7,1
 ecall
 4b2:	00000073          	ecall
 ret
 4b6:	8082                	ret

00000000000004b8 <exit>:
.global exit
exit:
 li a7, SYS_exit
 4b8:	4889                	li	a7,2
 ecall
 4ba:	00000073          	ecall
 ret
 4be:	8082                	ret

00000000000004c0 <wait>:
.global wait
wait:
 li a7, SYS_wait
 4c0:	488d                	li	a7,3
 ecall
 4c2:	00000073          	ecall
 ret
 4c6:	8082                	ret

00000000000004c8 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 4c8:	4891                	li	a7,4
 ecall
 4ca:	00000073          	ecall
 ret
 4ce:	8082                	ret

00000000000004d0 <read>:
.global read
read:
 li a7, SYS_read
 4d0:	4895                	li	a7,5
 ecall
 4d2:	00000073          	ecall
 ret
 4d6:	8082                	ret

00000000000004d8 <write>:
.global write
write:
 li a7, SYS_write
 4d8:	48c1                	li	a7,16
 ecall
 4da:	00000073          	ecall
 ret
 4de:	8082                	ret

00000000000004e0 <close>:
.global close
close:
 li a7, SYS_close
 4e0:	48d5                	li	a7,21
 ecall
 4e2:	00000073          	ecall
 ret
 4e6:	8082                	ret

00000000000004e8 <kill>:
.global kill
kill:
 li a7, SYS_kill
 4e8:	4899                	li	a7,6
 ecall
 4ea:	00000073          	ecall
 ret
 4ee:	8082                	ret

00000000000004f0 <exec>:
.global exec
exec:
 li a7, SYS_exec
 4f0:	489d                	li	a7,7
 ecall
 4f2:	00000073          	ecall
 ret
 4f6:	8082                	ret

00000000000004f8 <open>:
.global open
open:
 li a7, SYS_open
 4f8:	48bd                	li	a7,15
 ecall
 4fa:	00000073          	ecall
 ret
 4fe:	8082                	ret

0000000000000500 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 500:	48c5                	li	a7,17
 ecall
 502:	00000073          	ecall
 ret
 506:	8082                	ret

0000000000000508 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 508:	48c9                	li	a7,18
 ecall
 50a:	00000073          	ecall
 ret
 50e:	8082                	ret

0000000000000510 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 510:	48a1                	li	a7,8
 ecall
 512:	00000073          	ecall
 ret
 516:	8082                	ret

0000000000000518 <link>:
.global link
link:
 li a7, SYS_link
 518:	48cd                	li	a7,19
 ecall
 51a:	00000073          	ecall
 ret
 51e:	8082                	ret

0000000000000520 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 520:	48d1                	li	a7,20
 ecall
 522:	00000073          	ecall
 ret
 526:	8082                	ret

0000000000000528 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 528:	48a5                	li	a7,9
 ecall
 52a:	00000073          	ecall
 ret
 52e:	8082                	ret

0000000000000530 <dup>:
.global dup
dup:
 li a7, SYS_dup
 530:	48a9                	li	a7,10
 ecall
 532:	00000073          	ecall
 ret
 536:	8082                	ret

0000000000000538 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 538:	48ad                	li	a7,11
 ecall
 53a:	00000073          	ecall
 ret
 53e:	8082                	ret

0000000000000540 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 540:	48b1                	li	a7,12
 ecall
 542:	00000073          	ecall
 ret
 546:	8082                	ret

0000000000000548 <pause>:
.global pause
pause:
 li a7, SYS_pause
 548:	48b5                	li	a7,13
 ecall
 54a:	00000073          	ecall
 ret
 54e:	8082                	ret

0000000000000550 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 550:	48b9                	li	a7,14
 ecall
 552:	00000073          	ecall
 ret
 556:	8082                	ret

0000000000000558 <hello>:
.global hello
hello:
 li a7, SYS_hello
 558:	48d9                	li	a7,22
 ecall
 55a:	00000073          	ecall
 ret
 55e:	8082                	ret

0000000000000560 <getpid2>:
.global getpid2
getpid2:
 li a7, SYS_getpid2
 560:	48dd                	li	a7,23
 ecall
 562:	00000073          	ecall
 ret
 566:	8082                	ret

0000000000000568 <getppid>:
.global getppid
getppid:
 li a7, SYS_getppid
 568:	48e1                	li	a7,24
 ecall
 56a:	00000073          	ecall
 ret
 56e:	8082                	ret

0000000000000570 <getnumchild>:
.global getnumchild
getnumchild:
 li a7, SYS_getnumchild
 570:	48e5                	li	a7,25
 ecall
 572:	00000073          	ecall
 ret
 576:	8082                	ret

0000000000000578 <getsyscount>:
.global getsyscount
getsyscount:
 li a7, SYS_getsyscount
 578:	48e9                	li	a7,26
 ecall
 57a:	00000073          	ecall
 ret
 57e:	8082                	ret

0000000000000580 <getchildsyscount>:
.global getchildsyscount
getchildsyscount:
 li a7, SYS_getchildsyscount
 580:	48ed                	li	a7,27
 ecall
 582:	00000073          	ecall
 ret
 586:	8082                	ret

0000000000000588 <getlevel>:
.global getlevel
getlevel:
 li a7, SYS_getlevel
 588:	48f1                	li	a7,28
 ecall
 58a:	00000073          	ecall
 ret
 58e:	8082                	ret

0000000000000590 <getmlfqinfo>:
.global getmlfqinfo
getmlfqinfo:
 li a7, SYS_getmlfqinfo
 590:	48f5                	li	a7,29
 ecall
 592:	00000073          	ecall
 ret
 596:	8082                	ret

0000000000000598 <getvmstats>:
.global getvmstats
getvmstats:
 li a7, SYS_getvmstats
 598:	48f9                	li	a7,30
 ecall
 59a:	00000073          	ecall
 ret
 59e:	8082                	ret

00000000000005a0 <setdisksched>:
.global setdisksched
setdisksched:
 li a7, SYS_setdisksched
 5a0:	48fd                	li	a7,31
 ecall
 5a2:	00000073          	ecall
 ret
 5a6:	8082                	ret

00000000000005a8 <setfaileddisk>:
.global setfaileddisk
setfaileddisk:
 li a7, SYS_setfaileddisk
 5a8:	02000893          	li	a7,32
 ecall
 5ac:	00000073          	ecall
 ret
 5b0:	8082                	ret

00000000000005b2 <setraidmode>:
.global setraidmode
setraidmode:
 li a7, SYS_setraidmode
 5b2:	02100893          	li	a7,33
 ecall
 5b6:	00000073          	ecall
 ret
 5ba:	8082                	ret

00000000000005bc <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 5bc:	1101                	addi	sp,sp,-32
 5be:	ec06                	sd	ra,24(sp)
 5c0:	e822                	sd	s0,16(sp)
 5c2:	1000                	addi	s0,sp,32
 5c4:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 5c8:	4605                	li	a2,1
 5ca:	fef40593          	addi	a1,s0,-17
 5ce:	f0bff0ef          	jal	4d8 <write>
}
 5d2:	60e2                	ld	ra,24(sp)
 5d4:	6442                	ld	s0,16(sp)
 5d6:	6105                	addi	sp,sp,32
 5d8:	8082                	ret

00000000000005da <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 5da:	715d                	addi	sp,sp,-80
 5dc:	e486                	sd	ra,72(sp)
 5de:	e0a2                	sd	s0,64(sp)
 5e0:	f84a                	sd	s2,48(sp)
 5e2:	0880                	addi	s0,sp,80
 5e4:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if(sgn && xx < 0){
 5e6:	c299                	beqz	a3,5ec <printint+0x12>
 5e8:	0805c363          	bltz	a1,66e <printint+0x94>
  neg = 0;
 5ec:	4881                	li	a7,0
 5ee:	fb840693          	addi	a3,s0,-72
    x = -xx;
  } else {
    x = xx;
  }

  i = 0;
 5f2:	4781                	li	a5,0
  do{
    buf[i++] = digits[x % base];
 5f4:	00000517          	auipc	a0,0x0
 5f8:	63450513          	addi	a0,a0,1588 # c28 <digits>
 5fc:	883e                	mv	a6,a5
 5fe:	2785                	addiw	a5,a5,1
 600:	02c5f733          	remu	a4,a1,a2
 604:	972a                	add	a4,a4,a0
 606:	00074703          	lbu	a4,0(a4)
 60a:	00e68023          	sb	a4,0(a3)
  }while((x /= base) != 0);
 60e:	872e                	mv	a4,a1
 610:	02c5d5b3          	divu	a1,a1,a2
 614:	0685                	addi	a3,a3,1
 616:	fec773e3          	bgeu	a4,a2,5fc <printint+0x22>
  if(neg)
 61a:	00088b63          	beqz	a7,630 <printint+0x56>
    buf[i++] = '-';
 61e:	fd078793          	addi	a5,a5,-48
 622:	97a2                	add	a5,a5,s0
 624:	02d00713          	li	a4,45
 628:	fee78423          	sb	a4,-24(a5)
 62c:	0028079b          	addiw	a5,a6,2

  while(--i >= 0)
 630:	02f05a63          	blez	a5,664 <printint+0x8a>
 634:	fc26                	sd	s1,56(sp)
 636:	f44e                	sd	s3,40(sp)
 638:	fb840713          	addi	a4,s0,-72
 63c:	00f704b3          	add	s1,a4,a5
 640:	fff70993          	addi	s3,a4,-1
 644:	99be                	add	s3,s3,a5
 646:	37fd                	addiw	a5,a5,-1
 648:	1782                	slli	a5,a5,0x20
 64a:	9381                	srli	a5,a5,0x20
 64c:	40f989b3          	sub	s3,s3,a5
    putc(fd, buf[i]);
 650:	fff4c583          	lbu	a1,-1(s1)
 654:	854a                	mv	a0,s2
 656:	f67ff0ef          	jal	5bc <putc>
  while(--i >= 0)
 65a:	14fd                	addi	s1,s1,-1
 65c:	ff349ae3          	bne	s1,s3,650 <printint+0x76>
 660:	74e2                	ld	s1,56(sp)
 662:	79a2                	ld	s3,40(sp)
}
 664:	60a6                	ld	ra,72(sp)
 666:	6406                	ld	s0,64(sp)
 668:	7942                	ld	s2,48(sp)
 66a:	6161                	addi	sp,sp,80
 66c:	8082                	ret
    x = -xx;
 66e:	40b005b3          	neg	a1,a1
    neg = 1;
 672:	4885                	li	a7,1
    x = -xx;
 674:	bfad                	j	5ee <printint+0x14>

0000000000000676 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 676:	711d                	addi	sp,sp,-96
 678:	ec86                	sd	ra,88(sp)
 67a:	e8a2                	sd	s0,80(sp)
 67c:	e0ca                	sd	s2,64(sp)
 67e:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
 680:	0005c903          	lbu	s2,0(a1)
 684:	28090663          	beqz	s2,910 <vprintf+0x29a>
 688:	e4a6                	sd	s1,72(sp)
 68a:	fc4e                	sd	s3,56(sp)
 68c:	f852                	sd	s4,48(sp)
 68e:	f456                	sd	s5,40(sp)
 690:	f05a                	sd	s6,32(sp)
 692:	ec5e                	sd	s7,24(sp)
 694:	e862                	sd	s8,16(sp)
 696:	e466                	sd	s9,8(sp)
 698:	8b2a                	mv	s6,a0
 69a:	8a2e                	mv	s4,a1
 69c:	8bb2                	mv	s7,a2
  state = 0;
 69e:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
 6a0:	4481                	li	s1,0
 6a2:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
 6a4:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
 6a8:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
 6ac:	06c00c93          	li	s9,108
 6b0:	a005                	j	6d0 <vprintf+0x5a>
        putc(fd, c0);
 6b2:	85ca                	mv	a1,s2
 6b4:	855a                	mv	a0,s6
 6b6:	f07ff0ef          	jal	5bc <putc>
 6ba:	a019                	j	6c0 <vprintf+0x4a>
    } else if(state == '%'){
 6bc:	03598263          	beq	s3,s5,6e0 <vprintf+0x6a>
  for(i = 0; fmt[i]; i++){
 6c0:	2485                	addiw	s1,s1,1
 6c2:	8726                	mv	a4,s1
 6c4:	009a07b3          	add	a5,s4,s1
 6c8:	0007c903          	lbu	s2,0(a5)
 6cc:	22090a63          	beqz	s2,900 <vprintf+0x28a>
    c0 = fmt[i] & 0xff;
 6d0:	0009079b          	sext.w	a5,s2
    if(state == 0){
 6d4:	fe0994e3          	bnez	s3,6bc <vprintf+0x46>
      if(c0 == '%'){
 6d8:	fd579de3          	bne	a5,s5,6b2 <vprintf+0x3c>
        state = '%';
 6dc:	89be                	mv	s3,a5
 6de:	b7cd                	j	6c0 <vprintf+0x4a>
      if(c0) c1 = fmt[i+1] & 0xff;
 6e0:	00ea06b3          	add	a3,s4,a4
 6e4:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
 6e8:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
 6ea:	c681                	beqz	a3,6f2 <vprintf+0x7c>
 6ec:	9752                	add	a4,a4,s4
 6ee:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
 6f2:	05878363          	beq	a5,s8,738 <vprintf+0xc2>
      } else if(c0 == 'l' && c1 == 'd'){
 6f6:	05978d63          	beq	a5,s9,750 <vprintf+0xda>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
 6fa:	07500713          	li	a4,117
 6fe:	0ee78763          	beq	a5,a4,7ec <vprintf+0x176>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
 702:	07800713          	li	a4,120
 706:	12e78963          	beq	a5,a4,838 <vprintf+0x1c2>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
 70a:	07000713          	li	a4,112
 70e:	14e78e63          	beq	a5,a4,86a <vprintf+0x1f4>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 'c'){
 712:	06300713          	li	a4,99
 716:	18e78e63          	beq	a5,a4,8b2 <vprintf+0x23c>
        putc(fd, va_arg(ap, uint32));
      } else if(c0 == 's'){
 71a:	07300713          	li	a4,115
 71e:	1ae78463          	beq	a5,a4,8c6 <vprintf+0x250>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
 722:	02500713          	li	a4,37
 726:	04e79563          	bne	a5,a4,770 <vprintf+0xfa>
        putc(fd, '%');
 72a:	02500593          	li	a1,37
 72e:	855a                	mv	a0,s6
 730:	e8dff0ef          	jal	5bc <putc>
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 734:	4981                	li	s3,0
 736:	b769                	j	6c0 <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 10, 1);
 738:	008b8913          	addi	s2,s7,8
 73c:	4685                	li	a3,1
 73e:	4629                	li	a2,10
 740:	000ba583          	lw	a1,0(s7)
 744:	855a                	mv	a0,s6
 746:	e95ff0ef          	jal	5da <printint>
 74a:	8bca                	mv	s7,s2
      state = 0;
 74c:	4981                	li	s3,0
 74e:	bf8d                	j	6c0 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'd'){
 750:	06400793          	li	a5,100
 754:	02f68963          	beq	a3,a5,786 <vprintf+0x110>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 758:	06c00793          	li	a5,108
 75c:	04f68263          	beq	a3,a5,7a0 <vprintf+0x12a>
      } else if(c0 == 'l' && c1 == 'u'){
 760:	07500793          	li	a5,117
 764:	0af68063          	beq	a3,a5,804 <vprintf+0x18e>
      } else if(c0 == 'l' && c1 == 'x'){
 768:	07800793          	li	a5,120
 76c:	0ef68263          	beq	a3,a5,850 <vprintf+0x1da>
        putc(fd, '%');
 770:	02500593          	li	a1,37
 774:	855a                	mv	a0,s6
 776:	e47ff0ef          	jal	5bc <putc>
        putc(fd, c0);
 77a:	85ca                	mv	a1,s2
 77c:	855a                	mv	a0,s6
 77e:	e3fff0ef          	jal	5bc <putc>
      state = 0;
 782:	4981                	li	s3,0
 784:	bf35                	j	6c0 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 786:	008b8913          	addi	s2,s7,8
 78a:	4685                	li	a3,1
 78c:	4629                	li	a2,10
 78e:	000bb583          	ld	a1,0(s7)
 792:	855a                	mv	a0,s6
 794:	e47ff0ef          	jal	5da <printint>
        i += 1;
 798:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 79a:	8bca                	mv	s7,s2
      state = 0;
 79c:	4981                	li	s3,0
        i += 1;
 79e:	b70d                	j	6c0 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 7a0:	06400793          	li	a5,100
 7a4:	02f60763          	beq	a2,a5,7d2 <vprintf+0x15c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
 7a8:	07500793          	li	a5,117
 7ac:	06f60963          	beq	a2,a5,81e <vprintf+0x1a8>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
 7b0:	07800793          	li	a5,120
 7b4:	faf61ee3          	bne	a2,a5,770 <vprintf+0xfa>
        printint(fd, va_arg(ap, uint64), 16, 0);
 7b8:	008b8913          	addi	s2,s7,8
 7bc:	4681                	li	a3,0
 7be:	4641                	li	a2,16
 7c0:	000bb583          	ld	a1,0(s7)
 7c4:	855a                	mv	a0,s6
 7c6:	e15ff0ef          	jal	5da <printint>
        i += 2;
 7ca:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 7cc:	8bca                	mv	s7,s2
      state = 0;
 7ce:	4981                	li	s3,0
        i += 2;
 7d0:	bdc5                	j	6c0 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 7d2:	008b8913          	addi	s2,s7,8
 7d6:	4685                	li	a3,1
 7d8:	4629                	li	a2,10
 7da:	000bb583          	ld	a1,0(s7)
 7de:	855a                	mv	a0,s6
 7e0:	dfbff0ef          	jal	5da <printint>
        i += 2;
 7e4:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 7e6:	8bca                	mv	s7,s2
      state = 0;
 7e8:	4981                	li	s3,0
        i += 2;
 7ea:	bdd9                	j	6c0 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 10, 0);
 7ec:	008b8913          	addi	s2,s7,8
 7f0:	4681                	li	a3,0
 7f2:	4629                	li	a2,10
 7f4:	000be583          	lwu	a1,0(s7)
 7f8:	855a                	mv	a0,s6
 7fa:	de1ff0ef          	jal	5da <printint>
 7fe:	8bca                	mv	s7,s2
      state = 0;
 800:	4981                	li	s3,0
 802:	bd7d                	j	6c0 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 804:	008b8913          	addi	s2,s7,8
 808:	4681                	li	a3,0
 80a:	4629                	li	a2,10
 80c:	000bb583          	ld	a1,0(s7)
 810:	855a                	mv	a0,s6
 812:	dc9ff0ef          	jal	5da <printint>
        i += 1;
 816:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 818:	8bca                	mv	s7,s2
      state = 0;
 81a:	4981                	li	s3,0
        i += 1;
 81c:	b555                	j	6c0 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 81e:	008b8913          	addi	s2,s7,8
 822:	4681                	li	a3,0
 824:	4629                	li	a2,10
 826:	000bb583          	ld	a1,0(s7)
 82a:	855a                	mv	a0,s6
 82c:	dafff0ef          	jal	5da <printint>
        i += 2;
 830:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 832:	8bca                	mv	s7,s2
      state = 0;
 834:	4981                	li	s3,0
        i += 2;
 836:	b569                	j	6c0 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 16, 0);
 838:	008b8913          	addi	s2,s7,8
 83c:	4681                	li	a3,0
 83e:	4641                	li	a2,16
 840:	000be583          	lwu	a1,0(s7)
 844:	855a                	mv	a0,s6
 846:	d95ff0ef          	jal	5da <printint>
 84a:	8bca                	mv	s7,s2
      state = 0;
 84c:	4981                	li	s3,0
 84e:	bd8d                	j	6c0 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 16, 0);
 850:	008b8913          	addi	s2,s7,8
 854:	4681                	li	a3,0
 856:	4641                	li	a2,16
 858:	000bb583          	ld	a1,0(s7)
 85c:	855a                	mv	a0,s6
 85e:	d7dff0ef          	jal	5da <printint>
        i += 1;
 862:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 864:	8bca                	mv	s7,s2
      state = 0;
 866:	4981                	li	s3,0
        i += 1;
 868:	bda1                	j	6c0 <vprintf+0x4a>
 86a:	e06a                	sd	s10,0(sp)
        printptr(fd, va_arg(ap, uint64));
 86c:	008b8d13          	addi	s10,s7,8
 870:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 874:	03000593          	li	a1,48
 878:	855a                	mv	a0,s6
 87a:	d43ff0ef          	jal	5bc <putc>
  putc(fd, 'x');
 87e:	07800593          	li	a1,120
 882:	855a                	mv	a0,s6
 884:	d39ff0ef          	jal	5bc <putc>
 888:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 88a:	00000b97          	auipc	s7,0x0
 88e:	39eb8b93          	addi	s7,s7,926 # c28 <digits>
 892:	03c9d793          	srli	a5,s3,0x3c
 896:	97de                	add	a5,a5,s7
 898:	0007c583          	lbu	a1,0(a5)
 89c:	855a                	mv	a0,s6
 89e:	d1fff0ef          	jal	5bc <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 8a2:	0992                	slli	s3,s3,0x4
 8a4:	397d                	addiw	s2,s2,-1
 8a6:	fe0916e3          	bnez	s2,892 <vprintf+0x21c>
        printptr(fd, va_arg(ap, uint64));
 8aa:	8bea                	mv	s7,s10
      state = 0;
 8ac:	4981                	li	s3,0
 8ae:	6d02                	ld	s10,0(sp)
 8b0:	bd01                	j	6c0 <vprintf+0x4a>
        putc(fd, va_arg(ap, uint32));
 8b2:	008b8913          	addi	s2,s7,8
 8b6:	000bc583          	lbu	a1,0(s7)
 8ba:	855a                	mv	a0,s6
 8bc:	d01ff0ef          	jal	5bc <putc>
 8c0:	8bca                	mv	s7,s2
      state = 0;
 8c2:	4981                	li	s3,0
 8c4:	bbf5                	j	6c0 <vprintf+0x4a>
        if((s = va_arg(ap, char*)) == 0)
 8c6:	008b8993          	addi	s3,s7,8
 8ca:	000bb903          	ld	s2,0(s7)
 8ce:	00090f63          	beqz	s2,8ec <vprintf+0x276>
        for(; *s; s++)
 8d2:	00094583          	lbu	a1,0(s2)
 8d6:	c195                	beqz	a1,8fa <vprintf+0x284>
          putc(fd, *s);
 8d8:	855a                	mv	a0,s6
 8da:	ce3ff0ef          	jal	5bc <putc>
        for(; *s; s++)
 8de:	0905                	addi	s2,s2,1
 8e0:	00094583          	lbu	a1,0(s2)
 8e4:	f9f5                	bnez	a1,8d8 <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
 8e6:	8bce                	mv	s7,s3
      state = 0;
 8e8:	4981                	li	s3,0
 8ea:	bbd9                	j	6c0 <vprintf+0x4a>
          s = "(null)";
 8ec:	00000917          	auipc	s2,0x0
 8f0:	33490913          	addi	s2,s2,820 # c20 <malloc+0x228>
        for(; *s; s++)
 8f4:	02800593          	li	a1,40
 8f8:	b7c5                	j	8d8 <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
 8fa:	8bce                	mv	s7,s3
      state = 0;
 8fc:	4981                	li	s3,0
 8fe:	b3c9                	j	6c0 <vprintf+0x4a>
 900:	64a6                	ld	s1,72(sp)
 902:	79e2                	ld	s3,56(sp)
 904:	7a42                	ld	s4,48(sp)
 906:	7aa2                	ld	s5,40(sp)
 908:	7b02                	ld	s6,32(sp)
 90a:	6be2                	ld	s7,24(sp)
 90c:	6c42                	ld	s8,16(sp)
 90e:	6ca2                	ld	s9,8(sp)
    }
  }
}
 910:	60e6                	ld	ra,88(sp)
 912:	6446                	ld	s0,80(sp)
 914:	6906                	ld	s2,64(sp)
 916:	6125                	addi	sp,sp,96
 918:	8082                	ret

000000000000091a <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 91a:	715d                	addi	sp,sp,-80
 91c:	ec06                	sd	ra,24(sp)
 91e:	e822                	sd	s0,16(sp)
 920:	1000                	addi	s0,sp,32
 922:	e010                	sd	a2,0(s0)
 924:	e414                	sd	a3,8(s0)
 926:	e818                	sd	a4,16(s0)
 928:	ec1c                	sd	a5,24(s0)
 92a:	03043023          	sd	a6,32(s0)
 92e:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 932:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 936:	8622                	mv	a2,s0
 938:	d3fff0ef          	jal	676 <vprintf>
}
 93c:	60e2                	ld	ra,24(sp)
 93e:	6442                	ld	s0,16(sp)
 940:	6161                	addi	sp,sp,80
 942:	8082                	ret

0000000000000944 <printf>:

void
printf(const char *fmt, ...)
{
 944:	711d                	addi	sp,sp,-96
 946:	ec06                	sd	ra,24(sp)
 948:	e822                	sd	s0,16(sp)
 94a:	1000                	addi	s0,sp,32
 94c:	e40c                	sd	a1,8(s0)
 94e:	e810                	sd	a2,16(s0)
 950:	ec14                	sd	a3,24(s0)
 952:	f018                	sd	a4,32(s0)
 954:	f41c                	sd	a5,40(s0)
 956:	03043823          	sd	a6,48(s0)
 95a:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 95e:	00840613          	addi	a2,s0,8
 962:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 966:	85aa                	mv	a1,a0
 968:	4505                	li	a0,1
 96a:	d0dff0ef          	jal	676 <vprintf>
}
 96e:	60e2                	ld	ra,24(sp)
 970:	6442                	ld	s0,16(sp)
 972:	6125                	addi	sp,sp,96
 974:	8082                	ret

0000000000000976 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 976:	1141                	addi	sp,sp,-16
 978:	e422                	sd	s0,8(sp)
 97a:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
 97c:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 980:	00000797          	auipc	a5,0x0
 984:	6807b783          	ld	a5,1664(a5) # 1000 <freep>
 988:	a02d                	j	9b2 <free+0x3c>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
 98a:	4618                	lw	a4,8(a2)
 98c:	9f2d                	addw	a4,a4,a1
 98e:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 992:	6398                	ld	a4,0(a5)
 994:	6310                	ld	a2,0(a4)
 996:	a83d                	j	9d4 <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
 998:	ff852703          	lw	a4,-8(a0)
 99c:	9f31                	addw	a4,a4,a2
 99e:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 9a0:	ff053683          	ld	a3,-16(a0)
 9a4:	a091                	j	9e8 <free+0x72>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 9a6:	6398                	ld	a4,0(a5)
 9a8:	00e7e463          	bltu	a5,a4,9b0 <free+0x3a>
 9ac:	00e6ea63          	bltu	a3,a4,9c0 <free+0x4a>
{
 9b0:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 9b2:	fed7fae3          	bgeu	a5,a3,9a6 <free+0x30>
 9b6:	6398                	ld	a4,0(a5)
 9b8:	00e6e463          	bltu	a3,a4,9c0 <free+0x4a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 9bc:	fee7eae3          	bltu	a5,a4,9b0 <free+0x3a>
  if(bp + bp->s.size == p->s.ptr){
 9c0:	ff852583          	lw	a1,-8(a0)
 9c4:	6390                	ld	a2,0(a5)
 9c6:	02059813          	slli	a6,a1,0x20
 9ca:	01c85713          	srli	a4,a6,0x1c
 9ce:	9736                	add	a4,a4,a3
 9d0:	fae60de3          	beq	a2,a4,98a <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
 9d4:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
 9d8:	4790                	lw	a2,8(a5)
 9da:	02061593          	slli	a1,a2,0x20
 9de:	01c5d713          	srli	a4,a1,0x1c
 9e2:	973e                	add	a4,a4,a5
 9e4:	fae68ae3          	beq	a3,a4,998 <free+0x22>
    p->s.ptr = bp->s.ptr;
 9e8:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 9ea:	00000717          	auipc	a4,0x0
 9ee:	60f73b23          	sd	a5,1558(a4) # 1000 <freep>
}
 9f2:	6422                	ld	s0,8(sp)
 9f4:	0141                	addi	sp,sp,16
 9f6:	8082                	ret

00000000000009f8 <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 9f8:	7139                	addi	sp,sp,-64
 9fa:	fc06                	sd	ra,56(sp)
 9fc:	f822                	sd	s0,48(sp)
 9fe:	f426                	sd	s1,40(sp)
 a00:	ec4e                	sd	s3,24(sp)
 a02:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 a04:	02051493          	slli	s1,a0,0x20
 a08:	9081                	srli	s1,s1,0x20
 a0a:	04bd                	addi	s1,s1,15
 a0c:	8091                	srli	s1,s1,0x4
 a0e:	0014899b          	addiw	s3,s1,1
 a12:	0485                	addi	s1,s1,1
  if((prevp = freep) == 0){
 a14:	00000517          	auipc	a0,0x0
 a18:	5ec53503          	ld	a0,1516(a0) # 1000 <freep>
 a1c:	c915                	beqz	a0,a50 <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 a1e:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 a20:	4798                	lw	a4,8(a5)
 a22:	08977a63          	bgeu	a4,s1,ab6 <malloc+0xbe>
 a26:	f04a                	sd	s2,32(sp)
 a28:	e852                	sd	s4,16(sp)
 a2a:	e456                	sd	s5,8(sp)
 a2c:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
 a2e:	8a4e                	mv	s4,s3
 a30:	0009871b          	sext.w	a4,s3
 a34:	6685                	lui	a3,0x1
 a36:	00d77363          	bgeu	a4,a3,a3c <malloc+0x44>
 a3a:	6a05                	lui	s4,0x1
 a3c:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 a40:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 a44:	00000917          	auipc	s2,0x0
 a48:	5bc90913          	addi	s2,s2,1468 # 1000 <freep>
  if(p == SBRK_ERROR)
 a4c:	5afd                	li	s5,-1
 a4e:	a081                	j	a8e <malloc+0x96>
 a50:	f04a                	sd	s2,32(sp)
 a52:	e852                	sd	s4,16(sp)
 a54:	e456                	sd	s5,8(sp)
 a56:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 a58:	00000797          	auipc	a5,0x0
 a5c:	5b878793          	addi	a5,a5,1464 # 1010 <base>
 a60:	00000717          	auipc	a4,0x0
 a64:	5af73023          	sd	a5,1440(a4) # 1000 <freep>
 a68:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 a6a:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
 a6e:	b7c1                	j	a2e <malloc+0x36>
        prevp->s.ptr = p->s.ptr;
 a70:	6398                	ld	a4,0(a5)
 a72:	e118                	sd	a4,0(a0)
 a74:	a8a9                	j	ace <malloc+0xd6>
  hp->s.size = nu;
 a76:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
 a7a:	0541                	addi	a0,a0,16
 a7c:	efbff0ef          	jal	976 <free>
  return freep;
 a80:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
 a84:	c12d                	beqz	a0,ae6 <malloc+0xee>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 a86:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 a88:	4798                	lw	a4,8(a5)
 a8a:	02977263          	bgeu	a4,s1,aae <malloc+0xb6>
    if(p == freep)
 a8e:	00093703          	ld	a4,0(s2)
 a92:	853e                	mv	a0,a5
 a94:	fef719e3          	bne	a4,a5,a86 <malloc+0x8e>
  p = sbrk(nu * sizeof(Header));
 a98:	8552                	mv	a0,s4
 a9a:	9ebff0ef          	jal	484 <sbrk>
  if(p == SBRK_ERROR)
 a9e:	fd551ce3          	bne	a0,s5,a76 <malloc+0x7e>
        return 0;
 aa2:	4501                	li	a0,0
 aa4:	7902                	ld	s2,32(sp)
 aa6:	6a42                	ld	s4,16(sp)
 aa8:	6aa2                	ld	s5,8(sp)
 aaa:	6b02                	ld	s6,0(sp)
 aac:	a03d                	j	ada <malloc+0xe2>
 aae:	7902                	ld	s2,32(sp)
 ab0:	6a42                	ld	s4,16(sp)
 ab2:	6aa2                	ld	s5,8(sp)
 ab4:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
 ab6:	fae48de3          	beq	s1,a4,a70 <malloc+0x78>
        p->s.size -= nunits;
 aba:	4137073b          	subw	a4,a4,s3
 abe:	c798                	sw	a4,8(a5)
        p += p->s.size;
 ac0:	02071693          	slli	a3,a4,0x20
 ac4:	01c6d713          	srli	a4,a3,0x1c
 ac8:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 aca:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 ace:	00000717          	auipc	a4,0x0
 ad2:	52a73923          	sd	a0,1330(a4) # 1000 <freep>
      return (void*)(p + 1);
 ad6:	01078513          	addi	a0,a5,16
  }
}
 ada:	70e2                	ld	ra,56(sp)
 adc:	7442                	ld	s0,48(sp)
 ade:	74a2                	ld	s1,40(sp)
 ae0:	69e2                	ld	s3,24(sp)
 ae2:	6121                	addi	sp,sp,64
 ae4:	8082                	ret
 ae6:	7902                	ld	s2,32(sp)
 ae8:	6a42                	ld	s4,16(sp)
 aea:	6aa2                	ld	s5,8(sp)
 aec:	6b02                	ld	s6,0(sp)
 aee:	b7f5                	j	ada <malloc+0xe2>
