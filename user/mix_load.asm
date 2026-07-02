
user/_mix_load:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <cpu_task>:
#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

void cpu_task(){
   0:	1101                	addi	sp,sp,-32
   2:	ec22                	sd	s0,24(sp)
   4:	1000                	addi	s0,sp,32
    volatile long x = 0;
   6:	fe043423          	sd	zero,-24(s0)
    // heavy computation (CPU bound)
    while(1){
        for(long i=0;i<500000000;i++)
   a:	1dcd66b7          	lui	a3,0x1dcd6
   e:	50068693          	addi	a3,a3,1280 # 1dcd6500 <base+0x1dcd54f0>
  12:	4781                	li	a5,0
            x+=i;
  14:	fe843703          	ld	a4,-24(s0)
  18:	973e                	add	a4,a4,a5
  1a:	fee43423          	sd	a4,-24(s0)
        for(long i=0;i<500000000;i++)
  1e:	0785                	addi	a5,a5,1
  20:	fed79ae3          	bne	a5,a3,14 <cpu_task+0x14>
  24:	b7fd                	j	12 <cpu_task+0x12>

0000000000000026 <interactive_task>:
    }
}

void interactive_task(){
  26:	1141                	addi	sp,sp,-16
  28:	e406                	sd	ra,8(sp)
  2a:	e022                	sd	s0,0(sp)
  2c:	0800                	addi	s0,sp,16
    // frequent syscalls
    while(1){
        getpid();
  2e:	520000ef          	jal	54e <getpid>
        getppid();
  32:	54c000ef          	jal	57e <getppid>
    while(1){
  36:	bfe5                	j	2e <interactive_task+0x8>

0000000000000038 <mixed_task>:
    }
}

void mixed_task(){
  38:	7179                	addi	sp,sp,-48
  3a:	f406                	sd	ra,40(sp)
  3c:	f022                	sd	s0,32(sp)
  3e:	ec26                	sd	s1,24(sp)
  40:	e84a                	sd	s2,16(sp)
  42:	1800                	addi	s0,sp,48
    volatile int x = 0;
  44:	fc042e23          	sw	zero,-36(s0)

    while(1){
        // short CPU work
        for(int i = 0; i < 200000; i++)
  48:	4901                	li	s2,0
  4a:	000314b7          	lui	s1,0x31
  4e:	d4048493          	addi	s1,s1,-704 # 30d40 <base+0x2fd30>
  52:	a019                	j	58 <mixed_task+0x20>
            x += i;

        // occasional syscall
        getpid();
  54:	4fa000ef          	jal	54e <getpid>
        for(int i = 0; i < 200000; i++)
  58:	87ca                	mv	a5,s2
            x += i;
  5a:	fdc42703          	lw	a4,-36(s0)
  5e:	9f3d                	addw	a4,a4,a5
  60:	fce42e23          	sw	a4,-36(s0)
        for(int i = 0; i < 200000; i++)
  64:	2785                	addiw	a5,a5,1
  66:	fe979ae3          	bne	a5,s1,5a <mixed_task+0x22>
  6a:	b7ed                	j	54 <mixed_task+0x1c>

000000000000006c <main>:
    }
}

int main(){
  6c:	7135                	addi	sp,sp,-160
  6e:	ed06                	sd	ra,152(sp)
  70:	e922                	sd	s0,144(sp)
  72:	1100                	addi	s0,sp,160
    printf("SC-MLFQ Mixed Workload Test\n");
  74:	00001517          	auipc	a0,0x1
  78:	a9c50513          	addi	a0,a0,-1380 # b10 <malloc+0x102>
  7c:	0df000ef          	jal	95a <printf>

    int cpu, interactive, mixed;
    int pids[3];

    // CPU-bound process
    cpu = fork();
  80:	446000ef          	jal	4c6 <fork>
    if(cpu == 0)
  84:	ed11                	bnez	a0,a0 <main+0x34>
  86:	e526                	sd	s1,136(sp)
  88:	e14a                	sd	s2,128(sp)
  8a:	fcce                	sd	s3,120(sp)
  8c:	f8d2                	sd	s4,112(sp)
  8e:	f4d6                	sd	s5,104(sp)
  90:	f0da                	sd	s6,96(sp)
  92:	ecde                	sd	s7,88(sp)
  94:	e8e2                	sd	s8,80(sp)
  96:	e4e6                	sd	s9,72(sp)
  98:	e0ea                	sd	s10,64(sp)
  9a:	fc6e                	sd	s11,56(sp)
        cpu_task();
  9c:	f65ff0ef          	jal	0 <cpu_task>
  a0:	e526                	sd	s1,136(sp)
  a2:	e14a                	sd	s2,128(sp)
  a4:	84aa                	mv	s1,a0
    pids[0] = cpu;
  a6:	f8a42023          	sw	a0,-128(s0)

    // interactive process
    interactive = fork();
  aa:	41c000ef          	jal	4c6 <fork>
  ae:	892a                	mv	s2,a0
    if(interactive == 0)
  b0:	ed01                	bnez	a0,c8 <main+0x5c>
  b2:	fcce                	sd	s3,120(sp)
  b4:	f8d2                	sd	s4,112(sp)
  b6:	f4d6                	sd	s5,104(sp)
  b8:	f0da                	sd	s6,96(sp)
  ba:	ecde                	sd	s7,88(sp)
  bc:	e8e2                	sd	s8,80(sp)
  be:	e4e6                	sd	s9,72(sp)
  c0:	e0ea                	sd	s10,64(sp)
  c2:	fc6e                	sd	s11,56(sp)
        interactive_task();
  c4:	f63ff0ef          	jal	26 <interactive_task>
  c8:	f8d2                	sd	s4,112(sp)
    pids[1] = interactive;
  ca:	f8a42223          	sw	a0,-124(s0)

    // mixed process
    mixed = fork();
  ce:	3f8000ef          	jal	4c6 <fork>
  d2:	8a2a                	mv	s4,a0
    if(mixed == 0)
  d4:	e919                	bnez	a0,ea <main+0x7e>
  d6:	fcce                	sd	s3,120(sp)
  d8:	f4d6                	sd	s5,104(sp)
  da:	f0da                	sd	s6,96(sp)
  dc:	ecde                	sd	s7,88(sp)
  de:	e8e2                	sd	s8,80(sp)
  e0:	e4e6                	sd	s9,72(sp)
  e2:	e0ea                	sd	s10,64(sp)
  e4:	fc6e                	sd	s11,56(sp)
        mixed_task();
  e6:	f53ff0ef          	jal	38 <mixed_task>
  ea:	fcce                	sd	s3,120(sp)
  ec:	f4d6                	sd	s5,104(sp)
  ee:	f0da                	sd	s6,96(sp)
  f0:	ecde                	sd	s7,88(sp)
  f2:	e8e2                	sd	s8,80(sp)
  f4:	e4e6                	sd	s9,72(sp)
  f6:	e0ea                	sd	s10,64(sp)
  f8:	fc6e                	sd	s11,56(sp)
    pids[2] = mixed;
  fa:	f8a42423          	sw	a0,-120(s0)

    // allow scheduler to run
    pause(350);
  fe:	15e00513          	li	a0,350
 102:	45c000ef          	jal	55e <pause>

    printf("\n---- Scheduler Snapshot ----\n");
 106:	00001517          	auipc	a0,0x1
 10a:	a3250513          	addi	a0,a0,-1486 # b38 <malloc+0x12a>
 10e:	04d000ef          	jal	95a <printf>

    struct mlfqinfo info;

    for(int i=0;i<3;i++){
 112:	f8040b13          	addi	s6,s0,-128
 116:	4981                	li	s3,0
            exit(1);
        }

        if(i == 0)
            printf("\n[CPU PROCESS] PID %d\n",pids[i]);
        else if(i == 1)
 118:	4b85                	li	s7,1
            printf("\n[INTERACTIVE PROCESS] PID %d\n",pids[i]);
        else
            printf("\n[MIXED PROCESS] PID %d\n",pids[i]);
 11a:	00001d97          	auipc	s11,0x1
 11e:	a96d8d93          	addi	s11,s11,-1386 # bb0 <malloc+0x1a2>

        printf("level: %d\n",info.level);
 122:	00001d17          	auipc	s10,0x1
 126:	aaed0d13          	addi	s10,s10,-1362 # bd0 <malloc+0x1c2>

        printf("ticks: %d %d %d %d\n",
 12a:	00001c97          	auipc	s9,0x1
 12e:	ab6c8c93          	addi	s9,s9,-1354 # be0 <malloc+0x1d2>
    for(int i=0;i<3;i++){
 132:	4c0d                	li	s8,3
        if(getmlfqinfo(pids[i], &info) < 0){
 134:	000b2a83          	lw	s5,0(s6)
 138:	f6040593          	addi	a1,s0,-160
 13c:	8556                	mv	a0,s5
 13e:	468000ef          	jal	5a6 <getmlfqinfo>
 142:	04054763          	bltz	a0,190 <main+0x124>
        if(i == 0)
 146:	04098f63          	beqz	s3,1a4 <main+0x138>
        else if(i == 1)
 14a:	0b798563          	beq	s3,s7,1f4 <main+0x188>
            printf("\n[MIXED PROCESS] PID %d\n",pids[i]);
 14e:	85d6                	mv	a1,s5
 150:	856e                	mv	a0,s11
 152:	009000ef          	jal	95a <printf>
        printf("level: %d\n",info.level);
 156:	f6042583          	lw	a1,-160(s0)
 15a:	856a                	mv	a0,s10
 15c:	7fe000ef          	jal	95a <printf>
        printf("ticks: %d %d %d %d\n",
 160:	f7042703          	lw	a4,-144(s0)
 164:	f6c42683          	lw	a3,-148(s0)
 168:	f6842603          	lw	a2,-152(s0)
 16c:	f6442583          	lw	a1,-156(s0)
 170:	8566                	mv	a0,s9
 172:	7e8000ef          	jal	95a <printf>
               info.ticks[0],
               info.ticks[1],
               info.ticks[2],
               info.ticks[3]);

        printf("syscalls: %d\n", info.total_syscalls);
 176:	f7842583          	lw	a1,-136(s0)
 17a:	00001517          	auipc	a0,0x1
 17e:	a7e50513          	addi	a0,a0,-1410 # bf8 <malloc+0x1ea>
 182:	7d8000ef          	jal	95a <printf>
    for(int i=0;i<3;i++){
 186:	2985                	addiw	s3,s3,1
 188:	07898e63          	beq	s3,s8,204 <main+0x198>
 18c:	0b11                	addi	s6,s6,4
 18e:	b75d                	j	134 <main+0xc8>
            printf("Failed to get info for %d\n",pids[i]);
 190:	85d6                	mv	a1,s5
 192:	00001517          	auipc	a0,0x1
 196:	9c650513          	addi	a0,a0,-1594 # b58 <malloc+0x14a>
 19a:	7c0000ef          	jal	95a <printf>
            exit(1);
 19e:	4505                	li	a0,1
 1a0:	32e000ef          	jal	4ce <exit>
            printf("\n[CPU PROCESS] PID %d\n",pids[i]);
 1a4:	85d6                	mv	a1,s5
 1a6:	00001517          	auipc	a0,0x1
 1aa:	9d250513          	addi	a0,a0,-1582 # b78 <malloc+0x16a>
 1ae:	7ac000ef          	jal	95a <printf>
        printf("level: %d\n",info.level);
 1b2:	f6042583          	lw	a1,-160(s0)
 1b6:	00001517          	auipc	a0,0x1
 1ba:	a1a50513          	addi	a0,a0,-1510 # bd0 <malloc+0x1c2>
 1be:	79c000ef          	jal	95a <printf>
        printf("ticks: %d %d %d %d\n",
 1c2:	f7042703          	lw	a4,-144(s0)
 1c6:	f6c42683          	lw	a3,-148(s0)
 1ca:	f6842603          	lw	a2,-152(s0)
 1ce:	f6442583          	lw	a1,-156(s0)
 1d2:	00001517          	auipc	a0,0x1
 1d6:	a0e50513          	addi	a0,a0,-1522 # be0 <malloc+0x1d2>
 1da:	780000ef          	jal	95a <printf>
        printf("syscalls: %d\n", info.total_syscalls);
 1de:	f7842583          	lw	a1,-136(s0)
 1e2:	00001517          	auipc	a0,0x1
 1e6:	a1650513          	addi	a0,a0,-1514 # bf8 <malloc+0x1ea>
 1ea:	770000ef          	jal	95a <printf>
    for(int i=0;i<3;i++){
 1ee:	2985                	addiw	s3,s3,1
 1f0:	0b11                	addi	s6,s6,4
 1f2:	b789                	j	134 <main+0xc8>
            printf("\n[INTERACTIVE PROCESS] PID %d\n",pids[i]);
 1f4:	85d6                	mv	a1,s5
 1f6:	00001517          	auipc	a0,0x1
 1fa:	99a50513          	addi	a0,a0,-1638 # b90 <malloc+0x182>
 1fe:	75c000ef          	jal	95a <printf>
 202:	bf45                	j	1b2 <main+0x146>
    }

    // kill
    for(int i=0;i<3;i++)
        kill(pids[i]);
 204:	8526                	mv	a0,s1
 206:	2f8000ef          	jal	4fe <kill>
 20a:	854a                	mv	a0,s2
 20c:	2f2000ef          	jal	4fe <kill>
 210:	8552                	mv	a0,s4
 212:	2ec000ef          	jal	4fe <kill>

    wait(0);
 216:	4501                	li	a0,0
 218:	2be000ef          	jal	4d6 <wait>
    wait(0);
 21c:	4501                	li	a0,0
 21e:	2b8000ef          	jal	4d6 <wait>
    wait(0);
 222:	4501                	li	a0,0
 224:	2b2000ef          	jal	4d6 <wait>

    printf("\nTest finished.\n");
 228:	00001517          	auipc	a0,0x1
 22c:	9e050513          	addi	a0,a0,-1568 # c08 <malloc+0x1fa>
 230:	72a000ef          	jal	95a <printf>

    exit(0);
 234:	4501                	li	a0,0
 236:	298000ef          	jal	4ce <exit>

000000000000023a <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 23a:	1141                	addi	sp,sp,-16
 23c:	e406                	sd	ra,8(sp)
 23e:	e022                	sd	s0,0(sp)
 240:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 242:	e2bff0ef          	jal	6c <main>
  exit(r);
 246:	288000ef          	jal	4ce <exit>

000000000000024a <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
 24a:	1141                	addi	sp,sp,-16
 24c:	e422                	sd	s0,8(sp)
 24e:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
 250:	87aa                	mv	a5,a0
 252:	0585                	addi	a1,a1,1
 254:	0785                	addi	a5,a5,1
 256:	fff5c703          	lbu	a4,-1(a1)
 25a:	fee78fa3          	sb	a4,-1(a5)
 25e:	fb75                	bnez	a4,252 <strcpy+0x8>
    ;
  return os;
}
 260:	6422                	ld	s0,8(sp)
 262:	0141                	addi	sp,sp,16
 264:	8082                	ret

0000000000000266 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 266:	1141                	addi	sp,sp,-16
 268:	e422                	sd	s0,8(sp)
 26a:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
 26c:	00054783          	lbu	a5,0(a0)
 270:	cb91                	beqz	a5,284 <strcmp+0x1e>
 272:	0005c703          	lbu	a4,0(a1)
 276:	00f71763          	bne	a4,a5,284 <strcmp+0x1e>
    p++, q++;
 27a:	0505                	addi	a0,a0,1
 27c:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
 27e:	00054783          	lbu	a5,0(a0)
 282:	fbe5                	bnez	a5,272 <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
 284:	0005c503          	lbu	a0,0(a1)
}
 288:	40a7853b          	subw	a0,a5,a0
 28c:	6422                	ld	s0,8(sp)
 28e:	0141                	addi	sp,sp,16
 290:	8082                	ret

0000000000000292 <strlen>:

uint
strlen(const char *s)
{
 292:	1141                	addi	sp,sp,-16
 294:	e422                	sd	s0,8(sp)
 296:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
 298:	00054783          	lbu	a5,0(a0)
 29c:	cf91                	beqz	a5,2b8 <strlen+0x26>
 29e:	0505                	addi	a0,a0,1
 2a0:	87aa                	mv	a5,a0
 2a2:	86be                	mv	a3,a5
 2a4:	0785                	addi	a5,a5,1
 2a6:	fff7c703          	lbu	a4,-1(a5)
 2aa:	ff65                	bnez	a4,2a2 <strlen+0x10>
 2ac:	40a6853b          	subw	a0,a3,a0
 2b0:	2505                	addiw	a0,a0,1
    ;
  return n;
}
 2b2:	6422                	ld	s0,8(sp)
 2b4:	0141                	addi	sp,sp,16
 2b6:	8082                	ret
  for(n = 0; s[n]; n++)
 2b8:	4501                	li	a0,0
 2ba:	bfe5                	j	2b2 <strlen+0x20>

00000000000002bc <memset>:

void*
memset(void *dst, int c, uint n)
{
 2bc:	1141                	addi	sp,sp,-16
 2be:	e422                	sd	s0,8(sp)
 2c0:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
 2c2:	ca19                	beqz	a2,2d8 <memset+0x1c>
 2c4:	87aa                	mv	a5,a0
 2c6:	1602                	slli	a2,a2,0x20
 2c8:	9201                	srli	a2,a2,0x20
 2ca:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 2ce:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
 2d2:	0785                	addi	a5,a5,1
 2d4:	fee79de3          	bne	a5,a4,2ce <memset+0x12>
  }
  return dst;
}
 2d8:	6422                	ld	s0,8(sp)
 2da:	0141                	addi	sp,sp,16
 2dc:	8082                	ret

00000000000002de <strchr>:

char*
strchr(const char *s, char c)
{
 2de:	1141                	addi	sp,sp,-16
 2e0:	e422                	sd	s0,8(sp)
 2e2:	0800                	addi	s0,sp,16
  for(; *s; s++)
 2e4:	00054783          	lbu	a5,0(a0)
 2e8:	cb99                	beqz	a5,2fe <strchr+0x20>
    if(*s == c)
 2ea:	00f58763          	beq	a1,a5,2f8 <strchr+0x1a>
  for(; *s; s++)
 2ee:	0505                	addi	a0,a0,1
 2f0:	00054783          	lbu	a5,0(a0)
 2f4:	fbfd                	bnez	a5,2ea <strchr+0xc>
      return (char*)s;
  return 0;
 2f6:	4501                	li	a0,0
}
 2f8:	6422                	ld	s0,8(sp)
 2fa:	0141                	addi	sp,sp,16
 2fc:	8082                	ret
  return 0;
 2fe:	4501                	li	a0,0
 300:	bfe5                	j	2f8 <strchr+0x1a>

0000000000000302 <gets>:

char*
gets(char *buf, int max)
{
 302:	711d                	addi	sp,sp,-96
 304:	ec86                	sd	ra,88(sp)
 306:	e8a2                	sd	s0,80(sp)
 308:	e4a6                	sd	s1,72(sp)
 30a:	e0ca                	sd	s2,64(sp)
 30c:	fc4e                	sd	s3,56(sp)
 30e:	f852                	sd	s4,48(sp)
 310:	f456                	sd	s5,40(sp)
 312:	f05a                	sd	s6,32(sp)
 314:	ec5e                	sd	s7,24(sp)
 316:	1080                	addi	s0,sp,96
 318:	8baa                	mv	s7,a0
 31a:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 31c:	892a                	mv	s2,a0
 31e:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
 320:	4aa9                	li	s5,10
 322:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
 324:	89a6                	mv	s3,s1
 326:	2485                	addiw	s1,s1,1
 328:	0344d663          	bge	s1,s4,354 <gets+0x52>
    cc = read(0, &c, 1);
 32c:	4605                	li	a2,1
 32e:	faf40593          	addi	a1,s0,-81
 332:	4501                	li	a0,0
 334:	1b2000ef          	jal	4e6 <read>
    if(cc < 1)
 338:	00a05e63          	blez	a0,354 <gets+0x52>
    buf[i++] = c;
 33c:	faf44783          	lbu	a5,-81(s0)
 340:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
 344:	01578763          	beq	a5,s5,352 <gets+0x50>
 348:	0905                	addi	s2,s2,1
 34a:	fd679de3          	bne	a5,s6,324 <gets+0x22>
    buf[i++] = c;
 34e:	89a6                	mv	s3,s1
 350:	a011                	j	354 <gets+0x52>
 352:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
 354:	99de                	add	s3,s3,s7
 356:	00098023          	sb	zero,0(s3)
  return buf;
}
 35a:	855e                	mv	a0,s7
 35c:	60e6                	ld	ra,88(sp)
 35e:	6446                	ld	s0,80(sp)
 360:	64a6                	ld	s1,72(sp)
 362:	6906                	ld	s2,64(sp)
 364:	79e2                	ld	s3,56(sp)
 366:	7a42                	ld	s4,48(sp)
 368:	7aa2                	ld	s5,40(sp)
 36a:	7b02                	ld	s6,32(sp)
 36c:	6be2                	ld	s7,24(sp)
 36e:	6125                	addi	sp,sp,96
 370:	8082                	ret

0000000000000372 <stat>:

int
stat(const char *n, struct stat *st)
{
 372:	1101                	addi	sp,sp,-32
 374:	ec06                	sd	ra,24(sp)
 376:	e822                	sd	s0,16(sp)
 378:	e04a                	sd	s2,0(sp)
 37a:	1000                	addi	s0,sp,32
 37c:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 37e:	4581                	li	a1,0
 380:	18e000ef          	jal	50e <open>
  if(fd < 0)
 384:	02054263          	bltz	a0,3a8 <stat+0x36>
 388:	e426                	sd	s1,8(sp)
 38a:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 38c:	85ca                	mv	a1,s2
 38e:	198000ef          	jal	526 <fstat>
 392:	892a                	mv	s2,a0
  close(fd);
 394:	8526                	mv	a0,s1
 396:	160000ef          	jal	4f6 <close>
  return r;
 39a:	64a2                	ld	s1,8(sp)
}
 39c:	854a                	mv	a0,s2
 39e:	60e2                	ld	ra,24(sp)
 3a0:	6442                	ld	s0,16(sp)
 3a2:	6902                	ld	s2,0(sp)
 3a4:	6105                	addi	sp,sp,32
 3a6:	8082                	ret
    return -1;
 3a8:	597d                	li	s2,-1
 3aa:	bfcd                	j	39c <stat+0x2a>

00000000000003ac <atoi>:

int
atoi(const char *s)
{
 3ac:	1141                	addi	sp,sp,-16
 3ae:	e422                	sd	s0,8(sp)
 3b0:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 3b2:	00054683          	lbu	a3,0(a0)
 3b6:	fd06879b          	addiw	a5,a3,-48
 3ba:	0ff7f793          	zext.b	a5,a5
 3be:	4625                	li	a2,9
 3c0:	02f66863          	bltu	a2,a5,3f0 <atoi+0x44>
 3c4:	872a                	mv	a4,a0
  n = 0;
 3c6:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
 3c8:	0705                	addi	a4,a4,1
 3ca:	0025179b          	slliw	a5,a0,0x2
 3ce:	9fa9                	addw	a5,a5,a0
 3d0:	0017979b          	slliw	a5,a5,0x1
 3d4:	9fb5                	addw	a5,a5,a3
 3d6:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
 3da:	00074683          	lbu	a3,0(a4)
 3de:	fd06879b          	addiw	a5,a3,-48
 3e2:	0ff7f793          	zext.b	a5,a5
 3e6:	fef671e3          	bgeu	a2,a5,3c8 <atoi+0x1c>
  return n;
}
 3ea:	6422                	ld	s0,8(sp)
 3ec:	0141                	addi	sp,sp,16
 3ee:	8082                	ret
  n = 0;
 3f0:	4501                	li	a0,0
 3f2:	bfe5                	j	3ea <atoi+0x3e>

00000000000003f4 <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 3f4:	1141                	addi	sp,sp,-16
 3f6:	e422                	sd	s0,8(sp)
 3f8:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 3fa:	02b57463          	bgeu	a0,a1,422 <memmove+0x2e>
    while(n-- > 0)
 3fe:	00c05f63          	blez	a2,41c <memmove+0x28>
 402:	1602                	slli	a2,a2,0x20
 404:	9201                	srli	a2,a2,0x20
 406:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 40a:	872a                	mv	a4,a0
      *dst++ = *src++;
 40c:	0585                	addi	a1,a1,1
 40e:	0705                	addi	a4,a4,1
 410:	fff5c683          	lbu	a3,-1(a1)
 414:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
 418:	fef71ae3          	bne	a4,a5,40c <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 41c:	6422                	ld	s0,8(sp)
 41e:	0141                	addi	sp,sp,16
 420:	8082                	ret
    dst += n;
 422:	00c50733          	add	a4,a0,a2
    src += n;
 426:	95b2                	add	a1,a1,a2
    while(n-- > 0)
 428:	fec05ae3          	blez	a2,41c <memmove+0x28>
 42c:	fff6079b          	addiw	a5,a2,-1
 430:	1782                	slli	a5,a5,0x20
 432:	9381                	srli	a5,a5,0x20
 434:	fff7c793          	not	a5,a5
 438:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 43a:	15fd                	addi	a1,a1,-1
 43c:	177d                	addi	a4,a4,-1
 43e:	0005c683          	lbu	a3,0(a1)
 442:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
 446:	fee79ae3          	bne	a5,a4,43a <memmove+0x46>
 44a:	bfc9                	j	41c <memmove+0x28>

000000000000044c <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 44c:	1141                	addi	sp,sp,-16
 44e:	e422                	sd	s0,8(sp)
 450:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 452:	ca05                	beqz	a2,482 <memcmp+0x36>
 454:	fff6069b          	addiw	a3,a2,-1
 458:	1682                	slli	a3,a3,0x20
 45a:	9281                	srli	a3,a3,0x20
 45c:	0685                	addi	a3,a3,1
 45e:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
 460:	00054783          	lbu	a5,0(a0)
 464:	0005c703          	lbu	a4,0(a1)
 468:	00e79863          	bne	a5,a4,478 <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
 46c:	0505                	addi	a0,a0,1
    p2++;
 46e:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 470:	fed518e3          	bne	a0,a3,460 <memcmp+0x14>
  }
  return 0;
 474:	4501                	li	a0,0
 476:	a019                	j	47c <memcmp+0x30>
      return *p1 - *p2;
 478:	40e7853b          	subw	a0,a5,a4
}
 47c:	6422                	ld	s0,8(sp)
 47e:	0141                	addi	sp,sp,16
 480:	8082                	ret
  return 0;
 482:	4501                	li	a0,0
 484:	bfe5                	j	47c <memcmp+0x30>

0000000000000486 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 486:	1141                	addi	sp,sp,-16
 488:	e406                	sd	ra,8(sp)
 48a:	e022                	sd	s0,0(sp)
 48c:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 48e:	f67ff0ef          	jal	3f4 <memmove>
}
 492:	60a2                	ld	ra,8(sp)
 494:	6402                	ld	s0,0(sp)
 496:	0141                	addi	sp,sp,16
 498:	8082                	ret

000000000000049a <sbrk>:

char *
sbrk(int n) {
 49a:	1141                	addi	sp,sp,-16
 49c:	e406                	sd	ra,8(sp)
 49e:	e022                	sd	s0,0(sp)
 4a0:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 4a2:	4585                	li	a1,1
 4a4:	0b2000ef          	jal	556 <sys_sbrk>
}
 4a8:	60a2                	ld	ra,8(sp)
 4aa:	6402                	ld	s0,0(sp)
 4ac:	0141                	addi	sp,sp,16
 4ae:	8082                	ret

00000000000004b0 <sbrklazy>:

char *
sbrklazy(int n) {
 4b0:	1141                	addi	sp,sp,-16
 4b2:	e406                	sd	ra,8(sp)
 4b4:	e022                	sd	s0,0(sp)
 4b6:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 4b8:	4589                	li	a1,2
 4ba:	09c000ef          	jal	556 <sys_sbrk>
}
 4be:	60a2                	ld	ra,8(sp)
 4c0:	6402                	ld	s0,0(sp)
 4c2:	0141                	addi	sp,sp,16
 4c4:	8082                	ret

00000000000004c6 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 4c6:	4885                	li	a7,1
 ecall
 4c8:	00000073          	ecall
 ret
 4cc:	8082                	ret

00000000000004ce <exit>:
.global exit
exit:
 li a7, SYS_exit
 4ce:	4889                	li	a7,2
 ecall
 4d0:	00000073          	ecall
 ret
 4d4:	8082                	ret

00000000000004d6 <wait>:
.global wait
wait:
 li a7, SYS_wait
 4d6:	488d                	li	a7,3
 ecall
 4d8:	00000073          	ecall
 ret
 4dc:	8082                	ret

00000000000004de <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 4de:	4891                	li	a7,4
 ecall
 4e0:	00000073          	ecall
 ret
 4e4:	8082                	ret

00000000000004e6 <read>:
.global read
read:
 li a7, SYS_read
 4e6:	4895                	li	a7,5
 ecall
 4e8:	00000073          	ecall
 ret
 4ec:	8082                	ret

00000000000004ee <write>:
.global write
write:
 li a7, SYS_write
 4ee:	48c1                	li	a7,16
 ecall
 4f0:	00000073          	ecall
 ret
 4f4:	8082                	ret

00000000000004f6 <close>:
.global close
close:
 li a7, SYS_close
 4f6:	48d5                	li	a7,21
 ecall
 4f8:	00000073          	ecall
 ret
 4fc:	8082                	ret

00000000000004fe <kill>:
.global kill
kill:
 li a7, SYS_kill
 4fe:	4899                	li	a7,6
 ecall
 500:	00000073          	ecall
 ret
 504:	8082                	ret

0000000000000506 <exec>:
.global exec
exec:
 li a7, SYS_exec
 506:	489d                	li	a7,7
 ecall
 508:	00000073          	ecall
 ret
 50c:	8082                	ret

000000000000050e <open>:
.global open
open:
 li a7, SYS_open
 50e:	48bd                	li	a7,15
 ecall
 510:	00000073          	ecall
 ret
 514:	8082                	ret

0000000000000516 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 516:	48c5                	li	a7,17
 ecall
 518:	00000073          	ecall
 ret
 51c:	8082                	ret

000000000000051e <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 51e:	48c9                	li	a7,18
 ecall
 520:	00000073          	ecall
 ret
 524:	8082                	ret

0000000000000526 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 526:	48a1                	li	a7,8
 ecall
 528:	00000073          	ecall
 ret
 52c:	8082                	ret

000000000000052e <link>:
.global link
link:
 li a7, SYS_link
 52e:	48cd                	li	a7,19
 ecall
 530:	00000073          	ecall
 ret
 534:	8082                	ret

0000000000000536 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 536:	48d1                	li	a7,20
 ecall
 538:	00000073          	ecall
 ret
 53c:	8082                	ret

000000000000053e <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 53e:	48a5                	li	a7,9
 ecall
 540:	00000073          	ecall
 ret
 544:	8082                	ret

0000000000000546 <dup>:
.global dup
dup:
 li a7, SYS_dup
 546:	48a9                	li	a7,10
 ecall
 548:	00000073          	ecall
 ret
 54c:	8082                	ret

000000000000054e <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 54e:	48ad                	li	a7,11
 ecall
 550:	00000073          	ecall
 ret
 554:	8082                	ret

0000000000000556 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 556:	48b1                	li	a7,12
 ecall
 558:	00000073          	ecall
 ret
 55c:	8082                	ret

000000000000055e <pause>:
.global pause
pause:
 li a7, SYS_pause
 55e:	48b5                	li	a7,13
 ecall
 560:	00000073          	ecall
 ret
 564:	8082                	ret

0000000000000566 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 566:	48b9                	li	a7,14
 ecall
 568:	00000073          	ecall
 ret
 56c:	8082                	ret

000000000000056e <hello>:
.global hello
hello:
 li a7, SYS_hello
 56e:	48d9                	li	a7,22
 ecall
 570:	00000073          	ecall
 ret
 574:	8082                	ret

0000000000000576 <getpid2>:
.global getpid2
getpid2:
 li a7, SYS_getpid2
 576:	48dd                	li	a7,23
 ecall
 578:	00000073          	ecall
 ret
 57c:	8082                	ret

000000000000057e <getppid>:
.global getppid
getppid:
 li a7, SYS_getppid
 57e:	48e1                	li	a7,24
 ecall
 580:	00000073          	ecall
 ret
 584:	8082                	ret

0000000000000586 <getnumchild>:
.global getnumchild
getnumchild:
 li a7, SYS_getnumchild
 586:	48e5                	li	a7,25
 ecall
 588:	00000073          	ecall
 ret
 58c:	8082                	ret

000000000000058e <getsyscount>:
.global getsyscount
getsyscount:
 li a7, SYS_getsyscount
 58e:	48e9                	li	a7,26
 ecall
 590:	00000073          	ecall
 ret
 594:	8082                	ret

0000000000000596 <getchildsyscount>:
.global getchildsyscount
getchildsyscount:
 li a7, SYS_getchildsyscount
 596:	48ed                	li	a7,27
 ecall
 598:	00000073          	ecall
 ret
 59c:	8082                	ret

000000000000059e <getlevel>:
.global getlevel
getlevel:
 li a7, SYS_getlevel
 59e:	48f1                	li	a7,28
 ecall
 5a0:	00000073          	ecall
 ret
 5a4:	8082                	ret

00000000000005a6 <getmlfqinfo>:
.global getmlfqinfo
getmlfqinfo:
 li a7, SYS_getmlfqinfo
 5a6:	48f5                	li	a7,29
 ecall
 5a8:	00000073          	ecall
 ret
 5ac:	8082                	ret

00000000000005ae <getvmstats>:
.global getvmstats
getvmstats:
 li a7, SYS_getvmstats
 5ae:	48f9                	li	a7,30
 ecall
 5b0:	00000073          	ecall
 ret
 5b4:	8082                	ret

00000000000005b6 <setdisksched>:
.global setdisksched
setdisksched:
 li a7, SYS_setdisksched
 5b6:	48fd                	li	a7,31
 ecall
 5b8:	00000073          	ecall
 ret
 5bc:	8082                	ret

00000000000005be <setfaileddisk>:
.global setfaileddisk
setfaileddisk:
 li a7, SYS_setfaileddisk
 5be:	02000893          	li	a7,32
 ecall
 5c2:	00000073          	ecall
 ret
 5c6:	8082                	ret

00000000000005c8 <setraidmode>:
.global setraidmode
setraidmode:
 li a7, SYS_setraidmode
 5c8:	02100893          	li	a7,33
 ecall
 5cc:	00000073          	ecall
 ret
 5d0:	8082                	ret

00000000000005d2 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 5d2:	1101                	addi	sp,sp,-32
 5d4:	ec06                	sd	ra,24(sp)
 5d6:	e822                	sd	s0,16(sp)
 5d8:	1000                	addi	s0,sp,32
 5da:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 5de:	4605                	li	a2,1
 5e0:	fef40593          	addi	a1,s0,-17
 5e4:	f0bff0ef          	jal	4ee <write>
}
 5e8:	60e2                	ld	ra,24(sp)
 5ea:	6442                	ld	s0,16(sp)
 5ec:	6105                	addi	sp,sp,32
 5ee:	8082                	ret

00000000000005f0 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 5f0:	715d                	addi	sp,sp,-80
 5f2:	e486                	sd	ra,72(sp)
 5f4:	e0a2                	sd	s0,64(sp)
 5f6:	f84a                	sd	s2,48(sp)
 5f8:	0880                	addi	s0,sp,80
 5fa:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if(sgn && xx < 0){
 5fc:	c299                	beqz	a3,602 <printint+0x12>
 5fe:	0805c363          	bltz	a1,684 <printint+0x94>
  neg = 0;
 602:	4881                	li	a7,0
 604:	fb840693          	addi	a3,s0,-72
    x = -xx;
  } else {
    x = xx;
  }

  i = 0;
 608:	4781                	li	a5,0
  do{
    buf[i++] = digits[x % base];
 60a:	00000517          	auipc	a0,0x0
 60e:	61e50513          	addi	a0,a0,1566 # c28 <digits>
 612:	883e                	mv	a6,a5
 614:	2785                	addiw	a5,a5,1
 616:	02c5f733          	remu	a4,a1,a2
 61a:	972a                	add	a4,a4,a0
 61c:	00074703          	lbu	a4,0(a4)
 620:	00e68023          	sb	a4,0(a3)
  }while((x /= base) != 0);
 624:	872e                	mv	a4,a1
 626:	02c5d5b3          	divu	a1,a1,a2
 62a:	0685                	addi	a3,a3,1
 62c:	fec773e3          	bgeu	a4,a2,612 <printint+0x22>
  if(neg)
 630:	00088b63          	beqz	a7,646 <printint+0x56>
    buf[i++] = '-';
 634:	fd078793          	addi	a5,a5,-48
 638:	97a2                	add	a5,a5,s0
 63a:	02d00713          	li	a4,45
 63e:	fee78423          	sb	a4,-24(a5)
 642:	0028079b          	addiw	a5,a6,2

  while(--i >= 0)
 646:	02f05a63          	blez	a5,67a <printint+0x8a>
 64a:	fc26                	sd	s1,56(sp)
 64c:	f44e                	sd	s3,40(sp)
 64e:	fb840713          	addi	a4,s0,-72
 652:	00f704b3          	add	s1,a4,a5
 656:	fff70993          	addi	s3,a4,-1
 65a:	99be                	add	s3,s3,a5
 65c:	37fd                	addiw	a5,a5,-1
 65e:	1782                	slli	a5,a5,0x20
 660:	9381                	srli	a5,a5,0x20
 662:	40f989b3          	sub	s3,s3,a5
    putc(fd, buf[i]);
 666:	fff4c583          	lbu	a1,-1(s1)
 66a:	854a                	mv	a0,s2
 66c:	f67ff0ef          	jal	5d2 <putc>
  while(--i >= 0)
 670:	14fd                	addi	s1,s1,-1
 672:	ff349ae3          	bne	s1,s3,666 <printint+0x76>
 676:	74e2                	ld	s1,56(sp)
 678:	79a2                	ld	s3,40(sp)
}
 67a:	60a6                	ld	ra,72(sp)
 67c:	6406                	ld	s0,64(sp)
 67e:	7942                	ld	s2,48(sp)
 680:	6161                	addi	sp,sp,80
 682:	8082                	ret
    x = -xx;
 684:	40b005b3          	neg	a1,a1
    neg = 1;
 688:	4885                	li	a7,1
    x = -xx;
 68a:	bfad                	j	604 <printint+0x14>

000000000000068c <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 68c:	711d                	addi	sp,sp,-96
 68e:	ec86                	sd	ra,88(sp)
 690:	e8a2                	sd	s0,80(sp)
 692:	e0ca                	sd	s2,64(sp)
 694:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
 696:	0005c903          	lbu	s2,0(a1)
 69a:	28090663          	beqz	s2,926 <vprintf+0x29a>
 69e:	e4a6                	sd	s1,72(sp)
 6a0:	fc4e                	sd	s3,56(sp)
 6a2:	f852                	sd	s4,48(sp)
 6a4:	f456                	sd	s5,40(sp)
 6a6:	f05a                	sd	s6,32(sp)
 6a8:	ec5e                	sd	s7,24(sp)
 6aa:	e862                	sd	s8,16(sp)
 6ac:	e466                	sd	s9,8(sp)
 6ae:	8b2a                	mv	s6,a0
 6b0:	8a2e                	mv	s4,a1
 6b2:	8bb2                	mv	s7,a2
  state = 0;
 6b4:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
 6b6:	4481                	li	s1,0
 6b8:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
 6ba:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
 6be:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
 6c2:	06c00c93          	li	s9,108
 6c6:	a005                	j	6e6 <vprintf+0x5a>
        putc(fd, c0);
 6c8:	85ca                	mv	a1,s2
 6ca:	855a                	mv	a0,s6
 6cc:	f07ff0ef          	jal	5d2 <putc>
 6d0:	a019                	j	6d6 <vprintf+0x4a>
    } else if(state == '%'){
 6d2:	03598263          	beq	s3,s5,6f6 <vprintf+0x6a>
  for(i = 0; fmt[i]; i++){
 6d6:	2485                	addiw	s1,s1,1
 6d8:	8726                	mv	a4,s1
 6da:	009a07b3          	add	a5,s4,s1
 6de:	0007c903          	lbu	s2,0(a5)
 6e2:	22090a63          	beqz	s2,916 <vprintf+0x28a>
    c0 = fmt[i] & 0xff;
 6e6:	0009079b          	sext.w	a5,s2
    if(state == 0){
 6ea:	fe0994e3          	bnez	s3,6d2 <vprintf+0x46>
      if(c0 == '%'){
 6ee:	fd579de3          	bne	a5,s5,6c8 <vprintf+0x3c>
        state = '%';
 6f2:	89be                	mv	s3,a5
 6f4:	b7cd                	j	6d6 <vprintf+0x4a>
      if(c0) c1 = fmt[i+1] & 0xff;
 6f6:	00ea06b3          	add	a3,s4,a4
 6fa:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
 6fe:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
 700:	c681                	beqz	a3,708 <vprintf+0x7c>
 702:	9752                	add	a4,a4,s4
 704:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
 708:	05878363          	beq	a5,s8,74e <vprintf+0xc2>
      } else if(c0 == 'l' && c1 == 'd'){
 70c:	05978d63          	beq	a5,s9,766 <vprintf+0xda>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
 710:	07500713          	li	a4,117
 714:	0ee78763          	beq	a5,a4,802 <vprintf+0x176>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
 718:	07800713          	li	a4,120
 71c:	12e78963          	beq	a5,a4,84e <vprintf+0x1c2>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
 720:	07000713          	li	a4,112
 724:	14e78e63          	beq	a5,a4,880 <vprintf+0x1f4>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 'c'){
 728:	06300713          	li	a4,99
 72c:	18e78e63          	beq	a5,a4,8c8 <vprintf+0x23c>
        putc(fd, va_arg(ap, uint32));
      } else if(c0 == 's'){
 730:	07300713          	li	a4,115
 734:	1ae78463          	beq	a5,a4,8dc <vprintf+0x250>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
 738:	02500713          	li	a4,37
 73c:	04e79563          	bne	a5,a4,786 <vprintf+0xfa>
        putc(fd, '%');
 740:	02500593          	li	a1,37
 744:	855a                	mv	a0,s6
 746:	e8dff0ef          	jal	5d2 <putc>
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 74a:	4981                	li	s3,0
 74c:	b769                	j	6d6 <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 10, 1);
 74e:	008b8913          	addi	s2,s7,8
 752:	4685                	li	a3,1
 754:	4629                	li	a2,10
 756:	000ba583          	lw	a1,0(s7)
 75a:	855a                	mv	a0,s6
 75c:	e95ff0ef          	jal	5f0 <printint>
 760:	8bca                	mv	s7,s2
      state = 0;
 762:	4981                	li	s3,0
 764:	bf8d                	j	6d6 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'd'){
 766:	06400793          	li	a5,100
 76a:	02f68963          	beq	a3,a5,79c <vprintf+0x110>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 76e:	06c00793          	li	a5,108
 772:	04f68263          	beq	a3,a5,7b6 <vprintf+0x12a>
      } else if(c0 == 'l' && c1 == 'u'){
 776:	07500793          	li	a5,117
 77a:	0af68063          	beq	a3,a5,81a <vprintf+0x18e>
      } else if(c0 == 'l' && c1 == 'x'){
 77e:	07800793          	li	a5,120
 782:	0ef68263          	beq	a3,a5,866 <vprintf+0x1da>
        putc(fd, '%');
 786:	02500593          	li	a1,37
 78a:	855a                	mv	a0,s6
 78c:	e47ff0ef          	jal	5d2 <putc>
        putc(fd, c0);
 790:	85ca                	mv	a1,s2
 792:	855a                	mv	a0,s6
 794:	e3fff0ef          	jal	5d2 <putc>
      state = 0;
 798:	4981                	li	s3,0
 79a:	bf35                	j	6d6 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 79c:	008b8913          	addi	s2,s7,8
 7a0:	4685                	li	a3,1
 7a2:	4629                	li	a2,10
 7a4:	000bb583          	ld	a1,0(s7)
 7a8:	855a                	mv	a0,s6
 7aa:	e47ff0ef          	jal	5f0 <printint>
        i += 1;
 7ae:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 7b0:	8bca                	mv	s7,s2
      state = 0;
 7b2:	4981                	li	s3,0
        i += 1;
 7b4:	b70d                	j	6d6 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 7b6:	06400793          	li	a5,100
 7ba:	02f60763          	beq	a2,a5,7e8 <vprintf+0x15c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
 7be:	07500793          	li	a5,117
 7c2:	06f60963          	beq	a2,a5,834 <vprintf+0x1a8>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
 7c6:	07800793          	li	a5,120
 7ca:	faf61ee3          	bne	a2,a5,786 <vprintf+0xfa>
        printint(fd, va_arg(ap, uint64), 16, 0);
 7ce:	008b8913          	addi	s2,s7,8
 7d2:	4681                	li	a3,0
 7d4:	4641                	li	a2,16
 7d6:	000bb583          	ld	a1,0(s7)
 7da:	855a                	mv	a0,s6
 7dc:	e15ff0ef          	jal	5f0 <printint>
        i += 2;
 7e0:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 7e2:	8bca                	mv	s7,s2
      state = 0;
 7e4:	4981                	li	s3,0
        i += 2;
 7e6:	bdc5                	j	6d6 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 7e8:	008b8913          	addi	s2,s7,8
 7ec:	4685                	li	a3,1
 7ee:	4629                	li	a2,10
 7f0:	000bb583          	ld	a1,0(s7)
 7f4:	855a                	mv	a0,s6
 7f6:	dfbff0ef          	jal	5f0 <printint>
        i += 2;
 7fa:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 7fc:	8bca                	mv	s7,s2
      state = 0;
 7fe:	4981                	li	s3,0
        i += 2;
 800:	bdd9                	j	6d6 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 10, 0);
 802:	008b8913          	addi	s2,s7,8
 806:	4681                	li	a3,0
 808:	4629                	li	a2,10
 80a:	000be583          	lwu	a1,0(s7)
 80e:	855a                	mv	a0,s6
 810:	de1ff0ef          	jal	5f0 <printint>
 814:	8bca                	mv	s7,s2
      state = 0;
 816:	4981                	li	s3,0
 818:	bd7d                	j	6d6 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 81a:	008b8913          	addi	s2,s7,8
 81e:	4681                	li	a3,0
 820:	4629                	li	a2,10
 822:	000bb583          	ld	a1,0(s7)
 826:	855a                	mv	a0,s6
 828:	dc9ff0ef          	jal	5f0 <printint>
        i += 1;
 82c:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 82e:	8bca                	mv	s7,s2
      state = 0;
 830:	4981                	li	s3,0
        i += 1;
 832:	b555                	j	6d6 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 834:	008b8913          	addi	s2,s7,8
 838:	4681                	li	a3,0
 83a:	4629                	li	a2,10
 83c:	000bb583          	ld	a1,0(s7)
 840:	855a                	mv	a0,s6
 842:	dafff0ef          	jal	5f0 <printint>
        i += 2;
 846:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 848:	8bca                	mv	s7,s2
      state = 0;
 84a:	4981                	li	s3,0
        i += 2;
 84c:	b569                	j	6d6 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 16, 0);
 84e:	008b8913          	addi	s2,s7,8
 852:	4681                	li	a3,0
 854:	4641                	li	a2,16
 856:	000be583          	lwu	a1,0(s7)
 85a:	855a                	mv	a0,s6
 85c:	d95ff0ef          	jal	5f0 <printint>
 860:	8bca                	mv	s7,s2
      state = 0;
 862:	4981                	li	s3,0
 864:	bd8d                	j	6d6 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 16, 0);
 866:	008b8913          	addi	s2,s7,8
 86a:	4681                	li	a3,0
 86c:	4641                	li	a2,16
 86e:	000bb583          	ld	a1,0(s7)
 872:	855a                	mv	a0,s6
 874:	d7dff0ef          	jal	5f0 <printint>
        i += 1;
 878:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 87a:	8bca                	mv	s7,s2
      state = 0;
 87c:	4981                	li	s3,0
        i += 1;
 87e:	bda1                	j	6d6 <vprintf+0x4a>
 880:	e06a                	sd	s10,0(sp)
        printptr(fd, va_arg(ap, uint64));
 882:	008b8d13          	addi	s10,s7,8
 886:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 88a:	03000593          	li	a1,48
 88e:	855a                	mv	a0,s6
 890:	d43ff0ef          	jal	5d2 <putc>
  putc(fd, 'x');
 894:	07800593          	li	a1,120
 898:	855a                	mv	a0,s6
 89a:	d39ff0ef          	jal	5d2 <putc>
 89e:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 8a0:	00000b97          	auipc	s7,0x0
 8a4:	388b8b93          	addi	s7,s7,904 # c28 <digits>
 8a8:	03c9d793          	srli	a5,s3,0x3c
 8ac:	97de                	add	a5,a5,s7
 8ae:	0007c583          	lbu	a1,0(a5)
 8b2:	855a                	mv	a0,s6
 8b4:	d1fff0ef          	jal	5d2 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 8b8:	0992                	slli	s3,s3,0x4
 8ba:	397d                	addiw	s2,s2,-1
 8bc:	fe0916e3          	bnez	s2,8a8 <vprintf+0x21c>
        printptr(fd, va_arg(ap, uint64));
 8c0:	8bea                	mv	s7,s10
      state = 0;
 8c2:	4981                	li	s3,0
 8c4:	6d02                	ld	s10,0(sp)
 8c6:	bd01                	j	6d6 <vprintf+0x4a>
        putc(fd, va_arg(ap, uint32));
 8c8:	008b8913          	addi	s2,s7,8
 8cc:	000bc583          	lbu	a1,0(s7)
 8d0:	855a                	mv	a0,s6
 8d2:	d01ff0ef          	jal	5d2 <putc>
 8d6:	8bca                	mv	s7,s2
      state = 0;
 8d8:	4981                	li	s3,0
 8da:	bbf5                	j	6d6 <vprintf+0x4a>
        if((s = va_arg(ap, char*)) == 0)
 8dc:	008b8993          	addi	s3,s7,8
 8e0:	000bb903          	ld	s2,0(s7)
 8e4:	00090f63          	beqz	s2,902 <vprintf+0x276>
        for(; *s; s++)
 8e8:	00094583          	lbu	a1,0(s2)
 8ec:	c195                	beqz	a1,910 <vprintf+0x284>
          putc(fd, *s);
 8ee:	855a                	mv	a0,s6
 8f0:	ce3ff0ef          	jal	5d2 <putc>
        for(; *s; s++)
 8f4:	0905                	addi	s2,s2,1
 8f6:	00094583          	lbu	a1,0(s2)
 8fa:	f9f5                	bnez	a1,8ee <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
 8fc:	8bce                	mv	s7,s3
      state = 0;
 8fe:	4981                	li	s3,0
 900:	bbd9                	j	6d6 <vprintf+0x4a>
          s = "(null)";
 902:	00000917          	auipc	s2,0x0
 906:	31e90913          	addi	s2,s2,798 # c20 <malloc+0x212>
        for(; *s; s++)
 90a:	02800593          	li	a1,40
 90e:	b7c5                	j	8ee <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
 910:	8bce                	mv	s7,s3
      state = 0;
 912:	4981                	li	s3,0
 914:	b3c9                	j	6d6 <vprintf+0x4a>
 916:	64a6                	ld	s1,72(sp)
 918:	79e2                	ld	s3,56(sp)
 91a:	7a42                	ld	s4,48(sp)
 91c:	7aa2                	ld	s5,40(sp)
 91e:	7b02                	ld	s6,32(sp)
 920:	6be2                	ld	s7,24(sp)
 922:	6c42                	ld	s8,16(sp)
 924:	6ca2                	ld	s9,8(sp)
    }
  }
}
 926:	60e6                	ld	ra,88(sp)
 928:	6446                	ld	s0,80(sp)
 92a:	6906                	ld	s2,64(sp)
 92c:	6125                	addi	sp,sp,96
 92e:	8082                	ret

0000000000000930 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 930:	715d                	addi	sp,sp,-80
 932:	ec06                	sd	ra,24(sp)
 934:	e822                	sd	s0,16(sp)
 936:	1000                	addi	s0,sp,32
 938:	e010                	sd	a2,0(s0)
 93a:	e414                	sd	a3,8(s0)
 93c:	e818                	sd	a4,16(s0)
 93e:	ec1c                	sd	a5,24(s0)
 940:	03043023          	sd	a6,32(s0)
 944:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 948:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 94c:	8622                	mv	a2,s0
 94e:	d3fff0ef          	jal	68c <vprintf>
}
 952:	60e2                	ld	ra,24(sp)
 954:	6442                	ld	s0,16(sp)
 956:	6161                	addi	sp,sp,80
 958:	8082                	ret

000000000000095a <printf>:

void
printf(const char *fmt, ...)
{
 95a:	711d                	addi	sp,sp,-96
 95c:	ec06                	sd	ra,24(sp)
 95e:	e822                	sd	s0,16(sp)
 960:	1000                	addi	s0,sp,32
 962:	e40c                	sd	a1,8(s0)
 964:	e810                	sd	a2,16(s0)
 966:	ec14                	sd	a3,24(s0)
 968:	f018                	sd	a4,32(s0)
 96a:	f41c                	sd	a5,40(s0)
 96c:	03043823          	sd	a6,48(s0)
 970:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 974:	00840613          	addi	a2,s0,8
 978:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 97c:	85aa                	mv	a1,a0
 97e:	4505                	li	a0,1
 980:	d0dff0ef          	jal	68c <vprintf>
}
 984:	60e2                	ld	ra,24(sp)
 986:	6442                	ld	s0,16(sp)
 988:	6125                	addi	sp,sp,96
 98a:	8082                	ret

000000000000098c <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 98c:	1141                	addi	sp,sp,-16
 98e:	e422                	sd	s0,8(sp)
 990:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
 992:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 996:	00000797          	auipc	a5,0x0
 99a:	66a7b783          	ld	a5,1642(a5) # 1000 <freep>
 99e:	a02d                	j	9c8 <free+0x3c>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
 9a0:	4618                	lw	a4,8(a2)
 9a2:	9f2d                	addw	a4,a4,a1
 9a4:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 9a8:	6398                	ld	a4,0(a5)
 9aa:	6310                	ld	a2,0(a4)
 9ac:	a83d                	j	9ea <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
 9ae:	ff852703          	lw	a4,-8(a0)
 9b2:	9f31                	addw	a4,a4,a2
 9b4:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 9b6:	ff053683          	ld	a3,-16(a0)
 9ba:	a091                	j	9fe <free+0x72>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 9bc:	6398                	ld	a4,0(a5)
 9be:	00e7e463          	bltu	a5,a4,9c6 <free+0x3a>
 9c2:	00e6ea63          	bltu	a3,a4,9d6 <free+0x4a>
{
 9c6:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 9c8:	fed7fae3          	bgeu	a5,a3,9bc <free+0x30>
 9cc:	6398                	ld	a4,0(a5)
 9ce:	00e6e463          	bltu	a3,a4,9d6 <free+0x4a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 9d2:	fee7eae3          	bltu	a5,a4,9c6 <free+0x3a>
  if(bp + bp->s.size == p->s.ptr){
 9d6:	ff852583          	lw	a1,-8(a0)
 9da:	6390                	ld	a2,0(a5)
 9dc:	02059813          	slli	a6,a1,0x20
 9e0:	01c85713          	srli	a4,a6,0x1c
 9e4:	9736                	add	a4,a4,a3
 9e6:	fae60de3          	beq	a2,a4,9a0 <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
 9ea:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
 9ee:	4790                	lw	a2,8(a5)
 9f0:	02061593          	slli	a1,a2,0x20
 9f4:	01c5d713          	srli	a4,a1,0x1c
 9f8:	973e                	add	a4,a4,a5
 9fa:	fae68ae3          	beq	a3,a4,9ae <free+0x22>
    p->s.ptr = bp->s.ptr;
 9fe:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 a00:	00000717          	auipc	a4,0x0
 a04:	60f73023          	sd	a5,1536(a4) # 1000 <freep>
}
 a08:	6422                	ld	s0,8(sp)
 a0a:	0141                	addi	sp,sp,16
 a0c:	8082                	ret

0000000000000a0e <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 a0e:	7139                	addi	sp,sp,-64
 a10:	fc06                	sd	ra,56(sp)
 a12:	f822                	sd	s0,48(sp)
 a14:	f426                	sd	s1,40(sp)
 a16:	ec4e                	sd	s3,24(sp)
 a18:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 a1a:	02051493          	slli	s1,a0,0x20
 a1e:	9081                	srli	s1,s1,0x20
 a20:	04bd                	addi	s1,s1,15
 a22:	8091                	srli	s1,s1,0x4
 a24:	0014899b          	addiw	s3,s1,1
 a28:	0485                	addi	s1,s1,1
  if((prevp = freep) == 0){
 a2a:	00000517          	auipc	a0,0x0
 a2e:	5d653503          	ld	a0,1494(a0) # 1000 <freep>
 a32:	c915                	beqz	a0,a66 <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 a34:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 a36:	4798                	lw	a4,8(a5)
 a38:	08977a63          	bgeu	a4,s1,acc <malloc+0xbe>
 a3c:	f04a                	sd	s2,32(sp)
 a3e:	e852                	sd	s4,16(sp)
 a40:	e456                	sd	s5,8(sp)
 a42:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
 a44:	8a4e                	mv	s4,s3
 a46:	0009871b          	sext.w	a4,s3
 a4a:	6685                	lui	a3,0x1
 a4c:	00d77363          	bgeu	a4,a3,a52 <malloc+0x44>
 a50:	6a05                	lui	s4,0x1
 a52:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 a56:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 a5a:	00000917          	auipc	s2,0x0
 a5e:	5a690913          	addi	s2,s2,1446 # 1000 <freep>
  if(p == SBRK_ERROR)
 a62:	5afd                	li	s5,-1
 a64:	a081                	j	aa4 <malloc+0x96>
 a66:	f04a                	sd	s2,32(sp)
 a68:	e852                	sd	s4,16(sp)
 a6a:	e456                	sd	s5,8(sp)
 a6c:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 a6e:	00000797          	auipc	a5,0x0
 a72:	5a278793          	addi	a5,a5,1442 # 1010 <base>
 a76:	00000717          	auipc	a4,0x0
 a7a:	58f73523          	sd	a5,1418(a4) # 1000 <freep>
 a7e:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 a80:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
 a84:	b7c1                	j	a44 <malloc+0x36>
        prevp->s.ptr = p->s.ptr;
 a86:	6398                	ld	a4,0(a5)
 a88:	e118                	sd	a4,0(a0)
 a8a:	a8a9                	j	ae4 <malloc+0xd6>
  hp->s.size = nu;
 a8c:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
 a90:	0541                	addi	a0,a0,16
 a92:	efbff0ef          	jal	98c <free>
  return freep;
 a96:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
 a9a:	c12d                	beqz	a0,afc <malloc+0xee>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 a9c:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 a9e:	4798                	lw	a4,8(a5)
 aa0:	02977263          	bgeu	a4,s1,ac4 <malloc+0xb6>
    if(p == freep)
 aa4:	00093703          	ld	a4,0(s2)
 aa8:	853e                	mv	a0,a5
 aaa:	fef719e3          	bne	a4,a5,a9c <malloc+0x8e>
  p = sbrk(nu * sizeof(Header));
 aae:	8552                	mv	a0,s4
 ab0:	9ebff0ef          	jal	49a <sbrk>
  if(p == SBRK_ERROR)
 ab4:	fd551ce3          	bne	a0,s5,a8c <malloc+0x7e>
        return 0;
 ab8:	4501                	li	a0,0
 aba:	7902                	ld	s2,32(sp)
 abc:	6a42                	ld	s4,16(sp)
 abe:	6aa2                	ld	s5,8(sp)
 ac0:	6b02                	ld	s6,0(sp)
 ac2:	a03d                	j	af0 <malloc+0xe2>
 ac4:	7902                	ld	s2,32(sp)
 ac6:	6a42                	ld	s4,16(sp)
 ac8:	6aa2                	ld	s5,8(sp)
 aca:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
 acc:	fae48de3          	beq	s1,a4,a86 <malloc+0x78>
        p->s.size -= nunits;
 ad0:	4137073b          	subw	a4,a4,s3
 ad4:	c798                	sw	a4,8(a5)
        p += p->s.size;
 ad6:	02071693          	slli	a3,a4,0x20
 ada:	01c6d713          	srli	a4,a3,0x1c
 ade:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 ae0:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 ae4:	00000717          	auipc	a4,0x0
 ae8:	50a73e23          	sd	a0,1308(a4) # 1000 <freep>
      return (void*)(p + 1);
 aec:	01078513          	addi	a0,a5,16
  }
}
 af0:	70e2                	ld	ra,56(sp)
 af2:	7442                	ld	s0,48(sp)
 af4:	74a2                	ld	s1,40(sp)
 af6:	69e2                	ld	s3,24(sp)
 af8:	6121                	addi	sp,sp,64
 afa:	8082                	ret
 afc:	7902                	ld	s2,32(sp)
 afe:	6a42                	ld	s4,16(sp)
 b00:	6aa2                	ld	s5,8(sp)
 b02:	6b02                	ld	s6,0(sp)
 b04:	b7f5                	j	af0 <malloc+0xe2>
