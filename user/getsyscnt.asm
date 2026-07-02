
user/_getsyscnt:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <main>:
#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

int main(void){
   0:	7179                	addi	sp,sp,-48
   2:	f406                	sd	ra,40(sp)
   4:	f022                	sd	s0,32(sp)
   6:	ec26                	sd	s1,24(sp)
   8:	e84a                	sd	s2,16(sp)
   a:	1800                	addi	s0,sp,48
  int before=getsyscount();  // initial count 
   c:	47e000ef          	jal	48a <getsyscount>
  10:	84aa                	mv	s1,a0

  
  getpid();        // +1
  12:	438000ef          	jal	44a <getpid>
  getppid();       // +1
  16:	464000ef          	jal	47a <getppid>
  getnumchild();   // +1
  1a:	468000ef          	jal	482 <getnumchild>
  getsyscount();   // +1
  1e:	46c000ef          	jal	48a <getsyscount>

  int mid =getsyscount(); // +1
  22:	468000ef          	jal	48a <getsyscount>

  if(mid-before !=5){
  26:	4095073b          	subw	a4,a0,s1
  2a:	4795                	li	a5,5
  2c:	04f71163          	bne	a4,a5,6e <main+0x6e>
    printf("FAIL Count did not increase after syscalls (before=%d mid=%d)\n",before,mid); // more than 1
  }
  mid=getsyscount(); //+1
  30:	45a000ef          	jal	48a <getsyscount>
  34:	892a                	mv	s2,a0

  if(mid - before !=6){
  36:	409505bb          	subw	a1,a0,s1
  3a:	4799                	li	a5,6
  3c:	04f59263          	bne	a1,a5,80 <main+0x80>
    printf("FAIL Count increased too little: diff=%d expected>=4\n", mid-before);
  }

  // using fork
  int f = fork();
  40:	382000ef          	jal	3c2 <fork>

  if(f <0){
  44:	04054563          	bltz	a0,8e <main+0x8e>
    printf("FAIL fork failed\n");
    exit(1);
  }

  if(f ==0){
  48:	e52d                	bnez	a0,b2 <main+0xb2>
    // CHILD counter
    int c1 =getsyscount();
  4a:	440000ef          	jal	48a <getsyscount>
  4e:	84aa                	mv	s1,a0

    // Child making  some syscalls
    getpid();
  50:	3fa000ef          	jal	44a <getpid>
    getpid();
  54:	3f6000ef          	jal	44a <getpid>
    getppid();
  58:	422000ef          	jal	47a <getppid>
    getsyscount();
  5c:	42e000ef          	jal	48a <getsyscount>

    int c2 =getsyscount();
  60:	42a000ef          	jal	48a <getsyscount>

    if(c2 <=c1){
  64:	02a4de63          	bge	s1,a0,a0 <main+0xa0>
      printf("FAIL child counter did not increase (c1=%d c2=%d)\n",c1,c2);
    }

    exit(0);
  68:	4501                	li	a0,0
  6a:	360000ef          	jal	3ca <exit>
    printf("FAIL Count did not increase after syscalls (before=%d mid=%d)\n",before,mid); // more than 1
  6e:	862a                	mv	a2,a0
  70:	85a6                	mv	a1,s1
  72:	00001517          	auipc	a0,0x1
  76:	99e50513          	addi	a0,a0,-1634 # a10 <malloc+0x106>
  7a:	7dc000ef          	jal	856 <printf>
  7e:	bf4d                	j	30 <main+0x30>
    printf("FAIL Count increased too little: diff=%d expected>=4\n", mid-before);
  80:	00001517          	auipc	a0,0x1
  84:	9d850513          	addi	a0,a0,-1576 # a58 <malloc+0x14e>
  88:	7ce000ef          	jal	856 <printf>
  8c:	bf55                	j	40 <main+0x40>
    printf("FAIL fork failed\n");
  8e:	00001517          	auipc	a0,0x1
  92:	a0250513          	addi	a0,a0,-1534 # a90 <malloc+0x186>
  96:	7c0000ef          	jal	856 <printf>
    exit(1);
  9a:	4505                	li	a0,1
  9c:	32e000ef          	jal	3ca <exit>
      printf("FAIL child counter did not increase (c1=%d c2=%d)\n",c1,c2);
  a0:	862a                	mv	a2,a0
  a2:	85a6                	mv	a1,s1
  a4:	00001517          	auipc	a0,0x1
  a8:	a0450513          	addi	a0,a0,-1532 # aa8 <malloc+0x19e>
  ac:	7aa000ef          	jal	856 <printf>
  b0:	bf65                	j	68 <main+0x68>
  }

  // PARENT
  wait(0);      // +1
  b2:	4501                	li	a0,0
  b4:	31e000ef          	jal	3d2 <wait>

  int after_wait=getsyscount();  // +1
  b8:	3d2000ef          	jal	48a <getsyscount>
  bc:	84aa                	mv	s1,a0

  if(after_wait <=mid){
  be:	02a95a63          	bge	s2,a0,f2 <main+0xf2>
    printf("FAIL Parent counter did not grow after fork/wait (mid=%d now=%d)\n",mid,after_wait);
  }

 
  int pid2 =fork();
  c2:	300000ef          	jal	3c2 <fork>
  if(pid2 ==0){
  c6:	ed1d                	bnez	a0,104 <main+0x104>
    char *argv[] ={"echo",0};
  c8:	00001517          	auipc	a0,0x1
  cc:	a6050513          	addi	a0,a0,-1440 # b28 <malloc+0x21e>
  d0:	fca43823          	sd	a0,-48(s0)
  d4:	fc043c23          	sd	zero,-40(s0)
    exec("echo",argv);
  d8:	fd040593          	addi	a1,s0,-48
  dc:	326000ef          	jal	402 <exec>

    // exec failed if execution continues
    printf("FAIL exec failed\n");
  e0:	00001517          	auipc	a0,0x1
  e4:	a5050513          	addi	a0,a0,-1456 # b30 <malloc+0x226>
  e8:	76e000ef          	jal	856 <printf>
    exit(1);
  ec:	4505                	li	a0,1
  ee:	2dc000ef          	jal	3ca <exit>
    printf("FAIL Parent counter did not grow after fork/wait (mid=%d now=%d)\n",mid,after_wait);
  f2:	862a                	mv	a2,a0
  f4:	85ca                	mv	a1,s2
  f6:	00001517          	auipc	a0,0x1
  fa:	9ea50513          	addi	a0,a0,-1558 # ae0 <malloc+0x1d6>
  fe:	758000ef          	jal	856 <printf>
 102:	b7c1                	j	c2 <main+0xc2>
  }

  wait(0);   // +1
 104:	4501                	li	a0,0
 106:	2cc000ef          	jal	3d2 <wait>

  int final_count =getsyscount();  // +1
 10a:	380000ef          	jal	48a <getsyscount>

  if(final_count <=after_wait){
 10e:	00a4db63          	bge	s1,a0,124 <main+0x124>
    printf("FAIL Parent final count not increasing (prev=%d final=%d)\n",
           after_wait,final_count);
  }

  printf("PASS getsyscount() full tests completed\n");
 112:	00001517          	auipc	a0,0x1
 116:	a7650513          	addi	a0,a0,-1418 # b88 <malloc+0x27e>
 11a:	73c000ef          	jal	856 <printf>
  exit(0);
 11e:	4501                	li	a0,0
 120:	2aa000ef          	jal	3ca <exit>
    printf("FAIL Parent final count not increasing (prev=%d final=%d)\n",
 124:	862a                	mv	a2,a0
 126:	85a6                	mv	a1,s1
 128:	00001517          	auipc	a0,0x1
 12c:	a2050513          	addi	a0,a0,-1504 # b48 <malloc+0x23e>
 130:	726000ef          	jal	856 <printf>
 134:	bff9                	j	112 <main+0x112>

0000000000000136 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 136:	1141                	addi	sp,sp,-16
 138:	e406                	sd	ra,8(sp)
 13a:	e022                	sd	s0,0(sp)
 13c:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 13e:	ec3ff0ef          	jal	0 <main>
  exit(r);
 142:	288000ef          	jal	3ca <exit>

0000000000000146 <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
 146:	1141                	addi	sp,sp,-16
 148:	e422                	sd	s0,8(sp)
 14a:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
 14c:	87aa                	mv	a5,a0
 14e:	0585                	addi	a1,a1,1
 150:	0785                	addi	a5,a5,1
 152:	fff5c703          	lbu	a4,-1(a1)
 156:	fee78fa3          	sb	a4,-1(a5)
 15a:	fb75                	bnez	a4,14e <strcpy+0x8>
    ;
  return os;
}
 15c:	6422                	ld	s0,8(sp)
 15e:	0141                	addi	sp,sp,16
 160:	8082                	ret

0000000000000162 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 162:	1141                	addi	sp,sp,-16
 164:	e422                	sd	s0,8(sp)
 166:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
 168:	00054783          	lbu	a5,0(a0)
 16c:	cb91                	beqz	a5,180 <strcmp+0x1e>
 16e:	0005c703          	lbu	a4,0(a1)
 172:	00f71763          	bne	a4,a5,180 <strcmp+0x1e>
    p++, q++;
 176:	0505                	addi	a0,a0,1
 178:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
 17a:	00054783          	lbu	a5,0(a0)
 17e:	fbe5                	bnez	a5,16e <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
 180:	0005c503          	lbu	a0,0(a1)
}
 184:	40a7853b          	subw	a0,a5,a0
 188:	6422                	ld	s0,8(sp)
 18a:	0141                	addi	sp,sp,16
 18c:	8082                	ret

000000000000018e <strlen>:

uint
strlen(const char *s)
{
 18e:	1141                	addi	sp,sp,-16
 190:	e422                	sd	s0,8(sp)
 192:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
 194:	00054783          	lbu	a5,0(a0)
 198:	cf91                	beqz	a5,1b4 <strlen+0x26>
 19a:	0505                	addi	a0,a0,1
 19c:	87aa                	mv	a5,a0
 19e:	86be                	mv	a3,a5
 1a0:	0785                	addi	a5,a5,1
 1a2:	fff7c703          	lbu	a4,-1(a5)
 1a6:	ff65                	bnez	a4,19e <strlen+0x10>
 1a8:	40a6853b          	subw	a0,a3,a0
 1ac:	2505                	addiw	a0,a0,1
    ;
  return n;
}
 1ae:	6422                	ld	s0,8(sp)
 1b0:	0141                	addi	sp,sp,16
 1b2:	8082                	ret
  for(n = 0; s[n]; n++)
 1b4:	4501                	li	a0,0
 1b6:	bfe5                	j	1ae <strlen+0x20>

00000000000001b8 <memset>:

void*
memset(void *dst, int c, uint n)
{
 1b8:	1141                	addi	sp,sp,-16
 1ba:	e422                	sd	s0,8(sp)
 1bc:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
 1be:	ca19                	beqz	a2,1d4 <memset+0x1c>
 1c0:	87aa                	mv	a5,a0
 1c2:	1602                	slli	a2,a2,0x20
 1c4:	9201                	srli	a2,a2,0x20
 1c6:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 1ca:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
 1ce:	0785                	addi	a5,a5,1
 1d0:	fee79de3          	bne	a5,a4,1ca <memset+0x12>
  }
  return dst;
}
 1d4:	6422                	ld	s0,8(sp)
 1d6:	0141                	addi	sp,sp,16
 1d8:	8082                	ret

00000000000001da <strchr>:

char*
strchr(const char *s, char c)
{
 1da:	1141                	addi	sp,sp,-16
 1dc:	e422                	sd	s0,8(sp)
 1de:	0800                	addi	s0,sp,16
  for(; *s; s++)
 1e0:	00054783          	lbu	a5,0(a0)
 1e4:	cb99                	beqz	a5,1fa <strchr+0x20>
    if(*s == c)
 1e6:	00f58763          	beq	a1,a5,1f4 <strchr+0x1a>
  for(; *s; s++)
 1ea:	0505                	addi	a0,a0,1
 1ec:	00054783          	lbu	a5,0(a0)
 1f0:	fbfd                	bnez	a5,1e6 <strchr+0xc>
      return (char*)s;
  return 0;
 1f2:	4501                	li	a0,0
}
 1f4:	6422                	ld	s0,8(sp)
 1f6:	0141                	addi	sp,sp,16
 1f8:	8082                	ret
  return 0;
 1fa:	4501                	li	a0,0
 1fc:	bfe5                	j	1f4 <strchr+0x1a>

00000000000001fe <gets>:

char*
gets(char *buf, int max)
{
 1fe:	711d                	addi	sp,sp,-96
 200:	ec86                	sd	ra,88(sp)
 202:	e8a2                	sd	s0,80(sp)
 204:	e4a6                	sd	s1,72(sp)
 206:	e0ca                	sd	s2,64(sp)
 208:	fc4e                	sd	s3,56(sp)
 20a:	f852                	sd	s4,48(sp)
 20c:	f456                	sd	s5,40(sp)
 20e:	f05a                	sd	s6,32(sp)
 210:	ec5e                	sd	s7,24(sp)
 212:	1080                	addi	s0,sp,96
 214:	8baa                	mv	s7,a0
 216:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 218:	892a                	mv	s2,a0
 21a:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
 21c:	4aa9                	li	s5,10
 21e:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
 220:	89a6                	mv	s3,s1
 222:	2485                	addiw	s1,s1,1
 224:	0344d663          	bge	s1,s4,250 <gets+0x52>
    cc = read(0, &c, 1);
 228:	4605                	li	a2,1
 22a:	faf40593          	addi	a1,s0,-81
 22e:	4501                	li	a0,0
 230:	1b2000ef          	jal	3e2 <read>
    if(cc < 1)
 234:	00a05e63          	blez	a0,250 <gets+0x52>
    buf[i++] = c;
 238:	faf44783          	lbu	a5,-81(s0)
 23c:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
 240:	01578763          	beq	a5,s5,24e <gets+0x50>
 244:	0905                	addi	s2,s2,1
 246:	fd679de3          	bne	a5,s6,220 <gets+0x22>
    buf[i++] = c;
 24a:	89a6                	mv	s3,s1
 24c:	a011                	j	250 <gets+0x52>
 24e:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
 250:	99de                	add	s3,s3,s7
 252:	00098023          	sb	zero,0(s3)
  return buf;
}
 256:	855e                	mv	a0,s7
 258:	60e6                	ld	ra,88(sp)
 25a:	6446                	ld	s0,80(sp)
 25c:	64a6                	ld	s1,72(sp)
 25e:	6906                	ld	s2,64(sp)
 260:	79e2                	ld	s3,56(sp)
 262:	7a42                	ld	s4,48(sp)
 264:	7aa2                	ld	s5,40(sp)
 266:	7b02                	ld	s6,32(sp)
 268:	6be2                	ld	s7,24(sp)
 26a:	6125                	addi	sp,sp,96
 26c:	8082                	ret

000000000000026e <stat>:

int
stat(const char *n, struct stat *st)
{
 26e:	1101                	addi	sp,sp,-32
 270:	ec06                	sd	ra,24(sp)
 272:	e822                	sd	s0,16(sp)
 274:	e04a                	sd	s2,0(sp)
 276:	1000                	addi	s0,sp,32
 278:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 27a:	4581                	li	a1,0
 27c:	18e000ef          	jal	40a <open>
  if(fd < 0)
 280:	02054263          	bltz	a0,2a4 <stat+0x36>
 284:	e426                	sd	s1,8(sp)
 286:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 288:	85ca                	mv	a1,s2
 28a:	198000ef          	jal	422 <fstat>
 28e:	892a                	mv	s2,a0
  close(fd);
 290:	8526                	mv	a0,s1
 292:	160000ef          	jal	3f2 <close>
  return r;
 296:	64a2                	ld	s1,8(sp)
}
 298:	854a                	mv	a0,s2
 29a:	60e2                	ld	ra,24(sp)
 29c:	6442                	ld	s0,16(sp)
 29e:	6902                	ld	s2,0(sp)
 2a0:	6105                	addi	sp,sp,32
 2a2:	8082                	ret
    return -1;
 2a4:	597d                	li	s2,-1
 2a6:	bfcd                	j	298 <stat+0x2a>

00000000000002a8 <atoi>:

int
atoi(const char *s)
{
 2a8:	1141                	addi	sp,sp,-16
 2aa:	e422                	sd	s0,8(sp)
 2ac:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 2ae:	00054683          	lbu	a3,0(a0)
 2b2:	fd06879b          	addiw	a5,a3,-48
 2b6:	0ff7f793          	zext.b	a5,a5
 2ba:	4625                	li	a2,9
 2bc:	02f66863          	bltu	a2,a5,2ec <atoi+0x44>
 2c0:	872a                	mv	a4,a0
  n = 0;
 2c2:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
 2c4:	0705                	addi	a4,a4,1
 2c6:	0025179b          	slliw	a5,a0,0x2
 2ca:	9fa9                	addw	a5,a5,a0
 2cc:	0017979b          	slliw	a5,a5,0x1
 2d0:	9fb5                	addw	a5,a5,a3
 2d2:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
 2d6:	00074683          	lbu	a3,0(a4)
 2da:	fd06879b          	addiw	a5,a3,-48
 2de:	0ff7f793          	zext.b	a5,a5
 2e2:	fef671e3          	bgeu	a2,a5,2c4 <atoi+0x1c>
  return n;
}
 2e6:	6422                	ld	s0,8(sp)
 2e8:	0141                	addi	sp,sp,16
 2ea:	8082                	ret
  n = 0;
 2ec:	4501                	li	a0,0
 2ee:	bfe5                	j	2e6 <atoi+0x3e>

00000000000002f0 <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 2f0:	1141                	addi	sp,sp,-16
 2f2:	e422                	sd	s0,8(sp)
 2f4:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 2f6:	02b57463          	bgeu	a0,a1,31e <memmove+0x2e>
    while(n-- > 0)
 2fa:	00c05f63          	blez	a2,318 <memmove+0x28>
 2fe:	1602                	slli	a2,a2,0x20
 300:	9201                	srli	a2,a2,0x20
 302:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 306:	872a                	mv	a4,a0
      *dst++ = *src++;
 308:	0585                	addi	a1,a1,1
 30a:	0705                	addi	a4,a4,1
 30c:	fff5c683          	lbu	a3,-1(a1)
 310:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
 314:	fef71ae3          	bne	a4,a5,308 <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 318:	6422                	ld	s0,8(sp)
 31a:	0141                	addi	sp,sp,16
 31c:	8082                	ret
    dst += n;
 31e:	00c50733          	add	a4,a0,a2
    src += n;
 322:	95b2                	add	a1,a1,a2
    while(n-- > 0)
 324:	fec05ae3          	blez	a2,318 <memmove+0x28>
 328:	fff6079b          	addiw	a5,a2,-1
 32c:	1782                	slli	a5,a5,0x20
 32e:	9381                	srli	a5,a5,0x20
 330:	fff7c793          	not	a5,a5
 334:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 336:	15fd                	addi	a1,a1,-1
 338:	177d                	addi	a4,a4,-1
 33a:	0005c683          	lbu	a3,0(a1)
 33e:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
 342:	fee79ae3          	bne	a5,a4,336 <memmove+0x46>
 346:	bfc9                	j	318 <memmove+0x28>

0000000000000348 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 348:	1141                	addi	sp,sp,-16
 34a:	e422                	sd	s0,8(sp)
 34c:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 34e:	ca05                	beqz	a2,37e <memcmp+0x36>
 350:	fff6069b          	addiw	a3,a2,-1
 354:	1682                	slli	a3,a3,0x20
 356:	9281                	srli	a3,a3,0x20
 358:	0685                	addi	a3,a3,1
 35a:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
 35c:	00054783          	lbu	a5,0(a0)
 360:	0005c703          	lbu	a4,0(a1)
 364:	00e79863          	bne	a5,a4,374 <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
 368:	0505                	addi	a0,a0,1
    p2++;
 36a:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 36c:	fed518e3          	bne	a0,a3,35c <memcmp+0x14>
  }
  return 0;
 370:	4501                	li	a0,0
 372:	a019                	j	378 <memcmp+0x30>
      return *p1 - *p2;
 374:	40e7853b          	subw	a0,a5,a4
}
 378:	6422                	ld	s0,8(sp)
 37a:	0141                	addi	sp,sp,16
 37c:	8082                	ret
  return 0;
 37e:	4501                	li	a0,0
 380:	bfe5                	j	378 <memcmp+0x30>

0000000000000382 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 382:	1141                	addi	sp,sp,-16
 384:	e406                	sd	ra,8(sp)
 386:	e022                	sd	s0,0(sp)
 388:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 38a:	f67ff0ef          	jal	2f0 <memmove>
}
 38e:	60a2                	ld	ra,8(sp)
 390:	6402                	ld	s0,0(sp)
 392:	0141                	addi	sp,sp,16
 394:	8082                	ret

0000000000000396 <sbrk>:

char *
sbrk(int n) {
 396:	1141                	addi	sp,sp,-16
 398:	e406                	sd	ra,8(sp)
 39a:	e022                	sd	s0,0(sp)
 39c:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 39e:	4585                	li	a1,1
 3a0:	0b2000ef          	jal	452 <sys_sbrk>
}
 3a4:	60a2                	ld	ra,8(sp)
 3a6:	6402                	ld	s0,0(sp)
 3a8:	0141                	addi	sp,sp,16
 3aa:	8082                	ret

00000000000003ac <sbrklazy>:

char *
sbrklazy(int n) {
 3ac:	1141                	addi	sp,sp,-16
 3ae:	e406                	sd	ra,8(sp)
 3b0:	e022                	sd	s0,0(sp)
 3b2:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 3b4:	4589                	li	a1,2
 3b6:	09c000ef          	jal	452 <sys_sbrk>
}
 3ba:	60a2                	ld	ra,8(sp)
 3bc:	6402                	ld	s0,0(sp)
 3be:	0141                	addi	sp,sp,16
 3c0:	8082                	ret

00000000000003c2 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 3c2:	4885                	li	a7,1
 ecall
 3c4:	00000073          	ecall
 ret
 3c8:	8082                	ret

00000000000003ca <exit>:
.global exit
exit:
 li a7, SYS_exit
 3ca:	4889                	li	a7,2
 ecall
 3cc:	00000073          	ecall
 ret
 3d0:	8082                	ret

00000000000003d2 <wait>:
.global wait
wait:
 li a7, SYS_wait
 3d2:	488d                	li	a7,3
 ecall
 3d4:	00000073          	ecall
 ret
 3d8:	8082                	ret

00000000000003da <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 3da:	4891                	li	a7,4
 ecall
 3dc:	00000073          	ecall
 ret
 3e0:	8082                	ret

00000000000003e2 <read>:
.global read
read:
 li a7, SYS_read
 3e2:	4895                	li	a7,5
 ecall
 3e4:	00000073          	ecall
 ret
 3e8:	8082                	ret

00000000000003ea <write>:
.global write
write:
 li a7, SYS_write
 3ea:	48c1                	li	a7,16
 ecall
 3ec:	00000073          	ecall
 ret
 3f0:	8082                	ret

00000000000003f2 <close>:
.global close
close:
 li a7, SYS_close
 3f2:	48d5                	li	a7,21
 ecall
 3f4:	00000073          	ecall
 ret
 3f8:	8082                	ret

00000000000003fa <kill>:
.global kill
kill:
 li a7, SYS_kill
 3fa:	4899                	li	a7,6
 ecall
 3fc:	00000073          	ecall
 ret
 400:	8082                	ret

0000000000000402 <exec>:
.global exec
exec:
 li a7, SYS_exec
 402:	489d                	li	a7,7
 ecall
 404:	00000073          	ecall
 ret
 408:	8082                	ret

000000000000040a <open>:
.global open
open:
 li a7, SYS_open
 40a:	48bd                	li	a7,15
 ecall
 40c:	00000073          	ecall
 ret
 410:	8082                	ret

0000000000000412 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 412:	48c5                	li	a7,17
 ecall
 414:	00000073          	ecall
 ret
 418:	8082                	ret

000000000000041a <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 41a:	48c9                	li	a7,18
 ecall
 41c:	00000073          	ecall
 ret
 420:	8082                	ret

0000000000000422 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 422:	48a1                	li	a7,8
 ecall
 424:	00000073          	ecall
 ret
 428:	8082                	ret

000000000000042a <link>:
.global link
link:
 li a7, SYS_link
 42a:	48cd                	li	a7,19
 ecall
 42c:	00000073          	ecall
 ret
 430:	8082                	ret

0000000000000432 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 432:	48d1                	li	a7,20
 ecall
 434:	00000073          	ecall
 ret
 438:	8082                	ret

000000000000043a <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 43a:	48a5                	li	a7,9
 ecall
 43c:	00000073          	ecall
 ret
 440:	8082                	ret

0000000000000442 <dup>:
.global dup
dup:
 li a7, SYS_dup
 442:	48a9                	li	a7,10
 ecall
 444:	00000073          	ecall
 ret
 448:	8082                	ret

000000000000044a <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 44a:	48ad                	li	a7,11
 ecall
 44c:	00000073          	ecall
 ret
 450:	8082                	ret

0000000000000452 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 452:	48b1                	li	a7,12
 ecall
 454:	00000073          	ecall
 ret
 458:	8082                	ret

000000000000045a <pause>:
.global pause
pause:
 li a7, SYS_pause
 45a:	48b5                	li	a7,13
 ecall
 45c:	00000073          	ecall
 ret
 460:	8082                	ret

0000000000000462 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 462:	48b9                	li	a7,14
 ecall
 464:	00000073          	ecall
 ret
 468:	8082                	ret

000000000000046a <hello>:
.global hello
hello:
 li a7, SYS_hello
 46a:	48d9                	li	a7,22
 ecall
 46c:	00000073          	ecall
 ret
 470:	8082                	ret

0000000000000472 <getpid2>:
.global getpid2
getpid2:
 li a7, SYS_getpid2
 472:	48dd                	li	a7,23
 ecall
 474:	00000073          	ecall
 ret
 478:	8082                	ret

000000000000047a <getppid>:
.global getppid
getppid:
 li a7, SYS_getppid
 47a:	48e1                	li	a7,24
 ecall
 47c:	00000073          	ecall
 ret
 480:	8082                	ret

0000000000000482 <getnumchild>:
.global getnumchild
getnumchild:
 li a7, SYS_getnumchild
 482:	48e5                	li	a7,25
 ecall
 484:	00000073          	ecall
 ret
 488:	8082                	ret

000000000000048a <getsyscount>:
.global getsyscount
getsyscount:
 li a7, SYS_getsyscount
 48a:	48e9                	li	a7,26
 ecall
 48c:	00000073          	ecall
 ret
 490:	8082                	ret

0000000000000492 <getchildsyscount>:
.global getchildsyscount
getchildsyscount:
 li a7, SYS_getchildsyscount
 492:	48ed                	li	a7,27
 ecall
 494:	00000073          	ecall
 ret
 498:	8082                	ret

000000000000049a <getlevel>:
.global getlevel
getlevel:
 li a7, SYS_getlevel
 49a:	48f1                	li	a7,28
 ecall
 49c:	00000073          	ecall
 ret
 4a0:	8082                	ret

00000000000004a2 <getmlfqinfo>:
.global getmlfqinfo
getmlfqinfo:
 li a7, SYS_getmlfqinfo
 4a2:	48f5                	li	a7,29
 ecall
 4a4:	00000073          	ecall
 ret
 4a8:	8082                	ret

00000000000004aa <getvmstats>:
.global getvmstats
getvmstats:
 li a7, SYS_getvmstats
 4aa:	48f9                	li	a7,30
 ecall
 4ac:	00000073          	ecall
 ret
 4b0:	8082                	ret

00000000000004b2 <setdisksched>:
.global setdisksched
setdisksched:
 li a7, SYS_setdisksched
 4b2:	48fd                	li	a7,31
 ecall
 4b4:	00000073          	ecall
 ret
 4b8:	8082                	ret

00000000000004ba <setfaileddisk>:
.global setfaileddisk
setfaileddisk:
 li a7, SYS_setfaileddisk
 4ba:	02000893          	li	a7,32
 ecall
 4be:	00000073          	ecall
 ret
 4c2:	8082                	ret

00000000000004c4 <setraidmode>:
.global setraidmode
setraidmode:
 li a7, SYS_setraidmode
 4c4:	02100893          	li	a7,33
 ecall
 4c8:	00000073          	ecall
 ret
 4cc:	8082                	ret

00000000000004ce <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 4ce:	1101                	addi	sp,sp,-32
 4d0:	ec06                	sd	ra,24(sp)
 4d2:	e822                	sd	s0,16(sp)
 4d4:	1000                	addi	s0,sp,32
 4d6:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 4da:	4605                	li	a2,1
 4dc:	fef40593          	addi	a1,s0,-17
 4e0:	f0bff0ef          	jal	3ea <write>
}
 4e4:	60e2                	ld	ra,24(sp)
 4e6:	6442                	ld	s0,16(sp)
 4e8:	6105                	addi	sp,sp,32
 4ea:	8082                	ret

00000000000004ec <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 4ec:	715d                	addi	sp,sp,-80
 4ee:	e486                	sd	ra,72(sp)
 4f0:	e0a2                	sd	s0,64(sp)
 4f2:	f84a                	sd	s2,48(sp)
 4f4:	0880                	addi	s0,sp,80
 4f6:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if(sgn && xx < 0){
 4f8:	c299                	beqz	a3,4fe <printint+0x12>
 4fa:	0805c363          	bltz	a1,580 <printint+0x94>
  neg = 0;
 4fe:	4881                	li	a7,0
 500:	fb840693          	addi	a3,s0,-72
    x = -xx;
  } else {
    x = xx;
  }

  i = 0;
 504:	4781                	li	a5,0
  do{
    buf[i++] = digits[x % base];
 506:	00000517          	auipc	a0,0x0
 50a:	6ba50513          	addi	a0,a0,1722 # bc0 <digits>
 50e:	883e                	mv	a6,a5
 510:	2785                	addiw	a5,a5,1
 512:	02c5f733          	remu	a4,a1,a2
 516:	972a                	add	a4,a4,a0
 518:	00074703          	lbu	a4,0(a4)
 51c:	00e68023          	sb	a4,0(a3)
  }while((x /= base) != 0);
 520:	872e                	mv	a4,a1
 522:	02c5d5b3          	divu	a1,a1,a2
 526:	0685                	addi	a3,a3,1
 528:	fec773e3          	bgeu	a4,a2,50e <printint+0x22>
  if(neg)
 52c:	00088b63          	beqz	a7,542 <printint+0x56>
    buf[i++] = '-';
 530:	fd078793          	addi	a5,a5,-48
 534:	97a2                	add	a5,a5,s0
 536:	02d00713          	li	a4,45
 53a:	fee78423          	sb	a4,-24(a5)
 53e:	0028079b          	addiw	a5,a6,2

  while(--i >= 0)
 542:	02f05a63          	blez	a5,576 <printint+0x8a>
 546:	fc26                	sd	s1,56(sp)
 548:	f44e                	sd	s3,40(sp)
 54a:	fb840713          	addi	a4,s0,-72
 54e:	00f704b3          	add	s1,a4,a5
 552:	fff70993          	addi	s3,a4,-1
 556:	99be                	add	s3,s3,a5
 558:	37fd                	addiw	a5,a5,-1
 55a:	1782                	slli	a5,a5,0x20
 55c:	9381                	srli	a5,a5,0x20
 55e:	40f989b3          	sub	s3,s3,a5
    putc(fd, buf[i]);
 562:	fff4c583          	lbu	a1,-1(s1)
 566:	854a                	mv	a0,s2
 568:	f67ff0ef          	jal	4ce <putc>
  while(--i >= 0)
 56c:	14fd                	addi	s1,s1,-1
 56e:	ff349ae3          	bne	s1,s3,562 <printint+0x76>
 572:	74e2                	ld	s1,56(sp)
 574:	79a2                	ld	s3,40(sp)
}
 576:	60a6                	ld	ra,72(sp)
 578:	6406                	ld	s0,64(sp)
 57a:	7942                	ld	s2,48(sp)
 57c:	6161                	addi	sp,sp,80
 57e:	8082                	ret
    x = -xx;
 580:	40b005b3          	neg	a1,a1
    neg = 1;
 584:	4885                	li	a7,1
    x = -xx;
 586:	bfad                	j	500 <printint+0x14>

0000000000000588 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 588:	711d                	addi	sp,sp,-96
 58a:	ec86                	sd	ra,88(sp)
 58c:	e8a2                	sd	s0,80(sp)
 58e:	e0ca                	sd	s2,64(sp)
 590:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
 592:	0005c903          	lbu	s2,0(a1)
 596:	28090663          	beqz	s2,822 <vprintf+0x29a>
 59a:	e4a6                	sd	s1,72(sp)
 59c:	fc4e                	sd	s3,56(sp)
 59e:	f852                	sd	s4,48(sp)
 5a0:	f456                	sd	s5,40(sp)
 5a2:	f05a                	sd	s6,32(sp)
 5a4:	ec5e                	sd	s7,24(sp)
 5a6:	e862                	sd	s8,16(sp)
 5a8:	e466                	sd	s9,8(sp)
 5aa:	8b2a                	mv	s6,a0
 5ac:	8a2e                	mv	s4,a1
 5ae:	8bb2                	mv	s7,a2
  state = 0;
 5b0:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
 5b2:	4481                	li	s1,0
 5b4:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
 5b6:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
 5ba:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
 5be:	06c00c93          	li	s9,108
 5c2:	a005                	j	5e2 <vprintf+0x5a>
        putc(fd, c0);
 5c4:	85ca                	mv	a1,s2
 5c6:	855a                	mv	a0,s6
 5c8:	f07ff0ef          	jal	4ce <putc>
 5cc:	a019                	j	5d2 <vprintf+0x4a>
    } else if(state == '%'){
 5ce:	03598263          	beq	s3,s5,5f2 <vprintf+0x6a>
  for(i = 0; fmt[i]; i++){
 5d2:	2485                	addiw	s1,s1,1
 5d4:	8726                	mv	a4,s1
 5d6:	009a07b3          	add	a5,s4,s1
 5da:	0007c903          	lbu	s2,0(a5)
 5de:	22090a63          	beqz	s2,812 <vprintf+0x28a>
    c0 = fmt[i] & 0xff;
 5e2:	0009079b          	sext.w	a5,s2
    if(state == 0){
 5e6:	fe0994e3          	bnez	s3,5ce <vprintf+0x46>
      if(c0 == '%'){
 5ea:	fd579de3          	bne	a5,s5,5c4 <vprintf+0x3c>
        state = '%';
 5ee:	89be                	mv	s3,a5
 5f0:	b7cd                	j	5d2 <vprintf+0x4a>
      if(c0) c1 = fmt[i+1] & 0xff;
 5f2:	00ea06b3          	add	a3,s4,a4
 5f6:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
 5fa:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
 5fc:	c681                	beqz	a3,604 <vprintf+0x7c>
 5fe:	9752                	add	a4,a4,s4
 600:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
 604:	05878363          	beq	a5,s8,64a <vprintf+0xc2>
      } else if(c0 == 'l' && c1 == 'd'){
 608:	05978d63          	beq	a5,s9,662 <vprintf+0xda>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
 60c:	07500713          	li	a4,117
 610:	0ee78763          	beq	a5,a4,6fe <vprintf+0x176>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
 614:	07800713          	li	a4,120
 618:	12e78963          	beq	a5,a4,74a <vprintf+0x1c2>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
 61c:	07000713          	li	a4,112
 620:	14e78e63          	beq	a5,a4,77c <vprintf+0x1f4>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 'c'){
 624:	06300713          	li	a4,99
 628:	18e78e63          	beq	a5,a4,7c4 <vprintf+0x23c>
        putc(fd, va_arg(ap, uint32));
      } else if(c0 == 's'){
 62c:	07300713          	li	a4,115
 630:	1ae78463          	beq	a5,a4,7d8 <vprintf+0x250>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
 634:	02500713          	li	a4,37
 638:	04e79563          	bne	a5,a4,682 <vprintf+0xfa>
        putc(fd, '%');
 63c:	02500593          	li	a1,37
 640:	855a                	mv	a0,s6
 642:	e8dff0ef          	jal	4ce <putc>
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 646:	4981                	li	s3,0
 648:	b769                	j	5d2 <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 10, 1);
 64a:	008b8913          	addi	s2,s7,8
 64e:	4685                	li	a3,1
 650:	4629                	li	a2,10
 652:	000ba583          	lw	a1,0(s7)
 656:	855a                	mv	a0,s6
 658:	e95ff0ef          	jal	4ec <printint>
 65c:	8bca                	mv	s7,s2
      state = 0;
 65e:	4981                	li	s3,0
 660:	bf8d                	j	5d2 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'd'){
 662:	06400793          	li	a5,100
 666:	02f68963          	beq	a3,a5,698 <vprintf+0x110>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 66a:	06c00793          	li	a5,108
 66e:	04f68263          	beq	a3,a5,6b2 <vprintf+0x12a>
      } else if(c0 == 'l' && c1 == 'u'){
 672:	07500793          	li	a5,117
 676:	0af68063          	beq	a3,a5,716 <vprintf+0x18e>
      } else if(c0 == 'l' && c1 == 'x'){
 67a:	07800793          	li	a5,120
 67e:	0ef68263          	beq	a3,a5,762 <vprintf+0x1da>
        putc(fd, '%');
 682:	02500593          	li	a1,37
 686:	855a                	mv	a0,s6
 688:	e47ff0ef          	jal	4ce <putc>
        putc(fd, c0);
 68c:	85ca                	mv	a1,s2
 68e:	855a                	mv	a0,s6
 690:	e3fff0ef          	jal	4ce <putc>
      state = 0;
 694:	4981                	li	s3,0
 696:	bf35                	j	5d2 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 698:	008b8913          	addi	s2,s7,8
 69c:	4685                	li	a3,1
 69e:	4629                	li	a2,10
 6a0:	000bb583          	ld	a1,0(s7)
 6a4:	855a                	mv	a0,s6
 6a6:	e47ff0ef          	jal	4ec <printint>
        i += 1;
 6aa:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 6ac:	8bca                	mv	s7,s2
      state = 0;
 6ae:	4981                	li	s3,0
        i += 1;
 6b0:	b70d                	j	5d2 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 6b2:	06400793          	li	a5,100
 6b6:	02f60763          	beq	a2,a5,6e4 <vprintf+0x15c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
 6ba:	07500793          	li	a5,117
 6be:	06f60963          	beq	a2,a5,730 <vprintf+0x1a8>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
 6c2:	07800793          	li	a5,120
 6c6:	faf61ee3          	bne	a2,a5,682 <vprintf+0xfa>
        printint(fd, va_arg(ap, uint64), 16, 0);
 6ca:	008b8913          	addi	s2,s7,8
 6ce:	4681                	li	a3,0
 6d0:	4641                	li	a2,16
 6d2:	000bb583          	ld	a1,0(s7)
 6d6:	855a                	mv	a0,s6
 6d8:	e15ff0ef          	jal	4ec <printint>
        i += 2;
 6dc:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 6de:	8bca                	mv	s7,s2
      state = 0;
 6e0:	4981                	li	s3,0
        i += 2;
 6e2:	bdc5                	j	5d2 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 6e4:	008b8913          	addi	s2,s7,8
 6e8:	4685                	li	a3,1
 6ea:	4629                	li	a2,10
 6ec:	000bb583          	ld	a1,0(s7)
 6f0:	855a                	mv	a0,s6
 6f2:	dfbff0ef          	jal	4ec <printint>
        i += 2;
 6f6:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 6f8:	8bca                	mv	s7,s2
      state = 0;
 6fa:	4981                	li	s3,0
        i += 2;
 6fc:	bdd9                	j	5d2 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 10, 0);
 6fe:	008b8913          	addi	s2,s7,8
 702:	4681                	li	a3,0
 704:	4629                	li	a2,10
 706:	000be583          	lwu	a1,0(s7)
 70a:	855a                	mv	a0,s6
 70c:	de1ff0ef          	jal	4ec <printint>
 710:	8bca                	mv	s7,s2
      state = 0;
 712:	4981                	li	s3,0
 714:	bd7d                	j	5d2 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 716:	008b8913          	addi	s2,s7,8
 71a:	4681                	li	a3,0
 71c:	4629                	li	a2,10
 71e:	000bb583          	ld	a1,0(s7)
 722:	855a                	mv	a0,s6
 724:	dc9ff0ef          	jal	4ec <printint>
        i += 1;
 728:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 72a:	8bca                	mv	s7,s2
      state = 0;
 72c:	4981                	li	s3,0
        i += 1;
 72e:	b555                	j	5d2 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 730:	008b8913          	addi	s2,s7,8
 734:	4681                	li	a3,0
 736:	4629                	li	a2,10
 738:	000bb583          	ld	a1,0(s7)
 73c:	855a                	mv	a0,s6
 73e:	dafff0ef          	jal	4ec <printint>
        i += 2;
 742:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 744:	8bca                	mv	s7,s2
      state = 0;
 746:	4981                	li	s3,0
        i += 2;
 748:	b569                	j	5d2 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 16, 0);
 74a:	008b8913          	addi	s2,s7,8
 74e:	4681                	li	a3,0
 750:	4641                	li	a2,16
 752:	000be583          	lwu	a1,0(s7)
 756:	855a                	mv	a0,s6
 758:	d95ff0ef          	jal	4ec <printint>
 75c:	8bca                	mv	s7,s2
      state = 0;
 75e:	4981                	li	s3,0
 760:	bd8d                	j	5d2 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 16, 0);
 762:	008b8913          	addi	s2,s7,8
 766:	4681                	li	a3,0
 768:	4641                	li	a2,16
 76a:	000bb583          	ld	a1,0(s7)
 76e:	855a                	mv	a0,s6
 770:	d7dff0ef          	jal	4ec <printint>
        i += 1;
 774:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 776:	8bca                	mv	s7,s2
      state = 0;
 778:	4981                	li	s3,0
        i += 1;
 77a:	bda1                	j	5d2 <vprintf+0x4a>
 77c:	e06a                	sd	s10,0(sp)
        printptr(fd, va_arg(ap, uint64));
 77e:	008b8d13          	addi	s10,s7,8
 782:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 786:	03000593          	li	a1,48
 78a:	855a                	mv	a0,s6
 78c:	d43ff0ef          	jal	4ce <putc>
  putc(fd, 'x');
 790:	07800593          	li	a1,120
 794:	855a                	mv	a0,s6
 796:	d39ff0ef          	jal	4ce <putc>
 79a:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 79c:	00000b97          	auipc	s7,0x0
 7a0:	424b8b93          	addi	s7,s7,1060 # bc0 <digits>
 7a4:	03c9d793          	srli	a5,s3,0x3c
 7a8:	97de                	add	a5,a5,s7
 7aa:	0007c583          	lbu	a1,0(a5)
 7ae:	855a                	mv	a0,s6
 7b0:	d1fff0ef          	jal	4ce <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 7b4:	0992                	slli	s3,s3,0x4
 7b6:	397d                	addiw	s2,s2,-1
 7b8:	fe0916e3          	bnez	s2,7a4 <vprintf+0x21c>
        printptr(fd, va_arg(ap, uint64));
 7bc:	8bea                	mv	s7,s10
      state = 0;
 7be:	4981                	li	s3,0
 7c0:	6d02                	ld	s10,0(sp)
 7c2:	bd01                	j	5d2 <vprintf+0x4a>
        putc(fd, va_arg(ap, uint32));
 7c4:	008b8913          	addi	s2,s7,8
 7c8:	000bc583          	lbu	a1,0(s7)
 7cc:	855a                	mv	a0,s6
 7ce:	d01ff0ef          	jal	4ce <putc>
 7d2:	8bca                	mv	s7,s2
      state = 0;
 7d4:	4981                	li	s3,0
 7d6:	bbf5                	j	5d2 <vprintf+0x4a>
        if((s = va_arg(ap, char*)) == 0)
 7d8:	008b8993          	addi	s3,s7,8
 7dc:	000bb903          	ld	s2,0(s7)
 7e0:	00090f63          	beqz	s2,7fe <vprintf+0x276>
        for(; *s; s++)
 7e4:	00094583          	lbu	a1,0(s2)
 7e8:	c195                	beqz	a1,80c <vprintf+0x284>
          putc(fd, *s);
 7ea:	855a                	mv	a0,s6
 7ec:	ce3ff0ef          	jal	4ce <putc>
        for(; *s; s++)
 7f0:	0905                	addi	s2,s2,1
 7f2:	00094583          	lbu	a1,0(s2)
 7f6:	f9f5                	bnez	a1,7ea <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
 7f8:	8bce                	mv	s7,s3
      state = 0;
 7fa:	4981                	li	s3,0
 7fc:	bbd9                	j	5d2 <vprintf+0x4a>
          s = "(null)";
 7fe:	00000917          	auipc	s2,0x0
 802:	3ba90913          	addi	s2,s2,954 # bb8 <malloc+0x2ae>
        for(; *s; s++)
 806:	02800593          	li	a1,40
 80a:	b7c5                	j	7ea <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
 80c:	8bce                	mv	s7,s3
      state = 0;
 80e:	4981                	li	s3,0
 810:	b3c9                	j	5d2 <vprintf+0x4a>
 812:	64a6                	ld	s1,72(sp)
 814:	79e2                	ld	s3,56(sp)
 816:	7a42                	ld	s4,48(sp)
 818:	7aa2                	ld	s5,40(sp)
 81a:	7b02                	ld	s6,32(sp)
 81c:	6be2                	ld	s7,24(sp)
 81e:	6c42                	ld	s8,16(sp)
 820:	6ca2                	ld	s9,8(sp)
    }
  }
}
 822:	60e6                	ld	ra,88(sp)
 824:	6446                	ld	s0,80(sp)
 826:	6906                	ld	s2,64(sp)
 828:	6125                	addi	sp,sp,96
 82a:	8082                	ret

000000000000082c <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 82c:	715d                	addi	sp,sp,-80
 82e:	ec06                	sd	ra,24(sp)
 830:	e822                	sd	s0,16(sp)
 832:	1000                	addi	s0,sp,32
 834:	e010                	sd	a2,0(s0)
 836:	e414                	sd	a3,8(s0)
 838:	e818                	sd	a4,16(s0)
 83a:	ec1c                	sd	a5,24(s0)
 83c:	03043023          	sd	a6,32(s0)
 840:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 844:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 848:	8622                	mv	a2,s0
 84a:	d3fff0ef          	jal	588 <vprintf>
}
 84e:	60e2                	ld	ra,24(sp)
 850:	6442                	ld	s0,16(sp)
 852:	6161                	addi	sp,sp,80
 854:	8082                	ret

0000000000000856 <printf>:

void
printf(const char *fmt, ...)
{
 856:	711d                	addi	sp,sp,-96
 858:	ec06                	sd	ra,24(sp)
 85a:	e822                	sd	s0,16(sp)
 85c:	1000                	addi	s0,sp,32
 85e:	e40c                	sd	a1,8(s0)
 860:	e810                	sd	a2,16(s0)
 862:	ec14                	sd	a3,24(s0)
 864:	f018                	sd	a4,32(s0)
 866:	f41c                	sd	a5,40(s0)
 868:	03043823          	sd	a6,48(s0)
 86c:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 870:	00840613          	addi	a2,s0,8
 874:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 878:	85aa                	mv	a1,a0
 87a:	4505                	li	a0,1
 87c:	d0dff0ef          	jal	588 <vprintf>
}
 880:	60e2                	ld	ra,24(sp)
 882:	6442                	ld	s0,16(sp)
 884:	6125                	addi	sp,sp,96
 886:	8082                	ret

0000000000000888 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 888:	1141                	addi	sp,sp,-16
 88a:	e422                	sd	s0,8(sp)
 88c:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
 88e:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 892:	00000797          	auipc	a5,0x0
 896:	76e7b783          	ld	a5,1902(a5) # 1000 <freep>
 89a:	a02d                	j	8c4 <free+0x3c>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
 89c:	4618                	lw	a4,8(a2)
 89e:	9f2d                	addw	a4,a4,a1
 8a0:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 8a4:	6398                	ld	a4,0(a5)
 8a6:	6310                	ld	a2,0(a4)
 8a8:	a83d                	j	8e6 <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
 8aa:	ff852703          	lw	a4,-8(a0)
 8ae:	9f31                	addw	a4,a4,a2
 8b0:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 8b2:	ff053683          	ld	a3,-16(a0)
 8b6:	a091                	j	8fa <free+0x72>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 8b8:	6398                	ld	a4,0(a5)
 8ba:	00e7e463          	bltu	a5,a4,8c2 <free+0x3a>
 8be:	00e6ea63          	bltu	a3,a4,8d2 <free+0x4a>
{
 8c2:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 8c4:	fed7fae3          	bgeu	a5,a3,8b8 <free+0x30>
 8c8:	6398                	ld	a4,0(a5)
 8ca:	00e6e463          	bltu	a3,a4,8d2 <free+0x4a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 8ce:	fee7eae3          	bltu	a5,a4,8c2 <free+0x3a>
  if(bp + bp->s.size == p->s.ptr){
 8d2:	ff852583          	lw	a1,-8(a0)
 8d6:	6390                	ld	a2,0(a5)
 8d8:	02059813          	slli	a6,a1,0x20
 8dc:	01c85713          	srli	a4,a6,0x1c
 8e0:	9736                	add	a4,a4,a3
 8e2:	fae60de3          	beq	a2,a4,89c <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
 8e6:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
 8ea:	4790                	lw	a2,8(a5)
 8ec:	02061593          	slli	a1,a2,0x20
 8f0:	01c5d713          	srli	a4,a1,0x1c
 8f4:	973e                	add	a4,a4,a5
 8f6:	fae68ae3          	beq	a3,a4,8aa <free+0x22>
    p->s.ptr = bp->s.ptr;
 8fa:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 8fc:	00000717          	auipc	a4,0x0
 900:	70f73223          	sd	a5,1796(a4) # 1000 <freep>
}
 904:	6422                	ld	s0,8(sp)
 906:	0141                	addi	sp,sp,16
 908:	8082                	ret

000000000000090a <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 90a:	7139                	addi	sp,sp,-64
 90c:	fc06                	sd	ra,56(sp)
 90e:	f822                	sd	s0,48(sp)
 910:	f426                	sd	s1,40(sp)
 912:	ec4e                	sd	s3,24(sp)
 914:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 916:	02051493          	slli	s1,a0,0x20
 91a:	9081                	srli	s1,s1,0x20
 91c:	04bd                	addi	s1,s1,15
 91e:	8091                	srli	s1,s1,0x4
 920:	0014899b          	addiw	s3,s1,1
 924:	0485                	addi	s1,s1,1
  if((prevp = freep) == 0){
 926:	00000517          	auipc	a0,0x0
 92a:	6da53503          	ld	a0,1754(a0) # 1000 <freep>
 92e:	c915                	beqz	a0,962 <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 930:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 932:	4798                	lw	a4,8(a5)
 934:	08977a63          	bgeu	a4,s1,9c8 <malloc+0xbe>
 938:	f04a                	sd	s2,32(sp)
 93a:	e852                	sd	s4,16(sp)
 93c:	e456                	sd	s5,8(sp)
 93e:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
 940:	8a4e                	mv	s4,s3
 942:	0009871b          	sext.w	a4,s3
 946:	6685                	lui	a3,0x1
 948:	00d77363          	bgeu	a4,a3,94e <malloc+0x44>
 94c:	6a05                	lui	s4,0x1
 94e:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 952:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 956:	00000917          	auipc	s2,0x0
 95a:	6aa90913          	addi	s2,s2,1706 # 1000 <freep>
  if(p == SBRK_ERROR)
 95e:	5afd                	li	s5,-1
 960:	a081                	j	9a0 <malloc+0x96>
 962:	f04a                	sd	s2,32(sp)
 964:	e852                	sd	s4,16(sp)
 966:	e456                	sd	s5,8(sp)
 968:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 96a:	00000797          	auipc	a5,0x0
 96e:	6a678793          	addi	a5,a5,1702 # 1010 <base>
 972:	00000717          	auipc	a4,0x0
 976:	68f73723          	sd	a5,1678(a4) # 1000 <freep>
 97a:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 97c:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
 980:	b7c1                	j	940 <malloc+0x36>
        prevp->s.ptr = p->s.ptr;
 982:	6398                	ld	a4,0(a5)
 984:	e118                	sd	a4,0(a0)
 986:	a8a9                	j	9e0 <malloc+0xd6>
  hp->s.size = nu;
 988:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
 98c:	0541                	addi	a0,a0,16
 98e:	efbff0ef          	jal	888 <free>
  return freep;
 992:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
 996:	c12d                	beqz	a0,9f8 <malloc+0xee>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 998:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 99a:	4798                	lw	a4,8(a5)
 99c:	02977263          	bgeu	a4,s1,9c0 <malloc+0xb6>
    if(p == freep)
 9a0:	00093703          	ld	a4,0(s2)
 9a4:	853e                	mv	a0,a5
 9a6:	fef719e3          	bne	a4,a5,998 <malloc+0x8e>
  p = sbrk(nu * sizeof(Header));
 9aa:	8552                	mv	a0,s4
 9ac:	9ebff0ef          	jal	396 <sbrk>
  if(p == SBRK_ERROR)
 9b0:	fd551ce3          	bne	a0,s5,988 <malloc+0x7e>
        return 0;
 9b4:	4501                	li	a0,0
 9b6:	7902                	ld	s2,32(sp)
 9b8:	6a42                	ld	s4,16(sp)
 9ba:	6aa2                	ld	s5,8(sp)
 9bc:	6b02                	ld	s6,0(sp)
 9be:	a03d                	j	9ec <malloc+0xe2>
 9c0:	7902                	ld	s2,32(sp)
 9c2:	6a42                	ld	s4,16(sp)
 9c4:	6aa2                	ld	s5,8(sp)
 9c6:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
 9c8:	fae48de3          	beq	s1,a4,982 <malloc+0x78>
        p->s.size -= nunits;
 9cc:	4137073b          	subw	a4,a4,s3
 9d0:	c798                	sw	a4,8(a5)
        p += p->s.size;
 9d2:	02071693          	slli	a3,a4,0x20
 9d6:	01c6d713          	srli	a4,a3,0x1c
 9da:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 9dc:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 9e0:	00000717          	auipc	a4,0x0
 9e4:	62a73023          	sd	a0,1568(a4) # 1000 <freep>
      return (void*)(p + 1);
 9e8:	01078513          	addi	a0,a5,16
  }
}
 9ec:	70e2                	ld	ra,56(sp)
 9ee:	7442                	ld	s0,48(sp)
 9f0:	74a2                	ld	s1,40(sp)
 9f2:	69e2                	ld	s3,24(sp)
 9f4:	6121                	addi	sp,sp,64
 9f6:	8082                	ret
 9f8:	7902                	ld	s2,32(sp)
 9fa:	6a42                	ld	s4,16(sp)
 9fc:	6aa2                	ld	s5,8(sp)
 9fe:	6b02                	ld	s6,0(sp)
 a00:	b7f5                	j	9ec <malloc+0xe2>
