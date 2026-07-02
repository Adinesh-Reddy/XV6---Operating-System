
user/_cpu_bound:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <run_cpubound>:
#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

void run_cpubound(int id){
   0:	1101                	addi	sp,sp,-32
   2:	ec22                	sd	s0,24(sp)
   4:	1000                	addi	s0,sp,32

    volatile int x = 0;
   6:	fe042623          	sw	zero,-20(s0)
    while(1){
        x+=1;
   a:	fec42783          	lw	a5,-20(s0)
   e:	2785                	addiw	a5,a5,1
  10:	fef42623          	sw	a5,-20(s0)
    while(1){
  14:	bfdd                	j	a <run_cpubound+0xa>

0000000000000016 <main>:
    }
    exit(0);
}

int main(void) {
  16:	711d                	addi	sp,sp,-96
  18:	ec86                	sd	ra,88(sp)
  1a:	e8a2                	sd	s0,80(sp)
  1c:	e4a6                	sd	s1,72(sp)
  1e:	e0ca                	sd	s2,64(sp)
  20:	fc4e                	sd	s3,56(sp)
  22:	f852                	sd	s4,48(sp)
  24:	1080                	addi	s0,sp,96

    printf("MULTIPLE CPU-Bound processes...\n");
  26:	00001517          	auipc	a0,0x1
  2a:	a3a50513          	addi	a0,a0,-1478 # a60 <malloc+0x100>
  2e:	07f000ef          	jal	8ac <printf>
    int pids[3];

    // create 3 CPU bound children
    for(int i=0;i<3;i++){
  32:	fc040493          	addi	s1,s0,-64
    printf("MULTIPLE CPU-Bound processes...\n");
  36:	89a6                	mv	s3,s1
    for(int i=0;i<3;i++){
  38:	4901                	li	s2,0
  3a:	4a0d                	li	s4,3
        int pid =fork();
  3c:	3dc000ef          	jal	418 <fork>

        if(pid<0){
  40:	02054063          	bltz	a0,60 <main+0x4a>
            printf("fork failed\n");
            exit(1);
        }

        if(pid==0){
  44:	c51d                	beqz	a0,72 <main+0x5c>
            run_cpubound(i+1);
        }
        pids[i] = pid;
  46:	00a9a023          	sw	a0,0(s3)
    for(int i=0;i<3;i++){
  4a:	2905                	addiw	s2,s2,1
  4c:	0991                	addi	s3,s3,4
  4e:	ff4917e3          	bne	s2,s4,3c <main+0x26>
    }

    // allow them to run for some time
    pause(200);
  52:	0c800513          	li	a0,200
  56:	45a000ef          	jal	4b0 <pause>
  5a:	4905                	li	s2,1

    struct mlfqinfo info;

    // print scheduler stats
    
    for(int i=0;i<3;i++){
  5c:	4a11                	li	s4,4
  5e:	a015                	j	82 <main+0x6c>
            printf("fork failed\n");
  60:	00001517          	auipc	a0,0x1
  64:	a2850513          	addi	a0,a0,-1496 # a88 <malloc+0x128>
  68:	045000ef          	jal	8ac <printf>
            exit(1);
  6c:	4505                	li	a0,1
  6e:	3b2000ef          	jal	420 <exit>
            run_cpubound(i+1);
  72:	0019051b          	addiw	a0,s2,1
  76:	f8bff0ef          	jal	0 <run_cpubound>
    for(int i=0;i<3;i++){
  7a:	0905                	addi	s2,s2,1
  7c:	0491                	addi	s1,s1,4
  7e:	07490d63          	beq	s2,s4,f8 <main+0xe2>
        pause(10);
  82:	4529                	li	a0,10
  84:	42c000ef          	jal	4b0 <pause>
        if(getmlfqinfo(pids[i],&info)==0){
  88:	0004a983          	lw	s3,0(s1)
  8c:	fa040593          	addi	a1,s0,-96
  90:	854e                	mv	a0,s3
  92:	466000ef          	jal	4f8 <getmlfqinfo>
  96:	f175                	bnez	a0,7a <main+0x64>
            printf("\nCPU-BOUND CHILD %d (PID %d) ---\n",i+1,pids[i]);
  98:	864e                	mv	a2,s3
  9a:	0009059b          	sext.w	a1,s2
  9e:	00001517          	auipc	a0,0x1
  a2:	9fa50513          	addi	a0,a0,-1542 # a98 <malloc+0x138>
  a6:	007000ef          	jal	8ac <printf>

            printf("Final Level: %d (Expected:3)\n",info.level);
  aa:	fa042583          	lw	a1,-96(s0)
  ae:	00001517          	auipc	a0,0x1
  b2:	a1250513          	addi	a0,a0,-1518 # ac0 <malloc+0x160>
  b6:	7f6000ef          	jal	8ac <printf>

            printf("Ticks [L0:%d L1:%d L2:%d L3:%d]\n",
  ba:	fb042703          	lw	a4,-80(s0)
  be:	fac42683          	lw	a3,-84(s0)
  c2:	fa842603          	lw	a2,-88(s0)
  c6:	fa442583          	lw	a1,-92(s0)
  ca:	00001517          	auipc	a0,0x1
  ce:	a1650513          	addi	a0,a0,-1514 # ae0 <malloc+0x180>
  d2:	7da000ef          	jal	8ac <printf>
                   info.ticks[0],
                   info.ticks[1],
                   info.ticks[2],
                   info.ticks[3]);

            printf("Times Scheduled: %d\n",info.times_scheduled);
  d6:	fb442583          	lw	a1,-76(s0)
  da:	00001517          	auipc	a0,0x1
  de:	a2e50513          	addi	a0,a0,-1490 # b08 <malloc+0x1a8>
  e2:	7ca000ef          	jal	8ac <printf>
            printf("Total Syscalls: %d\n",info.total_syscalls);
  e6:	fb842583          	lw	a1,-72(s0)
  ea:	00001517          	auipc	a0,0x1
  ee:	a3650513          	addi	a0,a0,-1482 # b20 <malloc+0x1c0>
  f2:	7ba000ef          	jal	8ac <printf>
  f6:	b751                	j	7a <main+0x64>
        }
    }
    for(int i=0;i<3;i++){
        kill(pids[i]);
  f8:	fc042503          	lw	a0,-64(s0)
  fc:	354000ef          	jal	450 <kill>
 100:	fc442503          	lw	a0,-60(s0)
 104:	34c000ef          	jal	450 <kill>
 108:	fc842503          	lw	a0,-56(s0)
 10c:	344000ef          	jal	450 <kill>
    }

    // wait for children
    for(int i=0;i<3;i++)
        wait(0);
 110:	4501                	li	a0,0
 112:	316000ef          	jal	428 <wait>
 116:	4501                	li	a0,0
 118:	310000ef          	jal	428 <wait>
 11c:	4501                	li	a0,0
 11e:	30a000ef          	jal	428 <wait>

    // for parent
    if(getmlfqinfo(getpid(),&info)==0){
 122:	37e000ef          	jal	4a0 <getpid>
 126:	fa040593          	addi	a1,s0,-96
 12a:	3ce000ef          	jal	4f8 <getmlfqinfo>
 12e:	c911                	beqz	a0,142 <main+0x12c>

            printf("Times Scheduled: %d\n", info.times_scheduled);
            printf("Total Syscalls: %d\n", info.total_syscalls);
    }

    printf("\nAll CPU-bound processes finished.\n");
 130:	00001517          	auipc	a0,0x1
 134:	a1850513          	addi	a0,a0,-1512 # b48 <malloc+0x1e8>
 138:	774000ef          	jal	8ac <printf>

    exit(0);
 13c:	4501                	li	a0,0
 13e:	2e2000ef          	jal	420 <exit>
            printf("\nParent\n");
 142:	00001517          	auipc	a0,0x1
 146:	9f650513          	addi	a0,a0,-1546 # b38 <malloc+0x1d8>
 14a:	762000ef          	jal	8ac <printf>
            printf("Ticks [L0:%d L1:%d L2:%d L3:%d]\n",
 14e:	fb042703          	lw	a4,-80(s0)
 152:	fac42683          	lw	a3,-84(s0)
 156:	fa842603          	lw	a2,-88(s0)
 15a:	fa442583          	lw	a1,-92(s0)
 15e:	00001517          	auipc	a0,0x1
 162:	98250513          	addi	a0,a0,-1662 # ae0 <malloc+0x180>
 166:	746000ef          	jal	8ac <printf>
            printf("Times Scheduled: %d\n", info.times_scheduled);
 16a:	fb442583          	lw	a1,-76(s0)
 16e:	00001517          	auipc	a0,0x1
 172:	99a50513          	addi	a0,a0,-1638 # b08 <malloc+0x1a8>
 176:	736000ef          	jal	8ac <printf>
            printf("Total Syscalls: %d\n", info.total_syscalls);
 17a:	fb842583          	lw	a1,-72(s0)
 17e:	00001517          	auipc	a0,0x1
 182:	9a250513          	addi	a0,a0,-1630 # b20 <malloc+0x1c0>
 186:	726000ef          	jal	8ac <printf>
 18a:	b75d                	j	130 <main+0x11a>

000000000000018c <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 18c:	1141                	addi	sp,sp,-16
 18e:	e406                	sd	ra,8(sp)
 190:	e022                	sd	s0,0(sp)
 192:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 194:	e83ff0ef          	jal	16 <main>
  exit(r);
 198:	288000ef          	jal	420 <exit>

000000000000019c <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
 19c:	1141                	addi	sp,sp,-16
 19e:	e422                	sd	s0,8(sp)
 1a0:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
 1a2:	87aa                	mv	a5,a0
 1a4:	0585                	addi	a1,a1,1
 1a6:	0785                	addi	a5,a5,1
 1a8:	fff5c703          	lbu	a4,-1(a1)
 1ac:	fee78fa3          	sb	a4,-1(a5)
 1b0:	fb75                	bnez	a4,1a4 <strcpy+0x8>
    ;
  return os;
}
 1b2:	6422                	ld	s0,8(sp)
 1b4:	0141                	addi	sp,sp,16
 1b6:	8082                	ret

00000000000001b8 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 1b8:	1141                	addi	sp,sp,-16
 1ba:	e422                	sd	s0,8(sp)
 1bc:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
 1be:	00054783          	lbu	a5,0(a0)
 1c2:	cb91                	beqz	a5,1d6 <strcmp+0x1e>
 1c4:	0005c703          	lbu	a4,0(a1)
 1c8:	00f71763          	bne	a4,a5,1d6 <strcmp+0x1e>
    p++, q++;
 1cc:	0505                	addi	a0,a0,1
 1ce:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
 1d0:	00054783          	lbu	a5,0(a0)
 1d4:	fbe5                	bnez	a5,1c4 <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
 1d6:	0005c503          	lbu	a0,0(a1)
}
 1da:	40a7853b          	subw	a0,a5,a0
 1de:	6422                	ld	s0,8(sp)
 1e0:	0141                	addi	sp,sp,16
 1e2:	8082                	ret

00000000000001e4 <strlen>:

uint
strlen(const char *s)
{
 1e4:	1141                	addi	sp,sp,-16
 1e6:	e422                	sd	s0,8(sp)
 1e8:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
 1ea:	00054783          	lbu	a5,0(a0)
 1ee:	cf91                	beqz	a5,20a <strlen+0x26>
 1f0:	0505                	addi	a0,a0,1
 1f2:	87aa                	mv	a5,a0
 1f4:	86be                	mv	a3,a5
 1f6:	0785                	addi	a5,a5,1
 1f8:	fff7c703          	lbu	a4,-1(a5)
 1fc:	ff65                	bnez	a4,1f4 <strlen+0x10>
 1fe:	40a6853b          	subw	a0,a3,a0
 202:	2505                	addiw	a0,a0,1
    ;
  return n;
}
 204:	6422                	ld	s0,8(sp)
 206:	0141                	addi	sp,sp,16
 208:	8082                	ret
  for(n = 0; s[n]; n++)
 20a:	4501                	li	a0,0
 20c:	bfe5                	j	204 <strlen+0x20>

000000000000020e <memset>:

void*
memset(void *dst, int c, uint n)
{
 20e:	1141                	addi	sp,sp,-16
 210:	e422                	sd	s0,8(sp)
 212:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
 214:	ca19                	beqz	a2,22a <memset+0x1c>
 216:	87aa                	mv	a5,a0
 218:	1602                	slli	a2,a2,0x20
 21a:	9201                	srli	a2,a2,0x20
 21c:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 220:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
 224:	0785                	addi	a5,a5,1
 226:	fee79de3          	bne	a5,a4,220 <memset+0x12>
  }
  return dst;
}
 22a:	6422                	ld	s0,8(sp)
 22c:	0141                	addi	sp,sp,16
 22e:	8082                	ret

0000000000000230 <strchr>:

char*
strchr(const char *s, char c)
{
 230:	1141                	addi	sp,sp,-16
 232:	e422                	sd	s0,8(sp)
 234:	0800                	addi	s0,sp,16
  for(; *s; s++)
 236:	00054783          	lbu	a5,0(a0)
 23a:	cb99                	beqz	a5,250 <strchr+0x20>
    if(*s == c)
 23c:	00f58763          	beq	a1,a5,24a <strchr+0x1a>
  for(; *s; s++)
 240:	0505                	addi	a0,a0,1
 242:	00054783          	lbu	a5,0(a0)
 246:	fbfd                	bnez	a5,23c <strchr+0xc>
      return (char*)s;
  return 0;
 248:	4501                	li	a0,0
}
 24a:	6422                	ld	s0,8(sp)
 24c:	0141                	addi	sp,sp,16
 24e:	8082                	ret
  return 0;
 250:	4501                	li	a0,0
 252:	bfe5                	j	24a <strchr+0x1a>

0000000000000254 <gets>:

char*
gets(char *buf, int max)
{
 254:	711d                	addi	sp,sp,-96
 256:	ec86                	sd	ra,88(sp)
 258:	e8a2                	sd	s0,80(sp)
 25a:	e4a6                	sd	s1,72(sp)
 25c:	e0ca                	sd	s2,64(sp)
 25e:	fc4e                	sd	s3,56(sp)
 260:	f852                	sd	s4,48(sp)
 262:	f456                	sd	s5,40(sp)
 264:	f05a                	sd	s6,32(sp)
 266:	ec5e                	sd	s7,24(sp)
 268:	1080                	addi	s0,sp,96
 26a:	8baa                	mv	s7,a0
 26c:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 26e:	892a                	mv	s2,a0
 270:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
 272:	4aa9                	li	s5,10
 274:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
 276:	89a6                	mv	s3,s1
 278:	2485                	addiw	s1,s1,1
 27a:	0344d663          	bge	s1,s4,2a6 <gets+0x52>
    cc = read(0, &c, 1);
 27e:	4605                	li	a2,1
 280:	faf40593          	addi	a1,s0,-81
 284:	4501                	li	a0,0
 286:	1b2000ef          	jal	438 <read>
    if(cc < 1)
 28a:	00a05e63          	blez	a0,2a6 <gets+0x52>
    buf[i++] = c;
 28e:	faf44783          	lbu	a5,-81(s0)
 292:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
 296:	01578763          	beq	a5,s5,2a4 <gets+0x50>
 29a:	0905                	addi	s2,s2,1
 29c:	fd679de3          	bne	a5,s6,276 <gets+0x22>
    buf[i++] = c;
 2a0:	89a6                	mv	s3,s1
 2a2:	a011                	j	2a6 <gets+0x52>
 2a4:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
 2a6:	99de                	add	s3,s3,s7
 2a8:	00098023          	sb	zero,0(s3)
  return buf;
}
 2ac:	855e                	mv	a0,s7
 2ae:	60e6                	ld	ra,88(sp)
 2b0:	6446                	ld	s0,80(sp)
 2b2:	64a6                	ld	s1,72(sp)
 2b4:	6906                	ld	s2,64(sp)
 2b6:	79e2                	ld	s3,56(sp)
 2b8:	7a42                	ld	s4,48(sp)
 2ba:	7aa2                	ld	s5,40(sp)
 2bc:	7b02                	ld	s6,32(sp)
 2be:	6be2                	ld	s7,24(sp)
 2c0:	6125                	addi	sp,sp,96
 2c2:	8082                	ret

00000000000002c4 <stat>:

int
stat(const char *n, struct stat *st)
{
 2c4:	1101                	addi	sp,sp,-32
 2c6:	ec06                	sd	ra,24(sp)
 2c8:	e822                	sd	s0,16(sp)
 2ca:	e04a                	sd	s2,0(sp)
 2cc:	1000                	addi	s0,sp,32
 2ce:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 2d0:	4581                	li	a1,0
 2d2:	18e000ef          	jal	460 <open>
  if(fd < 0)
 2d6:	02054263          	bltz	a0,2fa <stat+0x36>
 2da:	e426                	sd	s1,8(sp)
 2dc:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 2de:	85ca                	mv	a1,s2
 2e0:	198000ef          	jal	478 <fstat>
 2e4:	892a                	mv	s2,a0
  close(fd);
 2e6:	8526                	mv	a0,s1
 2e8:	160000ef          	jal	448 <close>
  return r;
 2ec:	64a2                	ld	s1,8(sp)
}
 2ee:	854a                	mv	a0,s2
 2f0:	60e2                	ld	ra,24(sp)
 2f2:	6442                	ld	s0,16(sp)
 2f4:	6902                	ld	s2,0(sp)
 2f6:	6105                	addi	sp,sp,32
 2f8:	8082                	ret
    return -1;
 2fa:	597d                	li	s2,-1
 2fc:	bfcd                	j	2ee <stat+0x2a>

00000000000002fe <atoi>:

int
atoi(const char *s)
{
 2fe:	1141                	addi	sp,sp,-16
 300:	e422                	sd	s0,8(sp)
 302:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 304:	00054683          	lbu	a3,0(a0)
 308:	fd06879b          	addiw	a5,a3,-48
 30c:	0ff7f793          	zext.b	a5,a5
 310:	4625                	li	a2,9
 312:	02f66863          	bltu	a2,a5,342 <atoi+0x44>
 316:	872a                	mv	a4,a0
  n = 0;
 318:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
 31a:	0705                	addi	a4,a4,1
 31c:	0025179b          	slliw	a5,a0,0x2
 320:	9fa9                	addw	a5,a5,a0
 322:	0017979b          	slliw	a5,a5,0x1
 326:	9fb5                	addw	a5,a5,a3
 328:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
 32c:	00074683          	lbu	a3,0(a4)
 330:	fd06879b          	addiw	a5,a3,-48
 334:	0ff7f793          	zext.b	a5,a5
 338:	fef671e3          	bgeu	a2,a5,31a <atoi+0x1c>
  return n;
}
 33c:	6422                	ld	s0,8(sp)
 33e:	0141                	addi	sp,sp,16
 340:	8082                	ret
  n = 0;
 342:	4501                	li	a0,0
 344:	bfe5                	j	33c <atoi+0x3e>

0000000000000346 <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 346:	1141                	addi	sp,sp,-16
 348:	e422                	sd	s0,8(sp)
 34a:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 34c:	02b57463          	bgeu	a0,a1,374 <memmove+0x2e>
    while(n-- > 0)
 350:	00c05f63          	blez	a2,36e <memmove+0x28>
 354:	1602                	slli	a2,a2,0x20
 356:	9201                	srli	a2,a2,0x20
 358:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 35c:	872a                	mv	a4,a0
      *dst++ = *src++;
 35e:	0585                	addi	a1,a1,1
 360:	0705                	addi	a4,a4,1
 362:	fff5c683          	lbu	a3,-1(a1)
 366:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
 36a:	fef71ae3          	bne	a4,a5,35e <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 36e:	6422                	ld	s0,8(sp)
 370:	0141                	addi	sp,sp,16
 372:	8082                	ret
    dst += n;
 374:	00c50733          	add	a4,a0,a2
    src += n;
 378:	95b2                	add	a1,a1,a2
    while(n-- > 0)
 37a:	fec05ae3          	blez	a2,36e <memmove+0x28>
 37e:	fff6079b          	addiw	a5,a2,-1
 382:	1782                	slli	a5,a5,0x20
 384:	9381                	srli	a5,a5,0x20
 386:	fff7c793          	not	a5,a5
 38a:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 38c:	15fd                	addi	a1,a1,-1
 38e:	177d                	addi	a4,a4,-1
 390:	0005c683          	lbu	a3,0(a1)
 394:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
 398:	fee79ae3          	bne	a5,a4,38c <memmove+0x46>
 39c:	bfc9                	j	36e <memmove+0x28>

000000000000039e <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 39e:	1141                	addi	sp,sp,-16
 3a0:	e422                	sd	s0,8(sp)
 3a2:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 3a4:	ca05                	beqz	a2,3d4 <memcmp+0x36>
 3a6:	fff6069b          	addiw	a3,a2,-1
 3aa:	1682                	slli	a3,a3,0x20
 3ac:	9281                	srli	a3,a3,0x20
 3ae:	0685                	addi	a3,a3,1
 3b0:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
 3b2:	00054783          	lbu	a5,0(a0)
 3b6:	0005c703          	lbu	a4,0(a1)
 3ba:	00e79863          	bne	a5,a4,3ca <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
 3be:	0505                	addi	a0,a0,1
    p2++;
 3c0:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 3c2:	fed518e3          	bne	a0,a3,3b2 <memcmp+0x14>
  }
  return 0;
 3c6:	4501                	li	a0,0
 3c8:	a019                	j	3ce <memcmp+0x30>
      return *p1 - *p2;
 3ca:	40e7853b          	subw	a0,a5,a4
}
 3ce:	6422                	ld	s0,8(sp)
 3d0:	0141                	addi	sp,sp,16
 3d2:	8082                	ret
  return 0;
 3d4:	4501                	li	a0,0
 3d6:	bfe5                	j	3ce <memcmp+0x30>

00000000000003d8 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 3d8:	1141                	addi	sp,sp,-16
 3da:	e406                	sd	ra,8(sp)
 3dc:	e022                	sd	s0,0(sp)
 3de:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 3e0:	f67ff0ef          	jal	346 <memmove>
}
 3e4:	60a2                	ld	ra,8(sp)
 3e6:	6402                	ld	s0,0(sp)
 3e8:	0141                	addi	sp,sp,16
 3ea:	8082                	ret

00000000000003ec <sbrk>:

char *
sbrk(int n) {
 3ec:	1141                	addi	sp,sp,-16
 3ee:	e406                	sd	ra,8(sp)
 3f0:	e022                	sd	s0,0(sp)
 3f2:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 3f4:	4585                	li	a1,1
 3f6:	0b2000ef          	jal	4a8 <sys_sbrk>
}
 3fa:	60a2                	ld	ra,8(sp)
 3fc:	6402                	ld	s0,0(sp)
 3fe:	0141                	addi	sp,sp,16
 400:	8082                	ret

0000000000000402 <sbrklazy>:

char *
sbrklazy(int n) {
 402:	1141                	addi	sp,sp,-16
 404:	e406                	sd	ra,8(sp)
 406:	e022                	sd	s0,0(sp)
 408:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 40a:	4589                	li	a1,2
 40c:	09c000ef          	jal	4a8 <sys_sbrk>
}
 410:	60a2                	ld	ra,8(sp)
 412:	6402                	ld	s0,0(sp)
 414:	0141                	addi	sp,sp,16
 416:	8082                	ret

0000000000000418 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 418:	4885                	li	a7,1
 ecall
 41a:	00000073          	ecall
 ret
 41e:	8082                	ret

0000000000000420 <exit>:
.global exit
exit:
 li a7, SYS_exit
 420:	4889                	li	a7,2
 ecall
 422:	00000073          	ecall
 ret
 426:	8082                	ret

0000000000000428 <wait>:
.global wait
wait:
 li a7, SYS_wait
 428:	488d                	li	a7,3
 ecall
 42a:	00000073          	ecall
 ret
 42e:	8082                	ret

0000000000000430 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 430:	4891                	li	a7,4
 ecall
 432:	00000073          	ecall
 ret
 436:	8082                	ret

0000000000000438 <read>:
.global read
read:
 li a7, SYS_read
 438:	4895                	li	a7,5
 ecall
 43a:	00000073          	ecall
 ret
 43e:	8082                	ret

0000000000000440 <write>:
.global write
write:
 li a7, SYS_write
 440:	48c1                	li	a7,16
 ecall
 442:	00000073          	ecall
 ret
 446:	8082                	ret

0000000000000448 <close>:
.global close
close:
 li a7, SYS_close
 448:	48d5                	li	a7,21
 ecall
 44a:	00000073          	ecall
 ret
 44e:	8082                	ret

0000000000000450 <kill>:
.global kill
kill:
 li a7, SYS_kill
 450:	4899                	li	a7,6
 ecall
 452:	00000073          	ecall
 ret
 456:	8082                	ret

0000000000000458 <exec>:
.global exec
exec:
 li a7, SYS_exec
 458:	489d                	li	a7,7
 ecall
 45a:	00000073          	ecall
 ret
 45e:	8082                	ret

0000000000000460 <open>:
.global open
open:
 li a7, SYS_open
 460:	48bd                	li	a7,15
 ecall
 462:	00000073          	ecall
 ret
 466:	8082                	ret

0000000000000468 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 468:	48c5                	li	a7,17
 ecall
 46a:	00000073          	ecall
 ret
 46e:	8082                	ret

0000000000000470 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 470:	48c9                	li	a7,18
 ecall
 472:	00000073          	ecall
 ret
 476:	8082                	ret

0000000000000478 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 478:	48a1                	li	a7,8
 ecall
 47a:	00000073          	ecall
 ret
 47e:	8082                	ret

0000000000000480 <link>:
.global link
link:
 li a7, SYS_link
 480:	48cd                	li	a7,19
 ecall
 482:	00000073          	ecall
 ret
 486:	8082                	ret

0000000000000488 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 488:	48d1                	li	a7,20
 ecall
 48a:	00000073          	ecall
 ret
 48e:	8082                	ret

0000000000000490 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 490:	48a5                	li	a7,9
 ecall
 492:	00000073          	ecall
 ret
 496:	8082                	ret

0000000000000498 <dup>:
.global dup
dup:
 li a7, SYS_dup
 498:	48a9                	li	a7,10
 ecall
 49a:	00000073          	ecall
 ret
 49e:	8082                	ret

00000000000004a0 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 4a0:	48ad                	li	a7,11
 ecall
 4a2:	00000073          	ecall
 ret
 4a6:	8082                	ret

00000000000004a8 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 4a8:	48b1                	li	a7,12
 ecall
 4aa:	00000073          	ecall
 ret
 4ae:	8082                	ret

00000000000004b0 <pause>:
.global pause
pause:
 li a7, SYS_pause
 4b0:	48b5                	li	a7,13
 ecall
 4b2:	00000073          	ecall
 ret
 4b6:	8082                	ret

00000000000004b8 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 4b8:	48b9                	li	a7,14
 ecall
 4ba:	00000073          	ecall
 ret
 4be:	8082                	ret

00000000000004c0 <hello>:
.global hello
hello:
 li a7, SYS_hello
 4c0:	48d9                	li	a7,22
 ecall
 4c2:	00000073          	ecall
 ret
 4c6:	8082                	ret

00000000000004c8 <getpid2>:
.global getpid2
getpid2:
 li a7, SYS_getpid2
 4c8:	48dd                	li	a7,23
 ecall
 4ca:	00000073          	ecall
 ret
 4ce:	8082                	ret

00000000000004d0 <getppid>:
.global getppid
getppid:
 li a7, SYS_getppid
 4d0:	48e1                	li	a7,24
 ecall
 4d2:	00000073          	ecall
 ret
 4d6:	8082                	ret

00000000000004d8 <getnumchild>:
.global getnumchild
getnumchild:
 li a7, SYS_getnumchild
 4d8:	48e5                	li	a7,25
 ecall
 4da:	00000073          	ecall
 ret
 4de:	8082                	ret

00000000000004e0 <getsyscount>:
.global getsyscount
getsyscount:
 li a7, SYS_getsyscount
 4e0:	48e9                	li	a7,26
 ecall
 4e2:	00000073          	ecall
 ret
 4e6:	8082                	ret

00000000000004e8 <getchildsyscount>:
.global getchildsyscount
getchildsyscount:
 li a7, SYS_getchildsyscount
 4e8:	48ed                	li	a7,27
 ecall
 4ea:	00000073          	ecall
 ret
 4ee:	8082                	ret

00000000000004f0 <getlevel>:
.global getlevel
getlevel:
 li a7, SYS_getlevel
 4f0:	48f1                	li	a7,28
 ecall
 4f2:	00000073          	ecall
 ret
 4f6:	8082                	ret

00000000000004f8 <getmlfqinfo>:
.global getmlfqinfo
getmlfqinfo:
 li a7, SYS_getmlfqinfo
 4f8:	48f5                	li	a7,29
 ecall
 4fa:	00000073          	ecall
 ret
 4fe:	8082                	ret

0000000000000500 <getvmstats>:
.global getvmstats
getvmstats:
 li a7, SYS_getvmstats
 500:	48f9                	li	a7,30
 ecall
 502:	00000073          	ecall
 ret
 506:	8082                	ret

0000000000000508 <setdisksched>:
.global setdisksched
setdisksched:
 li a7, SYS_setdisksched
 508:	48fd                	li	a7,31
 ecall
 50a:	00000073          	ecall
 ret
 50e:	8082                	ret

0000000000000510 <setfaileddisk>:
.global setfaileddisk
setfaileddisk:
 li a7, SYS_setfaileddisk
 510:	02000893          	li	a7,32
 ecall
 514:	00000073          	ecall
 ret
 518:	8082                	ret

000000000000051a <setraidmode>:
.global setraidmode
setraidmode:
 li a7, SYS_setraidmode
 51a:	02100893          	li	a7,33
 ecall
 51e:	00000073          	ecall
 ret
 522:	8082                	ret

0000000000000524 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 524:	1101                	addi	sp,sp,-32
 526:	ec06                	sd	ra,24(sp)
 528:	e822                	sd	s0,16(sp)
 52a:	1000                	addi	s0,sp,32
 52c:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 530:	4605                	li	a2,1
 532:	fef40593          	addi	a1,s0,-17
 536:	f0bff0ef          	jal	440 <write>
}
 53a:	60e2                	ld	ra,24(sp)
 53c:	6442                	ld	s0,16(sp)
 53e:	6105                	addi	sp,sp,32
 540:	8082                	ret

0000000000000542 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 542:	715d                	addi	sp,sp,-80
 544:	e486                	sd	ra,72(sp)
 546:	e0a2                	sd	s0,64(sp)
 548:	f84a                	sd	s2,48(sp)
 54a:	0880                	addi	s0,sp,80
 54c:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if(sgn && xx < 0){
 54e:	c299                	beqz	a3,554 <printint+0x12>
 550:	0805c363          	bltz	a1,5d6 <printint+0x94>
  neg = 0;
 554:	4881                	li	a7,0
 556:	fb840693          	addi	a3,s0,-72
    x = -xx;
  } else {
    x = xx;
  }

  i = 0;
 55a:	4781                	li	a5,0
  do{
    buf[i++] = digits[x % base];
 55c:	00000517          	auipc	a0,0x0
 560:	61c50513          	addi	a0,a0,1564 # b78 <digits>
 564:	883e                	mv	a6,a5
 566:	2785                	addiw	a5,a5,1
 568:	02c5f733          	remu	a4,a1,a2
 56c:	972a                	add	a4,a4,a0
 56e:	00074703          	lbu	a4,0(a4)
 572:	00e68023          	sb	a4,0(a3)
  }while((x /= base) != 0);
 576:	872e                	mv	a4,a1
 578:	02c5d5b3          	divu	a1,a1,a2
 57c:	0685                	addi	a3,a3,1
 57e:	fec773e3          	bgeu	a4,a2,564 <printint+0x22>
  if(neg)
 582:	00088b63          	beqz	a7,598 <printint+0x56>
    buf[i++] = '-';
 586:	fd078793          	addi	a5,a5,-48
 58a:	97a2                	add	a5,a5,s0
 58c:	02d00713          	li	a4,45
 590:	fee78423          	sb	a4,-24(a5)
 594:	0028079b          	addiw	a5,a6,2

  while(--i >= 0)
 598:	02f05a63          	blez	a5,5cc <printint+0x8a>
 59c:	fc26                	sd	s1,56(sp)
 59e:	f44e                	sd	s3,40(sp)
 5a0:	fb840713          	addi	a4,s0,-72
 5a4:	00f704b3          	add	s1,a4,a5
 5a8:	fff70993          	addi	s3,a4,-1
 5ac:	99be                	add	s3,s3,a5
 5ae:	37fd                	addiw	a5,a5,-1
 5b0:	1782                	slli	a5,a5,0x20
 5b2:	9381                	srli	a5,a5,0x20
 5b4:	40f989b3          	sub	s3,s3,a5
    putc(fd, buf[i]);
 5b8:	fff4c583          	lbu	a1,-1(s1)
 5bc:	854a                	mv	a0,s2
 5be:	f67ff0ef          	jal	524 <putc>
  while(--i >= 0)
 5c2:	14fd                	addi	s1,s1,-1
 5c4:	ff349ae3          	bne	s1,s3,5b8 <printint+0x76>
 5c8:	74e2                	ld	s1,56(sp)
 5ca:	79a2                	ld	s3,40(sp)
}
 5cc:	60a6                	ld	ra,72(sp)
 5ce:	6406                	ld	s0,64(sp)
 5d0:	7942                	ld	s2,48(sp)
 5d2:	6161                	addi	sp,sp,80
 5d4:	8082                	ret
    x = -xx;
 5d6:	40b005b3          	neg	a1,a1
    neg = 1;
 5da:	4885                	li	a7,1
    x = -xx;
 5dc:	bfad                	j	556 <printint+0x14>

00000000000005de <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 5de:	711d                	addi	sp,sp,-96
 5e0:	ec86                	sd	ra,88(sp)
 5e2:	e8a2                	sd	s0,80(sp)
 5e4:	e0ca                	sd	s2,64(sp)
 5e6:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
 5e8:	0005c903          	lbu	s2,0(a1)
 5ec:	28090663          	beqz	s2,878 <vprintf+0x29a>
 5f0:	e4a6                	sd	s1,72(sp)
 5f2:	fc4e                	sd	s3,56(sp)
 5f4:	f852                	sd	s4,48(sp)
 5f6:	f456                	sd	s5,40(sp)
 5f8:	f05a                	sd	s6,32(sp)
 5fa:	ec5e                	sd	s7,24(sp)
 5fc:	e862                	sd	s8,16(sp)
 5fe:	e466                	sd	s9,8(sp)
 600:	8b2a                	mv	s6,a0
 602:	8a2e                	mv	s4,a1
 604:	8bb2                	mv	s7,a2
  state = 0;
 606:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
 608:	4481                	li	s1,0
 60a:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
 60c:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
 610:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
 614:	06c00c93          	li	s9,108
 618:	a005                	j	638 <vprintf+0x5a>
        putc(fd, c0);
 61a:	85ca                	mv	a1,s2
 61c:	855a                	mv	a0,s6
 61e:	f07ff0ef          	jal	524 <putc>
 622:	a019                	j	628 <vprintf+0x4a>
    } else if(state == '%'){
 624:	03598263          	beq	s3,s5,648 <vprintf+0x6a>
  for(i = 0; fmt[i]; i++){
 628:	2485                	addiw	s1,s1,1
 62a:	8726                	mv	a4,s1
 62c:	009a07b3          	add	a5,s4,s1
 630:	0007c903          	lbu	s2,0(a5)
 634:	22090a63          	beqz	s2,868 <vprintf+0x28a>
    c0 = fmt[i] & 0xff;
 638:	0009079b          	sext.w	a5,s2
    if(state == 0){
 63c:	fe0994e3          	bnez	s3,624 <vprintf+0x46>
      if(c0 == '%'){
 640:	fd579de3          	bne	a5,s5,61a <vprintf+0x3c>
        state = '%';
 644:	89be                	mv	s3,a5
 646:	b7cd                	j	628 <vprintf+0x4a>
      if(c0) c1 = fmt[i+1] & 0xff;
 648:	00ea06b3          	add	a3,s4,a4
 64c:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
 650:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
 652:	c681                	beqz	a3,65a <vprintf+0x7c>
 654:	9752                	add	a4,a4,s4
 656:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
 65a:	05878363          	beq	a5,s8,6a0 <vprintf+0xc2>
      } else if(c0 == 'l' && c1 == 'd'){
 65e:	05978d63          	beq	a5,s9,6b8 <vprintf+0xda>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
 662:	07500713          	li	a4,117
 666:	0ee78763          	beq	a5,a4,754 <vprintf+0x176>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
 66a:	07800713          	li	a4,120
 66e:	12e78963          	beq	a5,a4,7a0 <vprintf+0x1c2>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
 672:	07000713          	li	a4,112
 676:	14e78e63          	beq	a5,a4,7d2 <vprintf+0x1f4>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 'c'){
 67a:	06300713          	li	a4,99
 67e:	18e78e63          	beq	a5,a4,81a <vprintf+0x23c>
        putc(fd, va_arg(ap, uint32));
      } else if(c0 == 's'){
 682:	07300713          	li	a4,115
 686:	1ae78463          	beq	a5,a4,82e <vprintf+0x250>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
 68a:	02500713          	li	a4,37
 68e:	04e79563          	bne	a5,a4,6d8 <vprintf+0xfa>
        putc(fd, '%');
 692:	02500593          	li	a1,37
 696:	855a                	mv	a0,s6
 698:	e8dff0ef          	jal	524 <putc>
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 69c:	4981                	li	s3,0
 69e:	b769                	j	628 <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 10, 1);
 6a0:	008b8913          	addi	s2,s7,8
 6a4:	4685                	li	a3,1
 6a6:	4629                	li	a2,10
 6a8:	000ba583          	lw	a1,0(s7)
 6ac:	855a                	mv	a0,s6
 6ae:	e95ff0ef          	jal	542 <printint>
 6b2:	8bca                	mv	s7,s2
      state = 0;
 6b4:	4981                	li	s3,0
 6b6:	bf8d                	j	628 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'd'){
 6b8:	06400793          	li	a5,100
 6bc:	02f68963          	beq	a3,a5,6ee <vprintf+0x110>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 6c0:	06c00793          	li	a5,108
 6c4:	04f68263          	beq	a3,a5,708 <vprintf+0x12a>
      } else if(c0 == 'l' && c1 == 'u'){
 6c8:	07500793          	li	a5,117
 6cc:	0af68063          	beq	a3,a5,76c <vprintf+0x18e>
      } else if(c0 == 'l' && c1 == 'x'){
 6d0:	07800793          	li	a5,120
 6d4:	0ef68263          	beq	a3,a5,7b8 <vprintf+0x1da>
        putc(fd, '%');
 6d8:	02500593          	li	a1,37
 6dc:	855a                	mv	a0,s6
 6de:	e47ff0ef          	jal	524 <putc>
        putc(fd, c0);
 6e2:	85ca                	mv	a1,s2
 6e4:	855a                	mv	a0,s6
 6e6:	e3fff0ef          	jal	524 <putc>
      state = 0;
 6ea:	4981                	li	s3,0
 6ec:	bf35                	j	628 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 6ee:	008b8913          	addi	s2,s7,8
 6f2:	4685                	li	a3,1
 6f4:	4629                	li	a2,10
 6f6:	000bb583          	ld	a1,0(s7)
 6fa:	855a                	mv	a0,s6
 6fc:	e47ff0ef          	jal	542 <printint>
        i += 1;
 700:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 702:	8bca                	mv	s7,s2
      state = 0;
 704:	4981                	li	s3,0
        i += 1;
 706:	b70d                	j	628 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 708:	06400793          	li	a5,100
 70c:	02f60763          	beq	a2,a5,73a <vprintf+0x15c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
 710:	07500793          	li	a5,117
 714:	06f60963          	beq	a2,a5,786 <vprintf+0x1a8>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
 718:	07800793          	li	a5,120
 71c:	faf61ee3          	bne	a2,a5,6d8 <vprintf+0xfa>
        printint(fd, va_arg(ap, uint64), 16, 0);
 720:	008b8913          	addi	s2,s7,8
 724:	4681                	li	a3,0
 726:	4641                	li	a2,16
 728:	000bb583          	ld	a1,0(s7)
 72c:	855a                	mv	a0,s6
 72e:	e15ff0ef          	jal	542 <printint>
        i += 2;
 732:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 734:	8bca                	mv	s7,s2
      state = 0;
 736:	4981                	li	s3,0
        i += 2;
 738:	bdc5                	j	628 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 73a:	008b8913          	addi	s2,s7,8
 73e:	4685                	li	a3,1
 740:	4629                	li	a2,10
 742:	000bb583          	ld	a1,0(s7)
 746:	855a                	mv	a0,s6
 748:	dfbff0ef          	jal	542 <printint>
        i += 2;
 74c:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 74e:	8bca                	mv	s7,s2
      state = 0;
 750:	4981                	li	s3,0
        i += 2;
 752:	bdd9                	j	628 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 10, 0);
 754:	008b8913          	addi	s2,s7,8
 758:	4681                	li	a3,0
 75a:	4629                	li	a2,10
 75c:	000be583          	lwu	a1,0(s7)
 760:	855a                	mv	a0,s6
 762:	de1ff0ef          	jal	542 <printint>
 766:	8bca                	mv	s7,s2
      state = 0;
 768:	4981                	li	s3,0
 76a:	bd7d                	j	628 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 76c:	008b8913          	addi	s2,s7,8
 770:	4681                	li	a3,0
 772:	4629                	li	a2,10
 774:	000bb583          	ld	a1,0(s7)
 778:	855a                	mv	a0,s6
 77a:	dc9ff0ef          	jal	542 <printint>
        i += 1;
 77e:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 780:	8bca                	mv	s7,s2
      state = 0;
 782:	4981                	li	s3,0
        i += 1;
 784:	b555                	j	628 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 786:	008b8913          	addi	s2,s7,8
 78a:	4681                	li	a3,0
 78c:	4629                	li	a2,10
 78e:	000bb583          	ld	a1,0(s7)
 792:	855a                	mv	a0,s6
 794:	dafff0ef          	jal	542 <printint>
        i += 2;
 798:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 79a:	8bca                	mv	s7,s2
      state = 0;
 79c:	4981                	li	s3,0
        i += 2;
 79e:	b569                	j	628 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 16, 0);
 7a0:	008b8913          	addi	s2,s7,8
 7a4:	4681                	li	a3,0
 7a6:	4641                	li	a2,16
 7a8:	000be583          	lwu	a1,0(s7)
 7ac:	855a                	mv	a0,s6
 7ae:	d95ff0ef          	jal	542 <printint>
 7b2:	8bca                	mv	s7,s2
      state = 0;
 7b4:	4981                	li	s3,0
 7b6:	bd8d                	j	628 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 16, 0);
 7b8:	008b8913          	addi	s2,s7,8
 7bc:	4681                	li	a3,0
 7be:	4641                	li	a2,16
 7c0:	000bb583          	ld	a1,0(s7)
 7c4:	855a                	mv	a0,s6
 7c6:	d7dff0ef          	jal	542 <printint>
        i += 1;
 7ca:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 7cc:	8bca                	mv	s7,s2
      state = 0;
 7ce:	4981                	li	s3,0
        i += 1;
 7d0:	bda1                	j	628 <vprintf+0x4a>
 7d2:	e06a                	sd	s10,0(sp)
        printptr(fd, va_arg(ap, uint64));
 7d4:	008b8d13          	addi	s10,s7,8
 7d8:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 7dc:	03000593          	li	a1,48
 7e0:	855a                	mv	a0,s6
 7e2:	d43ff0ef          	jal	524 <putc>
  putc(fd, 'x');
 7e6:	07800593          	li	a1,120
 7ea:	855a                	mv	a0,s6
 7ec:	d39ff0ef          	jal	524 <putc>
 7f0:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 7f2:	00000b97          	auipc	s7,0x0
 7f6:	386b8b93          	addi	s7,s7,902 # b78 <digits>
 7fa:	03c9d793          	srli	a5,s3,0x3c
 7fe:	97de                	add	a5,a5,s7
 800:	0007c583          	lbu	a1,0(a5)
 804:	855a                	mv	a0,s6
 806:	d1fff0ef          	jal	524 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 80a:	0992                	slli	s3,s3,0x4
 80c:	397d                	addiw	s2,s2,-1
 80e:	fe0916e3          	bnez	s2,7fa <vprintf+0x21c>
        printptr(fd, va_arg(ap, uint64));
 812:	8bea                	mv	s7,s10
      state = 0;
 814:	4981                	li	s3,0
 816:	6d02                	ld	s10,0(sp)
 818:	bd01                	j	628 <vprintf+0x4a>
        putc(fd, va_arg(ap, uint32));
 81a:	008b8913          	addi	s2,s7,8
 81e:	000bc583          	lbu	a1,0(s7)
 822:	855a                	mv	a0,s6
 824:	d01ff0ef          	jal	524 <putc>
 828:	8bca                	mv	s7,s2
      state = 0;
 82a:	4981                	li	s3,0
 82c:	bbf5                	j	628 <vprintf+0x4a>
        if((s = va_arg(ap, char*)) == 0)
 82e:	008b8993          	addi	s3,s7,8
 832:	000bb903          	ld	s2,0(s7)
 836:	00090f63          	beqz	s2,854 <vprintf+0x276>
        for(; *s; s++)
 83a:	00094583          	lbu	a1,0(s2)
 83e:	c195                	beqz	a1,862 <vprintf+0x284>
          putc(fd, *s);
 840:	855a                	mv	a0,s6
 842:	ce3ff0ef          	jal	524 <putc>
        for(; *s; s++)
 846:	0905                	addi	s2,s2,1
 848:	00094583          	lbu	a1,0(s2)
 84c:	f9f5                	bnez	a1,840 <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
 84e:	8bce                	mv	s7,s3
      state = 0;
 850:	4981                	li	s3,0
 852:	bbd9                	j	628 <vprintf+0x4a>
          s = "(null)";
 854:	00000917          	auipc	s2,0x0
 858:	31c90913          	addi	s2,s2,796 # b70 <malloc+0x210>
        for(; *s; s++)
 85c:	02800593          	li	a1,40
 860:	b7c5                	j	840 <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
 862:	8bce                	mv	s7,s3
      state = 0;
 864:	4981                	li	s3,0
 866:	b3c9                	j	628 <vprintf+0x4a>
 868:	64a6                	ld	s1,72(sp)
 86a:	79e2                	ld	s3,56(sp)
 86c:	7a42                	ld	s4,48(sp)
 86e:	7aa2                	ld	s5,40(sp)
 870:	7b02                	ld	s6,32(sp)
 872:	6be2                	ld	s7,24(sp)
 874:	6c42                	ld	s8,16(sp)
 876:	6ca2                	ld	s9,8(sp)
    }
  }
}
 878:	60e6                	ld	ra,88(sp)
 87a:	6446                	ld	s0,80(sp)
 87c:	6906                	ld	s2,64(sp)
 87e:	6125                	addi	sp,sp,96
 880:	8082                	ret

0000000000000882 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 882:	715d                	addi	sp,sp,-80
 884:	ec06                	sd	ra,24(sp)
 886:	e822                	sd	s0,16(sp)
 888:	1000                	addi	s0,sp,32
 88a:	e010                	sd	a2,0(s0)
 88c:	e414                	sd	a3,8(s0)
 88e:	e818                	sd	a4,16(s0)
 890:	ec1c                	sd	a5,24(s0)
 892:	03043023          	sd	a6,32(s0)
 896:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 89a:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 89e:	8622                	mv	a2,s0
 8a0:	d3fff0ef          	jal	5de <vprintf>
}
 8a4:	60e2                	ld	ra,24(sp)
 8a6:	6442                	ld	s0,16(sp)
 8a8:	6161                	addi	sp,sp,80
 8aa:	8082                	ret

00000000000008ac <printf>:

void
printf(const char *fmt, ...)
{
 8ac:	711d                	addi	sp,sp,-96
 8ae:	ec06                	sd	ra,24(sp)
 8b0:	e822                	sd	s0,16(sp)
 8b2:	1000                	addi	s0,sp,32
 8b4:	e40c                	sd	a1,8(s0)
 8b6:	e810                	sd	a2,16(s0)
 8b8:	ec14                	sd	a3,24(s0)
 8ba:	f018                	sd	a4,32(s0)
 8bc:	f41c                	sd	a5,40(s0)
 8be:	03043823          	sd	a6,48(s0)
 8c2:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 8c6:	00840613          	addi	a2,s0,8
 8ca:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 8ce:	85aa                	mv	a1,a0
 8d0:	4505                	li	a0,1
 8d2:	d0dff0ef          	jal	5de <vprintf>
}
 8d6:	60e2                	ld	ra,24(sp)
 8d8:	6442                	ld	s0,16(sp)
 8da:	6125                	addi	sp,sp,96
 8dc:	8082                	ret

00000000000008de <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 8de:	1141                	addi	sp,sp,-16
 8e0:	e422                	sd	s0,8(sp)
 8e2:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
 8e4:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 8e8:	00000797          	auipc	a5,0x0
 8ec:	7187b783          	ld	a5,1816(a5) # 1000 <freep>
 8f0:	a02d                	j	91a <free+0x3c>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
 8f2:	4618                	lw	a4,8(a2)
 8f4:	9f2d                	addw	a4,a4,a1
 8f6:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 8fa:	6398                	ld	a4,0(a5)
 8fc:	6310                	ld	a2,0(a4)
 8fe:	a83d                	j	93c <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
 900:	ff852703          	lw	a4,-8(a0)
 904:	9f31                	addw	a4,a4,a2
 906:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 908:	ff053683          	ld	a3,-16(a0)
 90c:	a091                	j	950 <free+0x72>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 90e:	6398                	ld	a4,0(a5)
 910:	00e7e463          	bltu	a5,a4,918 <free+0x3a>
 914:	00e6ea63          	bltu	a3,a4,928 <free+0x4a>
{
 918:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 91a:	fed7fae3          	bgeu	a5,a3,90e <free+0x30>
 91e:	6398                	ld	a4,0(a5)
 920:	00e6e463          	bltu	a3,a4,928 <free+0x4a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 924:	fee7eae3          	bltu	a5,a4,918 <free+0x3a>
  if(bp + bp->s.size == p->s.ptr){
 928:	ff852583          	lw	a1,-8(a0)
 92c:	6390                	ld	a2,0(a5)
 92e:	02059813          	slli	a6,a1,0x20
 932:	01c85713          	srli	a4,a6,0x1c
 936:	9736                	add	a4,a4,a3
 938:	fae60de3          	beq	a2,a4,8f2 <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
 93c:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
 940:	4790                	lw	a2,8(a5)
 942:	02061593          	slli	a1,a2,0x20
 946:	01c5d713          	srli	a4,a1,0x1c
 94a:	973e                	add	a4,a4,a5
 94c:	fae68ae3          	beq	a3,a4,900 <free+0x22>
    p->s.ptr = bp->s.ptr;
 950:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 952:	00000717          	auipc	a4,0x0
 956:	6af73723          	sd	a5,1710(a4) # 1000 <freep>
}
 95a:	6422                	ld	s0,8(sp)
 95c:	0141                	addi	sp,sp,16
 95e:	8082                	ret

0000000000000960 <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 960:	7139                	addi	sp,sp,-64
 962:	fc06                	sd	ra,56(sp)
 964:	f822                	sd	s0,48(sp)
 966:	f426                	sd	s1,40(sp)
 968:	ec4e                	sd	s3,24(sp)
 96a:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 96c:	02051493          	slli	s1,a0,0x20
 970:	9081                	srli	s1,s1,0x20
 972:	04bd                	addi	s1,s1,15
 974:	8091                	srli	s1,s1,0x4
 976:	0014899b          	addiw	s3,s1,1
 97a:	0485                	addi	s1,s1,1
  if((prevp = freep) == 0){
 97c:	00000517          	auipc	a0,0x0
 980:	68453503          	ld	a0,1668(a0) # 1000 <freep>
 984:	c915                	beqz	a0,9b8 <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 986:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 988:	4798                	lw	a4,8(a5)
 98a:	08977a63          	bgeu	a4,s1,a1e <malloc+0xbe>
 98e:	f04a                	sd	s2,32(sp)
 990:	e852                	sd	s4,16(sp)
 992:	e456                	sd	s5,8(sp)
 994:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
 996:	8a4e                	mv	s4,s3
 998:	0009871b          	sext.w	a4,s3
 99c:	6685                	lui	a3,0x1
 99e:	00d77363          	bgeu	a4,a3,9a4 <malloc+0x44>
 9a2:	6a05                	lui	s4,0x1
 9a4:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 9a8:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 9ac:	00000917          	auipc	s2,0x0
 9b0:	65490913          	addi	s2,s2,1620 # 1000 <freep>
  if(p == SBRK_ERROR)
 9b4:	5afd                	li	s5,-1
 9b6:	a081                	j	9f6 <malloc+0x96>
 9b8:	f04a                	sd	s2,32(sp)
 9ba:	e852                	sd	s4,16(sp)
 9bc:	e456                	sd	s5,8(sp)
 9be:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 9c0:	00000797          	auipc	a5,0x0
 9c4:	65078793          	addi	a5,a5,1616 # 1010 <base>
 9c8:	00000717          	auipc	a4,0x0
 9cc:	62f73c23          	sd	a5,1592(a4) # 1000 <freep>
 9d0:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 9d2:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
 9d6:	b7c1                	j	996 <malloc+0x36>
        prevp->s.ptr = p->s.ptr;
 9d8:	6398                	ld	a4,0(a5)
 9da:	e118                	sd	a4,0(a0)
 9dc:	a8a9                	j	a36 <malloc+0xd6>
  hp->s.size = nu;
 9de:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
 9e2:	0541                	addi	a0,a0,16
 9e4:	efbff0ef          	jal	8de <free>
  return freep;
 9e8:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
 9ec:	c12d                	beqz	a0,a4e <malloc+0xee>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 9ee:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 9f0:	4798                	lw	a4,8(a5)
 9f2:	02977263          	bgeu	a4,s1,a16 <malloc+0xb6>
    if(p == freep)
 9f6:	00093703          	ld	a4,0(s2)
 9fa:	853e                	mv	a0,a5
 9fc:	fef719e3          	bne	a4,a5,9ee <malloc+0x8e>
  p = sbrk(nu * sizeof(Header));
 a00:	8552                	mv	a0,s4
 a02:	9ebff0ef          	jal	3ec <sbrk>
  if(p == SBRK_ERROR)
 a06:	fd551ce3          	bne	a0,s5,9de <malloc+0x7e>
        return 0;
 a0a:	4501                	li	a0,0
 a0c:	7902                	ld	s2,32(sp)
 a0e:	6a42                	ld	s4,16(sp)
 a10:	6aa2                	ld	s5,8(sp)
 a12:	6b02                	ld	s6,0(sp)
 a14:	a03d                	j	a42 <malloc+0xe2>
 a16:	7902                	ld	s2,32(sp)
 a18:	6a42                	ld	s4,16(sp)
 a1a:	6aa2                	ld	s5,8(sp)
 a1c:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
 a1e:	fae48de3          	beq	s1,a4,9d8 <malloc+0x78>
        p->s.size -= nunits;
 a22:	4137073b          	subw	a4,a4,s3
 a26:	c798                	sw	a4,8(a5)
        p += p->s.size;
 a28:	02071693          	slli	a3,a4,0x20
 a2c:	01c6d713          	srli	a4,a3,0x1c
 a30:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 a32:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 a36:	00000717          	auipc	a4,0x0
 a3a:	5ca73523          	sd	a0,1482(a4) # 1000 <freep>
      return (void*)(p + 1);
 a3e:	01078513          	addi	a0,a5,16
  }
}
 a42:	70e2                	ld	ra,56(sp)
 a44:	7442                	ld	s0,48(sp)
 a46:	74a2                	ld	s1,40(sp)
 a48:	69e2                	ld	s3,24(sp)
 a4a:	6121                	addi	sp,sp,64
 a4c:	8082                	ret
 a4e:	7902                	ld	s2,32(sp)
 a50:	6a42                	ld	s4,16(sp)
 a52:	6aa2                	ld	s5,8(sp)
 a54:	6b02                	ld	s6,0(sp)
 a56:	b7f5                	j	a42 <malloc+0xe2>
