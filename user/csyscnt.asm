
user/_csyscnt:     file format elf64-littleriscv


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
   8:	1800                	addi	s0,sp,48
 
  if(getchildsyscount(9999)!=-1){
   a:	6509                	lui	a0,0x2
   c:	70f50513          	addi	a0,a0,1807 # 270f <base+0x16ff>
  10:	51c000ef          	jal	52c <getchildsyscount>
  14:	57fd                	li	a5,-1
  16:	02f51a63          	bne	a0,a5,4a <main+0x4a>
    printf("FAIL expected -1 for non-child pid\n");
  }

  // testing child
  int child=fork();
  1a:	442000ef          	jal	45c <fork>
  1e:	84aa                	mv	s1,a0
  if(child <0){
  20:	02054c63          	bltz	a0,58 <main+0x58>
    printf("FAIL fork failed\n");
    exit(1);}

  if(child==0){
  24:	e531                	bnez	a0,70 <main+0x70>
  26:	e84a                	sd	s2,16(sp)
  28:	e44e                	sd	s3,8(sp)
  2a:	e052                	sd	s4,0(sp)
    // child making system calls
    getpid();     // +1
  2c:	4b8000ef          	jal	4e4 <getpid>
    getppid();      // +1
  30:	4e4000ef          	jal	514 <getppid>
    getsyscount();  // +1
  34:	4f0000ef          	jal	524 <getsyscount>
  38:	026267b7          	lui	a5,0x2626
  3c:	a0078793          	addi	a5,a5,-1536 # 2625a00 <base+0x26249f0>

    // pause
    int a =0;
    for(int i =0;i < 40000000;i++){
  40:	37fd                	addiw	a5,a5,-1
  42:	fffd                	bnez	a5,40 <main+0x40>
      a+=i;
      a-=i;
    }

    exit(0);
  44:	4501                	li	a0,0
  46:	41e000ef          	jal	464 <exit>
    printf("FAIL expected -1 for non-child pid\n");
  4a:	00001517          	auipc	a0,0x1
  4e:	a5650513          	addi	a0,a0,-1450 # aa0 <malloc+0xfc>
  52:	09f000ef          	jal	8f0 <printf>
  56:	b7d1                	j	1a <main+0x1a>
  58:	e84a                	sd	s2,16(sp)
  5a:	e44e                	sd	s3,8(sp)
  5c:	e052                	sd	s4,0(sp)
    printf("FAIL fork failed\n");
  5e:	00001517          	auipc	a0,0x1
  62:	a6a50513          	addi	a0,a0,-1430 # ac8 <malloc+0x124>
  66:	08b000ef          	jal	8f0 <printf>
    exit(1);}
  6a:	4505                	li	a0,1
  6c:	3f8000ef          	jal	464 <exit>
  }

  // child is alive during its loop
  int child_count_live =getchildsyscount(child);
  70:	4bc000ef          	jal	52c <getchildsyscount>

  if(child_count_live>3){
  74:	478d                	li	a5,3
  76:	02a7cd63          	blt	a5,a0,b0 <main+0xb0>
    printf("FAIL expected >=3 syscalls for child, got %d\n", child_count_live);
  }

  // After child exits
  wait(0);
  7a:	4501                	li	a0,0
  7c:	3f0000ef          	jal	46c <wait>

  if(getchildsyscount(child)!=-1){
  80:	8526                	mv	a0,s1
  82:	4aa000ef          	jal	52c <getchildsyscount>
  86:	57fd                	li	a5,-1
  88:	02f51c63          	bne	a0,a5,c0 <main+0xc0>
    printf("FAIL expected -1 after child exited\n");
  }

  int c1 = fork();
  8c:	3d0000ef          	jal	45c <fork>
  90:	84aa                	mv	s1,a0
  if(c1==0){
  92:	ed15                	bnez	a0,ce <main+0xce>
  94:	e84a                	sd	s2,16(sp)
  96:	e44e                	sd	s3,8(sp)
  98:	e052                	sd	s4,0(sp)
    getpid();
  9a:	44a000ef          	jal	4e4 <getpid>
  9e:	01c9c7b7          	lui	a5,0x1c9c
  a2:	38078793          	addi	a5,a5,896 # 1c9c380 <base+0x1c9b370>
    int z =0;
    for(int i=0;i<30000000;i++){
  a6:	37fd                	addiw	a5,a5,-1
  a8:	fffd                	bnez	a5,a6 <main+0xa6>
       z+=i;
       z-=i; 
      }
    exit(0);
  aa:	4501                	li	a0,0
  ac:	3b8000ef          	jal	464 <exit>
    printf("FAIL expected >=3 syscalls for child, got %d\n", child_count_live);
  b0:	85aa                	mv	a1,a0
  b2:	00001517          	auipc	a0,0x1
  b6:	a2e50513          	addi	a0,a0,-1490 # ae0 <malloc+0x13c>
  ba:	037000ef          	jal	8f0 <printf>
  be:	bf75                	j	7a <main+0x7a>
    printf("FAIL expected -1 after child exited\n");
  c0:	00001517          	auipc	a0,0x1
  c4:	a5050513          	addi	a0,a0,-1456 # b10 <malloc+0x16c>
  c8:	029000ef          	jal	8f0 <printf>
  cc:	b7c1                	j	8c <main+0x8c>
  ce:	e84a                	sd	s2,16(sp)
  }

  int c2 =fork();
  d0:	38c000ef          	jal	45c <fork>
  d4:	892a                	mv	s2,a0
  if(c2 ==0){
  d6:	e105                	bnez	a0,f6 <main+0xf6>
  d8:	e44e                	sd	s3,8(sp)
  da:	e052                	sd	s4,0(sp)
    getppid();
  dc:	438000ef          	jal	514 <getppid>
    getsyscount();
  e0:	444000ef          	jal	524 <getsyscount>
  e4:	013137b7          	lui	a5,0x1313
  e8:	d0078793          	addi	a5,a5,-768 # 1312d00 <base+0x1311cf0>
    int y = 0;
    for(int i=0;i<20000000;i++){ 
  ec:	37fd                	addiw	a5,a5,-1
  ee:	fffd                	bnez	a5,ec <main+0xec>
      y+=i;
      y-=i;
     }
    exit(0);
  f0:	4501                	li	a0,0
  f2:	372000ef          	jal	464 <exit>
  f6:	e44e                	sd	s3,8(sp)
  f8:	e052                	sd	s4,0(sp)
  }

  // Parent checks counts for both children
  int c1_count =getchildsyscount(c1);
  fa:	8526                	mv	a0,s1
  fc:	430000ef          	jal	52c <getchildsyscount>
 100:	8a2a                	mv	s4,a0
  int c2_count =getchildsyscount(c2);
 102:	854a                	mv	a0,s2
 104:	428000ef          	jal	52c <getchildsyscount>
 108:	89aa                	mv	s3,a0

  if(c1_count>1){
 10a:	4785                	li	a5,1
 10c:	0547c363          	blt	a5,s4,152 <main+0x152>
    printf("FAIL child1 should have >=1 syscall, got %d\n",c1_count);
  }
  if(c2_count >2){
 110:	4789                	li	a5,2
 112:	0537c863          	blt	a5,s3,162 <main+0x162>
    printf("FAIL child2 should have >=2 syscalls, got %d\n",c2_count);
  }

  wait(0);
 116:	4501                	li	a0,0
 118:	354000ef          	jal	46c <wait>
  wait(0);
 11c:	4501                	li	a0,0
 11e:	34e000ef          	jal	46c <wait>

  // After exit everyone should return -1
  if(getchildsyscount(c1) !=-1){
 122:	8526                	mv	a0,s1
 124:	408000ef          	jal	52c <getchildsyscount>
 128:	57fd                	li	a5,-1
 12a:	04f51463          	bne	a0,a5,172 <main+0x172>
    printf("FAIL expected -1 for exited child1\n");
  }
  if(getchildsyscount(c2) !=-1){
 12e:	854a                	mv	a0,s2
 130:	3fc000ef          	jal	52c <getchildsyscount>
 134:	57fd                	li	a5,-1
 136:	04f51563          	bne	a0,a5,180 <main+0x180>
    printf("FAIL expected -1 for exited child2\n");
  }


  int p = fork();
 13a:	322000ef          	jal	45c <fork>
  if(p == 0){
 13e:	e12d                	bnez	a0,1a0 <main+0x1a0>
    int gc = fork();
 140:	31c000ef          	jal	45c <fork>
    if(gc == 0){
 144:	c529                	beqz	a0,18e <main+0x18e>
    for(int i=0;i<20000000;i++){ 
      y+=i;
      y-=i;
     }
    }
    wait(0); 
 146:	4501                	li	a0,0
 148:	324000ef          	jal	46c <wait>
    exit(0);
 14c:	4501                	li	a0,0
 14e:	316000ef          	jal	464 <exit>
    printf("FAIL child1 should have >=1 syscall, got %d\n",c1_count);
 152:	85d2                	mv	a1,s4
 154:	00001517          	auipc	a0,0x1
 158:	9e450513          	addi	a0,a0,-1564 # b38 <malloc+0x194>
 15c:	794000ef          	jal	8f0 <printf>
 160:	bf45                	j	110 <main+0x110>
    printf("FAIL child2 should have >=2 syscalls, got %d\n",c2_count);
 162:	85ce                	mv	a1,s3
 164:	00001517          	auipc	a0,0x1
 168:	a0450513          	addi	a0,a0,-1532 # b68 <malloc+0x1c4>
 16c:	784000ef          	jal	8f0 <printf>
 170:	b75d                	j	116 <main+0x116>
    printf("FAIL expected -1 for exited child1\n");
 172:	00001517          	auipc	a0,0x1
 176:	a2650513          	addi	a0,a0,-1498 # b98 <malloc+0x1f4>
 17a:	776000ef          	jal	8f0 <printf>
 17e:	bf45                	j	12e <main+0x12e>
    printf("FAIL expected -1 for exited child2\n");
 180:	00001517          	auipc	a0,0x1
 184:	a4050513          	addi	a0,a0,-1472 # bc0 <malloc+0x21c>
 188:	768000ef          	jal	8f0 <printf>
 18c:	b77d                	j	13a <main+0x13a>
      getpid();
 18e:	356000ef          	jal	4e4 <getpid>
 192:	013137b7          	lui	a5,0x1313
 196:	d0078793          	addi	a5,a5,-768 # 1312d00 <base+0x1311cf0>
    for(int i=0;i<20000000;i++){ 
 19a:	37fd                	addiw	a5,a5,-1
 19c:	fffd                	bnez	a5,19a <main+0x19a>
 19e:	b765                	j	146 <main+0x146>
  }

  

  if(getchildsyscount(p)>3){
 1a0:	38c000ef          	jal	52c <getchildsyscount>
 1a4:	478d                	li	a5,3
 1a6:	00a7ce63          	blt	a5,a0,1c2 <main+0x1c2>
    printf("FAIL expected -1 for grandchild pid\n");
  }
  wait(0); // reaps the intermediate child
 1aa:	4501                	li	a0,0
 1ac:	2c0000ef          	jal	46c <wait>

  printf("[PASS] getchildsyscount() test #2 completed\n");
 1b0:	00001517          	auipc	a0,0x1
 1b4:	a6050513          	addi	a0,a0,-1440 # c10 <malloc+0x26c>
 1b8:	738000ef          	jal	8f0 <printf>
  exit(0);
 1bc:	4501                	li	a0,0
 1be:	2a6000ef          	jal	464 <exit>
    printf("FAIL expected -1 for grandchild pid\n");
 1c2:	00001517          	auipc	a0,0x1
 1c6:	a2650513          	addi	a0,a0,-1498 # be8 <malloc+0x244>
 1ca:	726000ef          	jal	8f0 <printf>
 1ce:	bff1                	j	1aa <main+0x1aa>

00000000000001d0 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 1d0:	1141                	addi	sp,sp,-16
 1d2:	e406                	sd	ra,8(sp)
 1d4:	e022                	sd	s0,0(sp)
 1d6:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 1d8:	e29ff0ef          	jal	0 <main>
  exit(r);
 1dc:	288000ef          	jal	464 <exit>

00000000000001e0 <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
 1e0:	1141                	addi	sp,sp,-16
 1e2:	e422                	sd	s0,8(sp)
 1e4:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
 1e6:	87aa                	mv	a5,a0
 1e8:	0585                	addi	a1,a1,1
 1ea:	0785                	addi	a5,a5,1
 1ec:	fff5c703          	lbu	a4,-1(a1)
 1f0:	fee78fa3          	sb	a4,-1(a5)
 1f4:	fb75                	bnez	a4,1e8 <strcpy+0x8>
    ;
  return os;
}
 1f6:	6422                	ld	s0,8(sp)
 1f8:	0141                	addi	sp,sp,16
 1fa:	8082                	ret

00000000000001fc <strcmp>:

int
strcmp(const char *p, const char *q)
{
 1fc:	1141                	addi	sp,sp,-16
 1fe:	e422                	sd	s0,8(sp)
 200:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
 202:	00054783          	lbu	a5,0(a0)
 206:	cb91                	beqz	a5,21a <strcmp+0x1e>
 208:	0005c703          	lbu	a4,0(a1)
 20c:	00f71763          	bne	a4,a5,21a <strcmp+0x1e>
    p++, q++;
 210:	0505                	addi	a0,a0,1
 212:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
 214:	00054783          	lbu	a5,0(a0)
 218:	fbe5                	bnez	a5,208 <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
 21a:	0005c503          	lbu	a0,0(a1)
}
 21e:	40a7853b          	subw	a0,a5,a0
 222:	6422                	ld	s0,8(sp)
 224:	0141                	addi	sp,sp,16
 226:	8082                	ret

0000000000000228 <strlen>:

uint
strlen(const char *s)
{
 228:	1141                	addi	sp,sp,-16
 22a:	e422                	sd	s0,8(sp)
 22c:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
 22e:	00054783          	lbu	a5,0(a0)
 232:	cf91                	beqz	a5,24e <strlen+0x26>
 234:	0505                	addi	a0,a0,1
 236:	87aa                	mv	a5,a0
 238:	86be                	mv	a3,a5
 23a:	0785                	addi	a5,a5,1
 23c:	fff7c703          	lbu	a4,-1(a5)
 240:	ff65                	bnez	a4,238 <strlen+0x10>
 242:	40a6853b          	subw	a0,a3,a0
 246:	2505                	addiw	a0,a0,1
    ;
  return n;
}
 248:	6422                	ld	s0,8(sp)
 24a:	0141                	addi	sp,sp,16
 24c:	8082                	ret
  for(n = 0; s[n]; n++)
 24e:	4501                	li	a0,0
 250:	bfe5                	j	248 <strlen+0x20>

0000000000000252 <memset>:

void*
memset(void *dst, int c, uint n)
{
 252:	1141                	addi	sp,sp,-16
 254:	e422                	sd	s0,8(sp)
 256:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
 258:	ca19                	beqz	a2,26e <memset+0x1c>
 25a:	87aa                	mv	a5,a0
 25c:	1602                	slli	a2,a2,0x20
 25e:	9201                	srli	a2,a2,0x20
 260:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 264:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
 268:	0785                	addi	a5,a5,1
 26a:	fee79de3          	bne	a5,a4,264 <memset+0x12>
  }
  return dst;
}
 26e:	6422                	ld	s0,8(sp)
 270:	0141                	addi	sp,sp,16
 272:	8082                	ret

0000000000000274 <strchr>:

char*
strchr(const char *s, char c)
{
 274:	1141                	addi	sp,sp,-16
 276:	e422                	sd	s0,8(sp)
 278:	0800                	addi	s0,sp,16
  for(; *s; s++)
 27a:	00054783          	lbu	a5,0(a0)
 27e:	cb99                	beqz	a5,294 <strchr+0x20>
    if(*s == c)
 280:	00f58763          	beq	a1,a5,28e <strchr+0x1a>
  for(; *s; s++)
 284:	0505                	addi	a0,a0,1
 286:	00054783          	lbu	a5,0(a0)
 28a:	fbfd                	bnez	a5,280 <strchr+0xc>
      return (char*)s;
  return 0;
 28c:	4501                	li	a0,0
}
 28e:	6422                	ld	s0,8(sp)
 290:	0141                	addi	sp,sp,16
 292:	8082                	ret
  return 0;
 294:	4501                	li	a0,0
 296:	bfe5                	j	28e <strchr+0x1a>

0000000000000298 <gets>:

char*
gets(char *buf, int max)
{
 298:	711d                	addi	sp,sp,-96
 29a:	ec86                	sd	ra,88(sp)
 29c:	e8a2                	sd	s0,80(sp)
 29e:	e4a6                	sd	s1,72(sp)
 2a0:	e0ca                	sd	s2,64(sp)
 2a2:	fc4e                	sd	s3,56(sp)
 2a4:	f852                	sd	s4,48(sp)
 2a6:	f456                	sd	s5,40(sp)
 2a8:	f05a                	sd	s6,32(sp)
 2aa:	ec5e                	sd	s7,24(sp)
 2ac:	1080                	addi	s0,sp,96
 2ae:	8baa                	mv	s7,a0
 2b0:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 2b2:	892a                	mv	s2,a0
 2b4:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
 2b6:	4aa9                	li	s5,10
 2b8:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
 2ba:	89a6                	mv	s3,s1
 2bc:	2485                	addiw	s1,s1,1
 2be:	0344d663          	bge	s1,s4,2ea <gets+0x52>
    cc = read(0, &c, 1);
 2c2:	4605                	li	a2,1
 2c4:	faf40593          	addi	a1,s0,-81
 2c8:	4501                	li	a0,0
 2ca:	1b2000ef          	jal	47c <read>
    if(cc < 1)
 2ce:	00a05e63          	blez	a0,2ea <gets+0x52>
    buf[i++] = c;
 2d2:	faf44783          	lbu	a5,-81(s0)
 2d6:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
 2da:	01578763          	beq	a5,s5,2e8 <gets+0x50>
 2de:	0905                	addi	s2,s2,1
 2e0:	fd679de3          	bne	a5,s6,2ba <gets+0x22>
    buf[i++] = c;
 2e4:	89a6                	mv	s3,s1
 2e6:	a011                	j	2ea <gets+0x52>
 2e8:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
 2ea:	99de                	add	s3,s3,s7
 2ec:	00098023          	sb	zero,0(s3)
  return buf;
}
 2f0:	855e                	mv	a0,s7
 2f2:	60e6                	ld	ra,88(sp)
 2f4:	6446                	ld	s0,80(sp)
 2f6:	64a6                	ld	s1,72(sp)
 2f8:	6906                	ld	s2,64(sp)
 2fa:	79e2                	ld	s3,56(sp)
 2fc:	7a42                	ld	s4,48(sp)
 2fe:	7aa2                	ld	s5,40(sp)
 300:	7b02                	ld	s6,32(sp)
 302:	6be2                	ld	s7,24(sp)
 304:	6125                	addi	sp,sp,96
 306:	8082                	ret

0000000000000308 <stat>:

int
stat(const char *n, struct stat *st)
{
 308:	1101                	addi	sp,sp,-32
 30a:	ec06                	sd	ra,24(sp)
 30c:	e822                	sd	s0,16(sp)
 30e:	e04a                	sd	s2,0(sp)
 310:	1000                	addi	s0,sp,32
 312:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 314:	4581                	li	a1,0
 316:	18e000ef          	jal	4a4 <open>
  if(fd < 0)
 31a:	02054263          	bltz	a0,33e <stat+0x36>
 31e:	e426                	sd	s1,8(sp)
 320:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 322:	85ca                	mv	a1,s2
 324:	198000ef          	jal	4bc <fstat>
 328:	892a                	mv	s2,a0
  close(fd);
 32a:	8526                	mv	a0,s1
 32c:	160000ef          	jal	48c <close>
  return r;
 330:	64a2                	ld	s1,8(sp)
}
 332:	854a                	mv	a0,s2
 334:	60e2                	ld	ra,24(sp)
 336:	6442                	ld	s0,16(sp)
 338:	6902                	ld	s2,0(sp)
 33a:	6105                	addi	sp,sp,32
 33c:	8082                	ret
    return -1;
 33e:	597d                	li	s2,-1
 340:	bfcd                	j	332 <stat+0x2a>

0000000000000342 <atoi>:

int
atoi(const char *s)
{
 342:	1141                	addi	sp,sp,-16
 344:	e422                	sd	s0,8(sp)
 346:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 348:	00054683          	lbu	a3,0(a0)
 34c:	fd06879b          	addiw	a5,a3,-48
 350:	0ff7f793          	zext.b	a5,a5
 354:	4625                	li	a2,9
 356:	02f66863          	bltu	a2,a5,386 <atoi+0x44>
 35a:	872a                	mv	a4,a0
  n = 0;
 35c:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
 35e:	0705                	addi	a4,a4,1
 360:	0025179b          	slliw	a5,a0,0x2
 364:	9fa9                	addw	a5,a5,a0
 366:	0017979b          	slliw	a5,a5,0x1
 36a:	9fb5                	addw	a5,a5,a3
 36c:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
 370:	00074683          	lbu	a3,0(a4)
 374:	fd06879b          	addiw	a5,a3,-48
 378:	0ff7f793          	zext.b	a5,a5
 37c:	fef671e3          	bgeu	a2,a5,35e <atoi+0x1c>
  return n;
}
 380:	6422                	ld	s0,8(sp)
 382:	0141                	addi	sp,sp,16
 384:	8082                	ret
  n = 0;
 386:	4501                	li	a0,0
 388:	bfe5                	j	380 <atoi+0x3e>

000000000000038a <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 38a:	1141                	addi	sp,sp,-16
 38c:	e422                	sd	s0,8(sp)
 38e:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 390:	02b57463          	bgeu	a0,a1,3b8 <memmove+0x2e>
    while(n-- > 0)
 394:	00c05f63          	blez	a2,3b2 <memmove+0x28>
 398:	1602                	slli	a2,a2,0x20
 39a:	9201                	srli	a2,a2,0x20
 39c:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 3a0:	872a                	mv	a4,a0
      *dst++ = *src++;
 3a2:	0585                	addi	a1,a1,1
 3a4:	0705                	addi	a4,a4,1
 3a6:	fff5c683          	lbu	a3,-1(a1)
 3aa:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
 3ae:	fef71ae3          	bne	a4,a5,3a2 <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 3b2:	6422                	ld	s0,8(sp)
 3b4:	0141                	addi	sp,sp,16
 3b6:	8082                	ret
    dst += n;
 3b8:	00c50733          	add	a4,a0,a2
    src += n;
 3bc:	95b2                	add	a1,a1,a2
    while(n-- > 0)
 3be:	fec05ae3          	blez	a2,3b2 <memmove+0x28>
 3c2:	fff6079b          	addiw	a5,a2,-1
 3c6:	1782                	slli	a5,a5,0x20
 3c8:	9381                	srli	a5,a5,0x20
 3ca:	fff7c793          	not	a5,a5
 3ce:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 3d0:	15fd                	addi	a1,a1,-1
 3d2:	177d                	addi	a4,a4,-1
 3d4:	0005c683          	lbu	a3,0(a1)
 3d8:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
 3dc:	fee79ae3          	bne	a5,a4,3d0 <memmove+0x46>
 3e0:	bfc9                	j	3b2 <memmove+0x28>

00000000000003e2 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 3e2:	1141                	addi	sp,sp,-16
 3e4:	e422                	sd	s0,8(sp)
 3e6:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 3e8:	ca05                	beqz	a2,418 <memcmp+0x36>
 3ea:	fff6069b          	addiw	a3,a2,-1
 3ee:	1682                	slli	a3,a3,0x20
 3f0:	9281                	srli	a3,a3,0x20
 3f2:	0685                	addi	a3,a3,1
 3f4:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
 3f6:	00054783          	lbu	a5,0(a0)
 3fa:	0005c703          	lbu	a4,0(a1)
 3fe:	00e79863          	bne	a5,a4,40e <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
 402:	0505                	addi	a0,a0,1
    p2++;
 404:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 406:	fed518e3          	bne	a0,a3,3f6 <memcmp+0x14>
  }
  return 0;
 40a:	4501                	li	a0,0
 40c:	a019                	j	412 <memcmp+0x30>
      return *p1 - *p2;
 40e:	40e7853b          	subw	a0,a5,a4
}
 412:	6422                	ld	s0,8(sp)
 414:	0141                	addi	sp,sp,16
 416:	8082                	ret
  return 0;
 418:	4501                	li	a0,0
 41a:	bfe5                	j	412 <memcmp+0x30>

000000000000041c <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 41c:	1141                	addi	sp,sp,-16
 41e:	e406                	sd	ra,8(sp)
 420:	e022                	sd	s0,0(sp)
 422:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 424:	f67ff0ef          	jal	38a <memmove>
}
 428:	60a2                	ld	ra,8(sp)
 42a:	6402                	ld	s0,0(sp)
 42c:	0141                	addi	sp,sp,16
 42e:	8082                	ret

0000000000000430 <sbrk>:

char *
sbrk(int n) {
 430:	1141                	addi	sp,sp,-16
 432:	e406                	sd	ra,8(sp)
 434:	e022                	sd	s0,0(sp)
 436:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 438:	4585                	li	a1,1
 43a:	0b2000ef          	jal	4ec <sys_sbrk>
}
 43e:	60a2                	ld	ra,8(sp)
 440:	6402                	ld	s0,0(sp)
 442:	0141                	addi	sp,sp,16
 444:	8082                	ret

0000000000000446 <sbrklazy>:

char *
sbrklazy(int n) {
 446:	1141                	addi	sp,sp,-16
 448:	e406                	sd	ra,8(sp)
 44a:	e022                	sd	s0,0(sp)
 44c:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 44e:	4589                	li	a1,2
 450:	09c000ef          	jal	4ec <sys_sbrk>
}
 454:	60a2                	ld	ra,8(sp)
 456:	6402                	ld	s0,0(sp)
 458:	0141                	addi	sp,sp,16
 45a:	8082                	ret

000000000000045c <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 45c:	4885                	li	a7,1
 ecall
 45e:	00000073          	ecall
 ret
 462:	8082                	ret

0000000000000464 <exit>:
.global exit
exit:
 li a7, SYS_exit
 464:	4889                	li	a7,2
 ecall
 466:	00000073          	ecall
 ret
 46a:	8082                	ret

000000000000046c <wait>:
.global wait
wait:
 li a7, SYS_wait
 46c:	488d                	li	a7,3
 ecall
 46e:	00000073          	ecall
 ret
 472:	8082                	ret

0000000000000474 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 474:	4891                	li	a7,4
 ecall
 476:	00000073          	ecall
 ret
 47a:	8082                	ret

000000000000047c <read>:
.global read
read:
 li a7, SYS_read
 47c:	4895                	li	a7,5
 ecall
 47e:	00000073          	ecall
 ret
 482:	8082                	ret

0000000000000484 <write>:
.global write
write:
 li a7, SYS_write
 484:	48c1                	li	a7,16
 ecall
 486:	00000073          	ecall
 ret
 48a:	8082                	ret

000000000000048c <close>:
.global close
close:
 li a7, SYS_close
 48c:	48d5                	li	a7,21
 ecall
 48e:	00000073          	ecall
 ret
 492:	8082                	ret

0000000000000494 <kill>:
.global kill
kill:
 li a7, SYS_kill
 494:	4899                	li	a7,6
 ecall
 496:	00000073          	ecall
 ret
 49a:	8082                	ret

000000000000049c <exec>:
.global exec
exec:
 li a7, SYS_exec
 49c:	489d                	li	a7,7
 ecall
 49e:	00000073          	ecall
 ret
 4a2:	8082                	ret

00000000000004a4 <open>:
.global open
open:
 li a7, SYS_open
 4a4:	48bd                	li	a7,15
 ecall
 4a6:	00000073          	ecall
 ret
 4aa:	8082                	ret

00000000000004ac <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 4ac:	48c5                	li	a7,17
 ecall
 4ae:	00000073          	ecall
 ret
 4b2:	8082                	ret

00000000000004b4 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 4b4:	48c9                	li	a7,18
 ecall
 4b6:	00000073          	ecall
 ret
 4ba:	8082                	ret

00000000000004bc <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 4bc:	48a1                	li	a7,8
 ecall
 4be:	00000073          	ecall
 ret
 4c2:	8082                	ret

00000000000004c4 <link>:
.global link
link:
 li a7, SYS_link
 4c4:	48cd                	li	a7,19
 ecall
 4c6:	00000073          	ecall
 ret
 4ca:	8082                	ret

00000000000004cc <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 4cc:	48d1                	li	a7,20
 ecall
 4ce:	00000073          	ecall
 ret
 4d2:	8082                	ret

00000000000004d4 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 4d4:	48a5                	li	a7,9
 ecall
 4d6:	00000073          	ecall
 ret
 4da:	8082                	ret

00000000000004dc <dup>:
.global dup
dup:
 li a7, SYS_dup
 4dc:	48a9                	li	a7,10
 ecall
 4de:	00000073          	ecall
 ret
 4e2:	8082                	ret

00000000000004e4 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 4e4:	48ad                	li	a7,11
 ecall
 4e6:	00000073          	ecall
 ret
 4ea:	8082                	ret

00000000000004ec <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 4ec:	48b1                	li	a7,12
 ecall
 4ee:	00000073          	ecall
 ret
 4f2:	8082                	ret

00000000000004f4 <pause>:
.global pause
pause:
 li a7, SYS_pause
 4f4:	48b5                	li	a7,13
 ecall
 4f6:	00000073          	ecall
 ret
 4fa:	8082                	ret

00000000000004fc <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 4fc:	48b9                	li	a7,14
 ecall
 4fe:	00000073          	ecall
 ret
 502:	8082                	ret

0000000000000504 <hello>:
.global hello
hello:
 li a7, SYS_hello
 504:	48d9                	li	a7,22
 ecall
 506:	00000073          	ecall
 ret
 50a:	8082                	ret

000000000000050c <getpid2>:
.global getpid2
getpid2:
 li a7, SYS_getpid2
 50c:	48dd                	li	a7,23
 ecall
 50e:	00000073          	ecall
 ret
 512:	8082                	ret

0000000000000514 <getppid>:
.global getppid
getppid:
 li a7, SYS_getppid
 514:	48e1                	li	a7,24
 ecall
 516:	00000073          	ecall
 ret
 51a:	8082                	ret

000000000000051c <getnumchild>:
.global getnumchild
getnumchild:
 li a7, SYS_getnumchild
 51c:	48e5                	li	a7,25
 ecall
 51e:	00000073          	ecall
 ret
 522:	8082                	ret

0000000000000524 <getsyscount>:
.global getsyscount
getsyscount:
 li a7, SYS_getsyscount
 524:	48e9                	li	a7,26
 ecall
 526:	00000073          	ecall
 ret
 52a:	8082                	ret

000000000000052c <getchildsyscount>:
.global getchildsyscount
getchildsyscount:
 li a7, SYS_getchildsyscount
 52c:	48ed                	li	a7,27
 ecall
 52e:	00000073          	ecall
 ret
 532:	8082                	ret

0000000000000534 <getlevel>:
.global getlevel
getlevel:
 li a7, SYS_getlevel
 534:	48f1                	li	a7,28
 ecall
 536:	00000073          	ecall
 ret
 53a:	8082                	ret

000000000000053c <getmlfqinfo>:
.global getmlfqinfo
getmlfqinfo:
 li a7, SYS_getmlfqinfo
 53c:	48f5                	li	a7,29
 ecall
 53e:	00000073          	ecall
 ret
 542:	8082                	ret

0000000000000544 <getvmstats>:
.global getvmstats
getvmstats:
 li a7, SYS_getvmstats
 544:	48f9                	li	a7,30
 ecall
 546:	00000073          	ecall
 ret
 54a:	8082                	ret

000000000000054c <setdisksched>:
.global setdisksched
setdisksched:
 li a7, SYS_setdisksched
 54c:	48fd                	li	a7,31
 ecall
 54e:	00000073          	ecall
 ret
 552:	8082                	ret

0000000000000554 <setfaileddisk>:
.global setfaileddisk
setfaileddisk:
 li a7, SYS_setfaileddisk
 554:	02000893          	li	a7,32
 ecall
 558:	00000073          	ecall
 ret
 55c:	8082                	ret

000000000000055e <setraidmode>:
.global setraidmode
setraidmode:
 li a7, SYS_setraidmode
 55e:	02100893          	li	a7,33
 ecall
 562:	00000073          	ecall
 ret
 566:	8082                	ret

0000000000000568 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 568:	1101                	addi	sp,sp,-32
 56a:	ec06                	sd	ra,24(sp)
 56c:	e822                	sd	s0,16(sp)
 56e:	1000                	addi	s0,sp,32
 570:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 574:	4605                	li	a2,1
 576:	fef40593          	addi	a1,s0,-17
 57a:	f0bff0ef          	jal	484 <write>
}
 57e:	60e2                	ld	ra,24(sp)
 580:	6442                	ld	s0,16(sp)
 582:	6105                	addi	sp,sp,32
 584:	8082                	ret

0000000000000586 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 586:	715d                	addi	sp,sp,-80
 588:	e486                	sd	ra,72(sp)
 58a:	e0a2                	sd	s0,64(sp)
 58c:	f84a                	sd	s2,48(sp)
 58e:	0880                	addi	s0,sp,80
 590:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if(sgn && xx < 0){
 592:	c299                	beqz	a3,598 <printint+0x12>
 594:	0805c363          	bltz	a1,61a <printint+0x94>
  neg = 0;
 598:	4881                	li	a7,0
 59a:	fb840693          	addi	a3,s0,-72
    x = -xx;
  } else {
    x = xx;
  }

  i = 0;
 59e:	4781                	li	a5,0
  do{
    buf[i++] = digits[x % base];
 5a0:	00000517          	auipc	a0,0x0
 5a4:	6a850513          	addi	a0,a0,1704 # c48 <digits>
 5a8:	883e                	mv	a6,a5
 5aa:	2785                	addiw	a5,a5,1
 5ac:	02c5f733          	remu	a4,a1,a2
 5b0:	972a                	add	a4,a4,a0
 5b2:	00074703          	lbu	a4,0(a4)
 5b6:	00e68023          	sb	a4,0(a3)
  }while((x /= base) != 0);
 5ba:	872e                	mv	a4,a1
 5bc:	02c5d5b3          	divu	a1,a1,a2
 5c0:	0685                	addi	a3,a3,1
 5c2:	fec773e3          	bgeu	a4,a2,5a8 <printint+0x22>
  if(neg)
 5c6:	00088b63          	beqz	a7,5dc <printint+0x56>
    buf[i++] = '-';
 5ca:	fd078793          	addi	a5,a5,-48
 5ce:	97a2                	add	a5,a5,s0
 5d0:	02d00713          	li	a4,45
 5d4:	fee78423          	sb	a4,-24(a5)
 5d8:	0028079b          	addiw	a5,a6,2

  while(--i >= 0)
 5dc:	02f05a63          	blez	a5,610 <printint+0x8a>
 5e0:	fc26                	sd	s1,56(sp)
 5e2:	f44e                	sd	s3,40(sp)
 5e4:	fb840713          	addi	a4,s0,-72
 5e8:	00f704b3          	add	s1,a4,a5
 5ec:	fff70993          	addi	s3,a4,-1
 5f0:	99be                	add	s3,s3,a5
 5f2:	37fd                	addiw	a5,a5,-1
 5f4:	1782                	slli	a5,a5,0x20
 5f6:	9381                	srli	a5,a5,0x20
 5f8:	40f989b3          	sub	s3,s3,a5
    putc(fd, buf[i]);
 5fc:	fff4c583          	lbu	a1,-1(s1)
 600:	854a                	mv	a0,s2
 602:	f67ff0ef          	jal	568 <putc>
  while(--i >= 0)
 606:	14fd                	addi	s1,s1,-1
 608:	ff349ae3          	bne	s1,s3,5fc <printint+0x76>
 60c:	74e2                	ld	s1,56(sp)
 60e:	79a2                	ld	s3,40(sp)
}
 610:	60a6                	ld	ra,72(sp)
 612:	6406                	ld	s0,64(sp)
 614:	7942                	ld	s2,48(sp)
 616:	6161                	addi	sp,sp,80
 618:	8082                	ret
    x = -xx;
 61a:	40b005b3          	neg	a1,a1
    neg = 1;
 61e:	4885                	li	a7,1
    x = -xx;
 620:	bfad                	j	59a <printint+0x14>

0000000000000622 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 622:	711d                	addi	sp,sp,-96
 624:	ec86                	sd	ra,88(sp)
 626:	e8a2                	sd	s0,80(sp)
 628:	e0ca                	sd	s2,64(sp)
 62a:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
 62c:	0005c903          	lbu	s2,0(a1)
 630:	28090663          	beqz	s2,8bc <vprintf+0x29a>
 634:	e4a6                	sd	s1,72(sp)
 636:	fc4e                	sd	s3,56(sp)
 638:	f852                	sd	s4,48(sp)
 63a:	f456                	sd	s5,40(sp)
 63c:	f05a                	sd	s6,32(sp)
 63e:	ec5e                	sd	s7,24(sp)
 640:	e862                	sd	s8,16(sp)
 642:	e466                	sd	s9,8(sp)
 644:	8b2a                	mv	s6,a0
 646:	8a2e                	mv	s4,a1
 648:	8bb2                	mv	s7,a2
  state = 0;
 64a:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
 64c:	4481                	li	s1,0
 64e:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
 650:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
 654:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
 658:	06c00c93          	li	s9,108
 65c:	a005                	j	67c <vprintf+0x5a>
        putc(fd, c0);
 65e:	85ca                	mv	a1,s2
 660:	855a                	mv	a0,s6
 662:	f07ff0ef          	jal	568 <putc>
 666:	a019                	j	66c <vprintf+0x4a>
    } else if(state == '%'){
 668:	03598263          	beq	s3,s5,68c <vprintf+0x6a>
  for(i = 0; fmt[i]; i++){
 66c:	2485                	addiw	s1,s1,1
 66e:	8726                	mv	a4,s1
 670:	009a07b3          	add	a5,s4,s1
 674:	0007c903          	lbu	s2,0(a5)
 678:	22090a63          	beqz	s2,8ac <vprintf+0x28a>
    c0 = fmt[i] & 0xff;
 67c:	0009079b          	sext.w	a5,s2
    if(state == 0){
 680:	fe0994e3          	bnez	s3,668 <vprintf+0x46>
      if(c0 == '%'){
 684:	fd579de3          	bne	a5,s5,65e <vprintf+0x3c>
        state = '%';
 688:	89be                	mv	s3,a5
 68a:	b7cd                	j	66c <vprintf+0x4a>
      if(c0) c1 = fmt[i+1] & 0xff;
 68c:	00ea06b3          	add	a3,s4,a4
 690:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
 694:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
 696:	c681                	beqz	a3,69e <vprintf+0x7c>
 698:	9752                	add	a4,a4,s4
 69a:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
 69e:	05878363          	beq	a5,s8,6e4 <vprintf+0xc2>
      } else if(c0 == 'l' && c1 == 'd'){
 6a2:	05978d63          	beq	a5,s9,6fc <vprintf+0xda>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
 6a6:	07500713          	li	a4,117
 6aa:	0ee78763          	beq	a5,a4,798 <vprintf+0x176>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
 6ae:	07800713          	li	a4,120
 6b2:	12e78963          	beq	a5,a4,7e4 <vprintf+0x1c2>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
 6b6:	07000713          	li	a4,112
 6ba:	14e78e63          	beq	a5,a4,816 <vprintf+0x1f4>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 'c'){
 6be:	06300713          	li	a4,99
 6c2:	18e78e63          	beq	a5,a4,85e <vprintf+0x23c>
        putc(fd, va_arg(ap, uint32));
      } else if(c0 == 's'){
 6c6:	07300713          	li	a4,115
 6ca:	1ae78463          	beq	a5,a4,872 <vprintf+0x250>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
 6ce:	02500713          	li	a4,37
 6d2:	04e79563          	bne	a5,a4,71c <vprintf+0xfa>
        putc(fd, '%');
 6d6:	02500593          	li	a1,37
 6da:	855a                	mv	a0,s6
 6dc:	e8dff0ef          	jal	568 <putc>
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 6e0:	4981                	li	s3,0
 6e2:	b769                	j	66c <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 10, 1);
 6e4:	008b8913          	addi	s2,s7,8
 6e8:	4685                	li	a3,1
 6ea:	4629                	li	a2,10
 6ec:	000ba583          	lw	a1,0(s7)
 6f0:	855a                	mv	a0,s6
 6f2:	e95ff0ef          	jal	586 <printint>
 6f6:	8bca                	mv	s7,s2
      state = 0;
 6f8:	4981                	li	s3,0
 6fa:	bf8d                	j	66c <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'd'){
 6fc:	06400793          	li	a5,100
 700:	02f68963          	beq	a3,a5,732 <vprintf+0x110>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 704:	06c00793          	li	a5,108
 708:	04f68263          	beq	a3,a5,74c <vprintf+0x12a>
      } else if(c0 == 'l' && c1 == 'u'){
 70c:	07500793          	li	a5,117
 710:	0af68063          	beq	a3,a5,7b0 <vprintf+0x18e>
      } else if(c0 == 'l' && c1 == 'x'){
 714:	07800793          	li	a5,120
 718:	0ef68263          	beq	a3,a5,7fc <vprintf+0x1da>
        putc(fd, '%');
 71c:	02500593          	li	a1,37
 720:	855a                	mv	a0,s6
 722:	e47ff0ef          	jal	568 <putc>
        putc(fd, c0);
 726:	85ca                	mv	a1,s2
 728:	855a                	mv	a0,s6
 72a:	e3fff0ef          	jal	568 <putc>
      state = 0;
 72e:	4981                	li	s3,0
 730:	bf35                	j	66c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 732:	008b8913          	addi	s2,s7,8
 736:	4685                	li	a3,1
 738:	4629                	li	a2,10
 73a:	000bb583          	ld	a1,0(s7)
 73e:	855a                	mv	a0,s6
 740:	e47ff0ef          	jal	586 <printint>
        i += 1;
 744:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 746:	8bca                	mv	s7,s2
      state = 0;
 748:	4981                	li	s3,0
        i += 1;
 74a:	b70d                	j	66c <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 74c:	06400793          	li	a5,100
 750:	02f60763          	beq	a2,a5,77e <vprintf+0x15c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
 754:	07500793          	li	a5,117
 758:	06f60963          	beq	a2,a5,7ca <vprintf+0x1a8>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
 75c:	07800793          	li	a5,120
 760:	faf61ee3          	bne	a2,a5,71c <vprintf+0xfa>
        printint(fd, va_arg(ap, uint64), 16, 0);
 764:	008b8913          	addi	s2,s7,8
 768:	4681                	li	a3,0
 76a:	4641                	li	a2,16
 76c:	000bb583          	ld	a1,0(s7)
 770:	855a                	mv	a0,s6
 772:	e15ff0ef          	jal	586 <printint>
        i += 2;
 776:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 778:	8bca                	mv	s7,s2
      state = 0;
 77a:	4981                	li	s3,0
        i += 2;
 77c:	bdc5                	j	66c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 77e:	008b8913          	addi	s2,s7,8
 782:	4685                	li	a3,1
 784:	4629                	li	a2,10
 786:	000bb583          	ld	a1,0(s7)
 78a:	855a                	mv	a0,s6
 78c:	dfbff0ef          	jal	586 <printint>
        i += 2;
 790:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 792:	8bca                	mv	s7,s2
      state = 0;
 794:	4981                	li	s3,0
        i += 2;
 796:	bdd9                	j	66c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 10, 0);
 798:	008b8913          	addi	s2,s7,8
 79c:	4681                	li	a3,0
 79e:	4629                	li	a2,10
 7a0:	000be583          	lwu	a1,0(s7)
 7a4:	855a                	mv	a0,s6
 7a6:	de1ff0ef          	jal	586 <printint>
 7aa:	8bca                	mv	s7,s2
      state = 0;
 7ac:	4981                	li	s3,0
 7ae:	bd7d                	j	66c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 7b0:	008b8913          	addi	s2,s7,8
 7b4:	4681                	li	a3,0
 7b6:	4629                	li	a2,10
 7b8:	000bb583          	ld	a1,0(s7)
 7bc:	855a                	mv	a0,s6
 7be:	dc9ff0ef          	jal	586 <printint>
        i += 1;
 7c2:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 7c4:	8bca                	mv	s7,s2
      state = 0;
 7c6:	4981                	li	s3,0
        i += 1;
 7c8:	b555                	j	66c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 7ca:	008b8913          	addi	s2,s7,8
 7ce:	4681                	li	a3,0
 7d0:	4629                	li	a2,10
 7d2:	000bb583          	ld	a1,0(s7)
 7d6:	855a                	mv	a0,s6
 7d8:	dafff0ef          	jal	586 <printint>
        i += 2;
 7dc:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 7de:	8bca                	mv	s7,s2
      state = 0;
 7e0:	4981                	li	s3,0
        i += 2;
 7e2:	b569                	j	66c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 16, 0);
 7e4:	008b8913          	addi	s2,s7,8
 7e8:	4681                	li	a3,0
 7ea:	4641                	li	a2,16
 7ec:	000be583          	lwu	a1,0(s7)
 7f0:	855a                	mv	a0,s6
 7f2:	d95ff0ef          	jal	586 <printint>
 7f6:	8bca                	mv	s7,s2
      state = 0;
 7f8:	4981                	li	s3,0
 7fa:	bd8d                	j	66c <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 16, 0);
 7fc:	008b8913          	addi	s2,s7,8
 800:	4681                	li	a3,0
 802:	4641                	li	a2,16
 804:	000bb583          	ld	a1,0(s7)
 808:	855a                	mv	a0,s6
 80a:	d7dff0ef          	jal	586 <printint>
        i += 1;
 80e:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 810:	8bca                	mv	s7,s2
      state = 0;
 812:	4981                	li	s3,0
        i += 1;
 814:	bda1                	j	66c <vprintf+0x4a>
 816:	e06a                	sd	s10,0(sp)
        printptr(fd, va_arg(ap, uint64));
 818:	008b8d13          	addi	s10,s7,8
 81c:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 820:	03000593          	li	a1,48
 824:	855a                	mv	a0,s6
 826:	d43ff0ef          	jal	568 <putc>
  putc(fd, 'x');
 82a:	07800593          	li	a1,120
 82e:	855a                	mv	a0,s6
 830:	d39ff0ef          	jal	568 <putc>
 834:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 836:	00000b97          	auipc	s7,0x0
 83a:	412b8b93          	addi	s7,s7,1042 # c48 <digits>
 83e:	03c9d793          	srli	a5,s3,0x3c
 842:	97de                	add	a5,a5,s7
 844:	0007c583          	lbu	a1,0(a5)
 848:	855a                	mv	a0,s6
 84a:	d1fff0ef          	jal	568 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 84e:	0992                	slli	s3,s3,0x4
 850:	397d                	addiw	s2,s2,-1
 852:	fe0916e3          	bnez	s2,83e <vprintf+0x21c>
        printptr(fd, va_arg(ap, uint64));
 856:	8bea                	mv	s7,s10
      state = 0;
 858:	4981                	li	s3,0
 85a:	6d02                	ld	s10,0(sp)
 85c:	bd01                	j	66c <vprintf+0x4a>
        putc(fd, va_arg(ap, uint32));
 85e:	008b8913          	addi	s2,s7,8
 862:	000bc583          	lbu	a1,0(s7)
 866:	855a                	mv	a0,s6
 868:	d01ff0ef          	jal	568 <putc>
 86c:	8bca                	mv	s7,s2
      state = 0;
 86e:	4981                	li	s3,0
 870:	bbf5                	j	66c <vprintf+0x4a>
        if((s = va_arg(ap, char*)) == 0)
 872:	008b8993          	addi	s3,s7,8
 876:	000bb903          	ld	s2,0(s7)
 87a:	00090f63          	beqz	s2,898 <vprintf+0x276>
        for(; *s; s++)
 87e:	00094583          	lbu	a1,0(s2)
 882:	c195                	beqz	a1,8a6 <vprintf+0x284>
          putc(fd, *s);
 884:	855a                	mv	a0,s6
 886:	ce3ff0ef          	jal	568 <putc>
        for(; *s; s++)
 88a:	0905                	addi	s2,s2,1
 88c:	00094583          	lbu	a1,0(s2)
 890:	f9f5                	bnez	a1,884 <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
 892:	8bce                	mv	s7,s3
      state = 0;
 894:	4981                	li	s3,0
 896:	bbd9                	j	66c <vprintf+0x4a>
          s = "(null)";
 898:	00000917          	auipc	s2,0x0
 89c:	3a890913          	addi	s2,s2,936 # c40 <malloc+0x29c>
        for(; *s; s++)
 8a0:	02800593          	li	a1,40
 8a4:	b7c5                	j	884 <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
 8a6:	8bce                	mv	s7,s3
      state = 0;
 8a8:	4981                	li	s3,0
 8aa:	b3c9                	j	66c <vprintf+0x4a>
 8ac:	64a6                	ld	s1,72(sp)
 8ae:	79e2                	ld	s3,56(sp)
 8b0:	7a42                	ld	s4,48(sp)
 8b2:	7aa2                	ld	s5,40(sp)
 8b4:	7b02                	ld	s6,32(sp)
 8b6:	6be2                	ld	s7,24(sp)
 8b8:	6c42                	ld	s8,16(sp)
 8ba:	6ca2                	ld	s9,8(sp)
    }
  }
}
 8bc:	60e6                	ld	ra,88(sp)
 8be:	6446                	ld	s0,80(sp)
 8c0:	6906                	ld	s2,64(sp)
 8c2:	6125                	addi	sp,sp,96
 8c4:	8082                	ret

00000000000008c6 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 8c6:	715d                	addi	sp,sp,-80
 8c8:	ec06                	sd	ra,24(sp)
 8ca:	e822                	sd	s0,16(sp)
 8cc:	1000                	addi	s0,sp,32
 8ce:	e010                	sd	a2,0(s0)
 8d0:	e414                	sd	a3,8(s0)
 8d2:	e818                	sd	a4,16(s0)
 8d4:	ec1c                	sd	a5,24(s0)
 8d6:	03043023          	sd	a6,32(s0)
 8da:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 8de:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 8e2:	8622                	mv	a2,s0
 8e4:	d3fff0ef          	jal	622 <vprintf>
}
 8e8:	60e2                	ld	ra,24(sp)
 8ea:	6442                	ld	s0,16(sp)
 8ec:	6161                	addi	sp,sp,80
 8ee:	8082                	ret

00000000000008f0 <printf>:

void
printf(const char *fmt, ...)
{
 8f0:	711d                	addi	sp,sp,-96
 8f2:	ec06                	sd	ra,24(sp)
 8f4:	e822                	sd	s0,16(sp)
 8f6:	1000                	addi	s0,sp,32
 8f8:	e40c                	sd	a1,8(s0)
 8fa:	e810                	sd	a2,16(s0)
 8fc:	ec14                	sd	a3,24(s0)
 8fe:	f018                	sd	a4,32(s0)
 900:	f41c                	sd	a5,40(s0)
 902:	03043823          	sd	a6,48(s0)
 906:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 90a:	00840613          	addi	a2,s0,8
 90e:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 912:	85aa                	mv	a1,a0
 914:	4505                	li	a0,1
 916:	d0dff0ef          	jal	622 <vprintf>
}
 91a:	60e2                	ld	ra,24(sp)
 91c:	6442                	ld	s0,16(sp)
 91e:	6125                	addi	sp,sp,96
 920:	8082                	ret

0000000000000922 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 922:	1141                	addi	sp,sp,-16
 924:	e422                	sd	s0,8(sp)
 926:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
 928:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 92c:	00000797          	auipc	a5,0x0
 930:	6d47b783          	ld	a5,1748(a5) # 1000 <freep>
 934:	a02d                	j	95e <free+0x3c>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
 936:	4618                	lw	a4,8(a2)
 938:	9f2d                	addw	a4,a4,a1
 93a:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 93e:	6398                	ld	a4,0(a5)
 940:	6310                	ld	a2,0(a4)
 942:	a83d                	j	980 <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
 944:	ff852703          	lw	a4,-8(a0)
 948:	9f31                	addw	a4,a4,a2
 94a:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 94c:	ff053683          	ld	a3,-16(a0)
 950:	a091                	j	994 <free+0x72>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 952:	6398                	ld	a4,0(a5)
 954:	00e7e463          	bltu	a5,a4,95c <free+0x3a>
 958:	00e6ea63          	bltu	a3,a4,96c <free+0x4a>
{
 95c:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 95e:	fed7fae3          	bgeu	a5,a3,952 <free+0x30>
 962:	6398                	ld	a4,0(a5)
 964:	00e6e463          	bltu	a3,a4,96c <free+0x4a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 968:	fee7eae3          	bltu	a5,a4,95c <free+0x3a>
  if(bp + bp->s.size == p->s.ptr){
 96c:	ff852583          	lw	a1,-8(a0)
 970:	6390                	ld	a2,0(a5)
 972:	02059813          	slli	a6,a1,0x20
 976:	01c85713          	srli	a4,a6,0x1c
 97a:	9736                	add	a4,a4,a3
 97c:	fae60de3          	beq	a2,a4,936 <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
 980:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
 984:	4790                	lw	a2,8(a5)
 986:	02061593          	slli	a1,a2,0x20
 98a:	01c5d713          	srli	a4,a1,0x1c
 98e:	973e                	add	a4,a4,a5
 990:	fae68ae3          	beq	a3,a4,944 <free+0x22>
    p->s.ptr = bp->s.ptr;
 994:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 996:	00000717          	auipc	a4,0x0
 99a:	66f73523          	sd	a5,1642(a4) # 1000 <freep>
}
 99e:	6422                	ld	s0,8(sp)
 9a0:	0141                	addi	sp,sp,16
 9a2:	8082                	ret

00000000000009a4 <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 9a4:	7139                	addi	sp,sp,-64
 9a6:	fc06                	sd	ra,56(sp)
 9a8:	f822                	sd	s0,48(sp)
 9aa:	f426                	sd	s1,40(sp)
 9ac:	ec4e                	sd	s3,24(sp)
 9ae:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 9b0:	02051493          	slli	s1,a0,0x20
 9b4:	9081                	srli	s1,s1,0x20
 9b6:	04bd                	addi	s1,s1,15
 9b8:	8091                	srli	s1,s1,0x4
 9ba:	0014899b          	addiw	s3,s1,1
 9be:	0485                	addi	s1,s1,1
  if((prevp = freep) == 0){
 9c0:	00000517          	auipc	a0,0x0
 9c4:	64053503          	ld	a0,1600(a0) # 1000 <freep>
 9c8:	c915                	beqz	a0,9fc <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 9ca:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 9cc:	4798                	lw	a4,8(a5)
 9ce:	08977a63          	bgeu	a4,s1,a62 <malloc+0xbe>
 9d2:	f04a                	sd	s2,32(sp)
 9d4:	e852                	sd	s4,16(sp)
 9d6:	e456                	sd	s5,8(sp)
 9d8:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
 9da:	8a4e                	mv	s4,s3
 9dc:	0009871b          	sext.w	a4,s3
 9e0:	6685                	lui	a3,0x1
 9e2:	00d77363          	bgeu	a4,a3,9e8 <malloc+0x44>
 9e6:	6a05                	lui	s4,0x1
 9e8:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 9ec:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 9f0:	00000917          	auipc	s2,0x0
 9f4:	61090913          	addi	s2,s2,1552 # 1000 <freep>
  if(p == SBRK_ERROR)
 9f8:	5afd                	li	s5,-1
 9fa:	a081                	j	a3a <malloc+0x96>
 9fc:	f04a                	sd	s2,32(sp)
 9fe:	e852                	sd	s4,16(sp)
 a00:	e456                	sd	s5,8(sp)
 a02:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 a04:	00000797          	auipc	a5,0x0
 a08:	60c78793          	addi	a5,a5,1548 # 1010 <base>
 a0c:	00000717          	auipc	a4,0x0
 a10:	5ef73a23          	sd	a5,1524(a4) # 1000 <freep>
 a14:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 a16:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
 a1a:	b7c1                	j	9da <malloc+0x36>
        prevp->s.ptr = p->s.ptr;
 a1c:	6398                	ld	a4,0(a5)
 a1e:	e118                	sd	a4,0(a0)
 a20:	a8a9                	j	a7a <malloc+0xd6>
  hp->s.size = nu;
 a22:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
 a26:	0541                	addi	a0,a0,16
 a28:	efbff0ef          	jal	922 <free>
  return freep;
 a2c:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
 a30:	c12d                	beqz	a0,a92 <malloc+0xee>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 a32:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 a34:	4798                	lw	a4,8(a5)
 a36:	02977263          	bgeu	a4,s1,a5a <malloc+0xb6>
    if(p == freep)
 a3a:	00093703          	ld	a4,0(s2)
 a3e:	853e                	mv	a0,a5
 a40:	fef719e3          	bne	a4,a5,a32 <malloc+0x8e>
  p = sbrk(nu * sizeof(Header));
 a44:	8552                	mv	a0,s4
 a46:	9ebff0ef          	jal	430 <sbrk>
  if(p == SBRK_ERROR)
 a4a:	fd551ce3          	bne	a0,s5,a22 <malloc+0x7e>
        return 0;
 a4e:	4501                	li	a0,0
 a50:	7902                	ld	s2,32(sp)
 a52:	6a42                	ld	s4,16(sp)
 a54:	6aa2                	ld	s5,8(sp)
 a56:	6b02                	ld	s6,0(sp)
 a58:	a03d                	j	a86 <malloc+0xe2>
 a5a:	7902                	ld	s2,32(sp)
 a5c:	6a42                	ld	s4,16(sp)
 a5e:	6aa2                	ld	s5,8(sp)
 a60:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
 a62:	fae48de3          	beq	s1,a4,a1c <malloc+0x78>
        p->s.size -= nunits;
 a66:	4137073b          	subw	a4,a4,s3
 a6a:	c798                	sw	a4,8(a5)
        p += p->s.size;
 a6c:	02071693          	slli	a3,a4,0x20
 a70:	01c6d713          	srli	a4,a3,0x1c
 a74:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 a76:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 a7a:	00000717          	auipc	a4,0x0
 a7e:	58a73323          	sd	a0,1414(a4) # 1000 <freep>
      return (void*)(p + 1);
 a82:	01078513          	addi	a0,a5,16
  }
}
 a86:	70e2                	ld	ra,56(sp)
 a88:	7442                	ld	s0,48(sp)
 a8a:	74a2                	ld	s1,40(sp)
 a8c:	69e2                	ld	s3,24(sp)
 a8e:	6121                	addi	sp,sp,64
 a90:	8082                	ret
 a92:	7902                	ld	s2,32(sp)
 a94:	6a42                	ld	s4,16(sp)
 a96:	6aa2                	ld	s5,8(sp)
 a98:	6b02                	ld	s6,0(sp)
 a9a:	b7f5                	j	a86 <malloc+0xe2>
