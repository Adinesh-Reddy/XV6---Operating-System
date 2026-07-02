
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
_entry:
        # set up a stack for C.
        # stack0 is declared in start.c,
        # with a 4096-byte stack per CPU.
        # sp = stack0 + ((hartid + 1) * 4096)
        la sp, stack0
    80000000:	00009117          	auipc	sp,0x9
    80000004:	a0010113          	addi	sp,sp,-1536 # 80008a00 <stack0>
        li a0, 1024*4
    80000008:	6505                	lui	a0,0x1
        csrr a1, mhartid
    8000000a:	f14025f3          	csrr	a1,mhartid
        addi a1, a1, 1
    8000000e:	0585                	addi	a1,a1,1
        mul a0, a0, a1
    80000010:	02b50533          	mul	a0,a0,a1
        add sp, sp, a0
    80000014:	912a                	add	sp,sp,a0
        # jump to start() in start.c
        call start
    80000016:	04a000ef          	jal	80000060 <start>

000000008000001a <spin>:
spin:
        j spin
    8000001a:	a001                	j	8000001a <spin>

000000008000001c <timerinit>:
}

// ask each hart to generate timer interrupts.
void
timerinit()
{
    8000001c:	1141                	addi	sp,sp,-16
    8000001e:	e422                	sd	s0,8(sp)
    80000020:	0800                	addi	s0,sp,16
#define MIE_STIE (1L << 5)  // supervisor timer
static inline uint64
r_mie()
{
  uint64 x;
  asm volatile("csrr %0, mie" : "=r" (x) );
    80000022:	304027f3          	csrr	a5,mie
  // enable supervisor-mode timer interrupts.
  w_mie(r_mie() | MIE_STIE);
    80000026:	0207e793          	ori	a5,a5,32
}

static inline void 
w_mie(uint64 x)
{
  asm volatile("csrw mie, %0" : : "r" (x));
    8000002a:	30479073          	csrw	mie,a5
static inline uint64
r_menvcfg()
{
  uint64 x;
  // asm volatile("csrr %0, menvcfg" : "=r" (x) );
  asm volatile("csrr %0, 0x30a" : "=r" (x) );
    8000002e:	30a027f3          	csrr	a5,0x30a
  
  // enable the sstc extension (i.e. stimecmp).
  w_menvcfg(r_menvcfg() | (1L << 63)); 
    80000032:	577d                	li	a4,-1
    80000034:	177e                	slli	a4,a4,0x3f
    80000036:	8fd9                	or	a5,a5,a4

static inline void 
w_menvcfg(uint64 x)
{
  // asm volatile("csrw menvcfg, %0" : : "r" (x));
  asm volatile("csrw 0x30a, %0" : : "r" (x));
    80000038:	30a79073          	csrw	0x30a,a5

static inline uint64
r_mcounteren()
{
  uint64 x;
  asm volatile("csrr %0, mcounteren" : "=r" (x) );
    8000003c:	306027f3          	csrr	a5,mcounteren
  
  // allow supervisor to use stimecmp and time.
  w_mcounteren(r_mcounteren() | 2);
    80000040:	0027e793          	ori	a5,a5,2
  asm volatile("csrw mcounteren, %0" : : "r" (x));
    80000044:	30679073          	csrw	mcounteren,a5
// machine-mode cycle counter
static inline uint64
r_time()
{
  uint64 x;
  asm volatile("csrr %0, time" : "=r" (x) );
    80000048:	c01027f3          	rdtime	a5
  
  // ask for the very first timer interrupt.
  w_stimecmp(r_time() + 1000000);
    8000004c:	000f4737          	lui	a4,0xf4
    80000050:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80000054:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r" (x));
    80000056:	14d79073          	csrw	stimecmp,a5
}
    8000005a:	6422                	ld	s0,8(sp)
    8000005c:	0141                	addi	sp,sp,16
    8000005e:	8082                	ret

0000000080000060 <start>:
{
    80000060:	1141                	addi	sp,sp,-16
    80000062:	e406                	sd	ra,8(sp)
    80000064:	e022                	sd	s0,0(sp)
    80000066:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    80000068:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    8000006c:	7779                	lui	a4,0xffffe
    8000006e:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7fbd9aa7>
    80000072:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    80000074:	6705                	lui	a4,0x1
    80000076:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    8000007a:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r" (x));
    8000007c:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r" (x));
    80000080:	00001797          	auipc	a5,0x1
    80000084:	2f278793          	addi	a5,a5,754 # 80001372 <main>
    80000088:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r" (x));
    8000008c:	4781                	li	a5,0
    8000008e:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r" (x));
    80000092:	67c1                	lui	a5,0x10
    80000094:	17fd                	addi	a5,a5,-1 # ffff <_entry-0x7fff0001>
    80000096:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r" (x));
    8000009a:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r" (x) );
    8000009e:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE);
    800000a2:	2207e793          	ori	a5,a5,544
  asm volatile("csrw sie, %0" : : "r" (x));
    800000a6:	10479073          	csrw	sie,a5
  asm volatile("csrw pmpaddr0, %0" : : "r" (x));
    800000aa:	57fd                	li	a5,-1
    800000ac:	83a9                	srli	a5,a5,0xa
    800000ae:	3b079073          	csrw	pmpaddr0,a5
  asm volatile("csrw pmpcfg0, %0" : : "r" (x));
    800000b2:	47bd                	li	a5,15
    800000b4:	3a079073          	csrw	pmpcfg0,a5
  timerinit();
    800000b8:	f65ff0ef          	jal	8000001c <timerinit>
  asm volatile("csrr %0, mhartid" : "=r" (x) );
    800000bc:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    800000c0:	2781                	sext.w	a5,a5
}

static inline void 
w_tp(uint64 x)
{
  asm volatile("mv tp, %0" : : "r" (x));
    800000c2:	823e                	mv	tp,a5
  asm volatile("mret");
    800000c4:	30200073          	mret
}
    800000c8:	60a2                	ld	ra,8(sp)
    800000ca:	6402                	ld	s0,0(sp)
    800000cc:	0141                	addi	sp,sp,16
    800000ce:	8082                	ret

00000000800000d0 <consolewrite>:
// user write() system calls to the console go here.
// uses sleep() and UART interrupts.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    800000d0:	7119                	addi	sp,sp,-128
    800000d2:	fc86                	sd	ra,120(sp)
    800000d4:	f8a2                	sd	s0,112(sp)
    800000d6:	f4a6                	sd	s1,104(sp)
    800000d8:	0100                	addi	s0,sp,128
  char buf[32]; // move batches from user space to uart.
  int i = 0;

  while(i < n){
    800000da:	06c05a63          	blez	a2,8000014e <consolewrite+0x7e>
    800000de:	f0ca                	sd	s2,96(sp)
    800000e0:	ecce                	sd	s3,88(sp)
    800000e2:	e8d2                	sd	s4,80(sp)
    800000e4:	e4d6                	sd	s5,72(sp)
    800000e6:	e0da                	sd	s6,64(sp)
    800000e8:	fc5e                	sd	s7,56(sp)
    800000ea:	f862                	sd	s8,48(sp)
    800000ec:	f466                	sd	s9,40(sp)
    800000ee:	8aaa                	mv	s5,a0
    800000f0:	8b2e                	mv	s6,a1
    800000f2:	8a32                	mv	s4,a2
  int i = 0;
    800000f4:	4481                	li	s1,0
    int nn = sizeof(buf);
    if(nn > n - i)
    800000f6:	02000c13          	li	s8,32
    800000fa:	02000c93          	li	s9,32
      nn = n - i;
    if(either_copyin(buf, user_src, src+i, nn) == -1)
    800000fe:	5bfd                	li	s7,-1
    80000100:	a035                	j	8000012c <consolewrite+0x5c>
    if(nn > n - i)
    80000102:	0009099b          	sext.w	s3,s2
    if(either_copyin(buf, user_src, src+i, nn) == -1)
    80000106:	86ce                	mv	a3,s3
    80000108:	01648633          	add	a2,s1,s6
    8000010c:	85d6                	mv	a1,s5
    8000010e:	f8040513          	addi	a0,s0,-128
    80000112:	2b5020ef          	jal	80002bc6 <either_copyin>
    80000116:	03750e63          	beq	a0,s7,80000152 <consolewrite+0x82>
      break;
    uartwrite(buf, nn);
    8000011a:	85ce                	mv	a1,s3
    8000011c:	f8040513          	addi	a0,s0,-128
    80000120:	778000ef          	jal	80000898 <uartwrite>
    i += nn;
    80000124:	009904bb          	addw	s1,s2,s1
  while(i < n){
    80000128:	0144da63          	bge	s1,s4,8000013c <consolewrite+0x6c>
    if(nn > n - i)
    8000012c:	409a093b          	subw	s2,s4,s1
    80000130:	0009079b          	sext.w	a5,s2
    80000134:	fcfc57e3          	bge	s8,a5,80000102 <consolewrite+0x32>
    80000138:	8966                	mv	s2,s9
    8000013a:	b7e1                	j	80000102 <consolewrite+0x32>
    8000013c:	7906                	ld	s2,96(sp)
    8000013e:	69e6                	ld	s3,88(sp)
    80000140:	6a46                	ld	s4,80(sp)
    80000142:	6aa6                	ld	s5,72(sp)
    80000144:	6b06                	ld	s6,64(sp)
    80000146:	7be2                	ld	s7,56(sp)
    80000148:	7c42                	ld	s8,48(sp)
    8000014a:	7ca2                	ld	s9,40(sp)
    8000014c:	a819                	j	80000162 <consolewrite+0x92>
  int i = 0;
    8000014e:	4481                	li	s1,0
    80000150:	a809                	j	80000162 <consolewrite+0x92>
    80000152:	7906                	ld	s2,96(sp)
    80000154:	69e6                	ld	s3,88(sp)
    80000156:	6a46                	ld	s4,80(sp)
    80000158:	6aa6                	ld	s5,72(sp)
    8000015a:	6b06                	ld	s6,64(sp)
    8000015c:	7be2                	ld	s7,56(sp)
    8000015e:	7c42                	ld	s8,48(sp)
    80000160:	7ca2                	ld	s9,40(sp)
  }

  return i;
}
    80000162:	8526                	mv	a0,s1
    80000164:	70e6                	ld	ra,120(sp)
    80000166:	7446                	ld	s0,112(sp)
    80000168:	74a6                	ld	s1,104(sp)
    8000016a:	6109                	addi	sp,sp,128
    8000016c:	8082                	ret

000000008000016e <consoleread>:
// user_dst indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    8000016e:	711d                	addi	sp,sp,-96
    80000170:	ec86                	sd	ra,88(sp)
    80000172:	e8a2                	sd	s0,80(sp)
    80000174:	e4a6                	sd	s1,72(sp)
    80000176:	e0ca                	sd	s2,64(sp)
    80000178:	fc4e                	sd	s3,56(sp)
    8000017a:	f852                	sd	s4,48(sp)
    8000017c:	f456                	sd	s5,40(sp)
    8000017e:	f05a                	sd	s6,32(sp)
    80000180:	1080                	addi	s0,sp,96
    80000182:	8aaa                	mv	s5,a0
    80000184:	8a2e                	mv	s4,a1
    80000186:	89b2                	mv	s3,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    80000188:	00060b1b          	sext.w	s6,a2
  acquire(&cons.lock);
    8000018c:	00011517          	auipc	a0,0x11
    80000190:	87450513          	addi	a0,a0,-1932 # 80010a00 <cons>
    80000194:	771000ef          	jal	80001104 <acquire>
  while(n > 0){
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while(cons.r == cons.w){
    80000198:	00011497          	auipc	s1,0x11
    8000019c:	86848493          	addi	s1,s1,-1944 # 80010a00 <cons>
      if(killed(myproc())){
        release(&cons.lock);
        return -1;
      }
      sleep(&cons.r, &cons.lock);
    800001a0:	00011917          	auipc	s2,0x11
    800001a4:	8f890913          	addi	s2,s2,-1800 # 80010a98 <cons+0x98>
  while(n > 0){
    800001a8:	0b305d63          	blez	s3,80000262 <consoleread+0xf4>
    while(cons.r == cons.w){
    800001ac:	0984a783          	lw	a5,152(s1)
    800001b0:	09c4a703          	lw	a4,156(s1)
    800001b4:	0af71263          	bne	a4,a5,80000258 <consoleread+0xea>
      if(killed(myproc())){
    800001b8:	667010ef          	jal	8000201e <myproc>
    800001bc:	05b020ef          	jal	80002a16 <killed>
    800001c0:	e12d                	bnez	a0,80000222 <consoleread+0xb4>
      sleep(&cons.r, &cons.lock);
    800001c2:	85a6                	mv	a1,s1
    800001c4:	854a                	mv	a0,s2
    800001c6:	618020ef          	jal	800027de <sleep>
    while(cons.r == cons.w){
    800001ca:	0984a783          	lw	a5,152(s1)
    800001ce:	09c4a703          	lw	a4,156(s1)
    800001d2:	fef703e3          	beq	a4,a5,800001b8 <consoleread+0x4a>
    800001d6:	ec5e                	sd	s7,24(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    800001d8:	00011717          	auipc	a4,0x11
    800001dc:	82870713          	addi	a4,a4,-2008 # 80010a00 <cons>
    800001e0:	0017869b          	addiw	a3,a5,1
    800001e4:	08d72c23          	sw	a3,152(a4)
    800001e8:	07f7f693          	andi	a3,a5,127
    800001ec:	9736                	add	a4,a4,a3
    800001ee:	01874703          	lbu	a4,24(a4)
    800001f2:	00070b9b          	sext.w	s7,a4

    if(c == C('D')){  // end-of-file
    800001f6:	4691                	li	a3,4
    800001f8:	04db8663          	beq	s7,a3,80000244 <consoleread+0xd6>
      }
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    800001fc:	fae407a3          	sb	a4,-81(s0)
    if(either_copyout(user_dst, dst, &cbuf, 1) == -1)
    80000200:	4685                	li	a3,1
    80000202:	faf40613          	addi	a2,s0,-81
    80000206:	85d2                	mv	a1,s4
    80000208:	8556                	mv	a0,s5
    8000020a:	173020ef          	jal	80002b7c <either_copyout>
    8000020e:	57fd                	li	a5,-1
    80000210:	04f50863          	beq	a0,a5,80000260 <consoleread+0xf2>
      break;

    dst++;
    80000214:	0a05                	addi	s4,s4,1
    --n;
    80000216:	39fd                	addiw	s3,s3,-1

    if(c == '\n'){
    80000218:	47a9                	li	a5,10
    8000021a:	04fb8d63          	beq	s7,a5,80000274 <consoleread+0x106>
    8000021e:	6be2                	ld	s7,24(sp)
    80000220:	b761                	j	800001a8 <consoleread+0x3a>
        release(&cons.lock);
    80000222:	00010517          	auipc	a0,0x10
    80000226:	7de50513          	addi	a0,a0,2014 # 80010a00 <cons>
    8000022a:	773000ef          	jal	8000119c <release>
        return -1;
    8000022e:	557d                	li	a0,-1
    }
  }
  release(&cons.lock);

  return target - n;
}
    80000230:	60e6                	ld	ra,88(sp)
    80000232:	6446                	ld	s0,80(sp)
    80000234:	64a6                	ld	s1,72(sp)
    80000236:	6906                	ld	s2,64(sp)
    80000238:	79e2                	ld	s3,56(sp)
    8000023a:	7a42                	ld	s4,48(sp)
    8000023c:	7aa2                	ld	s5,40(sp)
    8000023e:	7b02                	ld	s6,32(sp)
    80000240:	6125                	addi	sp,sp,96
    80000242:	8082                	ret
      if(n < target){
    80000244:	0009871b          	sext.w	a4,s3
    80000248:	01677a63          	bgeu	a4,s6,8000025c <consoleread+0xee>
        cons.r--;
    8000024c:	00011717          	auipc	a4,0x11
    80000250:	84f72623          	sw	a5,-1972(a4) # 80010a98 <cons+0x98>
    80000254:	6be2                	ld	s7,24(sp)
    80000256:	a031                	j	80000262 <consoleread+0xf4>
    80000258:	ec5e                	sd	s7,24(sp)
    8000025a:	bfbd                	j	800001d8 <consoleread+0x6a>
    8000025c:	6be2                	ld	s7,24(sp)
    8000025e:	a011                	j	80000262 <consoleread+0xf4>
    80000260:	6be2                	ld	s7,24(sp)
  release(&cons.lock);
    80000262:	00010517          	auipc	a0,0x10
    80000266:	79e50513          	addi	a0,a0,1950 # 80010a00 <cons>
    8000026a:	733000ef          	jal	8000119c <release>
  return target - n;
    8000026e:	413b053b          	subw	a0,s6,s3
    80000272:	bf7d                	j	80000230 <consoleread+0xc2>
    80000274:	6be2                	ld	s7,24(sp)
    80000276:	b7f5                	j	80000262 <consoleread+0xf4>

0000000080000278 <consputc>:
{
    80000278:	1141                	addi	sp,sp,-16
    8000027a:	e406                	sd	ra,8(sp)
    8000027c:	e022                	sd	s0,0(sp)
    8000027e:	0800                	addi	s0,sp,16
  if(c == BACKSPACE){
    80000280:	10000793          	li	a5,256
    80000284:	00f50863          	beq	a0,a5,80000294 <consputc+0x1c>
    uartputc_sync(c);
    80000288:	6a4000ef          	jal	8000092c <uartputc_sync>
}
    8000028c:	60a2                	ld	ra,8(sp)
    8000028e:	6402                	ld	s0,0(sp)
    80000290:	0141                	addi	sp,sp,16
    80000292:	8082                	ret
    uartputc_sync('\b'); uartputc_sync(' '); uartputc_sync('\b');
    80000294:	4521                	li	a0,8
    80000296:	696000ef          	jal	8000092c <uartputc_sync>
    8000029a:	02000513          	li	a0,32
    8000029e:	68e000ef          	jal	8000092c <uartputc_sync>
    800002a2:	4521                	li	a0,8
    800002a4:	688000ef          	jal	8000092c <uartputc_sync>
    800002a8:	b7d5                	j	8000028c <consputc+0x14>

00000000800002aa <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    800002aa:	1101                	addi	sp,sp,-32
    800002ac:	ec06                	sd	ra,24(sp)
    800002ae:	e822                	sd	s0,16(sp)
    800002b0:	e426                	sd	s1,8(sp)
    800002b2:	1000                	addi	s0,sp,32
    800002b4:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    800002b6:	00010517          	auipc	a0,0x10
    800002ba:	74a50513          	addi	a0,a0,1866 # 80010a00 <cons>
    800002be:	647000ef          	jal	80001104 <acquire>

  switch(c){
    800002c2:	47d5                	li	a5,21
    800002c4:	08f48f63          	beq	s1,a5,80000362 <consoleintr+0xb8>
    800002c8:	0297c563          	blt	a5,s1,800002f2 <consoleintr+0x48>
    800002cc:	47a1                	li	a5,8
    800002ce:	0ef48463          	beq	s1,a5,800003b6 <consoleintr+0x10c>
    800002d2:	47c1                	li	a5,16
    800002d4:	10f49563          	bne	s1,a5,800003de <consoleintr+0x134>
  case C('P'):  // Print process list.
    procdump();
    800002d8:	139020ef          	jal	80002c10 <procdump>
      }
    }
    break;
  }
  
  release(&cons.lock);
    800002dc:	00010517          	auipc	a0,0x10
    800002e0:	72450513          	addi	a0,a0,1828 # 80010a00 <cons>
    800002e4:	6b9000ef          	jal	8000119c <release>
}
    800002e8:	60e2                	ld	ra,24(sp)
    800002ea:	6442                	ld	s0,16(sp)
    800002ec:	64a2                	ld	s1,8(sp)
    800002ee:	6105                	addi	sp,sp,32
    800002f0:	8082                	ret
  switch(c){
    800002f2:	07f00793          	li	a5,127
    800002f6:	0cf48063          	beq	s1,a5,800003b6 <consoleintr+0x10c>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    800002fa:	00010717          	auipc	a4,0x10
    800002fe:	70670713          	addi	a4,a4,1798 # 80010a00 <cons>
    80000302:	0a072783          	lw	a5,160(a4)
    80000306:	09872703          	lw	a4,152(a4)
    8000030a:	9f99                	subw	a5,a5,a4
    8000030c:	07f00713          	li	a4,127
    80000310:	fcf766e3          	bltu	a4,a5,800002dc <consoleintr+0x32>
      c = (c == '\r') ? '\n' : c;
    80000314:	47b5                	li	a5,13
    80000316:	0cf48763          	beq	s1,a5,800003e4 <consoleintr+0x13a>
      consputc(c);
    8000031a:	8526                	mv	a0,s1
    8000031c:	f5dff0ef          	jal	80000278 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    80000320:	00010797          	auipc	a5,0x10
    80000324:	6e078793          	addi	a5,a5,1760 # 80010a00 <cons>
    80000328:	0a07a683          	lw	a3,160(a5)
    8000032c:	0016871b          	addiw	a4,a3,1
    80000330:	0007061b          	sext.w	a2,a4
    80000334:	0ae7a023          	sw	a4,160(a5)
    80000338:	07f6f693          	andi	a3,a3,127
    8000033c:	97b6                	add	a5,a5,a3
    8000033e:	00978c23          	sb	s1,24(a5)
      if(c == '\n' || c == C('D') || cons.e-cons.r == INPUT_BUF_SIZE){
    80000342:	47a9                	li	a5,10
    80000344:	0cf48563          	beq	s1,a5,8000040e <consoleintr+0x164>
    80000348:	4791                	li	a5,4
    8000034a:	0cf48263          	beq	s1,a5,8000040e <consoleintr+0x164>
    8000034e:	00010797          	auipc	a5,0x10
    80000352:	74a7a783          	lw	a5,1866(a5) # 80010a98 <cons+0x98>
    80000356:	9f1d                	subw	a4,a4,a5
    80000358:	08000793          	li	a5,128
    8000035c:	f8f710e3          	bne	a4,a5,800002dc <consoleintr+0x32>
    80000360:	a07d                	j	8000040e <consoleintr+0x164>
    80000362:	e04a                	sd	s2,0(sp)
    while(cons.e != cons.w &&
    80000364:	00010717          	auipc	a4,0x10
    80000368:	69c70713          	addi	a4,a4,1692 # 80010a00 <cons>
    8000036c:	0a072783          	lw	a5,160(a4)
    80000370:	09c72703          	lw	a4,156(a4)
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    80000374:	00010497          	auipc	s1,0x10
    80000378:	68c48493          	addi	s1,s1,1676 # 80010a00 <cons>
    while(cons.e != cons.w &&
    8000037c:	4929                	li	s2,10
    8000037e:	02f70863          	beq	a4,a5,800003ae <consoleintr+0x104>
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    80000382:	37fd                	addiw	a5,a5,-1
    80000384:	07f7f713          	andi	a4,a5,127
    80000388:	9726                	add	a4,a4,s1
    while(cons.e != cons.w &&
    8000038a:	01874703          	lbu	a4,24(a4)
    8000038e:	03270263          	beq	a4,s2,800003b2 <consoleintr+0x108>
      cons.e--;
    80000392:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    80000396:	10000513          	li	a0,256
    8000039a:	edfff0ef          	jal	80000278 <consputc>
    while(cons.e != cons.w &&
    8000039e:	0a04a783          	lw	a5,160(s1)
    800003a2:	09c4a703          	lw	a4,156(s1)
    800003a6:	fcf71ee3          	bne	a4,a5,80000382 <consoleintr+0xd8>
    800003aa:	6902                	ld	s2,0(sp)
    800003ac:	bf05                	j	800002dc <consoleintr+0x32>
    800003ae:	6902                	ld	s2,0(sp)
    800003b0:	b735                	j	800002dc <consoleintr+0x32>
    800003b2:	6902                	ld	s2,0(sp)
    800003b4:	b725                	j	800002dc <consoleintr+0x32>
    if(cons.e != cons.w){
    800003b6:	00010717          	auipc	a4,0x10
    800003ba:	64a70713          	addi	a4,a4,1610 # 80010a00 <cons>
    800003be:	0a072783          	lw	a5,160(a4)
    800003c2:	09c72703          	lw	a4,156(a4)
    800003c6:	f0f70be3          	beq	a4,a5,800002dc <consoleintr+0x32>
      cons.e--;
    800003ca:	37fd                	addiw	a5,a5,-1
    800003cc:	00010717          	auipc	a4,0x10
    800003d0:	6cf72a23          	sw	a5,1748(a4) # 80010aa0 <cons+0xa0>
      consputc(BACKSPACE);
    800003d4:	10000513          	li	a0,256
    800003d8:	ea1ff0ef          	jal	80000278 <consputc>
    800003dc:	b701                	j	800002dc <consoleintr+0x32>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    800003de:	ee048fe3          	beqz	s1,800002dc <consoleintr+0x32>
    800003e2:	bf21                	j	800002fa <consoleintr+0x50>
      consputc(c);
    800003e4:	4529                	li	a0,10
    800003e6:	e93ff0ef          	jal	80000278 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    800003ea:	00010797          	auipc	a5,0x10
    800003ee:	61678793          	addi	a5,a5,1558 # 80010a00 <cons>
    800003f2:	0a07a703          	lw	a4,160(a5)
    800003f6:	0017069b          	addiw	a3,a4,1
    800003fa:	0006861b          	sext.w	a2,a3
    800003fe:	0ad7a023          	sw	a3,160(a5)
    80000402:	07f77713          	andi	a4,a4,127
    80000406:	97ba                	add	a5,a5,a4
    80000408:	4729                	li	a4,10
    8000040a:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    8000040e:	00010797          	auipc	a5,0x10
    80000412:	68c7a723          	sw	a2,1678(a5) # 80010a9c <cons+0x9c>
        wakeup(&cons.r);
    80000416:	00010517          	auipc	a0,0x10
    8000041a:	68250513          	addi	a0,a0,1666 # 80010a98 <cons+0x98>
    8000041e:	40c020ef          	jal	8000282a <wakeup>
    80000422:	bd6d                	j	800002dc <consoleintr+0x32>

0000000080000424 <consoleinit>:

void
consoleinit(void)
{
    80000424:	1141                	addi	sp,sp,-16
    80000426:	e406                	sd	ra,8(sp)
    80000428:	e022                	sd	s0,0(sp)
    8000042a:	0800                	addi	s0,sp,16
  initlock(&cons.lock, "cons");
    8000042c:	00008597          	auipc	a1,0x8
    80000430:	bd458593          	addi	a1,a1,-1068 # 80008000 <etext>
    80000434:	00010517          	auipc	a0,0x10
    80000438:	5cc50513          	addi	a0,a0,1484 # 80010a00 <cons>
    8000043c:	449000ef          	jal	80001084 <initlock>

  uartinit();
    80000440:	400000ef          	jal	80000840 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000444:	00423797          	auipc	a5,0x423
    80000448:	37478793          	addi	a5,a5,884 # 804237b8 <devsw>
    8000044c:	00000717          	auipc	a4,0x0
    80000450:	d2270713          	addi	a4,a4,-734 # 8000016e <consoleread>
    80000454:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    80000456:	00000717          	auipc	a4,0x0
    8000045a:	c7a70713          	addi	a4,a4,-902 # 800000d0 <consolewrite>
    8000045e:	ef98                	sd	a4,24(a5)
}
    80000460:	60a2                	ld	ra,8(sp)
    80000462:	6402                	ld	s0,0(sp)
    80000464:	0141                	addi	sp,sp,16
    80000466:	8082                	ret

0000000080000468 <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(long long xx, int base, int sign)
{
    80000468:	7139                	addi	sp,sp,-64
    8000046a:	fc06                	sd	ra,56(sp)
    8000046c:	f822                	sd	s0,48(sp)
    8000046e:	0080                	addi	s0,sp,64
  char buf[20];
  int i;
  unsigned long long x;

  if(sign && (sign = (xx < 0)))
    80000470:	c219                	beqz	a2,80000476 <printint+0xe>
    80000472:	08054063          	bltz	a0,800004f2 <printint+0x8a>
    x = -xx;
  else
    x = xx;
    80000476:	4881                	li	a7,0
    80000478:	fc840693          	addi	a3,s0,-56

  i = 0;
    8000047c:	4781                	li	a5,0
  do {
    buf[i++] = digits[x % base];
    8000047e:	00008617          	auipc	a2,0x8
    80000482:	3c260613          	addi	a2,a2,962 # 80008840 <digits>
    80000486:	883e                	mv	a6,a5
    80000488:	2785                	addiw	a5,a5,1
    8000048a:	02b57733          	remu	a4,a0,a1
    8000048e:	9732                	add	a4,a4,a2
    80000490:	00074703          	lbu	a4,0(a4)
    80000494:	00e68023          	sb	a4,0(a3)
  } while((x /= base) != 0);
    80000498:	872a                	mv	a4,a0
    8000049a:	02b55533          	divu	a0,a0,a1
    8000049e:	0685                	addi	a3,a3,1
    800004a0:	feb773e3          	bgeu	a4,a1,80000486 <printint+0x1e>

  if(sign)
    800004a4:	00088a63          	beqz	a7,800004b8 <printint+0x50>
    buf[i++] = '-';
    800004a8:	1781                	addi	a5,a5,-32
    800004aa:	97a2                	add	a5,a5,s0
    800004ac:	02d00713          	li	a4,45
    800004b0:	fee78423          	sb	a4,-24(a5)
    800004b4:	0028079b          	addiw	a5,a6,2

  while(--i >= 0)
    800004b8:	02f05963          	blez	a5,800004ea <printint+0x82>
    800004bc:	f426                	sd	s1,40(sp)
    800004be:	f04a                	sd	s2,32(sp)
    800004c0:	fc840713          	addi	a4,s0,-56
    800004c4:	00f704b3          	add	s1,a4,a5
    800004c8:	fff70913          	addi	s2,a4,-1
    800004cc:	993e                	add	s2,s2,a5
    800004ce:	37fd                	addiw	a5,a5,-1
    800004d0:	1782                	slli	a5,a5,0x20
    800004d2:	9381                	srli	a5,a5,0x20
    800004d4:	40f90933          	sub	s2,s2,a5
    consputc(buf[i]);
    800004d8:	fff4c503          	lbu	a0,-1(s1)
    800004dc:	d9dff0ef          	jal	80000278 <consputc>
  while(--i >= 0)
    800004e0:	14fd                	addi	s1,s1,-1
    800004e2:	ff249be3          	bne	s1,s2,800004d8 <printint+0x70>
    800004e6:	74a2                	ld	s1,40(sp)
    800004e8:	7902                	ld	s2,32(sp)
}
    800004ea:	70e2                	ld	ra,56(sp)
    800004ec:	7442                	ld	s0,48(sp)
    800004ee:	6121                	addi	sp,sp,64
    800004f0:	8082                	ret
    x = -xx;
    800004f2:	40a00533          	neg	a0,a0
  if(sign && (sign = (xx < 0)))
    800004f6:	4885                	li	a7,1
    x = -xx;
    800004f8:	b741                	j	80000478 <printint+0x10>

00000000800004fa <printf>:
}

// Print to the console.
int
printf(char *fmt, ...)
{
    800004fa:	7131                	addi	sp,sp,-192
    800004fc:	fc86                	sd	ra,120(sp)
    800004fe:	f8a2                	sd	s0,112(sp)
    80000500:	e8d2                	sd	s4,80(sp)
    80000502:	0100                	addi	s0,sp,128
    80000504:	8a2a                	mv	s4,a0
    80000506:	e40c                	sd	a1,8(s0)
    80000508:	e810                	sd	a2,16(s0)
    8000050a:	ec14                	sd	a3,24(s0)
    8000050c:	f018                	sd	a4,32(s0)
    8000050e:	f41c                	sd	a5,40(s0)
    80000510:	03043823          	sd	a6,48(s0)
    80000514:	03143c23          	sd	a7,56(s0)
  va_list ap;
  int i, cx, c0, c1, c2;
  char *s;

  if(panicking == 0)
    80000518:	00008797          	auipc	a5,0x8
    8000051c:	4ac7a783          	lw	a5,1196(a5) # 800089c4 <panicking>
    80000520:	c3a1                	beqz	a5,80000560 <printf+0x66>
    acquire(&pr.lock);

  va_start(ap, fmt);
    80000522:	00840793          	addi	a5,s0,8
    80000526:	f8f43423          	sd	a5,-120(s0)
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    8000052a:	000a4503          	lbu	a0,0(s4)
    8000052e:	28050763          	beqz	a0,800007bc <printf+0x2c2>
    80000532:	f4a6                	sd	s1,104(sp)
    80000534:	f0ca                	sd	s2,96(sp)
    80000536:	ecce                	sd	s3,88(sp)
    80000538:	e4d6                	sd	s5,72(sp)
    8000053a:	e0da                	sd	s6,64(sp)
    8000053c:	f862                	sd	s8,48(sp)
    8000053e:	f466                	sd	s9,40(sp)
    80000540:	f06a                	sd	s10,32(sp)
    80000542:	ec6e                	sd	s11,24(sp)
    80000544:	4981                	li	s3,0
    if(cx != '%'){
    80000546:	02500a93          	li	s5,37
    i++;
    c0 = fmt[i+0] & 0xff;
    c1 = c2 = 0;
    if(c0) c1 = fmt[i+1] & 0xff;
    if(c1) c2 = fmt[i+2] & 0xff;
    if(c0 == 'd'){
    8000054a:	06400b13          	li	s6,100
      printint(va_arg(ap, int), 10, 1);
    } else if(c0 == 'l' && c1 == 'd'){
    8000054e:	06c00c13          	li	s8,108
      printint(va_arg(ap, uint64), 10, 1);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
      printint(va_arg(ap, uint64), 10, 1);
      i += 2;
    } else if(c0 == 'u'){
    80000552:	07500c93          	li	s9,117
      printint(va_arg(ap, uint64), 10, 0);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
      printint(va_arg(ap, uint64), 10, 0);
      i += 2;
    } else if(c0 == 'x'){
    80000556:	07800d13          	li	s10,120
      printint(va_arg(ap, uint64), 16, 0);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
      printint(va_arg(ap, uint64), 16, 0);
      i += 2;
    } else if(c0 == 'p'){
    8000055a:	07000d93          	li	s11,112
    8000055e:	a01d                	j	80000584 <printf+0x8a>
    acquire(&pr.lock);
    80000560:	00010517          	auipc	a0,0x10
    80000564:	54850513          	addi	a0,a0,1352 # 80010aa8 <pr>
    80000568:	39d000ef          	jal	80001104 <acquire>
    8000056c:	bf5d                	j	80000522 <printf+0x28>
      consputc(cx);
    8000056e:	d0bff0ef          	jal	80000278 <consputc>
      continue;
    80000572:	84ce                	mv	s1,s3
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    80000574:	0014899b          	addiw	s3,s1,1
    80000578:	013a07b3          	add	a5,s4,s3
    8000057c:	0007c503          	lbu	a0,0(a5)
    80000580:	20050b63          	beqz	a0,80000796 <printf+0x29c>
    if(cx != '%'){
    80000584:	ff5515e3          	bne	a0,s5,8000056e <printf+0x74>
    i++;
    80000588:	0019849b          	addiw	s1,s3,1
    c0 = fmt[i+0] & 0xff;
    8000058c:	009a07b3          	add	a5,s4,s1
    80000590:	0007c903          	lbu	s2,0(a5)
    if(c0) c1 = fmt[i+1] & 0xff;
    80000594:	20090b63          	beqz	s2,800007aa <printf+0x2b0>
    80000598:	0017c783          	lbu	a5,1(a5)
    c1 = c2 = 0;
    8000059c:	86be                	mv	a3,a5
    if(c1) c2 = fmt[i+2] & 0xff;
    8000059e:	c789                	beqz	a5,800005a8 <printf+0xae>
    800005a0:	009a0733          	add	a4,s4,s1
    800005a4:	00274683          	lbu	a3,2(a4)
    if(c0 == 'd'){
    800005a8:	03690963          	beq	s2,s6,800005da <printf+0xe0>
    } else if(c0 == 'l' && c1 == 'd'){
    800005ac:	05890363          	beq	s2,s8,800005f2 <printf+0xf8>
    } else if(c0 == 'u'){
    800005b0:	0d990663          	beq	s2,s9,8000067c <printf+0x182>
    } else if(c0 == 'x'){
    800005b4:	11a90d63          	beq	s2,s10,800006ce <printf+0x1d4>
    } else if(c0 == 'p'){
    800005b8:	15b90663          	beq	s2,s11,80000704 <printf+0x20a>
      printptr(va_arg(ap, uint64));
    } else if(c0 == 'c'){
    800005bc:	06300793          	li	a5,99
    800005c0:	18f90563          	beq	s2,a5,8000074a <printf+0x250>
      consputc(va_arg(ap, uint));
    } else if(c0 == 's'){
    800005c4:	07300793          	li	a5,115
    800005c8:	18f90b63          	beq	s2,a5,8000075e <printf+0x264>
      if((s = va_arg(ap, char*)) == 0)
        s = "(null)";
      for(; *s; s++)
        consputc(*s);
    } else if(c0 == '%'){
    800005cc:	03591b63          	bne	s2,s5,80000602 <printf+0x108>
      consputc('%');
    800005d0:	02500513          	li	a0,37
    800005d4:	ca5ff0ef          	jal	80000278 <consputc>
    800005d8:	bf71                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, int), 10, 1);
    800005da:	f8843783          	ld	a5,-120(s0)
    800005de:	00878713          	addi	a4,a5,8
    800005e2:	f8e43423          	sd	a4,-120(s0)
    800005e6:	4605                	li	a2,1
    800005e8:	45a9                	li	a1,10
    800005ea:	4388                	lw	a0,0(a5)
    800005ec:	e7dff0ef          	jal	80000468 <printint>
    800005f0:	b751                	j	80000574 <printf+0x7a>
    } else if(c0 == 'l' && c1 == 'd'){
    800005f2:	01678f63          	beq	a5,s6,80000610 <printf+0x116>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    800005f6:	03878b63          	beq	a5,s8,8000062c <printf+0x132>
    } else if(c0 == 'l' && c1 == 'u'){
    800005fa:	09978e63          	beq	a5,s9,80000696 <printf+0x19c>
    } else if(c0 == 'l' && c1 == 'x'){
    800005fe:	0fa78563          	beq	a5,s10,800006e8 <printf+0x1ee>
    } else if(c0 == 0){
      break;
    } else {
      // Print unknown % sequence to draw attention.
      consputc('%');
    80000602:	8556                	mv	a0,s5
    80000604:	c75ff0ef          	jal	80000278 <consputc>
      consputc(c0);
    80000608:	854a                	mv	a0,s2
    8000060a:	c6fff0ef          	jal	80000278 <consputc>
    8000060e:	b79d                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint64), 10, 1);
    80000610:	f8843783          	ld	a5,-120(s0)
    80000614:	00878713          	addi	a4,a5,8
    80000618:	f8e43423          	sd	a4,-120(s0)
    8000061c:	4605                	li	a2,1
    8000061e:	45a9                	li	a1,10
    80000620:	6388                	ld	a0,0(a5)
    80000622:	e47ff0ef          	jal	80000468 <printint>
      i += 1;
    80000626:	0029849b          	addiw	s1,s3,2
    8000062a:	b7a9                	j	80000574 <printf+0x7a>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    8000062c:	06400793          	li	a5,100
    80000630:	02f68863          	beq	a3,a5,80000660 <printf+0x166>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
    80000634:	07500793          	li	a5,117
    80000638:	06f68d63          	beq	a3,a5,800006b2 <printf+0x1b8>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
    8000063c:	07800793          	li	a5,120
    80000640:	fcf691e3          	bne	a3,a5,80000602 <printf+0x108>
      printint(va_arg(ap, uint64), 16, 0);
    80000644:	f8843783          	ld	a5,-120(s0)
    80000648:	00878713          	addi	a4,a5,8
    8000064c:	f8e43423          	sd	a4,-120(s0)
    80000650:	4601                	li	a2,0
    80000652:	45c1                	li	a1,16
    80000654:	6388                	ld	a0,0(a5)
    80000656:	e13ff0ef          	jal	80000468 <printint>
      i += 2;
    8000065a:	0039849b          	addiw	s1,s3,3
    8000065e:	bf19                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint64), 10, 1);
    80000660:	f8843783          	ld	a5,-120(s0)
    80000664:	00878713          	addi	a4,a5,8
    80000668:	f8e43423          	sd	a4,-120(s0)
    8000066c:	4605                	li	a2,1
    8000066e:	45a9                	li	a1,10
    80000670:	6388                	ld	a0,0(a5)
    80000672:	df7ff0ef          	jal	80000468 <printint>
      i += 2;
    80000676:	0039849b          	addiw	s1,s3,3
    8000067a:	bded                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint32), 10, 0);
    8000067c:	f8843783          	ld	a5,-120(s0)
    80000680:	00878713          	addi	a4,a5,8
    80000684:	f8e43423          	sd	a4,-120(s0)
    80000688:	4601                	li	a2,0
    8000068a:	45a9                	li	a1,10
    8000068c:	0007e503          	lwu	a0,0(a5)
    80000690:	dd9ff0ef          	jal	80000468 <printint>
    80000694:	b5c5                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint64), 10, 0);
    80000696:	f8843783          	ld	a5,-120(s0)
    8000069a:	00878713          	addi	a4,a5,8
    8000069e:	f8e43423          	sd	a4,-120(s0)
    800006a2:	4601                	li	a2,0
    800006a4:	45a9                	li	a1,10
    800006a6:	6388                	ld	a0,0(a5)
    800006a8:	dc1ff0ef          	jal	80000468 <printint>
      i += 1;
    800006ac:	0029849b          	addiw	s1,s3,2
    800006b0:	b5d1                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint64), 10, 0);
    800006b2:	f8843783          	ld	a5,-120(s0)
    800006b6:	00878713          	addi	a4,a5,8
    800006ba:	f8e43423          	sd	a4,-120(s0)
    800006be:	4601                	li	a2,0
    800006c0:	45a9                	li	a1,10
    800006c2:	6388                	ld	a0,0(a5)
    800006c4:	da5ff0ef          	jal	80000468 <printint>
      i += 2;
    800006c8:	0039849b          	addiw	s1,s3,3
    800006cc:	b565                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint32), 16, 0);
    800006ce:	f8843783          	ld	a5,-120(s0)
    800006d2:	00878713          	addi	a4,a5,8
    800006d6:	f8e43423          	sd	a4,-120(s0)
    800006da:	4601                	li	a2,0
    800006dc:	45c1                	li	a1,16
    800006de:	0007e503          	lwu	a0,0(a5)
    800006e2:	d87ff0ef          	jal	80000468 <printint>
    800006e6:	b579                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint64), 16, 0);
    800006e8:	f8843783          	ld	a5,-120(s0)
    800006ec:	00878713          	addi	a4,a5,8
    800006f0:	f8e43423          	sd	a4,-120(s0)
    800006f4:	4601                	li	a2,0
    800006f6:	45c1                	li	a1,16
    800006f8:	6388                	ld	a0,0(a5)
    800006fa:	d6fff0ef          	jal	80000468 <printint>
      i += 1;
    800006fe:	0029849b          	addiw	s1,s3,2
    80000702:	bd8d                	j	80000574 <printf+0x7a>
    80000704:	fc5e                	sd	s7,56(sp)
      printptr(va_arg(ap, uint64));
    80000706:	f8843783          	ld	a5,-120(s0)
    8000070a:	00878713          	addi	a4,a5,8
    8000070e:	f8e43423          	sd	a4,-120(s0)
    80000712:	0007b983          	ld	s3,0(a5)
  consputc('0');
    80000716:	03000513          	li	a0,48
    8000071a:	b5fff0ef          	jal	80000278 <consputc>
  consputc('x');
    8000071e:	07800513          	li	a0,120
    80000722:	b57ff0ef          	jal	80000278 <consputc>
    80000726:	4941                	li	s2,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    80000728:	00008b97          	auipc	s7,0x8
    8000072c:	118b8b93          	addi	s7,s7,280 # 80008840 <digits>
    80000730:	03c9d793          	srli	a5,s3,0x3c
    80000734:	97de                	add	a5,a5,s7
    80000736:	0007c503          	lbu	a0,0(a5)
    8000073a:	b3fff0ef          	jal	80000278 <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    8000073e:	0992                	slli	s3,s3,0x4
    80000740:	397d                	addiw	s2,s2,-1
    80000742:	fe0917e3          	bnez	s2,80000730 <printf+0x236>
    80000746:	7be2                	ld	s7,56(sp)
    80000748:	b535                	j	80000574 <printf+0x7a>
      consputc(va_arg(ap, uint));
    8000074a:	f8843783          	ld	a5,-120(s0)
    8000074e:	00878713          	addi	a4,a5,8
    80000752:	f8e43423          	sd	a4,-120(s0)
    80000756:	4388                	lw	a0,0(a5)
    80000758:	b21ff0ef          	jal	80000278 <consputc>
    8000075c:	bd21                	j	80000574 <printf+0x7a>
      if((s = va_arg(ap, char*)) == 0)
    8000075e:	f8843783          	ld	a5,-120(s0)
    80000762:	00878713          	addi	a4,a5,8
    80000766:	f8e43423          	sd	a4,-120(s0)
    8000076a:	0007b903          	ld	s2,0(a5)
    8000076e:	00090d63          	beqz	s2,80000788 <printf+0x28e>
      for(; *s; s++)
    80000772:	00094503          	lbu	a0,0(s2)
    80000776:	de050fe3          	beqz	a0,80000574 <printf+0x7a>
        consputc(*s);
    8000077a:	affff0ef          	jal	80000278 <consputc>
      for(; *s; s++)
    8000077e:	0905                	addi	s2,s2,1
    80000780:	00094503          	lbu	a0,0(s2)
    80000784:	f97d                	bnez	a0,8000077a <printf+0x280>
    80000786:	b3fd                	j	80000574 <printf+0x7a>
        s = "(null)";
    80000788:	00008917          	auipc	s2,0x8
    8000078c:	88090913          	addi	s2,s2,-1920 # 80008008 <etext+0x8>
      for(; *s; s++)
    80000790:	02800513          	li	a0,40
    80000794:	b7dd                	j	8000077a <printf+0x280>
    80000796:	74a6                	ld	s1,104(sp)
    80000798:	7906                	ld	s2,96(sp)
    8000079a:	69e6                	ld	s3,88(sp)
    8000079c:	6aa6                	ld	s5,72(sp)
    8000079e:	6b06                	ld	s6,64(sp)
    800007a0:	7c42                	ld	s8,48(sp)
    800007a2:	7ca2                	ld	s9,40(sp)
    800007a4:	7d02                	ld	s10,32(sp)
    800007a6:	6de2                	ld	s11,24(sp)
    800007a8:	a811                	j	800007bc <printf+0x2c2>
    800007aa:	74a6                	ld	s1,104(sp)
    800007ac:	7906                	ld	s2,96(sp)
    800007ae:	69e6                	ld	s3,88(sp)
    800007b0:	6aa6                	ld	s5,72(sp)
    800007b2:	6b06                	ld	s6,64(sp)
    800007b4:	7c42                	ld	s8,48(sp)
    800007b6:	7ca2                	ld	s9,40(sp)
    800007b8:	7d02                	ld	s10,32(sp)
    800007ba:	6de2                	ld	s11,24(sp)
    }

  }
  va_end(ap);

  if(panicking == 0)
    800007bc:	00008797          	auipc	a5,0x8
    800007c0:	2087a783          	lw	a5,520(a5) # 800089c4 <panicking>
    800007c4:	c799                	beqz	a5,800007d2 <printf+0x2d8>
    release(&pr.lock);

  return 0;
}
    800007c6:	4501                	li	a0,0
    800007c8:	70e6                	ld	ra,120(sp)
    800007ca:	7446                	ld	s0,112(sp)
    800007cc:	6a46                	ld	s4,80(sp)
    800007ce:	6129                	addi	sp,sp,192
    800007d0:	8082                	ret
    release(&pr.lock);
    800007d2:	00010517          	auipc	a0,0x10
    800007d6:	2d650513          	addi	a0,a0,726 # 80010aa8 <pr>
    800007da:	1c3000ef          	jal	8000119c <release>
  return 0;
    800007de:	b7e5                	j	800007c6 <printf+0x2cc>

00000000800007e0 <panic>:

void
panic(char *s)
{
    800007e0:	1101                	addi	sp,sp,-32
    800007e2:	ec06                	sd	ra,24(sp)
    800007e4:	e822                	sd	s0,16(sp)
    800007e6:	e426                	sd	s1,8(sp)
    800007e8:	e04a                	sd	s2,0(sp)
    800007ea:	1000                	addi	s0,sp,32
    800007ec:	84aa                	mv	s1,a0
  panicking = 1;
    800007ee:	4905                	li	s2,1
    800007f0:	00008797          	auipc	a5,0x8
    800007f4:	1d27aa23          	sw	s2,468(a5) # 800089c4 <panicking>
  printf("panic: ");
    800007f8:	00008517          	auipc	a0,0x8
    800007fc:	82050513          	addi	a0,a0,-2016 # 80008018 <etext+0x18>
    80000800:	cfbff0ef          	jal	800004fa <printf>
  printf("%s\n", s);
    80000804:	85a6                	mv	a1,s1
    80000806:	00008517          	auipc	a0,0x8
    8000080a:	81a50513          	addi	a0,a0,-2022 # 80008020 <etext+0x20>
    8000080e:	cedff0ef          	jal	800004fa <printf>
  panicked = 1; // freeze uart output from other CPUs
    80000812:	00008797          	auipc	a5,0x8
    80000816:	1b27a723          	sw	s2,430(a5) # 800089c0 <panicked>
  for(;;)
    8000081a:	a001                	j	8000081a <panic+0x3a>

000000008000081c <printfinit>:
    ;
}

void
printfinit(void)
{
    8000081c:	1141                	addi	sp,sp,-16
    8000081e:	e406                	sd	ra,8(sp)
    80000820:	e022                	sd	s0,0(sp)
    80000822:	0800                	addi	s0,sp,16
  initlock(&pr.lock, "pr");
    80000824:	00008597          	auipc	a1,0x8
    80000828:	80458593          	addi	a1,a1,-2044 # 80008028 <etext+0x28>
    8000082c:	00010517          	auipc	a0,0x10
    80000830:	27c50513          	addi	a0,a0,636 # 80010aa8 <pr>
    80000834:	051000ef          	jal	80001084 <initlock>
}
    80000838:	60a2                	ld	ra,8(sp)
    8000083a:	6402                	ld	s0,0(sp)
    8000083c:	0141                	addi	sp,sp,16
    8000083e:	8082                	ret

0000000080000840 <uartinit>:
extern volatile int panicking; // from printf.c
extern volatile int panicked; // from printf.c

void
uartinit(void)
{
    80000840:	1141                	addi	sp,sp,-16
    80000842:	e406                	sd	ra,8(sp)
    80000844:	e022                	sd	s0,0(sp)
    80000846:	0800                	addi	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    80000848:	100007b7          	lui	a5,0x10000
    8000084c:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    80000850:	10000737          	lui	a4,0x10000
    80000854:	f8000693          	li	a3,-128
    80000858:	00d701a3          	sb	a3,3(a4) # 10000003 <_entry-0x6ffffffd>

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    8000085c:	468d                	li	a3,3
    8000085e:	10000637          	lui	a2,0x10000
    80000862:	00d60023          	sb	a3,0(a2) # 10000000 <_entry-0x70000000>

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    80000866:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    8000086a:	00d701a3          	sb	a3,3(a4)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    8000086e:	10000737          	lui	a4,0x10000
    80000872:	461d                	li	a2,7
    80000874:	00c70123          	sb	a2,2(a4) # 10000002 <_entry-0x6ffffffe>

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    80000878:	00d780a3          	sb	a3,1(a5)

  initlock(&tx_lock, "uart");
    8000087c:	00007597          	auipc	a1,0x7
    80000880:	7b458593          	addi	a1,a1,1972 # 80008030 <etext+0x30>
    80000884:	00010517          	auipc	a0,0x10
    80000888:	23c50513          	addi	a0,a0,572 # 80010ac0 <tx_lock>
    8000088c:	7f8000ef          	jal	80001084 <initlock>
}
    80000890:	60a2                	ld	ra,8(sp)
    80000892:	6402                	ld	s0,0(sp)
    80000894:	0141                	addi	sp,sp,16
    80000896:	8082                	ret

0000000080000898 <uartwrite>:
// transmit buf[] to the uart. it blocks if the
// uart is busy, so it cannot be called from
// interrupts, only from write() system calls.
void
uartwrite(char buf[], int n)
{
    80000898:	715d                	addi	sp,sp,-80
    8000089a:	e486                	sd	ra,72(sp)
    8000089c:	e0a2                	sd	s0,64(sp)
    8000089e:	fc26                	sd	s1,56(sp)
    800008a0:	ec56                	sd	s5,24(sp)
    800008a2:	0880                	addi	s0,sp,80
    800008a4:	8aaa                	mv	s5,a0
    800008a6:	84ae                	mv	s1,a1
  acquire(&tx_lock);
    800008a8:	00010517          	auipc	a0,0x10
    800008ac:	21850513          	addi	a0,a0,536 # 80010ac0 <tx_lock>
    800008b0:	055000ef          	jal	80001104 <acquire>

  int i = 0;
  while(i < n){ 
    800008b4:	06905063          	blez	s1,80000914 <uartwrite+0x7c>
    800008b8:	f84a                	sd	s2,48(sp)
    800008ba:	f44e                	sd	s3,40(sp)
    800008bc:	f052                	sd	s4,32(sp)
    800008be:	e85a                	sd	s6,16(sp)
    800008c0:	e45e                	sd	s7,8(sp)
    800008c2:	8a56                	mv	s4,s5
    800008c4:	9aa6                	add	s5,s5,s1
    while(tx_busy != 0){
    800008c6:	00008497          	auipc	s1,0x8
    800008ca:	10648493          	addi	s1,s1,262 # 800089cc <tx_busy>
      // wait for a UART transmit-complete interrupt
      // to set tx_busy to 0.
      sleep(&tx_chan, &tx_lock);
    800008ce:	00010997          	auipc	s3,0x10
    800008d2:	1f298993          	addi	s3,s3,498 # 80010ac0 <tx_lock>
    800008d6:	00008917          	auipc	s2,0x8
    800008da:	0f290913          	addi	s2,s2,242 # 800089c8 <tx_chan>
    }   
      
    WriteReg(THR, buf[i]);
    800008de:	10000bb7          	lui	s7,0x10000
    i += 1;
    tx_busy = 1;
    800008e2:	4b05                	li	s6,1
    800008e4:	a005                	j	80000904 <uartwrite+0x6c>
      sleep(&tx_chan, &tx_lock);
    800008e6:	85ce                	mv	a1,s3
    800008e8:	854a                	mv	a0,s2
    800008ea:	6f5010ef          	jal	800027de <sleep>
    while(tx_busy != 0){
    800008ee:	409c                	lw	a5,0(s1)
    800008f0:	fbfd                	bnez	a5,800008e6 <uartwrite+0x4e>
    WriteReg(THR, buf[i]);
    800008f2:	000a4783          	lbu	a5,0(s4)
    800008f6:	00fb8023          	sb	a5,0(s7) # 10000000 <_entry-0x70000000>
    tx_busy = 1;
    800008fa:	0164a023          	sw	s6,0(s1)
  while(i < n){ 
    800008fe:	0a05                	addi	s4,s4,1
    80000900:	015a0563          	beq	s4,s5,8000090a <uartwrite+0x72>
    while(tx_busy != 0){
    80000904:	409c                	lw	a5,0(s1)
    80000906:	f3e5                	bnez	a5,800008e6 <uartwrite+0x4e>
    80000908:	b7ed                	j	800008f2 <uartwrite+0x5a>
    8000090a:	7942                	ld	s2,48(sp)
    8000090c:	79a2                	ld	s3,40(sp)
    8000090e:	7a02                	ld	s4,32(sp)
    80000910:	6b42                	ld	s6,16(sp)
    80000912:	6ba2                	ld	s7,8(sp)
  }

  release(&tx_lock);
    80000914:	00010517          	auipc	a0,0x10
    80000918:	1ac50513          	addi	a0,a0,428 # 80010ac0 <tx_lock>
    8000091c:	081000ef          	jal	8000119c <release>
}
    80000920:	60a6                	ld	ra,72(sp)
    80000922:	6406                	ld	s0,64(sp)
    80000924:	74e2                	ld	s1,56(sp)
    80000926:	6ae2                	ld	s5,24(sp)
    80000928:	6161                	addi	sp,sp,80
    8000092a:	8082                	ret

000000008000092c <uartputc_sync>:
// interrupts, for use by kernel printf() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    8000092c:	1101                	addi	sp,sp,-32
    8000092e:	ec06                	sd	ra,24(sp)
    80000930:	e822                	sd	s0,16(sp)
    80000932:	e426                	sd	s1,8(sp)
    80000934:	1000                	addi	s0,sp,32
    80000936:	84aa                	mv	s1,a0
  if(panicking == 0)
    80000938:	00008797          	auipc	a5,0x8
    8000093c:	08c7a783          	lw	a5,140(a5) # 800089c4 <panicking>
    80000940:	cf95                	beqz	a5,8000097c <uartputc_sync+0x50>
    push_off();

  if(panicked){
    80000942:	00008797          	auipc	a5,0x8
    80000946:	07e7a783          	lw	a5,126(a5) # 800089c0 <panicked>
    8000094a:	ef85                	bnez	a5,80000982 <uartputc_sync+0x56>
    for(;;)
      ;
  }

  // wait for UART to set Transmit Holding Empty in LSR.
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    8000094c:	10000737          	lui	a4,0x10000
    80000950:	0715                	addi	a4,a4,5 # 10000005 <_entry-0x6ffffffb>
    80000952:	00074783          	lbu	a5,0(a4)
    80000956:	0207f793          	andi	a5,a5,32
    8000095a:	dfe5                	beqz	a5,80000952 <uartputc_sync+0x26>
    ;
  WriteReg(THR, c);
    8000095c:	0ff4f513          	zext.b	a0,s1
    80000960:	100007b7          	lui	a5,0x10000
    80000964:	00a78023          	sb	a0,0(a5) # 10000000 <_entry-0x70000000>

  if(panicking == 0)
    80000968:	00008797          	auipc	a5,0x8
    8000096c:	05c7a783          	lw	a5,92(a5) # 800089c4 <panicking>
    80000970:	cb91                	beqz	a5,80000984 <uartputc_sync+0x58>
    pop_off();
}
    80000972:	60e2                	ld	ra,24(sp)
    80000974:	6442                	ld	s0,16(sp)
    80000976:	64a2                	ld	s1,8(sp)
    80000978:	6105                	addi	sp,sp,32
    8000097a:	8082                	ret
    push_off();
    8000097c:	748000ef          	jal	800010c4 <push_off>
    80000980:	b7c9                	j	80000942 <uartputc_sync+0x16>
    for(;;)
    80000982:	a001                	j	80000982 <uartputc_sync+0x56>
    pop_off();
    80000984:	7c4000ef          	jal	80001148 <pop_off>
}
    80000988:	b7ed                	j	80000972 <uartputc_sync+0x46>

000000008000098a <uartgetc>:

// try to read one input character from the UART.
// return -1 if none is waiting.
int
uartgetc(void)
{
    8000098a:	1141                	addi	sp,sp,-16
    8000098c:	e422                	sd	s0,8(sp)
    8000098e:	0800                	addi	s0,sp,16
  if(ReadReg(LSR) & LSR_RX_READY){
    80000990:	100007b7          	lui	a5,0x10000
    80000994:	0795                	addi	a5,a5,5 # 10000005 <_entry-0x6ffffffb>
    80000996:	0007c783          	lbu	a5,0(a5)
    8000099a:	8b85                	andi	a5,a5,1
    8000099c:	cb81                	beqz	a5,800009ac <uartgetc+0x22>
    // input data is ready.
    return ReadReg(RHR);
    8000099e:	100007b7          	lui	a5,0x10000
    800009a2:	0007c503          	lbu	a0,0(a5) # 10000000 <_entry-0x70000000>
  } else {
    return -1;
  }
}
    800009a6:	6422                	ld	s0,8(sp)
    800009a8:	0141                	addi	sp,sp,16
    800009aa:	8082                	ret
    return -1;
    800009ac:	557d                	li	a0,-1
    800009ae:	bfe5                	j	800009a6 <uartgetc+0x1c>

00000000800009b0 <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from devintr().
void
uartintr(void)
{
    800009b0:	1101                	addi	sp,sp,-32
    800009b2:	ec06                	sd	ra,24(sp)
    800009b4:	e822                	sd	s0,16(sp)
    800009b6:	e426                	sd	s1,8(sp)
    800009b8:	1000                	addi	s0,sp,32
  ReadReg(ISR); // acknowledge the interrupt
    800009ba:	100007b7          	lui	a5,0x10000
    800009be:	0789                	addi	a5,a5,2 # 10000002 <_entry-0x6ffffffe>
    800009c0:	0007c783          	lbu	a5,0(a5)

  acquire(&tx_lock);
    800009c4:	00010517          	auipc	a0,0x10
    800009c8:	0fc50513          	addi	a0,a0,252 # 80010ac0 <tx_lock>
    800009cc:	738000ef          	jal	80001104 <acquire>
  if(ReadReg(LSR) & LSR_TX_IDLE){
    800009d0:	100007b7          	lui	a5,0x10000
    800009d4:	0795                	addi	a5,a5,5 # 10000005 <_entry-0x6ffffffb>
    800009d6:	0007c783          	lbu	a5,0(a5)
    800009da:	0207f793          	andi	a5,a5,32
    800009de:	eb89                	bnez	a5,800009f0 <uartintr+0x40>
    // UART finished transmitting; wake up sending thread.
    tx_busy = 0;
    wakeup(&tx_chan);
  }
  release(&tx_lock);
    800009e0:	00010517          	auipc	a0,0x10
    800009e4:	0e050513          	addi	a0,a0,224 # 80010ac0 <tx_lock>
    800009e8:	7b4000ef          	jal	8000119c <release>

  // read and process incoming characters, if any.
  while(1){
    int c = uartgetc();
    if(c == -1)
    800009ec:	54fd                	li	s1,-1
    800009ee:	a831                	j	80000a0a <uartintr+0x5a>
    tx_busy = 0;
    800009f0:	00008797          	auipc	a5,0x8
    800009f4:	fc07ae23          	sw	zero,-36(a5) # 800089cc <tx_busy>
    wakeup(&tx_chan);
    800009f8:	00008517          	auipc	a0,0x8
    800009fc:	fd050513          	addi	a0,a0,-48 # 800089c8 <tx_chan>
    80000a00:	62b010ef          	jal	8000282a <wakeup>
    80000a04:	bff1                	j	800009e0 <uartintr+0x30>
      break;
    consoleintr(c);
    80000a06:	8a5ff0ef          	jal	800002aa <consoleintr>
    int c = uartgetc();
    80000a0a:	f81ff0ef          	jal	8000098a <uartgetc>
    if(c == -1)
    80000a0e:	fe951ce3          	bne	a0,s1,80000a06 <uartintr+0x56>
  }
}
    80000a12:	60e2                	ld	ra,24(sp)
    80000a14:	6442                	ld	s0,16(sp)
    80000a16:	64a2                	ld	s1,8(sp)
    80000a18:	6105                	addi	sp,sp,32
    80000a1a:	8082                	ret

0000000080000a1c <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    80000a1c:	1101                	addi	sp,sp,-32
    80000a1e:	ec06                	sd	ra,24(sp)
    80000a20:	e822                	sd	s0,16(sp)
    80000a22:	e426                	sd	s1,8(sp)
    80000a24:	e04a                	sd	s2,0(sp)
    80000a26:	1000                	addi	s0,sp,32
  struct run *r;

  if(((uint64)pa % PGSIZE) != 0 || (char*)pa < end || (uint64)pa >= PHYSTOP)
    80000a28:	03451793          	slli	a5,a0,0x34
    80000a2c:	e7a9                	bnez	a5,80000a76 <kfree+0x5a>
    80000a2e:	84aa                	mv	s1,a0
    80000a30:	00424797          	auipc	a5,0x424
    80000a34:	32878793          	addi	a5,a5,808 # 80424d58 <end>
    80000a38:	02f56f63          	bltu	a0,a5,80000a76 <kfree+0x5a>
    80000a3c:	47c5                	li	a5,17
    80000a3e:	07ee                	slli	a5,a5,0x1b
    80000a40:	02f57b63          	bgeu	a0,a5,80000a76 <kfree+0x5a>
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    80000a44:	6605                	lui	a2,0x1
    80000a46:	4585                	li	a1,1
    80000a48:	790000ef          	jal	800011d8 <memset>

  r = (struct run*)pa;

  acquire(&kmem.lock);
    80000a4c:	00010917          	auipc	s2,0x10
    80000a50:	08c90913          	addi	s2,s2,140 # 80010ad8 <kmem>
    80000a54:	854a                	mv	a0,s2
    80000a56:	6ae000ef          	jal	80001104 <acquire>
  r->next = kmem.freelist;
    80000a5a:	01893783          	ld	a5,24(s2)
    80000a5e:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000a60:	00993c23          	sd	s1,24(s2)
  release(&kmem.lock);
    80000a64:	854a                	mv	a0,s2
    80000a66:	736000ef          	jal	8000119c <release>

  //PA3
  
}
    80000a6a:	60e2                	ld	ra,24(sp)
    80000a6c:	6442                	ld	s0,16(sp)
    80000a6e:	64a2                	ld	s1,8(sp)
    80000a70:	6902                	ld	s2,0(sp)
    80000a72:	6105                	addi	sp,sp,32
    80000a74:	8082                	ret
    panic("kfree");
    80000a76:	00007517          	auipc	a0,0x7
    80000a7a:	5c250513          	addi	a0,a0,1474 # 80008038 <etext+0x38>
    80000a7e:	d63ff0ef          	jal	800007e0 <panic>

0000000080000a82 <freerange>:
{
    80000a82:	7179                	addi	sp,sp,-48
    80000a84:	f406                	sd	ra,40(sp)
    80000a86:	f022                	sd	s0,32(sp)
    80000a88:	ec26                	sd	s1,24(sp)
    80000a8a:	1800                	addi	s0,sp,48
  p = (char*)PGROUNDUP((uint64)pa_start);
    80000a8c:	6785                	lui	a5,0x1
    80000a8e:	fff78713          	addi	a4,a5,-1 # fff <_entry-0x7ffff001>
    80000a92:	00e504b3          	add	s1,a0,a4
    80000a96:	777d                	lui	a4,0xfffff
    80000a98:	8cf9                	and	s1,s1,a4
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000a9a:	94be                	add	s1,s1,a5
    80000a9c:	0295e263          	bltu	a1,s1,80000ac0 <freerange+0x3e>
    80000aa0:	e84a                	sd	s2,16(sp)
    80000aa2:	e44e                	sd	s3,8(sp)
    80000aa4:	e052                	sd	s4,0(sp)
    80000aa6:	892e                	mv	s2,a1
    kfree(p);
    80000aa8:	7a7d                	lui	s4,0xfffff
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000aaa:	6985                	lui	s3,0x1
    kfree(p);
    80000aac:	01448533          	add	a0,s1,s4
    80000ab0:	f6dff0ef          	jal	80000a1c <kfree>
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000ab4:	94ce                	add	s1,s1,s3
    80000ab6:	fe997be3          	bgeu	s2,s1,80000aac <freerange+0x2a>
    80000aba:	6942                	ld	s2,16(sp)
    80000abc:	69a2                	ld	s3,8(sp)
    80000abe:	6a02                	ld	s4,0(sp)
}
    80000ac0:	70a2                	ld	ra,40(sp)
    80000ac2:	7402                	ld	s0,32(sp)
    80000ac4:	64e2                	ld	s1,24(sp)
    80000ac6:	6145                	addi	sp,sp,48
    80000ac8:	8082                	ret

0000000080000aca <kinit>:
{
    80000aca:	1141                	addi	sp,sp,-16
    80000acc:	e406                	sd	ra,8(sp)
    80000ace:	e022                	sd	s0,0(sp)
    80000ad0:	0800                	addi	s0,sp,16
  initlock(&kmem.lock, "kmem");
    80000ad2:	00007597          	auipc	a1,0x7
    80000ad6:	56e58593          	addi	a1,a1,1390 # 80008040 <etext+0x40>
    80000ada:	00010517          	auipc	a0,0x10
    80000ade:	ffe50513          	addi	a0,a0,-2 # 80010ad8 <kmem>
    80000ae2:	5a2000ef          	jal	80001084 <initlock>
  initlock(&swap_lock, "swap");
    80000ae6:	00007597          	auipc	a1,0x7
    80000aea:	56258593          	addi	a1,a1,1378 # 80008048 <etext+0x48>
    80000aee:	00010517          	auipc	a0,0x10
    80000af2:	00a50513          	addi	a0,a0,10 # 80010af8 <swap_lock>
    80000af6:	58e000ef          	jal	80001084 <initlock>
  initlock(&frame_lock, "frame");
    80000afa:	00007597          	auipc	a1,0x7
    80000afe:	55658593          	addi	a1,a1,1366 # 80008050 <etext+0x50>
    80000b02:	00010517          	auipc	a0,0x10
    80000b06:	00e50513          	addi	a0,a0,14 # 80010b10 <frame_lock>
    80000b0a:	57a000ef          	jal	80001084 <initlock>
  freerange(end, (void*)PHYSTOP);
    80000b0e:	45c5                	li	a1,17
    80000b10:	05ee                	slli	a1,a1,0x1b
    80000b12:	00424517          	auipc	a0,0x424
    80000b16:	24650513          	addi	a0,a0,582 # 80424d58 <end>
    80000b1a:	f69ff0ef          	jal	80000a82 <freerange>
}
    80000b1e:	60a2                	ld	ra,8(sp)
    80000b20:	6402                	ld	s0,0(sp)
    80000b22:	0141                	addi	sp,sp,16
    80000b24:	8082                	ret

0000000080000b26 <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000b26:	1101                	addi	sp,sp,-32
    80000b28:	ec06                	sd	ra,24(sp)
    80000b2a:	e822                	sd	s0,16(sp)
    80000b2c:	e426                	sd	s1,8(sp)
    80000b2e:	1000                	addi	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000b30:	00010497          	auipc	s1,0x10
    80000b34:	fa848493          	addi	s1,s1,-88 # 80010ad8 <kmem>
    80000b38:	8526                	mv	a0,s1
    80000b3a:	5ca000ef          	jal	80001104 <acquire>
  r = kmem.freelist;
    80000b3e:	6c84                	ld	s1,24(s1)
  if(r)
    80000b40:	c485                	beqz	s1,80000b68 <kalloc+0x42>
    kmem.freelist = r->next;
    80000b42:	609c                	ld	a5,0(s1)
    80000b44:	00010517          	auipc	a0,0x10
    80000b48:	f9450513          	addi	a0,a0,-108 # 80010ad8 <kmem>
    80000b4c:	ed1c                	sd	a5,24(a0)
  release(&kmem.lock);
    80000b4e:	64e000ef          	jal	8000119c <release>

  if(r)
    memset((char*)r, 5, PGSIZE); // fill with junk
    80000b52:	6605                	lui	a2,0x1
    80000b54:	4595                	li	a1,5
    80000b56:	8526                	mv	a0,s1
    80000b58:	680000ef          	jal	800011d8 <memset>
  return (void*)r;
}
    80000b5c:	8526                	mv	a0,s1
    80000b5e:	60e2                	ld	ra,24(sp)
    80000b60:	6442                	ld	s0,16(sp)
    80000b62:	64a2                	ld	s1,8(sp)
    80000b64:	6105                	addi	sp,sp,32
    80000b66:	8082                	ret
  release(&kmem.lock);
    80000b68:	00010517          	auipc	a0,0x10
    80000b6c:	f7050513          	addi	a0,a0,-144 # 80010ad8 <kmem>
    80000b70:	62c000ef          	jal	8000119c <release>
  if(r)
    80000b74:	b7e5                	j	80000b5c <kalloc+0x36>

0000000080000b76 <get_victim>:
    panic("get_victim: no victim found");

  return victim;
}*/

int get_victim(){
    80000b76:	715d                	addi	sp,sp,-80
    80000b78:	e486                	sd	ra,72(sp)
    80000b7a:	e0a2                	sd	s0,64(sp)
    80000b7c:	fc26                	sd	s1,56(sp)
    80000b7e:	f84a                	sd	s2,48(sp)
    80000b80:	f44e                	sd	s3,40(sp)
    80000b82:	f052                	sd	s4,32(sp)
    80000b84:	ec56                	sd	s5,24(sp)
    80000b86:	e85a                	sd	s6,16(sp)
    80000b88:	e45e                	sd	s7,8(sp)
    80000b8a:	0880                	addi	s0,sp,80
  
  int lowest_priority = -1;
  int scan_idx= 0;

  // find the lowest priority 
  for(int i = 0;i < MAX_USER_FRAMES;i++){
    80000b8c:	00010797          	auipc	a5,0x10
    80000b90:	fac78793          	addi	a5,a5,-84 # 80010b38 <frame_table+0x10>
    80000b94:	00010617          	auipc	a2,0x10
    80000b98:	7a460613          	addi	a2,a2,1956 # 80011338 <swap_in_use+0x10>
  int lowest_priority = -1;
    80000b9c:	5bfd                	li	s7,-1
    struct frame *f = &frame_table[i];
    if(f->in_use==1 && f->p){
    80000b9e:	4685                	li	a3,1
    80000ba0:	a039                	j	80000bae <get_victim+0x38>
      if(f->p->current_level > lowest_priority){
    80000ba2:	00058b9b          	sext.w	s7,a1
  for(int i = 0;i < MAX_USER_FRAMES;i++){
    80000ba6:	02078793          	addi	a5,a5,32
    80000baa:	00c78e63          	beq	a5,a2,80000bc6 <get_victim+0x50>
    if(f->in_use==1 && f->p){
    80000bae:	4798                	lw	a4,8(a5)
    80000bb0:	fed71be3          	bne	a4,a3,80000ba6 <get_victim+0x30>
    80000bb4:	6398                	ld	a4,0(a5)
    80000bb6:	db65                	beqz	a4,80000ba6 <get_victim+0x30>
      if(f->p->current_level > lowest_priority){
    80000bb8:	5f18                	lw	a4,56(a4)
    80000bba:	85ba                	mv	a1,a4
    80000bbc:	2701                	sext.w	a4,a4
    80000bbe:	ff7752e3          	bge	a4,s7,80000ba2 <get_victim+0x2c>
    80000bc2:	85de                	mv	a1,s7
    80000bc4:	bff9                	j	80000ba2 <get_victim+0x2c>
        lowest_priority = f->p->current_level;
      }
    }   
  }

  if(lowest_priority ==-1)
    80000bc6:	57fd                	li	a5,-1
    80000bc8:	4905                	li	s2,1
    80000bca:	00fb8e63          	beq	s7,a5,80000be6 <get_victim+0x70>
    panic("get_victim: no valid frames");

  // use clock scan on within lower lowel
  while(scan_idx < MAX_USER_FRAMES*2){
    int idx = clock_hand;
    80000bce:	00008997          	auipc	s3,0x8
    80000bd2:	e0298993          	addi	s3,s3,-510 # 800089d0 <clock_hand>
    clock_hand = (clock_hand + 1) % MAX_USER_FRAMES;
    struct frame *f = &frame_table[idx];

    if(f->in_use==1 && f->p && f->p->pagetable){
    80000bd6:	00010a17          	auipc	s4,0x10
    80000bda:	f52a0a13          	addi	s4,s4,-174 # 80010b28 <frame_table>
    80000bde:	4a85                	li	s5,1
  while(scan_idx < MAX_USER_FRAMES*2){
    80000be0:	08100b13          	li	s6,129
    80000be4:	a811                	j	80000bf8 <get_victim+0x82>
    panic("get_victim: no valid frames");
    80000be6:	00007517          	auipc	a0,0x7
    80000bea:	47250513          	addi	a0,a0,1138 # 80008058 <etext+0x58>
    80000bee:	bf3ff0ef          	jal	800007e0 <panic>
  while(scan_idx < MAX_USER_FRAMES*2){
    80000bf2:	2905                	addiw	s2,s2,1
    80000bf4:	07690e63          	beq	s2,s6,80000c70 <get_victim+0xfa>
    int idx = clock_hand;
    80000bf8:	0009a483          	lw	s1,0(s3)
    clock_hand = (clock_hand + 1) % MAX_USER_FRAMES;
    80000bfc:	0014879b          	addiw	a5,s1,1
    80000c00:	41f7d71b          	sraiw	a4,a5,0x1f
    80000c04:	01a7571b          	srliw	a4,a4,0x1a
    80000c08:	9fb9                	addw	a5,a5,a4
    80000c0a:	03f7f793          	andi	a5,a5,63
    80000c0e:	9f99                	subw	a5,a5,a4
    80000c10:	00f9a023          	sw	a5,0(s3)
    if(f->in_use==1 && f->p && f->p->pagetable){
    80000c14:	00549793          	slli	a5,s1,0x5
    80000c18:	97d2                	add	a5,a5,s4
    80000c1a:	4f9c                	lw	a5,24(a5)
    80000c1c:	fd579be3          	bne	a5,s5,80000bf2 <get_victim+0x7c>
    80000c20:	00549793          	slli	a5,s1,0x5
    80000c24:	97d2                	add	a5,a5,s4
    80000c26:	6b9c                	ld	a5,16(a5)
    80000c28:	d7e9                	beqz	a5,80000bf2 <get_victim+0x7c>
    80000c2a:	6fc8                	ld	a0,152(a5)
    80000c2c:	d179                	beqz	a0,80000bf2 <get_victim+0x7c>

      // dont consider above prioritys
      if(f->p->current_level!=lowest_priority){
    80000c2e:	5f9c                	lw	a5,56(a5)
    80000c30:	fd7791e3          	bne	a5,s7,80000bf2 <get_victim+0x7c>
        scan_idx++;
        continue;
      }

      pte_t *pte = walk(f->p->pagetable,f->va,0);
    80000c34:	00549793          	slli	a5,s1,0x5
    80000c38:	97d2                	add	a5,a5,s4
    80000c3a:	4601                	li	a2,0
    80000c3c:	678c                	ld	a1,8(a5)
    80000c3e:	00f000ef          	jal	8000144c <walk>

      if(!pte || !(*pte & PTE_V)){
    80000c42:	d945                	beqz	a0,80000bf2 <get_victim+0x7c>
    80000c44:	611c                	ld	a5,0(a0)
    80000c46:	0017f713          	andi	a4,a5,1
    80000c4a:	d745                	beqz	a4,80000bf2 <get_victim+0x7c>
        scan_idx++;
        continue;
      }

      if(PTE2PA(*pte) != f->pa){
    80000c4c:	00a7d713          	srli	a4,a5,0xa
    80000c50:	0732                	slli	a4,a4,0xc
    80000c52:	00549693          	slli	a3,s1,0x5
    80000c56:	96d2                	add	a3,a3,s4
    80000c58:	6294                	ld	a3,0(a3)
    80000c5a:	f8d71ce3          	bne	a4,a3,80000bf2 <get_victim+0x7c>
        continue;
      }

      
      // CLOCK: use hardware accessed bit ONLY
      if(*pte & PTE_A){
    80000c5e:	0407f713          	andi	a4,a5,64
    80000c62:	c755                	beqz	a4,80000d0e <get_victim+0x198>
        *pte &= ~PTE_A;
    80000c64:	fbf7f793          	andi	a5,a5,-65
    80000c68:	e11c                	sd	a5,0(a0)
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero");
    80000c6a:	12000073          	sfence.vma
}
    80000c6e:	b751                	j	80000bf2 <get_victim+0x7c>
    80000c70:	4905                	li	s2,1

  // no striction
  scan_idx= 0;
  while(scan_idx < MAX_USER_FRAMES * 2){

    int idx = clock_hand;
    80000c72:	00008997          	auipc	s3,0x8
    80000c76:	d5e98993          	addi	s3,s3,-674 # 800089d0 <clock_hand>
    clock_hand = (clock_hand + 1) % MAX_USER_FRAMES;
    struct frame *f = &frame_table[idx];

    if(f->in_use==1 && f->p && f->p->pagetable) {
    80000c7a:	00010a17          	auipc	s4,0x10
    80000c7e:	eaea0a13          	addi	s4,s4,-338 # 80010b28 <frame_table>
    80000c82:	4a85                	li	s5,1
  while(scan_idx < MAX_USER_FRAMES * 2){
    80000c84:	08100b13          	li	s6,129
    80000c88:	a021                	j	80000c90 <get_victim+0x11a>
    80000c8a:	2905                	addiw	s2,s2,1
    80000c8c:	07690b63          	beq	s2,s6,80000d02 <get_victim+0x18c>
    int idx = clock_hand;
    80000c90:	0009a483          	lw	s1,0(s3)
    clock_hand = (clock_hand + 1) % MAX_USER_FRAMES;
    80000c94:	0014879b          	addiw	a5,s1,1
    80000c98:	41f7d71b          	sraiw	a4,a5,0x1f
    80000c9c:	01a7571b          	srliw	a4,a4,0x1a
    80000ca0:	9fb9                	addw	a5,a5,a4
    80000ca2:	03f7f793          	andi	a5,a5,63
    80000ca6:	9f99                	subw	a5,a5,a4
    80000ca8:	00f9a023          	sw	a5,0(s3)
    if(f->in_use==1 && f->p && f->p->pagetable) {
    80000cac:	00549793          	slli	a5,s1,0x5
    80000cb0:	97d2                	add	a5,a5,s4
    80000cb2:	4f9c                	lw	a5,24(a5)
    80000cb4:	fd579be3          	bne	a5,s5,80000c8a <get_victim+0x114>
    80000cb8:	00549793          	slli	a5,s1,0x5
    80000cbc:	97d2                	add	a5,a5,s4
    80000cbe:	6b9c                	ld	a5,16(a5)
    80000cc0:	d7e9                	beqz	a5,80000c8a <get_victim+0x114>
    80000cc2:	6fc8                	ld	a0,152(a5)
    80000cc4:	d179                	beqz	a0,80000c8a <get_victim+0x114>
      pte_t *pte = walk(f->p->pagetable, f->va, 0);
    80000cc6:	00549793          	slli	a5,s1,0x5
    80000cca:	97d2                	add	a5,a5,s4
    80000ccc:	4601                	li	a2,0
    80000cce:	678c                	ld	a1,8(a5)
    80000cd0:	77c000ef          	jal	8000144c <walk>

      if(!pte || !(*pte & PTE_V)){
    80000cd4:	d95d                	beqz	a0,80000c8a <get_victim+0x114>
    80000cd6:	611c                	ld	a5,0(a0)
    80000cd8:	0017f713          	andi	a4,a5,1
    80000cdc:	d75d                	beqz	a4,80000c8a <get_victim+0x114>
        scan_idx++;
        continue;
      }


      if(PTE2PA(*pte) != f->pa){
    80000cde:	00a7d713          	srli	a4,a5,0xa
    80000ce2:	0732                	slli	a4,a4,0xc
    80000ce4:	00549693          	slli	a3,s1,0x5
    80000ce8:	96d2                	add	a3,a3,s4
    80000cea:	6294                	ld	a3,0(a3)
    80000cec:	f8d71fe3          	bne	a4,a3,80000c8a <get_victim+0x114>
        scan_idx++;
        continue;
      }

      if(*pte & PTE_A){
    80000cf0:	0407f713          	andi	a4,a5,64
    80000cf4:	cf09                	beqz	a4,80000d0e <get_victim+0x198>
        *pte &= ~PTE_A;
    80000cf6:	fbf7f793          	andi	a5,a5,-65
    80000cfa:	e11c                	sd	a5,0(a0)
  asm volatile("sfence.vma zero, zero");
    80000cfc:	12000073          	sfence.vma
}
    80000d00:	b769                	j	80000c8a <get_victim+0x114>
    }

    scan_idx++;
  }

  panic("get_victim: no victim found Error");
    80000d02:	00007517          	auipc	a0,0x7
    80000d06:	37650513          	addi	a0,a0,886 # 80008078 <etext+0x78>
    80000d0a:	ad7ff0ef          	jal	800007e0 <panic>
}
    80000d0e:	8526                	mv	a0,s1
    80000d10:	60a6                	ld	ra,72(sp)
    80000d12:	6406                	ld	s0,64(sp)
    80000d14:	74e2                	ld	s1,56(sp)
    80000d16:	7942                	ld	s2,48(sp)
    80000d18:	79a2                	ld	s3,40(sp)
    80000d1a:	7a02                	ld	s4,32(sp)
    80000d1c:	6ae2                	ld	s5,24(sp)
    80000d1e:	6b42                	ld	s6,16(sp)
    80000d20:	6ba2                	ld	s7,8(sp)
    80000d22:	6161                	addi	sp,sp,80
    80000d24:	8082                	ret

0000000080000d26 <swap_out_victim>:


void swap_out_victim(struct proc *p,uint64 va,uint64 pa){
    80000d26:	7179                	addi	sp,sp,-48
    80000d28:	f406                	sd	ra,40(sp)
    80000d2a:	f022                	sd	s0,32(sp)
    80000d2c:	ec26                	sd	s1,24(sp)
    80000d2e:	e84a                	sd	s2,16(sp)
    80000d30:	e44e                	sd	s3,8(sp)
    80000d32:	e052                	sd	s4,0(sp)
    80000d34:	1800                	addi	s0,sp,48
    80000d36:	89aa                	mv	s3,a0
    80000d38:	8a2e                	mv	s4,a1
    80000d3a:	8932                	mv	s2,a2
  int slot = -1;
  int blocks_per_page = PGSIZE / BSIZE;

  // Find a free slot in swap table 
  acquire(&swap_lock);
    80000d3c:	00010517          	auipc	a0,0x10
    80000d40:	dbc50513          	addi	a0,a0,-580 # 80010af8 <swap_lock>
    80000d44:	3c0000ef          	jal	80001104 <acquire>
  for(int i = 0; i < MAX_SWAP_FRAMES; i++){
    80000d48:	00010797          	auipc	a5,0x10
    80000d4c:	5e078793          	addi	a5,a5,1504 # 80011328 <swap_in_use>
    80000d50:	4481                	li	s1,0
    80000d52:	40000693          	li	a3,1024
    if(swap_in_use[i] == 0){
    80000d56:	4398                	lw	a4,0(a5)
    80000d58:	c30d                	beqz	a4,80000d7a <swap_out_victim+0x54>
  for(int i = 0; i < MAX_SWAP_FRAMES; i++){
    80000d5a:	2485                	addiw	s1,s1,1
    80000d5c:	0791                	addi	a5,a5,4
    80000d5e:	fed49ce3          	bne	s1,a3,80000d56 <swap_out_victim+0x30>
      swap_in_use[i] = 1;
      slot= i;
      break;
    }
  }
  release(&swap_lock);
    80000d62:	00010517          	auipc	a0,0x10
    80000d66:	d9650513          	addi	a0,a0,-618 # 80010af8 <swap_lock>
    80000d6a:	432000ef          	jal	8000119c <release>

  if(slot< 0){
    panic("not found slot: swap space full");
    80000d6e:	00007517          	auipc	a0,0x7
    80000d72:	33250513          	addi	a0,a0,818 # 800080a0 <etext+0xa0>
    80000d76:	a6bff0ef          	jal	800007e0 <panic>
      swap_in_use[i] = 1;
    80000d7a:	00249713          	slli	a4,s1,0x2
    80000d7e:	00010797          	auipc	a5,0x10
    80000d82:	5aa78793          	addi	a5,a5,1450 # 80011328 <swap_in_use>
    80000d86:	97ba                	add	a5,a5,a4
    80000d88:	4705                	li	a4,1
    80000d8a:	c398                	sw	a4,0(a5)
  release(&swap_lock);
    80000d8c:	00010517          	auipc	a0,0x10
    80000d90:	d6c50513          	addi	a0,a0,-660 # 80010af8 <swap_lock>
    80000d94:	408000ef          	jal	8000119c <release>
  if(slot< 0){
    80000d98:	fc04cbe3          	bltz	s1,80000d6e <swap_out_victim+0x48>
  }

  pte_t *pte = walk(p->pagetable,va,0);
    80000d9c:	4601                	li	a2,0
    80000d9e:	85d2                	mv	a1,s4
    80000da0:	0989b503          	ld	a0,152(s3)
    80000da4:	6a8000ef          	jal	8000144c <walk>

  if(pte == 0 || (*pte & PTE_V) ==0)
    80000da8:	cd31                	beqz	a0,80000e04 <swap_out_victim+0xde>
    80000daa:	611c                	ld	a5,0(a0)
    80000dac:	0017f713          	andi	a4,a5,1
    80000db0:	cb31                	beqz	a4,80000e04 <swap_out_victim+0xde>
    panic("swap_out_victim: invalid PTE");

  // 1. Mark PTE as swapped (PTE_S) and invalid (NOT PTE_V)
  int flags = PTE_FLAGS(*pte);
  flags = (flags & ~PTE_V) | PTE_S;
    80000db2:	2fe7f793          	andi	a5,a5,766
  *pte = ((uint64)slot << 10) | flags;
    80000db6:	1007e793          	ori	a5,a5,256
    80000dba:	00a49713          	slli	a4,s1,0xa
    80000dbe:	8fd9                	or	a5,a5,a4
    80000dc0:	e11c                	sd	a5,0(a0)
  asm volatile("sfence.vma zero, zero");
    80000dc2:	12000073          	sfence.vma

  // drop old tlb
  sfence_vma();

  // move data to swap
  for (int i = 0; i < blocks_per_page; i++) {
    80000dc6:	0024949b          	slliw	s1,s1,0x2
    80000dca:	6a05                	lui	s4,0x1
    80000dcc:	9a4a                	add	s4,s4,s2
    raid_write(slot * blocks_per_page + i, (char*)pa + (i * BSIZE));
    80000dce:	85ca                	mv	a1,s2
    80000dd0:	8526                	mv	a0,s1
    80000dd2:	064060ef          	jal	80006e36 <raid_write>
  for (int i = 0; i < blocks_per_page; i++) {
    80000dd6:	2485                	addiw	s1,s1,1
    80000dd8:	40090913          	addi	s2,s2,1024
    80000ddc:	ff4919e3          	bne	s2,s4,80000dce <swap_out_victim+0xa8>
  }

  p->pages_evicted++;
    80000de0:	05c9a783          	lw	a5,92(s3)
    80000de4:	2785                	addiw	a5,a5,1
    80000de6:	04f9ae23          	sw	a5,92(s3)
  p->pages_swapped_out++;
    80000dea:	0649a783          	lw	a5,100(s3)
    80000dee:	2785                	addiw	a5,a5,1
    80000df0:	06f9a223          	sw	a5,100(s3)
}
    80000df4:	70a2                	ld	ra,40(sp)
    80000df6:	7402                	ld	s0,32(sp)
    80000df8:	64e2                	ld	s1,24(sp)
    80000dfa:	6942                	ld	s2,16(sp)
    80000dfc:	69a2                	ld	s3,8(sp)
    80000dfe:	6a02                	ld	s4,0(sp)
    80000e00:	6145                	addi	sp,sp,48
    80000e02:	8082                	ret
    panic("swap_out_victim: invalid PTE");
    80000e04:	00007517          	auipc	a0,0x7
    80000e08:	2bc50513          	addi	a0,a0,700 # 800080c0 <etext+0xc0>
    80000e0c:	9d5ff0ef          	jal	800007e0 <panic>

0000000080000e10 <restore_from_swap>:


void restore_from_swap(struct proc *p,uint64 va,uint64 new_pa){
    80000e10:	715d                	addi	sp,sp,-80
    80000e12:	e486                	sd	ra,72(sp)
    80000e14:	e0a2                	sd	s0,64(sp)
    80000e16:	fc26                	sd	s1,56(sp)
    80000e18:	f84a                	sd	s2,48(sp)
    80000e1a:	f44e                	sd	s3,40(sp)
    80000e1c:	f052                	sd	s4,32(sp)
    80000e1e:	ec56                	sd	s5,24(sp)
    80000e20:	e85a                	sd	s6,16(sp)
    80000e22:	e45e                	sd	s7,8(sp)
    80000e24:	0880                	addi	s0,sp,80
    80000e26:	8b2a                	mv	s6,a0
    80000e28:	89b2                	mv	s3,a2

  int blocks_per_page = PGSIZE / BSIZE;
  pte_t *pte = walk(p->pagetable,va,0);
    80000e2a:	4601                	li	a2,0
    80000e2c:	6d48                	ld	a0,152(a0)
    80000e2e:	61e000ef          	jal	8000144c <walk>

  if(pte == 0){
    80000e32:	c951                	beqz	a0,80000ec6 <restore_from_swap+0xb6>
    80000e34:	8aaa                	mv	s5,a0
    panic("restore_from_swap: no pte found");
  }

  int idx = (*pte >> 10);  //extract swap index from hardware bit
    80000e36:	00053a03          	ld	s4,0(a0)
    80000e3a:	00aa5a13          	srli	s4,s4,0xa
    80000e3e:	2a01                	sext.w	s4,s4
  if(idx < 0 || idx >= MAX_SWAP_FRAMES)
    80000e40:	3ff00793          	li	a5,1023
    80000e44:	0947e763          	bltu	a5,s4,80000ed2 <restore_from_swap+0xc2>
    80000e48:	002a191b          	slliw	s2,s4,0x2
    80000e4c:	6b85                	lui	s7,0x1
    80000e4e:	9bce                	add	s7,s7,s3
    panic("restore_from_swap: invalid swap index");

  //Move data from swap_space back to RAM
  for (int i = 0; i < blocks_per_page; i++) {
    raid_read(idx * blocks_per_page + i, (char*)new_pa + (i * BSIZE));
    80000e50:	84ce                	mv	s1,s3
    80000e52:	85a6                	mv	a1,s1
    80000e54:	854a                	mv	a0,s2
    80000e56:	6b9050ef          	jal	80006d0e <raid_read>
  for (int i = 0; i < blocks_per_page; i++) {
    80000e5a:	2905                	addiw	s2,s2,1
    80000e5c:	40048493          	addi	s1,s1,1024
    80000e60:	ff7499e3          	bne	s1,s7,80000e52 <restore_from_swap+0x42>
    
  }
  
  //Mark the swap slot as free again
  acquire(&swap_lock);
    80000e64:	00010497          	auipc	s1,0x10
    80000e68:	c9448493          	addi	s1,s1,-876 # 80010af8 <swap_lock>
    80000e6c:	8526                	mv	a0,s1
    80000e6e:	296000ef          	jal	80001104 <acquire>
//clear data in swap page
  swap_in_use[idx] = 0;
    80000e72:	0a0a                	slli	s4,s4,0x2
    80000e74:	00010797          	auipc	a5,0x10
    80000e78:	4b478793          	addi	a5,a5,1204 # 80011328 <swap_in_use>
    80000e7c:	97d2                	add	a5,a5,s4
    80000e7e:	0007a023          	sw	zero,0(a5)
  release(&swap_lock);
    80000e82:	8526                	mv	a0,s1
    80000e84:	318000ef          	jal	8000119c <release>

  //update the page table entry
  int flags = PTE_FLAGS(*pte);
    80000e88:	000ab783          	ld	a5,0(s5)
  flags = (flags & ~PTE_S) | PTE_V;
    80000e8c:	2fe7f793          	andi	a5,a5,766
  *pte = PA2PTE(new_pa) | flags;
    80000e90:	0017e793          	ori	a5,a5,1
    80000e94:	00c9d993          	srli	s3,s3,0xc
    80000e98:	09aa                	slli	s3,s3,0xa
    80000e9a:	0137e7b3          	or	a5,a5,s3
    80000e9e:	00fab023          	sd	a5,0(s5)

  p->pages_swapped_in++;
    80000ea2:	060b2783          	lw	a5,96(s6)
    80000ea6:	2785                	addiw	a5,a5,1
    80000ea8:	06fb2023          	sw	a5,96(s6)
    80000eac:	12000073          	sfence.vma
  sfence_vma();  //flush TLB
}
    80000eb0:	60a6                	ld	ra,72(sp)
    80000eb2:	6406                	ld	s0,64(sp)
    80000eb4:	74e2                	ld	s1,56(sp)
    80000eb6:	7942                	ld	s2,48(sp)
    80000eb8:	79a2                	ld	s3,40(sp)
    80000eba:	7a02                	ld	s4,32(sp)
    80000ebc:	6ae2                	ld	s5,24(sp)
    80000ebe:	6b42                	ld	s6,16(sp)
    80000ec0:	6ba2                	ld	s7,8(sp)
    80000ec2:	6161                	addi	sp,sp,80
    80000ec4:	8082                	ret
    panic("restore_from_swap: no pte found");
    80000ec6:	00007517          	auipc	a0,0x7
    80000eca:	21a50513          	addi	a0,a0,538 # 800080e0 <etext+0xe0>
    80000ece:	913ff0ef          	jal	800007e0 <panic>
    panic("restore_from_swap: invalid swap index");
    80000ed2:	00007517          	auipc	a0,0x7
    80000ed6:	22e50513          	addi	a0,a0,558 # 80008100 <etext+0x100>
    80000eda:	907ff0ef          	jal	800007e0 <panic>

0000000080000ede <kalloc_user>:

void* kalloc_user(uint64 va,struct proc *p){
    80000ede:	7139                	addi	sp,sp,-64
    80000ee0:	fc06                	sd	ra,56(sp)
    80000ee2:	f822                	sd	s0,48(sp)
    80000ee4:	f426                	sd	s1,40(sp)
    80000ee6:	f04a                	sd	s2,32(sp)
    80000ee8:	ec4e                	sd	s3,24(sp)
    80000eea:	e456                	sd	s5,8(sp)
    80000eec:	0080                	addi	s0,sp,64
    80000eee:	8aaa                	mv	s5,a0
    80000ef0:	89ae                	mv	s3,a1
  
  acquire(&frame_lock);
    80000ef2:	00010517          	auipc	a0,0x10
    80000ef6:	c1e50513          	addi	a0,a0,-994 # 80010b10 <frame_lock>
    80000efa:	20a000ef          	jal	80001104 <acquire>
  int slot = -1;
  uint64 pa = 0;

  //Look for an not in_use slot in frame table
  for(int i = 0; i < MAX_USER_FRAMES; i++){
    80000efe:	00010797          	auipc	a5,0x10
    80000f02:	c4278793          	addi	a5,a5,-958 # 80010b40 <frame_table+0x18>
    80000f06:	4481                	li	s1,0
    80000f08:	04000693          	li	a3,64
    if(frame_table[i].in_use == 0) {
    80000f0c:	4398                	lw	a4,0(a5)
    80000f0e:	c355                	beqz	a4,80000fb2 <kalloc_user+0xd4>
  for(int i = 0; i < MAX_USER_FRAMES; i++){
    80000f10:	2485                	addiw	s1,s1,1
    80000f12:	02078793          	addi	a5,a5,32
    80000f16:	fed49be3          	bne	s1,a3,80000f0c <kalloc_user+0x2e>
    80000f1a:	e852                	sd	s4,16(sp)
    }
  }

  //if kalloc not able to find use get_victim()
  if(slot == -1 || pa == 0){
    slot = get_victim();
    80000f1c:	c5bff0ef          	jal	80000b76 <get_victim>
    80000f20:	84aa                	mv	s1,a0
    struct frame *f = &frame_table[slot];

    //copy the victim data to the swap_space array
    frame_table[slot].in_use = 2; //reset ref bit before swap out
    80000f22:	00551793          	slli	a5,a0,0x5
    80000f26:	00010a17          	auipc	s4,0x10
    80000f2a:	c02a0a13          	addi	s4,s4,-1022 # 80010b28 <frame_table>
    80000f2e:	9a3e                	add	s4,s4,a5
    80000f30:	4789                	li	a5,2
    80000f32:	00fa2c23          	sw	a5,24(s4)
    release(&frame_lock);
    80000f36:	00010917          	auipc	s2,0x10
    80000f3a:	bda90913          	addi	s2,s2,-1062 # 80010b10 <frame_lock>
    80000f3e:	854a                	mv	a0,s2
    80000f40:	25c000ef          	jal	8000119c <release>
    swap_out_victim(f->p,f->va,f->pa);
    80000f44:	000a3603          	ld	a2,0(s4)
    80000f48:	008a3583          	ld	a1,8(s4)
    80000f4c:	010a3503          	ld	a0,16(s4)
    80000f50:	dd7ff0ef          	jal	80000d26 <swap_out_victim>
    acquire(&frame_lock);
    80000f54:	854a                	mv	a0,s2
    80000f56:	1ae000ef          	jal	80001104 <acquire>

    pa = f->pa;   //assign 
    80000f5a:	000a3903          	ld	s2,0(s4)
    if(f->p) {
    80000f5e:	010a3783          	ld	a5,16(s4)
    80000f62:	c3bd                	beqz	a5,80000fc8 <kalloc_user+0xea>
      f->p->resident_pages--;
    80000f64:	57b8                	lw	a4,104(a5)
    80000f66:	377d                	addiw	a4,a4,-1 # ffffffffffffefff <end+0xffffffff7fbda2a7>
    80000f68:	d7b8                	sw	a4,104(a5)
    80000f6a:	6a42                	ld	s4,16(sp)
    }
  }

  //Register the new owner in the frame table
  frame_table[slot].in_use = 1;
    80000f6c:	0496                	slli	s1,s1,0x5
    80000f6e:	00010797          	auipc	a5,0x10
    80000f72:	bba78793          	addi	a5,a5,-1094 # 80010b28 <frame_table>
    80000f76:	97a6                	add	a5,a5,s1
    80000f78:	4705                	li	a4,1
    80000f7a:	cf98                	sw	a4,24(a5)
  frame_table[slot].pa = pa;
    80000f7c:	0127b023          	sd	s2,0(a5)
  frame_table[slot].va = va;
    80000f80:	0157b423          	sd	s5,8(a5)
  frame_table[slot].p  = p;
    80000f84:	0137b823          	sd	s3,16(a5)
  frame_table[slot].refbit = 1; 
    80000f88:	cfd8                	sw	a4,28(a5)

  p->resident_pages++;
    80000f8a:	0689a783          	lw	a5,104(s3)
    80000f8e:	2785                	addiw	a5,a5,1
    80000f90:	06f9a423          	sw	a5,104(s3)

  release(&frame_lock);
    80000f94:	00010517          	auipc	a0,0x10
    80000f98:	b7c50513          	addi	a0,a0,-1156 # 80010b10 <frame_lock>
    80000f9c:	200000ef          	jal	8000119c <release>
  return (void*)pa;
}
    80000fa0:	854a                	mv	a0,s2
    80000fa2:	70e2                	ld	ra,56(sp)
    80000fa4:	7442                	ld	s0,48(sp)
    80000fa6:	74a2                	ld	s1,40(sp)
    80000fa8:	7902                	ld	s2,32(sp)
    80000faa:	69e2                	ld	s3,24(sp)
    80000fac:	6aa2                	ld	s5,8(sp)
    80000fae:	6121                	addi	sp,sp,64
    80000fb0:	8082                	ret
  if(slot != -1){
    80000fb2:	57fd                	li	a5,-1
    80000fb4:	00f48863          	beq	s1,a5,80000fc4 <kalloc_user+0xe6>
    void *mem = kalloc();
    80000fb8:	b6fff0ef          	jal	80000b26 <kalloc>
    80000fbc:	892a                	mv	s2,a0
    if(mem != 0){
    80000fbe:	f55d                	bnez	a0,80000f6c <kalloc_user+0x8e>
    80000fc0:	e852                	sd	s4,16(sp)
    80000fc2:	bfa9                	j	80000f1c <kalloc_user+0x3e>
    80000fc4:	e852                	sd	s4,16(sp)
    80000fc6:	bf99                	j	80000f1c <kalloc_user+0x3e>
    80000fc8:	6a42                	ld	s4,16(sp)
    80000fca:	b74d                	j	80000f6c <kalloc_user+0x8e>

0000000080000fcc <kfree_user>:
  //clear data in frame and add to kernel's free list

  kfree((void*)pa);
}*/

void kfree_user(uint64 pa){
    80000fcc:	1101                	addi	sp,sp,-32
    80000fce:	ec06                	sd	ra,24(sp)
    80000fd0:	e822                	sd	s0,16(sp)
    80000fd2:	e426                	sd	s1,8(sp)
    80000fd4:	1000                	addi	s0,sp,32
    80000fd6:	84aa                	mv	s1,a0
  acquire(&frame_lock);
    80000fd8:	00010517          	auipc	a0,0x10
    80000fdc:	b3850513          	addi	a0,a0,-1224 # 80010b10 <frame_lock>
    80000fe0:	124000ef          	jal	80001104 <acquire>
  int disk_undergoing = 0;
  
  for(int i=0;i<MAX_USER_FRAMES;i++){
    80000fe4:	00010797          	auipc	a5,0x10
    80000fe8:	b4478793          	addi	a5,a5,-1212 # 80010b28 <frame_table>
    80000fec:	4701                	li	a4,0
    
    if(frame_table[i].in_use == 2 && frame_table[i].pa == pa) {
    80000fee:	4589                	li	a1,2
      disk_undergoing = 1; 
      break;
    }
    
    if(frame_table[i].in_use == 1 && frame_table[i].pa == pa){
    80000ff0:	4505                	li	a0,1
  for(int i=0;i<MAX_USER_FRAMES;i++){
    80000ff2:	04000813          	li	a6,64
    80000ff6:	a809                	j	80001008 <kfree_user+0x3c>
    if(frame_table[i].in_use == 2 && frame_table[i].pa == pa) {
    80000ff8:	6394                	ld	a3,0(a5)
    80000ffa:	06968e63          	beq	a3,s1,80001076 <kfree_user+0xaa>
  for(int i=0;i<MAX_USER_FRAMES;i++){
    80000ffe:	2705                	addiw	a4,a4,1
    80001000:	02078793          	addi	a5,a5,32
    80001004:	07070263          	beq	a4,a6,80001068 <kfree_user+0x9c>
    if(frame_table[i].in_use == 2 && frame_table[i].pa == pa) {
    80001008:	4f94                	lw	a3,24(a5)
    8000100a:	feb687e3          	beq	a3,a1,80000ff8 <kfree_user+0x2c>
    if(frame_table[i].in_use == 1 && frame_table[i].pa == pa){
    8000100e:	fea698e3          	bne	a3,a0,80000ffe <kfree_user+0x32>
    80001012:	6394                	ld	a3,0(a5)
    80001014:	fe9695e3          	bne	a3,s1,80000ffe <kfree_user+0x32>
      frame_table[i].in_use=0;
    80001018:	00571693          	slli	a3,a4,0x5
    8000101c:	00010797          	auipc	a5,0x10
    80001020:	b0c78793          	addi	a5,a5,-1268 # 80010b28 <frame_table>
    80001024:	97b6                	add	a5,a5,a3
    80001026:	0007ac23          	sw	zero,24(a5)
      if(frame_table[i].p){
    8000102a:	6b9c                	ld	a5,16(a5)
    8000102c:	c781                	beqz	a5,80001034 <kfree_user+0x68>
        frame_table[i].p->resident_pages--;
    8000102e:	57b4                	lw	a3,104(a5)
    80001030:	36fd                	addiw	a3,a3,-1
    80001032:	d7b4                	sw	a3,104(a5)
      }
      frame_table[i].p=0;
    80001034:	0716                	slli	a4,a4,0x5
    80001036:	00010797          	auipc	a5,0x10
    8000103a:	af278793          	addi	a5,a5,-1294 # 80010b28 <frame_table>
    8000103e:	97ba                	add	a5,a5,a4
    80001040:	0007b823          	sd	zero,16(a5)
      frame_table[i].va=0;
    80001044:	0007b423          	sd	zero,8(a5)
      frame_table[i].pa=0;
    80001048:	0007b023          	sd	zero,0(a5)
     
      break;
    }
  }
  release(&frame_lock);
    8000104c:	00010517          	auipc	a0,0x10
    80001050:	ac450513          	addi	a0,a0,-1340 # 80010b10 <frame_lock>
    80001054:	148000ef          	jal	8000119c <release>
  
  if(!disk_undergoing){
    kfree((void*)pa);
    80001058:	8526                	mv	a0,s1
    8000105a:	9c3ff0ef          	jal	80000a1c <kfree>
  }
}
    8000105e:	60e2                	ld	ra,24(sp)
    80001060:	6442                	ld	s0,16(sp)
    80001062:	64a2                	ld	s1,8(sp)
    80001064:	6105                	addi	sp,sp,32
    80001066:	8082                	ret
  release(&frame_lock);
    80001068:	00010517          	auipc	a0,0x10
    8000106c:	aa850513          	addi	a0,a0,-1368 # 80010b10 <frame_lock>
    80001070:	12c000ef          	jal	8000119c <release>
  if(!disk_undergoing){
    80001074:	b7d5                	j	80001058 <kfree_user+0x8c>
  release(&frame_lock);
    80001076:	00010517          	auipc	a0,0x10
    8000107a:	a9a50513          	addi	a0,a0,-1382 # 80010b10 <frame_lock>
    8000107e:	11e000ef          	jal	8000119c <release>
  if(!disk_undergoing){
    80001082:	bff1                	j	8000105e <kfree_user+0x92>

0000000080001084 <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80001084:	1141                	addi	sp,sp,-16
    80001086:	e422                	sd	s0,8(sp)
    80001088:	0800                	addi	s0,sp,16
  lk->name = name;
    8000108a:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    8000108c:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80001090:	00053823          	sd	zero,16(a0)
}
    80001094:	6422                	ld	s0,8(sp)
    80001096:	0141                	addi	sp,sp,16
    80001098:	8082                	ret

000000008000109a <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    8000109a:	411c                	lw	a5,0(a0)
    8000109c:	e399                	bnez	a5,800010a2 <holding+0x8>
    8000109e:	4501                	li	a0,0
  return r;
}
    800010a0:	8082                	ret
{
    800010a2:	1101                	addi	sp,sp,-32
    800010a4:	ec06                	sd	ra,24(sp)
    800010a6:	e822                	sd	s0,16(sp)
    800010a8:	e426                	sd	s1,8(sp)
    800010aa:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    800010ac:	6904                	ld	s1,16(a0)
    800010ae:	755000ef          	jal	80002002 <mycpu>
    800010b2:	40a48533          	sub	a0,s1,a0
    800010b6:	00153513          	seqz	a0,a0
}
    800010ba:	60e2                	ld	ra,24(sp)
    800010bc:	6442                	ld	s0,16(sp)
    800010be:	64a2                	ld	s1,8(sp)
    800010c0:	6105                	addi	sp,sp,32
    800010c2:	8082                	ret

00000000800010c4 <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    800010c4:	1101                	addi	sp,sp,-32
    800010c6:	ec06                	sd	ra,24(sp)
    800010c8:	e822                	sd	s0,16(sp)
    800010ca:	e426                	sd	s1,8(sp)
    800010cc:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800010ce:	100024f3          	csrr	s1,sstatus
    800010d2:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    800010d6:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800010d8:	10079073          	csrw	sstatus,a5

  // disable interrupts to prevent an involuntary context
  // switch while using mycpu().
  intr_off();

  if(mycpu()->noff == 0)
    800010dc:	727000ef          	jal	80002002 <mycpu>
    800010e0:	5d3c                	lw	a5,120(a0)
    800010e2:	cb99                	beqz	a5,800010f8 <push_off+0x34>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    800010e4:	71f000ef          	jal	80002002 <mycpu>
    800010e8:	5d3c                	lw	a5,120(a0)
    800010ea:	2785                	addiw	a5,a5,1
    800010ec:	dd3c                	sw	a5,120(a0)
}
    800010ee:	60e2                	ld	ra,24(sp)
    800010f0:	6442                	ld	s0,16(sp)
    800010f2:	64a2                	ld	s1,8(sp)
    800010f4:	6105                	addi	sp,sp,32
    800010f6:	8082                	ret
    mycpu()->intena = old;
    800010f8:	70b000ef          	jal	80002002 <mycpu>
  return (x & SSTATUS_SIE) != 0;
    800010fc:	8085                	srli	s1,s1,0x1
    800010fe:	8885                	andi	s1,s1,1
    80001100:	dd64                	sw	s1,124(a0)
    80001102:	b7cd                	j	800010e4 <push_off+0x20>

0000000080001104 <acquire>:
{
    80001104:	1101                	addi	sp,sp,-32
    80001106:	ec06                	sd	ra,24(sp)
    80001108:	e822                	sd	s0,16(sp)
    8000110a:	e426                	sd	s1,8(sp)
    8000110c:	1000                	addi	s0,sp,32
    8000110e:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80001110:	fb5ff0ef          	jal	800010c4 <push_off>
  if(holding(lk))
    80001114:	8526                	mv	a0,s1
    80001116:	f85ff0ef          	jal	8000109a <holding>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    8000111a:	4705                	li	a4,1
  if(holding(lk))
    8000111c:	e105                	bnez	a0,8000113c <acquire+0x38>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    8000111e:	87ba                	mv	a5,a4
    80001120:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80001124:	2781                	sext.w	a5,a5
    80001126:	ffe5                	bnez	a5,8000111e <acquire+0x1a>
  __sync_synchronize();
    80001128:	0ff0000f          	fence
  lk->cpu = mycpu();
    8000112c:	6d7000ef          	jal	80002002 <mycpu>
    80001130:	e888                	sd	a0,16(s1)
}
    80001132:	60e2                	ld	ra,24(sp)
    80001134:	6442                	ld	s0,16(sp)
    80001136:	64a2                	ld	s1,8(sp)
    80001138:	6105                	addi	sp,sp,32
    8000113a:	8082                	ret
    panic("acquire");
    8000113c:	00007517          	auipc	a0,0x7
    80001140:	fec50513          	addi	a0,a0,-20 # 80008128 <etext+0x128>
    80001144:	e9cff0ef          	jal	800007e0 <panic>

0000000080001148 <pop_off>:

void
pop_off(void)
{
    80001148:	1141                	addi	sp,sp,-16
    8000114a:	e406                	sd	ra,8(sp)
    8000114c:	e022                	sd	s0,0(sp)
    8000114e:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80001150:	6b3000ef          	jal	80002002 <mycpu>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001154:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001158:	8b89                	andi	a5,a5,2
  if(intr_get())
    8000115a:	e78d                	bnez	a5,80001184 <pop_off+0x3c>
    panic("pop_off - interruptible");
  if(c->noff < 1)
    8000115c:	5d3c                	lw	a5,120(a0)
    8000115e:	02f05963          	blez	a5,80001190 <pop_off+0x48>
    panic("pop_off");
  c->noff -= 1;
    80001162:	37fd                	addiw	a5,a5,-1
    80001164:	0007871b          	sext.w	a4,a5
    80001168:	dd3c                	sw	a5,120(a0)
  if(c->noff == 0 && c->intena)
    8000116a:	eb09                	bnez	a4,8000117c <pop_off+0x34>
    8000116c:	5d7c                	lw	a5,124(a0)
    8000116e:	c799                	beqz	a5,8000117c <pop_off+0x34>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001170:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80001174:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001178:	10079073          	csrw	sstatus,a5
    intr_on();
}
    8000117c:	60a2                	ld	ra,8(sp)
    8000117e:	6402                	ld	s0,0(sp)
    80001180:	0141                	addi	sp,sp,16
    80001182:	8082                	ret
    panic("pop_off - interruptible");
    80001184:	00007517          	auipc	a0,0x7
    80001188:	fac50513          	addi	a0,a0,-84 # 80008130 <etext+0x130>
    8000118c:	e54ff0ef          	jal	800007e0 <panic>
    panic("pop_off");
    80001190:	00007517          	auipc	a0,0x7
    80001194:	fb850513          	addi	a0,a0,-72 # 80008148 <etext+0x148>
    80001198:	e48ff0ef          	jal	800007e0 <panic>

000000008000119c <release>:
{
    8000119c:	1101                	addi	sp,sp,-32
    8000119e:	ec06                	sd	ra,24(sp)
    800011a0:	e822                	sd	s0,16(sp)
    800011a2:	e426                	sd	s1,8(sp)
    800011a4:	1000                	addi	s0,sp,32
    800011a6:	84aa                	mv	s1,a0
  if(!holding(lk))
    800011a8:	ef3ff0ef          	jal	8000109a <holding>
    800011ac:	c105                	beqz	a0,800011cc <release+0x30>
  lk->cpu = 0;
    800011ae:	0004b823          	sd	zero,16(s1)
  __sync_synchronize();
    800011b2:	0ff0000f          	fence
  __sync_lock_release(&lk->locked);
    800011b6:	0f50000f          	fence	iorw,ow
    800011ba:	0804a02f          	amoswap.w	zero,zero,(s1)
  pop_off();
    800011be:	f8bff0ef          	jal	80001148 <pop_off>
}
    800011c2:	60e2                	ld	ra,24(sp)
    800011c4:	6442                	ld	s0,16(sp)
    800011c6:	64a2                	ld	s1,8(sp)
    800011c8:	6105                	addi	sp,sp,32
    800011ca:	8082                	ret
    panic("release");
    800011cc:	00007517          	auipc	a0,0x7
    800011d0:	f8450513          	addi	a0,a0,-124 # 80008150 <etext+0x150>
    800011d4:	e0cff0ef          	jal	800007e0 <panic>

00000000800011d8 <memset>:
#include "types.h"

void*
memset(void *dst, int c, uint n)
{
    800011d8:	1141                	addi	sp,sp,-16
    800011da:	e422                	sd	s0,8(sp)
    800011dc:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
    800011de:	ca19                	beqz	a2,800011f4 <memset+0x1c>
    800011e0:	87aa                	mv	a5,a0
    800011e2:	1602                	slli	a2,a2,0x20
    800011e4:	9201                	srli	a2,a2,0x20
    800011e6:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    800011ea:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
    800011ee:	0785                	addi	a5,a5,1
    800011f0:	fee79de3          	bne	a5,a4,800011ea <memset+0x12>
  }
  return dst;
}
    800011f4:	6422                	ld	s0,8(sp)
    800011f6:	0141                	addi	sp,sp,16
    800011f8:	8082                	ret

00000000800011fa <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    800011fa:	1141                	addi	sp,sp,-16
    800011fc:	e422                	sd	s0,8(sp)
    800011fe:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while(n-- > 0){
    80001200:	ca05                	beqz	a2,80001230 <memcmp+0x36>
    80001202:	fff6069b          	addiw	a3,a2,-1
    80001206:	1682                	slli	a3,a3,0x20
    80001208:	9281                	srli	a3,a3,0x20
    8000120a:	0685                	addi	a3,a3,1
    8000120c:	96aa                	add	a3,a3,a0
    if(*s1 != *s2)
    8000120e:	00054783          	lbu	a5,0(a0)
    80001212:	0005c703          	lbu	a4,0(a1)
    80001216:	00e79863          	bne	a5,a4,80001226 <memcmp+0x2c>
      return *s1 - *s2;
    s1++, s2++;
    8000121a:	0505                	addi	a0,a0,1
    8000121c:	0585                	addi	a1,a1,1
  while(n-- > 0){
    8000121e:	fed518e3          	bne	a0,a3,8000120e <memcmp+0x14>
  }

  return 0;
    80001222:	4501                	li	a0,0
    80001224:	a019                	j	8000122a <memcmp+0x30>
      return *s1 - *s2;
    80001226:	40e7853b          	subw	a0,a5,a4
}
    8000122a:	6422                	ld	s0,8(sp)
    8000122c:	0141                	addi	sp,sp,16
    8000122e:	8082                	ret
  return 0;
    80001230:	4501                	li	a0,0
    80001232:	bfe5                	j	8000122a <memcmp+0x30>

0000000080001234 <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
    80001234:	1141                	addi	sp,sp,-16
    80001236:	e422                	sd	s0,8(sp)
    80001238:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  if(n == 0)
    8000123a:	c205                	beqz	a2,8000125a <memmove+0x26>
    return dst;
  
  s = src;
  d = dst;
  if(s < d && s + n > d){
    8000123c:	02a5e263          	bltu	a1,a0,80001260 <memmove+0x2c>
    s += n;
    d += n;
    while(n-- > 0)
      *--d = *--s;
  } else
    while(n-- > 0)
    80001240:	1602                	slli	a2,a2,0x20
    80001242:	9201                	srli	a2,a2,0x20
    80001244:	00c587b3          	add	a5,a1,a2
{
    80001248:	872a                	mv	a4,a0
      *d++ = *s++;
    8000124a:	0585                	addi	a1,a1,1
    8000124c:	0705                	addi	a4,a4,1
    8000124e:	fff5c683          	lbu	a3,-1(a1)
    80001252:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
    80001256:	feb79ae3          	bne	a5,a1,8000124a <memmove+0x16>

  return dst;
}
    8000125a:	6422                	ld	s0,8(sp)
    8000125c:	0141                	addi	sp,sp,16
    8000125e:	8082                	ret
  if(s < d && s + n > d){
    80001260:	02061693          	slli	a3,a2,0x20
    80001264:	9281                	srli	a3,a3,0x20
    80001266:	00d58733          	add	a4,a1,a3
    8000126a:	fce57be3          	bgeu	a0,a4,80001240 <memmove+0xc>
    d += n;
    8000126e:	96aa                	add	a3,a3,a0
    while(n-- > 0)
    80001270:	fff6079b          	addiw	a5,a2,-1
    80001274:	1782                	slli	a5,a5,0x20
    80001276:	9381                	srli	a5,a5,0x20
    80001278:	fff7c793          	not	a5,a5
    8000127c:	97ba                	add	a5,a5,a4
      *--d = *--s;
    8000127e:	177d                	addi	a4,a4,-1
    80001280:	16fd                	addi	a3,a3,-1
    80001282:	00074603          	lbu	a2,0(a4)
    80001286:	00c68023          	sb	a2,0(a3)
    while(n-- > 0)
    8000128a:	fef71ae3          	bne	a4,a5,8000127e <memmove+0x4a>
    8000128e:	b7f1                	j	8000125a <memmove+0x26>

0000000080001290 <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
    80001290:	1141                	addi	sp,sp,-16
    80001292:	e406                	sd	ra,8(sp)
    80001294:	e022                	sd	s0,0(sp)
    80001296:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    80001298:	f9dff0ef          	jal	80001234 <memmove>
}
    8000129c:	60a2                	ld	ra,8(sp)
    8000129e:	6402                	ld	s0,0(sp)
    800012a0:	0141                	addi	sp,sp,16
    800012a2:	8082                	ret

00000000800012a4 <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    800012a4:	1141                	addi	sp,sp,-16
    800012a6:	e422                	sd	s0,8(sp)
    800012a8:	0800                	addi	s0,sp,16
  while(n > 0 && *p && *p == *q)
    800012aa:	ce11                	beqz	a2,800012c6 <strncmp+0x22>
    800012ac:	00054783          	lbu	a5,0(a0)
    800012b0:	cf89                	beqz	a5,800012ca <strncmp+0x26>
    800012b2:	0005c703          	lbu	a4,0(a1)
    800012b6:	00f71a63          	bne	a4,a5,800012ca <strncmp+0x26>
    n--, p++, q++;
    800012ba:	367d                	addiw	a2,a2,-1
    800012bc:	0505                	addi	a0,a0,1
    800012be:	0585                	addi	a1,a1,1
  while(n > 0 && *p && *p == *q)
    800012c0:	f675                	bnez	a2,800012ac <strncmp+0x8>
  if(n == 0)
    return 0;
    800012c2:	4501                	li	a0,0
    800012c4:	a801                	j	800012d4 <strncmp+0x30>
    800012c6:	4501                	li	a0,0
    800012c8:	a031                	j	800012d4 <strncmp+0x30>
  return (uchar)*p - (uchar)*q;
    800012ca:	00054503          	lbu	a0,0(a0)
    800012ce:	0005c783          	lbu	a5,0(a1)
    800012d2:	9d1d                	subw	a0,a0,a5
}
    800012d4:	6422                	ld	s0,8(sp)
    800012d6:	0141                	addi	sp,sp,16
    800012d8:	8082                	ret

00000000800012da <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
    800012da:	1141                	addi	sp,sp,-16
    800012dc:	e422                	sd	s0,8(sp)
    800012de:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while(n-- > 0 && (*s++ = *t++) != 0)
    800012e0:	87aa                	mv	a5,a0
    800012e2:	86b2                	mv	a3,a2
    800012e4:	367d                	addiw	a2,a2,-1
    800012e6:	02d05563          	blez	a3,80001310 <strncpy+0x36>
    800012ea:	0785                	addi	a5,a5,1
    800012ec:	0005c703          	lbu	a4,0(a1)
    800012f0:	fee78fa3          	sb	a4,-1(a5)
    800012f4:	0585                	addi	a1,a1,1
    800012f6:	f775                	bnez	a4,800012e2 <strncpy+0x8>
    ;
  while(n-- > 0)
    800012f8:	873e                	mv	a4,a5
    800012fa:	9fb5                	addw	a5,a5,a3
    800012fc:	37fd                	addiw	a5,a5,-1
    800012fe:	00c05963          	blez	a2,80001310 <strncpy+0x36>
    *s++ = 0;
    80001302:	0705                	addi	a4,a4,1
    80001304:	fe070fa3          	sb	zero,-1(a4)
  while(n-- > 0)
    80001308:	40e786bb          	subw	a3,a5,a4
    8000130c:	fed04be3          	bgtz	a3,80001302 <strncpy+0x28>
  return os;
}
    80001310:	6422                	ld	s0,8(sp)
    80001312:	0141                	addi	sp,sp,16
    80001314:	8082                	ret

0000000080001316 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
    80001316:	1141                	addi	sp,sp,-16
    80001318:	e422                	sd	s0,8(sp)
    8000131a:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if(n <= 0)
    8000131c:	02c05363          	blez	a2,80001342 <safestrcpy+0x2c>
    80001320:	fff6069b          	addiw	a3,a2,-1
    80001324:	1682                	slli	a3,a3,0x20
    80001326:	9281                	srli	a3,a3,0x20
    80001328:	96ae                	add	a3,a3,a1
    8000132a:	87aa                	mv	a5,a0
    return os;
  while(--n > 0 && (*s++ = *t++) != 0)
    8000132c:	00d58963          	beq	a1,a3,8000133e <safestrcpy+0x28>
    80001330:	0585                	addi	a1,a1,1
    80001332:	0785                	addi	a5,a5,1
    80001334:	fff5c703          	lbu	a4,-1(a1)
    80001338:	fee78fa3          	sb	a4,-1(a5)
    8000133c:	fb65                	bnez	a4,8000132c <safestrcpy+0x16>
    ;
  *s = 0;
    8000133e:	00078023          	sb	zero,0(a5)
  return os;
}
    80001342:	6422                	ld	s0,8(sp)
    80001344:	0141                	addi	sp,sp,16
    80001346:	8082                	ret

0000000080001348 <strlen>:

int
strlen(const char *s)
{
    80001348:	1141                	addi	sp,sp,-16
    8000134a:	e422                	sd	s0,8(sp)
    8000134c:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
    8000134e:	00054783          	lbu	a5,0(a0)
    80001352:	cf91                	beqz	a5,8000136e <strlen+0x26>
    80001354:	0505                	addi	a0,a0,1
    80001356:	87aa                	mv	a5,a0
    80001358:	86be                	mv	a3,a5
    8000135a:	0785                	addi	a5,a5,1
    8000135c:	fff7c703          	lbu	a4,-1(a5)
    80001360:	ff65                	bnez	a4,80001358 <strlen+0x10>
    80001362:	40a6853b          	subw	a0,a3,a0
    80001366:	2505                	addiw	a0,a0,1
    ;
  return n;
}
    80001368:	6422                	ld	s0,8(sp)
    8000136a:	0141                	addi	sp,sp,16
    8000136c:	8082                	ret
  for(n = 0; s[n]; n++)
    8000136e:	4501                	li	a0,0
    80001370:	bfe5                	j	80001368 <strlen+0x20>

0000000080001372 <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    80001372:	1141                	addi	sp,sp,-16
    80001374:	e406                	sd	ra,8(sp)
    80001376:	e022                	sd	s0,0(sp)
    80001378:	0800                	addi	s0,sp,16
  if(cpuid() == 0){
    8000137a:	479000ef          	jal	80001ff2 <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();      // first user process
    __sync_synchronize();
    started = 1;
  } else {
    while(started == 0)
    8000137e:	00007717          	auipc	a4,0x7
    80001382:	65670713          	addi	a4,a4,1622 # 800089d4 <started>
  if(cpuid() == 0){
    80001386:	c51d                	beqz	a0,800013b4 <main+0x42>
    while(started == 0)
    80001388:	431c                	lw	a5,0(a4)
    8000138a:	2781                	sext.w	a5,a5
    8000138c:	dff5                	beqz	a5,80001388 <main+0x16>
      ;
    __sync_synchronize();
    8000138e:	0ff0000f          	fence
    printf("hart %d starting\n", cpuid());
    80001392:	461000ef          	jal	80001ff2 <cpuid>
    80001396:	85aa                	mv	a1,a0
    80001398:	00007517          	auipc	a0,0x7
    8000139c:	de050513          	addi	a0,a0,-544 # 80008178 <etext+0x178>
    800013a0:	95aff0ef          	jal	800004fa <printf>
    kvminithart();    // turn on paging
    800013a4:	080000ef          	jal	80001424 <kvminithart>
    trapinithart();   // install kernel trap vector
    800013a8:	4cf010ef          	jal	80003076 <trapinithart>
    plicinithart();   // ask PLIC for device interrupts
    800013ac:	11c050ef          	jal	800064c8 <plicinithart>
  }

  scheduler();        
    800013b0:	184010ef          	jal	80002534 <scheduler>
    consoleinit();
    800013b4:	870ff0ef          	jal	80000424 <consoleinit>
    printfinit();
    800013b8:	c64ff0ef          	jal	8000081c <printfinit>
    printf("\n");
    800013bc:	00007517          	auipc	a0,0x7
    800013c0:	d9c50513          	addi	a0,a0,-612 # 80008158 <etext+0x158>
    800013c4:	936ff0ef          	jal	800004fa <printf>
    printf("xv6 kernel is booting\n");
    800013c8:	00007517          	auipc	a0,0x7
    800013cc:	d9850513          	addi	a0,a0,-616 # 80008160 <etext+0x160>
    800013d0:	92aff0ef          	jal	800004fa <printf>
    printf("\n");
    800013d4:	00007517          	auipc	a0,0x7
    800013d8:	d8450513          	addi	a0,a0,-636 # 80008158 <etext+0x158>
    800013dc:	91eff0ef          	jal	800004fa <printf>
    kinit();         // physical page allocator
    800013e0:	eeaff0ef          	jal	80000aca <kinit>
    kvminit();       // create kernel page table
    800013e4:	2ca000ef          	jal	800016ae <kvminit>
    kvminithart();   // turn on paging
    800013e8:	03c000ef          	jal	80001424 <kvminithart>
    procinit();      // process table
    800013ec:	33d000ef          	jal	80001f28 <procinit>
    trapinit();      // trap vectors
    800013f0:	463010ef          	jal	80003052 <trapinit>
    trapinithart();  // install kernel trap vector
    800013f4:	483010ef          	jal	80003076 <trapinithart>
    plicinit();      // set up interrupt controller
    800013f8:	0b6050ef          	jal	800064ae <plicinit>
    plicinithart();  // ask PLIC for device interrupts
    800013fc:	0cc050ef          	jal	800064c8 <plicinithart>
    binit();         // buffer cache
    80001400:	76e020ef          	jal	80003b6e <binit>
    iinit();         // inode table
    80001404:	511020ef          	jal	80004114 <iinit>
    fileinit();      // file table
    80001408:	403030ef          	jal	8000500a <fileinit>
    virtio_disk_init(); // emulated hard disk
    8000140c:	1ac050ef          	jal	800065b8 <virtio_disk_init>
    userinit();      // first user process
    80001410:	765000ef          	jal	80002374 <userinit>
    __sync_synchronize();
    80001414:	0ff0000f          	fence
    started = 1;
    80001418:	4785                	li	a5,1
    8000141a:	00007717          	auipc	a4,0x7
    8000141e:	5af72d23          	sw	a5,1466(a4) # 800089d4 <started>
    80001422:	b779                	j	800013b0 <main+0x3e>

0000000080001424 <kvminithart>:

// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void
kvminithart()
{
    80001424:	1141                	addi	sp,sp,-16
    80001426:	e422                	sd	s0,8(sp)
    80001428:	0800                	addi	s0,sp,16
  asm volatile("sfence.vma zero, zero");
    8000142a:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    8000142e:	00007797          	auipc	a5,0x7
    80001432:	5aa7b783          	ld	a5,1450(a5) # 800089d8 <kernel_pagetable>
    80001436:	83b1                	srli	a5,a5,0xc
    80001438:	577d                	li	a4,-1
    8000143a:	177e                	slli	a4,a4,0x3f
    8000143c:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r" (x));
    8000143e:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero");
    80001442:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma();
}
    80001446:	6422                	ld	s0,8(sp)
    80001448:	0141                	addi	sp,sp,16
    8000144a:	8082                	ret

000000008000144c <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    8000144c:	7139                	addi	sp,sp,-64
    8000144e:	fc06                	sd	ra,56(sp)
    80001450:	f822                	sd	s0,48(sp)
    80001452:	f426                	sd	s1,40(sp)
    80001454:	f04a                	sd	s2,32(sp)
    80001456:	ec4e                	sd	s3,24(sp)
    80001458:	e852                	sd	s4,16(sp)
    8000145a:	e456                	sd	s5,8(sp)
    8000145c:	e05a                	sd	s6,0(sp)
    8000145e:	0080                	addi	s0,sp,64
    80001460:	84aa                	mv	s1,a0
    80001462:	89ae                	mv	s3,a1
    80001464:	8ab2                	mv	s5,a2
  if(va >= MAXVA)
    80001466:	57fd                	li	a5,-1
    80001468:	83e9                	srli	a5,a5,0x1a
    8000146a:	4a79                	li	s4,30
    panic("walk");

  for(int level = 2; level > 0; level--) {
    8000146c:	4b31                	li	s6,12
  if(va >= MAXVA)
    8000146e:	02b7fc63          	bgeu	a5,a1,800014a6 <walk+0x5a>
    panic("walk");
    80001472:	00007517          	auipc	a0,0x7
    80001476:	d1e50513          	addi	a0,a0,-738 # 80008190 <etext+0x190>
    8000147a:	b66ff0ef          	jal	800007e0 <panic>
    pte_t *pte = &pagetable[PX(level, va)];
    if(*pte & PTE_V) {
      pagetable = (pagetable_t)PTE2PA(*pte);
    } else {
      if(!alloc || (pagetable = (pde_t*)kalloc()) == 0)
    8000147e:	060a8263          	beqz	s5,800014e2 <walk+0x96>
    80001482:	ea4ff0ef          	jal	80000b26 <kalloc>
    80001486:	84aa                	mv	s1,a0
    80001488:	c139                	beqz	a0,800014ce <walk+0x82>
        return 0;
      memset(pagetable, 0, PGSIZE);
    8000148a:	6605                	lui	a2,0x1
    8000148c:	4581                	li	a1,0
    8000148e:	d4bff0ef          	jal	800011d8 <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    80001492:	00c4d793          	srli	a5,s1,0xc
    80001496:	07aa                	slli	a5,a5,0xa
    80001498:	0017e793          	ori	a5,a5,1
    8000149c:	00f93023          	sd	a5,0(s2)
  for(int level = 2; level > 0; level--) {
    800014a0:	3a5d                	addiw	s4,s4,-9
    800014a2:	036a0063          	beq	s4,s6,800014c2 <walk+0x76>
    pte_t *pte = &pagetable[PX(level, va)];
    800014a6:	0149d933          	srl	s2,s3,s4
    800014aa:	1ff97913          	andi	s2,s2,511
    800014ae:	090e                	slli	s2,s2,0x3
    800014b0:	9926                	add	s2,s2,s1
    if(*pte & PTE_V) {
    800014b2:	00093483          	ld	s1,0(s2)
    800014b6:	0014f793          	andi	a5,s1,1
    800014ba:	d3f1                	beqz	a5,8000147e <walk+0x32>
      pagetable = (pagetable_t)PTE2PA(*pte);
    800014bc:	80a9                	srli	s1,s1,0xa
    800014be:	04b2                	slli	s1,s1,0xc
    800014c0:	b7c5                	j	800014a0 <walk+0x54>
    }
  }
  return &pagetable[PX(0, va)];
    800014c2:	00c9d513          	srli	a0,s3,0xc
    800014c6:	1ff57513          	andi	a0,a0,511
    800014ca:	050e                	slli	a0,a0,0x3
    800014cc:	9526                	add	a0,a0,s1
}
    800014ce:	70e2                	ld	ra,56(sp)
    800014d0:	7442                	ld	s0,48(sp)
    800014d2:	74a2                	ld	s1,40(sp)
    800014d4:	7902                	ld	s2,32(sp)
    800014d6:	69e2                	ld	s3,24(sp)
    800014d8:	6a42                	ld	s4,16(sp)
    800014da:	6aa2                	ld	s5,8(sp)
    800014dc:	6b02                	ld	s6,0(sp)
    800014de:	6121                	addi	sp,sp,64
    800014e0:	8082                	ret
        return 0;
    800014e2:	4501                	li	a0,0
    800014e4:	b7ed                	j	800014ce <walk+0x82>

00000000800014e6 <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if(va >= MAXVA)
    800014e6:	57fd                	li	a5,-1
    800014e8:	83e9                	srli	a5,a5,0x1a
    800014ea:	00b7f463          	bgeu	a5,a1,800014f2 <walkaddr+0xc>
    return 0;
    800014ee:	4501                	li	a0,0
    return 0;
  if((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    800014f0:	8082                	ret
{
    800014f2:	1141                	addi	sp,sp,-16
    800014f4:	e406                	sd	ra,8(sp)
    800014f6:	e022                	sd	s0,0(sp)
    800014f8:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    800014fa:	4601                	li	a2,0
    800014fc:	f51ff0ef          	jal	8000144c <walk>
  if(pte == 0)
    80001500:	c105                	beqz	a0,80001520 <walkaddr+0x3a>
  if((*pte & PTE_V) == 0)
    80001502:	611c                	ld	a5,0(a0)
  if((*pte & PTE_U) == 0)
    80001504:	0117f693          	andi	a3,a5,17
    80001508:	4745                	li	a4,17
    return 0;
    8000150a:	4501                	li	a0,0
  if((*pte & PTE_U) == 0)
    8000150c:	00e68663          	beq	a3,a4,80001518 <walkaddr+0x32>
}
    80001510:	60a2                	ld	ra,8(sp)
    80001512:	6402                	ld	s0,0(sp)
    80001514:	0141                	addi	sp,sp,16
    80001516:	8082                	ret
  pa = PTE2PA(*pte);
    80001518:	83a9                	srli	a5,a5,0xa
    8000151a:	00c79513          	slli	a0,a5,0xc
  return pa;
    8000151e:	bfcd                	j	80001510 <walkaddr+0x2a>
    return 0;
    80001520:	4501                	li	a0,0
    80001522:	b7fd                	j	80001510 <walkaddr+0x2a>

0000000080001524 <mappages>:
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    80001524:	715d                	addi	sp,sp,-80
    80001526:	e486                	sd	ra,72(sp)
    80001528:	e0a2                	sd	s0,64(sp)
    8000152a:	fc26                	sd	s1,56(sp)
    8000152c:	f84a                	sd	s2,48(sp)
    8000152e:	f44e                	sd	s3,40(sp)
    80001530:	f052                	sd	s4,32(sp)
    80001532:	ec56                	sd	s5,24(sp)
    80001534:	e85a                	sd	s6,16(sp)
    80001536:	e45e                	sd	s7,8(sp)
    80001538:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    8000153a:	03459793          	slli	a5,a1,0x34
    8000153e:	e7a9                	bnez	a5,80001588 <mappages+0x64>
    80001540:	8aaa                	mv	s5,a0
    80001542:	8b3a                	mv	s6,a4
    panic("mappages: va not aligned");

  if((size % PGSIZE) != 0)
    80001544:	03461793          	slli	a5,a2,0x34
    80001548:	e7b1                	bnez	a5,80001594 <mappages+0x70>
    panic("mappages: size not aligned");

  if(size == 0)
    8000154a:	ca39                	beqz	a2,800015a0 <mappages+0x7c>
    panic("mappages: size");
  
  a = va;
  last = va + size - PGSIZE;
    8000154c:	77fd                	lui	a5,0xfffff
    8000154e:	963e                	add	a2,a2,a5
    80001550:	00b609b3          	add	s3,a2,a1
  a = va;
    80001554:	892e                	mv	s2,a1
    80001556:	40b68a33          	sub	s4,a3,a1
    if(*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if(a == last)
      break;
    a += PGSIZE;
    8000155a:	6b85                	lui	s7,0x1
    8000155c:	014904b3          	add	s1,s2,s4
    if((pte = walk(pagetable, a, 1)) == 0)
    80001560:	4605                	li	a2,1
    80001562:	85ca                	mv	a1,s2
    80001564:	8556                	mv	a0,s5
    80001566:	ee7ff0ef          	jal	8000144c <walk>
    8000156a:	c539                	beqz	a0,800015b8 <mappages+0x94>
    if(*pte & PTE_V)
    8000156c:	611c                	ld	a5,0(a0)
    8000156e:	8b85                	andi	a5,a5,1
    80001570:	ef95                	bnez	a5,800015ac <mappages+0x88>
    *pte = PA2PTE(pa) | perm | PTE_V;
    80001572:	80b1                	srli	s1,s1,0xc
    80001574:	04aa                	slli	s1,s1,0xa
    80001576:	0164e4b3          	or	s1,s1,s6
    8000157a:	0014e493          	ori	s1,s1,1
    8000157e:	e104                	sd	s1,0(a0)
    if(a == last)
    80001580:	05390863          	beq	s2,s3,800015d0 <mappages+0xac>
    a += PGSIZE;
    80001584:	995e                	add	s2,s2,s7
    if((pte = walk(pagetable, a, 1)) == 0)
    80001586:	bfd9                	j	8000155c <mappages+0x38>
    panic("mappages: va not aligned");
    80001588:	00007517          	auipc	a0,0x7
    8000158c:	c1050513          	addi	a0,a0,-1008 # 80008198 <etext+0x198>
    80001590:	a50ff0ef          	jal	800007e0 <panic>
    panic("mappages: size not aligned");
    80001594:	00007517          	auipc	a0,0x7
    80001598:	c2450513          	addi	a0,a0,-988 # 800081b8 <etext+0x1b8>
    8000159c:	a44ff0ef          	jal	800007e0 <panic>
    panic("mappages: size");
    800015a0:	00007517          	auipc	a0,0x7
    800015a4:	c3850513          	addi	a0,a0,-968 # 800081d8 <etext+0x1d8>
    800015a8:	a38ff0ef          	jal	800007e0 <panic>
      panic("mappages: remap");
    800015ac:	00007517          	auipc	a0,0x7
    800015b0:	c3c50513          	addi	a0,a0,-964 # 800081e8 <etext+0x1e8>
    800015b4:	a2cff0ef          	jal	800007e0 <panic>
      return -1;
    800015b8:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    800015ba:	60a6                	ld	ra,72(sp)
    800015bc:	6406                	ld	s0,64(sp)
    800015be:	74e2                	ld	s1,56(sp)
    800015c0:	7942                	ld	s2,48(sp)
    800015c2:	79a2                	ld	s3,40(sp)
    800015c4:	7a02                	ld	s4,32(sp)
    800015c6:	6ae2                	ld	s5,24(sp)
    800015c8:	6b42                	ld	s6,16(sp)
    800015ca:	6ba2                	ld	s7,8(sp)
    800015cc:	6161                	addi	sp,sp,80
    800015ce:	8082                	ret
  return 0;
    800015d0:	4501                	li	a0,0
    800015d2:	b7e5                	j	800015ba <mappages+0x96>

00000000800015d4 <kvmmap>:
{
    800015d4:	1141                	addi	sp,sp,-16
    800015d6:	e406                	sd	ra,8(sp)
    800015d8:	e022                	sd	s0,0(sp)
    800015da:	0800                	addi	s0,sp,16
    800015dc:	87b6                	mv	a5,a3
  if(mappages(kpgtbl, va, sz, pa, perm) != 0)
    800015de:	86b2                	mv	a3,a2
    800015e0:	863e                	mv	a2,a5
    800015e2:	f43ff0ef          	jal	80001524 <mappages>
    800015e6:	e509                	bnez	a0,800015f0 <kvmmap+0x1c>
}
    800015e8:	60a2                	ld	ra,8(sp)
    800015ea:	6402                	ld	s0,0(sp)
    800015ec:	0141                	addi	sp,sp,16
    800015ee:	8082                	ret
    panic("kvmmap");
    800015f0:	00007517          	auipc	a0,0x7
    800015f4:	c0850513          	addi	a0,a0,-1016 # 800081f8 <etext+0x1f8>
    800015f8:	9e8ff0ef          	jal	800007e0 <panic>

00000000800015fc <kvmmake>:
{
    800015fc:	1101                	addi	sp,sp,-32
    800015fe:	ec06                	sd	ra,24(sp)
    80001600:	e822                	sd	s0,16(sp)
    80001602:	e426                	sd	s1,8(sp)
    80001604:	e04a                	sd	s2,0(sp)
    80001606:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t) kalloc();
    80001608:	d1eff0ef          	jal	80000b26 <kalloc>
    8000160c:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    8000160e:	6605                	lui	a2,0x1
    80001610:	4581                	li	a1,0
    80001612:	bc7ff0ef          	jal	800011d8 <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    80001616:	4719                	li	a4,6
    80001618:	6685                	lui	a3,0x1
    8000161a:	10000637          	lui	a2,0x10000
    8000161e:	100005b7          	lui	a1,0x10000
    80001622:	8526                	mv	a0,s1
    80001624:	fb1ff0ef          	jal	800015d4 <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    80001628:	4719                	li	a4,6
    8000162a:	6685                	lui	a3,0x1
    8000162c:	10001637          	lui	a2,0x10001
    80001630:	100015b7          	lui	a1,0x10001
    80001634:	8526                	mv	a0,s1
    80001636:	f9fff0ef          	jal	800015d4 <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
    8000163a:	4719                	li	a4,6
    8000163c:	040006b7          	lui	a3,0x4000
    80001640:	0c000637          	lui	a2,0xc000
    80001644:	0c0005b7          	lui	a1,0xc000
    80001648:	8526                	mv	a0,s1
    8000164a:	f8bff0ef          	jal	800015d4 <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);
    8000164e:	00007917          	auipc	s2,0x7
    80001652:	9b290913          	addi	s2,s2,-1614 # 80008000 <etext>
    80001656:	4729                	li	a4,10
    80001658:	80007697          	auipc	a3,0x80007
    8000165c:	9a868693          	addi	a3,a3,-1624 # 8000 <_entry-0x7fff8000>
    80001660:	4605                	li	a2,1
    80001662:	067e                	slli	a2,a2,0x1f
    80001664:	85b2                	mv	a1,a2
    80001666:	8526                	mv	a0,s1
    80001668:	f6dff0ef          	jal	800015d4 <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);
    8000166c:	46c5                	li	a3,17
    8000166e:	06ee                	slli	a3,a3,0x1b
    80001670:	4719                	li	a4,6
    80001672:	412686b3          	sub	a3,a3,s2
    80001676:	864a                	mv	a2,s2
    80001678:	85ca                	mv	a1,s2
    8000167a:	8526                	mv	a0,s1
    8000167c:	f59ff0ef          	jal	800015d4 <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    80001680:	4729                	li	a4,10
    80001682:	6685                	lui	a3,0x1
    80001684:	00006617          	auipc	a2,0x6
    80001688:	97c60613          	addi	a2,a2,-1668 # 80007000 <_trampoline>
    8000168c:	040005b7          	lui	a1,0x4000
    80001690:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001692:	05b2                	slli	a1,a1,0xc
    80001694:	8526                	mv	a0,s1
    80001696:	f3fff0ef          	jal	800015d4 <kvmmap>
  proc_mapstacks(kpgtbl);
    8000169a:	8526                	mv	a0,s1
    8000169c:	7f4000ef          	jal	80001e90 <proc_mapstacks>
}
    800016a0:	8526                	mv	a0,s1
    800016a2:	60e2                	ld	ra,24(sp)
    800016a4:	6442                	ld	s0,16(sp)
    800016a6:	64a2                	ld	s1,8(sp)
    800016a8:	6902                	ld	s2,0(sp)
    800016aa:	6105                	addi	sp,sp,32
    800016ac:	8082                	ret

00000000800016ae <kvminit>:
{  
    800016ae:	1141                	addi	sp,sp,-16
    800016b0:	e406                	sd	ra,8(sp)
    800016b2:	e022                	sd	s0,0(sp)
    800016b4:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    800016b6:	f47ff0ef          	jal	800015fc <kvmmake>
    800016ba:	00007797          	auipc	a5,0x7
    800016be:	30a7bf23          	sd	a0,798(a5) # 800089d8 <kernel_pagetable>
}
    800016c2:	60a2                	ld	ra,8(sp)
    800016c4:	6402                	ld	s0,0(sp)
    800016c6:	0141                	addi	sp,sp,16
    800016c8:	8082                	ret

00000000800016ca <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    800016ca:	1101                	addi	sp,sp,-32
    800016cc:	ec06                	sd	ra,24(sp)
    800016ce:	e822                	sd	s0,16(sp)
    800016d0:	e426                	sd	s1,8(sp)
    800016d2:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t) kalloc();
    800016d4:	c52ff0ef          	jal	80000b26 <kalloc>
    800016d8:	84aa                	mv	s1,a0
  if(pagetable == 0)
    800016da:	c509                	beqz	a0,800016e4 <uvmcreate+0x1a>
    return 0;
  memset(pagetable, 0, PGSIZE);
    800016dc:	6605                	lui	a2,0x1
    800016de:	4581                	li	a1,0
    800016e0:	af9ff0ef          	jal	800011d8 <memset>
  return pagetable;
}
    800016e4:	8526                	mv	a0,s1
    800016e6:	60e2                	ld	ra,24(sp)
    800016e8:	6442                	ld	s0,16(sp)
    800016ea:	64a2                	ld	s1,8(sp)
    800016ec:	6105                	addi	sp,sp,32
    800016ee:	8082                	ret

00000000800016f0 <uvmunmap>:
// page-aligned. It's OK if the mappings don't exist.
// Optionally free the physical memory.

void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    800016f0:	715d                	addi	sp,sp,-80
    800016f2:	e486                	sd	ra,72(sp)
    800016f4:	e0a2                	sd	s0,64(sp)
    800016f6:	0880                	addi	s0,sp,80
  uint64 a;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    800016f8:	03459793          	slli	a5,a1,0x34
    800016fc:	e78d                	bnez	a5,80001726 <uvmunmap+0x36>
    800016fe:	f84a                	sd	s2,48(sp)
    80001700:	f052                	sd	s4,32(sp)
    80001702:	ec56                	sd	s5,24(sp)
    80001704:	e85a                	sd	s6,16(sp)
    80001706:	e45e                	sd	s7,8(sp)
    80001708:	e062                	sd	s8,0(sp)
    8000170a:	8aaa                	mv	s5,a0
    8000170c:	892e                	mv	s2,a1
    8000170e:	8c36                	mv	s8,a3
    panic("uvmunmap: not aligned");

  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80001710:	0632                	slli	a2,a2,0xc
    80001712:	00b60a33          	add	s4,a2,a1
    if((pte = walk(pagetable, a, 0)) == 0) 
      continue;

    if((*pte & PTE_S) && !(*pte & PTE_V)){
    80001716:	10000b93          	li	s7,256
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    8000171a:	6b05                	lui	s6,0x1
    8000171c:	0945fd63          	bgeu	a1,s4,800017b6 <uvmunmap+0xc6>
    80001720:	fc26                	sd	s1,56(sp)
    80001722:	f44e                	sd	s3,40(sp)
    80001724:	a8b1                	j	80001780 <uvmunmap+0x90>
    80001726:	fc26                	sd	s1,56(sp)
    80001728:	f84a                	sd	s2,48(sp)
    8000172a:	f44e                	sd	s3,40(sp)
    8000172c:	f052                	sd	s4,32(sp)
    8000172e:	ec56                	sd	s5,24(sp)
    80001730:	e85a                	sd	s6,16(sp)
    80001732:	e45e                	sd	s7,8(sp)
    80001734:	e062                	sd	s8,0(sp)
    panic("uvmunmap: not aligned");
    80001736:	00007517          	auipc	a0,0x7
    8000173a:	aca50513          	addi	a0,a0,-1334 # 80008200 <etext+0x200>
    8000173e:	8a2ff0ef          	jal	800007e0 <panic>
      // Extract the index using the shift (assuming 10-bit shift)
      int s_idx = (*pte) >> 10;

      acquire(&swap_lock);
    80001742:	0000f517          	auipc	a0,0xf
    80001746:	3b650513          	addi	a0,a0,950 # 80010af8 <swap_lock>
    8000174a:	9bbff0ef          	jal	80001104 <acquire>
      int s_idx = (*pte) >> 10;
    8000174e:	00a9d993          	srli	s3,s3,0xa
      // Wipe the physical swap slot data and mark as unused
      //memset(swap_space[s_idx],0,PGSIZE);
      swap_in_use[s_idx] = 0;
    80001752:	2981                	sext.w	s3,s3
    80001754:	098a                	slli	s3,s3,0x2
    80001756:	00010797          	auipc	a5,0x10
    8000175a:	bd278793          	addi	a5,a5,-1070 # 80011328 <swap_in_use>
    8000175e:	97ce                	add	a5,a5,s3
    80001760:	0007a023          	sw	zero,0(a5)
      release(&swap_lock);
    80001764:	0000f517          	auipc	a0,0xf
    80001768:	39450513          	addi	a0,a0,916 # 80010af8 <swap_lock>
    8000176c:	a31ff0ef          	jal	8000119c <release>

      // Clear the PTE so the slot is fully released
      *pte = 0;
    80001770:	0004b023          	sd	zero,0(s1)
      continue; 
    80001774:	a019                	j	8000177a <uvmunmap+0x8a>
    if(do_free){
      uint64 pa = PTE2PA(*pte);

      kfree_user(pa);
    }
    *pte = 0;
    80001776:	0004b023          	sd	zero,0(s1)
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    8000177a:	995a                	add	s2,s2,s6
    8000177c:	03497b63          	bgeu	s2,s4,800017b2 <uvmunmap+0xc2>
    if((pte = walk(pagetable, a, 0)) == 0) 
    80001780:	4601                	li	a2,0
    80001782:	85ca                	mv	a1,s2
    80001784:	8556                	mv	a0,s5
    80001786:	cc7ff0ef          	jal	8000144c <walk>
    8000178a:	84aa                	mv	s1,a0
    8000178c:	d57d                	beqz	a0,8000177a <uvmunmap+0x8a>
    if((*pte & PTE_S) && !(*pte & PTE_V)){
    8000178e:	00053983          	ld	s3,0(a0)
    80001792:	1019f793          	andi	a5,s3,257
    80001796:	fb7786e3          	beq	a5,s7,80001742 <uvmunmap+0x52>
    if((*pte & PTE_V) == 0)
    8000179a:	0019f793          	andi	a5,s3,1
    8000179e:	dff1                	beqz	a5,8000177a <uvmunmap+0x8a>
    if(do_free){
    800017a0:	fc0c0be3          	beqz	s8,80001776 <uvmunmap+0x86>
      uint64 pa = PTE2PA(*pte);
    800017a4:	00a9d993          	srli	s3,s3,0xa
      kfree_user(pa);
    800017a8:	00c99513          	slli	a0,s3,0xc
    800017ac:	821ff0ef          	jal	80000fcc <kfree_user>
    800017b0:	b7d9                	j	80001776 <uvmunmap+0x86>
    800017b2:	74e2                	ld	s1,56(sp)
    800017b4:	79a2                	ld	s3,40(sp)
    800017b6:	7942                	ld	s2,48(sp)
    800017b8:	7a02                	ld	s4,32(sp)
    800017ba:	6ae2                	ld	s5,24(sp)
    800017bc:	6b42                	ld	s6,16(sp)
    800017be:	6ba2                	ld	s7,8(sp)
    800017c0:	6c02                	ld	s8,0(sp)
  }
}
    800017c2:	60a6                	ld	ra,72(sp)
    800017c4:	6406                	ld	s0,64(sp)
    800017c6:	6161                	addi	sp,sp,80
    800017c8:	8082                	ret

00000000800017ca <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    800017ca:	1101                	addi	sp,sp,-32
    800017cc:	ec06                	sd	ra,24(sp)
    800017ce:	e822                	sd	s0,16(sp)
    800017d0:	e426                	sd	s1,8(sp)
    800017d2:	1000                	addi	s0,sp,32
  if(newsz >= oldsz)
    return oldsz;
    800017d4:	84ae                	mv	s1,a1
  if(newsz >= oldsz)
    800017d6:	00b67d63          	bgeu	a2,a1,800017f0 <uvmdealloc+0x26>
    800017da:	84b2                	mv	s1,a2

  if(PGROUNDUP(newsz) < PGROUNDUP(oldsz)){
    800017dc:	6785                	lui	a5,0x1
    800017de:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800017e0:	00f60733          	add	a4,a2,a5
    800017e4:	76fd                	lui	a3,0xfffff
    800017e6:	8f75                	and	a4,a4,a3
    800017e8:	97ae                	add	a5,a5,a1
    800017ea:	8ff5                	and	a5,a5,a3
    800017ec:	00f76863          	bltu	a4,a5,800017fc <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    800017f0:	8526                	mv	a0,s1
    800017f2:	60e2                	ld	ra,24(sp)
    800017f4:	6442                	ld	s0,16(sp)
    800017f6:	64a2                	ld	s1,8(sp)
    800017f8:	6105                	addi	sp,sp,32
    800017fa:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    800017fc:	8f99                	sub	a5,a5,a4
    800017fe:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    80001800:	4685                	li	a3,1
    80001802:	0007861b          	sext.w	a2,a5
    80001806:	85ba                	mv	a1,a4
    80001808:	ee9ff0ef          	jal	800016f0 <uvmunmap>
    8000180c:	b7d5                	j	800017f0 <uvmdealloc+0x26>

000000008000180e <uvmalloc>:
{
    8000180e:	715d                	addi	sp,sp,-80
    80001810:	e486                	sd	ra,72(sp)
    80001812:	e0a2                	sd	s0,64(sp)
    80001814:	fc26                	sd	s1,56(sp)
    80001816:	f052                	sd	s4,32(sp)
    80001818:	ec56                	sd	s5,24(sp)
    8000181a:	e45e                	sd	s7,8(sp)
    8000181c:	0880                	addi	s0,sp,80
    8000181e:	8aaa                	mv	s5,a0
    80001820:	84ae                	mv	s1,a1
    80001822:	8a32                	mv	s4,a2
    80001824:	8bb6                	mv	s7,a3
  struct proc* p = myproc();
    80001826:	7f8000ef          	jal	8000201e <myproc>
  if(newsz < oldsz)
    8000182a:	089a6363          	bltu	s4,s1,800018b0 <uvmalloc+0xa2>
    8000182e:	f44e                	sd	s3,40(sp)
    80001830:	e85a                	sd	s6,16(sp)
    80001832:	8b2a                	mv	s6,a0
  oldsz = PGROUNDUP(oldsz);
    80001834:	6785                	lui	a5,0x1
    80001836:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001838:	94be                	add	s1,s1,a5
    8000183a:	77fd                	lui	a5,0xfffff
    8000183c:	00f4f9b3          	and	s3,s1,a5
  for(a = oldsz; a < newsz; a += PGSIZE){
    80001840:	0949f163          	bgeu	s3,s4,800018c2 <uvmalloc+0xb4>
    80001844:	f84a                	sd	s2,48(sp)
    80001846:	894e                	mv	s2,s3
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    80001848:	012beb93          	ori	s7,s7,18
    mem = (char*)kalloc_user(a,p);
    8000184c:	85da                	mv	a1,s6
    8000184e:	854a                	mv	a0,s2
    80001850:	e8eff0ef          	jal	80000ede <kalloc_user>
    80001854:	84aa                	mv	s1,a0
    if(mem == 0){
    80001856:	c515                	beqz	a0,80001882 <uvmalloc+0x74>
    memset(mem, 0, PGSIZE);
    80001858:	6605                	lui	a2,0x1
    8000185a:	4581                	li	a1,0
    8000185c:	97dff0ef          	jal	800011d8 <memset>
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    80001860:	875e                	mv	a4,s7
    80001862:	86a6                	mv	a3,s1
    80001864:	6605                	lui	a2,0x1
    80001866:	85ca                	mv	a1,s2
    80001868:	8556                	mv	a0,s5
    8000186a:	cbbff0ef          	jal	80001524 <mappages>
    8000186e:	e505                	bnez	a0,80001896 <uvmalloc+0x88>
  for(a = oldsz; a < newsz; a += PGSIZE){
    80001870:	6785                	lui	a5,0x1
    80001872:	993e                	add	s2,s2,a5
    80001874:	fd496ce3          	bltu	s2,s4,8000184c <uvmalloc+0x3e>
  return newsz;
    80001878:	8552                	mv	a0,s4
    8000187a:	7942                	ld	s2,48(sp)
    8000187c:	79a2                	ld	s3,40(sp)
    8000187e:	6b42                	ld	s6,16(sp)
    80001880:	a80d                	j	800018b2 <uvmalloc+0xa4>
      uvmdealloc(pagetable, a, oldsz);
    80001882:	864e                	mv	a2,s3
    80001884:	85ca                	mv	a1,s2
    80001886:	8556                	mv	a0,s5
    80001888:	f43ff0ef          	jal	800017ca <uvmdealloc>
      return 0;
    8000188c:	4501                	li	a0,0
    8000188e:	7942                	ld	s2,48(sp)
    80001890:	79a2                	ld	s3,40(sp)
    80001892:	6b42                	ld	s6,16(sp)
    80001894:	a839                	j	800018b2 <uvmalloc+0xa4>
      kfree_user((uint64)mem);
    80001896:	8526                	mv	a0,s1
    80001898:	f34ff0ef          	jal	80000fcc <kfree_user>
      uvmdealloc(pagetable, a, oldsz);
    8000189c:	864e                	mv	a2,s3
    8000189e:	85ca                	mv	a1,s2
    800018a0:	8556                	mv	a0,s5
    800018a2:	f29ff0ef          	jal	800017ca <uvmdealloc>
      return 0;
    800018a6:	4501                	li	a0,0
    800018a8:	7942                	ld	s2,48(sp)
    800018aa:	79a2                	ld	s3,40(sp)
    800018ac:	6b42                	ld	s6,16(sp)
    800018ae:	a011                	j	800018b2 <uvmalloc+0xa4>
    return oldsz;
    800018b0:	8526                	mv	a0,s1
}
    800018b2:	60a6                	ld	ra,72(sp)
    800018b4:	6406                	ld	s0,64(sp)
    800018b6:	74e2                	ld	s1,56(sp)
    800018b8:	7a02                	ld	s4,32(sp)
    800018ba:	6ae2                	ld	s5,24(sp)
    800018bc:	6ba2                	ld	s7,8(sp)
    800018be:	6161                	addi	sp,sp,80
    800018c0:	8082                	ret
  return newsz;
    800018c2:	8552                	mv	a0,s4
    800018c4:	79a2                	ld	s3,40(sp)
    800018c6:	6b42                	ld	s6,16(sp)
    800018c8:	b7ed                	j	800018b2 <uvmalloc+0xa4>

00000000800018ca <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    800018ca:	7179                	addi	sp,sp,-48
    800018cc:	f406                	sd	ra,40(sp)
    800018ce:	f022                	sd	s0,32(sp)
    800018d0:	ec26                	sd	s1,24(sp)
    800018d2:	e84a                	sd	s2,16(sp)
    800018d4:	e44e                	sd	s3,8(sp)
    800018d6:	e052                	sd	s4,0(sp)
    800018d8:	1800                	addi	s0,sp,48
    800018da:	8a2a                	mv	s4,a0
  // there are 2^9 = 512 PTEs in a page table.
  for(int i = 0; i < 512; i++){
    800018dc:	84aa                	mv	s1,a0
    800018de:	6905                	lui	s2,0x1
    800018e0:	992a                	add	s2,s2,a0
    pte_t pte = pagetable[i];
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    800018e2:	4985                	li	s3,1
    800018e4:	a819                	j	800018fa <freewalk+0x30>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
    800018e6:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    800018e8:	00c79513          	slli	a0,a5,0xc
    800018ec:	fdfff0ef          	jal	800018ca <freewalk>
      pagetable[i] = 0;
    800018f0:	0004b023          	sd	zero,0(s1)
  for(int i = 0; i < 512; i++){
    800018f4:	04a1                	addi	s1,s1,8
    800018f6:	01248f63          	beq	s1,s2,80001914 <freewalk+0x4a>
    pte_t pte = pagetable[i];
    800018fa:	609c                	ld	a5,0(s1)
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    800018fc:	00f7f713          	andi	a4,a5,15
    80001900:	ff3703e3          	beq	a4,s3,800018e6 <freewalk+0x1c>
    } else if(pte & PTE_V){
    80001904:	8b85                	andi	a5,a5,1
    80001906:	d7fd                	beqz	a5,800018f4 <freewalk+0x2a>
      panic("freewalk: leaf");
    80001908:	00007517          	auipc	a0,0x7
    8000190c:	91050513          	addi	a0,a0,-1776 # 80008218 <etext+0x218>
    80001910:	ed1fe0ef          	jal	800007e0 <panic>
    }
  }
  kfree((void*)pagetable);
    80001914:	8552                	mv	a0,s4
    80001916:	906ff0ef          	jal	80000a1c <kfree>
}
    8000191a:	70a2                	ld	ra,40(sp)
    8000191c:	7402                	ld	s0,32(sp)
    8000191e:	64e2                	ld	s1,24(sp)
    80001920:	6942                	ld	s2,16(sp)
    80001922:	69a2                	ld	s3,8(sp)
    80001924:	6a02                	ld	s4,0(sp)
    80001926:	6145                	addi	sp,sp,48
    80001928:	8082                	ret

000000008000192a <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    8000192a:	1101                	addi	sp,sp,-32
    8000192c:	ec06                	sd	ra,24(sp)
    8000192e:	e822                	sd	s0,16(sp)
    80001930:	e426                	sd	s1,8(sp)
    80001932:	1000                	addi	s0,sp,32
    80001934:	84aa                	mv	s1,a0
  if(sz > 0)
    80001936:	e989                	bnez	a1,80001948 <uvmfree+0x1e>
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
  freewalk(pagetable);
    80001938:	8526                	mv	a0,s1
    8000193a:	f91ff0ef          	jal	800018ca <freewalk>
}
    8000193e:	60e2                	ld	ra,24(sp)
    80001940:	6442                	ld	s0,16(sp)
    80001942:	64a2                	ld	s1,8(sp)
    80001944:	6105                	addi	sp,sp,32
    80001946:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
    80001948:	6785                	lui	a5,0x1
    8000194a:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    8000194c:	95be                	add	a1,a1,a5
    8000194e:	4685                	li	a3,1
    80001950:	00c5d613          	srli	a2,a1,0xc
    80001954:	4581                	li	a1,0
    80001956:	d9bff0ef          	jal	800016f0 <uvmunmap>
    8000195a:	bff9                	j	80001938 <uvmfree+0xe>

000000008000195c <uvmcopy>:
// returns 0 on success, -1 on failure.
// frees any allocated pages on failure.

int
uvmcopy(pagetable_t old, pagetable_t new, struct proc *p, uint64 sz)
{
    8000195c:	7175                	addi	sp,sp,-144
    8000195e:	e506                	sd	ra,136(sp)
    80001960:	e122                	sd	s0,128(sp)
    80001962:	f0d2                	sd	s4,96(sp)
    80001964:	e0e2                	sd	s8,64(sp)
    80001966:	0900                	addi	s0,sp,144
    80001968:	8a2a                	mv	s4,a0
    8000196a:	f8b43023          	sd	a1,-128(s0)
    8000196e:	f6c43c23          	sd	a2,-136(s0)
    80001972:	8c36                	mv	s8,a3
  char *mem;
  char *bounce_buf;
  int blocks_per_page = PGSIZE / BSIZE;

  // Allocate a kernel buffer to prevent the stack overflow panic
  if((bounce_buf = kalloc()) == 0)
    80001974:	9b2ff0ef          	jal	80000b26 <kalloc>
    80001978:	1e050563          	beqz	a0,80001b62 <uvmcopy+0x206>
    8000197c:	f4ce                	sd	s3,104(sp)
    8000197e:	f46e                	sd	s11,40(sp)
    80001980:	8daa                	mv	s11,a0
    return -1;

  for(i = 0; i < sz; i += PGSIZE){
    80001982:	4981                	li	s3,0
    80001984:	1c0c0163          	beqz	s8,80001b46 <uvmcopy+0x1ea>
    80001988:	fca6                	sd	s1,120(sp)
    8000198a:	f8ca                	sd	s2,112(sp)
    8000198c:	ecd6                	sd	s5,88(sp)
    8000198e:	e8da                	sd	s6,80(sp)
    80001990:	e4de                	sd	s7,72(sp)
    80001992:	fc66                	sd	s9,56(sp)
    80001994:	f86a                	sd	s10,48(sp)
  retry_page:
    if((pte = walk(old, i, 0)) == 0)
      continue;

    // CASE A: Page is in Swap (Modified for Disk-to-Disk)
    if((*pte & PTE_S) && !(*pte & PTE_V)){
    80001996:	10000a93          	li	s5,256
    if((*pte & PTE_V) == 0)
      continue;

    // Snapshot the parent page before allocating the child's page,
    // since kalloc_user() may evict the parent's frame on another CPU.
    acquire(&frame_lock);
    8000199a:	0000fb97          	auipc	s7,0xf
    8000199e:	176b8b93          	addi	s7,s7,374 # 80010b10 <frame_lock>
      for(int s = 0; s < MAX_SWAP_FRAMES; s++){
    800019a2:	40000d13          	li	s10,1024
    800019a6:	a0e5                	j	80001a8e <uvmcopy+0x132>
      int old_s_idx = (*pte) >> 10;
    800019a8:	00a95913          	srli	s2,s2,0xa
    800019ac:	00090c9b          	sext.w	s9,s2
      acquire(&swap_lock);
    800019b0:	0000f517          	auipc	a0,0xf
    800019b4:	14850513          	addi	a0,a0,328 # 80010af8 <swap_lock>
    800019b8:	f4cff0ef          	jal	80001104 <acquire>
      for(int s = 0; s < MAX_SWAP_FRAMES; s++){
    800019bc:	00010797          	auipc	a5,0x10
    800019c0:	96c78793          	addi	a5,a5,-1684 # 80011328 <swap_in_use>
    800019c4:	4b01                	li	s6,0
        if(swap_in_use[s] == 0){
    800019c6:	4398                	lw	a4,0(a5)
    800019c8:	c329                	beqz	a4,80001a0a <uvmcopy+0xae>
      for(int s = 0; s < MAX_SWAP_FRAMES; s++){
    800019ca:	2b05                	addiw	s6,s6,1 # 1001 <_entry-0x7fffefff>
    800019cc:	0791                	addi	a5,a5,4
    800019ce:	ffab1ce3          	bne	s6,s10,800019c6 <uvmcopy+0x6a>
      release(&swap_lock);
    800019d2:	0000f517          	auipc	a0,0xf
    800019d6:	12650513          	addi	a0,a0,294 # 80010af8 <swap_lock>
    800019da:	fc2ff0ef          	jal	8000119c <release>
  return 0;

 err:
  // Free the buffer on error to prevent kernel memory leaks
  if(bounce_buf) 
    kfree(bounce_buf);
    800019de:	856e                	mv	a0,s11
    800019e0:	83cff0ef          	jal	80000a1c <kfree>
    
  uvmunmap(new, 0, i / PGSIZE, 1);
    800019e4:	4685                	li	a3,1
    800019e6:	00c9d613          	srli	a2,s3,0xc
    800019ea:	4581                	li	a1,0
    800019ec:	f8043503          	ld	a0,-128(s0)
    800019f0:	d01ff0ef          	jal	800016f0 <uvmunmap>
  return -1;
    800019f4:	557d                	li	a0,-1
    800019f6:	74e6                	ld	s1,120(sp)
    800019f8:	7946                	ld	s2,112(sp)
    800019fa:	79a6                	ld	s3,104(sp)
    800019fc:	6ae6                	ld	s5,88(sp)
    800019fe:	6b46                	ld	s6,80(sp)
    80001a00:	6ba6                	ld	s7,72(sp)
    80001a02:	7ce2                	ld	s9,56(sp)
    80001a04:	7d42                	ld	s10,48(sp)
    80001a06:	7da2                	ld	s11,40(sp)
    80001a08:	a2b9                	j	80001b56 <uvmcopy+0x1fa>
          swap_in_use[s] = 1;
    80001a0a:	002b1793          	slli	a5,s6,0x2
    80001a0e:	00010717          	auipc	a4,0x10
    80001a12:	91a70713          	addi	a4,a4,-1766 # 80011328 <swap_in_use>
    80001a16:	97ba                	add	a5,a5,a4
    80001a18:	4705                	li	a4,1
    80001a1a:	c398                	sw	a4,0(a5)
      release(&swap_lock);
    80001a1c:	0000f517          	auipc	a0,0xf
    80001a20:	0dc50513          	addi	a0,a0,220 # 80010af8 <swap_lock>
    80001a24:	f78ff0ef          	jal	8000119c <release>
      if(new_s_idx == -1) 
    80001a28:	57fd                	li	a5,-1
    80001a2a:	fafb0ae3          	beq	s6,a5,800019de <uvmcopy+0x82>
    80001a2e:	002c9c9b          	slliw	s9,s9,0x2
    80001a32:	0019079b          	addiw	a5,s2,1 # 1001 <_entry-0x7fffefff>
    80001a36:	0027979b          	slliw	a5,a5,0x2
    80001a3a:	f8f43423          	sd	a5,-120(s0)
    80001a3e:	412b093b          	subw	s2,s6,s2
    80001a42:	0029191b          	slliw	s2,s2,0x2
        raid_read(old_s_idx * blocks_per_page + j, bounce_buf);
    80001a46:	85ee                	mv	a1,s11
    80001a48:	8566                	mv	a0,s9
    80001a4a:	2c4050ef          	jal	80006d0e <raid_read>
        raid_write(new_s_idx * blocks_per_page + j, bounce_buf);
    80001a4e:	85ee                	mv	a1,s11
    80001a50:	012c853b          	addw	a0,s9,s2
    80001a54:	3e2050ef          	jal	80006e36 <raid_write>
      for (int j = 0; j < blocks_per_page; j++) {
    80001a58:	2c85                	addiw	s9,s9,1
    80001a5a:	f8843783          	ld	a5,-120(s0)
    80001a5e:	fefc94e3          	bne	s9,a5,80001a46 <uvmcopy+0xea>
      if((new_pte = walk(new, i, 1)) == 0)
    80001a62:	4605                	li	a2,1
    80001a64:	85ce                	mv	a1,s3
    80001a66:	f8043503          	ld	a0,-128(s0)
    80001a6a:	9e3ff0ef          	jal	8000144c <walk>
    80001a6e:	d925                	beqz	a0,800019de <uvmcopy+0x82>
      flags = PTE_FLAGS(*pte);
    80001a70:	609c                	ld	a5,0(s1)
      *new_pte = ((uint64)new_s_idx << 10) | flags;
    80001a72:	3ff7f793          	andi	a5,a5,1023
    80001a76:	0b2a                	slli	s6,s6,0xa
    80001a78:	0167e7b3          	or	a5,a5,s6
    80001a7c:	e11c                	sd	a5,0(a0)
      continue;
    80001a7e:	a021                	j	80001a86 <uvmcopy+0x12a>
      release(&frame_lock);
    80001a80:	855e                	mv	a0,s7
    80001a82:	f1aff0ef          	jal	8000119c <release>
  for(i = 0; i < sz; i += PGSIZE){
    80001a86:	6785                	lui	a5,0x1
    80001a88:	99be                	add	s3,s3,a5
    80001a8a:	0b89f763          	bgeu	s3,s8,80001b38 <uvmcopy+0x1dc>
    if((pte = walk(old, i, 0)) == 0)
    80001a8e:	4601                	li	a2,0
    80001a90:	85ce                	mv	a1,s3
    80001a92:	8552                	mv	a0,s4
    80001a94:	9b9ff0ef          	jal	8000144c <walk>
    80001a98:	84aa                	mv	s1,a0
    80001a9a:	d575                	beqz	a0,80001a86 <uvmcopy+0x12a>
    if((*pte & PTE_S) && !(*pte & PTE_V)){
    80001a9c:	00053903          	ld	s2,0(a0)
    80001aa0:	10197793          	andi	a5,s2,257
    80001aa4:	f15782e3          	beq	a5,s5,800019a8 <uvmcopy+0x4c>
    if((*pte & PTE_V) == 0)
    80001aa8:	00197913          	andi	s2,s2,1
    80001aac:	fc090de3          	beqz	s2,80001a86 <uvmcopy+0x12a>
    acquire(&frame_lock);
    80001ab0:	855e                	mv	a0,s7
    80001ab2:	e52ff0ef          	jal	80001104 <acquire>
    pte = walk(old, i, 0);
    80001ab6:	4601                	li	a2,0
    80001ab8:	85ce                	mv	a1,s3
    80001aba:	8552                	mv	a0,s4
    80001abc:	991ff0ef          	jal	8000144c <walk>
    if(pte == 0){
    80001ac0:	d161                	beqz	a0,80001a80 <uvmcopy+0x124>
    if((*pte & PTE_S) && !(*pte & PTE_V)){
    80001ac2:	611c                	ld	a5,0(a0)
    80001ac4:	1017f713          	andi	a4,a5,257
    80001ac8:	01571663          	bne	a4,s5,80001ad4 <uvmcopy+0x178>
      release(&frame_lock);
    80001acc:	855e                	mv	a0,s7
    80001ace:	eceff0ef          	jal	8000119c <release>
      goto retry_page;
    80001ad2:	bf75                	j	80001a8e <uvmcopy+0x132>
    if((*pte & PTE_V) == 0){
    80001ad4:	0017f713          	andi	a4,a5,1
    80001ad8:	cb29                	beqz	a4,80001b2a <uvmcopy+0x1ce>
    flags = PTE_FLAGS(*pte);
    80001ada:	3ff7f913          	andi	s2,a5,1023
    pa = PTE2PA(*pte);
    80001ade:	83a9                	srli	a5,a5,0xa
    memmove(bounce_buf, (char*)pa, PGSIZE);
    80001ae0:	6605                	lui	a2,0x1
    80001ae2:	00c79593          	slli	a1,a5,0xc
    80001ae6:	856e                	mv	a0,s11
    80001ae8:	f4cff0ef          	jal	80001234 <memmove>
    release(&frame_lock);
    80001aec:	0000f517          	auipc	a0,0xf
    80001af0:	02450513          	addi	a0,a0,36 # 80010b10 <frame_lock>
    80001af4:	ea8ff0ef          	jal	8000119c <release>
    if((mem = kalloc_user(i, p)) == 0)
    80001af8:	f7843583          	ld	a1,-136(s0)
    80001afc:	854e                	mv	a0,s3
    80001afe:	be0ff0ef          	jal	80000ede <kalloc_user>
    80001b02:	84aa                	mv	s1,a0
    80001b04:	ec050de3          	beqz	a0,800019de <uvmcopy+0x82>
    memmove(mem, bounce_buf, PGSIZE);
    80001b08:	6605                	lui	a2,0x1
    80001b0a:	85ee                	mv	a1,s11
    80001b0c:	f28ff0ef          	jal	80001234 <memmove>
    if(mappages(new, i, PGSIZE, (uint64)mem, flags) != 0){
    80001b10:	874a                	mv	a4,s2
    80001b12:	86a6                	mv	a3,s1
    80001b14:	6605                	lui	a2,0x1
    80001b16:	85ce                	mv	a1,s3
    80001b18:	f8043503          	ld	a0,-128(s0)
    80001b1c:	a09ff0ef          	jal	80001524 <mappages>
    80001b20:	d13d                	beqz	a0,80001a86 <uvmcopy+0x12a>
      kfree_user((uint64)mem);
    80001b22:	8526                	mv	a0,s1
    80001b24:	ca8ff0ef          	jal	80000fcc <kfree_user>
      goto err;
    80001b28:	bd5d                	j	800019de <uvmcopy+0x82>
      release(&frame_lock);
    80001b2a:	0000f517          	auipc	a0,0xf
    80001b2e:	fe650513          	addi	a0,a0,-26 # 80010b10 <frame_lock>
    80001b32:	e6aff0ef          	jal	8000119c <release>
      continue;
    80001b36:	bf81                	j	80001a86 <uvmcopy+0x12a>
    80001b38:	74e6                	ld	s1,120(sp)
    80001b3a:	7946                	ld	s2,112(sp)
    80001b3c:	6ae6                	ld	s5,88(sp)
    80001b3e:	6b46                	ld	s6,80(sp)
    80001b40:	6ba6                	ld	s7,72(sp)
    80001b42:	7ce2                	ld	s9,56(sp)
    80001b44:	7d42                	ld	s10,48(sp)
  kfree(bounce_buf);
    80001b46:	856e                	mv	a0,s11
    80001b48:	ed5fe0ef          	jal	80000a1c <kfree>
    80001b4c:	12000073          	sfence.vma
  return 0;
    80001b50:	4501                	li	a0,0
    80001b52:	79a6                	ld	s3,104(sp)
    80001b54:	7da2                	ld	s11,40(sp)
}
    80001b56:	60aa                	ld	ra,136(sp)
    80001b58:	640a                	ld	s0,128(sp)
    80001b5a:	7a06                	ld	s4,96(sp)
    80001b5c:	6c06                	ld	s8,64(sp)
    80001b5e:	6149                	addi	sp,sp,144
    80001b60:	8082                	ret
    return -1;
    80001b62:	557d                	li	a0,-1
    80001b64:	bfcd                	j	80001b56 <uvmcopy+0x1fa>

0000000080001b66 <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    80001b66:	1141                	addi	sp,sp,-16
    80001b68:	e406                	sd	ra,8(sp)
    80001b6a:	e022                	sd	s0,0(sp)
    80001b6c:	0800                	addi	s0,sp,16
  pte_t *pte;
  
  pte = walk(pagetable, va, 0);
    80001b6e:	4601                	li	a2,0
    80001b70:	8ddff0ef          	jal	8000144c <walk>
  if(pte == 0)
    80001b74:	c901                	beqz	a0,80001b84 <uvmclear+0x1e>
    panic("uvmclear");
  *pte &= ~PTE_U;
    80001b76:	611c                	ld	a5,0(a0)
    80001b78:	9bbd                	andi	a5,a5,-17
    80001b7a:	e11c                	sd	a5,0(a0)
}
    80001b7c:	60a2                	ld	ra,8(sp)
    80001b7e:	6402                	ld	s0,0(sp)
    80001b80:	0141                	addi	sp,sp,16
    80001b82:	8082                	ret
    panic("uvmclear");
    80001b84:	00006517          	auipc	a0,0x6
    80001b88:	6a450513          	addi	a0,a0,1700 # 80008228 <etext+0x228>
    80001b8c:	c55fe0ef          	jal	800007e0 <panic>

0000000080001b90 <copyinstr>:
copyinstr(pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
  uint64 n, va0, pa0;
  int got_null = 0;

  while(got_null == 0 && max > 0){
    80001b90:	c6dd                	beqz	a3,80001c3e <copyinstr+0xae>
{
    80001b92:	715d                	addi	sp,sp,-80
    80001b94:	e486                	sd	ra,72(sp)
    80001b96:	e0a2                	sd	s0,64(sp)
    80001b98:	fc26                	sd	s1,56(sp)
    80001b9a:	f84a                	sd	s2,48(sp)
    80001b9c:	f44e                	sd	s3,40(sp)
    80001b9e:	f052                	sd	s4,32(sp)
    80001ba0:	ec56                	sd	s5,24(sp)
    80001ba2:	e85a                	sd	s6,16(sp)
    80001ba4:	e45e                	sd	s7,8(sp)
    80001ba6:	0880                	addi	s0,sp,80
    80001ba8:	8a2a                	mv	s4,a0
    80001baa:	8b2e                	mv	s6,a1
    80001bac:	8bb2                	mv	s7,a2
    80001bae:	8936                	mv	s2,a3
    va0 = PGROUNDDOWN(srcva);
    80001bb0:	7afd                	lui	s5,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    80001bb2:	6985                	lui	s3,0x1
    80001bb4:	a825                	j	80001bec <copyinstr+0x5c>
      n = max;

    char *p = (char *) (pa0 + (srcva - va0));
    while(n > 0){
      if(*p == '\0'){
        *dst = '\0';
    80001bb6:	00078023          	sb	zero,0(a5) # 1000 <_entry-0x7ffff000>
    80001bba:	4785                	li	a5,1
      dst++;
    }

    srcva = va0 + PGSIZE;
  }
  if(got_null){
    80001bbc:	37fd                	addiw	a5,a5,-1
    80001bbe:	0007851b          	sext.w	a0,a5
    return 0;
  } else {
    return -1;
  }
}
    80001bc2:	60a6                	ld	ra,72(sp)
    80001bc4:	6406                	ld	s0,64(sp)
    80001bc6:	74e2                	ld	s1,56(sp)
    80001bc8:	7942                	ld	s2,48(sp)
    80001bca:	79a2                	ld	s3,40(sp)
    80001bcc:	7a02                	ld	s4,32(sp)
    80001bce:	6ae2                	ld	s5,24(sp)
    80001bd0:	6b42                	ld	s6,16(sp)
    80001bd2:	6ba2                	ld	s7,8(sp)
    80001bd4:	6161                	addi	sp,sp,80
    80001bd6:	8082                	ret
    80001bd8:	fff90713          	addi	a4,s2,-1
    80001bdc:	9742                	add	a4,a4,a6
      --max;
    80001bde:	40b70933          	sub	s2,a4,a1
    srcva = va0 + PGSIZE;
    80001be2:	01348bb3          	add	s7,s1,s3
  while(got_null == 0 && max > 0){
    80001be6:	04e58463          	beq	a1,a4,80001c2e <copyinstr+0x9e>
{
    80001bea:	8b3e                	mv	s6,a5
    va0 = PGROUNDDOWN(srcva);
    80001bec:	015bf4b3          	and	s1,s7,s5
    pa0 = walkaddr(pagetable, va0);
    80001bf0:	85a6                	mv	a1,s1
    80001bf2:	8552                	mv	a0,s4
    80001bf4:	8f3ff0ef          	jal	800014e6 <walkaddr>
    if(pa0 == 0)
    80001bf8:	cd0d                	beqz	a0,80001c32 <copyinstr+0xa2>
    n = PGSIZE - (srcva - va0);
    80001bfa:	417486b3          	sub	a3,s1,s7
    80001bfe:	96ce                	add	a3,a3,s3
    if(n > max)
    80001c00:	00d97363          	bgeu	s2,a3,80001c06 <copyinstr+0x76>
    80001c04:	86ca                	mv	a3,s2
    char *p = (char *) (pa0 + (srcva - va0));
    80001c06:	955e                	add	a0,a0,s7
    80001c08:	8d05                	sub	a0,a0,s1
    while(n > 0){
    80001c0a:	c695                	beqz	a3,80001c36 <copyinstr+0xa6>
    80001c0c:	87da                	mv	a5,s6
    80001c0e:	885a                	mv	a6,s6
      if(*p == '\0'){
    80001c10:	41650633          	sub	a2,a0,s6
    while(n > 0){
    80001c14:	96da                	add	a3,a3,s6
    80001c16:	85be                	mv	a1,a5
      if(*p == '\0'){
    80001c18:	00f60733          	add	a4,a2,a5
    80001c1c:	00074703          	lbu	a4,0(a4)
    80001c20:	db59                	beqz	a4,80001bb6 <copyinstr+0x26>
        *dst = *p;
    80001c22:	00e78023          	sb	a4,0(a5)
      dst++;
    80001c26:	0785                	addi	a5,a5,1
    while(n > 0){
    80001c28:	fed797e3          	bne	a5,a3,80001c16 <copyinstr+0x86>
    80001c2c:	b775                	j	80001bd8 <copyinstr+0x48>
    80001c2e:	4781                	li	a5,0
    80001c30:	b771                	j	80001bbc <copyinstr+0x2c>
      return -1;
    80001c32:	557d                	li	a0,-1
    80001c34:	b779                	j	80001bc2 <copyinstr+0x32>
    srcva = va0 + PGSIZE;
    80001c36:	6b85                	lui	s7,0x1
    80001c38:	9ba6                	add	s7,s7,s1
    80001c3a:	87da                	mv	a5,s6
    80001c3c:	b77d                	j	80001bea <copyinstr+0x5a>
  int got_null = 0;
    80001c3e:	4781                	li	a5,0
  if(got_null){
    80001c40:	37fd                	addiw	a5,a5,-1
    80001c42:	0007851b          	sext.w	a0,a5
}
    80001c46:	8082                	ret

0000000080001c48 <ismapped>:
  return mem;
}*/

int
ismapped(pagetable_t pagetable, uint64 va)
{
    80001c48:	1141                	addi	sp,sp,-16
    80001c4a:	e406                	sd	ra,8(sp)
    80001c4c:	e022                	sd	s0,0(sp)
    80001c4e:	0800                	addi	s0,sp,16
  pte_t *pte = walk(pagetable, va, 0);
    80001c50:	4601                	li	a2,0
    80001c52:	ffaff0ef          	jal	8000144c <walk>
  if (pte == 0) {
    80001c56:	c519                	beqz	a0,80001c64 <ismapped+0x1c>
    return 0;
  }
  if (*pte & PTE_V){
    80001c58:	6108                	ld	a0,0(a0)
    80001c5a:	8905                	andi	a0,a0,1
    return 1;
  }
  return 0;
}
    80001c5c:	60a2                	ld	ra,8(sp)
    80001c5e:	6402                	ld	s0,0(sp)
    80001c60:	0141                	addi	sp,sp,16
    80001c62:	8082                	ret
    return 0;
    80001c64:	4501                	li	a0,0
    80001c66:	bfdd                	j	80001c5c <ismapped+0x14>

0000000080001c68 <vmfault>:

//PA3-start
uint64 vmfault(pagetable_t pagetable, uint64 va, int read){
    80001c68:	7139                	addi	sp,sp,-64
    80001c6a:	fc06                	sd	ra,56(sp)
    80001c6c:	f822                	sd	s0,48(sp)
    80001c6e:	f04a                	sd	s2,32(sp)
    80001c70:	ec4e                	sd	s3,24(sp)
    80001c72:	e852                	sd	s4,16(sp)
    80001c74:	0080                	addi	s0,sp,64
    80001c76:	8a2a                	mv	s4,a0
    80001c78:	892e                	mv	s2,a1
  
  struct proc *p = myproc();
    80001c7a:	3a4000ef          	jal	8000201e <myproc>
  p->page_faults++;
    80001c7e:	4d3c                	lw	a5,88(a0)
    80001c80:	2785                	addiw	a5,a5,1
    80001c82:	cd3c                	sw	a5,88(a0)
  if (va >= p->sz) return 0; //out of bound of address space
    80001c84:	695c                	ld	a5,144(a0)
    80001c86:	4981                	li	s3,0
    80001c88:	00f96a63          	bltu	s2,a5,80001c9c <vmfault+0x34>
      kfree_user(new_mem);
      return 0;
    }
    return new_mem;
  }
}
    80001c8c:	854e                	mv	a0,s3
    80001c8e:	70e2                	ld	ra,56(sp)
    80001c90:	7442                	ld	s0,48(sp)
    80001c92:	7902                	ld	s2,32(sp)
    80001c94:	69e2                	ld	s3,24(sp)
    80001c96:	6a42                	ld	s4,16(sp)
    80001c98:	6121                	addi	sp,sp,64
    80001c9a:	8082                	ret
    80001c9c:	f426                	sd	s1,40(sp)
    80001c9e:	84aa                	mv	s1,a0
  va = PGROUNDDOWN(va);
    80001ca0:	77fd                	lui	a5,0xfffff
    80001ca2:	00f97933          	and	s2,s2,a5
  if(ismapped(pagetable,va)){
    80001ca6:	85ca                	mv	a1,s2
    80001ca8:	8552                	mv	a0,s4
    80001caa:	f9fff0ef          	jal	80001c48 <ismapped>
    return 0; 
    80001cae:	4981                	li	s3,0
  if(ismapped(pagetable,va)){
    80001cb0:	c119                	beqz	a0,80001cb6 <vmfault+0x4e>
    80001cb2:	74a2                	ld	s1,40(sp)
    80001cb4:	bfe1                	j	80001c8c <vmfault+0x24>
    80001cb6:	e456                	sd	s5,8(sp)
  uint64 new_mem = (uint64)kalloc_user(va,p);
    80001cb8:	85a6                	mv	a1,s1
    80001cba:	854a                	mv	a0,s2
    80001cbc:	a22ff0ef          	jal	80000ede <kalloc_user>
    80001cc0:	8aaa                	mv	s5,a0
  if(new_mem == 0){
    80001cc2:	c939                	beqz	a0,80001d18 <vmfault+0xb0>
  uint64 new_mem = (uint64)kalloc_user(va,p);
    80001cc4:	89aa                	mv	s3,a0
  pte_t *pte = walk(pagetable,va,0);
    80001cc6:	4601                	li	a2,0
    80001cc8:	85ca                	mv	a1,s2
    80001cca:	8552                	mv	a0,s4
    80001ccc:	f80ff0ef          	jal	8000144c <walk>
  if(pte && (*pte & PTE_S)){
    80001cd0:	c509                	beqz	a0,80001cda <vmfault+0x72>
    80001cd2:	611c                	ld	a5,0(a0)
    80001cd4:	1007f793          	andi	a5,a5,256
    80001cd8:	e38d                	bnez	a5,80001cfa <vmfault+0x92>
    memset((void *)new_mem,0,PGSIZE);
    80001cda:	6605                	lui	a2,0x1
    80001cdc:	4581                	li	a1,0
    80001cde:	8556                	mv	a0,s5
    80001ce0:	cf8ff0ef          	jal	800011d8 <memset>
    if(mappages(p->pagetable, va, PGSIZE,new_mem, PTE_W|PTE_U|PTE_R) != 0){
    80001ce4:	4759                	li	a4,22
    80001ce6:	86d6                	mv	a3,s5
    80001ce8:	6605                	lui	a2,0x1
    80001cea:	85ca                	mv	a1,s2
    80001cec:	6cc8                	ld	a0,152(s1)
    80001cee:	837ff0ef          	jal	80001524 <mappages>
    80001cf2:	ed01                	bnez	a0,80001d0a <vmfault+0xa2>
    80001cf4:	74a2                	ld	s1,40(sp)
    80001cf6:	6aa2                	ld	s5,8(sp)
    80001cf8:	bf51                	j	80001c8c <vmfault+0x24>
    restore_from_swap(p,va,new_mem);
    80001cfa:	8656                	mv	a2,s5
    80001cfc:	85ca                	mv	a1,s2
    80001cfe:	8526                	mv	a0,s1
    80001d00:	910ff0ef          	jal	80000e10 <restore_from_swap>
    return new_mem;
    80001d04:	74a2                	ld	s1,40(sp)
    80001d06:	6aa2                	ld	s5,8(sp)
    80001d08:	b751                	j	80001c8c <vmfault+0x24>
      kfree_user(new_mem);
    80001d0a:	8556                	mv	a0,s5
    80001d0c:	ac0ff0ef          	jal	80000fcc <kfree_user>
      return 0;
    80001d10:	4981                	li	s3,0
    80001d12:	74a2                	ld	s1,40(sp)
    80001d14:	6aa2                	ld	s5,8(sp)
    80001d16:	bf9d                	j	80001c8c <vmfault+0x24>
    80001d18:	74a2                	ld	s1,40(sp)
    80001d1a:	6aa2                	ld	s5,8(sp)
    80001d1c:	bf85                	j	80001c8c <vmfault+0x24>

0000000080001d1e <copyout>:
  while(len > 0){
    80001d1e:	c2cd                	beqz	a3,80001dc0 <copyout+0xa2>
{
    80001d20:	711d                	addi	sp,sp,-96
    80001d22:	ec86                	sd	ra,88(sp)
    80001d24:	e8a2                	sd	s0,80(sp)
    80001d26:	e4a6                	sd	s1,72(sp)
    80001d28:	f852                	sd	s4,48(sp)
    80001d2a:	f05a                	sd	s6,32(sp)
    80001d2c:	ec5e                	sd	s7,24(sp)
    80001d2e:	e862                	sd	s8,16(sp)
    80001d30:	1080                	addi	s0,sp,96
    80001d32:	8c2a                	mv	s8,a0
    80001d34:	8b2e                	mv	s6,a1
    80001d36:	8bb2                	mv	s7,a2
    80001d38:	8a36                	mv	s4,a3
    va0 = PGROUNDDOWN(dstva);
    80001d3a:	74fd                	lui	s1,0xfffff
    80001d3c:	8ced                	and	s1,s1,a1
    if(va0 >= MAXVA)
    80001d3e:	57fd                	li	a5,-1
    80001d40:	83e9                	srli	a5,a5,0x1a
    80001d42:	0897e163          	bltu	a5,s1,80001dc4 <copyout+0xa6>
    80001d46:	e0ca                	sd	s2,64(sp)
    80001d48:	fc4e                	sd	s3,56(sp)
    80001d4a:	f456                	sd	s5,40(sp)
    80001d4c:	e466                	sd	s9,8(sp)
    80001d4e:	e06a                	sd	s10,0(sp)
    80001d50:	6d05                	lui	s10,0x1
    80001d52:	8cbe                	mv	s9,a5
    80001d54:	a015                	j	80001d78 <copyout+0x5a>
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    80001d56:	409b0533          	sub	a0,s6,s1
    80001d5a:	0009861b          	sext.w	a2,s3
    80001d5e:	85de                	mv	a1,s7
    80001d60:	954a                	add	a0,a0,s2
    80001d62:	cd2ff0ef          	jal	80001234 <memmove>
    len -= n;
    80001d66:	413a0a33          	sub	s4,s4,s3
    src += n;
    80001d6a:	9bce                	add	s7,s7,s3
  while(len > 0){
    80001d6c:	040a0363          	beqz	s4,80001db2 <copyout+0x94>
    if(va0 >= MAXVA)
    80001d70:	055cec63          	bltu	s9,s5,80001dc8 <copyout+0xaa>
    80001d74:	84d6                	mv	s1,s5
    80001d76:	8b56                	mv	s6,s5
    pa0 = walkaddr(pagetable, va0);
    80001d78:	85a6                	mv	a1,s1
    80001d7a:	8562                	mv	a0,s8
    80001d7c:	f6aff0ef          	jal	800014e6 <walkaddr>
    80001d80:	892a                	mv	s2,a0
    if(pa0 == 0) {
    80001d82:	e901                	bnez	a0,80001d92 <copyout+0x74>
      if((pa0 = vmfault(pagetable, va0, 0)) == 0) {
    80001d84:	4601                	li	a2,0
    80001d86:	85a6                	mv	a1,s1
    80001d88:	8562                	mv	a0,s8
    80001d8a:	edfff0ef          	jal	80001c68 <vmfault>
    80001d8e:	892a                	mv	s2,a0
    80001d90:	c139                	beqz	a0,80001dd6 <copyout+0xb8>
    pte = walk(pagetable, va0, 0);
    80001d92:	4601                	li	a2,0
    80001d94:	85a6                	mv	a1,s1
    80001d96:	8562                	mv	a0,s8
    80001d98:	eb4ff0ef          	jal	8000144c <walk>
    if((*pte & PTE_W) == 0)
    80001d9c:	611c                	ld	a5,0(a0)
    80001d9e:	8b91                	andi	a5,a5,4
    80001da0:	c3b1                	beqz	a5,80001de4 <copyout+0xc6>
    n = PGSIZE - (dstva - va0);
    80001da2:	01a48ab3          	add	s5,s1,s10
    80001da6:	416a89b3          	sub	s3,s5,s6
    if(n > len)
    80001daa:	fb3a76e3          	bgeu	s4,s3,80001d56 <copyout+0x38>
    80001dae:	89d2                	mv	s3,s4
    80001db0:	b75d                	j	80001d56 <copyout+0x38>
  return 0;
    80001db2:	4501                	li	a0,0
    80001db4:	6906                	ld	s2,64(sp)
    80001db6:	79e2                	ld	s3,56(sp)
    80001db8:	7aa2                	ld	s5,40(sp)
    80001dba:	6ca2                	ld	s9,8(sp)
    80001dbc:	6d02                	ld	s10,0(sp)
    80001dbe:	a80d                	j	80001df0 <copyout+0xd2>
    80001dc0:	4501                	li	a0,0
}
    80001dc2:	8082                	ret
      return -1;
    80001dc4:	557d                	li	a0,-1
    80001dc6:	a02d                	j	80001df0 <copyout+0xd2>
    80001dc8:	557d                	li	a0,-1
    80001dca:	6906                	ld	s2,64(sp)
    80001dcc:	79e2                	ld	s3,56(sp)
    80001dce:	7aa2                	ld	s5,40(sp)
    80001dd0:	6ca2                	ld	s9,8(sp)
    80001dd2:	6d02                	ld	s10,0(sp)
    80001dd4:	a831                	j	80001df0 <copyout+0xd2>
        return -1;
    80001dd6:	557d                	li	a0,-1
    80001dd8:	6906                	ld	s2,64(sp)
    80001dda:	79e2                	ld	s3,56(sp)
    80001ddc:	7aa2                	ld	s5,40(sp)
    80001dde:	6ca2                	ld	s9,8(sp)
    80001de0:	6d02                	ld	s10,0(sp)
    80001de2:	a039                	j	80001df0 <copyout+0xd2>
      return -1;
    80001de4:	557d                	li	a0,-1
    80001de6:	6906                	ld	s2,64(sp)
    80001de8:	79e2                	ld	s3,56(sp)
    80001dea:	7aa2                	ld	s5,40(sp)
    80001dec:	6ca2                	ld	s9,8(sp)
    80001dee:	6d02                	ld	s10,0(sp)
}
    80001df0:	60e6                	ld	ra,88(sp)
    80001df2:	6446                	ld	s0,80(sp)
    80001df4:	64a6                	ld	s1,72(sp)
    80001df6:	7a42                	ld	s4,48(sp)
    80001df8:	7b02                	ld	s6,32(sp)
    80001dfa:	6be2                	ld	s7,24(sp)
    80001dfc:	6c42                	ld	s8,16(sp)
    80001dfe:	6125                	addi	sp,sp,96
    80001e00:	8082                	ret

0000000080001e02 <copyin>:
  while(len > 0){
    80001e02:	c6c9                	beqz	a3,80001e8c <copyin+0x8a>
{
    80001e04:	715d                	addi	sp,sp,-80
    80001e06:	e486                	sd	ra,72(sp)
    80001e08:	e0a2                	sd	s0,64(sp)
    80001e0a:	fc26                	sd	s1,56(sp)
    80001e0c:	f84a                	sd	s2,48(sp)
    80001e0e:	f44e                	sd	s3,40(sp)
    80001e10:	f052                	sd	s4,32(sp)
    80001e12:	ec56                	sd	s5,24(sp)
    80001e14:	e85a                	sd	s6,16(sp)
    80001e16:	e45e                	sd	s7,8(sp)
    80001e18:	e062                	sd	s8,0(sp)
    80001e1a:	0880                	addi	s0,sp,80
    80001e1c:	8baa                	mv	s7,a0
    80001e1e:	8aae                	mv	s5,a1
    80001e20:	8932                	mv	s2,a2
    80001e22:	8a36                	mv	s4,a3
    va0 = PGROUNDDOWN(srcva);
    80001e24:	7c7d                	lui	s8,0xfffff
    n = PGSIZE - (srcva - va0);
    80001e26:	6b05                	lui	s6,0x1
    80001e28:	a035                	j	80001e54 <copyin+0x52>
    80001e2a:	412984b3          	sub	s1,s3,s2
    80001e2e:	94da                	add	s1,s1,s6
    if(n > len)
    80001e30:	009a7363          	bgeu	s4,s1,80001e36 <copyin+0x34>
    80001e34:	84d2                	mv	s1,s4
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    80001e36:	413905b3          	sub	a1,s2,s3
    80001e3a:	0004861b          	sext.w	a2,s1
    80001e3e:	95aa                	add	a1,a1,a0
    80001e40:	8556                	mv	a0,s5
    80001e42:	bf2ff0ef          	jal	80001234 <memmove>
    len -= n;
    80001e46:	409a0a33          	sub	s4,s4,s1
    dst += n;
    80001e4a:	9aa6                	add	s5,s5,s1
    srcva = va0 + PGSIZE;
    80001e4c:	01698933          	add	s2,s3,s6
  while(len > 0){
    80001e50:	020a0163          	beqz	s4,80001e72 <copyin+0x70>
    va0 = PGROUNDDOWN(srcva);
    80001e54:	018979b3          	and	s3,s2,s8
    pa0 = walkaddr(pagetable, va0);
    80001e58:	85ce                	mv	a1,s3
    80001e5a:	855e                	mv	a0,s7
    80001e5c:	e8aff0ef          	jal	800014e6 <walkaddr>
    if(pa0 == 0) {
    80001e60:	f569                	bnez	a0,80001e2a <copyin+0x28>
      if((pa0 = vmfault(pagetable, va0, 0)) == 0) {
    80001e62:	4601                	li	a2,0
    80001e64:	85ce                	mv	a1,s3
    80001e66:	855e                	mv	a0,s7
    80001e68:	e01ff0ef          	jal	80001c68 <vmfault>
    80001e6c:	fd5d                	bnez	a0,80001e2a <copyin+0x28>
        return -1;
    80001e6e:	557d                	li	a0,-1
    80001e70:	a011                	j	80001e74 <copyin+0x72>
  return 0;
    80001e72:	4501                	li	a0,0
}
    80001e74:	60a6                	ld	ra,72(sp)
    80001e76:	6406                	ld	s0,64(sp)
    80001e78:	74e2                	ld	s1,56(sp)
    80001e7a:	7942                	ld	s2,48(sp)
    80001e7c:	79a2                	ld	s3,40(sp)
    80001e7e:	7a02                	ld	s4,32(sp)
    80001e80:	6ae2                	ld	s5,24(sp)
    80001e82:	6b42                	ld	s6,16(sp)
    80001e84:	6ba2                	ld	s7,8(sp)
    80001e86:	6c02                	ld	s8,0(sp)
    80001e88:	6161                	addi	sp,sp,80
    80001e8a:	8082                	ret
  return 0;
    80001e8c:	4501                	li	a0,0
}
    80001e8e:	8082                	ret

0000000080001e90 <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    80001e90:	7139                	addi	sp,sp,-64
    80001e92:	fc06                	sd	ra,56(sp)
    80001e94:	f822                	sd	s0,48(sp)
    80001e96:	f426                	sd	s1,40(sp)
    80001e98:	f04a                	sd	s2,32(sp)
    80001e9a:	ec4e                	sd	s3,24(sp)
    80001e9c:	e852                	sd	s4,16(sp)
    80001e9e:	e456                	sd	s5,8(sp)
    80001ea0:	e05a                	sd	s6,0(sp)
    80001ea2:	0080                	addi	s0,sp,64
    80001ea4:	8a2a                	mv	s4,a0
  struct proc *p;
  
  for(p = proc; p < &proc[NPROC]; p++) {
    80001ea6:	00411497          	auipc	s1,0x411
    80001eaa:	8da48493          	addi	s1,s1,-1830 # 80412780 <proc>
    char *pa = kalloc();
    if(pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int) (p - proc));
    80001eae:	8b26                	mv	s6,s1
    80001eb0:	ff84c937          	lui	s2,0xff84c
    80001eb4:	da190913          	addi	s2,s2,-607 # ffffffffff84bda1 <end+0xffffffff7f427049>
    80001eb8:	0936                	slli	s2,s2,0xd
    80001eba:	5ed90913          	addi	s2,s2,1517
    80001ebe:	093a                	slli	s2,s2,0xe
    80001ec0:	25f90913          	addi	s2,s2,607
    80001ec4:	0936                	slli	s2,s2,0xd
    80001ec6:	a1390913          	addi	s2,s2,-1517
    80001eca:	040009b7          	lui	s3,0x4000
    80001ece:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    80001ed0:	09b2                	slli	s3,s3,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    80001ed2:	00417a97          	auipc	s5,0x417
    80001ed6:	4aea8a93          	addi	s5,s5,1198 # 80419380 <tickslock>
    char *pa = kalloc();
    80001eda:	c4dfe0ef          	jal	80000b26 <kalloc>
    80001ede:	862a                	mv	a2,a0
    if(pa == 0)
    80001ee0:	cd15                	beqz	a0,80001f1c <proc_mapstacks+0x8c>
    uint64 va = KSTACK((int) (p - proc));
    80001ee2:	416485b3          	sub	a1,s1,s6
    80001ee6:	8591                	srai	a1,a1,0x4
    80001ee8:	032585b3          	mul	a1,a1,s2
    80001eec:	2585                	addiw	a1,a1,1
    80001eee:	00d5959b          	slliw	a1,a1,0xd
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80001ef2:	4719                	li	a4,6
    80001ef4:	6685                	lui	a3,0x1
    80001ef6:	40b985b3          	sub	a1,s3,a1
    80001efa:	8552                	mv	a0,s4
    80001efc:	ed8ff0ef          	jal	800015d4 <kvmmap>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001f00:	1b048493          	addi	s1,s1,432
    80001f04:	fd549be3          	bne	s1,s5,80001eda <proc_mapstacks+0x4a>
  }
}
    80001f08:	70e2                	ld	ra,56(sp)
    80001f0a:	7442                	ld	s0,48(sp)
    80001f0c:	74a2                	ld	s1,40(sp)
    80001f0e:	7902                	ld	s2,32(sp)
    80001f10:	69e2                	ld	s3,24(sp)
    80001f12:	6a42                	ld	s4,16(sp)
    80001f14:	6aa2                	ld	s5,8(sp)
    80001f16:	6b02                	ld	s6,0(sp)
    80001f18:	6121                	addi	sp,sp,64
    80001f1a:	8082                	ret
      panic("kalloc");
    80001f1c:	00006517          	auipc	a0,0x6
    80001f20:	31c50513          	addi	a0,a0,796 # 80008238 <etext+0x238>
    80001f24:	8bdfe0ef          	jal	800007e0 <panic>

0000000080001f28 <procinit>:

// initialize the proc table.
void
procinit(void)
{
    80001f28:	7139                	addi	sp,sp,-64
    80001f2a:	fc06                	sd	ra,56(sp)
    80001f2c:	f822                	sd	s0,48(sp)
    80001f2e:	f426                	sd	s1,40(sp)
    80001f30:	f04a                	sd	s2,32(sp)
    80001f32:	ec4e                	sd	s3,24(sp)
    80001f34:	e852                	sd	s4,16(sp)
    80001f36:	e456                	sd	s5,8(sp)
    80001f38:	e05a                	sd	s6,0(sp)
    80001f3a:	0080                	addi	s0,sp,64
  struct proc *p;
  
  initlock(&pid_lock, "nextpid");
    80001f3c:	00006597          	auipc	a1,0x6
    80001f40:	30458593          	addi	a1,a1,772 # 80008240 <etext+0x240>
    80001f44:	00410517          	auipc	a0,0x410
    80001f48:	3e450513          	addi	a0,a0,996 # 80412328 <pid_lock>
    80001f4c:	938ff0ef          	jal	80001084 <initlock>
  initlock(&wait_lock, "wait_lock");
    80001f50:	00006597          	auipc	a1,0x6
    80001f54:	2f858593          	addi	a1,a1,760 # 80008248 <etext+0x248>
    80001f58:	00410517          	auipc	a0,0x410
    80001f5c:	3e850513          	addi	a0,a0,1000 # 80412340 <wait_lock>
    80001f60:	924ff0ef          	jal	80001084 <initlock>
  initlock(&schedule_lock,"last_scheduled");
    80001f64:	00006597          	auipc	a1,0x6
    80001f68:	2f458593          	addi	a1,a1,756 # 80008258 <etext+0x258>
    80001f6c:	00410517          	auipc	a0,0x410
    80001f70:	3ec50513          	addi	a0,a0,1004 # 80412358 <schedule_lock>
    80001f74:	910ff0ef          	jal	80001084 <initlock>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001f78:	00411497          	auipc	s1,0x411
    80001f7c:	80848493          	addi	s1,s1,-2040 # 80412780 <proc>
      initlock(&p->lock, "proc");
    80001f80:	00006b17          	auipc	s6,0x6
    80001f84:	2e8b0b13          	addi	s6,s6,744 # 80008268 <etext+0x268>
      p->state = UNUSED;
      p->kstack = KSTACK((int) (p - proc));
    80001f88:	8aa6                	mv	s5,s1
    80001f8a:	ff84c937          	lui	s2,0xff84c
    80001f8e:	da190913          	addi	s2,s2,-607 # ffffffffff84bda1 <end+0xffffffff7f427049>
    80001f92:	0936                	slli	s2,s2,0xd
    80001f94:	5ed90913          	addi	s2,s2,1517
    80001f98:	093a                	slli	s2,s2,0xe
    80001f9a:	25f90913          	addi	s2,s2,607
    80001f9e:	0936                	slli	s2,s2,0xd
    80001fa0:	a1390913          	addi	s2,s2,-1517
    80001fa4:	040009b7          	lui	s3,0x4000
    80001fa8:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    80001faa:	09b2                	slli	s3,s3,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    80001fac:	00417a17          	auipc	s4,0x417
    80001fb0:	3d4a0a13          	addi	s4,s4,980 # 80419380 <tickslock>
      initlock(&p->lock, "proc");
    80001fb4:	85da                	mv	a1,s6
    80001fb6:	8526                	mv	a0,s1
    80001fb8:	8ccff0ef          	jal	80001084 <initlock>
      p->state = UNUSED;
    80001fbc:	0004ac23          	sw	zero,24(s1)
      p->kstack = KSTACK((int) (p - proc));
    80001fc0:	415487b3          	sub	a5,s1,s5
    80001fc4:	8791                	srai	a5,a5,0x4
    80001fc6:	032787b3          	mul	a5,a5,s2
    80001fca:	2785                	addiw	a5,a5,1 # fffffffffffff001 <end+0xffffffff7fbda2a9>
    80001fcc:	00d7979b          	slliw	a5,a5,0xd
    80001fd0:	40f987b3          	sub	a5,s3,a5
    80001fd4:	e4dc                	sd	a5,136(s1)
  for(p = proc; p < &proc[NPROC]; p++) {
    80001fd6:	1b048493          	addi	s1,s1,432
    80001fda:	fd449de3          	bne	s1,s4,80001fb4 <procinit+0x8c>
  }
}
    80001fde:	70e2                	ld	ra,56(sp)
    80001fe0:	7442                	ld	s0,48(sp)
    80001fe2:	74a2                	ld	s1,40(sp)
    80001fe4:	7902                	ld	s2,32(sp)
    80001fe6:	69e2                	ld	s3,24(sp)
    80001fe8:	6a42                	ld	s4,16(sp)
    80001fea:	6aa2                	ld	s5,8(sp)
    80001fec:	6b02                	ld	s6,0(sp)
    80001fee:	6121                	addi	sp,sp,64
    80001ff0:	8082                	ret

0000000080001ff2 <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    80001ff2:	1141                	addi	sp,sp,-16
    80001ff4:	e422                	sd	s0,8(sp)
    80001ff6:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r" (x) );
    80001ff8:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    80001ffa:	2501                	sext.w	a0,a0
    80001ffc:	6422                	ld	s0,8(sp)
    80001ffe:	0141                	addi	sp,sp,16
    80002000:	8082                	ret

0000000080002002 <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu*
mycpu(void)
{
    80002002:	1141                	addi	sp,sp,-16
    80002004:	e422                	sd	s0,8(sp)
    80002006:	0800                	addi	s0,sp,16
    80002008:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    8000200a:	2781                	sext.w	a5,a5
    8000200c:	079e                	slli	a5,a5,0x7
  return c;
}
    8000200e:	00410517          	auipc	a0,0x410
    80002012:	36250513          	addi	a0,a0,866 # 80412370 <cpus>
    80002016:	953e                	add	a0,a0,a5
    80002018:	6422                	ld	s0,8(sp)
    8000201a:	0141                	addi	sp,sp,16
    8000201c:	8082                	ret

000000008000201e <myproc>:

// Return the current struct proc *, or zero if none.
struct proc*
myproc(void)
{
    8000201e:	1101                	addi	sp,sp,-32
    80002020:	ec06                	sd	ra,24(sp)
    80002022:	e822                	sd	s0,16(sp)
    80002024:	e426                	sd	s1,8(sp)
    80002026:	1000                	addi	s0,sp,32
  push_off();
    80002028:	89cff0ef          	jal	800010c4 <push_off>
    8000202c:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    8000202e:	2781                	sext.w	a5,a5
    80002030:	079e                	slli	a5,a5,0x7
    80002032:	00410717          	auipc	a4,0x410
    80002036:	2f670713          	addi	a4,a4,758 # 80412328 <pid_lock>
    8000203a:	97ba                	add	a5,a5,a4
    8000203c:	67a4                	ld	s1,72(a5)
  pop_off();
    8000203e:	90aff0ef          	jal	80001148 <pop_off>
  return p;
}
    80002042:	8526                	mv	a0,s1
    80002044:	60e2                	ld	ra,24(sp)
    80002046:	6442                	ld	s0,16(sp)
    80002048:	64a2                	ld	s1,8(sp)
    8000204a:	6105                	addi	sp,sp,32
    8000204c:	8082                	ret

000000008000204e <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    8000204e:	7179                	addi	sp,sp,-48
    80002050:	f406                	sd	ra,40(sp)
    80002052:	f022                	sd	s0,32(sp)
    80002054:	ec26                	sd	s1,24(sp)
    80002056:	1800                	addi	s0,sp,48
  extern char userret[];
  static int first = 1;
  struct proc *p = myproc();
    80002058:	fc7ff0ef          	jal	8000201e <myproc>
    8000205c:	84aa                	mv	s1,a0

  // Still holding p->lock from scheduler.
  release(&p->lock);
    8000205e:	93eff0ef          	jal	8000119c <release>

  if (first) {
    80002062:	00007797          	auipc	a5,0x7
    80002066:	94e7a783          	lw	a5,-1714(a5) # 800089b0 <first.1>
    8000206a:	cf8d                	beqz	a5,800020a4 <forkret+0x56>
    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    8000206c:	4505                	li	a0,1
    8000206e:	562020ef          	jal	800045d0 <fsinit>

    first = 0;
    80002072:	00007797          	auipc	a5,0x7
    80002076:	9207af23          	sw	zero,-1730(a5) # 800089b0 <first.1>
    // ensure other cores see first=0.
    __sync_synchronize();
    8000207a:	0ff0000f          	fence

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){ "/init", 0 });
    8000207e:	00006517          	auipc	a0,0x6
    80002082:	1f250513          	addi	a0,a0,498 # 80008270 <etext+0x270>
    80002086:	fca43823          	sd	a0,-48(s0)
    8000208a:	fc043c23          	sd	zero,-40(s0)
    8000208e:	fd040593          	addi	a1,s0,-48
    80002092:	648030ef          	jal	800056da <kexec>
    80002096:	70dc                	ld	a5,160(s1)
    80002098:	fba8                	sd	a0,112(a5)
    if (p->trapframe->a0 == -1) {
    8000209a:	70dc                	ld	a5,160(s1)
    8000209c:	7bb8                	ld	a4,112(a5)
    8000209e:	57fd                	li	a5,-1
    800020a0:	02f70d63          	beq	a4,a5,800020da <forkret+0x8c>
      panic("exec");
    }
  }

  // return to user space, mimicing usertrap()'s return.
  prepare_return();
    800020a4:	7eb000ef          	jal	8000308e <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    800020a8:	6cc8                	ld	a0,152(s1)
    800020aa:	8131                	srli	a0,a0,0xc
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    800020ac:	04000737          	lui	a4,0x4000
    800020b0:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    800020b2:	0732                	slli	a4,a4,0xc
    800020b4:	00005797          	auipc	a5,0x5
    800020b8:	fe878793          	addi	a5,a5,-24 # 8000709c <userret>
    800020bc:	00005697          	auipc	a3,0x5
    800020c0:	f4468693          	addi	a3,a3,-188 # 80007000 <_trampoline>
    800020c4:	8f95                	sub	a5,a5,a3
    800020c6:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    800020c8:	577d                	li	a4,-1
    800020ca:	177e                	slli	a4,a4,0x3f
    800020cc:	8d59                	or	a0,a0,a4
    800020ce:	9782                	jalr	a5
}
    800020d0:	70a2                	ld	ra,40(sp)
    800020d2:	7402                	ld	s0,32(sp)
    800020d4:	64e2                	ld	s1,24(sp)
    800020d6:	6145                	addi	sp,sp,48
    800020d8:	8082                	ret
      panic("exec");
    800020da:	00006517          	auipc	a0,0x6
    800020de:	19e50513          	addi	a0,a0,414 # 80008278 <etext+0x278>
    800020e2:	efefe0ef          	jal	800007e0 <panic>

00000000800020e6 <allocpid>:
{
    800020e6:	1101                	addi	sp,sp,-32
    800020e8:	ec06                	sd	ra,24(sp)
    800020ea:	e822                	sd	s0,16(sp)
    800020ec:	e426                	sd	s1,8(sp)
    800020ee:	e04a                	sd	s2,0(sp)
    800020f0:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    800020f2:	00410917          	auipc	s2,0x410
    800020f6:	23690913          	addi	s2,s2,566 # 80412328 <pid_lock>
    800020fa:	854a                	mv	a0,s2
    800020fc:	808ff0ef          	jal	80001104 <acquire>
  pid = nextpid;
    80002100:	00007797          	auipc	a5,0x7
    80002104:	8b478793          	addi	a5,a5,-1868 # 800089b4 <nextpid>
    80002108:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    8000210a:	0014871b          	addiw	a4,s1,1
    8000210e:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80002110:	854a                	mv	a0,s2
    80002112:	88aff0ef          	jal	8000119c <release>
}
    80002116:	8526                	mv	a0,s1
    80002118:	60e2                	ld	ra,24(sp)
    8000211a:	6442                	ld	s0,16(sp)
    8000211c:	64a2                	ld	s1,8(sp)
    8000211e:	6902                	ld	s2,0(sp)
    80002120:	6105                	addi	sp,sp,32
    80002122:	8082                	ret

0000000080002124 <proc_pagetable>:
{
    80002124:	1101                	addi	sp,sp,-32
    80002126:	ec06                	sd	ra,24(sp)
    80002128:	e822                	sd	s0,16(sp)
    8000212a:	e426                	sd	s1,8(sp)
    8000212c:	e04a                	sd	s2,0(sp)
    8000212e:	1000                	addi	s0,sp,32
    80002130:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80002132:	d98ff0ef          	jal	800016ca <uvmcreate>
    80002136:	84aa                	mv	s1,a0
  if(pagetable == 0)
    80002138:	cd05                	beqz	a0,80002170 <proc_pagetable+0x4c>
  if(mappages(pagetable, TRAMPOLINE, PGSIZE,
    8000213a:	4729                	li	a4,10
    8000213c:	00005697          	auipc	a3,0x5
    80002140:	ec468693          	addi	a3,a3,-316 # 80007000 <_trampoline>
    80002144:	6605                	lui	a2,0x1
    80002146:	040005b7          	lui	a1,0x4000
    8000214a:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    8000214c:	05b2                	slli	a1,a1,0xc
    8000214e:	bd6ff0ef          	jal	80001524 <mappages>
    80002152:	02054663          	bltz	a0,8000217e <proc_pagetable+0x5a>
  if(mappages(pagetable, TRAPFRAME, PGSIZE,
    80002156:	4719                	li	a4,6
    80002158:	0a093683          	ld	a3,160(s2)
    8000215c:	6605                	lui	a2,0x1
    8000215e:	020005b7          	lui	a1,0x2000
    80002162:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80002164:	05b6                	slli	a1,a1,0xd
    80002166:	8526                	mv	a0,s1
    80002168:	bbcff0ef          	jal	80001524 <mappages>
    8000216c:	00054f63          	bltz	a0,8000218a <proc_pagetable+0x66>
}
    80002170:	8526                	mv	a0,s1
    80002172:	60e2                	ld	ra,24(sp)
    80002174:	6442                	ld	s0,16(sp)
    80002176:	64a2                	ld	s1,8(sp)
    80002178:	6902                	ld	s2,0(sp)
    8000217a:	6105                	addi	sp,sp,32
    8000217c:	8082                	ret
    uvmfree(pagetable, 0);
    8000217e:	4581                	li	a1,0
    80002180:	8526                	mv	a0,s1
    80002182:	fa8ff0ef          	jal	8000192a <uvmfree>
    return 0;
    80002186:	4481                	li	s1,0
    80002188:	b7e5                	j	80002170 <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    8000218a:	4681                	li	a3,0
    8000218c:	4605                	li	a2,1
    8000218e:	040005b7          	lui	a1,0x4000
    80002192:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80002194:	05b2                	slli	a1,a1,0xc
    80002196:	8526                	mv	a0,s1
    80002198:	d58ff0ef          	jal	800016f0 <uvmunmap>
    uvmfree(pagetable, 0);
    8000219c:	4581                	li	a1,0
    8000219e:	8526                	mv	a0,s1
    800021a0:	f8aff0ef          	jal	8000192a <uvmfree>
    return 0;
    800021a4:	4481                	li	s1,0
    800021a6:	b7e9                	j	80002170 <proc_pagetable+0x4c>

00000000800021a8 <proc_freepagetable>:
{
    800021a8:	1101                	addi	sp,sp,-32
    800021aa:	ec06                	sd	ra,24(sp)
    800021ac:	e822                	sd	s0,16(sp)
    800021ae:	e426                	sd	s1,8(sp)
    800021b0:	e04a                	sd	s2,0(sp)
    800021b2:	1000                	addi	s0,sp,32
    800021b4:	84aa                	mv	s1,a0
    800021b6:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    800021b8:	4681                	li	a3,0
    800021ba:	4605                	li	a2,1
    800021bc:	040005b7          	lui	a1,0x4000
    800021c0:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    800021c2:	05b2                	slli	a1,a1,0xc
    800021c4:	d2cff0ef          	jal	800016f0 <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    800021c8:	4681                	li	a3,0
    800021ca:	4605                	li	a2,1
    800021cc:	020005b7          	lui	a1,0x2000
    800021d0:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    800021d2:	05b6                	slli	a1,a1,0xd
    800021d4:	8526                	mv	a0,s1
    800021d6:	d1aff0ef          	jal	800016f0 <uvmunmap>
  uvmfree(pagetable, sz);
    800021da:	85ca                	mv	a1,s2
    800021dc:	8526                	mv	a0,s1
    800021de:	f4cff0ef          	jal	8000192a <uvmfree>
}
    800021e2:	60e2                	ld	ra,24(sp)
    800021e4:	6442                	ld	s0,16(sp)
    800021e6:	64a2                	ld	s1,8(sp)
    800021e8:	6902                	ld	s2,0(sp)
    800021ea:	6105                	addi	sp,sp,32
    800021ec:	8082                	ret

00000000800021ee <freeproc>:
{ 
    800021ee:	1101                	addi	sp,sp,-32
    800021f0:	ec06                	sd	ra,24(sp)
    800021f2:	e822                	sd	s0,16(sp)
    800021f4:	e426                	sd	s1,8(sp)
    800021f6:	1000                	addi	s0,sp,32
    800021f8:	84aa                	mv	s1,a0
  if(p->trapframe)
    800021fa:	7148                	ld	a0,160(a0)
    800021fc:	c119                	beqz	a0,80002202 <freeproc+0x14>
    kfree((void*)p->trapframe);
    800021fe:	81ffe0ef          	jal	80000a1c <kfree>
  p->trapframe = 0;
    80002202:	0a04b023          	sd	zero,160(s1)
  if(p->pagetable)
    80002206:	6cc8                	ld	a0,152(s1)
    80002208:	c501                	beqz	a0,80002210 <freeproc+0x22>
    proc_freepagetable(p->pagetable, p->sz);
    8000220a:	68cc                	ld	a1,144(s1)
    8000220c:	f9dff0ef          	jal	800021a8 <proc_freepagetable>
  p->pagetable = 0;
    80002210:	0804bc23          	sd	zero,152(s1)
  p->sz = 0;
    80002214:	0804b823          	sd	zero,144(s1)
  p->pid = 0;
    80002218:	0204a823          	sw	zero,48(s1)
  p->parent = 0;
    8000221c:	0804b023          	sd	zero,128(s1)
  p->name[0] = 0;
    80002220:	1a048023          	sb	zero,416(s1)
  p->chan = 0;
    80002224:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80002228:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    8000222c:	0204a623          	sw	zero,44(s1)
  p->syscall_count=0;
    80002230:	0204aa23          	sw	zero,52(s1)
  p->current_level=0;
    80002234:	0204ac23          	sw	zero,56(s1)
  p->ticks_current_level=0;
    80002238:	0204ae23          	sw	zero,60(s1)
  p->no_sched=0;
    8000223c:	0404a823          	sw	zero,80(s1)
  p->delta_sys=0;
    80002240:	0404aa23          	sw	zero,84(s1)
  p->ticks[i]=0;
    80002244:	0404a023          	sw	zero,64(s1)
    80002248:	0404a223          	sw	zero,68(s1)
    8000224c:	0404a423          	sw	zero,72(s1)
    80002250:	0404a623          	sw	zero,76(s1)
  p->page_faults = 0;
    80002254:	0404ac23          	sw	zero,88(s1)
  p->pages_evicted = 0;
    80002258:	0404ae23          	sw	zero,92(s1)
  p->pages_swapped_in = 0;
    8000225c:	0604a023          	sw	zero,96(s1)
  p->pages_swapped_out = 0;
    80002260:	0604a223          	sw	zero,100(s1)
  p->resident_pages = 0;
    80002264:	0604a423          	sw	zero,104(s1)
  p->disk_reads=0;
    80002268:	0604a623          	sw	zero,108(s1)
  p->disk_writes=0;
    8000226c:	0604a823          	sw	zero,112(s1)
  p->total_disk_latency=0;
    80002270:	0604aa23          	sw	zero,116(s1)
  p->disk_ops=0;
    80002274:	0604ac23          	sw	zero,120(s1)
  p->state = UNUSED;
    80002278:	0004ac23          	sw	zero,24(s1)
}
    8000227c:	60e2                	ld	ra,24(sp)
    8000227e:	6442                	ld	s0,16(sp)
    80002280:	64a2                	ld	s1,8(sp)
    80002282:	6105                	addi	sp,sp,32
    80002284:	8082                	ret

0000000080002286 <allocproc>:
{
    80002286:	1101                	addi	sp,sp,-32
    80002288:	ec06                	sd	ra,24(sp)
    8000228a:	e822                	sd	s0,16(sp)
    8000228c:	e426                	sd	s1,8(sp)
    8000228e:	e04a                	sd	s2,0(sp)
    80002290:	1000                	addi	s0,sp,32
  for(p = proc; p < &proc[NPROC]; p++) {
    80002292:	00410497          	auipc	s1,0x410
    80002296:	4ee48493          	addi	s1,s1,1262 # 80412780 <proc>
    8000229a:	00417917          	auipc	s2,0x417
    8000229e:	0e690913          	addi	s2,s2,230 # 80419380 <tickslock>
    acquire(&p->lock);
    800022a2:	8526                	mv	a0,s1
    800022a4:	e61fe0ef          	jal	80001104 <acquire>
    if(p->state == UNUSED) {
    800022a8:	4c9c                	lw	a5,24(s1)
    800022aa:	cb91                	beqz	a5,800022be <allocproc+0x38>
      release(&p->lock);
    800022ac:	8526                	mv	a0,s1
    800022ae:	eeffe0ef          	jal	8000119c <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    800022b2:	1b048493          	addi	s1,s1,432
    800022b6:	ff2496e3          	bne	s1,s2,800022a2 <allocproc+0x1c>
  return 0;
    800022ba:	4481                	li	s1,0
    800022bc:	a069                	j	80002346 <allocproc+0xc0>
  p->pid = allocpid();
    800022be:	e29ff0ef          	jal	800020e6 <allocpid>
    800022c2:	d888                	sw	a0,48(s1)
  p->state = USED;
    800022c4:	4785                	li	a5,1
    800022c6:	cc9c                	sw	a5,24(s1)
  p->syscall_count=0;
    800022c8:	0204aa23          	sw	zero,52(s1)
  p->current_level=0;
    800022cc:	0204ac23          	sw	zero,56(s1)
  p->ticks_current_level=0;
    800022d0:	0204ae23          	sw	zero,60(s1)
  p->ticks[i]=0;
    800022d4:	0404a023          	sw	zero,64(s1)
    800022d8:	0404a223          	sw	zero,68(s1)
    800022dc:	0404a423          	sw	zero,72(s1)
    800022e0:	0404a623          	sw	zero,76(s1)
  p->no_sched=0;
    800022e4:	0404a823          	sw	zero,80(s1)
  p->delta_sys=0;
    800022e8:	0404aa23          	sw	zero,84(s1)
  p->page_faults = 0;
    800022ec:	0404ac23          	sw	zero,88(s1)
  p->pages_evicted = 0;
    800022f0:	0404ae23          	sw	zero,92(s1)
  p->pages_swapped_in = 0;
    800022f4:	0604a023          	sw	zero,96(s1)
  p->pages_swapped_out = 0;
    800022f8:	0604a223          	sw	zero,100(s1)
  p->resident_pages = 0;
    800022fc:	0604a423          	sw	zero,104(s1)
    p->disk_reads=0;
    80002300:	0604a623          	sw	zero,108(s1)
    p->disk_writes=0;
    80002304:	0604a823          	sw	zero,112(s1)
    p->total_disk_latency=0;
    80002308:	0604aa23          	sw	zero,116(s1)
    p->disk_ops=0;
    8000230c:	0604ac23          	sw	zero,120(s1)
  if((p->trapframe = (struct trapframe *)kalloc()) == 0){
    80002310:	817fe0ef          	jal	80000b26 <kalloc>
    80002314:	892a                	mv	s2,a0
    80002316:	f0c8                	sd	a0,160(s1)
    80002318:	cd15                	beqz	a0,80002354 <allocproc+0xce>
  p->pagetable = proc_pagetable(p);
    8000231a:	8526                	mv	a0,s1
    8000231c:	e09ff0ef          	jal	80002124 <proc_pagetable>
    80002320:	892a                	mv	s2,a0
    80002322:	ecc8                	sd	a0,152(s1)
  if(p->pagetable == 0){
    80002324:	c121                	beqz	a0,80002364 <allocproc+0xde>
  memset(&p->context, 0, sizeof(p->context));
    80002326:	07000613          	li	a2,112
    8000232a:	4581                	li	a1,0
    8000232c:	0a848513          	addi	a0,s1,168
    80002330:	ea9fe0ef          	jal	800011d8 <memset>
  p->context.ra = (uint64)forkret;
    80002334:	00000797          	auipc	a5,0x0
    80002338:	d1a78793          	addi	a5,a5,-742 # 8000204e <forkret>
    8000233c:	f4dc                	sd	a5,168(s1)
  p->context.sp = p->kstack + PGSIZE;
    8000233e:	64dc                	ld	a5,136(s1)
    80002340:	6705                	lui	a4,0x1
    80002342:	97ba                	add	a5,a5,a4
    80002344:	f8dc                	sd	a5,176(s1)
}
    80002346:	8526                	mv	a0,s1
    80002348:	60e2                	ld	ra,24(sp)
    8000234a:	6442                	ld	s0,16(sp)
    8000234c:	64a2                	ld	s1,8(sp)
    8000234e:	6902                	ld	s2,0(sp)
    80002350:	6105                	addi	sp,sp,32
    80002352:	8082                	ret
    freeproc(p);
    80002354:	8526                	mv	a0,s1
    80002356:	e99ff0ef          	jal	800021ee <freeproc>
    release(&p->lock);
    8000235a:	8526                	mv	a0,s1
    8000235c:	e41fe0ef          	jal	8000119c <release>
    return 0;
    80002360:	84ca                	mv	s1,s2
    80002362:	b7d5                	j	80002346 <allocproc+0xc0>
    freeproc(p);
    80002364:	8526                	mv	a0,s1
    80002366:	e89ff0ef          	jal	800021ee <freeproc>
    release(&p->lock);
    8000236a:	8526                	mv	a0,s1
    8000236c:	e31fe0ef          	jal	8000119c <release>
    return 0;
    80002370:	84ca                	mv	s1,s2
    80002372:	bfd1                	j	80002346 <allocproc+0xc0>

0000000080002374 <userinit>:
{
    80002374:	1101                	addi	sp,sp,-32
    80002376:	ec06                	sd	ra,24(sp)
    80002378:	e822                	sd	s0,16(sp)
    8000237a:	e426                	sd	s1,8(sp)
    8000237c:	1000                	addi	s0,sp,32
  p = allocproc();
    8000237e:	f09ff0ef          	jal	80002286 <allocproc>
    80002382:	84aa                	mv	s1,a0
  initproc = p;
    80002384:	00006797          	auipc	a5,0x6
    80002388:	64a7be23          	sd	a0,1628(a5) # 800089e0 <initproc>
  p->cwd = namei("/");
    8000238c:	00006517          	auipc	a0,0x6
    80002390:	ef450513          	addi	a0,a0,-268 # 80008280 <etext+0x280>
    80002394:	75e020ef          	jal	80004af2 <namei>
    80002398:	18a4bc23          	sd	a0,408(s1)
  p->state = RUNNABLE;
    8000239c:	478d                	li	a5,3
    8000239e:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    800023a0:	8526                	mv	a0,s1
    800023a2:	dfbfe0ef          	jal	8000119c <release>
}
    800023a6:	60e2                	ld	ra,24(sp)
    800023a8:	6442                	ld	s0,16(sp)
    800023aa:	64a2                	ld	s1,8(sp)
    800023ac:	6105                	addi	sp,sp,32
    800023ae:	8082                	ret

00000000800023b0 <growproc>:
{
    800023b0:	1101                	addi	sp,sp,-32
    800023b2:	ec06                	sd	ra,24(sp)
    800023b4:	e822                	sd	s0,16(sp)
    800023b6:	e426                	sd	s1,8(sp)
    800023b8:	e04a                	sd	s2,0(sp)
    800023ba:	1000                	addi	s0,sp,32
    800023bc:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    800023be:	c61ff0ef          	jal	8000201e <myproc>
    800023c2:	892a                	mv	s2,a0
  sz = p->sz;
    800023c4:	694c                	ld	a1,144(a0)
  if(n > 0){
    800023c6:	02905963          	blez	s1,800023f8 <growproc+0x48>
    if(sz + n > TRAPFRAME) {
    800023ca:	00b48633          	add	a2,s1,a1
    800023ce:	020007b7          	lui	a5,0x2000
    800023d2:	17fd                	addi	a5,a5,-1 # 1ffffff <_entry-0x7e000001>
    800023d4:	07b6                	slli	a5,a5,0xd
    800023d6:	02c7ea63          	bltu	a5,a2,8000240a <growproc+0x5a>
    if((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    800023da:	4691                	li	a3,4
    800023dc:	6d48                	ld	a0,152(a0)
    800023de:	c30ff0ef          	jal	8000180e <uvmalloc>
    800023e2:	85aa                	mv	a1,a0
    800023e4:	c50d                	beqz	a0,8000240e <growproc+0x5e>
  p->sz = sz;
    800023e6:	08b93823          	sd	a1,144(s2)
  return 0;
    800023ea:	4501                	li	a0,0
}
    800023ec:	60e2                	ld	ra,24(sp)
    800023ee:	6442                	ld	s0,16(sp)
    800023f0:	64a2                	ld	s1,8(sp)
    800023f2:	6902                	ld	s2,0(sp)
    800023f4:	6105                	addi	sp,sp,32
    800023f6:	8082                	ret
  } else if(n < 0){
    800023f8:	fe04d7e3          	bgez	s1,800023e6 <growproc+0x36>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    800023fc:	00b48633          	add	a2,s1,a1
    80002400:	6d48                	ld	a0,152(a0)
    80002402:	bc8ff0ef          	jal	800017ca <uvmdealloc>
    80002406:	85aa                	mv	a1,a0
    80002408:	bff9                	j	800023e6 <growproc+0x36>
      return -1;
    8000240a:	557d                	li	a0,-1
    8000240c:	b7c5                	j	800023ec <growproc+0x3c>
      return -1;
    8000240e:	557d                	li	a0,-1
    80002410:	bff1                	j	800023ec <growproc+0x3c>

0000000080002412 <kfork>:
{
    80002412:	7139                	addi	sp,sp,-64
    80002414:	fc06                	sd	ra,56(sp)
    80002416:	f822                	sd	s0,48(sp)
    80002418:	f04a                	sd	s2,32(sp)
    8000241a:	e456                	sd	s5,8(sp)
    8000241c:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    8000241e:	c01ff0ef          	jal	8000201e <myproc>
    80002422:	8aaa                	mv	s5,a0
  if((np = allocproc()) == 0){
    80002424:	e63ff0ef          	jal	80002286 <allocproc>
    80002428:	10050463          	beqz	a0,80002530 <kfork+0x11e>
    8000242c:	ec4e                	sd	s3,24(sp)
    8000242e:	89aa                	mv	s3,a0
  release(&np->lock);
    80002430:	d6dfe0ef          	jal	8000119c <release>
  if(uvmcopy(p->pagetable, np->pagetable,np,p->sz) < 0){
    80002434:	090ab683          	ld	a3,144(s5)
    80002438:	864e                	mv	a2,s3
    8000243a:	0989b583          	ld	a1,152(s3)
    8000243e:	098ab503          	ld	a0,152(s5)
    80002442:	d1aff0ef          	jal	8000195c <uvmcopy>
    80002446:	04054d63          	bltz	a0,800024a0 <kfork+0x8e>
    8000244a:	f426                	sd	s1,40(sp)
    8000244c:	e852                	sd	s4,16(sp)
  acquire(&np->lock);
    8000244e:	854e                	mv	a0,s3
    80002450:	cb5fe0ef          	jal	80001104 <acquire>
  np->sz = p->sz;
    80002454:	090ab783          	ld	a5,144(s5)
    80002458:	08f9b823          	sd	a5,144(s3)
  *(np->trapframe) = *(p->trapframe);
    8000245c:	0a0ab683          	ld	a3,160(s5)
    80002460:	87b6                	mv	a5,a3
    80002462:	0a09b703          	ld	a4,160(s3)
    80002466:	12068693          	addi	a3,a3,288
    8000246a:	0007b803          	ld	a6,0(a5)
    8000246e:	6788                	ld	a0,8(a5)
    80002470:	6b8c                	ld	a1,16(a5)
    80002472:	6f90                	ld	a2,24(a5)
    80002474:	01073023          	sd	a6,0(a4) # 1000 <_entry-0x7ffff000>
    80002478:	e708                	sd	a0,8(a4)
    8000247a:	eb0c                	sd	a1,16(a4)
    8000247c:	ef10                	sd	a2,24(a4)
    8000247e:	02078793          	addi	a5,a5,32
    80002482:	02070713          	addi	a4,a4,32
    80002486:	fed792e3          	bne	a5,a3,8000246a <kfork+0x58>
  np->trapframe->a0 = 0;
    8000248a:	0a09b783          	ld	a5,160(s3)
    8000248e:	0607b823          	sd	zero,112(a5)
  for(i = 0; i < NOFILE; i++)
    80002492:	118a8493          	addi	s1,s5,280
    80002496:	11898913          	addi	s2,s3,280
    8000249a:	198a8a13          	addi	s4,s5,408
    8000249e:	a00d                	j	800024c0 <kfork+0xae>
    acquire(&np->lock);
    800024a0:	854e                	mv	a0,s3
    800024a2:	c63fe0ef          	jal	80001104 <acquire>
    freeproc(np);
    800024a6:	854e                	mv	a0,s3
    800024a8:	d47ff0ef          	jal	800021ee <freeproc>
    release(&np->lock);
    800024ac:	854e                	mv	a0,s3
    800024ae:	ceffe0ef          	jal	8000119c <release>
    return -1;
    800024b2:	597d                	li	s2,-1
    800024b4:	69e2                	ld	s3,24(sp)
    800024b6:	a0b5                	j	80002522 <kfork+0x110>
  for(i = 0; i < NOFILE; i++)
    800024b8:	04a1                	addi	s1,s1,8
    800024ba:	0921                	addi	s2,s2,8
    800024bc:	01448963          	beq	s1,s4,800024ce <kfork+0xbc>
    if(p->ofile[i])
    800024c0:	6088                	ld	a0,0(s1)
    800024c2:	d97d                	beqz	a0,800024b8 <kfork+0xa6>
      np->ofile[i] = filedup(p->ofile[i]);
    800024c4:	3c9020ef          	jal	8000508c <filedup>
    800024c8:	00a93023          	sd	a0,0(s2)
    800024cc:	b7f5                	j	800024b8 <kfork+0xa6>
  np->cwd = idup(p->cwd);
    800024ce:	198ab503          	ld	a0,408(s5)
    800024d2:	5d5010ef          	jal	800042a6 <idup>
    800024d6:	18a9bc23          	sd	a0,408(s3)
  safestrcpy(np->name, p->name, sizeof(p->name));
    800024da:	4641                	li	a2,16
    800024dc:	1a0a8593          	addi	a1,s5,416
    800024e0:	1a098513          	addi	a0,s3,416
    800024e4:	e33fe0ef          	jal	80001316 <safestrcpy>
  pid = np->pid;
    800024e8:	0309a903          	lw	s2,48(s3)
  release(&np->lock);
    800024ec:	854e                	mv	a0,s3
    800024ee:	caffe0ef          	jal	8000119c <release>
  acquire(&wait_lock);
    800024f2:	00410497          	auipc	s1,0x410
    800024f6:	e4e48493          	addi	s1,s1,-434 # 80412340 <wait_lock>
    800024fa:	8526                	mv	a0,s1
    800024fc:	c09fe0ef          	jal	80001104 <acquire>
  np->parent = p;
    80002500:	0959b023          	sd	s5,128(s3)
  release(&wait_lock);
    80002504:	8526                	mv	a0,s1
    80002506:	c97fe0ef          	jal	8000119c <release>
  acquire(&np->lock);
    8000250a:	854e                	mv	a0,s3
    8000250c:	bf9fe0ef          	jal	80001104 <acquire>
  np->state = RUNNABLE;
    80002510:	478d                	li	a5,3
    80002512:	00f9ac23          	sw	a5,24(s3)
  release(&np->lock);
    80002516:	854e                	mv	a0,s3
    80002518:	c85fe0ef          	jal	8000119c <release>
  return pid;
    8000251c:	74a2                	ld	s1,40(sp)
    8000251e:	69e2                	ld	s3,24(sp)
    80002520:	6a42                	ld	s4,16(sp)
}
    80002522:	854a                	mv	a0,s2
    80002524:	70e2                	ld	ra,56(sp)
    80002526:	7442                	ld	s0,48(sp)
    80002528:	7902                	ld	s2,32(sp)
    8000252a:	6aa2                	ld	s5,8(sp)
    8000252c:	6121                	addi	sp,sp,64
    8000252e:	8082                	ret
    return -1;
    80002530:	597d                	li	s2,-1
    80002532:	bfc5                	j	80002522 <kfork+0x110>

0000000080002534 <scheduler>:
{
    80002534:	7175                	addi	sp,sp,-144
    80002536:	e506                	sd	ra,136(sp)
    80002538:	e122                	sd	s0,128(sp)
    8000253a:	fca6                	sd	s1,120(sp)
    8000253c:	f8ca                	sd	s2,112(sp)
    8000253e:	f4ce                	sd	s3,104(sp)
    80002540:	f0d2                	sd	s4,96(sp)
    80002542:	ecd6                	sd	s5,88(sp)
    80002544:	e8da                	sd	s6,80(sp)
    80002546:	e4de                	sd	s7,72(sp)
    80002548:	e0e2                	sd	s8,64(sp)
    8000254a:	fc66                	sd	s9,56(sp)
    8000254c:	f86a                	sd	s10,48(sp)
    8000254e:	f46e                	sd	s11,40(sp)
    80002550:	0900                	addi	s0,sp,144
    80002552:	8792                	mv	a5,tp
  int id = r_tp();
    80002554:	2781                	sext.w	a5,a5
  c->proc = 0;
    80002556:	00779693          	slli	a3,a5,0x7
    8000255a:	00410717          	auipc	a4,0x410
    8000255e:	dce70713          	addi	a4,a4,-562 # 80412328 <pid_lock>
    80002562:	9736                	add	a4,a4,a3
    80002564:	04073423          	sd	zero,72(a4)
          swtch(&c->context, &p->context);
    80002568:	00410717          	auipc	a4,0x410
    8000256c:	e1070713          	addi	a4,a4,-496 # 80412378 <cpus+0x8>
    80002570:	9736                	add	a4,a4,a3
    80002572:	f8e43023          	sd	a4,-128(s0)
    80002576:	1b000b93          	li	s7,432
        p = &proc[idx];
    8000257a:	00410b17          	auipc	s6,0x410
    8000257e:	206b0b13          	addi	s6,s6,518 # 80412780 <proc>
          c->proc = p;
    80002582:	00410717          	auipc	a4,0x410
    80002586:	da670713          	addi	a4,a4,-602 # 80412328 <pid_lock>
    8000258a:	00d707b3          	add	a5,a4,a3
    8000258e:	f6f43c23          	sd	a5,-136(s0)
    80002592:	a84d                	j	80002644 <scheduler+0x110>
    80002594:	4785                	li	a5,1
    if(found == 0) {
    80002596:	e7dd                	bnez	a5,80002644 <scheduler+0x110>
      asm volatile("wfi");
    80002598:	10500073          	wfi
    8000259c:	a065                	j	80002644 <scheduler+0x110>
        release(&p->lock);
    8000259e:	854e                	mv	a0,s3
    800025a0:	bfdfe0ef          	jal	8000119c <release>
      for(int i = 0; i < NPROC; i++){
    800025a4:	2905                	addiw	s2,s2,1
    800025a6:	0d890163          	beq	s2,s8,80002668 <scheduler+0x134>
        int idx = (start_idx + i) % NPROC;
    800025aa:	41f9579b          	sraiw	a5,s2,0x1f
    800025ae:	01a7d79b          	srliw	a5,a5,0x1a
    800025b2:	012784bb          	addw	s1,a5,s2
    800025b6:	03f4f493          	andi	s1,s1,63
    800025ba:	9c9d                	subw	s1,s1,a5
    800025bc:	00048a1b          	sext.w	s4,s1
        p = &proc[idx];
    800025c0:	037a0ab3          	mul	s5,s4,s7
    800025c4:	016a89b3          	add	s3,s5,s6
        acquire(&p->lock);
    800025c8:	854e                	mv	a0,s3
    800025ca:	b3bfe0ef          	jal	80001104 <acquire>
        if(p->state == RUNNABLE && p->current_level == level){
    800025ce:	0189a783          	lw	a5,24(s3)
    800025d2:	fd9796e3          	bne	a5,s9,8000259e <scheduler+0x6a>
    800025d6:	0389a783          	lw	a5,56(s3)
    800025da:	fda792e3          	bne	a5,s10,8000259e <scheduler+0x6a>
          p->state = RUNNING;
    800025de:	4791                	li	a5,4
    800025e0:	00f9ac23          	sw	a5,24(s3)
          c->proc = p;
    800025e4:	f7843903          	ld	s2,-136(s0)
    800025e8:	05393423          	sd	s3,72(s2)
          p->no_sched += 1;
    800025ec:	0509a783          	lw	a5,80(s3)
    800025f0:	2785                	addiw	a5,a5,1
    800025f2:	04f9a823          	sw	a5,80(s3)
          acquire(&schedule_lock);
    800025f6:	00410517          	auipc	a0,0x410
    800025fa:	d6250513          	addi	a0,a0,-670 # 80412358 <schedule_lock>
    800025fe:	b07fe0ef          	jal	80001104 <acquire>
          last_scheduled[level] = (idx + 1) % NPROC;
    80002602:	2485                	addiw	s1,s1,1
    80002604:	41f4d71b          	sraiw	a4,s1,0x1f
    80002608:	01a7571b          	srliw	a4,a4,0x1a
    8000260c:	9cb9                	addw	s1,s1,a4
    8000260e:	03f4f793          	andi	a5,s1,63
    80002612:	9f99                	subw	a5,a5,a4
    80002614:	f8843703          	ld	a4,-120(s0)
    80002618:	c31c                	sw	a5,0(a4)
          release(&schedule_lock);
    8000261a:	00410517          	auipc	a0,0x410
    8000261e:	d3e50513          	addi	a0,a0,-706 # 80412358 <schedule_lock>
    80002622:	b7bfe0ef          	jal	8000119c <release>
          swtch(&c->context, &p->context);
    80002626:	0a8a8593          	addi	a1,s5,168
    8000262a:	95da                	add	a1,a1,s6
    8000262c:	f8043503          	ld	a0,-128(s0)
    80002630:	1b9000ef          	jal	80002fe8 <swtch>
          c->proc = 0;
    80002634:	04093423          	sd	zero,72(s2)
          release(&p->lock);
    80002638:	854e                	mv	a0,s3
    8000263a:	b63fe0ef          	jal	8000119c <release>
    for(int level = 0; level < 4 && !found; level++){
    8000263e:	478d                	li	a5,3
    80002640:	f4fd0ae3          	beq	s10,a5,80002594 <scheduler+0x60>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002644:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80002648:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    8000264c:	10079073          	csrw	sstatus,a5
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002650:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80002654:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002656:	10079073          	csrw	sstatus,a5
    8000265a:	00410d97          	auipc	s11,0x410
    8000265e:	116d8d93          	addi	s11,s11,278 # 80412770 <last_scheduled.2>
    80002662:	4d01                	li	s10,0
        if(p->state == RUNNABLE && p->current_level == level){
    80002664:	4c8d                	li	s9,3
    80002666:	a031                	j	80002672 <scheduler+0x13e>
    for(int level = 0; level < 4 && !found; level++){
    80002668:	2d05                	addiw	s10,s10,1 # 1001 <_entry-0x7fffefff>
    8000266a:	4791                	li	a5,4
    8000266c:	02fd0863          	beq	s10,a5,8000269c <scheduler+0x168>
    80002670:	0d91                	addi	s11,s11,4
      acquire(&schedule_lock);
    80002672:	00410517          	auipc	a0,0x410
    80002676:	ce650513          	addi	a0,a0,-794 # 80412358 <schedule_lock>
    8000267a:	a8bfe0ef          	jal	80001104 <acquire>
      int start_idx = last_scheduled[level];
    8000267e:	f9b43423          	sd	s11,-120(s0)
    80002682:	000dac03          	lw	s8,0(s11)
      release(&schedule_lock);
    80002686:	00410517          	auipc	a0,0x410
    8000268a:	cd250513          	addi	a0,a0,-814 # 80412358 <schedule_lock>
    8000268e:	b0ffe0ef          	jal	8000119c <release>
      for(int i = 0; i < NPROC; i++){
    80002692:	000c091b          	sext.w	s2,s8
    80002696:	040c0c1b          	addiw	s8,s8,64 # fffffffffffff040 <end+0xffffffff7fbda2e8>
    8000269a:	bf01                	j	800025aa <scheduler+0x76>
    for(int level = 0; level < 4 && !found; level++){
    8000269c:	4781                	li	a5,0
    8000269e:	bde5                	j	80002596 <scheduler+0x62>

00000000800026a0 <priority_boost>:
void priority_boost(void){
    800026a0:	7179                	addi	sp,sp,-48
    800026a2:	f406                	sd	ra,40(sp)
    800026a4:	f022                	sd	s0,32(sp)
    800026a6:	ec26                	sd	s1,24(sp)
    800026a8:	e84a                	sd	s2,16(sp)
    800026aa:	e44e                	sd	s3,8(sp)
    800026ac:	1800                	addi	s0,sp,48
    for (p = proc; p < &proc[NPROC]; p++) {
    800026ae:	00410497          	auipc	s1,0x410
    800026b2:	0d248493          	addi	s1,s1,210 # 80412780 <proc>
        if (p->state== RUNNABLE) {
    800026b6:	498d                	li	s3,3
    for (p = proc; p < &proc[NPROC]; p++) {
    800026b8:	00417917          	auipc	s2,0x417
    800026bc:	cc890913          	addi	s2,s2,-824 # 80419380 <tickslock>
    800026c0:	a801                	j	800026d0 <priority_boost+0x30>
        release(&p->lock);
    800026c2:	8526                	mv	a0,s1
    800026c4:	ad9fe0ef          	jal	8000119c <release>
    for (p = proc; p < &proc[NPROC]; p++) {
    800026c8:	1b048493          	addi	s1,s1,432
    800026cc:	01248f63          	beq	s1,s2,800026ea <priority_boost+0x4a>
        acquire(&p->lock);
    800026d0:	8526                	mv	a0,s1
    800026d2:	a33fe0ef          	jal	80001104 <acquire>
        if (p->state== RUNNABLE) {
    800026d6:	4c9c                	lw	a5,24(s1)
    800026d8:	ff3795e3          	bne	a5,s3,800026c2 <priority_boost+0x22>
            p->current_level = 0;
    800026dc:	0204ac23          	sw	zero,56(s1)
            p->ticks_current_level = 0;
    800026e0:	0204ae23          	sw	zero,60(s1)
            p->delta_sys=p->syscall_count;
    800026e4:	58dc                	lw	a5,52(s1)
    800026e6:	c8fc                	sw	a5,84(s1)
    800026e8:	bfe9                	j	800026c2 <priority_boost+0x22>
}
    800026ea:	70a2                	ld	ra,40(sp)
    800026ec:	7402                	ld	s0,32(sp)
    800026ee:	64e2                	ld	s1,24(sp)
    800026f0:	6942                	ld	s2,16(sp)
    800026f2:	69a2                	ld	s3,8(sp)
    800026f4:	6145                	addi	sp,sp,48
    800026f6:	8082                	ret

00000000800026f8 <sched>:
{
    800026f8:	7179                	addi	sp,sp,-48
    800026fa:	f406                	sd	ra,40(sp)
    800026fc:	f022                	sd	s0,32(sp)
    800026fe:	ec26                	sd	s1,24(sp)
    80002700:	e84a                	sd	s2,16(sp)
    80002702:	e44e                	sd	s3,8(sp)
    80002704:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80002706:	919ff0ef          	jal	8000201e <myproc>
    8000270a:	84aa                	mv	s1,a0
  if(!holding(&p->lock))
    8000270c:	98ffe0ef          	jal	8000109a <holding>
    80002710:	c92d                	beqz	a0,80002782 <sched+0x8a>
  asm volatile("mv %0, tp" : "=r" (x) );
    80002712:	8792                	mv	a5,tp
  if(mycpu()->noff != 1)
    80002714:	2781                	sext.w	a5,a5
    80002716:	079e                	slli	a5,a5,0x7
    80002718:	00410717          	auipc	a4,0x410
    8000271c:	c1070713          	addi	a4,a4,-1008 # 80412328 <pid_lock>
    80002720:	97ba                	add	a5,a5,a4
    80002722:	0c07a703          	lw	a4,192(a5)
    80002726:	4785                	li	a5,1
    80002728:	06f71363          	bne	a4,a5,8000278e <sched+0x96>
  if(p->state == RUNNING)
    8000272c:	4c98                	lw	a4,24(s1)
    8000272e:	4791                	li	a5,4
    80002730:	06f70563          	beq	a4,a5,8000279a <sched+0xa2>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002734:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80002738:	8b89                	andi	a5,a5,2
  if(intr_get())
    8000273a:	e7b5                	bnez	a5,800027a6 <sched+0xae>
  asm volatile("mv %0, tp" : "=r" (x) );
    8000273c:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    8000273e:	00410917          	auipc	s2,0x410
    80002742:	bea90913          	addi	s2,s2,-1046 # 80412328 <pid_lock>
    80002746:	2781                	sext.w	a5,a5
    80002748:	079e                	slli	a5,a5,0x7
    8000274a:	97ca                	add	a5,a5,s2
    8000274c:	0c47a983          	lw	s3,196(a5)
    80002750:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80002752:	2781                	sext.w	a5,a5
    80002754:	079e                	slli	a5,a5,0x7
    80002756:	00410597          	auipc	a1,0x410
    8000275a:	c2258593          	addi	a1,a1,-990 # 80412378 <cpus+0x8>
    8000275e:	95be                	add	a1,a1,a5
    80002760:	0a848513          	addi	a0,s1,168
    80002764:	085000ef          	jal	80002fe8 <swtch>
    80002768:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    8000276a:	2781                	sext.w	a5,a5
    8000276c:	079e                	slli	a5,a5,0x7
    8000276e:	993e                	add	s2,s2,a5
    80002770:	0d392223          	sw	s3,196(s2)
}
    80002774:	70a2                	ld	ra,40(sp)
    80002776:	7402                	ld	s0,32(sp)
    80002778:	64e2                	ld	s1,24(sp)
    8000277a:	6942                	ld	s2,16(sp)
    8000277c:	69a2                	ld	s3,8(sp)
    8000277e:	6145                	addi	sp,sp,48
    80002780:	8082                	ret
    panic("sched p->lock");
    80002782:	00006517          	auipc	a0,0x6
    80002786:	b0650513          	addi	a0,a0,-1274 # 80008288 <etext+0x288>
    8000278a:	856fe0ef          	jal	800007e0 <panic>
    panic("sched locks");
    8000278e:	00006517          	auipc	a0,0x6
    80002792:	b0a50513          	addi	a0,a0,-1270 # 80008298 <etext+0x298>
    80002796:	84afe0ef          	jal	800007e0 <panic>
    panic("sched RUNNING");
    8000279a:	00006517          	auipc	a0,0x6
    8000279e:	b0e50513          	addi	a0,a0,-1266 # 800082a8 <etext+0x2a8>
    800027a2:	83efe0ef          	jal	800007e0 <panic>
    panic("sched interruptible");
    800027a6:	00006517          	auipc	a0,0x6
    800027aa:	b1250513          	addi	a0,a0,-1262 # 800082b8 <etext+0x2b8>
    800027ae:	832fe0ef          	jal	800007e0 <panic>

00000000800027b2 <yield>:
{
    800027b2:	1101                	addi	sp,sp,-32
    800027b4:	ec06                	sd	ra,24(sp)
    800027b6:	e822                	sd	s0,16(sp)
    800027b8:	e426                	sd	s1,8(sp)
    800027ba:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    800027bc:	863ff0ef          	jal	8000201e <myproc>
    800027c0:	84aa                	mv	s1,a0
  acquire(&p->lock);
    800027c2:	943fe0ef          	jal	80001104 <acquire>
  p->state = RUNNABLE;
    800027c6:	478d                	li	a5,3
    800027c8:	cc9c                	sw	a5,24(s1)
  sched();
    800027ca:	f2fff0ef          	jal	800026f8 <sched>
  release(&p->lock);
    800027ce:	8526                	mv	a0,s1
    800027d0:	9cdfe0ef          	jal	8000119c <release>
}
    800027d4:	60e2                	ld	ra,24(sp)
    800027d6:	6442                	ld	s0,16(sp)
    800027d8:	64a2                	ld	s1,8(sp)
    800027da:	6105                	addi	sp,sp,32
    800027dc:	8082                	ret

00000000800027de <sleep>:

// Sleep on channel chan, releasing condition lock lk.
// Re-acquires lk when awakened.
void
sleep(void *chan, struct spinlock *lk)
{
    800027de:	7179                	addi	sp,sp,-48
    800027e0:	f406                	sd	ra,40(sp)
    800027e2:	f022                	sd	s0,32(sp)
    800027e4:	ec26                	sd	s1,24(sp)
    800027e6:	e84a                	sd	s2,16(sp)
    800027e8:	e44e                	sd	s3,8(sp)
    800027ea:	1800                	addi	s0,sp,48
    800027ec:	89aa                	mv	s3,a0
    800027ee:	892e                	mv	s2,a1
  struct proc *p = myproc();
    800027f0:	82fff0ef          	jal	8000201e <myproc>
    800027f4:	84aa                	mv	s1,a0
  // Once we hold p->lock, we can be
  // guaranteed that we won't miss any wakeup
  // (wakeup locks p->lock),
  // so it's okay to release lk.

  acquire(&p->lock);  //DOC: sleeplock1
    800027f6:	90ffe0ef          	jal	80001104 <acquire>
  release(lk);
    800027fa:	854a                	mv	a0,s2
    800027fc:	9a1fe0ef          	jal	8000119c <release>

  // Go to sleep.
  p->chan = chan;
    80002800:	0334b023          	sd	s3,32(s1)
  p->state = SLEEPING;
    80002804:	4789                	li	a5,2
    80002806:	cc9c                	sw	a5,24(s1)

  sched();
    80002808:	ef1ff0ef          	jal	800026f8 <sched>

  // Tidy up.
  p->chan = 0;
    8000280c:	0204b023          	sd	zero,32(s1)

  // Reacquire original lock.
  release(&p->lock);
    80002810:	8526                	mv	a0,s1
    80002812:	98bfe0ef          	jal	8000119c <release>
  acquire(lk);
    80002816:	854a                	mv	a0,s2
    80002818:	8edfe0ef          	jal	80001104 <acquire>
}
    8000281c:	70a2                	ld	ra,40(sp)
    8000281e:	7402                	ld	s0,32(sp)
    80002820:	64e2                	ld	s1,24(sp)
    80002822:	6942                	ld	s2,16(sp)
    80002824:	69a2                	ld	s3,8(sp)
    80002826:	6145                	addi	sp,sp,48
    80002828:	8082                	ret

000000008000282a <wakeup>:

// Wake up all processes sleeping on channel chan.
// Caller should hold the condition lock.
void
wakeup(void *chan)
{
    8000282a:	7139                	addi	sp,sp,-64
    8000282c:	fc06                	sd	ra,56(sp)
    8000282e:	f822                	sd	s0,48(sp)
    80002830:	f426                	sd	s1,40(sp)
    80002832:	f04a                	sd	s2,32(sp)
    80002834:	ec4e                	sd	s3,24(sp)
    80002836:	e852                	sd	s4,16(sp)
    80002838:	e456                	sd	s5,8(sp)
    8000283a:	0080                	addi	s0,sp,64
    8000283c:	8a2a                	mv	s4,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++) {
    8000283e:	00410497          	auipc	s1,0x410
    80002842:	f4248493          	addi	s1,s1,-190 # 80412780 <proc>
    if(p != myproc()){
      acquire(&p->lock);
      if(p->state == SLEEPING && p->chan == chan) {
    80002846:	4989                	li	s3,2
        p->state = RUNNABLE;
    80002848:	4a8d                	li	s5,3
  for(p = proc; p < &proc[NPROC]; p++) {
    8000284a:	00417917          	auipc	s2,0x417
    8000284e:	b3690913          	addi	s2,s2,-1226 # 80419380 <tickslock>
    80002852:	a801                	j	80002862 <wakeup+0x38>
      }
      release(&p->lock);
    80002854:	8526                	mv	a0,s1
    80002856:	947fe0ef          	jal	8000119c <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    8000285a:	1b048493          	addi	s1,s1,432
    8000285e:	03248263          	beq	s1,s2,80002882 <wakeup+0x58>
    if(p != myproc()){
    80002862:	fbcff0ef          	jal	8000201e <myproc>
    80002866:	fea48ae3          	beq	s1,a0,8000285a <wakeup+0x30>
      acquire(&p->lock);
    8000286a:	8526                	mv	a0,s1
    8000286c:	899fe0ef          	jal	80001104 <acquire>
      if(p->state == SLEEPING && p->chan == chan) {
    80002870:	4c9c                	lw	a5,24(s1)
    80002872:	ff3791e3          	bne	a5,s3,80002854 <wakeup+0x2a>
    80002876:	709c                	ld	a5,32(s1)
    80002878:	fd479ee3          	bne	a5,s4,80002854 <wakeup+0x2a>
        p->state = RUNNABLE;
    8000287c:	0154ac23          	sw	s5,24(s1)
    80002880:	bfd1                	j	80002854 <wakeup+0x2a>
    }
  }
}
    80002882:	70e2                	ld	ra,56(sp)
    80002884:	7442                	ld	s0,48(sp)
    80002886:	74a2                	ld	s1,40(sp)
    80002888:	7902                	ld	s2,32(sp)
    8000288a:	69e2                	ld	s3,24(sp)
    8000288c:	6a42                	ld	s4,16(sp)
    8000288e:	6aa2                	ld	s5,8(sp)
    80002890:	6121                	addi	sp,sp,64
    80002892:	8082                	ret

0000000080002894 <reparent>:
{
    80002894:	7179                	addi	sp,sp,-48
    80002896:	f406                	sd	ra,40(sp)
    80002898:	f022                	sd	s0,32(sp)
    8000289a:	ec26                	sd	s1,24(sp)
    8000289c:	e84a                	sd	s2,16(sp)
    8000289e:	e44e                	sd	s3,8(sp)
    800028a0:	e052                	sd	s4,0(sp)
    800028a2:	1800                	addi	s0,sp,48
    800028a4:	892a                	mv	s2,a0
  for(pp = proc; pp < &proc[NPROC]; pp++){
    800028a6:	00410497          	auipc	s1,0x410
    800028aa:	eda48493          	addi	s1,s1,-294 # 80412780 <proc>
      pp->parent = initproc;
    800028ae:	00006a17          	auipc	s4,0x6
    800028b2:	132a0a13          	addi	s4,s4,306 # 800089e0 <initproc>
  for(pp = proc; pp < &proc[NPROC]; pp++){
    800028b6:	00417997          	auipc	s3,0x417
    800028ba:	aca98993          	addi	s3,s3,-1334 # 80419380 <tickslock>
    800028be:	a029                	j	800028c8 <reparent+0x34>
    800028c0:	1b048493          	addi	s1,s1,432
    800028c4:	01348b63          	beq	s1,s3,800028da <reparent+0x46>
    if(pp->parent == p){
    800028c8:	60dc                	ld	a5,128(s1)
    800028ca:	ff279be3          	bne	a5,s2,800028c0 <reparent+0x2c>
      pp->parent = initproc;
    800028ce:	000a3503          	ld	a0,0(s4)
    800028d2:	e0c8                	sd	a0,128(s1)
      wakeup(initproc);
    800028d4:	f57ff0ef          	jal	8000282a <wakeup>
    800028d8:	b7e5                	j	800028c0 <reparent+0x2c>
}
    800028da:	70a2                	ld	ra,40(sp)
    800028dc:	7402                	ld	s0,32(sp)
    800028de:	64e2                	ld	s1,24(sp)
    800028e0:	6942                	ld	s2,16(sp)
    800028e2:	69a2                	ld	s3,8(sp)
    800028e4:	6a02                	ld	s4,0(sp)
    800028e6:	6145                	addi	sp,sp,48
    800028e8:	8082                	ret

00000000800028ea <kexit>:
{
    800028ea:	7179                	addi	sp,sp,-48
    800028ec:	f406                	sd	ra,40(sp)
    800028ee:	f022                	sd	s0,32(sp)
    800028f0:	ec26                	sd	s1,24(sp)
    800028f2:	e84a                	sd	s2,16(sp)
    800028f4:	e44e                	sd	s3,8(sp)
    800028f6:	e052                	sd	s4,0(sp)
    800028f8:	1800                	addi	s0,sp,48
    800028fa:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    800028fc:	f22ff0ef          	jal	8000201e <myproc>
    80002900:	89aa                	mv	s3,a0
  if(p == initproc)
    80002902:	00006797          	auipc	a5,0x6
    80002906:	0de7b783          	ld	a5,222(a5) # 800089e0 <initproc>
    8000290a:	11850493          	addi	s1,a0,280
    8000290e:	19850913          	addi	s2,a0,408
    80002912:	00a79f63          	bne	a5,a0,80002930 <kexit+0x46>
    panic("init exiting");
    80002916:	00006517          	auipc	a0,0x6
    8000291a:	9ba50513          	addi	a0,a0,-1606 # 800082d0 <etext+0x2d0>
    8000291e:	ec3fd0ef          	jal	800007e0 <panic>
      fileclose(f);
    80002922:	7b0020ef          	jal	800050d2 <fileclose>
      p->ofile[fd] = 0;
    80002926:	0004b023          	sd	zero,0(s1)
  for(int fd = 0; fd < NOFILE; fd++){
    8000292a:	04a1                	addi	s1,s1,8
    8000292c:	01248563          	beq	s1,s2,80002936 <kexit+0x4c>
    if(p->ofile[fd]){
    80002930:	6088                	ld	a0,0(s1)
    80002932:	f965                	bnez	a0,80002922 <kexit+0x38>
    80002934:	bfdd                	j	8000292a <kexit+0x40>
  begin_op();
    80002936:	390020ef          	jal	80004cc6 <begin_op>
  iput(p->cwd);
    8000293a:	1989b503          	ld	a0,408(s3)
    8000293e:	321010ef          	jal	8000445e <iput>
  end_op();
    80002942:	3ee020ef          	jal	80004d30 <end_op>
  p->cwd = 0;
    80002946:	1809bc23          	sd	zero,408(s3)
  acquire(&wait_lock);
    8000294a:	00410497          	auipc	s1,0x410
    8000294e:	9f648493          	addi	s1,s1,-1546 # 80412340 <wait_lock>
    80002952:	8526                	mv	a0,s1
    80002954:	fb0fe0ef          	jal	80001104 <acquire>
  reparent(p);
    80002958:	854e                	mv	a0,s3
    8000295a:	f3bff0ef          	jal	80002894 <reparent>
  wakeup(p->parent);
    8000295e:	0809b503          	ld	a0,128(s3)
    80002962:	ec9ff0ef          	jal	8000282a <wakeup>
  acquire(&p->lock);
    80002966:	854e                	mv	a0,s3
    80002968:	f9cfe0ef          	jal	80001104 <acquire>
  p->xstate = status;
    8000296c:	0349a623          	sw	s4,44(s3)
  p->state = ZOMBIE;
    80002970:	4795                	li	a5,5
    80002972:	00f9ac23          	sw	a5,24(s3)
  release(&wait_lock);
    80002976:	8526                	mv	a0,s1
    80002978:	825fe0ef          	jal	8000119c <release>
  sched();
    8000297c:	d7dff0ef          	jal	800026f8 <sched>
  panic("zombie exit");
    80002980:	00006517          	auipc	a0,0x6
    80002984:	96050513          	addi	a0,a0,-1696 # 800082e0 <etext+0x2e0>
    80002988:	e59fd0ef          	jal	800007e0 <panic>

000000008000298c <kkill>:
// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int
kkill(int pid)
{
    8000298c:	7179                	addi	sp,sp,-48
    8000298e:	f406                	sd	ra,40(sp)
    80002990:	f022                	sd	s0,32(sp)
    80002992:	ec26                	sd	s1,24(sp)
    80002994:	e84a                	sd	s2,16(sp)
    80002996:	e44e                	sd	s3,8(sp)
    80002998:	1800                	addi	s0,sp,48
    8000299a:	892a                	mv	s2,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++){
    8000299c:	00410497          	auipc	s1,0x410
    800029a0:	de448493          	addi	s1,s1,-540 # 80412780 <proc>
    800029a4:	00417997          	auipc	s3,0x417
    800029a8:	9dc98993          	addi	s3,s3,-1572 # 80419380 <tickslock>
    acquire(&p->lock);
    800029ac:	8526                	mv	a0,s1
    800029ae:	f56fe0ef          	jal	80001104 <acquire>
    if(p->pid == pid){
    800029b2:	589c                	lw	a5,48(s1)
    800029b4:	01278b63          	beq	a5,s2,800029ca <kkill+0x3e>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    800029b8:	8526                	mv	a0,s1
    800029ba:	fe2fe0ef          	jal	8000119c <release>
  for(p = proc; p < &proc[NPROC]; p++){
    800029be:	1b048493          	addi	s1,s1,432
    800029c2:	ff3495e3          	bne	s1,s3,800029ac <kkill+0x20>
  }
  return -1;
    800029c6:	557d                	li	a0,-1
    800029c8:	a819                	j	800029de <kkill+0x52>
      p->killed = 1;
    800029ca:	4785                	li	a5,1
    800029cc:	d49c                	sw	a5,40(s1)
      if(p->state == SLEEPING){
    800029ce:	4c98                	lw	a4,24(s1)
    800029d0:	4789                	li	a5,2
    800029d2:	00f70d63          	beq	a4,a5,800029ec <kkill+0x60>
      release(&p->lock);
    800029d6:	8526                	mv	a0,s1
    800029d8:	fc4fe0ef          	jal	8000119c <release>
      return 0;
    800029dc:	4501                	li	a0,0
}
    800029de:	70a2                	ld	ra,40(sp)
    800029e0:	7402                	ld	s0,32(sp)
    800029e2:	64e2                	ld	s1,24(sp)
    800029e4:	6942                	ld	s2,16(sp)
    800029e6:	69a2                	ld	s3,8(sp)
    800029e8:	6145                	addi	sp,sp,48
    800029ea:	8082                	ret
        p->state = RUNNABLE;
    800029ec:	478d                	li	a5,3
    800029ee:	cc9c                	sw	a5,24(s1)
    800029f0:	b7dd                	j	800029d6 <kkill+0x4a>

00000000800029f2 <setkilled>:

void
setkilled(struct proc *p)
{
    800029f2:	1101                	addi	sp,sp,-32
    800029f4:	ec06                	sd	ra,24(sp)
    800029f6:	e822                	sd	s0,16(sp)
    800029f8:	e426                	sd	s1,8(sp)
    800029fa:	1000                	addi	s0,sp,32
    800029fc:	84aa                	mv	s1,a0
  acquire(&p->lock);
    800029fe:	f06fe0ef          	jal	80001104 <acquire>
  p->killed = 1;
    80002a02:	4785                	li	a5,1
    80002a04:	d49c                	sw	a5,40(s1)
  release(&p->lock);
    80002a06:	8526                	mv	a0,s1
    80002a08:	f94fe0ef          	jal	8000119c <release>
}
    80002a0c:	60e2                	ld	ra,24(sp)
    80002a0e:	6442                	ld	s0,16(sp)
    80002a10:	64a2                	ld	s1,8(sp)
    80002a12:	6105                	addi	sp,sp,32
    80002a14:	8082                	ret

0000000080002a16 <killed>:

int
killed(struct proc *p)
{
    80002a16:	1101                	addi	sp,sp,-32
    80002a18:	ec06                	sd	ra,24(sp)
    80002a1a:	e822                	sd	s0,16(sp)
    80002a1c:	e426                	sd	s1,8(sp)
    80002a1e:	e04a                	sd	s2,0(sp)
    80002a20:	1000                	addi	s0,sp,32
    80002a22:	84aa                	mv	s1,a0
  int k;
  
  acquire(&p->lock);
    80002a24:	ee0fe0ef          	jal	80001104 <acquire>
  k = p->killed;
    80002a28:	0284a903          	lw	s2,40(s1)
  release(&p->lock);
    80002a2c:	8526                	mv	a0,s1
    80002a2e:	f6efe0ef          	jal	8000119c <release>
  return k;
}
    80002a32:	854a                	mv	a0,s2
    80002a34:	60e2                	ld	ra,24(sp)
    80002a36:	6442                	ld	s0,16(sp)
    80002a38:	64a2                	ld	s1,8(sp)
    80002a3a:	6902                	ld	s2,0(sp)
    80002a3c:	6105                	addi	sp,sp,32
    80002a3e:	8082                	ret

0000000080002a40 <kwait>:
{
    80002a40:	711d                	addi	sp,sp,-96
    80002a42:	ec86                	sd	ra,88(sp)
    80002a44:	e8a2                	sd	s0,80(sp)
    80002a46:	e4a6                	sd	s1,72(sp)
    80002a48:	e0ca                	sd	s2,64(sp)
    80002a4a:	fc4e                	sd	s3,56(sp)
    80002a4c:	f852                	sd	s4,48(sp)
    80002a4e:	f456                	sd	s5,40(sp)
    80002a50:	f05a                	sd	s6,32(sp)
    80002a52:	ec5e                	sd	s7,24(sp)
    80002a54:	e862                	sd	s8,16(sp)
    80002a56:	1080                	addi	s0,sp,96
    80002a58:	8b2a                	mv	s6,a0
  struct proc *p = myproc();
    80002a5a:	dc4ff0ef          	jal	8000201e <myproc>
    80002a5e:	892a                	mv	s2,a0
  acquire(&wait_lock);
    80002a60:	00410517          	auipc	a0,0x410
    80002a64:	8e050513          	addi	a0,a0,-1824 # 80412340 <wait_lock>
    80002a68:	e9cfe0ef          	jal	80001104 <acquire>
    havekids = 0;
    80002a6c:	4b81                	li	s7,0
        if(pp->state == ZOMBIE){
    80002a6e:	4a15                	li	s4,5
        havekids = 1;
    80002a70:	4a85                	li	s5,1
    for(pp = proc; pp < &proc[NPROC]; pp++){
    80002a72:	00417997          	auipc	s3,0x417
    80002a76:	90e98993          	addi	s3,s3,-1778 # 80419380 <tickslock>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    80002a7a:	00410c17          	auipc	s8,0x410
    80002a7e:	8c6c0c13          	addi	s8,s8,-1850 # 80412340 <wait_lock>
    80002a82:	a8e9                	j	80002b5c <kwait+0x11c>
          pid = pp->pid;
    80002a84:	0304a983          	lw	s3,48(s1)
          xstate = pp->xstate;
    80002a88:	54dc                	lw	a5,44(s1)
    80002a8a:	faf42623          	sw	a5,-84(s0)
          release(&pp->lock);
    80002a8e:	8526                	mv	a0,s1
    80002a90:	f0cfe0ef          	jal	8000119c <release>
          release(&wait_lock);
    80002a94:	00410517          	auipc	a0,0x410
    80002a98:	8ac50513          	addi	a0,a0,-1876 # 80412340 <wait_lock>
    80002a9c:	f00fe0ef          	jal	8000119c <release>
          if(addr != 0 && copyout(p->pagetable, addr, (char *)&xstate,
    80002aa0:	000b0c63          	beqz	s6,80002ab8 <kwait+0x78>
    80002aa4:	4691                	li	a3,4
    80002aa6:	fac40613          	addi	a2,s0,-84
    80002aaa:	85da                	mv	a1,s6
    80002aac:	09893503          	ld	a0,152(s2)
    80002ab0:	a6eff0ef          	jal	80001d1e <copyout>
    80002ab4:	0c054263          	bltz	a0,80002b78 <kwait+0x138>
          acquire(&wait_lock);
    80002ab8:	00410517          	auipc	a0,0x410
    80002abc:	88850513          	addi	a0,a0,-1912 # 80412340 <wait_lock>
    80002ac0:	e44fe0ef          	jal	80001104 <acquire>
          acquire(&pp->lock);
    80002ac4:	8526                	mv	a0,s1
    80002ac6:	e3efe0ef          	jal	80001104 <acquire>
          if(pp->parent != p || pp->state != ZOMBIE || pp->pid != pid){
    80002aca:	60dc                	ld	a5,128(s1)
    80002acc:	05279263          	bne	a5,s2,80002b10 <kwait+0xd0>
    80002ad0:	4c98                	lw	a4,24(s1)
    80002ad2:	4795                	li	a5,5
    80002ad4:	02f71e63          	bne	a4,a5,80002b10 <kwait+0xd0>
    80002ad8:	589c                	lw	a5,48(s1)
    80002ada:	03379b63          	bne	a5,s3,80002b10 <kwait+0xd0>
          freeproc(pp);
    80002ade:	8526                	mv	a0,s1
    80002ae0:	f0eff0ef          	jal	800021ee <freeproc>
          release(&pp->lock);
    80002ae4:	8526                	mv	a0,s1
    80002ae6:	eb6fe0ef          	jal	8000119c <release>
          release(&wait_lock);
    80002aea:	00410517          	auipc	a0,0x410
    80002aee:	85650513          	addi	a0,a0,-1962 # 80412340 <wait_lock>
    80002af2:	eaafe0ef          	jal	8000119c <release>
}
    80002af6:	854e                	mv	a0,s3
    80002af8:	60e6                	ld	ra,88(sp)
    80002afa:	6446                	ld	s0,80(sp)
    80002afc:	64a6                	ld	s1,72(sp)
    80002afe:	6906                	ld	s2,64(sp)
    80002b00:	79e2                	ld	s3,56(sp)
    80002b02:	7a42                	ld	s4,48(sp)
    80002b04:	7aa2                	ld	s5,40(sp)
    80002b06:	7b02                	ld	s6,32(sp)
    80002b08:	6be2                	ld	s7,24(sp)
    80002b0a:	6c42                	ld	s8,16(sp)
    80002b0c:	6125                	addi	sp,sp,96
    80002b0e:	8082                	ret
            release(&pp->lock);
    80002b10:	8526                	mv	a0,s1
    80002b12:	e8afe0ef          	jal	8000119c <release>
            release(&wait_lock);
    80002b16:	00410517          	auipc	a0,0x410
    80002b1a:	82a50513          	addi	a0,a0,-2006 # 80412340 <wait_lock>
    80002b1e:	e7efe0ef          	jal	8000119c <release>
            return -1;
    80002b22:	59fd                	li	s3,-1
    80002b24:	bfc9                	j	80002af6 <kwait+0xb6>
    for(pp = proc; pp < &proc[NPROC]; pp++){
    80002b26:	1b048493          	addi	s1,s1,432
    80002b2a:	03348063          	beq	s1,s3,80002b4a <kwait+0x10a>
      if(pp->parent == p){
    80002b2e:	60dc                	ld	a5,128(s1)
    80002b30:	ff279be3          	bne	a5,s2,80002b26 <kwait+0xe6>
        acquire(&pp->lock);
    80002b34:	8526                	mv	a0,s1
    80002b36:	dcefe0ef          	jal	80001104 <acquire>
        if(pp->state == ZOMBIE){
    80002b3a:	4c9c                	lw	a5,24(s1)
    80002b3c:	f54784e3          	beq	a5,s4,80002a84 <kwait+0x44>
        release(&pp->lock);
    80002b40:	8526                	mv	a0,s1
    80002b42:	e5afe0ef          	jal	8000119c <release>
        havekids = 1;
    80002b46:	8756                	mv	a4,s5
    80002b48:	bff9                	j	80002b26 <kwait+0xe6>
    if(!havekids || killed(p)){
    80002b4a:	cf19                	beqz	a4,80002b68 <kwait+0x128>
    80002b4c:	854a                	mv	a0,s2
    80002b4e:	ec9ff0ef          	jal	80002a16 <killed>
    80002b52:	e919                	bnez	a0,80002b68 <kwait+0x128>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    80002b54:	85e2                	mv	a1,s8
    80002b56:	854a                	mv	a0,s2
    80002b58:	c87ff0ef          	jal	800027de <sleep>
    havekids = 0;
    80002b5c:	875e                	mv	a4,s7
    for(pp = proc; pp < &proc[NPROC]; pp++){
    80002b5e:	00410497          	auipc	s1,0x410
    80002b62:	c2248493          	addi	s1,s1,-990 # 80412780 <proc>
    80002b66:	b7e1                	j	80002b2e <kwait+0xee>
      release(&wait_lock);
    80002b68:	0040f517          	auipc	a0,0x40f
    80002b6c:	7d850513          	addi	a0,a0,2008 # 80412340 <wait_lock>
    80002b70:	e2cfe0ef          	jal	8000119c <release>
      return -1;
    80002b74:	59fd                	li	s3,-1
    80002b76:	b741                	j	80002af6 <kwait+0xb6>
            return -1;
    80002b78:	59fd                	li	s3,-1
    80002b7a:	bfb5                	j	80002af6 <kwait+0xb6>

0000000080002b7c <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    80002b7c:	7179                	addi	sp,sp,-48
    80002b7e:	f406                	sd	ra,40(sp)
    80002b80:	f022                	sd	s0,32(sp)
    80002b82:	ec26                	sd	s1,24(sp)
    80002b84:	e84a                	sd	s2,16(sp)
    80002b86:	e44e                	sd	s3,8(sp)
    80002b88:	e052                	sd	s4,0(sp)
    80002b8a:	1800                	addi	s0,sp,48
    80002b8c:	84aa                	mv	s1,a0
    80002b8e:	892e                	mv	s2,a1
    80002b90:	89b2                	mv	s3,a2
    80002b92:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    80002b94:	c8aff0ef          	jal	8000201e <myproc>
  if(user_dst){
    80002b98:	cc99                	beqz	s1,80002bb6 <either_copyout+0x3a>
    return copyout(p->pagetable, dst, src, len);
    80002b9a:	86d2                	mv	a3,s4
    80002b9c:	864e                	mv	a2,s3
    80002b9e:	85ca                	mv	a1,s2
    80002ba0:	6d48                	ld	a0,152(a0)
    80002ba2:	97cff0ef          	jal	80001d1e <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    80002ba6:	70a2                	ld	ra,40(sp)
    80002ba8:	7402                	ld	s0,32(sp)
    80002baa:	64e2                	ld	s1,24(sp)
    80002bac:	6942                	ld	s2,16(sp)
    80002bae:	69a2                	ld	s3,8(sp)
    80002bb0:	6a02                	ld	s4,0(sp)
    80002bb2:	6145                	addi	sp,sp,48
    80002bb4:	8082                	ret
    memmove((char *)dst, src, len);
    80002bb6:	000a061b          	sext.w	a2,s4
    80002bba:	85ce                	mv	a1,s3
    80002bbc:	854a                	mv	a0,s2
    80002bbe:	e76fe0ef          	jal	80001234 <memmove>
    return 0;
    80002bc2:	8526                	mv	a0,s1
    80002bc4:	b7cd                	j	80002ba6 <either_copyout+0x2a>

0000000080002bc6 <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    80002bc6:	7179                	addi	sp,sp,-48
    80002bc8:	f406                	sd	ra,40(sp)
    80002bca:	f022                	sd	s0,32(sp)
    80002bcc:	ec26                	sd	s1,24(sp)
    80002bce:	e84a                	sd	s2,16(sp)
    80002bd0:	e44e                	sd	s3,8(sp)
    80002bd2:	e052                	sd	s4,0(sp)
    80002bd4:	1800                	addi	s0,sp,48
    80002bd6:	892a                	mv	s2,a0
    80002bd8:	84ae                	mv	s1,a1
    80002bda:	89b2                	mv	s3,a2
    80002bdc:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    80002bde:	c40ff0ef          	jal	8000201e <myproc>
  if(user_src){
    80002be2:	cc99                	beqz	s1,80002c00 <either_copyin+0x3a>
    return copyin(p->pagetable, dst, src, len);
    80002be4:	86d2                	mv	a3,s4
    80002be6:	864e                	mv	a2,s3
    80002be8:	85ca                	mv	a1,s2
    80002bea:	6d48                	ld	a0,152(a0)
    80002bec:	a16ff0ef          	jal	80001e02 <copyin>
  } else {
    memmove(dst, (char*)src, len);
    return 0;
  }
}
    80002bf0:	70a2                	ld	ra,40(sp)
    80002bf2:	7402                	ld	s0,32(sp)
    80002bf4:	64e2                	ld	s1,24(sp)
    80002bf6:	6942                	ld	s2,16(sp)
    80002bf8:	69a2                	ld	s3,8(sp)
    80002bfa:	6a02                	ld	s4,0(sp)
    80002bfc:	6145                	addi	sp,sp,48
    80002bfe:	8082                	ret
    memmove(dst, (char*)src, len);
    80002c00:	000a061b          	sext.w	a2,s4
    80002c04:	85ce                	mv	a1,s3
    80002c06:	854a                	mv	a0,s2
    80002c08:	e2cfe0ef          	jal	80001234 <memmove>
    return 0;
    80002c0c:	8526                	mv	a0,s1
    80002c0e:	b7cd                	j	80002bf0 <either_copyin+0x2a>

0000000080002c10 <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    80002c10:	715d                	addi	sp,sp,-80
    80002c12:	e486                	sd	ra,72(sp)
    80002c14:	e0a2                	sd	s0,64(sp)
    80002c16:	fc26                	sd	s1,56(sp)
    80002c18:	f84a                	sd	s2,48(sp)
    80002c1a:	f44e                	sd	s3,40(sp)
    80002c1c:	f052                	sd	s4,32(sp)
    80002c1e:	ec56                	sd	s5,24(sp)
    80002c20:	e85a                	sd	s6,16(sp)
    80002c22:	e45e                	sd	s7,8(sp)
    80002c24:	0880                	addi	s0,sp,80
  [ZOMBIE]    "zombie"
  };
  struct proc *p;
  char *state;

  printf("\n");
    80002c26:	00005517          	auipc	a0,0x5
    80002c2a:	53250513          	addi	a0,a0,1330 # 80008158 <etext+0x158>
    80002c2e:	8cdfd0ef          	jal	800004fa <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    80002c32:	00410497          	auipc	s1,0x410
    80002c36:	cee48493          	addi	s1,s1,-786 # 80412920 <proc+0x1a0>
    80002c3a:	00417917          	auipc	s2,0x417
    80002c3e:	8e690913          	addi	s2,s2,-1818 # 80419520 <bcache+0x188>
    if(p->state == UNUSED)
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002c42:	4b15                	li	s6,5
      state = states[p->state];
    else
      state = "???";
    80002c44:	00005997          	auipc	s3,0x5
    80002c48:	6ac98993          	addi	s3,s3,1708 # 800082f0 <etext+0x2f0>
    printf("%d %s %s", p->pid, state, p->name);
    80002c4c:	00005a97          	auipc	s5,0x5
    80002c50:	6aca8a93          	addi	s5,s5,1708 # 800082f8 <etext+0x2f8>
    printf("\n");
    80002c54:	00005a17          	auipc	s4,0x5
    80002c58:	504a0a13          	addi	s4,s4,1284 # 80008158 <etext+0x158>
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002c5c:	00006b97          	auipc	s7,0x6
    80002c60:	bfcb8b93          	addi	s7,s7,-1028 # 80008858 <states.0>
    80002c64:	a829                	j	80002c7e <procdump+0x6e>
    printf("%d %s %s", p->pid, state, p->name);
    80002c66:	e906a583          	lw	a1,-368(a3)
    80002c6a:	8556                	mv	a0,s5
    80002c6c:	88ffd0ef          	jal	800004fa <printf>
    printf("\n");
    80002c70:	8552                	mv	a0,s4
    80002c72:	889fd0ef          	jal	800004fa <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    80002c76:	1b048493          	addi	s1,s1,432
    80002c7a:	03248263          	beq	s1,s2,80002c9e <procdump+0x8e>
    if(p->state == UNUSED)
    80002c7e:	86a6                	mv	a3,s1
    80002c80:	e784a783          	lw	a5,-392(s1)
    80002c84:	dbed                	beqz	a5,80002c76 <procdump+0x66>
      state = "???";
    80002c86:	864e                	mv	a2,s3
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002c88:	fcfb6fe3          	bltu	s6,a5,80002c66 <procdump+0x56>
    80002c8c:	02079713          	slli	a4,a5,0x20
    80002c90:	01d75793          	srli	a5,a4,0x1d
    80002c94:	97de                	add	a5,a5,s7
    80002c96:	6390                	ld	a2,0(a5)
    80002c98:	f679                	bnez	a2,80002c66 <procdump+0x56>
      state = "???";
    80002c9a:	864e                	mv	a2,s3
    80002c9c:	b7e9                	j	80002c66 <procdump+0x56>
  }
}
    80002c9e:	60a6                	ld	ra,72(sp)
    80002ca0:	6406                	ld	s0,64(sp)
    80002ca2:	74e2                	ld	s1,56(sp)
    80002ca4:	7942                	ld	s2,48(sp)
    80002ca6:	79a2                	ld	s3,40(sp)
    80002ca8:	7a02                	ld	s4,32(sp)
    80002caa:	6ae2                	ld	s5,24(sp)
    80002cac:	6b42                	ld	s6,16(sp)
    80002cae:	6ba2                	ld	s7,8(sp)
    80002cb0:	6161                	addi	sp,sp,80
    80002cb2:	8082                	ret

0000000080002cb4 <khello>:

int khello(void){
    80002cb4:	1141                	addi	sp,sp,-16
    80002cb6:	e406                	sd	ra,8(sp)
    80002cb8:	e022                	sd	s0,0(sp)
    80002cba:	0800                	addi	s0,sp,16
  printf("Hello from the Kernal!\n");
    80002cbc:	00005517          	auipc	a0,0x5
    80002cc0:	64c50513          	addi	a0,a0,1612 # 80008308 <etext+0x308>
    80002cc4:	837fd0ef          	jal	800004fa <printf>
  return 0;
}
    80002cc8:	4501                	li	a0,0
    80002cca:	60a2                	ld	ra,8(sp)
    80002ccc:	6402                	ld	s0,0(sp)
    80002cce:	0141                	addi	sp,sp,16
    80002cd0:	8082                	ret

0000000080002cd2 <kgetpid2>:
int kgetpid2(void){
    80002cd2:	1141                	addi	sp,sp,-16
    80002cd4:	e406                	sd	ra,8(sp)
    80002cd6:	e022                	sd	s0,0(sp)
    80002cd8:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002cda:	b44ff0ef          	jal	8000201e <myproc>
}
    80002cde:	5908                	lw	a0,48(a0)
    80002ce0:	60a2                	ld	ra,8(sp)
    80002ce2:	6402                	ld	s0,0(sp)
    80002ce4:	0141                	addi	sp,sp,16
    80002ce6:	8082                	ret

0000000080002ce8 <kgetppid>:

int kgetppid(void){
    80002ce8:	1101                	addi	sp,sp,-32
    80002cea:	ec06                	sd	ra,24(sp)
    80002cec:	e822                	sd	s0,16(sp)
    80002cee:	e426                	sd	s1,8(sp)
    80002cf0:	1000                	addi	s0,sp,32
  struct proc* p = myproc();
    80002cf2:	b2cff0ef          	jal	8000201e <myproc>
    80002cf6:	84aa                	mv	s1,a0
  acquire(&wait_lock);
    80002cf8:	0040f517          	auipc	a0,0x40f
    80002cfc:	64850513          	addi	a0,a0,1608 # 80412340 <wait_lock>
    80002d00:	c04fe0ef          	jal	80001104 <acquire>
  if((p->parent)==0){
    80002d04:	60c8                	ld	a0,128(s1)
    80002d06:	c11d                	beqz	a0,80002d2c <kgetppid+0x44>
    release(&wait_lock); 
    return -1;
    
  }
  acquire(&p->parent->lock);
    80002d08:	bfcfe0ef          	jal	80001104 <acquire>
  int p_id=p->parent->pid;
    80002d0c:	60c8                	ld	a0,128(s1)
    80002d0e:	5904                	lw	s1,48(a0)
  release(&p->parent->lock);
    80002d10:	c8cfe0ef          	jal	8000119c <release>
  release(&wait_lock);
    80002d14:	0040f517          	auipc	a0,0x40f
    80002d18:	62c50513          	addi	a0,a0,1580 # 80412340 <wait_lock>
    80002d1c:	c80fe0ef          	jal	8000119c <release>
  

  return p_id;
  
}
    80002d20:	8526                	mv	a0,s1
    80002d22:	60e2                	ld	ra,24(sp)
    80002d24:	6442                	ld	s0,16(sp)
    80002d26:	64a2                	ld	s1,8(sp)
    80002d28:	6105                	addi	sp,sp,32
    80002d2a:	8082                	ret
    release(&wait_lock); 
    80002d2c:	0040f517          	auipc	a0,0x40f
    80002d30:	61450513          	addi	a0,a0,1556 # 80412340 <wait_lock>
    80002d34:	c68fe0ef          	jal	8000119c <release>
    return -1;
    80002d38:	54fd                	li	s1,-1
    80002d3a:	b7dd                	j	80002d20 <kgetppid+0x38>

0000000080002d3c <kgetnumchild>:

int kgetnumchild(void){
    80002d3c:	7139                	addi	sp,sp,-64
    80002d3e:	fc06                	sd	ra,56(sp)
    80002d40:	f822                	sd	s0,48(sp)
    80002d42:	f426                	sd	s1,40(sp)
    80002d44:	f04a                	sd	s2,32(sp)
    80002d46:	ec4e                	sd	s3,24(sp)
    80002d48:	e852                	sd	s4,16(sp)
    80002d4a:	e456                	sd	s5,8(sp)
    80002d4c:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80002d4e:	ad0ff0ef          	jal	8000201e <myproc>
    80002d52:	892a                	mv	s2,a0
  struct proc *temp;
  int count=0;
  acquire(&wait_lock);
    80002d54:	0040f517          	auipc	a0,0x40f
    80002d58:	5ec50513          	addi	a0,a0,1516 # 80412340 <wait_lock>
    80002d5c:	ba8fe0ef          	jal	80001104 <acquire>
  int count=0;
    80002d60:	4a01                	li	s4,0
  for(temp=proc;temp<&proc[NPROC];temp++){
    80002d62:	00410497          	auipc	s1,0x410
    80002d66:	a1e48493          	addi	s1,s1,-1506 # 80412780 <proc>
    acquire(&temp->lock);
    if(temp->parent==p && temp->state!=ZOMBIE ){
    80002d6a:	4a95                	li	s5,5
  for(temp=proc;temp<&proc[NPROC];temp++){
    80002d6c:	00416997          	auipc	s3,0x416
    80002d70:	61498993          	addi	s3,s3,1556 # 80419380 <tickslock>
    80002d74:	a809                	j	80002d86 <kgetnumchild+0x4a>
      count++;
    80002d76:	2a05                	addiw	s4,s4,1
    }
    release(&temp->lock);
    80002d78:	8526                	mv	a0,s1
    80002d7a:	c22fe0ef          	jal	8000119c <release>
  for(temp=proc;temp<&proc[NPROC];temp++){
    80002d7e:	1b048493          	addi	s1,s1,432
    80002d82:	01348c63          	beq	s1,s3,80002d9a <kgetnumchild+0x5e>
    acquire(&temp->lock);
    80002d86:	8526                	mv	a0,s1
    80002d88:	b7cfe0ef          	jal	80001104 <acquire>
    if(temp->parent==p && temp->state!=ZOMBIE ){
    80002d8c:	60dc                	ld	a5,128(s1)
    80002d8e:	ff2795e3          	bne	a5,s2,80002d78 <kgetnumchild+0x3c>
    80002d92:	4c9c                	lw	a5,24(s1)
    80002d94:	ff5791e3          	bne	a5,s5,80002d76 <kgetnumchild+0x3a>
    80002d98:	b7c5                	j	80002d78 <kgetnumchild+0x3c>
  }
  release(&wait_lock);
    80002d9a:	0040f517          	auipc	a0,0x40f
    80002d9e:	5a650513          	addi	a0,a0,1446 # 80412340 <wait_lock>
    80002da2:	bfafe0ef          	jal	8000119c <release>
  return count;

}
    80002da6:	8552                	mv	a0,s4
    80002da8:	70e2                	ld	ra,56(sp)
    80002daa:	7442                	ld	s0,48(sp)
    80002dac:	74a2                	ld	s1,40(sp)
    80002dae:	7902                	ld	s2,32(sp)
    80002db0:	69e2                	ld	s3,24(sp)
    80002db2:	6a42                	ld	s4,16(sp)
    80002db4:	6aa2                	ld	s5,8(sp)
    80002db6:	6121                	addi	sp,sp,64
    80002db8:	8082                	ret

0000000080002dba <kgetsyscount>:

int kgetsyscount(void){
    80002dba:	1101                	addi	sp,sp,-32
    80002dbc:	ec06                	sd	ra,24(sp)
    80002dbe:	e822                	sd	s0,16(sp)
    80002dc0:	e426                	sd	s1,8(sp)
    80002dc2:	e04a                	sd	s2,0(sp)
    80002dc4:	1000                	addi	s0,sp,32
  struct proc* p = myproc();
    80002dc6:	a58ff0ef          	jal	8000201e <myproc>
    80002dca:	84aa                	mv	s1,a0
  int n=-1;
  acquire(&p->lock);
    80002dcc:	b38fe0ef          	jal	80001104 <acquire>
  n= p->syscall_count;
    80002dd0:	0344a903          	lw	s2,52(s1)
  release(&p->lock);
    80002dd4:	8526                	mv	a0,s1
    80002dd6:	bc6fe0ef          	jal	8000119c <release>

  return n;
  
}
    80002dda:	854a                	mv	a0,s2
    80002ddc:	60e2                	ld	ra,24(sp)
    80002dde:	6442                	ld	s0,16(sp)
    80002de0:	64a2                	ld	s1,8(sp)
    80002de2:	6902                	ld	s2,0(sp)
    80002de4:	6105                	addi	sp,sp,32
    80002de6:	8082                	ret

0000000080002de8 <kgetchildsyscount>:

int kgetchildsyscount(int id){
    80002de8:	7179                	addi	sp,sp,-48
    80002dea:	f406                	sd	ra,40(sp)
    80002dec:	f022                	sd	s0,32(sp)
    80002dee:	ec26                	sd	s1,24(sp)
    80002df0:	e84a                	sd	s2,16(sp)
    80002df2:	e44e                	sd	s3,8(sp)
    80002df4:	e052                	sd	s4,0(sp)
    80002df6:	1800                	addi	s0,sp,48
    80002df8:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    80002dfa:	a24ff0ef          	jal	8000201e <myproc>
    80002dfe:	892a                	mv	s2,a0
  struct proc* temp;
  int no_sys_call=-1;
  
  acquire(&wait_lock);
    80002e00:	0040f517          	auipc	a0,0x40f
    80002e04:	54050513          	addi	a0,a0,1344 # 80412340 <wait_lock>
    80002e08:	afcfe0ef          	jal	80001104 <acquire>
  for(temp=proc;temp<&proc[NPROC];temp++){
    80002e0c:	00410497          	auipc	s1,0x410
    80002e10:	97448493          	addi	s1,s1,-1676 # 80412780 <proc>
    80002e14:	00416997          	auipc	s3,0x416
    80002e18:	56c98993          	addi	s3,s3,1388 # 80419380 <tickslock>
    80002e1c:	a801                	j	80002e2c <kgetchildsyscount+0x44>
      release(&temp->lock);
      release(&wait_lock);
      return no_sys_call;

    }
    release(&temp->lock);
    80002e1e:	8526                	mv	a0,s1
    80002e20:	b7cfe0ef          	jal	8000119c <release>
  for(temp=proc;temp<&proc[NPROC];temp++){
    80002e24:	1b048493          	addi	s1,s1,432
    80002e28:	03348f63          	beq	s1,s3,80002e66 <kgetchildsyscount+0x7e>
    acquire(&temp->lock);
    80002e2c:	8526                	mv	a0,s1
    80002e2e:	ad6fe0ef          	jal	80001104 <acquire>
    if(temp->parent==p && temp->pid==id){
    80002e32:	60dc                	ld	a5,128(s1)
    80002e34:	ff2795e3          	bne	a5,s2,80002e1e <kgetchildsyscount+0x36>
    80002e38:	589c                	lw	a5,48(s1)
    80002e3a:	ff4792e3          	bne	a5,s4,80002e1e <kgetchildsyscount+0x36>
      no_sys_call=temp->syscall_count;
    80002e3e:	0344a903          	lw	s2,52(s1)
      release(&temp->lock);
    80002e42:	8526                	mv	a0,s1
    80002e44:	b58fe0ef          	jal	8000119c <release>
      release(&wait_lock);
    80002e48:	0040f517          	auipc	a0,0x40f
    80002e4c:	4f850513          	addi	a0,a0,1272 # 80412340 <wait_lock>
    80002e50:	b4cfe0ef          	jal	8000119c <release>
  release(&wait_lock);

  

  return -1;
}
    80002e54:	854a                	mv	a0,s2
    80002e56:	70a2                	ld	ra,40(sp)
    80002e58:	7402                	ld	s0,32(sp)
    80002e5a:	64e2                	ld	s1,24(sp)
    80002e5c:	6942                	ld	s2,16(sp)
    80002e5e:	69a2                	ld	s3,8(sp)
    80002e60:	6a02                	ld	s4,0(sp)
    80002e62:	6145                	addi	sp,sp,48
    80002e64:	8082                	ret
  release(&wait_lock);
    80002e66:	0040f517          	auipc	a0,0x40f
    80002e6a:	4da50513          	addi	a0,a0,1242 # 80412340 <wait_lock>
    80002e6e:	b2efe0ef          	jal	8000119c <release>
  return -1;
    80002e72:	597d                	li	s2,-1
    80002e74:	b7c5                	j	80002e54 <kgetchildsyscount+0x6c>

0000000080002e76 <kgetlevel>:
int kgetlevel(void){
    80002e76:	1101                	addi	sp,sp,-32
    80002e78:	ec06                	sd	ra,24(sp)
    80002e7a:	e822                	sd	s0,16(sp)
    80002e7c:	e426                	sd	s1,8(sp)
    80002e7e:	e04a                	sd	s2,0(sp)
    80002e80:	1000                	addi	s0,sp,32
  struct proc* p = myproc();
    80002e82:	99cff0ef          	jal	8000201e <myproc>
    80002e86:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80002e88:	a7cfe0ef          	jal	80001104 <acquire>
  int level= p->current_level;
    80002e8c:	0384a903          	lw	s2,56(s1)
  release(&p->lock);
    80002e90:	8526                	mv	a0,s1
    80002e92:	b0afe0ef          	jal	8000119c <release>
  return level;
}
    80002e96:	854a                	mv	a0,s2
    80002e98:	60e2                	ld	ra,24(sp)
    80002e9a:	6442                	ld	s0,16(sp)
    80002e9c:	64a2                	ld	s1,8(sp)
    80002e9e:	6902                	ld	s2,0(sp)
    80002ea0:	6105                	addi	sp,sp,32
    80002ea2:	8082                	ret

0000000080002ea4 <kgetmlfqinfo>:



int
kgetmlfqinfo(int pid, uint64 addr)
{
    80002ea4:	715d                	addi	sp,sp,-80
    80002ea6:	e486                	sd	ra,72(sp)
    80002ea8:	e0a2                	sd	s0,64(sp)
    80002eaa:	fc26                	sd	s1,56(sp)
    80002eac:	f84a                	sd	s2,48(sp)
    80002eae:	f44e                	sd	s3,40(sp)
    80002eb0:	f052                	sd	s4,32(sp)
    80002eb2:	0880                	addi	s0,sp,80
    80002eb4:	892a                	mv	s2,a0
    80002eb6:	8a2e                	mv	s4,a1
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++){
    80002eb8:	00410497          	auipc	s1,0x410
    80002ebc:	8c848493          	addi	s1,s1,-1848 # 80412780 <proc>
    80002ec0:	00416997          	auipc	s3,0x416
    80002ec4:	4c098993          	addi	s3,s3,1216 # 80419380 <tickslock>

    acquire(&p->lock);
    80002ec8:	8526                	mv	a0,s1
    80002eca:	a3afe0ef          	jal	80001104 <acquire>

    if(p->pid == pid){
    80002ece:	589c                	lw	a5,48(s1)
    80002ed0:	01278b63          	beq	a5,s2,80002ee6 <kgetmlfqinfo+0x42>
        return -1;

      return 0;
    }

    release(&p->lock);
    80002ed4:	8526                	mv	a0,s1
    80002ed6:	ac6fe0ef          	jal	8000119c <release>
  for(p = proc; p < &proc[NPROC]; p++){
    80002eda:	1b048493          	addi	s1,s1,432
    80002ede:	ff3495e3          	bne	s1,s3,80002ec8 <kgetmlfqinfo+0x24>
  }

  return -1;
    80002ee2:	557d                	li	a0,-1
    80002ee4:	a0a1                	j	80002f2c <kgetmlfqinfo+0x88>
      info.level = p->current_level;
    80002ee6:	5c9c                	lw	a5,56(s1)
    80002ee8:	faf42823          	sw	a5,-80(s0)
      info.times_scheduled = p->no_sched;
    80002eec:	48bc                	lw	a5,80(s1)
    80002eee:	fcf42223          	sw	a5,-60(s0)
      info.total_syscalls = p->syscall_count;
    80002ef2:	58dc                	lw	a5,52(s1)
    80002ef4:	fcf42423          	sw	a5,-56(s0)
        info.ticks[i] = p->ticks[i];
    80002ef8:	40bc                	lw	a5,64(s1)
    80002efa:	faf42a23          	sw	a5,-76(s0)
    80002efe:	40fc                	lw	a5,68(s1)
    80002f00:	faf42c23          	sw	a5,-72(s0)
    80002f04:	44bc                	lw	a5,72(s1)
    80002f06:	faf42e23          	sw	a5,-68(s0)
    80002f0a:	44fc                	lw	a5,76(s1)
    80002f0c:	fcf42023          	sw	a5,-64(s0)
      release(&p->lock);
    80002f10:	8526                	mv	a0,s1
    80002f12:	a8afe0ef          	jal	8000119c <release>
      if(copyout(myproc()->pagetable, addr,
    80002f16:	908ff0ef          	jal	8000201e <myproc>
    80002f1a:	46f1                	li	a3,28
    80002f1c:	fb040613          	addi	a2,s0,-80
    80002f20:	85d2                	mv	a1,s4
    80002f22:	6d48                	ld	a0,152(a0)
    80002f24:	dfbfe0ef          	jal	80001d1e <copyout>
    80002f28:	41f5551b          	sraiw	a0,a0,0x1f
}
    80002f2c:	60a6                	ld	ra,72(sp)
    80002f2e:	6406                	ld	s0,64(sp)
    80002f30:	74e2                	ld	s1,56(sp)
    80002f32:	7942                	ld	s2,48(sp)
    80002f34:	79a2                	ld	s3,40(sp)
    80002f36:	7a02                	ld	s4,32(sp)
    80002f38:	6161                	addi	sp,sp,80
    80002f3a:	8082                	ret

0000000080002f3c <kgetvmstats>:
//PA3


int
kgetvmstats(int pid, uint64 addr)
{
    80002f3c:	715d                	addi	sp,sp,-80
    80002f3e:	e486                	sd	ra,72(sp)
    80002f40:	e0a2                	sd	s0,64(sp)
    80002f42:	fc26                	sd	s1,56(sp)
    80002f44:	f84a                	sd	s2,48(sp)
    80002f46:	f44e                	sd	s3,40(sp)
    80002f48:	f052                	sd	s4,32(sp)
    80002f4a:	0880                	addi	s0,sp,80
    80002f4c:	892a                	mv	s2,a0
    80002f4e:	8a2e                	mv	s4,a1
  struct proc *p;
  
  for(p = proc; p < &proc[NPROC];p++){
    80002f50:	00410497          	auipc	s1,0x410
    80002f54:	83048493          	addi	s1,s1,-2000 # 80412780 <proc>
    80002f58:	00416997          	auipc	s3,0x416
    80002f5c:	42898993          	addi	s3,s3,1064 # 80419380 <tickslock>
    acquire(&p->lock);
    80002f60:	8526                	mv	a0,s1
    80002f62:	9a2fe0ef          	jal	80001104 <acquire>
    if(p->pid == pid){
    80002f66:	589c                	lw	a5,48(s1)
    80002f68:	01278b63          	beq	a5,s2,80002f7e <kgetvmstats+0x42>
      if(copyout(myproc()->pagetable,addr,(char *)&info,sizeof(info)) < 0)
        return -1;
        
      return 0; 
    }
    release(&p->lock);
    80002f6c:	8526                	mv	a0,s1
    80002f6e:	a2efe0ef          	jal	8000119c <release>
  for(p = proc; p < &proc[NPROC];p++){
    80002f72:	1b048493          	addi	s1,s1,432
    80002f76:	ff3495e3          	bne	s1,s3,80002f60 <kgetvmstats+0x24>
  }

  return -1;
    80002f7a:	557d                	li	a0,-1
    80002f7c:	a8b1                	j	80002fd8 <kgetvmstats+0x9c>
      info.page_faults = p->page_faults;
    80002f7e:	4cbc                	lw	a5,88(s1)
    80002f80:	faf42823          	sw	a5,-80(s0)
      info.pages_evicted = p->pages_evicted;
    80002f84:	4cfc                	lw	a5,92(s1)
    80002f86:	faf42a23          	sw	a5,-76(s0)
      info.pages_swapped_in = p->pages_swapped_in;
    80002f8a:	50bc                	lw	a5,96(s1)
    80002f8c:	faf42c23          	sw	a5,-72(s0)
      info.pages_swapped_out = p->pages_swapped_out;
    80002f90:	50fc                	lw	a5,100(s1)
    80002f92:	faf42e23          	sw	a5,-68(s0)
      info.resident_pages = p->resident_pages;
    80002f96:	54bc                	lw	a5,104(s1)
    80002f98:	fcf42023          	sw	a5,-64(s0)
      info.disk_reads = p->disk_reads;
    80002f9c:	54fc                	lw	a5,108(s1)
    80002f9e:	fcf42223          	sw	a5,-60(s0)
      info.disk_writes = p->disk_writes;
    80002fa2:	58bc                	lw	a5,112(s1)
    80002fa4:	fcf42423          	sw	a5,-56(s0)
      if (p->disk_ops > 0) {
    80002fa8:	5cb8                	lw	a4,120(s1)
        info.avg_disk_latency = 0;
    80002faa:	4781                	li	a5,0
      if (p->disk_ops > 0) {
    80002fac:	00e05563          	blez	a4,80002fb6 <kgetvmstats+0x7a>
        info.avg_disk_latency = (int)(p->total_disk_latency / p->disk_ops);
    80002fb0:	58fc                	lw	a5,116(s1)
    80002fb2:	02e7c7bb          	divw	a5,a5,a4
    80002fb6:	fcf42623          	sw	a5,-52(s0)
      release(&p->lock);
    80002fba:	8526                	mv	a0,s1
    80002fbc:	9e0fe0ef          	jal	8000119c <release>
      if(copyout(myproc()->pagetable,addr,(char *)&info,sizeof(info)) < 0)
    80002fc0:	85eff0ef          	jal	8000201e <myproc>
    80002fc4:	02000693          	li	a3,32
    80002fc8:	fb040613          	addi	a2,s0,-80
    80002fcc:	85d2                	mv	a1,s4
    80002fce:	6d48                	ld	a0,152(a0)
    80002fd0:	d4ffe0ef          	jal	80001d1e <copyout>
    80002fd4:	41f5551b          	sraiw	a0,a0,0x1f
}
    80002fd8:	60a6                	ld	ra,72(sp)
    80002fda:	6406                	ld	s0,64(sp)
    80002fdc:	74e2                	ld	s1,56(sp)
    80002fde:	7942                	ld	s2,48(sp)
    80002fe0:	79a2                	ld	s3,40(sp)
    80002fe2:	7a02                	ld	s4,32(sp)
    80002fe4:	6161                	addi	sp,sp,80
    80002fe6:	8082                	ret

0000000080002fe8 <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    80002fe8:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    80002fec:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    80002ff0:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    80002ff2:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    80002ff4:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    80002ff8:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    80002ffc:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    80003000:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    80003004:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    80003008:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    8000300c:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    80003010:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    80003014:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    80003018:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    8000301c:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    80003020:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    80003024:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    80003026:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    80003028:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    8000302c:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    80003030:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    80003034:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    80003038:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    8000303c:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    80003040:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    80003044:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    80003048:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    8000304c:	0685bd83          	ld	s11,104(a1)
        
        ret
    80003050:	8082                	ret

0000000080003052 <trapinit>:

extern int devintr();

void
trapinit(void)
{
    80003052:	1141                	addi	sp,sp,-16
    80003054:	e406                	sd	ra,8(sp)
    80003056:	e022                	sd	s0,0(sp)
    80003058:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    8000305a:	00005597          	auipc	a1,0x5
    8000305e:	2f658593          	addi	a1,a1,758 # 80008350 <etext+0x350>
    80003062:	00416517          	auipc	a0,0x416
    80003066:	31e50513          	addi	a0,a0,798 # 80419380 <tickslock>
    8000306a:	81afe0ef          	jal	80001084 <initlock>
}
    8000306e:	60a2                	ld	ra,8(sp)
    80003070:	6402                	ld	s0,0(sp)
    80003072:	0141                	addi	sp,sp,16
    80003074:	8082                	ret

0000000080003076 <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    80003076:	1141                	addi	sp,sp,-16
    80003078:	e422                	sd	s0,8(sp)
    8000307a:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r" (x));
    8000307c:	00003797          	auipc	a5,0x3
    80003080:	3d478793          	addi	a5,a5,980 # 80006450 <kernelvec>
    80003084:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    80003088:	6422                	ld	s0,8(sp)
    8000308a:	0141                	addi	sp,sp,16
    8000308c:	8082                	ret

000000008000308e <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    8000308e:	1141                	addi	sp,sp,-16
    80003090:	e406                	sd	ra,8(sp)
    80003092:	e022                	sd	s0,0(sp)
    80003094:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    80003096:	f89fe0ef          	jal	8000201e <myproc>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000309a:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    8000309e:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800030a0:	10079073          	csrw	sstatus,a5
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    800030a4:	04000737          	lui	a4,0x4000
    800030a8:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    800030aa:	0732                	slli	a4,a4,0xc
    800030ac:	00004797          	auipc	a5,0x4
    800030b0:	f5478793          	addi	a5,a5,-172 # 80007000 <_trampoline>
    800030b4:	00004697          	auipc	a3,0x4
    800030b8:	f4c68693          	addi	a3,a3,-180 # 80007000 <_trampoline>
    800030bc:	8f95                	sub	a5,a5,a3
    800030be:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r" (x));
    800030c0:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    800030c4:	715c                	ld	a5,160(a0)
  asm volatile("csrr %0, satp" : "=r" (x) );
    800030c6:	18002773          	csrr	a4,satp
    800030ca:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    800030cc:	7158                	ld	a4,160(a0)
    800030ce:	655c                	ld	a5,136(a0)
    800030d0:	6685                	lui	a3,0x1
    800030d2:	97b6                	add	a5,a5,a3
    800030d4:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    800030d6:	715c                	ld	a5,160(a0)
    800030d8:	00000717          	auipc	a4,0x0
    800030dc:	0f870713          	addi	a4,a4,248 # 800031d0 <usertrap>
    800030e0:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp();         // hartid for cpuid()
    800030e2:	715c                	ld	a5,160(a0)
  asm volatile("mv %0, tp" : "=r" (x) );
    800030e4:	8712                	mv	a4,tp
    800030e6:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800030e8:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.
  
  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    800030ec:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    800030f0:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800030f4:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    800030f8:	715c                	ld	a5,160(a0)
  asm volatile("csrw sepc, %0" : : "r" (x));
    800030fa:	6f9c                	ld	a5,24(a5)
    800030fc:	14179073          	csrw	sepc,a5
}
    80003100:	60a2                	ld	ra,8(sp)
    80003102:	6402                	ld	s0,0(sp)
    80003104:	0141                	addi	sp,sp,16
    80003106:	8082                	ret

0000000080003108 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    80003108:	1101                	addi	sp,sp,-32
    8000310a:	ec06                	sd	ra,24(sp)
    8000310c:	e822                	sd	s0,16(sp)
    8000310e:	1000                	addi	s0,sp,32
  if(cpuid() == 0){
    80003110:	ee3fe0ef          	jal	80001ff2 <cpuid>
    80003114:	cd11                	beqz	a0,80003130 <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r" (x) );
    80003116:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    8000311a:	000f4737          	lui	a4,0xf4
    8000311e:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80003122:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r" (x));
    80003124:	14d79073          	csrw	stimecmp,a5
}
    80003128:	60e2                	ld	ra,24(sp)
    8000312a:	6442                	ld	s0,16(sp)
    8000312c:	6105                	addi	sp,sp,32
    8000312e:	8082                	ret
    80003130:	e426                	sd	s1,8(sp)
    acquire(&tickslock);
    80003132:	00416497          	auipc	s1,0x416
    80003136:	24e48493          	addi	s1,s1,590 # 80419380 <tickslock>
    8000313a:	8526                	mv	a0,s1
    8000313c:	fc9fd0ef          	jal	80001104 <acquire>
    ticks++;
    80003140:	00006517          	auipc	a0,0x6
    80003144:	8a850513          	addi	a0,a0,-1880 # 800089e8 <ticks>
    80003148:	411c                	lw	a5,0(a0)
    8000314a:	2785                	addiw	a5,a5,1
    8000314c:	c11c                	sw	a5,0(a0)
    wakeup(&ticks);
    8000314e:	edcff0ef          	jal	8000282a <wakeup>
    release(&tickslock);
    80003152:	8526                	mv	a0,s1
    80003154:	848fe0ef          	jal	8000119c <release>
    80003158:	64a2                	ld	s1,8(sp)
    8000315a:	bf75                	j	80003116 <clockintr+0xe>

000000008000315c <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    8000315c:	1101                	addi	sp,sp,-32
    8000315e:	ec06                	sd	ra,24(sp)
    80003160:	e822                	sd	s0,16(sp)
    80003162:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r" (x) );
    80003164:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if(scause == 0x8000000000000009L){
    80003168:	57fd                	li	a5,-1
    8000316a:	17fe                	slli	a5,a5,0x3f
    8000316c:	07a5                	addi	a5,a5,9
    8000316e:	00f70c63          	beq	a4,a5,80003186 <devintr+0x2a>
    // now allowed to interrupt again.
    if(irq)
      plic_complete(irq);

    return 1;
  } else if(scause == 0x8000000000000005L){
    80003172:	57fd                	li	a5,-1
    80003174:	17fe                	slli	a5,a5,0x3f
    80003176:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    80003178:	4501                	li	a0,0
  } else if(scause == 0x8000000000000005L){
    8000317a:	04f70763          	beq	a4,a5,800031c8 <devintr+0x6c>
  }
}
    8000317e:	60e2                	ld	ra,24(sp)
    80003180:	6442                	ld	s0,16(sp)
    80003182:	6105                	addi	sp,sp,32
    80003184:	8082                	ret
    80003186:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    80003188:	374030ef          	jal	800064fc <plic_claim>
    8000318c:	84aa                	mv	s1,a0
    if(irq == UART0_IRQ){
    8000318e:	47a9                	li	a5,10
    80003190:	00f50963          	beq	a0,a5,800031a2 <devintr+0x46>
    } else if(irq == VIRTIO0_IRQ){
    80003194:	4785                	li	a5,1
    80003196:	00f50963          	beq	a0,a5,800031a8 <devintr+0x4c>
    return 1;
    8000319a:	4505                	li	a0,1
    } else if(irq){
    8000319c:	e889                	bnez	s1,800031ae <devintr+0x52>
    8000319e:	64a2                	ld	s1,8(sp)
    800031a0:	bff9                	j	8000317e <devintr+0x22>
      uartintr();
    800031a2:	80ffd0ef          	jal	800009b0 <uartintr>
    if(irq)
    800031a6:	a819                	j	800031bc <devintr+0x60>
      virtio_disk_intr();
    800031a8:	1e3030ef          	jal	80006b8a <virtio_disk_intr>
    if(irq)
    800031ac:	a801                	j	800031bc <devintr+0x60>
      printf("unexpected interrupt irq=%d\n", irq);
    800031ae:	85a6                	mv	a1,s1
    800031b0:	00005517          	auipc	a0,0x5
    800031b4:	1a850513          	addi	a0,a0,424 # 80008358 <etext+0x358>
    800031b8:	b42fd0ef          	jal	800004fa <printf>
      plic_complete(irq);
    800031bc:	8526                	mv	a0,s1
    800031be:	35e030ef          	jal	8000651c <plic_complete>
    return 1;
    800031c2:	4505                	li	a0,1
    800031c4:	64a2                	ld	s1,8(sp)
    800031c6:	bf65                	j	8000317e <devintr+0x22>
    clockintr();
    800031c8:	f41ff0ef          	jal	80003108 <clockintr>
    return 2;
    800031cc:	4509                	li	a0,2
    800031ce:	bf45                	j	8000317e <devintr+0x22>

00000000800031d0 <usertrap>:
{
    800031d0:	715d                	addi	sp,sp,-80
    800031d2:	e486                	sd	ra,72(sp)
    800031d4:	e0a2                	sd	s0,64(sp)
    800031d6:	0880                	addi	s0,sp,80
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800031d8:	100027f3          	csrr	a5,sstatus
  if((r_sstatus() & SSTATUS_SPP) != 0)
    800031dc:	1007f793          	andi	a5,a5,256
    800031e0:	e3c1                	bnez	a5,80003260 <usertrap+0x90>
    800031e2:	fc26                	sd	s1,56(sp)
    800031e4:	f84a                	sd	s2,48(sp)
  asm volatile("csrw stvec, %0" : : "r" (x));
    800031e6:	00003797          	auipc	a5,0x3
    800031ea:	26a78793          	addi	a5,a5,618 # 80006450 <kernelvec>
    800031ee:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    800031f2:	e2dfe0ef          	jal	8000201e <myproc>
    800031f6:	892a                	mv	s2,a0
  p->trapframe->epc = r_sepc();
    800031f8:	715c                	ld	a5,160(a0)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    800031fa:	14102773          	csrr	a4,sepc
    800031fe:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r" (x) );
    80003200:	14202773          	csrr	a4,scause
  if(r_scause() == 8){
    80003204:	47a1                	li	a5,8
    80003206:	06f70a63          	beq	a4,a5,8000327a <usertrap+0xaa>
  } else if((which_dev = devintr()) != 0){
    8000320a:	f53ff0ef          	jal	8000315c <devintr>
    8000320e:	84aa                	mv	s1,a0
    80003210:	e961                	bnez	a0,800032e0 <usertrap+0x110>
    80003212:	14202773          	csrr	a4,scause
  else if((r_scause() == 15 || r_scause() == 13 || r_scause()==12) &&
    80003216:	47bd                	li	a5,15
    80003218:	0af70763          	beq	a4,a5,800032c6 <usertrap+0xf6>
    8000321c:	14202773          	csrr	a4,scause
    80003220:	47b5                	li	a5,13
    80003222:	0af70263          	beq	a4,a5,800032c6 <usertrap+0xf6>
    80003226:	14202773          	csrr	a4,scause
    8000322a:	47b1                	li	a5,12
    8000322c:	08f70d63          	beq	a4,a5,800032c6 <usertrap+0xf6>
    80003230:	142025f3          	csrr	a1,scause
    printf("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    80003234:	03092603          	lw	a2,48(s2)
    80003238:	00005517          	auipc	a0,0x5
    8000323c:	16050513          	addi	a0,a0,352 # 80008398 <etext+0x398>
    80003240:	abafd0ef          	jal	800004fa <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80003244:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80003248:	14302673          	csrr	a2,stval
    printf("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    8000324c:	00005517          	auipc	a0,0x5
    80003250:	17c50513          	addi	a0,a0,380 # 800083c8 <etext+0x3c8>
    80003254:	aa6fd0ef          	jal	800004fa <printf>
    setkilled(p);
    80003258:	854a                	mv	a0,s2
    8000325a:	f98ff0ef          	jal	800029f2 <setkilled>
    8000325e:	a835                	j	8000329a <usertrap+0xca>
    80003260:	fc26                	sd	s1,56(sp)
    80003262:	f84a                	sd	s2,48(sp)
    80003264:	f44e                	sd	s3,40(sp)
    80003266:	f052                	sd	s4,32(sp)
    80003268:	ec56                	sd	s5,24(sp)
    8000326a:	e85a                	sd	s6,16(sp)
    8000326c:	e45e                	sd	s7,8(sp)
    panic("usertrap: not from user mode");
    8000326e:	00005517          	auipc	a0,0x5
    80003272:	10a50513          	addi	a0,a0,266 # 80008378 <etext+0x378>
    80003276:	d6afd0ef          	jal	800007e0 <panic>
    if(killed(p))
    8000327a:	f9cff0ef          	jal	80002a16 <killed>
    8000327e:	e121                	bnez	a0,800032be <usertrap+0xee>
    p->trapframe->epc += 4;
    80003280:	0a093703          	ld	a4,160(s2)
    80003284:	6f1c                	ld	a5,24(a4)
    80003286:	0791                	addi	a5,a5,4
    80003288:	ef1c                	sd	a5,24(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000328a:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    8000328e:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80003292:	10079073          	csrw	sstatus,a5
    syscall();
    80003296:	4e8000ef          	jal	8000377e <syscall>
  if(killed(p))
    8000329a:	854a                	mv	a0,s2
    8000329c:	f7aff0ef          	jal	80002a16 <killed>
    800032a0:	e529                	bnez	a0,800032ea <usertrap+0x11a>
  prepare_return();
    800032a2:	dedff0ef          	jal	8000308e <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    800032a6:	09893503          	ld	a0,152(s2)
    800032aa:	8131                	srli	a0,a0,0xc
    800032ac:	57fd                	li	a5,-1
    800032ae:	17fe                	slli	a5,a5,0x3f
    800032b0:	8d5d                	or	a0,a0,a5
}
    800032b2:	74e2                	ld	s1,56(sp)
    800032b4:	7942                	ld	s2,48(sp)
    800032b6:	60a6                	ld	ra,72(sp)
    800032b8:	6406                	ld	s0,64(sp)
    800032ba:	6161                	addi	sp,sp,80
    800032bc:	8082                	ret
      kexit(-1);
    800032be:	557d                	li	a0,-1
    800032c0:	e2aff0ef          	jal	800028ea <kexit>
    800032c4:	bf75                	j	80003280 <usertrap+0xb0>
  asm volatile("csrr %0, stval" : "=r" (x) );
    800032c6:	143025f3          	csrr	a1,stval
  asm volatile("csrr %0, scause" : "=r" (x) );
    800032ca:	14202673          	csrr	a2,scause
            vmfault(p->pagetable, r_stval(), (r_scause() == 13)? 1 : 0) != 0){
    800032ce:	164d                	addi	a2,a2,-13 # ff3 <_entry-0x7ffff00d>
    800032d0:	00163613          	seqz	a2,a2
    800032d4:	09893503          	ld	a0,152(s2)
    800032d8:	991fe0ef          	jal	80001c68 <vmfault>
  else if((r_scause() == 15 || r_scause() == 13 || r_scause()==12) &&
    800032dc:	fd5d                	bnez	a0,8000329a <usertrap+0xca>
    800032de:	bf89                	j	80003230 <usertrap+0x60>
  if(killed(p))
    800032e0:	854a                	mv	a0,s2
    800032e2:	f34ff0ef          	jal	80002a16 <killed>
    800032e6:	c511                	beqz	a0,800032f2 <usertrap+0x122>
    800032e8:	a011                	j	800032ec <usertrap+0x11c>
    800032ea:	4481                	li	s1,0
    kexit(-1);
    800032ec:	557d                	li	a0,-1
    800032ee:	dfcff0ef          	jal	800028ea <kexit>
  if(which_dev == 2){
    800032f2:	4789                	li	a5,2
    800032f4:	faf497e3          	bne	s1,a5,800032a2 <usertrap+0xd2>
    800032f8:	e85a                	sd	s6,16(sp)
  if(cpuid() == 0){
    800032fa:	cf9fe0ef          	jal	80001ff2 <cpuid>
    800032fe:	e105                	bnez	a0,8000331e <usertrap+0x14e>
    boost_ticks++;
    80003300:	00005797          	auipc	a5,0x5
    80003304:	6ec7a783          	lw	a5,1772(a5) # 800089ec <boost_ticks>
    80003308:	2785                	addiw	a5,a5,1
    8000330a:	0007869b          	sext.w	a3,a5
    if(boost_ticks >= 128){
    8000330e:	07f00713          	li	a4,127
    80003312:	08d74663          	blt	a4,a3,8000339e <usertrap+0x1ce>
    boost_ticks++;
    80003316:	00005717          	auipc	a4,0x5
    8000331a:	6cf72b23          	sw	a5,1750(a4) # 800089ec <boost_ticks>
  struct proc *p = myproc();
    8000331e:	d01fe0ef          	jal	8000201e <myproc>
    80003322:	84aa                	mv	s1,a0
  if(p != 0){
    80003324:	4b01                	li	s6,0
    80003326:	0e050d63          	beqz	a0,80003420 <usertrap+0x250>
    8000332a:	f44e                	sd	s3,40(sp)
    8000332c:	f052                	sd	s4,32(sp)
    8000332e:	ec56                	sd	s5,24(sp)
    80003330:	e45e                	sd	s7,8(sp)
    acquire(&p->lock);
    80003332:	89a6                	mv	s3,s1
    80003334:	8526                	mv	a0,s1
    80003336:	dcffd0ef          	jal	80001104 <acquire>
    p->ticks_current_level++;
    8000333a:	5cdc                	lw	a5,60(s1)
    8000333c:	2785                	addiw	a5,a5,1
    8000333e:	0007869b          	sext.w	a3,a5
    80003342:	dcdc                	sw	a5,60(s1)
    (p->ticks[p->current_level])++;
    80003344:	0384aa83          	lw	s5,56(s1)
    80003348:	002a9793          	slli	a5,s5,0x2
    8000334c:	97a6                	add	a5,a5,s1
    8000334e:	43b8                	lw	a4,64(a5)
    80003350:	2705                	addiw	a4,a4,1
    80003352:	c3b8                	sw	a4,64(a5)
    if(p->ticks_current_level >= (1 << (level + 1))){
    80003354:	001a871b          	addiw	a4,s5,1
    80003358:	4785                	li	a5,1
    8000335a:	00e797bb          	sllw	a5,a5,a4
  int flag = 0;
    8000335e:	4b81                	li	s7,0
    if(p->ticks_current_level >= (1 << (level + 1))){
    80003360:	02f6c263          	blt	a3,a5,80003384 <usertrap+0x1b4>
      delta_sys= ((p->syscall_count)-(p->delta_sys));
    80003364:	58d0                	lw	a2,52(s1)
    80003366:	48fc                	lw	a5,84(s1)
      if(delta_sys < p->ticks_current_level && level < 3)
    80003368:	40f607bb          	subw	a5,a2,a5
    8000336c:	00d7d663          	bge	a5,a3,80003378 <usertrap+0x1a8>
    80003370:	4789                	li	a5,2
    80003372:	0157c363          	blt	a5,s5,80003378 <usertrap+0x1a8>
        p->current_level++;
    80003376:	dc98                	sw	a4,56(s1)
      p->ticks_current_level = 0;
    80003378:	0204ae23          	sw	zero,60(s1)
      p->delta_sys =p->syscall_count;
    8000337c:	c8f0                	sw	a2,84(s1)
      level = p->current_level;
    8000337e:	0384aa83          	lw	s5,56(s1)
      flag = 1;
    80003382:	4b85                	li	s7,1
    release(&p->lock);
    80003384:	854e                	mv	a0,s3
    80003386:	e17fd0ef          	jal	8000119c <release>
    for(pr = proc; pr < &proc[NPROC]; pr++){
    8000338a:	0040f497          	auipc	s1,0x40f
    8000338e:	3f648493          	addi	s1,s1,1014 # 80412780 <proc>
      if(pr->state == RUNNABLE && pr->current_level < level){
    80003392:	498d                	li	s3,3
    for(pr = proc; pr < &proc[NPROC]; pr++){
    80003394:	00416a17          	auipc	s4,0x416
    80003398:	feca0a13          	addi	s4,s4,-20 # 80419380 <tickslock>
    8000339c:	a089                	j	800033de <usertrap+0x20e>
        boost_ticks = 0;
    8000339e:	00005797          	auipc	a5,0x5
    800033a2:	6407a723          	sw	zero,1614(a5) # 800089ec <boost_ticks>
  struct proc *p = myproc();
    800033a6:	c79fe0ef          	jal	8000201e <myproc>
    800033aa:	84aa                	mv	s1,a0
  if(p != 0){
    800033ac:	e519                	bnez	a0,800033ba <usertrap+0x1ea>
    priority_boost();
    800033ae:	af2ff0ef          	jal	800026a0 <priority_boost>
    yield();
    800033b2:	c00ff0ef          	jal	800027b2 <yield>
    800033b6:	6b42                	ld	s6,16(sp)
    800033b8:	b5ed                	j	800032a2 <usertrap+0xd2>
    800033ba:	f44e                	sd	s3,40(sp)
    800033bc:	f052                	sd	s4,32(sp)
    800033be:	ec56                	sd	s5,24(sp)
    800033c0:	e45e                	sd	s7,8(sp)
        boost=1;
    800033c2:	4b05                	li	s6,1
    800033c4:	b7bd                	j	80003332 <usertrap+0x162>
    800033c6:	79a2                	ld	s3,40(sp)
    800033c8:	7a02                	ld	s4,32(sp)
    800033ca:	6ae2                	ld	s5,24(sp)
    800033cc:	6ba2                	ld	s7,8(sp)
    800033ce:	b7c5                	j	800033ae <usertrap+0x1de>
      release(&pr->lock);
    800033d0:	8526                	mv	a0,s1
    800033d2:	dcbfd0ef          	jal	8000119c <release>
    for(pr = proc; pr < &proc[NPROC]; pr++){
    800033d6:	1b048493          	addi	s1,s1,432
    800033da:	03448563          	beq	s1,s4,80003404 <usertrap+0x234>
      acquire(&pr->lock);
    800033de:	8526                	mv	a0,s1
    800033e0:	d25fd0ef          	jal	80001104 <acquire>
      if(pr->state == RUNNABLE && pr->current_level < level){
    800033e4:	4c9c                	lw	a5,24(s1)
    800033e6:	ff3795e3          	bne	a5,s3,800033d0 <usertrap+0x200>
    800033ea:	5c9c                	lw	a5,56(s1)
    800033ec:	ff57d2e3          	bge	a5,s5,800033d0 <usertrap+0x200>
        release(&pr->lock);
    800033f0:	8526                	mv	a0,s1
    800033f2:	dabfd0ef          	jal	8000119c <release>
  if(boost){
    800033f6:	fc0b18e3          	bnez	s6,800033c6 <usertrap+0x1f6>
    800033fa:	79a2                	ld	s3,40(sp)
    800033fc:	7a02                	ld	s4,32(sp)
    800033fe:	6ae2                	ld	s5,24(sp)
    80003400:	6ba2                	ld	s7,8(sp)
    80003402:	bf45                	j	800033b2 <usertrap+0x1e2>
    80003404:	000b1963          	bnez	s6,80003416 <usertrap+0x246>
  if(flag)
    80003408:	000b8e63          	beqz	s7,80003424 <usertrap+0x254>
    8000340c:	79a2                	ld	s3,40(sp)
    8000340e:	7a02                	ld	s4,32(sp)
    80003410:	6ae2                	ld	s5,24(sp)
    80003412:	6ba2                	ld	s7,8(sp)
    80003414:	bf79                	j	800033b2 <usertrap+0x1e2>
    80003416:	79a2                	ld	s3,40(sp)
    80003418:	7a02                	ld	s4,32(sp)
    8000341a:	6ae2                	ld	s5,24(sp)
    8000341c:	6ba2                	ld	s7,8(sp)
    8000341e:	bf41                	j	800033ae <usertrap+0x1de>
    80003420:	6b42                	ld	s6,16(sp)
    80003422:	b541                	j	800032a2 <usertrap+0xd2>
    80003424:	79a2                	ld	s3,40(sp)
    80003426:	7a02                	ld	s4,32(sp)
    80003428:	6ae2                	ld	s5,24(sp)
    8000342a:	6b42                	ld	s6,16(sp)
    8000342c:	6ba2                	ld	s7,8(sp)
    8000342e:	bd95                	j	800032a2 <usertrap+0xd2>

0000000080003430 <kerneltrap>:
{
    80003430:	711d                	addi	sp,sp,-96
    80003432:	ec86                	sd	ra,88(sp)
    80003434:	e8a2                	sd	s0,80(sp)
    80003436:	e4a6                	sd	s1,72(sp)
    80003438:	e0ca                	sd	s2,64(sp)
    8000343a:	f456                	sd	s5,40(sp)
    8000343c:	1080                	addi	s0,sp,96
  asm volatile("csrr %0, sepc" : "=r" (x) );
    8000343e:	14102af3          	csrr	s5,sepc
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80003442:	10002973          	csrr	s2,sstatus
  asm volatile("csrr %0, scause" : "=r" (x) );
    80003446:	142024f3          	csrr	s1,scause
  if((sstatus & SSTATUS_SPP) == 0)
    8000344a:	10097793          	andi	a5,s2,256
    8000344e:	c795                	beqz	a5,8000347a <kerneltrap+0x4a>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80003450:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80003454:	8b89                	andi	a5,a5,2
  if(intr_get() != 0)
    80003456:	ef95                	bnez	a5,80003492 <kerneltrap+0x62>
  if((which_dev = devintr()) == 0){
    80003458:	d05ff0ef          	jal	8000315c <devintr>
    8000345c:	c539                	beqz	a0,800034aa <kerneltrap+0x7a>
  if(which_dev == 2){
    8000345e:	4789                	li	a5,2
    80003460:	06f50c63          	beq	a0,a5,800034d8 <kerneltrap+0xa8>
  asm volatile("csrw sepc, %0" : : "r" (x));
    80003464:	141a9073          	csrw	sepc,s5
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80003468:	10091073          	csrw	sstatus,s2
}
    8000346c:	60e6                	ld	ra,88(sp)
    8000346e:	6446                	ld	s0,80(sp)
    80003470:	64a6                	ld	s1,72(sp)
    80003472:	6906                	ld	s2,64(sp)
    80003474:	7aa2                	ld	s5,40(sp)
    80003476:	6125                	addi	sp,sp,96
    80003478:	8082                	ret
    8000347a:	fc4e                	sd	s3,56(sp)
    8000347c:	f852                	sd	s4,48(sp)
    8000347e:	f05a                	sd	s6,32(sp)
    80003480:	ec5e                	sd	s7,24(sp)
    80003482:	e862                	sd	s8,16(sp)
    80003484:	e466                	sd	s9,8(sp)
    panic("kerneltrap: not from supervisor mode");
    80003486:	00005517          	auipc	a0,0x5
    8000348a:	f6a50513          	addi	a0,a0,-150 # 800083f0 <etext+0x3f0>
    8000348e:	b52fd0ef          	jal	800007e0 <panic>
    80003492:	fc4e                	sd	s3,56(sp)
    80003494:	f852                	sd	s4,48(sp)
    80003496:	f05a                	sd	s6,32(sp)
    80003498:	ec5e                	sd	s7,24(sp)
    8000349a:	e862                	sd	s8,16(sp)
    8000349c:	e466                	sd	s9,8(sp)
    panic("kerneltrap: interrupts enabled");
    8000349e:	00005517          	auipc	a0,0x5
    800034a2:	f7a50513          	addi	a0,a0,-134 # 80008418 <etext+0x418>
    800034a6:	b3afd0ef          	jal	800007e0 <panic>
    800034aa:	fc4e                	sd	s3,56(sp)
    800034ac:	f852                	sd	s4,48(sp)
    800034ae:	f05a                	sd	s6,32(sp)
    800034b0:	ec5e                	sd	s7,24(sp)
    800034b2:	e862                	sd	s8,16(sp)
    800034b4:	e466                	sd	s9,8(sp)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    800034b6:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    800034ba:	143026f3          	csrr	a3,stval
    printf("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(), r_stval());
    800034be:	85a6                	mv	a1,s1
    800034c0:	00005517          	auipc	a0,0x5
    800034c4:	f7850513          	addi	a0,a0,-136 # 80008438 <etext+0x438>
    800034c8:	832fd0ef          	jal	800004fa <printf>
    panic("kerneltrap");
    800034cc:	00005517          	auipc	a0,0x5
    800034d0:	f9450513          	addi	a0,a0,-108 # 80008460 <etext+0x460>
    800034d4:	b0cfd0ef          	jal	800007e0 <panic>
    800034d8:	f05a                	sd	s6,32(sp)
    800034da:	e862                	sd	s8,16(sp)
  if(cpuid() == 0){
    800034dc:	b17fe0ef          	jal	80001ff2 <cpuid>
    800034e0:	e105                	bnez	a0,80003500 <kerneltrap+0xd0>
    boost_ticks++;
    800034e2:	00005797          	auipc	a5,0x5
    800034e6:	50a7a783          	lw	a5,1290(a5) # 800089ec <boost_ticks>
    800034ea:	2785                	addiw	a5,a5,1
    800034ec:	0007869b          	sext.w	a3,a5
    if(boost_ticks >= 128){
    800034f0:	07f00713          	li	a4,127
    800034f4:	08d74c63          	blt	a4,a3,8000358c <kerneltrap+0x15c>
    boost_ticks++;
    800034f8:	00005717          	auipc	a4,0x5
    800034fc:	4ef72a23          	sw	a5,1268(a4) # 800089ec <boost_ticks>
  struct proc *p = myproc();
    80003500:	b1ffe0ef          	jal	8000201e <myproc>
    80003504:	8b2a                	mv	s6,a0
  if(p != 0){
    80003506:	4c01                	li	s8,0
    80003508:	10050f63          	beqz	a0,80003626 <kerneltrap+0x1f6>
    8000350c:	fc4e                	sd	s3,56(sp)
    8000350e:	f852                	sd	s4,48(sp)
    80003510:	ec5e                	sd	s7,24(sp)
    80003512:	e466                	sd	s9,8(sp)
    acquire(&p->lock);
    80003514:	84da                	mv	s1,s6
    80003516:	855a                	mv	a0,s6
    80003518:	bedfd0ef          	jal	80001104 <acquire>
    p->ticks_current_level++;
    8000351c:	03cb2783          	lw	a5,60(s6)
    80003520:	2785                	addiw	a5,a5,1
    80003522:	0007869b          	sext.w	a3,a5
    80003526:	02fb2e23          	sw	a5,60(s6)
    (p->ticks[p->current_level])++;
    8000352a:	038b2b83          	lw	s7,56(s6)
    8000352e:	002b9793          	slli	a5,s7,0x2
    80003532:	97da                	add	a5,a5,s6
    80003534:	43b8                	lw	a4,64(a5)
    80003536:	2705                	addiw	a4,a4,1
    80003538:	c3b8                	sw	a4,64(a5)
    if(p->ticks_current_level >= (1 << (level + 1))){
    8000353a:	001b871b          	addiw	a4,s7,1
    8000353e:	4785                	li	a5,1
    80003540:	00e797bb          	sllw	a5,a5,a4
  int flag = 0;
    80003544:	4c81                	li	s9,0
    if(p->ticks_current_level >= (1 << (level + 1))){
    80003546:	02f6c663          	blt	a3,a5,80003572 <kerneltrap+0x142>
      delta_sys= ((p->syscall_count)-(p->delta_sys));
    8000354a:	034b2603          	lw	a2,52(s6)
    8000354e:	054b2783          	lw	a5,84(s6)
      if(delta_sys < p->ticks_current_level && level < 3)
    80003552:	40f607bb          	subw	a5,a2,a5
    80003556:	00d7d763          	bge	a5,a3,80003564 <kerneltrap+0x134>
    8000355a:	4789                	li	a5,2
    8000355c:	0177c463          	blt	a5,s7,80003564 <kerneltrap+0x134>
        p->current_level++;
    80003560:	02eb2c23          	sw	a4,56(s6)
      p->ticks_current_level = 0;
    80003564:	020b2e23          	sw	zero,60(s6)
      p->delta_sys = p->syscall_count;
    80003568:	04cb2a23          	sw	a2,84(s6)
      level = p->current_level;
    8000356c:	038b2b83          	lw	s7,56(s6)
      flag = 1;
    80003570:	4c85                	li	s9,1
    release(&p->lock);
    80003572:	8526                	mv	a0,s1
    80003574:	c29fd0ef          	jal	8000119c <release>
    for(pr = proc; pr < &proc[NPROC]; pr++){
    80003578:	0040f497          	auipc	s1,0x40f
    8000357c:	20848493          	addi	s1,s1,520 # 80412780 <proc>
      if(pr->state == RUNNABLE && pr->current_level < level){
    80003580:	498d                	li	s3,3
    for(pr = proc; pr < &proc[NPROC]; pr++){
    80003582:	00416a17          	auipc	s4,0x416
    80003586:	dfea0a13          	addi	s4,s4,-514 # 80419380 <tickslock>
    8000358a:	a091                	j	800035ce <kerneltrap+0x19e>
        boost_ticks = 0;
    8000358c:	00005797          	auipc	a5,0x5
    80003590:	4607a023          	sw	zero,1120(a5) # 800089ec <boost_ticks>
  struct proc *p = myproc();
    80003594:	a8bfe0ef          	jal	8000201e <myproc>
    80003598:	8b2a                	mv	s6,a0
  if(p != 0){
    8000359a:	e901                	bnez	a0,800035aa <kerneltrap+0x17a>
    priority_boost();
    8000359c:	904ff0ef          	jal	800026a0 <priority_boost>
  if(flag && p!=0)
    800035a0:	040b1963          	bnez	s6,800035f2 <kerneltrap+0x1c2>
    800035a4:	7b02                	ld	s6,32(sp)
    800035a6:	6c42                	ld	s8,16(sp)
    800035a8:	bd75                	j	80003464 <kerneltrap+0x34>
    800035aa:	fc4e                	sd	s3,56(sp)
    800035ac:	f852                	sd	s4,48(sp)
    800035ae:	ec5e                	sd	s7,24(sp)
    800035b0:	e466                	sd	s9,8(sp)
        boost=1;
    800035b2:	4c05                	li	s8,1
    800035b4:	b785                	j	80003514 <kerneltrap+0xe4>
    800035b6:	79e2                	ld	s3,56(sp)
    800035b8:	7a42                	ld	s4,48(sp)
    800035ba:	6be2                	ld	s7,24(sp)
    800035bc:	6ca2                	ld	s9,8(sp)
    800035be:	bff9                	j	8000359c <kerneltrap+0x16c>
      release(&pr->lock);
    800035c0:	8526                	mv	a0,s1
    800035c2:	bdbfd0ef          	jal	8000119c <release>
    for(pr = proc; pr < &proc[NPROC]; pr++){
    800035c6:	1b048493          	addi	s1,s1,432
    800035ca:	03448963          	beq	s1,s4,800035fc <kerneltrap+0x1cc>
      acquire(&pr->lock);
    800035ce:	8526                	mv	a0,s1
    800035d0:	b35fd0ef          	jal	80001104 <acquire>
      if(pr->state == RUNNABLE && pr->current_level < level){
    800035d4:	4c9c                	lw	a5,24(s1)
    800035d6:	ff3795e3          	bne	a5,s3,800035c0 <kerneltrap+0x190>
    800035da:	5c9c                	lw	a5,56(s1)
    800035dc:	ff77d2e3          	bge	a5,s7,800035c0 <kerneltrap+0x190>
        release(&pr->lock);
    800035e0:	8526                	mv	a0,s1
    800035e2:	bbbfd0ef          	jal	8000119c <release>
  if(boost){
    800035e6:	fc0c18e3          	bnez	s8,800035b6 <kerneltrap+0x186>
    800035ea:	79e2                	ld	s3,56(sp)
    800035ec:	7a42                	ld	s4,48(sp)
    800035ee:	6be2                	ld	s7,24(sp)
    800035f0:	6ca2                	ld	s9,8(sp)
    yield();}
    800035f2:	9c0ff0ef          	jal	800027b2 <yield>
    800035f6:	7b02                	ld	s6,32(sp)
    800035f8:	6c42                	ld	s8,16(sp)
    800035fa:	b5ad                	j	80003464 <kerneltrap+0x34>
  if(boost){
    800035fc:	000c1963          	bnez	s8,8000360e <kerneltrap+0x1de>
  if(flag && p!=0)
    80003600:	000c8c63          	beqz	s9,80003618 <kerneltrap+0x1e8>
    80003604:	79e2                	ld	s3,56(sp)
    80003606:	7a42                	ld	s4,48(sp)
    80003608:	6be2                	ld	s7,24(sp)
    8000360a:	6ca2                	ld	s9,8(sp)
    8000360c:	b7dd                	j	800035f2 <kerneltrap+0x1c2>
    8000360e:	79e2                	ld	s3,56(sp)
    80003610:	7a42                	ld	s4,48(sp)
    80003612:	6be2                	ld	s7,24(sp)
    80003614:	6ca2                	ld	s9,8(sp)
    80003616:	b759                	j	8000359c <kerneltrap+0x16c>
    80003618:	79e2                	ld	s3,56(sp)
    8000361a:	7a42                	ld	s4,48(sp)
    8000361c:	7b02                	ld	s6,32(sp)
    8000361e:	6be2                	ld	s7,24(sp)
    80003620:	6c42                	ld	s8,16(sp)
    80003622:	6ca2                	ld	s9,8(sp)
    80003624:	b581                	j	80003464 <kerneltrap+0x34>
    80003626:	7b02                	ld	s6,32(sp)
    80003628:	6c42                	ld	s8,16(sp)
    8000362a:	bd2d                	j	80003464 <kerneltrap+0x34>

000000008000362c <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    8000362c:	1101                	addi	sp,sp,-32
    8000362e:	ec06                	sd	ra,24(sp)
    80003630:	e822                	sd	s0,16(sp)
    80003632:	e426                	sd	s1,8(sp)
    80003634:	1000                	addi	s0,sp,32
    80003636:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80003638:	9e7fe0ef          	jal	8000201e <myproc>
  switch (n) {
    8000363c:	4795                	li	a5,5
    8000363e:	0497e163          	bltu	a5,s1,80003680 <argraw+0x54>
    80003642:	048a                	slli	s1,s1,0x2
    80003644:	00005717          	auipc	a4,0x5
    80003648:	24470713          	addi	a4,a4,580 # 80008888 <states.0+0x30>
    8000364c:	94ba                	add	s1,s1,a4
    8000364e:	409c                	lw	a5,0(s1)
    80003650:	97ba                	add	a5,a5,a4
    80003652:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80003654:	715c                	ld	a5,160(a0)
    80003656:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80003658:	60e2                	ld	ra,24(sp)
    8000365a:	6442                	ld	s0,16(sp)
    8000365c:	64a2                	ld	s1,8(sp)
    8000365e:	6105                	addi	sp,sp,32
    80003660:	8082                	ret
    return p->trapframe->a1;
    80003662:	715c                	ld	a5,160(a0)
    80003664:	7fa8                	ld	a0,120(a5)
    80003666:	bfcd                	j	80003658 <argraw+0x2c>
    return p->trapframe->a2;
    80003668:	715c                	ld	a5,160(a0)
    8000366a:	63c8                	ld	a0,128(a5)
    8000366c:	b7f5                	j	80003658 <argraw+0x2c>
    return p->trapframe->a3;
    8000366e:	715c                	ld	a5,160(a0)
    80003670:	67c8                	ld	a0,136(a5)
    80003672:	b7dd                	j	80003658 <argraw+0x2c>
    return p->trapframe->a4;
    80003674:	715c                	ld	a5,160(a0)
    80003676:	6bc8                	ld	a0,144(a5)
    80003678:	b7c5                	j	80003658 <argraw+0x2c>
    return p->trapframe->a5;
    8000367a:	715c                	ld	a5,160(a0)
    8000367c:	6fc8                	ld	a0,152(a5)
    8000367e:	bfe9                	j	80003658 <argraw+0x2c>
  panic("argraw");
    80003680:	00005517          	auipc	a0,0x5
    80003684:	df050513          	addi	a0,a0,-528 # 80008470 <etext+0x470>
    80003688:	958fd0ef          	jal	800007e0 <panic>

000000008000368c <fetchaddr>:
{
    8000368c:	1101                	addi	sp,sp,-32
    8000368e:	ec06                	sd	ra,24(sp)
    80003690:	e822                	sd	s0,16(sp)
    80003692:	e426                	sd	s1,8(sp)
    80003694:	e04a                	sd	s2,0(sp)
    80003696:	1000                	addi	s0,sp,32
    80003698:	84aa                	mv	s1,a0
    8000369a:	892e                	mv	s2,a1
  struct proc *p = myproc();
    8000369c:	983fe0ef          	jal	8000201e <myproc>
  if(addr >= p->sz || addr+sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    800036a0:	695c                	ld	a5,144(a0)
    800036a2:	02f4f663          	bgeu	s1,a5,800036ce <fetchaddr+0x42>
    800036a6:	00848713          	addi	a4,s1,8
    800036aa:	02e7e463          	bltu	a5,a4,800036d2 <fetchaddr+0x46>
  if(copyin(p->pagetable, (char *)ip, addr, sizeof(*ip)) != 0)
    800036ae:	46a1                	li	a3,8
    800036b0:	8626                	mv	a2,s1
    800036b2:	85ca                	mv	a1,s2
    800036b4:	6d48                	ld	a0,152(a0)
    800036b6:	f4cfe0ef          	jal	80001e02 <copyin>
    800036ba:	00a03533          	snez	a0,a0
    800036be:	40a00533          	neg	a0,a0
}
    800036c2:	60e2                	ld	ra,24(sp)
    800036c4:	6442                	ld	s0,16(sp)
    800036c6:	64a2                	ld	s1,8(sp)
    800036c8:	6902                	ld	s2,0(sp)
    800036ca:	6105                	addi	sp,sp,32
    800036cc:	8082                	ret
    return -1;
    800036ce:	557d                	li	a0,-1
    800036d0:	bfcd                	j	800036c2 <fetchaddr+0x36>
    800036d2:	557d                	li	a0,-1
    800036d4:	b7fd                	j	800036c2 <fetchaddr+0x36>

00000000800036d6 <fetchstr>:
{
    800036d6:	7179                	addi	sp,sp,-48
    800036d8:	f406                	sd	ra,40(sp)
    800036da:	f022                	sd	s0,32(sp)
    800036dc:	ec26                	sd	s1,24(sp)
    800036de:	e84a                	sd	s2,16(sp)
    800036e0:	e44e                	sd	s3,8(sp)
    800036e2:	1800                	addi	s0,sp,48
    800036e4:	892a                	mv	s2,a0
    800036e6:	84ae                	mv	s1,a1
    800036e8:	89b2                	mv	s3,a2
  struct proc *p = myproc();
    800036ea:	935fe0ef          	jal	8000201e <myproc>
  if(copyinstr(p->pagetable, buf, addr, max) < 0)
    800036ee:	86ce                	mv	a3,s3
    800036f0:	864a                	mv	a2,s2
    800036f2:	85a6                	mv	a1,s1
    800036f4:	6d48                	ld	a0,152(a0)
    800036f6:	c9afe0ef          	jal	80001b90 <copyinstr>
    800036fa:	00054c63          	bltz	a0,80003712 <fetchstr+0x3c>
  return strlen(buf);
    800036fe:	8526                	mv	a0,s1
    80003700:	c49fd0ef          	jal	80001348 <strlen>
}
    80003704:	70a2                	ld	ra,40(sp)
    80003706:	7402                	ld	s0,32(sp)
    80003708:	64e2                	ld	s1,24(sp)
    8000370a:	6942                	ld	s2,16(sp)
    8000370c:	69a2                	ld	s3,8(sp)
    8000370e:	6145                	addi	sp,sp,48
    80003710:	8082                	ret
    return -1;
    80003712:	557d                	li	a0,-1
    80003714:	bfc5                	j	80003704 <fetchstr+0x2e>

0000000080003716 <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    80003716:	1101                	addi	sp,sp,-32
    80003718:	ec06                	sd	ra,24(sp)
    8000371a:	e822                	sd	s0,16(sp)
    8000371c:	e426                	sd	s1,8(sp)
    8000371e:	1000                	addi	s0,sp,32
    80003720:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80003722:	f0bff0ef          	jal	8000362c <argraw>
    80003726:	c088                	sw	a0,0(s1)
}
    80003728:	60e2                	ld	ra,24(sp)
    8000372a:	6442                	ld	s0,16(sp)
    8000372c:	64a2                	ld	s1,8(sp)
    8000372e:	6105                	addi	sp,sp,32
    80003730:	8082                	ret

0000000080003732 <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80003732:	1101                	addi	sp,sp,-32
    80003734:	ec06                	sd	ra,24(sp)
    80003736:	e822                	sd	s0,16(sp)
    80003738:	e426                	sd	s1,8(sp)
    8000373a:	1000                	addi	s0,sp,32
    8000373c:	84ae                	mv	s1,a1
  *ip = argraw(n);
    8000373e:	eefff0ef          	jal	8000362c <argraw>
    80003742:	e088                	sd	a0,0(s1)
}
    80003744:	60e2                	ld	ra,24(sp)
    80003746:	6442                	ld	s0,16(sp)
    80003748:	64a2                	ld	s1,8(sp)
    8000374a:	6105                	addi	sp,sp,32
    8000374c:	8082                	ret

000000008000374e <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    8000374e:	7179                	addi	sp,sp,-48
    80003750:	f406                	sd	ra,40(sp)
    80003752:	f022                	sd	s0,32(sp)
    80003754:	ec26                	sd	s1,24(sp)
    80003756:	e84a                	sd	s2,16(sp)
    80003758:	1800                	addi	s0,sp,48
    8000375a:	84ae                	mv	s1,a1
    8000375c:	8932                	mv	s2,a2
  uint64 addr;
  argaddr(n, &addr);
    8000375e:	fd840593          	addi	a1,s0,-40
    80003762:	fd1ff0ef          	jal	80003732 <argaddr>
  return fetchstr(addr, buf, max);
    80003766:	864a                	mv	a2,s2
    80003768:	85a6                	mv	a1,s1
    8000376a:	fd843503          	ld	a0,-40(s0)
    8000376e:	f69ff0ef          	jal	800036d6 <fetchstr>
}
    80003772:	70a2                	ld	ra,40(sp)
    80003774:	7402                	ld	s0,32(sp)
    80003776:	64e2                	ld	s1,24(sp)
    80003778:	6942                	ld	s2,16(sp)
    8000377a:	6145                	addi	sp,sp,48
    8000377c:	8082                	ret

000000008000377e <syscall>:
[SYS_setraidmode] sys_setraidmode,
};

void
syscall(void)
{
    8000377e:	1101                	addi	sp,sp,-32
    80003780:	ec06                	sd	ra,24(sp)
    80003782:	e822                	sd	s0,16(sp)
    80003784:	e426                	sd	s1,8(sp)
    80003786:	e04a                	sd	s2,0(sp)
    80003788:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    8000378a:	895fe0ef          	jal	8000201e <myproc>
    8000378e:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80003790:	0a053903          	ld	s2,160(a0)
    80003794:	0a893783          	ld	a5,168(s2)
    80003798:	0007869b          	sext.w	a3,a5
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    8000379c:	37fd                	addiw	a5,a5,-1
    8000379e:	02000713          	li	a4,32
    800037a2:	02f76263          	bltu	a4,a5,800037c6 <syscall+0x48>
    800037a6:	00369713          	slli	a4,a3,0x3
    800037aa:	00005797          	auipc	a5,0x5
    800037ae:	0f678793          	addi	a5,a5,246 # 800088a0 <syscalls>
    800037b2:	97ba                	add	a5,a5,a4
    800037b4:	6398                	ld	a4,0(a5)
    800037b6:	cb01                	beqz	a4,800037c6 <syscall+0x48>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->syscall_count++;
    800037b8:	595c                	lw	a5,52(a0)
    800037ba:	2785                	addiw	a5,a5,1
    800037bc:	d95c                	sw	a5,52(a0)
    p->trapframe->a0 = syscalls[num]();
    800037be:	9702                	jalr	a4
    800037c0:	06a93823          	sd	a0,112(s2)
    800037c4:	a829                	j	800037de <syscall+0x60>
  } else {
    printf("%d %s: unknown sys call %d\n",
    800037c6:	1a048613          	addi	a2,s1,416
    800037ca:	588c                	lw	a1,48(s1)
    800037cc:	00005517          	auipc	a0,0x5
    800037d0:	cac50513          	addi	a0,a0,-852 # 80008478 <etext+0x478>
    800037d4:	d27fc0ef          	jal	800004fa <printf>
            p->pid, p->name, num);
    p->trapframe->a0 = -1;
    800037d8:	70dc                	ld	a5,160(s1)
    800037da:	577d                	li	a4,-1
    800037dc:	fbb8                	sd	a4,112(a5)
  }
}
    800037de:	60e2                	ld	ra,24(sp)
    800037e0:	6442                	ld	s0,16(sp)
    800037e2:	64a2                	ld	s1,8(sp)
    800037e4:	6902                	ld	s2,0(sp)
    800037e6:	6105                	addi	sp,sp,32
    800037e8:	8082                	ret

00000000800037ea <sys_exit>:

extern int raid_mode; // Defined in raid.c

uint64
sys_exit(void)
{
    800037ea:	1101                	addi	sp,sp,-32
    800037ec:	ec06                	sd	ra,24(sp)
    800037ee:	e822                	sd	s0,16(sp)
    800037f0:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    800037f2:	fec40593          	addi	a1,s0,-20
    800037f6:	4501                	li	a0,0
    800037f8:	f1fff0ef          	jal	80003716 <argint>
  kexit(n);
    800037fc:	fec42503          	lw	a0,-20(s0)
    80003800:	8eaff0ef          	jal	800028ea <kexit>
  return 0;  // not reached
}
    80003804:	4501                	li	a0,0
    80003806:	60e2                	ld	ra,24(sp)
    80003808:	6442                	ld	s0,16(sp)
    8000380a:	6105                	addi	sp,sp,32
    8000380c:	8082                	ret

000000008000380e <sys_getpid>:

uint64
sys_getpid(void)
{
    8000380e:	1141                	addi	sp,sp,-16
    80003810:	e406                	sd	ra,8(sp)
    80003812:	e022                	sd	s0,0(sp)
    80003814:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80003816:	809fe0ef          	jal	8000201e <myproc>
}
    8000381a:	5908                	lw	a0,48(a0)
    8000381c:	60a2                	ld	ra,8(sp)
    8000381e:	6402                	ld	s0,0(sp)
    80003820:	0141                	addi	sp,sp,16
    80003822:	8082                	ret

0000000080003824 <sys_fork>:

uint64
sys_fork(void)
{
    80003824:	1141                	addi	sp,sp,-16
    80003826:	e406                	sd	ra,8(sp)
    80003828:	e022                	sd	s0,0(sp)
    8000382a:	0800                	addi	s0,sp,16
  return kfork();
    8000382c:	be7fe0ef          	jal	80002412 <kfork>
}
    80003830:	60a2                	ld	ra,8(sp)
    80003832:	6402                	ld	s0,0(sp)
    80003834:	0141                	addi	sp,sp,16
    80003836:	8082                	ret

0000000080003838 <sys_wait>:

uint64
sys_wait(void)
{
    80003838:	1101                	addi	sp,sp,-32
    8000383a:	ec06                	sd	ra,24(sp)
    8000383c:	e822                	sd	s0,16(sp)
    8000383e:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80003840:	fe840593          	addi	a1,s0,-24
    80003844:	4501                	li	a0,0
    80003846:	eedff0ef          	jal	80003732 <argaddr>
  return kwait(p);
    8000384a:	fe843503          	ld	a0,-24(s0)
    8000384e:	9f2ff0ef          	jal	80002a40 <kwait>
}
    80003852:	60e2                	ld	ra,24(sp)
    80003854:	6442                	ld	s0,16(sp)
    80003856:	6105                	addi	sp,sp,32
    80003858:	8082                	ret

000000008000385a <sys_sbrk>:

uint64
sys_sbrk(void)
{
    8000385a:	7179                	addi	sp,sp,-48
    8000385c:	f406                	sd	ra,40(sp)
    8000385e:	f022                	sd	s0,32(sp)
    80003860:	ec26                	sd	s1,24(sp)
    80003862:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
    80003864:	fd840593          	addi	a1,s0,-40
    80003868:	4501                	li	a0,0
    8000386a:	eadff0ef          	jal	80003716 <argint>
  argint(1, &t);
    8000386e:	fdc40593          	addi	a1,s0,-36
    80003872:	4505                	li	a0,1
    80003874:	ea3ff0ef          	jal	80003716 <argint>
  addr = myproc()->sz;
    80003878:	fa6fe0ef          	jal	8000201e <myproc>
    8000387c:	6944                	ld	s1,144(a0)

  if(t == SBRK_EAGER || n < 0) {
    8000387e:	fdc42703          	lw	a4,-36(s0)
    80003882:	4785                	li	a5,1
    80003884:	02f70763          	beq	a4,a5,800038b2 <sys_sbrk+0x58>
    80003888:	fd842783          	lw	a5,-40(s0)
    8000388c:	0207c363          	bltz	a5,800038b2 <sys_sbrk+0x58>
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if(addr + n < addr)
    80003890:	97a6                	add	a5,a5,s1
    80003892:	0297ee63          	bltu	a5,s1,800038ce <sys_sbrk+0x74>
      return -1;
    if(addr + n > TRAPFRAME)
    80003896:	02000737          	lui	a4,0x2000
    8000389a:	177d                	addi	a4,a4,-1 # 1ffffff <_entry-0x7e000001>
    8000389c:	0736                	slli	a4,a4,0xd
    8000389e:	02f76a63          	bltu	a4,a5,800038d2 <sys_sbrk+0x78>
      return -1;
    myproc()->sz += n;
    800038a2:	f7cfe0ef          	jal	8000201e <myproc>
    800038a6:	fd842703          	lw	a4,-40(s0)
    800038aa:	695c                	ld	a5,144(a0)
    800038ac:	97ba                	add	a5,a5,a4
    800038ae:	e95c                	sd	a5,144(a0)
    800038b0:	a039                	j	800038be <sys_sbrk+0x64>
    if(growproc(n) < 0) {
    800038b2:	fd842503          	lw	a0,-40(s0)
    800038b6:	afbfe0ef          	jal	800023b0 <growproc>
    800038ba:	00054863          	bltz	a0,800038ca <sys_sbrk+0x70>
  }
  return addr;
}
    800038be:	8526                	mv	a0,s1
    800038c0:	70a2                	ld	ra,40(sp)
    800038c2:	7402                	ld	s0,32(sp)
    800038c4:	64e2                	ld	s1,24(sp)
    800038c6:	6145                	addi	sp,sp,48
    800038c8:	8082                	ret
      return -1;
    800038ca:	54fd                	li	s1,-1
    800038cc:	bfcd                	j	800038be <sys_sbrk+0x64>
      return -1;
    800038ce:	54fd                	li	s1,-1
    800038d0:	b7fd                	j	800038be <sys_sbrk+0x64>
      return -1;
    800038d2:	54fd                	li	s1,-1
    800038d4:	b7ed                	j	800038be <sys_sbrk+0x64>

00000000800038d6 <sys_pause>:

uint64
sys_pause(void)
{
    800038d6:	7139                	addi	sp,sp,-64
    800038d8:	fc06                	sd	ra,56(sp)
    800038da:	f822                	sd	s0,48(sp)
    800038dc:	f04a                	sd	s2,32(sp)
    800038de:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    800038e0:	fcc40593          	addi	a1,s0,-52
    800038e4:	4501                	li	a0,0
    800038e6:	e31ff0ef          	jal	80003716 <argint>
  if(n < 0)
    800038ea:	fcc42783          	lw	a5,-52(s0)
    800038ee:	0607c763          	bltz	a5,8000395c <sys_pause+0x86>
    n = 0;
  acquire(&tickslock);
    800038f2:	00416517          	auipc	a0,0x416
    800038f6:	a8e50513          	addi	a0,a0,-1394 # 80419380 <tickslock>
    800038fa:	80bfd0ef          	jal	80001104 <acquire>
  ticks0 = ticks;
    800038fe:	00005917          	auipc	s2,0x5
    80003902:	0ea92903          	lw	s2,234(s2) # 800089e8 <ticks>
  while(ticks - ticks0 < n){
    80003906:	fcc42783          	lw	a5,-52(s0)
    8000390a:	cf8d                	beqz	a5,80003944 <sys_pause+0x6e>
    8000390c:	f426                	sd	s1,40(sp)
    8000390e:	ec4e                	sd	s3,24(sp)
    if(killed(myproc())){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
    80003910:	00416997          	auipc	s3,0x416
    80003914:	a7098993          	addi	s3,s3,-1424 # 80419380 <tickslock>
    80003918:	00005497          	auipc	s1,0x5
    8000391c:	0d048493          	addi	s1,s1,208 # 800089e8 <ticks>
    if(killed(myproc())){
    80003920:	efefe0ef          	jal	8000201e <myproc>
    80003924:	8f2ff0ef          	jal	80002a16 <killed>
    80003928:	ed0d                	bnez	a0,80003962 <sys_pause+0x8c>
    sleep(&ticks, &tickslock);
    8000392a:	85ce                	mv	a1,s3
    8000392c:	8526                	mv	a0,s1
    8000392e:	eb1fe0ef          	jal	800027de <sleep>
  while(ticks - ticks0 < n){
    80003932:	409c                	lw	a5,0(s1)
    80003934:	412787bb          	subw	a5,a5,s2
    80003938:	fcc42703          	lw	a4,-52(s0)
    8000393c:	fee7e2e3          	bltu	a5,a4,80003920 <sys_pause+0x4a>
    80003940:	74a2                	ld	s1,40(sp)
    80003942:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    80003944:	00416517          	auipc	a0,0x416
    80003948:	a3c50513          	addi	a0,a0,-1476 # 80419380 <tickslock>
    8000394c:	851fd0ef          	jal	8000119c <release>
  return 0;
    80003950:	4501                	li	a0,0
}
    80003952:	70e2                	ld	ra,56(sp)
    80003954:	7442                	ld	s0,48(sp)
    80003956:	7902                	ld	s2,32(sp)
    80003958:	6121                	addi	sp,sp,64
    8000395a:	8082                	ret
    n = 0;
    8000395c:	fc042623          	sw	zero,-52(s0)
    80003960:	bf49                	j	800038f2 <sys_pause+0x1c>
      release(&tickslock);
    80003962:	00416517          	auipc	a0,0x416
    80003966:	a1e50513          	addi	a0,a0,-1506 # 80419380 <tickslock>
    8000396a:	833fd0ef          	jal	8000119c <release>
      return -1;
    8000396e:	557d                	li	a0,-1
    80003970:	74a2                	ld	s1,40(sp)
    80003972:	69e2                	ld	s3,24(sp)
    80003974:	bff9                	j	80003952 <sys_pause+0x7c>

0000000080003976 <sys_kill>:

uint64
sys_kill(void)
{
    80003976:	1101                	addi	sp,sp,-32
    80003978:	ec06                	sd	ra,24(sp)
    8000397a:	e822                	sd	s0,16(sp)
    8000397c:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    8000397e:	fec40593          	addi	a1,s0,-20
    80003982:	4501                	li	a0,0
    80003984:	d93ff0ef          	jal	80003716 <argint>
  return kkill(pid);
    80003988:	fec42503          	lw	a0,-20(s0)
    8000398c:	800ff0ef          	jal	8000298c <kkill>
}
    80003990:	60e2                	ld	ra,24(sp)
    80003992:	6442                	ld	s0,16(sp)
    80003994:	6105                	addi	sp,sp,32
    80003996:	8082                	ret

0000000080003998 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80003998:	1101                	addi	sp,sp,-32
    8000399a:	ec06                	sd	ra,24(sp)
    8000399c:	e822                	sd	s0,16(sp)
    8000399e:	e426                	sd	s1,8(sp)
    800039a0:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    800039a2:	00416517          	auipc	a0,0x416
    800039a6:	9de50513          	addi	a0,a0,-1570 # 80419380 <tickslock>
    800039aa:	f5afd0ef          	jal	80001104 <acquire>
  xticks = ticks;
    800039ae:	00005497          	auipc	s1,0x5
    800039b2:	03a4a483          	lw	s1,58(s1) # 800089e8 <ticks>
  release(&tickslock);
    800039b6:	00416517          	auipc	a0,0x416
    800039ba:	9ca50513          	addi	a0,a0,-1590 # 80419380 <tickslock>
    800039be:	fdefd0ef          	jal	8000119c <release>
  return xticks;
}
    800039c2:	02049513          	slli	a0,s1,0x20
    800039c6:	9101                	srli	a0,a0,0x20
    800039c8:	60e2                	ld	ra,24(sp)
    800039ca:	6442                	ld	s0,16(sp)
    800039cc:	64a2                	ld	s1,8(sp)
    800039ce:	6105                	addi	sp,sp,32
    800039d0:	8082                	ret

00000000800039d2 <sys_hello>:

//newly added hello()
uint64
sys_hello(void){
    800039d2:	1141                	addi	sp,sp,-16
    800039d4:	e406                	sd	ra,8(sp)
    800039d6:	e022                	sd	s0,0(sp)
    800039d8:	0800                	addi	s0,sp,16
  
  return khello();
    800039da:	adaff0ef          	jal	80002cb4 <khello>
  
}
    800039de:	60a2                	ld	ra,8(sp)
    800039e0:	6402                	ld	s0,0(sp)
    800039e2:	0141                	addi	sp,sp,16
    800039e4:	8082                	ret

00000000800039e6 <sys_getpid2>:
uint64
sys_getpid2(void){
    800039e6:	1141                	addi	sp,sp,-16
    800039e8:	e406                	sd	ra,8(sp)
    800039ea:	e022                	sd	s0,0(sp)
    800039ec:	0800                	addi	s0,sp,16
  return kgetpid2(); 
    800039ee:	ae4ff0ef          	jal	80002cd2 <kgetpid2>
}
    800039f2:	60a2                	ld	ra,8(sp)
    800039f4:	6402                	ld	s0,0(sp)
    800039f6:	0141                	addi	sp,sp,16
    800039f8:	8082                	ret

00000000800039fa <sys_getppid>:
uint64
sys_getppid(void){
    800039fa:	1141                	addi	sp,sp,-16
    800039fc:	e406                	sd	ra,8(sp)
    800039fe:	e022                	sd	s0,0(sp)
    80003a00:	0800                	addi	s0,sp,16
  return kgetppid();
    80003a02:	ae6ff0ef          	jal	80002ce8 <kgetppid>
}
    80003a06:	60a2                	ld	ra,8(sp)
    80003a08:	6402                	ld	s0,0(sp)
    80003a0a:	0141                	addi	sp,sp,16
    80003a0c:	8082                	ret

0000000080003a0e <sys_getnumchild>:
uint64
sys_getnumchild(void){
    80003a0e:	1141                	addi	sp,sp,-16
    80003a10:	e406                	sd	ra,8(sp)
    80003a12:	e022                	sd	s0,0(sp)
    80003a14:	0800                	addi	s0,sp,16
  return kgetnumchild();
    80003a16:	b26ff0ef          	jal	80002d3c <kgetnumchild>
}
    80003a1a:	60a2                	ld	ra,8(sp)
    80003a1c:	6402                	ld	s0,0(sp)
    80003a1e:	0141                	addi	sp,sp,16
    80003a20:	8082                	ret

0000000080003a22 <sys_getsyscount>:
uint64
sys_getsyscount(void){
    80003a22:	1141                	addi	sp,sp,-16
    80003a24:	e406                	sd	ra,8(sp)
    80003a26:	e022                	sd	s0,0(sp)
    80003a28:	0800                	addi	s0,sp,16
  return kgetsyscount();
    80003a2a:	b90ff0ef          	jal	80002dba <kgetsyscount>
}
    80003a2e:	60a2                	ld	ra,8(sp)
    80003a30:	6402                	ld	s0,0(sp)
    80003a32:	0141                	addi	sp,sp,16
    80003a34:	8082                	ret

0000000080003a36 <sys_getchildsyscount>:
uint64
sys_getchildsyscount(void){
    80003a36:	1101                	addi	sp,sp,-32
    80003a38:	ec06                	sd	ra,24(sp)
    80003a3a:	e822                	sd	s0,16(sp)
    80003a3c:	1000                	addi	s0,sp,32
  int id;
  argint(0,&id);
    80003a3e:	fec40593          	addi	a1,s0,-20
    80003a42:	4501                	li	a0,0
    80003a44:	cd3ff0ef          	jal	80003716 <argint>
  return kgetchildsyscount(id);
    80003a48:	fec42503          	lw	a0,-20(s0)
    80003a4c:	b9cff0ef          	jal	80002de8 <kgetchildsyscount>


}
    80003a50:	60e2                	ld	ra,24(sp)
    80003a52:	6442                	ld	s0,16(sp)
    80003a54:	6105                	addi	sp,sp,32
    80003a56:	8082                	ret

0000000080003a58 <sys_getlevel>:
uint64
sys_getlevel(void){
    80003a58:	1141                	addi	sp,sp,-16
    80003a5a:	e406                	sd	ra,8(sp)
    80003a5c:	e022                	sd	s0,0(sp)
    80003a5e:	0800                	addi	s0,sp,16
  return kgetlevel();
    80003a60:	c16ff0ef          	jal	80002e76 <kgetlevel>

}
    80003a64:	60a2                	ld	ra,8(sp)
    80003a66:	6402                	ld	s0,0(sp)
    80003a68:	0141                	addi	sp,sp,16
    80003a6a:	8082                	ret

0000000080003a6c <sys_getmlfqinfo>:
uint64
sys_getmlfqinfo(void)
{
    80003a6c:	1101                	addi	sp,sp,-32
    80003a6e:	ec06                	sd	ra,24(sp)
    80003a70:	e822                	sd	s0,16(sp)
    80003a72:	1000                	addi	s0,sp,32
  int pid;
  uint64 info;

  argint(0, &pid);
    80003a74:	fec40593          	addi	a1,s0,-20
    80003a78:	4501                	li	a0,0
    80003a7a:	c9dff0ef          	jal	80003716 <argint>

  argaddr(1, &info);
    80003a7e:	fe040593          	addi	a1,s0,-32
    80003a82:	4505                	li	a0,1
    80003a84:	cafff0ef          	jal	80003732 <argaddr>

  return kgetmlfqinfo(pid, info);
    80003a88:	fe043583          	ld	a1,-32(s0)
    80003a8c:	fec42503          	lw	a0,-20(s0)
    80003a90:	c14ff0ef          	jal	80002ea4 <kgetmlfqinfo>
}
    80003a94:	60e2                	ld	ra,24(sp)
    80003a96:	6442                	ld	s0,16(sp)
    80003a98:	6105                	addi	sp,sp,32
    80003a9a:	8082                	ret

0000000080003a9c <sys_getvmstats>:

// sysproc.c
//PA3
uint64
sys_getvmstats(void)
{
    80003a9c:	1101                	addi	sp,sp,-32
    80003a9e:	ec06                	sd	ra,24(sp)
    80003aa0:	e822                	sd	s0,16(sp)
    80003aa2:	1000                	addi	s0,sp,32
  int pid;
  uint64 addr; // This is the user-space pointer to the struct

  // Retrieve arguments: 0 is the PID (int), 1 is the struct address (pointer)
  argint(0, &pid);
    80003aa4:	fec40593          	addi	a1,s0,-20
    80003aa8:	4501                	li	a0,0
    80003aaa:	c6dff0ef          	jal	80003716 <argint>
  argaddr(1, &addr);
    80003aae:	fe040593          	addi	a1,s0,-32
    80003ab2:	4505                	li	a0,1
    80003ab4:	c7fff0ef          	jal	80003732 <argaddr>
  

  // Call the actual logic function (which we will put in proc.c)
  return kgetvmstats(pid, addr);
    80003ab8:	fe043583          	ld	a1,-32(s0)
    80003abc:	fec42503          	lw	a0,-20(s0)
    80003ac0:	c7cff0ef          	jal	80002f3c <kgetvmstats>
}
    80003ac4:	60e2                	ld	ra,24(sp)
    80003ac6:	6442                	ld	s0,16(sp)
    80003ac8:	6105                	addi	sp,sp,32
    80003aca:	8082                	ret

0000000080003acc <sys_setdisksched>:

extern int disk_sched_policy; 

uint64 sys_setdisksched(void){
    80003acc:	1101                	addi	sp,sp,-32
    80003ace:	ec06                	sd	ra,24(sp)
    80003ad0:	e822                	sd	s0,16(sp)
    80003ad2:	1000                	addi	s0,sp,32
  int policy;
  argint(0, &policy);
    80003ad4:	fec40593          	addi	a1,s0,-20
    80003ad8:	4501                	li	a0,0
    80003ada:	c3dff0ef          	jal	80003716 <argint>
  if(policy != 0 && policy != 1) return -1;
    80003ade:	fec42783          	lw	a5,-20(s0)
    80003ae2:	0007869b          	sext.w	a3,a5
    80003ae6:	4705                	li	a4,1
    80003ae8:	557d                	li	a0,-1
    80003aea:	00d76763          	bltu	a4,a3,80003af8 <sys_setdisksched+0x2c>
  disk_sched_policy = policy;
    80003aee:	00005717          	auipc	a4,0x5
    80003af2:	f0f72323          	sw	a5,-250(a4) # 800089f4 <disk_sched_policy>
  return 0;
    80003af6:	4501                	li	a0,0
}
    80003af8:	60e2                	ld	ra,24(sp)
    80003afa:	6442                	ld	s0,16(sp)
    80003afc:	6105                	addi	sp,sp,32
    80003afe:	8082                	ret

0000000080003b00 <sys_setfaileddisk>:

uint64 sys_setfaileddisk(void){
    80003b00:	1101                	addi	sp,sp,-32
    80003b02:	ec06                	sd	ra,24(sp)
    80003b04:	e822                	sd	s0,16(sp)
    80003b06:	1000                	addi	s0,sp,32
  int diskno;
  argint(0, &diskno);
    80003b08:	fec40593          	addi	a1,s0,-20
    80003b0c:	4501                	li	a0,0
    80003b0e:	c09ff0ef          	jal	80003716 <argint>
  if(diskno < 0 || diskno >= 4) return -1;
    80003b12:	fec42783          	lw	a5,-20(s0)
    80003b16:	0007869b          	sext.w	a3,a5
    80003b1a:	470d                	li	a4,3
    80003b1c:	557d                	li	a0,-1
    80003b1e:	00d76763          	bltu	a4,a3,80003b2c <sys_setfaileddisk+0x2c>
  failed_disk = diskno;
    80003b22:	00005717          	auipc	a4,0x5
    80003b26:	e8f72b23          	sw	a5,-362(a4) # 800089b8 <failed_disk>
  return 0;
    80003b2a:	4501                	li	a0,0
}
    80003b2c:	60e2                	ld	ra,24(sp)
    80003b2e:	6442                	ld	s0,16(sp)
    80003b30:	6105                	addi	sp,sp,32
    80003b32:	8082                	ret

0000000080003b34 <sys_setraidmode>:

uint64 sys_setraidmode(void){
    80003b34:	1101                	addi	sp,sp,-32
    80003b36:	ec06                	sd	ra,24(sp)
    80003b38:	e822                	sd	s0,16(sp)
    80003b3a:	1000                	addi	s0,sp,32
  int mode;
  argint(0, &mode);
    80003b3c:	fec40593          	addi	a1,s0,-20
    80003b40:	4501                	li	a0,0
    80003b42:	bd5ff0ef          	jal	80003716 <argint>
  if(mode != 0 && mode != 1 && mode != 5) return -1;
    80003b46:	fec42783          	lw	a5,-20(s0)
    80003b4a:	0007869b          	sext.w	a3,a5
    80003b4e:	4705                	li	a4,1
    80003b50:	00d77663          	bgeu	a4,a3,80003b5c <sys_setraidmode+0x28>
    80003b54:	4715                	li	a4,5
    80003b56:	557d                	li	a0,-1
    80003b58:	00e79763          	bne	a5,a4,80003b66 <sys_setraidmode+0x32>
  raid_mode = mode;
    80003b5c:	00005717          	auipc	a4,0x5
    80003b60:	e6f72023          	sw	a5,-416(a4) # 800089bc <raid_mode>
  return 0;
    80003b64:	4501                	li	a0,0
}
    80003b66:	60e2                	ld	ra,24(sp)
    80003b68:	6442                	ld	s0,16(sp)
    80003b6a:	6105                	addi	sp,sp,32
    80003b6c:	8082                	ret

0000000080003b6e <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80003b6e:	7179                	addi	sp,sp,-48
    80003b70:	f406                	sd	ra,40(sp)
    80003b72:	f022                	sd	s0,32(sp)
    80003b74:	ec26                	sd	s1,24(sp)
    80003b76:	e84a                	sd	s2,16(sp)
    80003b78:	e44e                	sd	s3,8(sp)
    80003b7a:	e052                	sd	s4,0(sp)
    80003b7c:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80003b7e:	00005597          	auipc	a1,0x5
    80003b82:	91a58593          	addi	a1,a1,-1766 # 80008498 <etext+0x498>
    80003b86:	00416517          	auipc	a0,0x416
    80003b8a:	81250513          	addi	a0,a0,-2030 # 80419398 <bcache>
    80003b8e:	cf6fd0ef          	jal	80001084 <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80003b92:	0041e797          	auipc	a5,0x41e
    80003b96:	80678793          	addi	a5,a5,-2042 # 80421398 <bcache+0x8000>
    80003b9a:	0041e717          	auipc	a4,0x41e
    80003b9e:	c4670713          	addi	a4,a4,-954 # 804217e0 <bcache+0x8448>
    80003ba2:	4ae7b023          	sd	a4,1184(a5)
  bcache.head.next = &bcache.head;
    80003ba6:	4ae7b423          	sd	a4,1192(a5)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80003baa:	00416497          	auipc	s1,0x416
    80003bae:	80648493          	addi	s1,s1,-2042 # 804193b0 <bcache+0x18>
    b->next = bcache.head.next;
    80003bb2:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80003bb4:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80003bb6:	00005a17          	auipc	s4,0x5
    80003bba:	8eaa0a13          	addi	s4,s4,-1814 # 800084a0 <etext+0x4a0>
    b->next = bcache.head.next;
    80003bbe:	4a893783          	ld	a5,1192(s2)
    80003bc2:	f0bc                	sd	a5,96(s1)
    b->prev = &bcache.head;
    80003bc4:	0534bc23          	sd	s3,88(s1)
    initsleeplock(&b->lock, "buffer");
    80003bc8:	85d2                	mv	a1,s4
    80003bca:	02048513          	addi	a0,s1,32
    80003bce:	33e010ef          	jal	80004f0c <initsleeplock>
    bcache.head.next->prev = b;
    80003bd2:	4a893783          	ld	a5,1192(s2)
    80003bd6:	efa4                	sd	s1,88(a5)
    bcache.head.next = b;
    80003bd8:	4a993423          	sd	s1,1192(s2)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80003bdc:	46848493          	addi	s1,s1,1128
    80003be0:	fd349fe3          	bne	s1,s3,80003bbe <binit+0x50>
  }
}
    80003be4:	70a2                	ld	ra,40(sp)
    80003be6:	7402                	ld	s0,32(sp)
    80003be8:	64e2                	ld	s1,24(sp)
    80003bea:	6942                	ld	s2,16(sp)
    80003bec:	69a2                	ld	s3,8(sp)
    80003bee:	6a02                	ld	s4,0(sp)
    80003bf0:	6145                	addi	sp,sp,48
    80003bf2:	8082                	ret

0000000080003bf4 <bget>:
// Look through buffer cache for block on device dev.
// If not found, allocate a buffer.
// In either case, return locked buffer.
struct buf*
bget(uint dev, uint blockno)
{
    80003bf4:	7179                	addi	sp,sp,-48
    80003bf6:	f406                	sd	ra,40(sp)
    80003bf8:	f022                	sd	s0,32(sp)
    80003bfa:	ec26                	sd	s1,24(sp)
    80003bfc:	e84a                	sd	s2,16(sp)
    80003bfe:	e44e                	sd	s3,8(sp)
    80003c00:	1800                	addi	s0,sp,48
    80003c02:	892a                	mv	s2,a0
    80003c04:	89ae                	mv	s3,a1
  struct buf *b;

  acquire(&bcache.lock);
    80003c06:	00415517          	auipc	a0,0x415
    80003c0a:	79250513          	addi	a0,a0,1938 # 80419398 <bcache>
    80003c0e:	cf6fd0ef          	jal	80001104 <acquire>

  // Is the block already cached?
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
    80003c12:	0041e497          	auipc	s1,0x41e
    80003c16:	c2e4b483          	ld	s1,-978(s1) # 80421840 <bcache+0x84a8>
    80003c1a:	0041e797          	auipc	a5,0x41e
    80003c1e:	bc678793          	addi	a5,a5,-1082 # 804217e0 <bcache+0x8448>
    80003c22:	02f48b63          	beq	s1,a5,80003c58 <bget+0x64>
    80003c26:	873e                	mv	a4,a5
    80003c28:	a021                	j	80003c30 <bget+0x3c>
    80003c2a:	70a4                	ld	s1,96(s1)
    80003c2c:	02e48663          	beq	s1,a4,80003c58 <bget+0x64>
    if(b->dev == dev && b->blockno == blockno){
    80003c30:	4c9c                	lw	a5,24(s1)
    80003c32:	ff279ce3          	bne	a5,s2,80003c2a <bget+0x36>
    80003c36:	4cdc                	lw	a5,28(s1)
    80003c38:	ff3799e3          	bne	a5,s3,80003c2a <bget+0x36>
      b->refcnt++;
    80003c3c:	48bc                	lw	a5,80(s1)
    80003c3e:	2785                	addiw	a5,a5,1
    80003c40:	c8bc                	sw	a5,80(s1)
      release(&bcache.lock);
    80003c42:	00415517          	auipc	a0,0x415
    80003c46:	75650513          	addi	a0,a0,1878 # 80419398 <bcache>
    80003c4a:	d52fd0ef          	jal	8000119c <release>
      acquiresleep(&b->lock);
    80003c4e:	02048513          	addi	a0,s1,32
    80003c52:	2f0010ef          	jal	80004f42 <acquiresleep>
      return b;
    80003c56:	a889                	j	80003ca8 <bget+0xb4>
    }
  }

  // Not cached.
  // Recycle the least recently used (LRU) unused buffer.
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80003c58:	0041e497          	auipc	s1,0x41e
    80003c5c:	be04b483          	ld	s1,-1056(s1) # 80421838 <bcache+0x84a0>
    80003c60:	0041e797          	auipc	a5,0x41e
    80003c64:	b8078793          	addi	a5,a5,-1152 # 804217e0 <bcache+0x8448>
    80003c68:	00f48863          	beq	s1,a5,80003c78 <bget+0x84>
    80003c6c:	873e                	mv	a4,a5
    if(b->refcnt == 0) {
    80003c6e:	48bc                	lw	a5,80(s1)
    80003c70:	cb91                	beqz	a5,80003c84 <bget+0x90>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80003c72:	6ca4                	ld	s1,88(s1)
    80003c74:	fee49de3          	bne	s1,a4,80003c6e <bget+0x7a>
      release(&bcache.lock);
      acquiresleep(&b->lock);
      return b;
    }
  }
  panic("bget: no buffers");
    80003c78:	00005517          	auipc	a0,0x5
    80003c7c:	83050513          	addi	a0,a0,-2000 # 800084a8 <etext+0x4a8>
    80003c80:	b61fc0ef          	jal	800007e0 <panic>
      b->dev = dev;
    80003c84:	0124ac23          	sw	s2,24(s1)
      b->blockno = blockno;
    80003c88:	0134ae23          	sw	s3,28(s1)
      b->valid = 0;
    80003c8c:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80003c90:	4785                	li	a5,1
    80003c92:	c8bc                	sw	a5,80(s1)
      release(&bcache.lock);
    80003c94:	00415517          	auipc	a0,0x415
    80003c98:	70450513          	addi	a0,a0,1796 # 80419398 <bcache>
    80003c9c:	d00fd0ef          	jal	8000119c <release>
      acquiresleep(&b->lock);
    80003ca0:	02048513          	addi	a0,s1,32
    80003ca4:	29e010ef          	jal	80004f42 <acquiresleep>
}
    80003ca8:	8526                	mv	a0,s1
    80003caa:	70a2                	ld	ra,40(sp)
    80003cac:	7402                	ld	s0,32(sp)
    80003cae:	64e2                	ld	s1,24(sp)
    80003cb0:	6942                	ld	s2,16(sp)
    80003cb2:	69a2                	ld	s3,8(sp)
    80003cb4:	6145                	addi	sp,sp,48
    80003cb6:	8082                	ret

0000000080003cb8 <bread>:

// Return a locked buf with the contents of the indicated block.
struct buf*
bread(uint dev, uint blockno)
{
    80003cb8:	1101                	addi	sp,sp,-32
    80003cba:	ec06                	sd	ra,24(sp)
    80003cbc:	e822                	sd	s0,16(sp)
    80003cbe:	e426                	sd	s1,8(sp)
    80003cc0:	1000                	addi	s0,sp,32
  struct buf *b;

  b = bget(dev, blockno);
    80003cc2:	f33ff0ef          	jal	80003bf4 <bget>
    80003cc6:	84aa                	mv	s1,a0
  if(!b->valid) {
    80003cc8:	411c                	lw	a5,0(a0)
    80003cca:	c799                	beqz	a5,80003cd8 <bread+0x20>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    80003ccc:	8526                	mv	a0,s1
    80003cce:	60e2                	ld	ra,24(sp)
    80003cd0:	6442                	ld	s0,16(sp)
    80003cd2:	64a2                	ld	s1,8(sp)
    80003cd4:	6105                	addi	sp,sp,32
    80003cd6:	8082                	ret
    virtio_disk_rw(b, 0);
    80003cd8:	4581                	li	a1,0
    80003cda:	5db020ef          	jal	80006ab4 <virtio_disk_rw>
    b->valid = 1;
    80003cde:	4785                	li	a5,1
    80003ce0:	c09c                	sw	a5,0(s1)
  return b;
    80003ce2:	b7ed                	j	80003ccc <bread+0x14>

0000000080003ce4 <bwrite>:

// Write b's contents to disk.  Must be locked.
void
bwrite(struct buf *b)
{
    80003ce4:	1101                	addi	sp,sp,-32
    80003ce6:	ec06                	sd	ra,24(sp)
    80003ce8:	e822                	sd	s0,16(sp)
    80003cea:	e426                	sd	s1,8(sp)
    80003cec:	1000                	addi	s0,sp,32
    80003cee:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80003cf0:	02050513          	addi	a0,a0,32
    80003cf4:	2cc010ef          	jal	80004fc0 <holdingsleep>
    80003cf8:	c911                	beqz	a0,80003d0c <bwrite+0x28>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80003cfa:	4585                	li	a1,1
    80003cfc:	8526                	mv	a0,s1
    80003cfe:	5b7020ef          	jal	80006ab4 <virtio_disk_rw>
}
    80003d02:	60e2                	ld	ra,24(sp)
    80003d04:	6442                	ld	s0,16(sp)
    80003d06:	64a2                	ld	s1,8(sp)
    80003d08:	6105                	addi	sp,sp,32
    80003d0a:	8082                	ret
    panic("bwrite");
    80003d0c:	00004517          	auipc	a0,0x4
    80003d10:	7b450513          	addi	a0,a0,1972 # 800084c0 <etext+0x4c0>
    80003d14:	acdfc0ef          	jal	800007e0 <panic>

0000000080003d18 <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    80003d18:	1101                	addi	sp,sp,-32
    80003d1a:	ec06                	sd	ra,24(sp)
    80003d1c:	e822                	sd	s0,16(sp)
    80003d1e:	e426                	sd	s1,8(sp)
    80003d20:	e04a                	sd	s2,0(sp)
    80003d22:	1000                	addi	s0,sp,32
    80003d24:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80003d26:	02050913          	addi	s2,a0,32
    80003d2a:	854a                	mv	a0,s2
    80003d2c:	294010ef          	jal	80004fc0 <holdingsleep>
    80003d30:	c135                	beqz	a0,80003d94 <brelse+0x7c>
    panic("brelse");

  releasesleep(&b->lock);
    80003d32:	854a                	mv	a0,s2
    80003d34:	254010ef          	jal	80004f88 <releasesleep>

  acquire(&bcache.lock);
    80003d38:	00415517          	auipc	a0,0x415
    80003d3c:	66050513          	addi	a0,a0,1632 # 80419398 <bcache>
    80003d40:	bc4fd0ef          	jal	80001104 <acquire>
  b->refcnt--;
    80003d44:	48bc                	lw	a5,80(s1)
    80003d46:	37fd                	addiw	a5,a5,-1
    80003d48:	0007871b          	sext.w	a4,a5
    80003d4c:	c8bc                	sw	a5,80(s1)
  if (b->refcnt == 0) {
    80003d4e:	e71d                	bnez	a4,80003d7c <brelse+0x64>
    // no one is waiting for it.
    b->next->prev = b->prev;
    80003d50:	70b8                	ld	a4,96(s1)
    80003d52:	6cbc                	ld	a5,88(s1)
    80003d54:	ef3c                	sd	a5,88(a4)
    b->prev->next = b->next;
    80003d56:	70b8                	ld	a4,96(s1)
    80003d58:	f3b8                	sd	a4,96(a5)
    b->next = bcache.head.next;
    80003d5a:	0041d797          	auipc	a5,0x41d
    80003d5e:	63e78793          	addi	a5,a5,1598 # 80421398 <bcache+0x8000>
    80003d62:	4a87b703          	ld	a4,1192(a5)
    80003d66:	f0b8                	sd	a4,96(s1)
    b->prev = &bcache.head;
    80003d68:	0041e717          	auipc	a4,0x41e
    80003d6c:	a7870713          	addi	a4,a4,-1416 # 804217e0 <bcache+0x8448>
    80003d70:	ecb8                	sd	a4,88(s1)
    bcache.head.next->prev = b;
    80003d72:	4a87b703          	ld	a4,1192(a5)
    80003d76:	ef24                	sd	s1,88(a4)
    bcache.head.next = b;
    80003d78:	4a97b423          	sd	s1,1192(a5)
  }
  
  release(&bcache.lock);
    80003d7c:	00415517          	auipc	a0,0x415
    80003d80:	61c50513          	addi	a0,a0,1564 # 80419398 <bcache>
    80003d84:	c18fd0ef          	jal	8000119c <release>
}
    80003d88:	60e2                	ld	ra,24(sp)
    80003d8a:	6442                	ld	s0,16(sp)
    80003d8c:	64a2                	ld	s1,8(sp)
    80003d8e:	6902                	ld	s2,0(sp)
    80003d90:	6105                	addi	sp,sp,32
    80003d92:	8082                	ret
    panic("brelse");
    80003d94:	00004517          	auipc	a0,0x4
    80003d98:	73450513          	addi	a0,a0,1844 # 800084c8 <etext+0x4c8>
    80003d9c:	a45fc0ef          	jal	800007e0 <panic>

0000000080003da0 <bpin>:

void
bpin(struct buf *b) {
    80003da0:	1101                	addi	sp,sp,-32
    80003da2:	ec06                	sd	ra,24(sp)
    80003da4:	e822                	sd	s0,16(sp)
    80003da6:	e426                	sd	s1,8(sp)
    80003da8:	1000                	addi	s0,sp,32
    80003daa:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80003dac:	00415517          	auipc	a0,0x415
    80003db0:	5ec50513          	addi	a0,a0,1516 # 80419398 <bcache>
    80003db4:	b50fd0ef          	jal	80001104 <acquire>
  b->refcnt++;
    80003db8:	48bc                	lw	a5,80(s1)
    80003dba:	2785                	addiw	a5,a5,1
    80003dbc:	c8bc                	sw	a5,80(s1)
  release(&bcache.lock);
    80003dbe:	00415517          	auipc	a0,0x415
    80003dc2:	5da50513          	addi	a0,a0,1498 # 80419398 <bcache>
    80003dc6:	bd6fd0ef          	jal	8000119c <release>
}
    80003dca:	60e2                	ld	ra,24(sp)
    80003dcc:	6442                	ld	s0,16(sp)
    80003dce:	64a2                	ld	s1,8(sp)
    80003dd0:	6105                	addi	sp,sp,32
    80003dd2:	8082                	ret

0000000080003dd4 <bunpin>:

void
bunpin(struct buf *b) {
    80003dd4:	1101                	addi	sp,sp,-32
    80003dd6:	ec06                	sd	ra,24(sp)
    80003dd8:	e822                	sd	s0,16(sp)
    80003dda:	e426                	sd	s1,8(sp)
    80003ddc:	1000                	addi	s0,sp,32
    80003dde:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80003de0:	00415517          	auipc	a0,0x415
    80003de4:	5b850513          	addi	a0,a0,1464 # 80419398 <bcache>
    80003de8:	b1cfd0ef          	jal	80001104 <acquire>
  b->refcnt--;
    80003dec:	48bc                	lw	a5,80(s1)
    80003dee:	37fd                	addiw	a5,a5,-1
    80003df0:	c8bc                	sw	a5,80(s1)
  release(&bcache.lock);
    80003df2:	00415517          	auipc	a0,0x415
    80003df6:	5a650513          	addi	a0,a0,1446 # 80419398 <bcache>
    80003dfa:	ba2fd0ef          	jal	8000119c <release>
}
    80003dfe:	60e2                	ld	ra,24(sp)
    80003e00:	6442                	ld	s0,16(sp)
    80003e02:	64a2                	ld	s1,8(sp)
    80003e04:	6105                	addi	sp,sp,32
    80003e06:	8082                	ret

0000000080003e08 <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    80003e08:	1101                	addi	sp,sp,-32
    80003e0a:	ec06                	sd	ra,24(sp)
    80003e0c:	e822                	sd	s0,16(sp)
    80003e0e:	e426                	sd	s1,8(sp)
    80003e10:	e04a                	sd	s2,0(sp)
    80003e12:	1000                	addi	s0,sp,32
    80003e14:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80003e16:	00d5d59b          	srliw	a1,a1,0xd
    80003e1a:	0041e797          	auipc	a5,0x41e
    80003e1e:	e4a7a783          	lw	a5,-438(a5) # 80421c64 <sb+0x1c>
    80003e22:	9dbd                	addw	a1,a1,a5
    80003e24:	e95ff0ef          	jal	80003cb8 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    80003e28:	0074f713          	andi	a4,s1,7
    80003e2c:	4785                	li	a5,1
    80003e2e:	00e797bb          	sllw	a5,a5,a4
  if((bp->data[bi/8] & m) == 0)
    80003e32:	14ce                	slli	s1,s1,0x33
    80003e34:	90d9                	srli	s1,s1,0x36
    80003e36:	00950733          	add	a4,a0,s1
    80003e3a:	06874703          	lbu	a4,104(a4)
    80003e3e:	00e7f6b3          	and	a3,a5,a4
    80003e42:	c29d                	beqz	a3,80003e68 <bfree+0x60>
    80003e44:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi/8] &= ~m;
    80003e46:	94aa                	add	s1,s1,a0
    80003e48:	fff7c793          	not	a5,a5
    80003e4c:	8f7d                	and	a4,a4,a5
    80003e4e:	06e48423          	sb	a4,104(s1)
  log_write(bp);
    80003e52:	7f9000ef          	jal	80004e4a <log_write>
  brelse(bp);
    80003e56:	854a                	mv	a0,s2
    80003e58:	ec1ff0ef          	jal	80003d18 <brelse>
}
    80003e5c:	60e2                	ld	ra,24(sp)
    80003e5e:	6442                	ld	s0,16(sp)
    80003e60:	64a2                	ld	s1,8(sp)
    80003e62:	6902                	ld	s2,0(sp)
    80003e64:	6105                	addi	sp,sp,32
    80003e66:	8082                	ret
    panic("freeing free block");
    80003e68:	00004517          	auipc	a0,0x4
    80003e6c:	66850513          	addi	a0,a0,1640 # 800084d0 <etext+0x4d0>
    80003e70:	971fc0ef          	jal	800007e0 <panic>

0000000080003e74 <balloc>:
{
    80003e74:	711d                	addi	sp,sp,-96
    80003e76:	ec86                	sd	ra,88(sp)
    80003e78:	e8a2                	sd	s0,80(sp)
    80003e7a:	e4a6                	sd	s1,72(sp)
    80003e7c:	1080                	addi	s0,sp,96
  for(b = 0; b < sb.size; b += BPB){
    80003e7e:	0041e797          	auipc	a5,0x41e
    80003e82:	dce7a783          	lw	a5,-562(a5) # 80421c4c <sb+0x4>
    80003e86:	0e078f63          	beqz	a5,80003f84 <balloc+0x110>
    80003e8a:	e0ca                	sd	s2,64(sp)
    80003e8c:	fc4e                	sd	s3,56(sp)
    80003e8e:	f852                	sd	s4,48(sp)
    80003e90:	f456                	sd	s5,40(sp)
    80003e92:	f05a                	sd	s6,32(sp)
    80003e94:	ec5e                	sd	s7,24(sp)
    80003e96:	e862                	sd	s8,16(sp)
    80003e98:	e466                	sd	s9,8(sp)
    80003e9a:	8baa                	mv	s7,a0
    80003e9c:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    80003e9e:	0041eb17          	auipc	s6,0x41e
    80003ea2:	daab0b13          	addi	s6,s6,-598 # 80421c48 <sb>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80003ea6:	4c01                	li	s8,0
      m = 1 << (bi % 8);
    80003ea8:	4985                	li	s3,1
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80003eaa:	6a09                	lui	s4,0x2
  for(b = 0; b < sb.size; b += BPB){
    80003eac:	6c89                	lui	s9,0x2
    80003eae:	a0b5                	j	80003f1a <balloc+0xa6>
        bp->data[bi/8] |= m;  // Mark block in use.
    80003eb0:	97ca                	add	a5,a5,s2
    80003eb2:	8e55                	or	a2,a2,a3
    80003eb4:	06c78423          	sb	a2,104(a5)
        log_write(bp);
    80003eb8:	854a                	mv	a0,s2
    80003eba:	791000ef          	jal	80004e4a <log_write>
        brelse(bp);
    80003ebe:	854a                	mv	a0,s2
    80003ec0:	e59ff0ef          	jal	80003d18 <brelse>
  bp = bread(dev, bno);
    80003ec4:	85a6                	mv	a1,s1
    80003ec6:	855e                	mv	a0,s7
    80003ec8:	df1ff0ef          	jal	80003cb8 <bread>
    80003ecc:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    80003ece:	40000613          	li	a2,1024
    80003ed2:	4581                	li	a1,0
    80003ed4:	06850513          	addi	a0,a0,104
    80003ed8:	b00fd0ef          	jal	800011d8 <memset>
  log_write(bp);
    80003edc:	854a                	mv	a0,s2
    80003ede:	76d000ef          	jal	80004e4a <log_write>
  brelse(bp);
    80003ee2:	854a                	mv	a0,s2
    80003ee4:	e35ff0ef          	jal	80003d18 <brelse>
}
    80003ee8:	6906                	ld	s2,64(sp)
    80003eea:	79e2                	ld	s3,56(sp)
    80003eec:	7a42                	ld	s4,48(sp)
    80003eee:	7aa2                	ld	s5,40(sp)
    80003ef0:	7b02                	ld	s6,32(sp)
    80003ef2:	6be2                	ld	s7,24(sp)
    80003ef4:	6c42                	ld	s8,16(sp)
    80003ef6:	6ca2                	ld	s9,8(sp)
}
    80003ef8:	8526                	mv	a0,s1
    80003efa:	60e6                	ld	ra,88(sp)
    80003efc:	6446                	ld	s0,80(sp)
    80003efe:	64a6                	ld	s1,72(sp)
    80003f00:	6125                	addi	sp,sp,96
    80003f02:	8082                	ret
    brelse(bp);
    80003f04:	854a                	mv	a0,s2
    80003f06:	e13ff0ef          	jal	80003d18 <brelse>
  for(b = 0; b < sb.size; b += BPB){
    80003f0a:	015c87bb          	addw	a5,s9,s5
    80003f0e:	00078a9b          	sext.w	s5,a5
    80003f12:	004b2703          	lw	a4,4(s6)
    80003f16:	04eaff63          	bgeu	s5,a4,80003f74 <balloc+0x100>
    bp = bread(dev, BBLOCK(b, sb));
    80003f1a:	41fad79b          	sraiw	a5,s5,0x1f
    80003f1e:	0137d79b          	srliw	a5,a5,0x13
    80003f22:	015787bb          	addw	a5,a5,s5
    80003f26:	40d7d79b          	sraiw	a5,a5,0xd
    80003f2a:	01cb2583          	lw	a1,28(s6)
    80003f2e:	9dbd                	addw	a1,a1,a5
    80003f30:	855e                	mv	a0,s7
    80003f32:	d87ff0ef          	jal	80003cb8 <bread>
    80003f36:	892a                	mv	s2,a0
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80003f38:	004b2503          	lw	a0,4(s6)
    80003f3c:	000a849b          	sext.w	s1,s5
    80003f40:	8762                	mv	a4,s8
    80003f42:	fca4f1e3          	bgeu	s1,a0,80003f04 <balloc+0x90>
      m = 1 << (bi % 8);
    80003f46:	00777693          	andi	a3,a4,7
    80003f4a:	00d996bb          	sllw	a3,s3,a3
      if((bp->data[bi/8] & m) == 0){  // Is block free?
    80003f4e:	41f7579b          	sraiw	a5,a4,0x1f
    80003f52:	01d7d79b          	srliw	a5,a5,0x1d
    80003f56:	9fb9                	addw	a5,a5,a4
    80003f58:	4037d79b          	sraiw	a5,a5,0x3
    80003f5c:	00f90633          	add	a2,s2,a5
    80003f60:	06864603          	lbu	a2,104(a2)
    80003f64:	00c6f5b3          	and	a1,a3,a2
    80003f68:	d5a1                	beqz	a1,80003eb0 <balloc+0x3c>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80003f6a:	2705                	addiw	a4,a4,1
    80003f6c:	2485                	addiw	s1,s1,1
    80003f6e:	fd471ae3          	bne	a4,s4,80003f42 <balloc+0xce>
    80003f72:	bf49                	j	80003f04 <balloc+0x90>
    80003f74:	6906                	ld	s2,64(sp)
    80003f76:	79e2                	ld	s3,56(sp)
    80003f78:	7a42                	ld	s4,48(sp)
    80003f7a:	7aa2                	ld	s5,40(sp)
    80003f7c:	7b02                	ld	s6,32(sp)
    80003f7e:	6be2                	ld	s7,24(sp)
    80003f80:	6c42                	ld	s8,16(sp)
    80003f82:	6ca2                	ld	s9,8(sp)
  printf("balloc: out of blocks\n");
    80003f84:	00004517          	auipc	a0,0x4
    80003f88:	56450513          	addi	a0,a0,1380 # 800084e8 <etext+0x4e8>
    80003f8c:	d6efc0ef          	jal	800004fa <printf>
  return 0;
    80003f90:	4481                	li	s1,0
    80003f92:	b79d                	j	80003ef8 <balloc+0x84>

0000000080003f94 <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    80003f94:	7179                	addi	sp,sp,-48
    80003f96:	f406                	sd	ra,40(sp)
    80003f98:	f022                	sd	s0,32(sp)
    80003f9a:	ec26                	sd	s1,24(sp)
    80003f9c:	e84a                	sd	s2,16(sp)
    80003f9e:	e44e                	sd	s3,8(sp)
    80003fa0:	1800                	addi	s0,sp,48
    80003fa2:	89aa                	mv	s3,a0
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
    80003fa4:	47ad                	li	a5,11
    80003fa6:	02b7e663          	bltu	a5,a1,80003fd2 <bmap+0x3e>
    if((addr = ip->addrs[bn]) == 0){
    80003faa:	02059793          	slli	a5,a1,0x20
    80003fae:	01e7d593          	srli	a1,a5,0x1e
    80003fb2:	00b504b3          	add	s1,a0,a1
    80003fb6:	0504a903          	lw	s2,80(s1)
    80003fba:	06091a63          	bnez	s2,8000402e <bmap+0x9a>
      addr = balloc(ip->dev);
    80003fbe:	4108                	lw	a0,0(a0)
    80003fc0:	eb5ff0ef          	jal	80003e74 <balloc>
    80003fc4:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    80003fc8:	06090363          	beqz	s2,8000402e <bmap+0x9a>
        return 0;
      ip->addrs[bn] = addr;
    80003fcc:	0524a823          	sw	s2,80(s1)
    80003fd0:	a8b9                	j	8000402e <bmap+0x9a>
    }
    return addr;
  }
  bn -= NDIRECT;
    80003fd2:	ff45849b          	addiw	s1,a1,-12
    80003fd6:	0004871b          	sext.w	a4,s1

  if(bn < NINDIRECT){
    80003fda:	0ff00793          	li	a5,255
    80003fde:	06e7ee63          	bltu	a5,a4,8000405a <bmap+0xc6>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0){
    80003fe2:	08052903          	lw	s2,128(a0)
    80003fe6:	00091d63          	bnez	s2,80004000 <bmap+0x6c>
      addr = balloc(ip->dev);
    80003fea:	4108                	lw	a0,0(a0)
    80003fec:	e89ff0ef          	jal	80003e74 <balloc>
    80003ff0:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    80003ff4:	02090d63          	beqz	s2,8000402e <bmap+0x9a>
    80003ff8:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    80003ffa:	0929a023          	sw	s2,128(s3)
    80003ffe:	a011                	j	80004002 <bmap+0x6e>
    80004000:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    80004002:	85ca                	mv	a1,s2
    80004004:	0009a503          	lw	a0,0(s3)
    80004008:	cb1ff0ef          	jal	80003cb8 <bread>
    8000400c:	8a2a                	mv	s4,a0
    a = (uint*)bp->data;
    8000400e:	06850793          	addi	a5,a0,104
    if((addr = a[bn]) == 0){
    80004012:	02049713          	slli	a4,s1,0x20
    80004016:	01e75593          	srli	a1,a4,0x1e
    8000401a:	00b784b3          	add	s1,a5,a1
    8000401e:	0004a903          	lw	s2,0(s1)
    80004022:	00090e63          	beqz	s2,8000403e <bmap+0xaa>
      if(addr){
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    80004026:	8552                	mv	a0,s4
    80004028:	cf1ff0ef          	jal	80003d18 <brelse>
    return addr;
    8000402c:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    8000402e:	854a                	mv	a0,s2
    80004030:	70a2                	ld	ra,40(sp)
    80004032:	7402                	ld	s0,32(sp)
    80004034:	64e2                	ld	s1,24(sp)
    80004036:	6942                	ld	s2,16(sp)
    80004038:	69a2                	ld	s3,8(sp)
    8000403a:	6145                	addi	sp,sp,48
    8000403c:	8082                	ret
      addr = balloc(ip->dev);
    8000403e:	0009a503          	lw	a0,0(s3)
    80004042:	e33ff0ef          	jal	80003e74 <balloc>
    80004046:	0005091b          	sext.w	s2,a0
      if(addr){
    8000404a:	fc090ee3          	beqz	s2,80004026 <bmap+0x92>
        a[bn] = addr;
    8000404e:	0124a023          	sw	s2,0(s1)
        log_write(bp);
    80004052:	8552                	mv	a0,s4
    80004054:	5f7000ef          	jal	80004e4a <log_write>
    80004058:	b7f9                	j	80004026 <bmap+0x92>
    8000405a:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    8000405c:	00004517          	auipc	a0,0x4
    80004060:	4a450513          	addi	a0,a0,1188 # 80008500 <etext+0x500>
    80004064:	f7cfc0ef          	jal	800007e0 <panic>

0000000080004068 <iget>:
{
    80004068:	7179                	addi	sp,sp,-48
    8000406a:	f406                	sd	ra,40(sp)
    8000406c:	f022                	sd	s0,32(sp)
    8000406e:	ec26                	sd	s1,24(sp)
    80004070:	e84a                	sd	s2,16(sp)
    80004072:	e44e                	sd	s3,8(sp)
    80004074:	e052                	sd	s4,0(sp)
    80004076:	1800                	addi	s0,sp,48
    80004078:	89aa                	mv	s3,a0
    8000407a:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    8000407c:	0041e517          	auipc	a0,0x41e
    80004080:	bec50513          	addi	a0,a0,-1044 # 80421c68 <itable>
    80004084:	880fd0ef          	jal	80001104 <acquire>
  empty = 0;
    80004088:	4901                	li	s2,0
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    8000408a:	0041e497          	auipc	s1,0x41e
    8000408e:	bf648493          	addi	s1,s1,-1034 # 80421c80 <itable+0x18>
    80004092:	0041f697          	auipc	a3,0x41f
    80004096:	67e68693          	addi	a3,a3,1662 # 80423710 <log>
    8000409a:	a039                	j	800040a8 <iget+0x40>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    8000409c:	02090963          	beqz	s2,800040ce <iget+0x66>
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    800040a0:	08848493          	addi	s1,s1,136
    800040a4:	02d48863          	beq	s1,a3,800040d4 <iget+0x6c>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
    800040a8:	449c                	lw	a5,8(s1)
    800040aa:	fef059e3          	blez	a5,8000409c <iget+0x34>
    800040ae:	4098                	lw	a4,0(s1)
    800040b0:	ff3716e3          	bne	a4,s3,8000409c <iget+0x34>
    800040b4:	40d8                	lw	a4,4(s1)
    800040b6:	ff4713e3          	bne	a4,s4,8000409c <iget+0x34>
      ip->ref++;
    800040ba:	2785                	addiw	a5,a5,1
    800040bc:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    800040be:	0041e517          	auipc	a0,0x41e
    800040c2:	baa50513          	addi	a0,a0,-1110 # 80421c68 <itable>
    800040c6:	8d6fd0ef          	jal	8000119c <release>
      return ip;
    800040ca:	8926                	mv	s2,s1
    800040cc:	a02d                	j	800040f6 <iget+0x8e>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    800040ce:	fbe9                	bnez	a5,800040a0 <iget+0x38>
      empty = ip;
    800040d0:	8926                	mv	s2,s1
    800040d2:	b7f9                	j	800040a0 <iget+0x38>
  if(empty == 0)
    800040d4:	02090a63          	beqz	s2,80004108 <iget+0xa0>
  ip->dev = dev;
    800040d8:	01392023          	sw	s3,0(s2)
  ip->inum = inum;
    800040dc:	01492223          	sw	s4,4(s2)
  ip->ref = 1;
    800040e0:	4785                	li	a5,1
    800040e2:	00f92423          	sw	a5,8(s2)
  ip->valid = 0;
    800040e6:	04092023          	sw	zero,64(s2)
  release(&itable.lock);
    800040ea:	0041e517          	auipc	a0,0x41e
    800040ee:	b7e50513          	addi	a0,a0,-1154 # 80421c68 <itable>
    800040f2:	8aafd0ef          	jal	8000119c <release>
}
    800040f6:	854a                	mv	a0,s2
    800040f8:	70a2                	ld	ra,40(sp)
    800040fa:	7402                	ld	s0,32(sp)
    800040fc:	64e2                	ld	s1,24(sp)
    800040fe:	6942                	ld	s2,16(sp)
    80004100:	69a2                	ld	s3,8(sp)
    80004102:	6a02                	ld	s4,0(sp)
    80004104:	6145                	addi	sp,sp,48
    80004106:	8082                	ret
    panic("iget: no inodes");
    80004108:	00004517          	auipc	a0,0x4
    8000410c:	41050513          	addi	a0,a0,1040 # 80008518 <etext+0x518>
    80004110:	ed0fc0ef          	jal	800007e0 <panic>

0000000080004114 <iinit>:
{
    80004114:	7179                	addi	sp,sp,-48
    80004116:	f406                	sd	ra,40(sp)
    80004118:	f022                	sd	s0,32(sp)
    8000411a:	ec26                	sd	s1,24(sp)
    8000411c:	e84a                	sd	s2,16(sp)
    8000411e:	e44e                	sd	s3,8(sp)
    80004120:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    80004122:	00004597          	auipc	a1,0x4
    80004126:	40658593          	addi	a1,a1,1030 # 80008528 <etext+0x528>
    8000412a:	0041e517          	auipc	a0,0x41e
    8000412e:	b3e50513          	addi	a0,a0,-1218 # 80421c68 <itable>
    80004132:	f53fc0ef          	jal	80001084 <initlock>
  for(i = 0; i < NINODE; i++) {
    80004136:	0041e497          	auipc	s1,0x41e
    8000413a:	b5a48493          	addi	s1,s1,-1190 # 80421c90 <itable+0x28>
    8000413e:	0041f997          	auipc	s3,0x41f
    80004142:	5e298993          	addi	s3,s3,1506 # 80423720 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    80004146:	00004917          	auipc	s2,0x4
    8000414a:	3ea90913          	addi	s2,s2,1002 # 80008530 <etext+0x530>
    8000414e:	85ca                	mv	a1,s2
    80004150:	8526                	mv	a0,s1
    80004152:	5bb000ef          	jal	80004f0c <initsleeplock>
  for(i = 0; i < NINODE; i++) {
    80004156:	08848493          	addi	s1,s1,136
    8000415a:	ff349ae3          	bne	s1,s3,8000414e <iinit+0x3a>
}
    8000415e:	70a2                	ld	ra,40(sp)
    80004160:	7402                	ld	s0,32(sp)
    80004162:	64e2                	ld	s1,24(sp)
    80004164:	6942                	ld	s2,16(sp)
    80004166:	69a2                	ld	s3,8(sp)
    80004168:	6145                	addi	sp,sp,48
    8000416a:	8082                	ret

000000008000416c <ialloc>:
{
    8000416c:	7139                	addi	sp,sp,-64
    8000416e:	fc06                	sd	ra,56(sp)
    80004170:	f822                	sd	s0,48(sp)
    80004172:	0080                	addi	s0,sp,64
  for(inum = 1; inum < sb.ninodes; inum++){
    80004174:	0041e717          	auipc	a4,0x41e
    80004178:	ae072703          	lw	a4,-1312(a4) # 80421c54 <sb+0xc>
    8000417c:	4785                	li	a5,1
    8000417e:	06e7f063          	bgeu	a5,a4,800041de <ialloc+0x72>
    80004182:	f426                	sd	s1,40(sp)
    80004184:	f04a                	sd	s2,32(sp)
    80004186:	ec4e                	sd	s3,24(sp)
    80004188:	e852                	sd	s4,16(sp)
    8000418a:	e456                	sd	s5,8(sp)
    8000418c:	e05a                	sd	s6,0(sp)
    8000418e:	8aaa                	mv	s5,a0
    80004190:	8b2e                	mv	s6,a1
    80004192:	4905                	li	s2,1
    bp = bread(dev, IBLOCK(inum, sb));
    80004194:	0041ea17          	auipc	s4,0x41e
    80004198:	ab4a0a13          	addi	s4,s4,-1356 # 80421c48 <sb>
    8000419c:	00495593          	srli	a1,s2,0x4
    800041a0:	018a2783          	lw	a5,24(s4)
    800041a4:	9dbd                	addw	a1,a1,a5
    800041a6:	8556                	mv	a0,s5
    800041a8:	b11ff0ef          	jal	80003cb8 <bread>
    800041ac:	84aa                	mv	s1,a0
    dip = (struct dinode*)bp->data + inum%IPB;
    800041ae:	06850993          	addi	s3,a0,104
    800041b2:	00f97793          	andi	a5,s2,15
    800041b6:	079a                	slli	a5,a5,0x6
    800041b8:	99be                	add	s3,s3,a5
    if(dip->type == 0){  // a free inode
    800041ba:	00099783          	lh	a5,0(s3)
    800041be:	cb9d                	beqz	a5,800041f4 <ialloc+0x88>
    brelse(bp);
    800041c0:	b59ff0ef          	jal	80003d18 <brelse>
  for(inum = 1; inum < sb.ninodes; inum++){
    800041c4:	0905                	addi	s2,s2,1
    800041c6:	00ca2703          	lw	a4,12(s4)
    800041ca:	0009079b          	sext.w	a5,s2
    800041ce:	fce7e7e3          	bltu	a5,a4,8000419c <ialloc+0x30>
    800041d2:	74a2                	ld	s1,40(sp)
    800041d4:	7902                	ld	s2,32(sp)
    800041d6:	69e2                	ld	s3,24(sp)
    800041d8:	6a42                	ld	s4,16(sp)
    800041da:	6aa2                	ld	s5,8(sp)
    800041dc:	6b02                	ld	s6,0(sp)
  printf("ialloc: no inodes\n");
    800041de:	00004517          	auipc	a0,0x4
    800041e2:	35a50513          	addi	a0,a0,858 # 80008538 <etext+0x538>
    800041e6:	b14fc0ef          	jal	800004fa <printf>
  return 0;
    800041ea:	4501                	li	a0,0
}
    800041ec:	70e2                	ld	ra,56(sp)
    800041ee:	7442                	ld	s0,48(sp)
    800041f0:	6121                	addi	sp,sp,64
    800041f2:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    800041f4:	04000613          	li	a2,64
    800041f8:	4581                	li	a1,0
    800041fa:	854e                	mv	a0,s3
    800041fc:	fddfc0ef          	jal	800011d8 <memset>
      dip->type = type;
    80004200:	01699023          	sh	s6,0(s3)
      log_write(bp);   // mark it allocated on the disk
    80004204:	8526                	mv	a0,s1
    80004206:	445000ef          	jal	80004e4a <log_write>
      brelse(bp);
    8000420a:	8526                	mv	a0,s1
    8000420c:	b0dff0ef          	jal	80003d18 <brelse>
      return iget(dev, inum);
    80004210:	0009059b          	sext.w	a1,s2
    80004214:	8556                	mv	a0,s5
    80004216:	e53ff0ef          	jal	80004068 <iget>
    8000421a:	74a2                	ld	s1,40(sp)
    8000421c:	7902                	ld	s2,32(sp)
    8000421e:	69e2                	ld	s3,24(sp)
    80004220:	6a42                	ld	s4,16(sp)
    80004222:	6aa2                	ld	s5,8(sp)
    80004224:	6b02                	ld	s6,0(sp)
    80004226:	b7d9                	j	800041ec <ialloc+0x80>

0000000080004228 <iupdate>:
{
    80004228:	1101                	addi	sp,sp,-32
    8000422a:	ec06                	sd	ra,24(sp)
    8000422c:	e822                	sd	s0,16(sp)
    8000422e:	e426                	sd	s1,8(sp)
    80004230:	e04a                	sd	s2,0(sp)
    80004232:	1000                	addi	s0,sp,32
    80004234:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80004236:	415c                	lw	a5,4(a0)
    80004238:	0047d79b          	srliw	a5,a5,0x4
    8000423c:	0041e597          	auipc	a1,0x41e
    80004240:	a245a583          	lw	a1,-1500(a1) # 80421c60 <sb+0x18>
    80004244:	9dbd                	addw	a1,a1,a5
    80004246:	4108                	lw	a0,0(a0)
    80004248:	a71ff0ef          	jal	80003cb8 <bread>
    8000424c:	892a                	mv	s2,a0
  dip = (struct dinode*)bp->data + ip->inum%IPB;
    8000424e:	06850793          	addi	a5,a0,104
    80004252:	40d8                	lw	a4,4(s1)
    80004254:	8b3d                	andi	a4,a4,15
    80004256:	071a                	slli	a4,a4,0x6
    80004258:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    8000425a:	04449703          	lh	a4,68(s1)
    8000425e:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    80004262:	04649703          	lh	a4,70(s1)
    80004266:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    8000426a:	04849703          	lh	a4,72(s1)
    8000426e:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    80004272:	04a49703          	lh	a4,74(s1)
    80004276:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    8000427a:	44f8                	lw	a4,76(s1)
    8000427c:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    8000427e:	03400613          	li	a2,52
    80004282:	05048593          	addi	a1,s1,80
    80004286:	00c78513          	addi	a0,a5,12
    8000428a:	fabfc0ef          	jal	80001234 <memmove>
  log_write(bp);
    8000428e:	854a                	mv	a0,s2
    80004290:	3bb000ef          	jal	80004e4a <log_write>
  brelse(bp);
    80004294:	854a                	mv	a0,s2
    80004296:	a83ff0ef          	jal	80003d18 <brelse>
}
    8000429a:	60e2                	ld	ra,24(sp)
    8000429c:	6442                	ld	s0,16(sp)
    8000429e:	64a2                	ld	s1,8(sp)
    800042a0:	6902                	ld	s2,0(sp)
    800042a2:	6105                	addi	sp,sp,32
    800042a4:	8082                	ret

00000000800042a6 <idup>:
{
    800042a6:	1101                	addi	sp,sp,-32
    800042a8:	ec06                	sd	ra,24(sp)
    800042aa:	e822                	sd	s0,16(sp)
    800042ac:	e426                	sd	s1,8(sp)
    800042ae:	1000                	addi	s0,sp,32
    800042b0:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800042b2:	0041e517          	auipc	a0,0x41e
    800042b6:	9b650513          	addi	a0,a0,-1610 # 80421c68 <itable>
    800042ba:	e4bfc0ef          	jal	80001104 <acquire>
  ip->ref++;
    800042be:	449c                	lw	a5,8(s1)
    800042c0:	2785                	addiw	a5,a5,1
    800042c2:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800042c4:	0041e517          	auipc	a0,0x41e
    800042c8:	9a450513          	addi	a0,a0,-1628 # 80421c68 <itable>
    800042cc:	ed1fc0ef          	jal	8000119c <release>
}
    800042d0:	8526                	mv	a0,s1
    800042d2:	60e2                	ld	ra,24(sp)
    800042d4:	6442                	ld	s0,16(sp)
    800042d6:	64a2                	ld	s1,8(sp)
    800042d8:	6105                	addi	sp,sp,32
    800042da:	8082                	ret

00000000800042dc <ilock>:
{
    800042dc:	1101                	addi	sp,sp,-32
    800042de:	ec06                	sd	ra,24(sp)
    800042e0:	e822                	sd	s0,16(sp)
    800042e2:	e426                	sd	s1,8(sp)
    800042e4:	1000                	addi	s0,sp,32
  if(ip == 0 || ip->ref < 1)
    800042e6:	cd19                	beqz	a0,80004304 <ilock+0x28>
    800042e8:	84aa                	mv	s1,a0
    800042ea:	451c                	lw	a5,8(a0)
    800042ec:	00f05c63          	blez	a5,80004304 <ilock+0x28>
  acquiresleep(&ip->lock);
    800042f0:	0541                	addi	a0,a0,16
    800042f2:	451000ef          	jal	80004f42 <acquiresleep>
  if(ip->valid == 0){
    800042f6:	40bc                	lw	a5,64(s1)
    800042f8:	cf89                	beqz	a5,80004312 <ilock+0x36>
}
    800042fa:	60e2                	ld	ra,24(sp)
    800042fc:	6442                	ld	s0,16(sp)
    800042fe:	64a2                	ld	s1,8(sp)
    80004300:	6105                	addi	sp,sp,32
    80004302:	8082                	ret
    80004304:	e04a                	sd	s2,0(sp)
    panic("ilock");
    80004306:	00004517          	auipc	a0,0x4
    8000430a:	24a50513          	addi	a0,a0,586 # 80008550 <etext+0x550>
    8000430e:	cd2fc0ef          	jal	800007e0 <panic>
    80004312:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80004314:	40dc                	lw	a5,4(s1)
    80004316:	0047d79b          	srliw	a5,a5,0x4
    8000431a:	0041e597          	auipc	a1,0x41e
    8000431e:	9465a583          	lw	a1,-1722(a1) # 80421c60 <sb+0x18>
    80004322:	9dbd                	addw	a1,a1,a5
    80004324:	4088                	lw	a0,0(s1)
    80004326:	993ff0ef          	jal	80003cb8 <bread>
    8000432a:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + ip->inum%IPB;
    8000432c:	06850593          	addi	a1,a0,104
    80004330:	40dc                	lw	a5,4(s1)
    80004332:	8bbd                	andi	a5,a5,15
    80004334:	079a                	slli	a5,a5,0x6
    80004336:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    80004338:	00059783          	lh	a5,0(a1)
    8000433c:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    80004340:	00259783          	lh	a5,2(a1)
    80004344:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    80004348:	00459783          	lh	a5,4(a1)
    8000434c:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    80004350:	00659783          	lh	a5,6(a1)
    80004354:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    80004358:	459c                	lw	a5,8(a1)
    8000435a:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    8000435c:	03400613          	li	a2,52
    80004360:	05b1                	addi	a1,a1,12
    80004362:	05048513          	addi	a0,s1,80
    80004366:	ecffc0ef          	jal	80001234 <memmove>
    brelse(bp);
    8000436a:	854a                	mv	a0,s2
    8000436c:	9adff0ef          	jal	80003d18 <brelse>
    ip->valid = 1;
    80004370:	4785                	li	a5,1
    80004372:	c0bc                	sw	a5,64(s1)
    if(ip->type == 0)
    80004374:	04449783          	lh	a5,68(s1)
    80004378:	c399                	beqz	a5,8000437e <ilock+0xa2>
    8000437a:	6902                	ld	s2,0(sp)
    8000437c:	bfbd                	j	800042fa <ilock+0x1e>
      panic("ilock: no type");
    8000437e:	00004517          	auipc	a0,0x4
    80004382:	1da50513          	addi	a0,a0,474 # 80008558 <etext+0x558>
    80004386:	c5afc0ef          	jal	800007e0 <panic>

000000008000438a <iunlock>:
{
    8000438a:	1101                	addi	sp,sp,-32
    8000438c:	ec06                	sd	ra,24(sp)
    8000438e:	e822                	sd	s0,16(sp)
    80004390:	e426                	sd	s1,8(sp)
    80004392:	e04a                	sd	s2,0(sp)
    80004394:	1000                	addi	s0,sp,32
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    80004396:	c505                	beqz	a0,800043be <iunlock+0x34>
    80004398:	84aa                	mv	s1,a0
    8000439a:	01050913          	addi	s2,a0,16
    8000439e:	854a                	mv	a0,s2
    800043a0:	421000ef          	jal	80004fc0 <holdingsleep>
    800043a4:	cd09                	beqz	a0,800043be <iunlock+0x34>
    800043a6:	449c                	lw	a5,8(s1)
    800043a8:	00f05b63          	blez	a5,800043be <iunlock+0x34>
  releasesleep(&ip->lock);
    800043ac:	854a                	mv	a0,s2
    800043ae:	3db000ef          	jal	80004f88 <releasesleep>
}
    800043b2:	60e2                	ld	ra,24(sp)
    800043b4:	6442                	ld	s0,16(sp)
    800043b6:	64a2                	ld	s1,8(sp)
    800043b8:	6902                	ld	s2,0(sp)
    800043ba:	6105                	addi	sp,sp,32
    800043bc:	8082                	ret
    panic("iunlock");
    800043be:	00004517          	auipc	a0,0x4
    800043c2:	1aa50513          	addi	a0,a0,426 # 80008568 <etext+0x568>
    800043c6:	c1afc0ef          	jal	800007e0 <panic>

00000000800043ca <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    800043ca:	7179                	addi	sp,sp,-48
    800043cc:	f406                	sd	ra,40(sp)
    800043ce:	f022                	sd	s0,32(sp)
    800043d0:	ec26                	sd	s1,24(sp)
    800043d2:	e84a                	sd	s2,16(sp)
    800043d4:	e44e                	sd	s3,8(sp)
    800043d6:	1800                	addi	s0,sp,48
    800043d8:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
    800043da:	05050493          	addi	s1,a0,80
    800043de:	08050913          	addi	s2,a0,128
    800043e2:	a021                	j	800043ea <itrunc+0x20>
    800043e4:	0491                	addi	s1,s1,4
    800043e6:	01248b63          	beq	s1,s2,800043fc <itrunc+0x32>
    if(ip->addrs[i]){
    800043ea:	408c                	lw	a1,0(s1)
    800043ec:	dde5                	beqz	a1,800043e4 <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    800043ee:	0009a503          	lw	a0,0(s3)
    800043f2:	a17ff0ef          	jal	80003e08 <bfree>
      ip->addrs[i] = 0;
    800043f6:	0004a023          	sw	zero,0(s1)
    800043fa:	b7ed                	j	800043e4 <itrunc+0x1a>
    }
  }

  if(ip->addrs[NDIRECT]){
    800043fc:	0809a583          	lw	a1,128(s3)
    80004400:	ed89                	bnez	a1,8000441a <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    80004402:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    80004406:	854e                	mv	a0,s3
    80004408:	e21ff0ef          	jal	80004228 <iupdate>
}
    8000440c:	70a2                	ld	ra,40(sp)
    8000440e:	7402                	ld	s0,32(sp)
    80004410:	64e2                	ld	s1,24(sp)
    80004412:	6942                	ld	s2,16(sp)
    80004414:	69a2                	ld	s3,8(sp)
    80004416:	6145                	addi	sp,sp,48
    80004418:	8082                	ret
    8000441a:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    8000441c:	0009a503          	lw	a0,0(s3)
    80004420:	899ff0ef          	jal	80003cb8 <bread>
    80004424:	8a2a                	mv	s4,a0
    for(j = 0; j < NINDIRECT; j++){
    80004426:	06850493          	addi	s1,a0,104
    8000442a:	46850913          	addi	s2,a0,1128
    8000442e:	a021                	j	80004436 <itrunc+0x6c>
    80004430:	0491                	addi	s1,s1,4
    80004432:	01248963          	beq	s1,s2,80004444 <itrunc+0x7a>
      if(a[j])
    80004436:	408c                	lw	a1,0(s1)
    80004438:	dde5                	beqz	a1,80004430 <itrunc+0x66>
        bfree(ip->dev, a[j]);
    8000443a:	0009a503          	lw	a0,0(s3)
    8000443e:	9cbff0ef          	jal	80003e08 <bfree>
    80004442:	b7fd                	j	80004430 <itrunc+0x66>
    brelse(bp);
    80004444:	8552                	mv	a0,s4
    80004446:	8d3ff0ef          	jal	80003d18 <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    8000444a:	0809a583          	lw	a1,128(s3)
    8000444e:	0009a503          	lw	a0,0(s3)
    80004452:	9b7ff0ef          	jal	80003e08 <bfree>
    ip->addrs[NDIRECT] = 0;
    80004456:	0809a023          	sw	zero,128(s3)
    8000445a:	6a02                	ld	s4,0(sp)
    8000445c:	b75d                	j	80004402 <itrunc+0x38>

000000008000445e <iput>:
{
    8000445e:	1101                	addi	sp,sp,-32
    80004460:	ec06                	sd	ra,24(sp)
    80004462:	e822                	sd	s0,16(sp)
    80004464:	e426                	sd	s1,8(sp)
    80004466:	1000                	addi	s0,sp,32
    80004468:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    8000446a:	0041d517          	auipc	a0,0x41d
    8000446e:	7fe50513          	addi	a0,a0,2046 # 80421c68 <itable>
    80004472:	c93fc0ef          	jal	80001104 <acquire>
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    80004476:	4498                	lw	a4,8(s1)
    80004478:	4785                	li	a5,1
    8000447a:	02f70063          	beq	a4,a5,8000449a <iput+0x3c>
  ip->ref--;
    8000447e:	449c                	lw	a5,8(s1)
    80004480:	37fd                	addiw	a5,a5,-1
    80004482:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80004484:	0041d517          	auipc	a0,0x41d
    80004488:	7e450513          	addi	a0,a0,2020 # 80421c68 <itable>
    8000448c:	d11fc0ef          	jal	8000119c <release>
}
    80004490:	60e2                	ld	ra,24(sp)
    80004492:	6442                	ld	s0,16(sp)
    80004494:	64a2                	ld	s1,8(sp)
    80004496:	6105                	addi	sp,sp,32
    80004498:	8082                	ret
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    8000449a:	40bc                	lw	a5,64(s1)
    8000449c:	d3ed                	beqz	a5,8000447e <iput+0x20>
    8000449e:	04a49783          	lh	a5,74(s1)
    800044a2:	fff1                	bnez	a5,8000447e <iput+0x20>
    800044a4:	e04a                	sd	s2,0(sp)
    acquiresleep(&ip->lock);
    800044a6:	01048913          	addi	s2,s1,16
    800044aa:	854a                	mv	a0,s2
    800044ac:	297000ef          	jal	80004f42 <acquiresleep>
    release(&itable.lock);
    800044b0:	0041d517          	auipc	a0,0x41d
    800044b4:	7b850513          	addi	a0,a0,1976 # 80421c68 <itable>
    800044b8:	ce5fc0ef          	jal	8000119c <release>
    itrunc(ip);
    800044bc:	8526                	mv	a0,s1
    800044be:	f0dff0ef          	jal	800043ca <itrunc>
    ip->type = 0;
    800044c2:	04049223          	sh	zero,68(s1)
    iupdate(ip);
    800044c6:	8526                	mv	a0,s1
    800044c8:	d61ff0ef          	jal	80004228 <iupdate>
    ip->valid = 0;
    800044cc:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    800044d0:	854a                	mv	a0,s2
    800044d2:	2b7000ef          	jal	80004f88 <releasesleep>
    acquire(&itable.lock);
    800044d6:	0041d517          	auipc	a0,0x41d
    800044da:	79250513          	addi	a0,a0,1938 # 80421c68 <itable>
    800044de:	c27fc0ef          	jal	80001104 <acquire>
    800044e2:	6902                	ld	s2,0(sp)
    800044e4:	bf69                	j	8000447e <iput+0x20>

00000000800044e6 <iunlockput>:
{
    800044e6:	1101                	addi	sp,sp,-32
    800044e8:	ec06                	sd	ra,24(sp)
    800044ea:	e822                	sd	s0,16(sp)
    800044ec:	e426                	sd	s1,8(sp)
    800044ee:	1000                	addi	s0,sp,32
    800044f0:	84aa                	mv	s1,a0
  iunlock(ip);
    800044f2:	e99ff0ef          	jal	8000438a <iunlock>
  iput(ip);
    800044f6:	8526                	mv	a0,s1
    800044f8:	f67ff0ef          	jal	8000445e <iput>
}
    800044fc:	60e2                	ld	ra,24(sp)
    800044fe:	6442                	ld	s0,16(sp)
    80004500:	64a2                	ld	s1,8(sp)
    80004502:	6105                	addi	sp,sp,32
    80004504:	8082                	ret

0000000080004506 <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80004506:	0041d717          	auipc	a4,0x41d
    8000450a:	74e72703          	lw	a4,1870(a4) # 80421c54 <sb+0xc>
    8000450e:	4785                	li	a5,1
    80004510:	0ae7ff63          	bgeu	a5,a4,800045ce <ireclaim+0xc8>
{
    80004514:	7139                	addi	sp,sp,-64
    80004516:	fc06                	sd	ra,56(sp)
    80004518:	f822                	sd	s0,48(sp)
    8000451a:	f426                	sd	s1,40(sp)
    8000451c:	f04a                	sd	s2,32(sp)
    8000451e:	ec4e                	sd	s3,24(sp)
    80004520:	e852                	sd	s4,16(sp)
    80004522:	e456                	sd	s5,8(sp)
    80004524:	e05a                	sd	s6,0(sp)
    80004526:	0080                	addi	s0,sp,64
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80004528:	4485                	li	s1,1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    8000452a:	00050a1b          	sext.w	s4,a0
    8000452e:	0041da97          	auipc	s5,0x41d
    80004532:	71aa8a93          	addi	s5,s5,1818 # 80421c48 <sb>
      printf("ireclaim: orphaned inode %d\n", inum);
    80004536:	00004b17          	auipc	s6,0x4
    8000453a:	03ab0b13          	addi	s6,s6,58 # 80008570 <etext+0x570>
    8000453e:	a099                	j	80004584 <ireclaim+0x7e>
    80004540:	85ce                	mv	a1,s3
    80004542:	855a                	mv	a0,s6
    80004544:	fb7fb0ef          	jal	800004fa <printf>
      ip = iget(dev, inum);
    80004548:	85ce                	mv	a1,s3
    8000454a:	8552                	mv	a0,s4
    8000454c:	b1dff0ef          	jal	80004068 <iget>
    80004550:	89aa                	mv	s3,a0
    brelse(bp);
    80004552:	854a                	mv	a0,s2
    80004554:	fc4ff0ef          	jal	80003d18 <brelse>
    if (ip) {
    80004558:	00098f63          	beqz	s3,80004576 <ireclaim+0x70>
      begin_op();
    8000455c:	76a000ef          	jal	80004cc6 <begin_op>
      ilock(ip);
    80004560:	854e                	mv	a0,s3
    80004562:	d7bff0ef          	jal	800042dc <ilock>
      iunlock(ip);
    80004566:	854e                	mv	a0,s3
    80004568:	e23ff0ef          	jal	8000438a <iunlock>
      iput(ip);
    8000456c:	854e                	mv	a0,s3
    8000456e:	ef1ff0ef          	jal	8000445e <iput>
      end_op();
    80004572:	7be000ef          	jal	80004d30 <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80004576:	0485                	addi	s1,s1,1
    80004578:	00caa703          	lw	a4,12(s5)
    8000457c:	0004879b          	sext.w	a5,s1
    80004580:	02e7fd63          	bgeu	a5,a4,800045ba <ireclaim+0xb4>
    80004584:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80004588:	0044d593          	srli	a1,s1,0x4
    8000458c:	018aa783          	lw	a5,24(s5)
    80004590:	9dbd                	addw	a1,a1,a5
    80004592:	8552                	mv	a0,s4
    80004594:	f24ff0ef          	jal	80003cb8 <bread>
    80004598:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    8000459a:	06850793          	addi	a5,a0,104
    8000459e:	00f9f713          	andi	a4,s3,15
    800045a2:	071a                	slli	a4,a4,0x6
    800045a4:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) {  // is an orphaned inode
    800045a6:	00079703          	lh	a4,0(a5)
    800045aa:	c701                	beqz	a4,800045b2 <ireclaim+0xac>
    800045ac:	00679783          	lh	a5,6(a5)
    800045b0:	dbc1                	beqz	a5,80004540 <ireclaim+0x3a>
    brelse(bp);
    800045b2:	854a                	mv	a0,s2
    800045b4:	f64ff0ef          	jal	80003d18 <brelse>
    if (ip) {
    800045b8:	bf7d                	j	80004576 <ireclaim+0x70>
}
    800045ba:	70e2                	ld	ra,56(sp)
    800045bc:	7442                	ld	s0,48(sp)
    800045be:	74a2                	ld	s1,40(sp)
    800045c0:	7902                	ld	s2,32(sp)
    800045c2:	69e2                	ld	s3,24(sp)
    800045c4:	6a42                	ld	s4,16(sp)
    800045c6:	6aa2                	ld	s5,8(sp)
    800045c8:	6b02                	ld	s6,0(sp)
    800045ca:	6121                	addi	sp,sp,64
    800045cc:	8082                	ret
    800045ce:	8082                	ret

00000000800045d0 <fsinit>:
fsinit(int dev) {
    800045d0:	7179                	addi	sp,sp,-48
    800045d2:	f406                	sd	ra,40(sp)
    800045d4:	f022                	sd	s0,32(sp)
    800045d6:	ec26                	sd	s1,24(sp)
    800045d8:	e84a                	sd	s2,16(sp)
    800045da:	e44e                	sd	s3,8(sp)
    800045dc:	1800                	addi	s0,sp,48
    800045de:	84aa                	mv	s1,a0
  bp = bread(dev, 1);
    800045e0:	4585                	li	a1,1
    800045e2:	ed6ff0ef          	jal	80003cb8 <bread>
    800045e6:	892a                	mv	s2,a0
  memmove(sb, bp->data, sizeof(*sb));
    800045e8:	0041d997          	auipc	s3,0x41d
    800045ec:	66098993          	addi	s3,s3,1632 # 80421c48 <sb>
    800045f0:	02000613          	li	a2,32
    800045f4:	06850593          	addi	a1,a0,104
    800045f8:	854e                	mv	a0,s3
    800045fa:	c3bfc0ef          	jal	80001234 <memmove>
  brelse(bp);
    800045fe:	854a                	mv	a0,s2
    80004600:	f18ff0ef          	jal	80003d18 <brelse>
  if(sb.magic != FSMAGIC)
    80004604:	0009a703          	lw	a4,0(s3)
    80004608:	102037b7          	lui	a5,0x10203
    8000460c:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80004610:	02f71363          	bne	a4,a5,80004636 <fsinit+0x66>
  initlog(dev, &sb);
    80004614:	0041d597          	auipc	a1,0x41d
    80004618:	63458593          	addi	a1,a1,1588 # 80421c48 <sb>
    8000461c:	8526                	mv	a0,s1
    8000461e:	62a000ef          	jal	80004c48 <initlog>
  ireclaim(dev);
    80004622:	8526                	mv	a0,s1
    80004624:	ee3ff0ef          	jal	80004506 <ireclaim>
}
    80004628:	70a2                	ld	ra,40(sp)
    8000462a:	7402                	ld	s0,32(sp)
    8000462c:	64e2                	ld	s1,24(sp)
    8000462e:	6942                	ld	s2,16(sp)
    80004630:	69a2                	ld	s3,8(sp)
    80004632:	6145                	addi	sp,sp,48
    80004634:	8082                	ret
    panic("invalid file system");
    80004636:	00004517          	auipc	a0,0x4
    8000463a:	f5a50513          	addi	a0,a0,-166 # 80008590 <etext+0x590>
    8000463e:	9a2fc0ef          	jal	800007e0 <panic>

0000000080004642 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80004642:	1141                	addi	sp,sp,-16
    80004644:	e422                	sd	s0,8(sp)
    80004646:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    80004648:	411c                	lw	a5,0(a0)
    8000464a:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    8000464c:	415c                	lw	a5,4(a0)
    8000464e:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80004650:	04451783          	lh	a5,68(a0)
    80004654:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    80004658:	04a51783          	lh	a5,74(a0)
    8000465c:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80004660:	04c56783          	lwu	a5,76(a0)
    80004664:	e99c                	sd	a5,16(a1)
}
    80004666:	6422                	ld	s0,8(sp)
    80004668:	0141                	addi	sp,sp,16
    8000466a:	8082                	ret

000000008000466c <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    8000466c:	457c                	lw	a5,76(a0)
    8000466e:	0ed7eb63          	bltu	a5,a3,80004764 <readi+0xf8>
{
    80004672:	7159                	addi	sp,sp,-112
    80004674:	f486                	sd	ra,104(sp)
    80004676:	f0a2                	sd	s0,96(sp)
    80004678:	eca6                	sd	s1,88(sp)
    8000467a:	e0d2                	sd	s4,64(sp)
    8000467c:	fc56                	sd	s5,56(sp)
    8000467e:	f85a                	sd	s6,48(sp)
    80004680:	f45e                	sd	s7,40(sp)
    80004682:	1880                	addi	s0,sp,112
    80004684:	8b2a                	mv	s6,a0
    80004686:	8bae                	mv	s7,a1
    80004688:	8a32                	mv	s4,a2
    8000468a:	84b6                	mv	s1,a3
    8000468c:	8aba                	mv	s5,a4
  if(off > ip->size || off + n < off)
    8000468e:	9f35                	addw	a4,a4,a3
    return 0;
    80004690:	4501                	li	a0,0
  if(off > ip->size || off + n < off)
    80004692:	0cd76063          	bltu	a4,a3,80004752 <readi+0xe6>
    80004696:	e4ce                	sd	s3,72(sp)
  if(off + n > ip->size)
    80004698:	00e7f463          	bgeu	a5,a4,800046a0 <readi+0x34>
    n = ip->size - off;
    8000469c:	40d78abb          	subw	s5,a5,a3

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    800046a0:	080a8f63          	beqz	s5,8000473e <readi+0xd2>
    800046a4:	e8ca                	sd	s2,80(sp)
    800046a6:	f062                	sd	s8,32(sp)
    800046a8:	ec66                	sd	s9,24(sp)
    800046aa:	e86a                	sd	s10,16(sp)
    800046ac:	e46e                	sd	s11,8(sp)
    800046ae:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    800046b0:	40000c93          	li	s9,1024
    if(either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    800046b4:	5c7d                	li	s8,-1
    800046b6:	a80d                	j	800046e8 <readi+0x7c>
    800046b8:	020d1d93          	slli	s11,s10,0x20
    800046bc:	020ddd93          	srli	s11,s11,0x20
    800046c0:	06890613          	addi	a2,s2,104
    800046c4:	86ee                	mv	a3,s11
    800046c6:	963a                	add	a2,a2,a4
    800046c8:	85d2                	mv	a1,s4
    800046ca:	855e                	mv	a0,s7
    800046cc:	cb0fe0ef          	jal	80002b7c <either_copyout>
    800046d0:	05850763          	beq	a0,s8,8000471e <readi+0xb2>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    800046d4:	854a                	mv	a0,s2
    800046d6:	e42ff0ef          	jal	80003d18 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    800046da:	013d09bb          	addw	s3,s10,s3
    800046de:	009d04bb          	addw	s1,s10,s1
    800046e2:	9a6e                	add	s4,s4,s11
    800046e4:	0559f763          	bgeu	s3,s5,80004732 <readi+0xc6>
    uint addr = bmap(ip, off/BSIZE);
    800046e8:	00a4d59b          	srliw	a1,s1,0xa
    800046ec:	855a                	mv	a0,s6
    800046ee:	8a7ff0ef          	jal	80003f94 <bmap>
    800046f2:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    800046f6:	c5b1                	beqz	a1,80004742 <readi+0xd6>
    bp = bread(ip->dev, addr);
    800046f8:	000b2503          	lw	a0,0(s6)
    800046fc:	dbcff0ef          	jal	80003cb8 <bread>
    80004700:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80004702:	3ff4f713          	andi	a4,s1,1023
    80004706:	40ec87bb          	subw	a5,s9,a4
    8000470a:	413a86bb          	subw	a3,s5,s3
    8000470e:	8d3e                	mv	s10,a5
    80004710:	2781                	sext.w	a5,a5
    80004712:	0006861b          	sext.w	a2,a3
    80004716:	faf671e3          	bgeu	a2,a5,800046b8 <readi+0x4c>
    8000471a:	8d36                	mv	s10,a3
    8000471c:	bf71                	j	800046b8 <readi+0x4c>
      brelse(bp);
    8000471e:	854a                	mv	a0,s2
    80004720:	df8ff0ef          	jal	80003d18 <brelse>
      tot = -1;
    80004724:	59fd                	li	s3,-1
      break;
    80004726:	6946                	ld	s2,80(sp)
    80004728:	7c02                	ld	s8,32(sp)
    8000472a:	6ce2                	ld	s9,24(sp)
    8000472c:	6d42                	ld	s10,16(sp)
    8000472e:	6da2                	ld	s11,8(sp)
    80004730:	a831                	j	8000474c <readi+0xe0>
    80004732:	6946                	ld	s2,80(sp)
    80004734:	7c02                	ld	s8,32(sp)
    80004736:	6ce2                	ld	s9,24(sp)
    80004738:	6d42                	ld	s10,16(sp)
    8000473a:	6da2                	ld	s11,8(sp)
    8000473c:	a801                	j	8000474c <readi+0xe0>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    8000473e:	89d6                	mv	s3,s5
    80004740:	a031                	j	8000474c <readi+0xe0>
    80004742:	6946                	ld	s2,80(sp)
    80004744:	7c02                	ld	s8,32(sp)
    80004746:	6ce2                	ld	s9,24(sp)
    80004748:	6d42                	ld	s10,16(sp)
    8000474a:	6da2                	ld	s11,8(sp)
  }
  return tot;
    8000474c:	0009851b          	sext.w	a0,s3
    80004750:	69a6                	ld	s3,72(sp)
}
    80004752:	70a6                	ld	ra,104(sp)
    80004754:	7406                	ld	s0,96(sp)
    80004756:	64e6                	ld	s1,88(sp)
    80004758:	6a06                	ld	s4,64(sp)
    8000475a:	7ae2                	ld	s5,56(sp)
    8000475c:	7b42                	ld	s6,48(sp)
    8000475e:	7ba2                	ld	s7,40(sp)
    80004760:	6165                	addi	sp,sp,112
    80004762:	8082                	ret
    return 0;
    80004764:	4501                	li	a0,0
}
    80004766:	8082                	ret

0000000080004768 <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80004768:	457c                	lw	a5,76(a0)
    8000476a:	10d7e063          	bltu	a5,a3,8000486a <writei+0x102>
{
    8000476e:	7159                	addi	sp,sp,-112
    80004770:	f486                	sd	ra,104(sp)
    80004772:	f0a2                	sd	s0,96(sp)
    80004774:	e8ca                	sd	s2,80(sp)
    80004776:	e0d2                	sd	s4,64(sp)
    80004778:	fc56                	sd	s5,56(sp)
    8000477a:	f85a                	sd	s6,48(sp)
    8000477c:	f45e                	sd	s7,40(sp)
    8000477e:	1880                	addi	s0,sp,112
    80004780:	8aaa                	mv	s5,a0
    80004782:	8bae                	mv	s7,a1
    80004784:	8a32                	mv	s4,a2
    80004786:	8936                	mv	s2,a3
    80004788:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    8000478a:	00e687bb          	addw	a5,a3,a4
    8000478e:	0ed7e063          	bltu	a5,a3,8000486e <writei+0x106>
    return -1;
  if(off + n > MAXFILE*BSIZE)
    80004792:	00043737          	lui	a4,0x43
    80004796:	0cf76e63          	bltu	a4,a5,80004872 <writei+0x10a>
    8000479a:	e4ce                	sd	s3,72(sp)
    return -1;

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    8000479c:	0a0b0f63          	beqz	s6,8000485a <writei+0xf2>
    800047a0:	eca6                	sd	s1,88(sp)
    800047a2:	f062                	sd	s8,32(sp)
    800047a4:	ec66                	sd	s9,24(sp)
    800047a6:	e86a                	sd	s10,16(sp)
    800047a8:	e46e                	sd	s11,8(sp)
    800047aa:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    800047ac:	40000c93          	li	s9,1024
    if(either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    800047b0:	5c7d                	li	s8,-1
    800047b2:	a825                	j	800047ea <writei+0x82>
    800047b4:	020d1d93          	slli	s11,s10,0x20
    800047b8:	020ddd93          	srli	s11,s11,0x20
    800047bc:	06848513          	addi	a0,s1,104
    800047c0:	86ee                	mv	a3,s11
    800047c2:	8652                	mv	a2,s4
    800047c4:	85de                	mv	a1,s7
    800047c6:	953a                	add	a0,a0,a4
    800047c8:	bfefe0ef          	jal	80002bc6 <either_copyin>
    800047cc:	05850a63          	beq	a0,s8,80004820 <writei+0xb8>
      brelse(bp);
      break;
    }
    log_write(bp);
    800047d0:	8526                	mv	a0,s1
    800047d2:	678000ef          	jal	80004e4a <log_write>
    brelse(bp);
    800047d6:	8526                	mv	a0,s1
    800047d8:	d40ff0ef          	jal	80003d18 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    800047dc:	013d09bb          	addw	s3,s10,s3
    800047e0:	012d093b          	addw	s2,s10,s2
    800047e4:	9a6e                	add	s4,s4,s11
    800047e6:	0569f063          	bgeu	s3,s6,80004826 <writei+0xbe>
    uint addr = bmap(ip, off/BSIZE);
    800047ea:	00a9559b          	srliw	a1,s2,0xa
    800047ee:	8556                	mv	a0,s5
    800047f0:	fa4ff0ef          	jal	80003f94 <bmap>
    800047f4:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    800047f8:	c59d                	beqz	a1,80004826 <writei+0xbe>
    bp = bread(ip->dev, addr);
    800047fa:	000aa503          	lw	a0,0(s5)
    800047fe:	cbaff0ef          	jal	80003cb8 <bread>
    80004802:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80004804:	3ff97713          	andi	a4,s2,1023
    80004808:	40ec87bb          	subw	a5,s9,a4
    8000480c:	413b06bb          	subw	a3,s6,s3
    80004810:	8d3e                	mv	s10,a5
    80004812:	2781                	sext.w	a5,a5
    80004814:	0006861b          	sext.w	a2,a3
    80004818:	f8f67ee3          	bgeu	a2,a5,800047b4 <writei+0x4c>
    8000481c:	8d36                	mv	s10,a3
    8000481e:	bf59                	j	800047b4 <writei+0x4c>
      brelse(bp);
    80004820:	8526                	mv	a0,s1
    80004822:	cf6ff0ef          	jal	80003d18 <brelse>
  }

  if(off > ip->size)
    80004826:	04caa783          	lw	a5,76(s5)
    8000482a:	0327fa63          	bgeu	a5,s2,8000485e <writei+0xf6>
    ip->size = off;
    8000482e:	052aa623          	sw	s2,76(s5)
    80004832:	64e6                	ld	s1,88(sp)
    80004834:	7c02                	ld	s8,32(sp)
    80004836:	6ce2                	ld	s9,24(sp)
    80004838:	6d42                	ld	s10,16(sp)
    8000483a:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    8000483c:	8556                	mv	a0,s5
    8000483e:	9ebff0ef          	jal	80004228 <iupdate>

  return tot;
    80004842:	0009851b          	sext.w	a0,s3
    80004846:	69a6                	ld	s3,72(sp)
}
    80004848:	70a6                	ld	ra,104(sp)
    8000484a:	7406                	ld	s0,96(sp)
    8000484c:	6946                	ld	s2,80(sp)
    8000484e:	6a06                	ld	s4,64(sp)
    80004850:	7ae2                	ld	s5,56(sp)
    80004852:	7b42                	ld	s6,48(sp)
    80004854:	7ba2                	ld	s7,40(sp)
    80004856:	6165                	addi	sp,sp,112
    80004858:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    8000485a:	89da                	mv	s3,s6
    8000485c:	b7c5                	j	8000483c <writei+0xd4>
    8000485e:	64e6                	ld	s1,88(sp)
    80004860:	7c02                	ld	s8,32(sp)
    80004862:	6ce2                	ld	s9,24(sp)
    80004864:	6d42                	ld	s10,16(sp)
    80004866:	6da2                	ld	s11,8(sp)
    80004868:	bfd1                	j	8000483c <writei+0xd4>
    return -1;
    8000486a:	557d                	li	a0,-1
}
    8000486c:	8082                	ret
    return -1;
    8000486e:	557d                	li	a0,-1
    80004870:	bfe1                	j	80004848 <writei+0xe0>
    return -1;
    80004872:	557d                	li	a0,-1
    80004874:	bfd1                	j	80004848 <writei+0xe0>

0000000080004876 <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80004876:	1141                	addi	sp,sp,-16
    80004878:	e406                	sd	ra,8(sp)
    8000487a:	e022                	sd	s0,0(sp)
    8000487c:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    8000487e:	4639                	li	a2,14
    80004880:	a25fc0ef          	jal	800012a4 <strncmp>
}
    80004884:	60a2                	ld	ra,8(sp)
    80004886:	6402                	ld	s0,0(sp)
    80004888:	0141                	addi	sp,sp,16
    8000488a:	8082                	ret

000000008000488c <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
    8000488c:	7139                	addi	sp,sp,-64
    8000488e:	fc06                	sd	ra,56(sp)
    80004890:	f822                	sd	s0,48(sp)
    80004892:	f426                	sd	s1,40(sp)
    80004894:	f04a                	sd	s2,32(sp)
    80004896:	ec4e                	sd	s3,24(sp)
    80004898:	e852                	sd	s4,16(sp)
    8000489a:	0080                	addi	s0,sp,64
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
    8000489c:	04451703          	lh	a4,68(a0)
    800048a0:	4785                	li	a5,1
    800048a2:	00f71a63          	bne	a4,a5,800048b6 <dirlookup+0x2a>
    800048a6:	892a                	mv	s2,a0
    800048a8:	89ae                	mv	s3,a1
    800048aa:	8a32                	mv	s4,a2
    panic("dirlookup not DIR");

  for(off = 0; off < dp->size; off += sizeof(de)){
    800048ac:	457c                	lw	a5,76(a0)
    800048ae:	4481                	li	s1,0
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    800048b0:	4501                	li	a0,0
  for(off = 0; off < dp->size; off += sizeof(de)){
    800048b2:	e39d                	bnez	a5,800048d8 <dirlookup+0x4c>
    800048b4:	a095                	j	80004918 <dirlookup+0x8c>
    panic("dirlookup not DIR");
    800048b6:	00004517          	auipc	a0,0x4
    800048ba:	cf250513          	addi	a0,a0,-782 # 800085a8 <etext+0x5a8>
    800048be:	f23fb0ef          	jal	800007e0 <panic>
      panic("dirlookup read");
    800048c2:	00004517          	auipc	a0,0x4
    800048c6:	cfe50513          	addi	a0,a0,-770 # 800085c0 <etext+0x5c0>
    800048ca:	f17fb0ef          	jal	800007e0 <panic>
  for(off = 0; off < dp->size; off += sizeof(de)){
    800048ce:	24c1                	addiw	s1,s1,16
    800048d0:	04c92783          	lw	a5,76(s2)
    800048d4:	04f4f163          	bgeu	s1,a5,80004916 <dirlookup+0x8a>
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800048d8:	4741                	li	a4,16
    800048da:	86a6                	mv	a3,s1
    800048dc:	fc040613          	addi	a2,s0,-64
    800048e0:	4581                	li	a1,0
    800048e2:	854a                	mv	a0,s2
    800048e4:	d89ff0ef          	jal	8000466c <readi>
    800048e8:	47c1                	li	a5,16
    800048ea:	fcf51ce3          	bne	a0,a5,800048c2 <dirlookup+0x36>
    if(de.inum == 0)
    800048ee:	fc045783          	lhu	a5,-64(s0)
    800048f2:	dff1                	beqz	a5,800048ce <dirlookup+0x42>
    if(namecmp(name, de.name) == 0){
    800048f4:	fc240593          	addi	a1,s0,-62
    800048f8:	854e                	mv	a0,s3
    800048fa:	f7dff0ef          	jal	80004876 <namecmp>
    800048fe:	f961                	bnez	a0,800048ce <dirlookup+0x42>
      if(poff)
    80004900:	000a0463          	beqz	s4,80004908 <dirlookup+0x7c>
        *poff = off;
    80004904:	009a2023          	sw	s1,0(s4)
      return iget(dp->dev, inum);
    80004908:	fc045583          	lhu	a1,-64(s0)
    8000490c:	00092503          	lw	a0,0(s2)
    80004910:	f58ff0ef          	jal	80004068 <iget>
    80004914:	a011                	j	80004918 <dirlookup+0x8c>
  return 0;
    80004916:	4501                	li	a0,0
}
    80004918:	70e2                	ld	ra,56(sp)
    8000491a:	7442                	ld	s0,48(sp)
    8000491c:	74a2                	ld	s1,40(sp)
    8000491e:	7902                	ld	s2,32(sp)
    80004920:	69e2                	ld	s3,24(sp)
    80004922:	6a42                	ld	s4,16(sp)
    80004924:	6121                	addi	sp,sp,64
    80004926:	8082                	ret

0000000080004928 <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
    80004928:	711d                	addi	sp,sp,-96
    8000492a:	ec86                	sd	ra,88(sp)
    8000492c:	e8a2                	sd	s0,80(sp)
    8000492e:	e4a6                	sd	s1,72(sp)
    80004930:	e0ca                	sd	s2,64(sp)
    80004932:	fc4e                	sd	s3,56(sp)
    80004934:	f852                	sd	s4,48(sp)
    80004936:	f456                	sd	s5,40(sp)
    80004938:	f05a                	sd	s6,32(sp)
    8000493a:	ec5e                	sd	s7,24(sp)
    8000493c:	e862                	sd	s8,16(sp)
    8000493e:	e466                	sd	s9,8(sp)
    80004940:	1080                	addi	s0,sp,96
    80004942:	84aa                	mv	s1,a0
    80004944:	8b2e                	mv	s6,a1
    80004946:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if(*path == '/')
    80004948:	00054703          	lbu	a4,0(a0)
    8000494c:	02f00793          	li	a5,47
    80004950:	00f70e63          	beq	a4,a5,8000496c <namex+0x44>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80004954:	ecafd0ef          	jal	8000201e <myproc>
    80004958:	19853503          	ld	a0,408(a0)
    8000495c:	94bff0ef          	jal	800042a6 <idup>
    80004960:	8a2a                	mv	s4,a0
  while(*path == '/')
    80004962:	02f00913          	li	s2,47
  if(len >= DIRSIZ)
    80004966:	4c35                	li	s8,13

  while((path = skipelem(path, name)) != 0){
    ilock(ip);
    if(ip->type != T_DIR){
    80004968:	4b85                	li	s7,1
    8000496a:	a871                	j	80004a06 <namex+0xde>
    ip = iget(ROOTDEV, ROOTINO);
    8000496c:	4585                	li	a1,1
    8000496e:	4505                	li	a0,1
    80004970:	ef8ff0ef          	jal	80004068 <iget>
    80004974:	8a2a                	mv	s4,a0
    80004976:	b7f5                	j	80004962 <namex+0x3a>
      iunlockput(ip);
    80004978:	8552                	mv	a0,s4
    8000497a:	b6dff0ef          	jal	800044e6 <iunlockput>
      return 0;
    8000497e:	4a01                	li	s4,0
  if(nameiparent){
    iput(ip);
    return 0;
  }
  return ip;
}
    80004980:	8552                	mv	a0,s4
    80004982:	60e6                	ld	ra,88(sp)
    80004984:	6446                	ld	s0,80(sp)
    80004986:	64a6                	ld	s1,72(sp)
    80004988:	6906                	ld	s2,64(sp)
    8000498a:	79e2                	ld	s3,56(sp)
    8000498c:	7a42                	ld	s4,48(sp)
    8000498e:	7aa2                	ld	s5,40(sp)
    80004990:	7b02                	ld	s6,32(sp)
    80004992:	6be2                	ld	s7,24(sp)
    80004994:	6c42                	ld	s8,16(sp)
    80004996:	6ca2                	ld	s9,8(sp)
    80004998:	6125                	addi	sp,sp,96
    8000499a:	8082                	ret
      iunlock(ip);
    8000499c:	8552                	mv	a0,s4
    8000499e:	9edff0ef          	jal	8000438a <iunlock>
      return ip;
    800049a2:	bff9                	j	80004980 <namex+0x58>
      iunlockput(ip);
    800049a4:	8552                	mv	a0,s4
    800049a6:	b41ff0ef          	jal	800044e6 <iunlockput>
      return 0;
    800049aa:	8a4e                	mv	s4,s3
    800049ac:	bfd1                	j	80004980 <namex+0x58>
  len = path - s;
    800049ae:	40998633          	sub	a2,s3,s1
    800049b2:	00060c9b          	sext.w	s9,a2
  if(len >= DIRSIZ)
    800049b6:	099c5063          	bge	s8,s9,80004a36 <namex+0x10e>
    memmove(name, s, DIRSIZ);
    800049ba:	4639                	li	a2,14
    800049bc:	85a6                	mv	a1,s1
    800049be:	8556                	mv	a0,s5
    800049c0:	875fc0ef          	jal	80001234 <memmove>
    800049c4:	84ce                	mv	s1,s3
  while(*path == '/')
    800049c6:	0004c783          	lbu	a5,0(s1)
    800049ca:	01279763          	bne	a5,s2,800049d8 <namex+0xb0>
    path++;
    800049ce:	0485                	addi	s1,s1,1
  while(*path == '/')
    800049d0:	0004c783          	lbu	a5,0(s1)
    800049d4:	ff278de3          	beq	a5,s2,800049ce <namex+0xa6>
    ilock(ip);
    800049d8:	8552                	mv	a0,s4
    800049da:	903ff0ef          	jal	800042dc <ilock>
    if(ip->type != T_DIR){
    800049de:	044a1783          	lh	a5,68(s4)
    800049e2:	f9779be3          	bne	a5,s7,80004978 <namex+0x50>
    if(nameiparent && *path == '\0'){
    800049e6:	000b0563          	beqz	s6,800049f0 <namex+0xc8>
    800049ea:	0004c783          	lbu	a5,0(s1)
    800049ee:	d7dd                	beqz	a5,8000499c <namex+0x74>
    if((next = dirlookup(ip, name, 0)) == 0){
    800049f0:	4601                	li	a2,0
    800049f2:	85d6                	mv	a1,s5
    800049f4:	8552                	mv	a0,s4
    800049f6:	e97ff0ef          	jal	8000488c <dirlookup>
    800049fa:	89aa                	mv	s3,a0
    800049fc:	d545                	beqz	a0,800049a4 <namex+0x7c>
    iunlockput(ip);
    800049fe:	8552                	mv	a0,s4
    80004a00:	ae7ff0ef          	jal	800044e6 <iunlockput>
    ip = next;
    80004a04:	8a4e                	mv	s4,s3
  while(*path == '/')
    80004a06:	0004c783          	lbu	a5,0(s1)
    80004a0a:	01279763          	bne	a5,s2,80004a18 <namex+0xf0>
    path++;
    80004a0e:	0485                	addi	s1,s1,1
  while(*path == '/')
    80004a10:	0004c783          	lbu	a5,0(s1)
    80004a14:	ff278de3          	beq	a5,s2,80004a0e <namex+0xe6>
  if(*path == 0)
    80004a18:	cb8d                	beqz	a5,80004a4a <namex+0x122>
  while(*path != '/' && *path != 0)
    80004a1a:	0004c783          	lbu	a5,0(s1)
    80004a1e:	89a6                	mv	s3,s1
  len = path - s;
    80004a20:	4c81                	li	s9,0
    80004a22:	4601                	li	a2,0
  while(*path != '/' && *path != 0)
    80004a24:	01278963          	beq	a5,s2,80004a36 <namex+0x10e>
    80004a28:	d3d9                	beqz	a5,800049ae <namex+0x86>
    path++;
    80004a2a:	0985                	addi	s3,s3,1
  while(*path != '/' && *path != 0)
    80004a2c:	0009c783          	lbu	a5,0(s3)
    80004a30:	ff279ce3          	bne	a5,s2,80004a28 <namex+0x100>
    80004a34:	bfad                	j	800049ae <namex+0x86>
    memmove(name, s, len);
    80004a36:	2601                	sext.w	a2,a2
    80004a38:	85a6                	mv	a1,s1
    80004a3a:	8556                	mv	a0,s5
    80004a3c:	ff8fc0ef          	jal	80001234 <memmove>
    name[len] = 0;
    80004a40:	9cd6                	add	s9,s9,s5
    80004a42:	000c8023          	sb	zero,0(s9) # 2000 <_entry-0x7fffe000>
    80004a46:	84ce                	mv	s1,s3
    80004a48:	bfbd                	j	800049c6 <namex+0x9e>
  if(nameiparent){
    80004a4a:	f20b0be3          	beqz	s6,80004980 <namex+0x58>
    iput(ip);
    80004a4e:	8552                	mv	a0,s4
    80004a50:	a0fff0ef          	jal	8000445e <iput>
    return 0;
    80004a54:	4a01                	li	s4,0
    80004a56:	b72d                	j	80004980 <namex+0x58>

0000000080004a58 <dirlink>:
{
    80004a58:	7139                	addi	sp,sp,-64
    80004a5a:	fc06                	sd	ra,56(sp)
    80004a5c:	f822                	sd	s0,48(sp)
    80004a5e:	f04a                	sd	s2,32(sp)
    80004a60:	ec4e                	sd	s3,24(sp)
    80004a62:	e852                	sd	s4,16(sp)
    80004a64:	0080                	addi	s0,sp,64
    80004a66:	892a                	mv	s2,a0
    80004a68:	8a2e                	mv	s4,a1
    80004a6a:	89b2                	mv	s3,a2
  if((ip = dirlookup(dp, name, 0)) != 0){
    80004a6c:	4601                	li	a2,0
    80004a6e:	e1fff0ef          	jal	8000488c <dirlookup>
    80004a72:	e535                	bnez	a0,80004ade <dirlink+0x86>
    80004a74:	f426                	sd	s1,40(sp)
  for(off = 0; off < dp->size; off += sizeof(de)){
    80004a76:	04c92483          	lw	s1,76(s2)
    80004a7a:	c48d                	beqz	s1,80004aa4 <dirlink+0x4c>
    80004a7c:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004a7e:	4741                	li	a4,16
    80004a80:	86a6                	mv	a3,s1
    80004a82:	fc040613          	addi	a2,s0,-64
    80004a86:	4581                	li	a1,0
    80004a88:	854a                	mv	a0,s2
    80004a8a:	be3ff0ef          	jal	8000466c <readi>
    80004a8e:	47c1                	li	a5,16
    80004a90:	04f51b63          	bne	a0,a5,80004ae6 <dirlink+0x8e>
    if(de.inum == 0)
    80004a94:	fc045783          	lhu	a5,-64(s0)
    80004a98:	c791                	beqz	a5,80004aa4 <dirlink+0x4c>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80004a9a:	24c1                	addiw	s1,s1,16
    80004a9c:	04c92783          	lw	a5,76(s2)
    80004aa0:	fcf4efe3          	bltu	s1,a5,80004a7e <dirlink+0x26>
  strncpy(de.name, name, DIRSIZ);
    80004aa4:	4639                	li	a2,14
    80004aa6:	85d2                	mv	a1,s4
    80004aa8:	fc240513          	addi	a0,s0,-62
    80004aac:	82ffc0ef          	jal	800012da <strncpy>
  de.inum = inum;
    80004ab0:	fd341023          	sh	s3,-64(s0)
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004ab4:	4741                	li	a4,16
    80004ab6:	86a6                	mv	a3,s1
    80004ab8:	fc040613          	addi	a2,s0,-64
    80004abc:	4581                	li	a1,0
    80004abe:	854a                	mv	a0,s2
    80004ac0:	ca9ff0ef          	jal	80004768 <writei>
    80004ac4:	1541                	addi	a0,a0,-16
    80004ac6:	00a03533          	snez	a0,a0
    80004aca:	40a00533          	neg	a0,a0
    80004ace:	74a2                	ld	s1,40(sp)
}
    80004ad0:	70e2                	ld	ra,56(sp)
    80004ad2:	7442                	ld	s0,48(sp)
    80004ad4:	7902                	ld	s2,32(sp)
    80004ad6:	69e2                	ld	s3,24(sp)
    80004ad8:	6a42                	ld	s4,16(sp)
    80004ada:	6121                	addi	sp,sp,64
    80004adc:	8082                	ret
    iput(ip);
    80004ade:	981ff0ef          	jal	8000445e <iput>
    return -1;
    80004ae2:	557d                	li	a0,-1
    80004ae4:	b7f5                	j	80004ad0 <dirlink+0x78>
      panic("dirlink read");
    80004ae6:	00004517          	auipc	a0,0x4
    80004aea:	aea50513          	addi	a0,a0,-1302 # 800085d0 <etext+0x5d0>
    80004aee:	cf3fb0ef          	jal	800007e0 <panic>

0000000080004af2 <namei>:

struct inode*
namei(char *path)
{
    80004af2:	1101                	addi	sp,sp,-32
    80004af4:	ec06                	sd	ra,24(sp)
    80004af6:	e822                	sd	s0,16(sp)
    80004af8:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80004afa:	fe040613          	addi	a2,s0,-32
    80004afe:	4581                	li	a1,0
    80004b00:	e29ff0ef          	jal	80004928 <namex>
}
    80004b04:	60e2                	ld	ra,24(sp)
    80004b06:	6442                	ld	s0,16(sp)
    80004b08:	6105                	addi	sp,sp,32
    80004b0a:	8082                	ret

0000000080004b0c <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
    80004b0c:	1141                	addi	sp,sp,-16
    80004b0e:	e406                	sd	ra,8(sp)
    80004b10:	e022                	sd	s0,0(sp)
    80004b12:	0800                	addi	s0,sp,16
    80004b14:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80004b16:	4585                	li	a1,1
    80004b18:	e11ff0ef          	jal	80004928 <namex>
}
    80004b1c:	60a2                	ld	ra,8(sp)
    80004b1e:	6402                	ld	s0,0(sp)
    80004b20:	0141                	addi	sp,sp,16
    80004b22:	8082                	ret

0000000080004b24 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80004b24:	1101                	addi	sp,sp,-32
    80004b26:	ec06                	sd	ra,24(sp)
    80004b28:	e822                	sd	s0,16(sp)
    80004b2a:	e426                	sd	s1,8(sp)
    80004b2c:	e04a                	sd	s2,0(sp)
    80004b2e:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80004b30:	0041f917          	auipc	s2,0x41f
    80004b34:	be090913          	addi	s2,s2,-1056 # 80423710 <log>
    80004b38:	01892583          	lw	a1,24(s2)
    80004b3c:	02492503          	lw	a0,36(s2)
    80004b40:	978ff0ef          	jal	80003cb8 <bread>
    80004b44:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *) (buf->data);
  int i;
  hb->n = log.lh.n;
    80004b46:	02892603          	lw	a2,40(s2)
    80004b4a:	d530                	sw	a2,104(a0)
  for (i = 0; i < log.lh.n; i++) {
    80004b4c:	00c05f63          	blez	a2,80004b6a <write_head+0x46>
    80004b50:	0041f717          	auipc	a4,0x41f
    80004b54:	bec70713          	addi	a4,a4,-1044 # 8042373c <log+0x2c>
    80004b58:	87aa                	mv	a5,a0
    80004b5a:	060a                	slli	a2,a2,0x2
    80004b5c:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80004b5e:	4314                	lw	a3,0(a4)
    80004b60:	d7f4                	sw	a3,108(a5)
  for (i = 0; i < log.lh.n; i++) {
    80004b62:	0711                	addi	a4,a4,4
    80004b64:	0791                	addi	a5,a5,4
    80004b66:	fec79ce3          	bne	a5,a2,80004b5e <write_head+0x3a>
  }
  bwrite(buf);
    80004b6a:	8526                	mv	a0,s1
    80004b6c:	978ff0ef          	jal	80003ce4 <bwrite>
  brelse(buf);
    80004b70:	8526                	mv	a0,s1
    80004b72:	9a6ff0ef          	jal	80003d18 <brelse>
}
    80004b76:	60e2                	ld	ra,24(sp)
    80004b78:	6442                	ld	s0,16(sp)
    80004b7a:	64a2                	ld	s1,8(sp)
    80004b7c:	6902                	ld	s2,0(sp)
    80004b7e:	6105                	addi	sp,sp,32
    80004b80:	8082                	ret

0000000080004b82 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80004b82:	0041f797          	auipc	a5,0x41f
    80004b86:	bb67a783          	lw	a5,-1098(a5) # 80423738 <log+0x28>
    80004b8a:	0af05e63          	blez	a5,80004c46 <install_trans+0xc4>
{
    80004b8e:	715d                	addi	sp,sp,-80
    80004b90:	e486                	sd	ra,72(sp)
    80004b92:	e0a2                	sd	s0,64(sp)
    80004b94:	fc26                	sd	s1,56(sp)
    80004b96:	f84a                	sd	s2,48(sp)
    80004b98:	f44e                	sd	s3,40(sp)
    80004b9a:	f052                	sd	s4,32(sp)
    80004b9c:	ec56                	sd	s5,24(sp)
    80004b9e:	e85a                	sd	s6,16(sp)
    80004ba0:	e45e                	sd	s7,8(sp)
    80004ba2:	0880                	addi	s0,sp,80
    80004ba4:	8b2a                	mv	s6,a0
    80004ba6:	0041fa97          	auipc	s5,0x41f
    80004baa:	b96a8a93          	addi	s5,s5,-1130 # 8042373c <log+0x2c>
  for (tail = 0; tail < log.lh.n; tail++) {
    80004bae:	4981                	li	s3,0
      printf("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80004bb0:	00004b97          	auipc	s7,0x4
    80004bb4:	a30b8b93          	addi	s7,s7,-1488 # 800085e0 <etext+0x5e0>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80004bb8:	0041fa17          	auipc	s4,0x41f
    80004bbc:	b58a0a13          	addi	s4,s4,-1192 # 80423710 <log>
    80004bc0:	a025                	j	80004be8 <install_trans+0x66>
      printf("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80004bc2:	000aa603          	lw	a2,0(s5)
    80004bc6:	85ce                	mv	a1,s3
    80004bc8:	855e                	mv	a0,s7
    80004bca:	931fb0ef          	jal	800004fa <printf>
    80004bce:	a839                	j	80004bec <install_trans+0x6a>
    brelse(lbuf);
    80004bd0:	854a                	mv	a0,s2
    80004bd2:	946ff0ef          	jal	80003d18 <brelse>
    brelse(dbuf);
    80004bd6:	8526                	mv	a0,s1
    80004bd8:	940ff0ef          	jal	80003d18 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80004bdc:	2985                	addiw	s3,s3,1
    80004bde:	0a91                	addi	s5,s5,4
    80004be0:	028a2783          	lw	a5,40(s4)
    80004be4:	04f9d663          	bge	s3,a5,80004c30 <install_trans+0xae>
    if(recovering) {
    80004be8:	fc0b1de3          	bnez	s6,80004bc2 <install_trans+0x40>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80004bec:	018a2583          	lw	a1,24(s4)
    80004bf0:	013585bb          	addw	a1,a1,s3
    80004bf4:	2585                	addiw	a1,a1,1
    80004bf6:	024a2503          	lw	a0,36(s4)
    80004bfa:	8beff0ef          	jal	80003cb8 <bread>
    80004bfe:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
    80004c00:	000aa583          	lw	a1,0(s5)
    80004c04:	024a2503          	lw	a0,36(s4)
    80004c08:	8b0ff0ef          	jal	80003cb8 <bread>
    80004c0c:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    80004c0e:	40000613          	li	a2,1024
    80004c12:	06890593          	addi	a1,s2,104
    80004c16:	06850513          	addi	a0,a0,104
    80004c1a:	e1afc0ef          	jal	80001234 <memmove>
    bwrite(dbuf);  // write dst to disk
    80004c1e:	8526                	mv	a0,s1
    80004c20:	8c4ff0ef          	jal	80003ce4 <bwrite>
    if(recovering == 0)
    80004c24:	fa0b16e3          	bnez	s6,80004bd0 <install_trans+0x4e>
      bunpin(dbuf);
    80004c28:	8526                	mv	a0,s1
    80004c2a:	9aaff0ef          	jal	80003dd4 <bunpin>
    80004c2e:	b74d                	j	80004bd0 <install_trans+0x4e>
}
    80004c30:	60a6                	ld	ra,72(sp)
    80004c32:	6406                	ld	s0,64(sp)
    80004c34:	74e2                	ld	s1,56(sp)
    80004c36:	7942                	ld	s2,48(sp)
    80004c38:	79a2                	ld	s3,40(sp)
    80004c3a:	7a02                	ld	s4,32(sp)
    80004c3c:	6ae2                	ld	s5,24(sp)
    80004c3e:	6b42                	ld	s6,16(sp)
    80004c40:	6ba2                	ld	s7,8(sp)
    80004c42:	6161                	addi	sp,sp,80
    80004c44:	8082                	ret
    80004c46:	8082                	ret

0000000080004c48 <initlog>:
{
    80004c48:	7179                	addi	sp,sp,-48
    80004c4a:	f406                	sd	ra,40(sp)
    80004c4c:	f022                	sd	s0,32(sp)
    80004c4e:	ec26                	sd	s1,24(sp)
    80004c50:	e84a                	sd	s2,16(sp)
    80004c52:	e44e                	sd	s3,8(sp)
    80004c54:	1800                	addi	s0,sp,48
    80004c56:	892a                	mv	s2,a0
    80004c58:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80004c5a:	0041f497          	auipc	s1,0x41f
    80004c5e:	ab648493          	addi	s1,s1,-1354 # 80423710 <log>
    80004c62:	00004597          	auipc	a1,0x4
    80004c66:	99e58593          	addi	a1,a1,-1634 # 80008600 <etext+0x600>
    80004c6a:	8526                	mv	a0,s1
    80004c6c:	c18fc0ef          	jal	80001084 <initlock>
  log.start = sb->logstart;
    80004c70:	0149a583          	lw	a1,20(s3)
    80004c74:	cc8c                	sw	a1,24(s1)
  log.dev = dev;
    80004c76:	0324a223          	sw	s2,36(s1)
  struct buf *buf = bread(log.dev, log.start);
    80004c7a:	854a                	mv	a0,s2
    80004c7c:	83cff0ef          	jal	80003cb8 <bread>
  log.lh.n = lh->n;
    80004c80:	5530                	lw	a2,104(a0)
    80004c82:	d490                	sw	a2,40(s1)
  for (i = 0; i < log.lh.n; i++) {
    80004c84:	00c05f63          	blez	a2,80004ca2 <initlog+0x5a>
    80004c88:	87aa                	mv	a5,a0
    80004c8a:	0041f717          	auipc	a4,0x41f
    80004c8e:	ab270713          	addi	a4,a4,-1358 # 8042373c <log+0x2c>
    80004c92:	060a                	slli	a2,a2,0x2
    80004c94:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80004c96:	57f4                	lw	a3,108(a5)
    80004c98:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80004c9a:	0791                	addi	a5,a5,4
    80004c9c:	0711                	addi	a4,a4,4
    80004c9e:	fec79ce3          	bne	a5,a2,80004c96 <initlog+0x4e>
  brelse(buf);
    80004ca2:	876ff0ef          	jal	80003d18 <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80004ca6:	4505                	li	a0,1
    80004ca8:	edbff0ef          	jal	80004b82 <install_trans>
  log.lh.n = 0;
    80004cac:	0041f797          	auipc	a5,0x41f
    80004cb0:	a807a623          	sw	zero,-1396(a5) # 80423738 <log+0x28>
  write_head(); // clear the log
    80004cb4:	e71ff0ef          	jal	80004b24 <write_head>
}
    80004cb8:	70a2                	ld	ra,40(sp)
    80004cba:	7402                	ld	s0,32(sp)
    80004cbc:	64e2                	ld	s1,24(sp)
    80004cbe:	6942                	ld	s2,16(sp)
    80004cc0:	69a2                	ld	s3,8(sp)
    80004cc2:	6145                	addi	sp,sp,48
    80004cc4:	8082                	ret

0000000080004cc6 <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80004cc6:	1101                	addi	sp,sp,-32
    80004cc8:	ec06                	sd	ra,24(sp)
    80004cca:	e822                	sd	s0,16(sp)
    80004ccc:	e426                	sd	s1,8(sp)
    80004cce:	e04a                	sd	s2,0(sp)
    80004cd0:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80004cd2:	0041f517          	auipc	a0,0x41f
    80004cd6:	a3e50513          	addi	a0,a0,-1474 # 80423710 <log>
    80004cda:	c2afc0ef          	jal	80001104 <acquire>
  while(1){
    if(log.committing){
    80004cde:	0041f497          	auipc	s1,0x41f
    80004ce2:	a3248493          	addi	s1,s1,-1486 # 80423710 <log>
      sleep(&log, &log.lock);
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGBLOCKS){
    80004ce6:	4979                	li	s2,30
    80004ce8:	a029                	j	80004cf2 <begin_op+0x2c>
      sleep(&log, &log.lock);
    80004cea:	85a6                	mv	a1,s1
    80004cec:	8526                	mv	a0,s1
    80004cee:	af1fd0ef          	jal	800027de <sleep>
    if(log.committing){
    80004cf2:	509c                	lw	a5,32(s1)
    80004cf4:	fbfd                	bnez	a5,80004cea <begin_op+0x24>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGBLOCKS){
    80004cf6:	4cd8                	lw	a4,28(s1)
    80004cf8:	2705                	addiw	a4,a4,1
    80004cfa:	0027179b          	slliw	a5,a4,0x2
    80004cfe:	9fb9                	addw	a5,a5,a4
    80004d00:	0017979b          	slliw	a5,a5,0x1
    80004d04:	5494                	lw	a3,40(s1)
    80004d06:	9fb5                	addw	a5,a5,a3
    80004d08:	00f95763          	bge	s2,a5,80004d16 <begin_op+0x50>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
    80004d0c:	85a6                	mv	a1,s1
    80004d0e:	8526                	mv	a0,s1
    80004d10:	acffd0ef          	jal	800027de <sleep>
    80004d14:	bff9                	j	80004cf2 <begin_op+0x2c>
    } else {
      log.outstanding += 1;
    80004d16:	0041f517          	auipc	a0,0x41f
    80004d1a:	9fa50513          	addi	a0,a0,-1542 # 80423710 <log>
    80004d1e:	cd58                	sw	a4,28(a0)
      release(&log.lock);
    80004d20:	c7cfc0ef          	jal	8000119c <release>
      break;
    }
  }
}
    80004d24:	60e2                	ld	ra,24(sp)
    80004d26:	6442                	ld	s0,16(sp)
    80004d28:	64a2                	ld	s1,8(sp)
    80004d2a:	6902                	ld	s2,0(sp)
    80004d2c:	6105                	addi	sp,sp,32
    80004d2e:	8082                	ret

0000000080004d30 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    80004d30:	7139                	addi	sp,sp,-64
    80004d32:	fc06                	sd	ra,56(sp)
    80004d34:	f822                	sd	s0,48(sp)
    80004d36:	f426                	sd	s1,40(sp)
    80004d38:	f04a                	sd	s2,32(sp)
    80004d3a:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    80004d3c:	0041f497          	auipc	s1,0x41f
    80004d40:	9d448493          	addi	s1,s1,-1580 # 80423710 <log>
    80004d44:	8526                	mv	a0,s1
    80004d46:	bbefc0ef          	jal	80001104 <acquire>
  log.outstanding -= 1;
    80004d4a:	4cdc                	lw	a5,28(s1)
    80004d4c:	37fd                	addiw	a5,a5,-1
    80004d4e:	0007891b          	sext.w	s2,a5
    80004d52:	ccdc                	sw	a5,28(s1)
  if(log.committing)
    80004d54:	509c                	lw	a5,32(s1)
    80004d56:	ef9d                	bnez	a5,80004d94 <end_op+0x64>
    panic("log.committing");
  if(log.outstanding == 0){
    80004d58:	04091763          	bnez	s2,80004da6 <end_op+0x76>
    do_commit = 1;
    log.committing = 1;
    80004d5c:	0041f497          	auipc	s1,0x41f
    80004d60:	9b448493          	addi	s1,s1,-1612 # 80423710 <log>
    80004d64:	4785                	li	a5,1
    80004d66:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80004d68:	8526                	mv	a0,s1
    80004d6a:	c32fc0ef          	jal	8000119c <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    80004d6e:	549c                	lw	a5,40(s1)
    80004d70:	04f04b63          	bgtz	a5,80004dc6 <end_op+0x96>
    acquire(&log.lock);
    80004d74:	0041f497          	auipc	s1,0x41f
    80004d78:	99c48493          	addi	s1,s1,-1636 # 80423710 <log>
    80004d7c:	8526                	mv	a0,s1
    80004d7e:	b86fc0ef          	jal	80001104 <acquire>
    log.committing = 0;
    80004d82:	0204a023          	sw	zero,32(s1)
    wakeup(&log);
    80004d86:	8526                	mv	a0,s1
    80004d88:	aa3fd0ef          	jal	8000282a <wakeup>
    release(&log.lock);
    80004d8c:	8526                	mv	a0,s1
    80004d8e:	c0efc0ef          	jal	8000119c <release>
}
    80004d92:	a025                	j	80004dba <end_op+0x8a>
    80004d94:	ec4e                	sd	s3,24(sp)
    80004d96:	e852                	sd	s4,16(sp)
    80004d98:	e456                	sd	s5,8(sp)
    panic("log.committing");
    80004d9a:	00004517          	auipc	a0,0x4
    80004d9e:	86e50513          	addi	a0,a0,-1938 # 80008608 <etext+0x608>
    80004da2:	a3ffb0ef          	jal	800007e0 <panic>
    wakeup(&log);
    80004da6:	0041f497          	auipc	s1,0x41f
    80004daa:	96a48493          	addi	s1,s1,-1686 # 80423710 <log>
    80004dae:	8526                	mv	a0,s1
    80004db0:	a7bfd0ef          	jal	8000282a <wakeup>
  release(&log.lock);
    80004db4:	8526                	mv	a0,s1
    80004db6:	be6fc0ef          	jal	8000119c <release>
}
    80004dba:	70e2                	ld	ra,56(sp)
    80004dbc:	7442                	ld	s0,48(sp)
    80004dbe:	74a2                	ld	s1,40(sp)
    80004dc0:	7902                	ld	s2,32(sp)
    80004dc2:	6121                	addi	sp,sp,64
    80004dc4:	8082                	ret
    80004dc6:	ec4e                	sd	s3,24(sp)
    80004dc8:	e852                	sd	s4,16(sp)
    80004dca:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    80004dcc:	0041fa97          	auipc	s5,0x41f
    80004dd0:	970a8a93          	addi	s5,s5,-1680 # 8042373c <log+0x2c>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
    80004dd4:	0041fa17          	auipc	s4,0x41f
    80004dd8:	93ca0a13          	addi	s4,s4,-1732 # 80423710 <log>
    80004ddc:	018a2583          	lw	a1,24(s4)
    80004de0:	012585bb          	addw	a1,a1,s2
    80004de4:	2585                	addiw	a1,a1,1
    80004de6:	024a2503          	lw	a0,36(s4)
    80004dea:	ecffe0ef          	jal	80003cb8 <bread>
    80004dee:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    80004df0:	000aa583          	lw	a1,0(s5)
    80004df4:	024a2503          	lw	a0,36(s4)
    80004df8:	ec1fe0ef          	jal	80003cb8 <bread>
    80004dfc:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80004dfe:	40000613          	li	a2,1024
    80004e02:	06850593          	addi	a1,a0,104
    80004e06:	06848513          	addi	a0,s1,104
    80004e0a:	c2afc0ef          	jal	80001234 <memmove>
    bwrite(to);  // write the log
    80004e0e:	8526                	mv	a0,s1
    80004e10:	ed5fe0ef          	jal	80003ce4 <bwrite>
    brelse(from);
    80004e14:	854e                	mv	a0,s3
    80004e16:	f03fe0ef          	jal	80003d18 <brelse>
    brelse(to);
    80004e1a:	8526                	mv	a0,s1
    80004e1c:	efdfe0ef          	jal	80003d18 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80004e20:	2905                	addiw	s2,s2,1
    80004e22:	0a91                	addi	s5,s5,4
    80004e24:	028a2783          	lw	a5,40(s4)
    80004e28:	faf94ae3          	blt	s2,a5,80004ddc <end_op+0xac>
    write_log();     // Write modified blocks from cache to log
    write_head();    // Write header to disk -- the real commit
    80004e2c:	cf9ff0ef          	jal	80004b24 <write_head>
    install_trans(0); // Now install writes to home locations
    80004e30:	4501                	li	a0,0
    80004e32:	d51ff0ef          	jal	80004b82 <install_trans>
    log.lh.n = 0;
    80004e36:	0041f797          	auipc	a5,0x41f
    80004e3a:	9007a123          	sw	zero,-1790(a5) # 80423738 <log+0x28>
    write_head();    // Erase the transaction from the log
    80004e3e:	ce7ff0ef          	jal	80004b24 <write_head>
    80004e42:	69e2                	ld	s3,24(sp)
    80004e44:	6a42                	ld	s4,16(sp)
    80004e46:	6aa2                	ld	s5,8(sp)
    80004e48:	b735                	j	80004d74 <end_op+0x44>

0000000080004e4a <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80004e4a:	1101                	addi	sp,sp,-32
    80004e4c:	ec06                	sd	ra,24(sp)
    80004e4e:	e822                	sd	s0,16(sp)
    80004e50:	e426                	sd	s1,8(sp)
    80004e52:	e04a                	sd	s2,0(sp)
    80004e54:	1000                	addi	s0,sp,32
    80004e56:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    80004e58:	0041f917          	auipc	s2,0x41f
    80004e5c:	8b890913          	addi	s2,s2,-1864 # 80423710 <log>
    80004e60:	854a                	mv	a0,s2
    80004e62:	aa2fc0ef          	jal	80001104 <acquire>
  if (log.lh.n >= LOGBLOCKS)
    80004e66:	02892603          	lw	a2,40(s2)
    80004e6a:	47f5                	li	a5,29
    80004e6c:	04c7cc63          	blt	a5,a2,80004ec4 <log_write+0x7a>
    panic("too big a transaction");
  if (log.outstanding < 1)
    80004e70:	0041f797          	auipc	a5,0x41f
    80004e74:	8bc7a783          	lw	a5,-1860(a5) # 8042372c <log+0x1c>
    80004e78:	04f05c63          	blez	a5,80004ed0 <log_write+0x86>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    80004e7c:	4781                	li	a5,0
    80004e7e:	04c05f63          	blez	a2,80004edc <log_write+0x92>
    if (log.lh.block[i] == b->blockno)   // log absorption
    80004e82:	4ccc                	lw	a1,28(s1)
    80004e84:	0041f717          	auipc	a4,0x41f
    80004e88:	8b870713          	addi	a4,a4,-1864 # 8042373c <log+0x2c>
  for (i = 0; i < log.lh.n; i++) {
    80004e8c:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno)   // log absorption
    80004e8e:	4314                	lw	a3,0(a4)
    80004e90:	04b68663          	beq	a3,a1,80004edc <log_write+0x92>
  for (i = 0; i < log.lh.n; i++) {
    80004e94:	2785                	addiw	a5,a5,1
    80004e96:	0711                	addi	a4,a4,4
    80004e98:	fef61be3          	bne	a2,a5,80004e8e <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    80004e9c:	0621                	addi	a2,a2,8
    80004e9e:	060a                	slli	a2,a2,0x2
    80004ea0:	0041f797          	auipc	a5,0x41f
    80004ea4:	87078793          	addi	a5,a5,-1936 # 80423710 <log>
    80004ea8:	97b2                	add	a5,a5,a2
    80004eaa:	4cd8                	lw	a4,28(s1)
    80004eac:	c7d8                	sw	a4,12(a5)
  if (i == log.lh.n) {  // Add new block to log?
    bpin(b);
    80004eae:	8526                	mv	a0,s1
    80004eb0:	ef1fe0ef          	jal	80003da0 <bpin>
    log.lh.n++;
    80004eb4:	0041f717          	auipc	a4,0x41f
    80004eb8:	85c70713          	addi	a4,a4,-1956 # 80423710 <log>
    80004ebc:	571c                	lw	a5,40(a4)
    80004ebe:	2785                	addiw	a5,a5,1
    80004ec0:	d71c                	sw	a5,40(a4)
    80004ec2:	a80d                	j	80004ef4 <log_write+0xaa>
    panic("too big a transaction");
    80004ec4:	00003517          	auipc	a0,0x3
    80004ec8:	75450513          	addi	a0,a0,1876 # 80008618 <etext+0x618>
    80004ecc:	915fb0ef          	jal	800007e0 <panic>
    panic("log_write outside of trans");
    80004ed0:	00003517          	auipc	a0,0x3
    80004ed4:	76050513          	addi	a0,a0,1888 # 80008630 <etext+0x630>
    80004ed8:	909fb0ef          	jal	800007e0 <panic>
  log.lh.block[i] = b->blockno;
    80004edc:	00878693          	addi	a3,a5,8
    80004ee0:	068a                	slli	a3,a3,0x2
    80004ee2:	0041f717          	auipc	a4,0x41f
    80004ee6:	82e70713          	addi	a4,a4,-2002 # 80423710 <log>
    80004eea:	9736                	add	a4,a4,a3
    80004eec:	4cd4                	lw	a3,28(s1)
    80004eee:	c754                	sw	a3,12(a4)
  if (i == log.lh.n) {  // Add new block to log?
    80004ef0:	faf60fe3          	beq	a2,a5,80004eae <log_write+0x64>
  }
  release(&log.lock);
    80004ef4:	0041f517          	auipc	a0,0x41f
    80004ef8:	81c50513          	addi	a0,a0,-2020 # 80423710 <log>
    80004efc:	aa0fc0ef          	jal	8000119c <release>
}
    80004f00:	60e2                	ld	ra,24(sp)
    80004f02:	6442                	ld	s0,16(sp)
    80004f04:	64a2                	ld	s1,8(sp)
    80004f06:	6902                	ld	s2,0(sp)
    80004f08:	6105                	addi	sp,sp,32
    80004f0a:	8082                	ret

0000000080004f0c <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    80004f0c:	1101                	addi	sp,sp,-32
    80004f0e:	ec06                	sd	ra,24(sp)
    80004f10:	e822                	sd	s0,16(sp)
    80004f12:	e426                	sd	s1,8(sp)
    80004f14:	e04a                	sd	s2,0(sp)
    80004f16:	1000                	addi	s0,sp,32
    80004f18:	84aa                	mv	s1,a0
    80004f1a:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    80004f1c:	00003597          	auipc	a1,0x3
    80004f20:	73458593          	addi	a1,a1,1844 # 80008650 <etext+0x650>
    80004f24:	0521                	addi	a0,a0,8
    80004f26:	95efc0ef          	jal	80001084 <initlock>
  lk->name = name;
    80004f2a:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    80004f2e:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80004f32:	0204a423          	sw	zero,40(s1)
}
    80004f36:	60e2                	ld	ra,24(sp)
    80004f38:	6442                	ld	s0,16(sp)
    80004f3a:	64a2                	ld	s1,8(sp)
    80004f3c:	6902                	ld	s2,0(sp)
    80004f3e:	6105                	addi	sp,sp,32
    80004f40:	8082                	ret

0000000080004f42 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    80004f42:	1101                	addi	sp,sp,-32
    80004f44:	ec06                	sd	ra,24(sp)
    80004f46:	e822                	sd	s0,16(sp)
    80004f48:	e426                	sd	s1,8(sp)
    80004f4a:	e04a                	sd	s2,0(sp)
    80004f4c:	1000                	addi	s0,sp,32
    80004f4e:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80004f50:	00850913          	addi	s2,a0,8
    80004f54:	854a                	mv	a0,s2
    80004f56:	9aefc0ef          	jal	80001104 <acquire>
  while (lk->locked) {
    80004f5a:	409c                	lw	a5,0(s1)
    80004f5c:	c799                	beqz	a5,80004f6a <acquiresleep+0x28>
    sleep(lk, &lk->lk);
    80004f5e:	85ca                	mv	a1,s2
    80004f60:	8526                	mv	a0,s1
    80004f62:	87dfd0ef          	jal	800027de <sleep>
  while (lk->locked) {
    80004f66:	409c                	lw	a5,0(s1)
    80004f68:	fbfd                	bnez	a5,80004f5e <acquiresleep+0x1c>
  }
  lk->locked = 1;
    80004f6a:	4785                	li	a5,1
    80004f6c:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    80004f6e:	8b0fd0ef          	jal	8000201e <myproc>
    80004f72:	591c                	lw	a5,48(a0)
    80004f74:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    80004f76:	854a                	mv	a0,s2
    80004f78:	a24fc0ef          	jal	8000119c <release>
}
    80004f7c:	60e2                	ld	ra,24(sp)
    80004f7e:	6442                	ld	s0,16(sp)
    80004f80:	64a2                	ld	s1,8(sp)
    80004f82:	6902                	ld	s2,0(sp)
    80004f84:	6105                	addi	sp,sp,32
    80004f86:	8082                	ret

0000000080004f88 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    80004f88:	1101                	addi	sp,sp,-32
    80004f8a:	ec06                	sd	ra,24(sp)
    80004f8c:	e822                	sd	s0,16(sp)
    80004f8e:	e426                	sd	s1,8(sp)
    80004f90:	e04a                	sd	s2,0(sp)
    80004f92:	1000                	addi	s0,sp,32
    80004f94:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80004f96:	00850913          	addi	s2,a0,8
    80004f9a:	854a                	mv	a0,s2
    80004f9c:	968fc0ef          	jal	80001104 <acquire>
  lk->locked = 0;
    80004fa0:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80004fa4:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    80004fa8:	8526                	mv	a0,s1
    80004faa:	881fd0ef          	jal	8000282a <wakeup>
  release(&lk->lk);
    80004fae:	854a                	mv	a0,s2
    80004fb0:	9ecfc0ef          	jal	8000119c <release>
}
    80004fb4:	60e2                	ld	ra,24(sp)
    80004fb6:	6442                	ld	s0,16(sp)
    80004fb8:	64a2                	ld	s1,8(sp)
    80004fba:	6902                	ld	s2,0(sp)
    80004fbc:	6105                	addi	sp,sp,32
    80004fbe:	8082                	ret

0000000080004fc0 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    80004fc0:	7179                	addi	sp,sp,-48
    80004fc2:	f406                	sd	ra,40(sp)
    80004fc4:	f022                	sd	s0,32(sp)
    80004fc6:	ec26                	sd	s1,24(sp)
    80004fc8:	e84a                	sd	s2,16(sp)
    80004fca:	1800                	addi	s0,sp,48
    80004fcc:	84aa                	mv	s1,a0
  int r;
  
  acquire(&lk->lk);
    80004fce:	00850913          	addi	s2,a0,8
    80004fd2:	854a                	mv	a0,s2
    80004fd4:	930fc0ef          	jal	80001104 <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    80004fd8:	409c                	lw	a5,0(s1)
    80004fda:	ef81                	bnez	a5,80004ff2 <holdingsleep+0x32>
    80004fdc:	4481                	li	s1,0
  release(&lk->lk);
    80004fde:	854a                	mv	a0,s2
    80004fe0:	9bcfc0ef          	jal	8000119c <release>
  return r;
}
    80004fe4:	8526                	mv	a0,s1
    80004fe6:	70a2                	ld	ra,40(sp)
    80004fe8:	7402                	ld	s0,32(sp)
    80004fea:	64e2                	ld	s1,24(sp)
    80004fec:	6942                	ld	s2,16(sp)
    80004fee:	6145                	addi	sp,sp,48
    80004ff0:	8082                	ret
    80004ff2:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    80004ff4:	0284a983          	lw	s3,40(s1)
    80004ff8:	826fd0ef          	jal	8000201e <myproc>
    80004ffc:	5904                	lw	s1,48(a0)
    80004ffe:	413484b3          	sub	s1,s1,s3
    80005002:	0014b493          	seqz	s1,s1
    80005006:	69a2                	ld	s3,8(sp)
    80005008:	bfd9                	j	80004fde <holdingsleep+0x1e>

000000008000500a <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    8000500a:	1141                	addi	sp,sp,-16
    8000500c:	e406                	sd	ra,8(sp)
    8000500e:	e022                	sd	s0,0(sp)
    80005010:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    80005012:	00003597          	auipc	a1,0x3
    80005016:	64e58593          	addi	a1,a1,1614 # 80008660 <etext+0x660>
    8000501a:	0041f517          	auipc	a0,0x41f
    8000501e:	83e50513          	addi	a0,a0,-1986 # 80423858 <ftable>
    80005022:	862fc0ef          	jal	80001084 <initlock>
}
    80005026:	60a2                	ld	ra,8(sp)
    80005028:	6402                	ld	s0,0(sp)
    8000502a:	0141                	addi	sp,sp,16
    8000502c:	8082                	ret

000000008000502e <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
    8000502e:	1101                	addi	sp,sp,-32
    80005030:	ec06                	sd	ra,24(sp)
    80005032:	e822                	sd	s0,16(sp)
    80005034:	e426                	sd	s1,8(sp)
    80005036:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    80005038:	0041f517          	auipc	a0,0x41f
    8000503c:	82050513          	addi	a0,a0,-2016 # 80423858 <ftable>
    80005040:	8c4fc0ef          	jal	80001104 <acquire>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    80005044:	0041f497          	auipc	s1,0x41f
    80005048:	82c48493          	addi	s1,s1,-2004 # 80423870 <ftable+0x18>
    8000504c:	0041f717          	auipc	a4,0x41f
    80005050:	7c470713          	addi	a4,a4,1988 # 80424810 <disk>
    if(f->ref == 0){
    80005054:	40dc                	lw	a5,4(s1)
    80005056:	cf89                	beqz	a5,80005070 <filealloc+0x42>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    80005058:	02848493          	addi	s1,s1,40
    8000505c:	fee49ce3          	bne	s1,a4,80005054 <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    80005060:	0041e517          	auipc	a0,0x41e
    80005064:	7f850513          	addi	a0,a0,2040 # 80423858 <ftable>
    80005068:	934fc0ef          	jal	8000119c <release>
  return 0;
    8000506c:	4481                	li	s1,0
    8000506e:	a809                	j	80005080 <filealloc+0x52>
      f->ref = 1;
    80005070:	4785                	li	a5,1
    80005072:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    80005074:	0041e517          	auipc	a0,0x41e
    80005078:	7e450513          	addi	a0,a0,2020 # 80423858 <ftable>
    8000507c:	920fc0ef          	jal	8000119c <release>
}
    80005080:	8526                	mv	a0,s1
    80005082:	60e2                	ld	ra,24(sp)
    80005084:	6442                	ld	s0,16(sp)
    80005086:	64a2                	ld	s1,8(sp)
    80005088:	6105                	addi	sp,sp,32
    8000508a:	8082                	ret

000000008000508c <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
    8000508c:	1101                	addi	sp,sp,-32
    8000508e:	ec06                	sd	ra,24(sp)
    80005090:	e822                	sd	s0,16(sp)
    80005092:	e426                	sd	s1,8(sp)
    80005094:	1000                	addi	s0,sp,32
    80005096:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    80005098:	0041e517          	auipc	a0,0x41e
    8000509c:	7c050513          	addi	a0,a0,1984 # 80423858 <ftable>
    800050a0:	864fc0ef          	jal	80001104 <acquire>
  if(f->ref < 1)
    800050a4:	40dc                	lw	a5,4(s1)
    800050a6:	02f05063          	blez	a5,800050c6 <filedup+0x3a>
    panic("filedup");
  f->ref++;
    800050aa:	2785                	addiw	a5,a5,1
    800050ac:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    800050ae:	0041e517          	auipc	a0,0x41e
    800050b2:	7aa50513          	addi	a0,a0,1962 # 80423858 <ftable>
    800050b6:	8e6fc0ef          	jal	8000119c <release>
  return f;
}
    800050ba:	8526                	mv	a0,s1
    800050bc:	60e2                	ld	ra,24(sp)
    800050be:	6442                	ld	s0,16(sp)
    800050c0:	64a2                	ld	s1,8(sp)
    800050c2:	6105                	addi	sp,sp,32
    800050c4:	8082                	ret
    panic("filedup");
    800050c6:	00003517          	auipc	a0,0x3
    800050ca:	5a250513          	addi	a0,a0,1442 # 80008668 <etext+0x668>
    800050ce:	f12fb0ef          	jal	800007e0 <panic>

00000000800050d2 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    800050d2:	7139                	addi	sp,sp,-64
    800050d4:	fc06                	sd	ra,56(sp)
    800050d6:	f822                	sd	s0,48(sp)
    800050d8:	f426                	sd	s1,40(sp)
    800050da:	0080                	addi	s0,sp,64
    800050dc:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    800050de:	0041e517          	auipc	a0,0x41e
    800050e2:	77a50513          	addi	a0,a0,1914 # 80423858 <ftable>
    800050e6:	81efc0ef          	jal	80001104 <acquire>
  if(f->ref < 1)
    800050ea:	40dc                	lw	a5,4(s1)
    800050ec:	04f05a63          	blez	a5,80005140 <fileclose+0x6e>
    panic("fileclose");
  if(--f->ref > 0){
    800050f0:	37fd                	addiw	a5,a5,-1
    800050f2:	0007871b          	sext.w	a4,a5
    800050f6:	c0dc                	sw	a5,4(s1)
    800050f8:	04e04e63          	bgtz	a4,80005154 <fileclose+0x82>
    800050fc:	f04a                	sd	s2,32(sp)
    800050fe:	ec4e                	sd	s3,24(sp)
    80005100:	e852                	sd	s4,16(sp)
    80005102:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    80005104:	0004a903          	lw	s2,0(s1)
    80005108:	0094ca83          	lbu	s5,9(s1)
    8000510c:	0104ba03          	ld	s4,16(s1)
    80005110:	0184b983          	ld	s3,24(s1)
  f->ref = 0;
    80005114:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    80005118:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    8000511c:	0041e517          	auipc	a0,0x41e
    80005120:	73c50513          	addi	a0,a0,1852 # 80423858 <ftable>
    80005124:	878fc0ef          	jal	8000119c <release>

  if(ff.type == FD_PIPE){
    80005128:	4785                	li	a5,1
    8000512a:	04f90063          	beq	s2,a5,8000516a <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if(ff.type == FD_INODE || ff.type == FD_DEVICE){
    8000512e:	3979                	addiw	s2,s2,-2
    80005130:	4785                	li	a5,1
    80005132:	0527f563          	bgeu	a5,s2,8000517c <fileclose+0xaa>
    80005136:	7902                	ld	s2,32(sp)
    80005138:	69e2                	ld	s3,24(sp)
    8000513a:	6a42                	ld	s4,16(sp)
    8000513c:	6aa2                	ld	s5,8(sp)
    8000513e:	a00d                	j	80005160 <fileclose+0x8e>
    80005140:	f04a                	sd	s2,32(sp)
    80005142:	ec4e                	sd	s3,24(sp)
    80005144:	e852                	sd	s4,16(sp)
    80005146:	e456                	sd	s5,8(sp)
    panic("fileclose");
    80005148:	00003517          	auipc	a0,0x3
    8000514c:	52850513          	addi	a0,a0,1320 # 80008670 <etext+0x670>
    80005150:	e90fb0ef          	jal	800007e0 <panic>
    release(&ftable.lock);
    80005154:	0041e517          	auipc	a0,0x41e
    80005158:	70450513          	addi	a0,a0,1796 # 80423858 <ftable>
    8000515c:	840fc0ef          	jal	8000119c <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    80005160:	70e2                	ld	ra,56(sp)
    80005162:	7442                	ld	s0,48(sp)
    80005164:	74a2                	ld	s1,40(sp)
    80005166:	6121                	addi	sp,sp,64
    80005168:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    8000516a:	85d6                	mv	a1,s5
    8000516c:	8552                	mv	a0,s4
    8000516e:	336000ef          	jal	800054a4 <pipeclose>
    80005172:	7902                	ld	s2,32(sp)
    80005174:	69e2                	ld	s3,24(sp)
    80005176:	6a42                	ld	s4,16(sp)
    80005178:	6aa2                	ld	s5,8(sp)
    8000517a:	b7dd                	j	80005160 <fileclose+0x8e>
    begin_op();
    8000517c:	b4bff0ef          	jal	80004cc6 <begin_op>
    iput(ff.ip);
    80005180:	854e                	mv	a0,s3
    80005182:	adcff0ef          	jal	8000445e <iput>
    end_op();
    80005186:	babff0ef          	jal	80004d30 <end_op>
    8000518a:	7902                	ld	s2,32(sp)
    8000518c:	69e2                	ld	s3,24(sp)
    8000518e:	6a42                	ld	s4,16(sp)
    80005190:	6aa2                	ld	s5,8(sp)
    80005192:	b7f9                	j	80005160 <fileclose+0x8e>

0000000080005194 <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    80005194:	715d                	addi	sp,sp,-80
    80005196:	e486                	sd	ra,72(sp)
    80005198:	e0a2                	sd	s0,64(sp)
    8000519a:	fc26                	sd	s1,56(sp)
    8000519c:	f44e                	sd	s3,40(sp)
    8000519e:	0880                	addi	s0,sp,80
    800051a0:	84aa                	mv	s1,a0
    800051a2:	89ae                	mv	s3,a1
  struct proc *p = myproc();
    800051a4:	e7bfc0ef          	jal	8000201e <myproc>
  struct stat st;
  
  if(f->type == FD_INODE || f->type == FD_DEVICE){
    800051a8:	409c                	lw	a5,0(s1)
    800051aa:	37f9                	addiw	a5,a5,-2
    800051ac:	4705                	li	a4,1
    800051ae:	04f76063          	bltu	a4,a5,800051ee <filestat+0x5a>
    800051b2:	f84a                	sd	s2,48(sp)
    800051b4:	892a                	mv	s2,a0
    ilock(f->ip);
    800051b6:	6c88                	ld	a0,24(s1)
    800051b8:	924ff0ef          	jal	800042dc <ilock>
    stati(f->ip, &st);
    800051bc:	fb840593          	addi	a1,s0,-72
    800051c0:	6c88                	ld	a0,24(s1)
    800051c2:	c80ff0ef          	jal	80004642 <stati>
    iunlock(f->ip);
    800051c6:	6c88                	ld	a0,24(s1)
    800051c8:	9c2ff0ef          	jal	8000438a <iunlock>
    if(copyout(p->pagetable, addr, (char *)&st, sizeof(st)) < 0)
    800051cc:	46e1                	li	a3,24
    800051ce:	fb840613          	addi	a2,s0,-72
    800051d2:	85ce                	mv	a1,s3
    800051d4:	09893503          	ld	a0,152(s2)
    800051d8:	b47fc0ef          	jal	80001d1e <copyout>
    800051dc:	41f5551b          	sraiw	a0,a0,0x1f
    800051e0:	7942                	ld	s2,48(sp)
      return -1;
    return 0;
  }
  return -1;
}
    800051e2:	60a6                	ld	ra,72(sp)
    800051e4:	6406                	ld	s0,64(sp)
    800051e6:	74e2                	ld	s1,56(sp)
    800051e8:	79a2                	ld	s3,40(sp)
    800051ea:	6161                	addi	sp,sp,80
    800051ec:	8082                	ret
  return -1;
    800051ee:	557d                	li	a0,-1
    800051f0:	bfcd                	j	800051e2 <filestat+0x4e>

00000000800051f2 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    800051f2:	7179                	addi	sp,sp,-48
    800051f4:	f406                	sd	ra,40(sp)
    800051f6:	f022                	sd	s0,32(sp)
    800051f8:	e84a                	sd	s2,16(sp)
    800051fa:	1800                	addi	s0,sp,48
  int r = 0;

  if(f->readable == 0)
    800051fc:	00854783          	lbu	a5,8(a0)
    80005200:	cfd1                	beqz	a5,8000529c <fileread+0xaa>
    80005202:	ec26                	sd	s1,24(sp)
    80005204:	e44e                	sd	s3,8(sp)
    80005206:	84aa                	mv	s1,a0
    80005208:	89ae                	mv	s3,a1
    8000520a:	8932                	mv	s2,a2
    return -1;

  if(f->type == FD_PIPE){
    8000520c:	411c                	lw	a5,0(a0)
    8000520e:	4705                	li	a4,1
    80005210:	04e78363          	beq	a5,a4,80005256 <fileread+0x64>
    r = piperead(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80005214:	470d                	li	a4,3
    80005216:	04e78763          	beq	a5,a4,80005264 <fileread+0x72>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if(f->type == FD_INODE){
    8000521a:	4709                	li	a4,2
    8000521c:	06e79a63          	bne	a5,a4,80005290 <fileread+0x9e>
    ilock(f->ip);
    80005220:	6d08                	ld	a0,24(a0)
    80005222:	8baff0ef          	jal	800042dc <ilock>
    if((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    80005226:	874a                	mv	a4,s2
    80005228:	5094                	lw	a3,32(s1)
    8000522a:	864e                	mv	a2,s3
    8000522c:	4585                	li	a1,1
    8000522e:	6c88                	ld	a0,24(s1)
    80005230:	c3cff0ef          	jal	8000466c <readi>
    80005234:	892a                	mv	s2,a0
    80005236:	00a05563          	blez	a0,80005240 <fileread+0x4e>
      f->off += r;
    8000523a:	509c                	lw	a5,32(s1)
    8000523c:	9fa9                	addw	a5,a5,a0
    8000523e:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    80005240:	6c88                	ld	a0,24(s1)
    80005242:	948ff0ef          	jal	8000438a <iunlock>
    80005246:	64e2                	ld	s1,24(sp)
    80005248:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    8000524a:	854a                	mv	a0,s2
    8000524c:	70a2                	ld	ra,40(sp)
    8000524e:	7402                	ld	s0,32(sp)
    80005250:	6942                	ld	s2,16(sp)
    80005252:	6145                	addi	sp,sp,48
    80005254:	8082                	ret
    r = piperead(f->pipe, addr, n);
    80005256:	6908                	ld	a0,16(a0)
    80005258:	388000ef          	jal	800055e0 <piperead>
    8000525c:	892a                	mv	s2,a0
    8000525e:	64e2                	ld	s1,24(sp)
    80005260:	69a2                	ld	s3,8(sp)
    80005262:	b7e5                	j	8000524a <fileread+0x58>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    80005264:	02451783          	lh	a5,36(a0)
    80005268:	03079693          	slli	a3,a5,0x30
    8000526c:	92c1                	srli	a3,a3,0x30
    8000526e:	4725                	li	a4,9
    80005270:	02d76863          	bltu	a4,a3,800052a0 <fileread+0xae>
    80005274:	0792                	slli	a5,a5,0x4
    80005276:	0041e717          	auipc	a4,0x41e
    8000527a:	54270713          	addi	a4,a4,1346 # 804237b8 <devsw>
    8000527e:	97ba                	add	a5,a5,a4
    80005280:	639c                	ld	a5,0(a5)
    80005282:	c39d                	beqz	a5,800052a8 <fileread+0xb6>
    r = devsw[f->major].read(1, addr, n);
    80005284:	4505                	li	a0,1
    80005286:	9782                	jalr	a5
    80005288:	892a                	mv	s2,a0
    8000528a:	64e2                	ld	s1,24(sp)
    8000528c:	69a2                	ld	s3,8(sp)
    8000528e:	bf75                	j	8000524a <fileread+0x58>
    panic("fileread");
    80005290:	00003517          	auipc	a0,0x3
    80005294:	3f050513          	addi	a0,a0,1008 # 80008680 <etext+0x680>
    80005298:	d48fb0ef          	jal	800007e0 <panic>
    return -1;
    8000529c:	597d                	li	s2,-1
    8000529e:	b775                	j	8000524a <fileread+0x58>
      return -1;
    800052a0:	597d                	li	s2,-1
    800052a2:	64e2                	ld	s1,24(sp)
    800052a4:	69a2                	ld	s3,8(sp)
    800052a6:	b755                	j	8000524a <fileread+0x58>
    800052a8:	597d                	li	s2,-1
    800052aa:	64e2                	ld	s1,24(sp)
    800052ac:	69a2                	ld	s3,8(sp)
    800052ae:	bf71                	j	8000524a <fileread+0x58>

00000000800052b0 <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if(f->writable == 0)
    800052b0:	00954783          	lbu	a5,9(a0)
    800052b4:	10078b63          	beqz	a5,800053ca <filewrite+0x11a>
{
    800052b8:	715d                	addi	sp,sp,-80
    800052ba:	e486                	sd	ra,72(sp)
    800052bc:	e0a2                	sd	s0,64(sp)
    800052be:	f84a                	sd	s2,48(sp)
    800052c0:	f052                	sd	s4,32(sp)
    800052c2:	e85a                	sd	s6,16(sp)
    800052c4:	0880                	addi	s0,sp,80
    800052c6:	892a                	mv	s2,a0
    800052c8:	8b2e                	mv	s6,a1
    800052ca:	8a32                	mv	s4,a2
    return -1;

  if(f->type == FD_PIPE){
    800052cc:	411c                	lw	a5,0(a0)
    800052ce:	4705                	li	a4,1
    800052d0:	02e78763          	beq	a5,a4,800052fe <filewrite+0x4e>
    ret = pipewrite(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    800052d4:	470d                	li	a4,3
    800052d6:	02e78863          	beq	a5,a4,80005306 <filewrite+0x56>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if(f->type == FD_INODE){
    800052da:	4709                	li	a4,2
    800052dc:	0ce79c63          	bne	a5,a4,800053b4 <filewrite+0x104>
    800052e0:	f44e                	sd	s3,40(sp)
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * BSIZE;
    int i = 0;
    while(i < n){
    800052e2:	0ac05863          	blez	a2,80005392 <filewrite+0xe2>
    800052e6:	fc26                	sd	s1,56(sp)
    800052e8:	ec56                	sd	s5,24(sp)
    800052ea:	e45e                	sd	s7,8(sp)
    800052ec:	e062                	sd	s8,0(sp)
    int i = 0;
    800052ee:	4981                	li	s3,0
      int n1 = n - i;
      if(n1 > max)
    800052f0:	6b85                	lui	s7,0x1
    800052f2:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    800052f6:	6c05                	lui	s8,0x1
    800052f8:	c00c0c1b          	addiw	s8,s8,-1024 # c00 <_entry-0x7ffff400>
    800052fc:	a8b5                	j	80005378 <filewrite+0xc8>
    ret = pipewrite(f->pipe, addr, n);
    800052fe:	6908                	ld	a0,16(a0)
    80005300:	1fc000ef          	jal	800054fc <pipewrite>
    80005304:	a04d                	j	800053a6 <filewrite+0xf6>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    80005306:	02451783          	lh	a5,36(a0)
    8000530a:	03079693          	slli	a3,a5,0x30
    8000530e:	92c1                	srli	a3,a3,0x30
    80005310:	4725                	li	a4,9
    80005312:	0ad76e63          	bltu	a4,a3,800053ce <filewrite+0x11e>
    80005316:	0792                	slli	a5,a5,0x4
    80005318:	0041e717          	auipc	a4,0x41e
    8000531c:	4a070713          	addi	a4,a4,1184 # 804237b8 <devsw>
    80005320:	97ba                	add	a5,a5,a4
    80005322:	679c                	ld	a5,8(a5)
    80005324:	c7dd                	beqz	a5,800053d2 <filewrite+0x122>
    ret = devsw[f->major].write(1, addr, n);
    80005326:	4505                	li	a0,1
    80005328:	9782                	jalr	a5
    8000532a:	a8b5                	j	800053a6 <filewrite+0xf6>
      if(n1 > max)
    8000532c:	00048a9b          	sext.w	s5,s1
        n1 = max;

      begin_op();
    80005330:	997ff0ef          	jal	80004cc6 <begin_op>
      ilock(f->ip);
    80005334:	01893503          	ld	a0,24(s2)
    80005338:	fa5fe0ef          	jal	800042dc <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    8000533c:	8756                	mv	a4,s5
    8000533e:	02092683          	lw	a3,32(s2)
    80005342:	01698633          	add	a2,s3,s6
    80005346:	4585                	li	a1,1
    80005348:	01893503          	ld	a0,24(s2)
    8000534c:	c1cff0ef          	jal	80004768 <writei>
    80005350:	84aa                	mv	s1,a0
    80005352:	00a05763          	blez	a0,80005360 <filewrite+0xb0>
        f->off += r;
    80005356:	02092783          	lw	a5,32(s2)
    8000535a:	9fa9                	addw	a5,a5,a0
    8000535c:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    80005360:	01893503          	ld	a0,24(s2)
    80005364:	826ff0ef          	jal	8000438a <iunlock>
      end_op();
    80005368:	9c9ff0ef          	jal	80004d30 <end_op>

      if(r != n1){
    8000536c:	029a9563          	bne	s5,s1,80005396 <filewrite+0xe6>
        // error from writei
        break;
      }
      i += r;
    80005370:	013489bb          	addw	s3,s1,s3
    while(i < n){
    80005374:	0149da63          	bge	s3,s4,80005388 <filewrite+0xd8>
      int n1 = n - i;
    80005378:	413a04bb          	subw	s1,s4,s3
      if(n1 > max)
    8000537c:	0004879b          	sext.w	a5,s1
    80005380:	fafbd6e3          	bge	s7,a5,8000532c <filewrite+0x7c>
    80005384:	84e2                	mv	s1,s8
    80005386:	b75d                	j	8000532c <filewrite+0x7c>
    80005388:	74e2                	ld	s1,56(sp)
    8000538a:	6ae2                	ld	s5,24(sp)
    8000538c:	6ba2                	ld	s7,8(sp)
    8000538e:	6c02                	ld	s8,0(sp)
    80005390:	a039                	j	8000539e <filewrite+0xee>
    int i = 0;
    80005392:	4981                	li	s3,0
    80005394:	a029                	j	8000539e <filewrite+0xee>
    80005396:	74e2                	ld	s1,56(sp)
    80005398:	6ae2                	ld	s5,24(sp)
    8000539a:	6ba2                	ld	s7,8(sp)
    8000539c:	6c02                	ld	s8,0(sp)
    }
    ret = (i == n ? n : -1);
    8000539e:	033a1c63          	bne	s4,s3,800053d6 <filewrite+0x126>
    800053a2:	8552                	mv	a0,s4
    800053a4:	79a2                	ld	s3,40(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    800053a6:	60a6                	ld	ra,72(sp)
    800053a8:	6406                	ld	s0,64(sp)
    800053aa:	7942                	ld	s2,48(sp)
    800053ac:	7a02                	ld	s4,32(sp)
    800053ae:	6b42                	ld	s6,16(sp)
    800053b0:	6161                	addi	sp,sp,80
    800053b2:	8082                	ret
    800053b4:	fc26                	sd	s1,56(sp)
    800053b6:	f44e                	sd	s3,40(sp)
    800053b8:	ec56                	sd	s5,24(sp)
    800053ba:	e45e                	sd	s7,8(sp)
    800053bc:	e062                	sd	s8,0(sp)
    panic("filewrite");
    800053be:	00003517          	auipc	a0,0x3
    800053c2:	2d250513          	addi	a0,a0,722 # 80008690 <etext+0x690>
    800053c6:	c1afb0ef          	jal	800007e0 <panic>
    return -1;
    800053ca:	557d                	li	a0,-1
}
    800053cc:	8082                	ret
      return -1;
    800053ce:	557d                	li	a0,-1
    800053d0:	bfd9                	j	800053a6 <filewrite+0xf6>
    800053d2:	557d                	li	a0,-1
    800053d4:	bfc9                	j	800053a6 <filewrite+0xf6>
    ret = (i == n ? n : -1);
    800053d6:	557d                	li	a0,-1
    800053d8:	79a2                	ld	s3,40(sp)
    800053da:	b7f1                	j	800053a6 <filewrite+0xf6>

00000000800053dc <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    800053dc:	7179                	addi	sp,sp,-48
    800053de:	f406                	sd	ra,40(sp)
    800053e0:	f022                	sd	s0,32(sp)
    800053e2:	ec26                	sd	s1,24(sp)
    800053e4:	e052                	sd	s4,0(sp)
    800053e6:	1800                	addi	s0,sp,48
    800053e8:	84aa                	mv	s1,a0
    800053ea:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    800053ec:	0005b023          	sd	zero,0(a1)
    800053f0:	00053023          	sd	zero,0(a0)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    800053f4:	c3bff0ef          	jal	8000502e <filealloc>
    800053f8:	e088                	sd	a0,0(s1)
    800053fa:	c549                	beqz	a0,80005484 <pipealloc+0xa8>
    800053fc:	c33ff0ef          	jal	8000502e <filealloc>
    80005400:	00aa3023          	sd	a0,0(s4)
    80005404:	cd25                	beqz	a0,8000547c <pipealloc+0xa0>
    80005406:	e84a                	sd	s2,16(sp)
    goto bad;
  if((pi = (struct pipe*)kalloc()) == 0)
    80005408:	f1efb0ef          	jal	80000b26 <kalloc>
    8000540c:	892a                	mv	s2,a0
    8000540e:	c12d                	beqz	a0,80005470 <pipealloc+0x94>
    80005410:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    80005412:	4985                	li	s3,1
    80005414:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    80005418:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    8000541c:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    80005420:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    80005424:	00003597          	auipc	a1,0x3
    80005428:	27c58593          	addi	a1,a1,636 # 800086a0 <etext+0x6a0>
    8000542c:	c59fb0ef          	jal	80001084 <initlock>
  (*f0)->type = FD_PIPE;
    80005430:	609c                	ld	a5,0(s1)
    80005432:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80005436:	609c                	ld	a5,0(s1)
    80005438:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    8000543c:	609c                	ld	a5,0(s1)
    8000543e:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    80005442:	609c                	ld	a5,0(s1)
    80005444:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    80005448:	000a3783          	ld	a5,0(s4)
    8000544c:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    80005450:	000a3783          	ld	a5,0(s4)
    80005454:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    80005458:	000a3783          	ld	a5,0(s4)
    8000545c:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    80005460:	000a3783          	ld	a5,0(s4)
    80005464:	0127b823          	sd	s2,16(a5)
  return 0;
    80005468:	4501                	li	a0,0
    8000546a:	6942                	ld	s2,16(sp)
    8000546c:	69a2                	ld	s3,8(sp)
    8000546e:	a01d                	j	80005494 <pipealloc+0xb8>

 bad:
  if(pi)
    kfree((char*)pi);
  if(*f0)
    80005470:	6088                	ld	a0,0(s1)
    80005472:	c119                	beqz	a0,80005478 <pipealloc+0x9c>
    80005474:	6942                	ld	s2,16(sp)
    80005476:	a029                	j	80005480 <pipealloc+0xa4>
    80005478:	6942                	ld	s2,16(sp)
    8000547a:	a029                	j	80005484 <pipealloc+0xa8>
    8000547c:	6088                	ld	a0,0(s1)
    8000547e:	c10d                	beqz	a0,800054a0 <pipealloc+0xc4>
    fileclose(*f0);
    80005480:	c53ff0ef          	jal	800050d2 <fileclose>
  if(*f1)
    80005484:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    80005488:	557d                	li	a0,-1
  if(*f1)
    8000548a:	c789                	beqz	a5,80005494 <pipealloc+0xb8>
    fileclose(*f1);
    8000548c:	853e                	mv	a0,a5
    8000548e:	c45ff0ef          	jal	800050d2 <fileclose>
  return -1;
    80005492:	557d                	li	a0,-1
}
    80005494:	70a2                	ld	ra,40(sp)
    80005496:	7402                	ld	s0,32(sp)
    80005498:	64e2                	ld	s1,24(sp)
    8000549a:	6a02                	ld	s4,0(sp)
    8000549c:	6145                	addi	sp,sp,48
    8000549e:	8082                	ret
  return -1;
    800054a0:	557d                	li	a0,-1
    800054a2:	bfcd                	j	80005494 <pipealloc+0xb8>

00000000800054a4 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    800054a4:	1101                	addi	sp,sp,-32
    800054a6:	ec06                	sd	ra,24(sp)
    800054a8:	e822                	sd	s0,16(sp)
    800054aa:	e426                	sd	s1,8(sp)
    800054ac:	e04a                	sd	s2,0(sp)
    800054ae:	1000                	addi	s0,sp,32
    800054b0:	84aa                	mv	s1,a0
    800054b2:	892e                	mv	s2,a1
  acquire(&pi->lock);
    800054b4:	c51fb0ef          	jal	80001104 <acquire>
  if(writable){
    800054b8:	02090763          	beqz	s2,800054e6 <pipeclose+0x42>
    pi->writeopen = 0;
    800054bc:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    800054c0:	21848513          	addi	a0,s1,536
    800054c4:	b66fd0ef          	jal	8000282a <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if(pi->readopen == 0 && pi->writeopen == 0){
    800054c8:	2204b783          	ld	a5,544(s1)
    800054cc:	e785                	bnez	a5,800054f4 <pipeclose+0x50>
    release(&pi->lock);
    800054ce:	8526                	mv	a0,s1
    800054d0:	ccdfb0ef          	jal	8000119c <release>
    kfree((char*)pi);
    800054d4:	8526                	mv	a0,s1
    800054d6:	d46fb0ef          	jal	80000a1c <kfree>
  } else
    release(&pi->lock);
}
    800054da:	60e2                	ld	ra,24(sp)
    800054dc:	6442                	ld	s0,16(sp)
    800054de:	64a2                	ld	s1,8(sp)
    800054e0:	6902                	ld	s2,0(sp)
    800054e2:	6105                	addi	sp,sp,32
    800054e4:	8082                	ret
    pi->readopen = 0;
    800054e6:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    800054ea:	21c48513          	addi	a0,s1,540
    800054ee:	b3cfd0ef          	jal	8000282a <wakeup>
    800054f2:	bfd9                	j	800054c8 <pipeclose+0x24>
    release(&pi->lock);
    800054f4:	8526                	mv	a0,s1
    800054f6:	ca7fb0ef          	jal	8000119c <release>
}
    800054fa:	b7c5                	j	800054da <pipeclose+0x36>

00000000800054fc <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    800054fc:	711d                	addi	sp,sp,-96
    800054fe:	ec86                	sd	ra,88(sp)
    80005500:	e8a2                	sd	s0,80(sp)
    80005502:	e4a6                	sd	s1,72(sp)
    80005504:	e0ca                	sd	s2,64(sp)
    80005506:	fc4e                	sd	s3,56(sp)
    80005508:	f852                	sd	s4,48(sp)
    8000550a:	f456                	sd	s5,40(sp)
    8000550c:	1080                	addi	s0,sp,96
    8000550e:	84aa                	mv	s1,a0
    80005510:	8aae                	mv	s5,a1
    80005512:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    80005514:	b0bfc0ef          	jal	8000201e <myproc>
    80005518:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    8000551a:	8526                	mv	a0,s1
    8000551c:	be9fb0ef          	jal	80001104 <acquire>
  while(i < n){
    80005520:	0b405a63          	blez	s4,800055d4 <pipewrite+0xd8>
    80005524:	f05a                	sd	s6,32(sp)
    80005526:	ec5e                	sd	s7,24(sp)
    80005528:	e862                	sd	s8,16(sp)
  int i = 0;
    8000552a:	4901                	li	s2,0
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
      wakeup(&pi->nread);
      sleep(&pi->nwrite, &pi->lock);
    } else {
      char ch;
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    8000552c:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    8000552e:	21848c13          	addi	s8,s1,536
      sleep(&pi->nwrite, &pi->lock);
    80005532:	21c48b93          	addi	s7,s1,540
    80005536:	a81d                	j	8000556c <pipewrite+0x70>
      release(&pi->lock);
    80005538:	8526                	mv	a0,s1
    8000553a:	c63fb0ef          	jal	8000119c <release>
      return -1;
    8000553e:	597d                	li	s2,-1
    80005540:	7b02                	ld	s6,32(sp)
    80005542:	6be2                	ld	s7,24(sp)
    80005544:	6c42                	ld	s8,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80005546:	854a                	mv	a0,s2
    80005548:	60e6                	ld	ra,88(sp)
    8000554a:	6446                	ld	s0,80(sp)
    8000554c:	64a6                	ld	s1,72(sp)
    8000554e:	6906                	ld	s2,64(sp)
    80005550:	79e2                	ld	s3,56(sp)
    80005552:	7a42                	ld	s4,48(sp)
    80005554:	7aa2                	ld	s5,40(sp)
    80005556:	6125                	addi	sp,sp,96
    80005558:	8082                	ret
      wakeup(&pi->nread);
    8000555a:	8562                	mv	a0,s8
    8000555c:	acefd0ef          	jal	8000282a <wakeup>
      sleep(&pi->nwrite, &pi->lock);
    80005560:	85a6                	mv	a1,s1
    80005562:	855e                	mv	a0,s7
    80005564:	a7afd0ef          	jal	800027de <sleep>
  while(i < n){
    80005568:	05495b63          	bge	s2,s4,800055be <pipewrite+0xc2>
    if(pi->readopen == 0 || killed(pr)){
    8000556c:	2204a783          	lw	a5,544(s1)
    80005570:	d7e1                	beqz	a5,80005538 <pipewrite+0x3c>
    80005572:	854e                	mv	a0,s3
    80005574:	ca2fd0ef          	jal	80002a16 <killed>
    80005578:	f161                	bnez	a0,80005538 <pipewrite+0x3c>
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
    8000557a:	2184a783          	lw	a5,536(s1)
    8000557e:	21c4a703          	lw	a4,540(s1)
    80005582:	2007879b          	addiw	a5,a5,512
    80005586:	fcf70ae3          	beq	a4,a5,8000555a <pipewrite+0x5e>
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    8000558a:	4685                	li	a3,1
    8000558c:	01590633          	add	a2,s2,s5
    80005590:	faf40593          	addi	a1,s0,-81
    80005594:	0989b503          	ld	a0,152(s3)
    80005598:	86bfc0ef          	jal	80001e02 <copyin>
    8000559c:	03650e63          	beq	a0,s6,800055d8 <pipewrite+0xdc>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    800055a0:	21c4a783          	lw	a5,540(s1)
    800055a4:	0017871b          	addiw	a4,a5,1
    800055a8:	20e4ae23          	sw	a4,540(s1)
    800055ac:	1ff7f793          	andi	a5,a5,511
    800055b0:	97a6                	add	a5,a5,s1
    800055b2:	faf44703          	lbu	a4,-81(s0)
    800055b6:	00e78c23          	sb	a4,24(a5)
      i++;
    800055ba:	2905                	addiw	s2,s2,1
    800055bc:	b775                	j	80005568 <pipewrite+0x6c>
    800055be:	7b02                	ld	s6,32(sp)
    800055c0:	6be2                	ld	s7,24(sp)
    800055c2:	6c42                	ld	s8,16(sp)
  wakeup(&pi->nread);
    800055c4:	21848513          	addi	a0,s1,536
    800055c8:	a62fd0ef          	jal	8000282a <wakeup>
  release(&pi->lock);
    800055cc:	8526                	mv	a0,s1
    800055ce:	bcffb0ef          	jal	8000119c <release>
  return i;
    800055d2:	bf95                	j	80005546 <pipewrite+0x4a>
  int i = 0;
    800055d4:	4901                	li	s2,0
    800055d6:	b7fd                	j	800055c4 <pipewrite+0xc8>
    800055d8:	7b02                	ld	s6,32(sp)
    800055da:	6be2                	ld	s7,24(sp)
    800055dc:	6c42                	ld	s8,16(sp)
    800055de:	b7dd                	j	800055c4 <pipewrite+0xc8>

00000000800055e0 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    800055e0:	715d                	addi	sp,sp,-80
    800055e2:	e486                	sd	ra,72(sp)
    800055e4:	e0a2                	sd	s0,64(sp)
    800055e6:	fc26                	sd	s1,56(sp)
    800055e8:	f84a                	sd	s2,48(sp)
    800055ea:	f44e                	sd	s3,40(sp)
    800055ec:	f052                	sd	s4,32(sp)
    800055ee:	ec56                	sd	s5,24(sp)
    800055f0:	0880                	addi	s0,sp,80
    800055f2:	84aa                	mv	s1,a0
    800055f4:	892e                	mv	s2,a1
    800055f6:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    800055f8:	a27fc0ef          	jal	8000201e <myproc>
    800055fc:	8a2a                	mv	s4,a0
  char ch;

  acquire(&pi->lock);
    800055fe:	8526                	mv	a0,s1
    80005600:	b05fb0ef          	jal	80001104 <acquire>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80005604:	2184a703          	lw	a4,536(s1)
    80005608:	21c4a783          	lw	a5,540(s1)
    if(killed(pr)){
      release(&pi->lock);
      return -1;
    }
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    8000560c:	21848993          	addi	s3,s1,536
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80005610:	02f71563          	bne	a4,a5,8000563a <piperead+0x5a>
    80005614:	2244a783          	lw	a5,548(s1)
    80005618:	cb85                	beqz	a5,80005648 <piperead+0x68>
    if(killed(pr)){
    8000561a:	8552                	mv	a0,s4
    8000561c:	bfafd0ef          	jal	80002a16 <killed>
    80005620:	ed19                	bnez	a0,8000563e <piperead+0x5e>
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80005622:	85a6                	mv	a1,s1
    80005624:	854e                	mv	a0,s3
    80005626:	9b8fd0ef          	jal	800027de <sleep>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    8000562a:	2184a703          	lw	a4,536(s1)
    8000562e:	21c4a783          	lw	a5,540(s1)
    80005632:	fef701e3          	beq	a4,a5,80005614 <piperead+0x34>
    80005636:	e85a                	sd	s6,16(sp)
    80005638:	a809                	j	8000564a <piperead+0x6a>
    8000563a:	e85a                	sd	s6,16(sp)
    8000563c:	a039                	j	8000564a <piperead+0x6a>
      release(&pi->lock);
    8000563e:	8526                	mv	a0,s1
    80005640:	b5dfb0ef          	jal	8000119c <release>
      return -1;
    80005644:	59fd                	li	s3,-1
    80005646:	a8b9                	j	800056a4 <piperead+0xc4>
    80005648:	e85a                	sd	s6,16(sp)
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    8000564a:	4981                	li	s3,0
    if(pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread % PIPESIZE];
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1) {
    8000564c:	5b7d                	li	s6,-1
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    8000564e:	05505363          	blez	s5,80005694 <piperead+0xb4>
    if(pi->nread == pi->nwrite)
    80005652:	2184a783          	lw	a5,536(s1)
    80005656:	21c4a703          	lw	a4,540(s1)
    8000565a:	02f70d63          	beq	a4,a5,80005694 <piperead+0xb4>
    ch = pi->data[pi->nread % PIPESIZE];
    8000565e:	1ff7f793          	andi	a5,a5,511
    80005662:	97a6                	add	a5,a5,s1
    80005664:	0187c783          	lbu	a5,24(a5)
    80005668:	faf40fa3          	sb	a5,-65(s0)
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1) {
    8000566c:	4685                	li	a3,1
    8000566e:	fbf40613          	addi	a2,s0,-65
    80005672:	85ca                	mv	a1,s2
    80005674:	098a3503          	ld	a0,152(s4)
    80005678:	ea6fc0ef          	jal	80001d1e <copyout>
    8000567c:	03650e63          	beq	a0,s6,800056b8 <piperead+0xd8>
      if(i == 0)
        i = -1;
      break;
    }
    pi->nread++;
    80005680:	2184a783          	lw	a5,536(s1)
    80005684:	2785                	addiw	a5,a5,1
    80005686:	20f4ac23          	sw	a5,536(s1)
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    8000568a:	2985                	addiw	s3,s3,1
    8000568c:	0905                	addi	s2,s2,1
    8000568e:	fd3a92e3          	bne	s5,s3,80005652 <piperead+0x72>
    80005692:	89d6                	mv	s3,s5
  }
  wakeup(&pi->nwrite);  //DOC: piperead-wakeup
    80005694:	21c48513          	addi	a0,s1,540
    80005698:	992fd0ef          	jal	8000282a <wakeup>
  release(&pi->lock);
    8000569c:	8526                	mv	a0,s1
    8000569e:	afffb0ef          	jal	8000119c <release>
    800056a2:	6b42                	ld	s6,16(sp)
  return i;
}
    800056a4:	854e                	mv	a0,s3
    800056a6:	60a6                	ld	ra,72(sp)
    800056a8:	6406                	ld	s0,64(sp)
    800056aa:	74e2                	ld	s1,56(sp)
    800056ac:	7942                	ld	s2,48(sp)
    800056ae:	79a2                	ld	s3,40(sp)
    800056b0:	7a02                	ld	s4,32(sp)
    800056b2:	6ae2                	ld	s5,24(sp)
    800056b4:	6161                	addi	sp,sp,80
    800056b6:	8082                	ret
      if(i == 0)
    800056b8:	fc099ee3          	bnez	s3,80005694 <piperead+0xb4>
        i = -1;
    800056bc:	89aa                	mv	s3,a0
    800056be:	bfd9                	j	80005694 <piperead+0xb4>

00000000800056c0 <flags2perm>:

static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int flags2perm(int flags)
{
    800056c0:	1141                	addi	sp,sp,-16
    800056c2:	e422                	sd	s0,8(sp)
    800056c4:	0800                	addi	s0,sp,16
    800056c6:	87aa                	mv	a5,a0
    int perm = 0;
    if(flags & 0x1)
    800056c8:	8905                	andi	a0,a0,1
    800056ca:	050e                	slli	a0,a0,0x3
      perm = PTE_X;
    if(flags & 0x2)
    800056cc:	8b89                	andi	a5,a5,2
    800056ce:	c399                	beqz	a5,800056d4 <flags2perm+0x14>
      perm |= PTE_W;
    800056d0:	00456513          	ori	a0,a0,4
    return perm;
}
    800056d4:	6422                	ld	s0,8(sp)
    800056d6:	0141                	addi	sp,sp,16
    800056d8:	8082                	ret

00000000800056da <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    800056da:	df010113          	addi	sp,sp,-528
    800056de:	20113423          	sd	ra,520(sp)
    800056e2:	20813023          	sd	s0,512(sp)
    800056e6:	ffa6                	sd	s1,504(sp)
    800056e8:	fbca                	sd	s2,496(sp)
    800056ea:	0c00                	addi	s0,sp,528
    800056ec:	892a                	mv	s2,a0
    800056ee:	dea43c23          	sd	a0,-520(s0)
    800056f2:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    800056f6:	929fc0ef          	jal	8000201e <myproc>
    800056fa:	84aa                	mv	s1,a0

  begin_op();
    800056fc:	dcaff0ef          	jal	80004cc6 <begin_op>

  // Open the executable file.
  if((ip = namei(path)) == 0){
    80005700:	854a                	mv	a0,s2
    80005702:	bf0ff0ef          	jal	80004af2 <namei>
    80005706:	c931                	beqz	a0,8000575a <kexec+0x80>
    80005708:	f3d2                	sd	s4,480(sp)
    8000570a:	8a2a                	mv	s4,a0
    end_op();
    return -1;
  }
  ilock(ip);
    8000570c:	bd1fe0ef          	jal	800042dc <ilock>

  // Read the ELF header.
  if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80005710:	04000713          	li	a4,64
    80005714:	4681                	li	a3,0
    80005716:	e5040613          	addi	a2,s0,-432
    8000571a:	4581                	li	a1,0
    8000571c:	8552                	mv	a0,s4
    8000571e:	f4ffe0ef          	jal	8000466c <readi>
    80005722:	04000793          	li	a5,64
    80005726:	00f51a63          	bne	a0,a5,8000573a <kexec+0x60>
    goto bad;

  // Is this really an ELF file?
  if(elf.magic != ELF_MAGIC)
    8000572a:	e5042703          	lw	a4,-432(s0)
    8000572e:	464c47b7          	lui	a5,0x464c4
    80005732:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    80005736:	02f70663          	beq	a4,a5,80005762 <kexec+0x88>

 bad:
  if(pagetable)
    proc_freepagetable(pagetable, sz);
  if(ip){
    iunlockput(ip);
    8000573a:	8552                	mv	a0,s4
    8000573c:	dabfe0ef          	jal	800044e6 <iunlockput>
    end_op();
    80005740:	df0ff0ef          	jal	80004d30 <end_op>
  }
  return -1;
    80005744:	557d                	li	a0,-1
    80005746:	7a1e                	ld	s4,480(sp)
}
    80005748:	20813083          	ld	ra,520(sp)
    8000574c:	20013403          	ld	s0,512(sp)
    80005750:	74fe                	ld	s1,504(sp)
    80005752:	795e                	ld	s2,496(sp)
    80005754:	21010113          	addi	sp,sp,528
    80005758:	8082                	ret
    end_op();
    8000575a:	dd6ff0ef          	jal	80004d30 <end_op>
    return -1;
    8000575e:	557d                	li	a0,-1
    80005760:	b7e5                	j	80005748 <kexec+0x6e>
    80005762:	ebda                	sd	s6,464(sp)
  if((pagetable = proc_pagetable(p)) == 0)
    80005764:	8526                	mv	a0,s1
    80005766:	9bffc0ef          	jal	80002124 <proc_pagetable>
    8000576a:	8b2a                	mv	s6,a0
    8000576c:	2c050b63          	beqz	a0,80005a42 <kexec+0x368>
    80005770:	f7ce                	sd	s3,488(sp)
    80005772:	efd6                	sd	s5,472(sp)
    80005774:	e7de                	sd	s7,456(sp)
    80005776:	e3e2                	sd	s8,448(sp)
    80005778:	ff66                	sd	s9,440(sp)
    8000577a:	fb6a                	sd	s10,432(sp)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    8000577c:	e7042d03          	lw	s10,-400(s0)
    80005780:	e8845783          	lhu	a5,-376(s0)
    80005784:	12078963          	beqz	a5,800058b6 <kexec+0x1dc>
    80005788:	f76e                	sd	s11,424(sp)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    8000578a:	4901                	li	s2,0
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    8000578c:	4d81                	li	s11,0
    if(ph.vaddr % PGSIZE != 0)
    8000578e:	6c85                	lui	s9,0x1
    80005790:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    80005794:	def43823          	sd	a5,-528(s0)

  for(i = 0; i < sz; i += PGSIZE){
    pa = walkaddr(pagetable, va + i);
    if(pa == 0)
      panic("loadseg: address should exist");
    if(sz - i < PGSIZE)
    80005798:	6a85                	lui	s5,0x1
    8000579a:	a085                	j	800057fa <kexec+0x120>
      panic("loadseg: address should exist");
    8000579c:	00003517          	auipc	a0,0x3
    800057a0:	f0c50513          	addi	a0,a0,-244 # 800086a8 <etext+0x6a8>
    800057a4:	83cfb0ef          	jal	800007e0 <panic>
    if(sz - i < PGSIZE)
    800057a8:	2481                	sext.w	s1,s1
      n = sz - i;
    else
      n = PGSIZE;
    if(readi(ip, 0, (uint64)pa, offset+i, n) != n)
    800057aa:	8726                	mv	a4,s1
    800057ac:	012c06bb          	addw	a3,s8,s2
    800057b0:	4581                	li	a1,0
    800057b2:	8552                	mv	a0,s4
    800057b4:	eb9fe0ef          	jal	8000466c <readi>
    800057b8:	2501                	sext.w	a0,a0
    800057ba:	24a49a63          	bne	s1,a0,80005a0e <kexec+0x334>
  for(i = 0; i < sz; i += PGSIZE){
    800057be:	012a893b          	addw	s2,s5,s2
    800057c2:	03397363          	bgeu	s2,s3,800057e8 <kexec+0x10e>
    pa = walkaddr(pagetable, va + i);
    800057c6:	02091593          	slli	a1,s2,0x20
    800057ca:	9181                	srli	a1,a1,0x20
    800057cc:	95de                	add	a1,a1,s7
    800057ce:	855a                	mv	a0,s6
    800057d0:	d17fb0ef          	jal	800014e6 <walkaddr>
    800057d4:	862a                	mv	a2,a0
    if(pa == 0)
    800057d6:	d179                	beqz	a0,8000579c <kexec+0xc2>
    if(sz - i < PGSIZE)
    800057d8:	412984bb          	subw	s1,s3,s2
    800057dc:	0004879b          	sext.w	a5,s1
    800057e0:	fcfcf4e3          	bgeu	s9,a5,800057a8 <kexec+0xce>
    800057e4:	84d6                	mv	s1,s5
    800057e6:	b7c9                	j	800057a8 <kexec+0xce>
    sz = sz1;
    800057e8:	e0843903          	ld	s2,-504(s0)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    800057ec:	2d85                	addiw	s11,s11,1
    800057ee:	038d0d1b          	addiw	s10,s10,56
    800057f2:	e8845783          	lhu	a5,-376(s0)
    800057f6:	08fdd063          	bge	s11,a5,80005876 <kexec+0x19c>
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    800057fa:	2d01                	sext.w	s10,s10
    800057fc:	03800713          	li	a4,56
    80005800:	86ea                	mv	a3,s10
    80005802:	e1840613          	addi	a2,s0,-488
    80005806:	4581                	li	a1,0
    80005808:	8552                	mv	a0,s4
    8000580a:	e63fe0ef          	jal	8000466c <readi>
    8000580e:	03800793          	li	a5,56
    80005812:	1cf51663          	bne	a0,a5,800059de <kexec+0x304>
    if(ph.type != ELF_PROG_LOAD)
    80005816:	e1842783          	lw	a5,-488(s0)
    8000581a:	4705                	li	a4,1
    8000581c:	fce798e3          	bne	a5,a4,800057ec <kexec+0x112>
    if(ph.memsz < ph.filesz)
    80005820:	e4043483          	ld	s1,-448(s0)
    80005824:	e3843783          	ld	a5,-456(s0)
    80005828:	1af4ef63          	bltu	s1,a5,800059e6 <kexec+0x30c>
    if(ph.vaddr + ph.memsz < ph.vaddr)
    8000582c:	e2843783          	ld	a5,-472(s0)
    80005830:	94be                	add	s1,s1,a5
    80005832:	1af4ee63          	bltu	s1,a5,800059ee <kexec+0x314>
    if(ph.vaddr % PGSIZE != 0)
    80005836:	df043703          	ld	a4,-528(s0)
    8000583a:	8ff9                	and	a5,a5,a4
    8000583c:	1a079d63          	bnez	a5,800059f6 <kexec+0x31c>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0)
    80005840:	e1c42503          	lw	a0,-484(s0)
    80005844:	e7dff0ef          	jal	800056c0 <flags2perm>
    80005848:	86aa                	mv	a3,a0
    8000584a:	8626                	mv	a2,s1
    8000584c:	85ca                	mv	a1,s2
    8000584e:	855a                	mv	a0,s6
    80005850:	fbffb0ef          	jal	8000180e <uvmalloc>
    80005854:	e0a43423          	sd	a0,-504(s0)
    80005858:	1a050363          	beqz	a0,800059fe <kexec+0x324>
    if(loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    8000585c:	e2843b83          	ld	s7,-472(s0)
    80005860:	e2042c03          	lw	s8,-480(s0)
    80005864:	e3842983          	lw	s3,-456(s0)
  for(i = 0; i < sz; i += PGSIZE){
    80005868:	00098463          	beqz	s3,80005870 <kexec+0x196>
    8000586c:	4901                	li	s2,0
    8000586e:	bfa1                	j	800057c6 <kexec+0xec>
    sz = sz1;
    80005870:	e0843903          	ld	s2,-504(s0)
    80005874:	bfa5                	j	800057ec <kexec+0x112>
    80005876:	7dba                	ld	s11,424(sp)
  iunlockput(ip);
    80005878:	8552                	mv	a0,s4
    8000587a:	c6dfe0ef          	jal	800044e6 <iunlockput>
  end_op();
    8000587e:	cb2ff0ef          	jal	80004d30 <end_op>
  p = myproc();
    80005882:	f9cfc0ef          	jal	8000201e <myproc>
    80005886:	8aaa                	mv	s5,a0
  uint64 oldsz = p->sz;
    80005888:	09053c83          	ld	s9,144(a0)
  sz = PGROUNDUP(sz);
    8000588c:	6985                	lui	s3,0x1
    8000588e:	19fd                	addi	s3,s3,-1 # fff <_entry-0x7ffff001>
    80005890:	99ca                	add	s3,s3,s2
    80005892:	77fd                	lui	a5,0xfffff
    80005894:	00f9f9b3          	and	s3,s3,a5
  if((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK+1)*PGSIZE, PTE_W)) == 0)
    80005898:	4691                	li	a3,4
    8000589a:	6609                	lui	a2,0x2
    8000589c:	964e                	add	a2,a2,s3
    8000589e:	85ce                	mv	a1,s3
    800058a0:	855a                	mv	a0,s6
    800058a2:	f6dfb0ef          	jal	8000180e <uvmalloc>
    800058a6:	892a                	mv	s2,a0
    800058a8:	e0a43423          	sd	a0,-504(s0)
    800058ac:	e519                	bnez	a0,800058ba <kexec+0x1e0>
  if(pagetable)
    800058ae:	e1343423          	sd	s3,-504(s0)
    800058b2:	4a01                	li	s4,0
    800058b4:	aab1                	j	80005a10 <kexec+0x336>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    800058b6:	4901                	li	s2,0
    800058b8:	b7c1                	j	80005878 <kexec+0x19e>
  uvmclear(pagetable, sz-(USERSTACK+1)*PGSIZE);
    800058ba:	75f9                	lui	a1,0xffffe
    800058bc:	95aa                	add	a1,a1,a0
    800058be:	855a                	mv	a0,s6
    800058c0:	aa6fc0ef          	jal	80001b66 <uvmclear>
  stackbase = sp - USERSTACK*PGSIZE;
    800058c4:	7bfd                	lui	s7,0xfffff
    800058c6:	9bca                	add	s7,s7,s2
  for(argc = 0; argv[argc]; argc++) {
    800058c8:	e0043783          	ld	a5,-512(s0)
    800058cc:	6388                	ld	a0,0(a5)
    800058ce:	cd39                	beqz	a0,8000592c <kexec+0x252>
    800058d0:	e9040993          	addi	s3,s0,-368
    800058d4:	f9040c13          	addi	s8,s0,-112
    800058d8:	4481                	li	s1,0
    sp -= strlen(argv[argc]) + 1;
    800058da:	a6ffb0ef          	jal	80001348 <strlen>
    800058de:	0015079b          	addiw	a5,a0,1
    800058e2:	40f907b3          	sub	a5,s2,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    800058e6:	ff07f913          	andi	s2,a5,-16
    if(sp < stackbase)
    800058ea:	11796e63          	bltu	s2,s7,80005a06 <kexec+0x32c>
    if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    800058ee:	e0043d03          	ld	s10,-512(s0)
    800058f2:	000d3a03          	ld	s4,0(s10)
    800058f6:	8552                	mv	a0,s4
    800058f8:	a51fb0ef          	jal	80001348 <strlen>
    800058fc:	0015069b          	addiw	a3,a0,1
    80005900:	8652                	mv	a2,s4
    80005902:	85ca                	mv	a1,s2
    80005904:	855a                	mv	a0,s6
    80005906:	c18fc0ef          	jal	80001d1e <copyout>
    8000590a:	10054063          	bltz	a0,80005a0a <kexec+0x330>
    ustack[argc] = sp;
    8000590e:	0129b023          	sd	s2,0(s3)
  for(argc = 0; argv[argc]; argc++) {
    80005912:	0485                	addi	s1,s1,1
    80005914:	008d0793          	addi	a5,s10,8
    80005918:	e0f43023          	sd	a5,-512(s0)
    8000591c:	008d3503          	ld	a0,8(s10)
    80005920:	c909                	beqz	a0,80005932 <kexec+0x258>
    if(argc >= MAXARG)
    80005922:	09a1                	addi	s3,s3,8
    80005924:	fb899be3          	bne	s3,s8,800058da <kexec+0x200>
  ip = 0;
    80005928:	4a01                	li	s4,0
    8000592a:	a0dd                	j	80005a10 <kexec+0x336>
  sp = sz;
    8000592c:	e0843903          	ld	s2,-504(s0)
  for(argc = 0; argv[argc]; argc++) {
    80005930:	4481                	li	s1,0
  ustack[argc] = 0;
    80005932:	00349793          	slli	a5,s1,0x3
    80005936:	f9078793          	addi	a5,a5,-112 # ffffffffffffef90 <end+0xffffffff7fbda238>
    8000593a:	97a2                	add	a5,a5,s0
    8000593c:	f007b023          	sd	zero,-256(a5)
  sp -= (argc+1) * sizeof(uint64);
    80005940:	00148693          	addi	a3,s1,1
    80005944:	068e                	slli	a3,a3,0x3
    80005946:	40d90933          	sub	s2,s2,a3
  sp -= sp % 16;
    8000594a:	ff097913          	andi	s2,s2,-16
  sz = sz1;
    8000594e:	e0843983          	ld	s3,-504(s0)
  if(sp < stackbase)
    80005952:	f5796ee3          	bltu	s2,s7,800058ae <kexec+0x1d4>
  if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
    80005956:	e9040613          	addi	a2,s0,-368
    8000595a:	85ca                	mv	a1,s2
    8000595c:	855a                	mv	a0,s6
    8000595e:	bc0fc0ef          	jal	80001d1e <copyout>
    80005962:	0e054263          	bltz	a0,80005a46 <kexec+0x36c>
  p->trapframe->a1 = sp;
    80005966:	0a0ab783          	ld	a5,160(s5) # 10a0 <_entry-0x7fffef60>
    8000596a:	0727bc23          	sd	s2,120(a5)
  for(last=s=path; *s; s++)
    8000596e:	df843783          	ld	a5,-520(s0)
    80005972:	0007c703          	lbu	a4,0(a5)
    80005976:	cf11                	beqz	a4,80005992 <kexec+0x2b8>
    80005978:	0785                	addi	a5,a5,1
    if(*s == '/')
    8000597a:	02f00693          	li	a3,47
    8000597e:	a039                	j	8000598c <kexec+0x2b2>
      last = s+1;
    80005980:	def43c23          	sd	a5,-520(s0)
  for(last=s=path; *s; s++)
    80005984:	0785                	addi	a5,a5,1
    80005986:	fff7c703          	lbu	a4,-1(a5)
    8000598a:	c701                	beqz	a4,80005992 <kexec+0x2b8>
    if(*s == '/')
    8000598c:	fed71ce3          	bne	a4,a3,80005984 <kexec+0x2aa>
    80005990:	bfc5                	j	80005980 <kexec+0x2a6>
  safestrcpy(p->name, last, sizeof(p->name));
    80005992:	4641                	li	a2,16
    80005994:	df843583          	ld	a1,-520(s0)
    80005998:	1a0a8513          	addi	a0,s5,416
    8000599c:	97bfb0ef          	jal	80001316 <safestrcpy>
  oldpagetable = p->pagetable;
    800059a0:	098ab503          	ld	a0,152(s5)
  p->pagetable = pagetable;
    800059a4:	096abc23          	sd	s6,152(s5)
  p->sz = sz;
    800059a8:	e0843783          	ld	a5,-504(s0)
    800059ac:	08fab823          	sd	a5,144(s5)
  p->trapframe->epc = elf.entry;  // initial program counter = ulib.c:start()
    800059b0:	0a0ab783          	ld	a5,160(s5)
    800059b4:	e6843703          	ld	a4,-408(s0)
    800059b8:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp; // initial stack pointer
    800059ba:	0a0ab783          	ld	a5,160(s5)
    800059be:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    800059c2:	85e6                	mv	a1,s9
    800059c4:	fe4fc0ef          	jal	800021a8 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    800059c8:	0004851b          	sext.w	a0,s1
    800059cc:	79be                	ld	s3,488(sp)
    800059ce:	7a1e                	ld	s4,480(sp)
    800059d0:	6afe                	ld	s5,472(sp)
    800059d2:	6b5e                	ld	s6,464(sp)
    800059d4:	6bbe                	ld	s7,456(sp)
    800059d6:	6c1e                	ld	s8,448(sp)
    800059d8:	7cfa                	ld	s9,440(sp)
    800059da:	7d5a                	ld	s10,432(sp)
    800059dc:	b3b5                	j	80005748 <kexec+0x6e>
    800059de:	e1243423          	sd	s2,-504(s0)
    800059e2:	7dba                	ld	s11,424(sp)
    800059e4:	a035                	j	80005a10 <kexec+0x336>
    800059e6:	e1243423          	sd	s2,-504(s0)
    800059ea:	7dba                	ld	s11,424(sp)
    800059ec:	a015                	j	80005a10 <kexec+0x336>
    800059ee:	e1243423          	sd	s2,-504(s0)
    800059f2:	7dba                	ld	s11,424(sp)
    800059f4:	a831                	j	80005a10 <kexec+0x336>
    800059f6:	e1243423          	sd	s2,-504(s0)
    800059fa:	7dba                	ld	s11,424(sp)
    800059fc:	a811                	j	80005a10 <kexec+0x336>
    800059fe:	e1243423          	sd	s2,-504(s0)
    80005a02:	7dba                	ld	s11,424(sp)
    80005a04:	a031                	j	80005a10 <kexec+0x336>
  ip = 0;
    80005a06:	4a01                	li	s4,0
    80005a08:	a021                	j	80005a10 <kexec+0x336>
    80005a0a:	4a01                	li	s4,0
  if(pagetable)
    80005a0c:	a011                	j	80005a10 <kexec+0x336>
    80005a0e:	7dba                	ld	s11,424(sp)
    proc_freepagetable(pagetable, sz);
    80005a10:	e0843583          	ld	a1,-504(s0)
    80005a14:	855a                	mv	a0,s6
    80005a16:	f92fc0ef          	jal	800021a8 <proc_freepagetable>
  return -1;
    80005a1a:	557d                	li	a0,-1
  if(ip){
    80005a1c:	000a1b63          	bnez	s4,80005a32 <kexec+0x358>
    80005a20:	79be                	ld	s3,488(sp)
    80005a22:	7a1e                	ld	s4,480(sp)
    80005a24:	6afe                	ld	s5,472(sp)
    80005a26:	6b5e                	ld	s6,464(sp)
    80005a28:	6bbe                	ld	s7,456(sp)
    80005a2a:	6c1e                	ld	s8,448(sp)
    80005a2c:	7cfa                	ld	s9,440(sp)
    80005a2e:	7d5a                	ld	s10,432(sp)
    80005a30:	bb21                	j	80005748 <kexec+0x6e>
    80005a32:	79be                	ld	s3,488(sp)
    80005a34:	6afe                	ld	s5,472(sp)
    80005a36:	6b5e                	ld	s6,464(sp)
    80005a38:	6bbe                	ld	s7,456(sp)
    80005a3a:	6c1e                	ld	s8,448(sp)
    80005a3c:	7cfa                	ld	s9,440(sp)
    80005a3e:	7d5a                	ld	s10,432(sp)
    80005a40:	b9ed                	j	8000573a <kexec+0x60>
    80005a42:	6b5e                	ld	s6,464(sp)
    80005a44:	b9dd                	j	8000573a <kexec+0x60>
  sz = sz1;
    80005a46:	e0843983          	ld	s3,-504(s0)
    80005a4a:	b595                	j	800058ae <kexec+0x1d4>

0000000080005a4c <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80005a4c:	7179                	addi	sp,sp,-48
    80005a4e:	f406                	sd	ra,40(sp)
    80005a50:	f022                	sd	s0,32(sp)
    80005a52:	ec26                	sd	s1,24(sp)
    80005a54:	e84a                	sd	s2,16(sp)
    80005a56:	1800                	addi	s0,sp,48
    80005a58:	892e                	mv	s2,a1
    80005a5a:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    80005a5c:	fdc40593          	addi	a1,s0,-36
    80005a60:	cb7fd0ef          	jal	80003716 <argint>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
    80005a64:	fdc42703          	lw	a4,-36(s0)
    80005a68:	47bd                	li	a5,15
    80005a6a:	02e7e963          	bltu	a5,a4,80005a9c <argfd+0x50>
    80005a6e:	db0fc0ef          	jal	8000201e <myproc>
    80005a72:	fdc42703          	lw	a4,-36(s0)
    80005a76:	02270793          	addi	a5,a4,34
    80005a7a:	078e                	slli	a5,a5,0x3
    80005a7c:	953e                	add	a0,a0,a5
    80005a7e:	651c                	ld	a5,8(a0)
    80005a80:	c385                	beqz	a5,80005aa0 <argfd+0x54>
    return -1;
  if(pfd)
    80005a82:	00090463          	beqz	s2,80005a8a <argfd+0x3e>
    *pfd = fd;
    80005a86:	00e92023          	sw	a4,0(s2)
  if(pf)
    *pf = f;
  return 0;
    80005a8a:	4501                	li	a0,0
  if(pf)
    80005a8c:	c091                	beqz	s1,80005a90 <argfd+0x44>
    *pf = f;
    80005a8e:	e09c                	sd	a5,0(s1)
}
    80005a90:	70a2                	ld	ra,40(sp)
    80005a92:	7402                	ld	s0,32(sp)
    80005a94:	64e2                	ld	s1,24(sp)
    80005a96:	6942                	ld	s2,16(sp)
    80005a98:	6145                	addi	sp,sp,48
    80005a9a:	8082                	ret
    return -1;
    80005a9c:	557d                	li	a0,-1
    80005a9e:	bfcd                	j	80005a90 <argfd+0x44>
    80005aa0:	557d                	li	a0,-1
    80005aa2:	b7fd                	j	80005a90 <argfd+0x44>

0000000080005aa4 <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    80005aa4:	1101                	addi	sp,sp,-32
    80005aa6:	ec06                	sd	ra,24(sp)
    80005aa8:	e822                	sd	s0,16(sp)
    80005aaa:	e426                	sd	s1,8(sp)
    80005aac:	1000                	addi	s0,sp,32
    80005aae:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    80005ab0:	d6efc0ef          	jal	8000201e <myproc>
    80005ab4:	862a                	mv	a2,a0

  for(fd = 0; fd < NOFILE; fd++){
    80005ab6:	11850793          	addi	a5,a0,280
    80005aba:	4501                	li	a0,0
    80005abc:	46c1                	li	a3,16
    if(p->ofile[fd] == 0){
    80005abe:	6398                	ld	a4,0(a5)
    80005ac0:	cb19                	beqz	a4,80005ad6 <fdalloc+0x32>
  for(fd = 0; fd < NOFILE; fd++){
    80005ac2:	2505                	addiw	a0,a0,1
    80005ac4:	07a1                	addi	a5,a5,8
    80005ac6:	fed51ce3          	bne	a0,a3,80005abe <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80005aca:	557d                	li	a0,-1
}
    80005acc:	60e2                	ld	ra,24(sp)
    80005ace:	6442                	ld	s0,16(sp)
    80005ad0:	64a2                	ld	s1,8(sp)
    80005ad2:	6105                	addi	sp,sp,32
    80005ad4:	8082                	ret
      p->ofile[fd] = f;
    80005ad6:	02250793          	addi	a5,a0,34
    80005ada:	078e                	slli	a5,a5,0x3
    80005adc:	963e                	add	a2,a2,a5
    80005ade:	e604                	sd	s1,8(a2)
      return fd;
    80005ae0:	b7f5                	j	80005acc <fdalloc+0x28>

0000000080005ae2 <create>:
  return -1;
}

static struct inode*
create(char *path, short type, short major, short minor)
{
    80005ae2:	715d                	addi	sp,sp,-80
    80005ae4:	e486                	sd	ra,72(sp)
    80005ae6:	e0a2                	sd	s0,64(sp)
    80005ae8:	fc26                	sd	s1,56(sp)
    80005aea:	f84a                	sd	s2,48(sp)
    80005aec:	f44e                	sd	s3,40(sp)
    80005aee:	ec56                	sd	s5,24(sp)
    80005af0:	e85a                	sd	s6,16(sp)
    80005af2:	0880                	addi	s0,sp,80
    80005af4:	8b2e                	mv	s6,a1
    80005af6:	89b2                	mv	s3,a2
    80005af8:	8936                	mv	s2,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
    80005afa:	fb040593          	addi	a1,s0,-80
    80005afe:	80eff0ef          	jal	80004b0c <nameiparent>
    80005b02:	84aa                	mv	s1,a0
    80005b04:	10050a63          	beqz	a0,80005c18 <create+0x136>
    return 0;

  ilock(dp);
    80005b08:	fd4fe0ef          	jal	800042dc <ilock>

  if((ip = dirlookup(dp, name, 0)) != 0){
    80005b0c:	4601                	li	a2,0
    80005b0e:	fb040593          	addi	a1,s0,-80
    80005b12:	8526                	mv	a0,s1
    80005b14:	d79fe0ef          	jal	8000488c <dirlookup>
    80005b18:	8aaa                	mv	s5,a0
    80005b1a:	c129                	beqz	a0,80005b5c <create+0x7a>
    iunlockput(dp);
    80005b1c:	8526                	mv	a0,s1
    80005b1e:	9c9fe0ef          	jal	800044e6 <iunlockput>
    ilock(ip);
    80005b22:	8556                	mv	a0,s5
    80005b24:	fb8fe0ef          	jal	800042dc <ilock>
    if(type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    80005b28:	4789                	li	a5,2
    80005b2a:	02fb1463          	bne	s6,a5,80005b52 <create+0x70>
    80005b2e:	044ad783          	lhu	a5,68(s5)
    80005b32:	37f9                	addiw	a5,a5,-2
    80005b34:	17c2                	slli	a5,a5,0x30
    80005b36:	93c1                	srli	a5,a5,0x30
    80005b38:	4705                	li	a4,1
    80005b3a:	00f76c63          	bltu	a4,a5,80005b52 <create+0x70>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    80005b3e:	8556                	mv	a0,s5
    80005b40:	60a6                	ld	ra,72(sp)
    80005b42:	6406                	ld	s0,64(sp)
    80005b44:	74e2                	ld	s1,56(sp)
    80005b46:	7942                	ld	s2,48(sp)
    80005b48:	79a2                	ld	s3,40(sp)
    80005b4a:	6ae2                	ld	s5,24(sp)
    80005b4c:	6b42                	ld	s6,16(sp)
    80005b4e:	6161                	addi	sp,sp,80
    80005b50:	8082                	ret
    iunlockput(ip);
    80005b52:	8556                	mv	a0,s5
    80005b54:	993fe0ef          	jal	800044e6 <iunlockput>
    return 0;
    80005b58:	4a81                	li	s5,0
    80005b5a:	b7d5                	j	80005b3e <create+0x5c>
    80005b5c:	f052                	sd	s4,32(sp)
  if((ip = ialloc(dp->dev, type)) == 0){
    80005b5e:	85da                	mv	a1,s6
    80005b60:	4088                	lw	a0,0(s1)
    80005b62:	e0afe0ef          	jal	8000416c <ialloc>
    80005b66:	8a2a                	mv	s4,a0
    80005b68:	cd15                	beqz	a0,80005ba4 <create+0xc2>
  ilock(ip);
    80005b6a:	f72fe0ef          	jal	800042dc <ilock>
  ip->major = major;
    80005b6e:	053a1323          	sh	s3,70(s4)
  ip->minor = minor;
    80005b72:	052a1423          	sh	s2,72(s4)
  ip->nlink = 1;
    80005b76:	4905                	li	s2,1
    80005b78:	052a1523          	sh	s2,74(s4)
  iupdate(ip);
    80005b7c:	8552                	mv	a0,s4
    80005b7e:	eaafe0ef          	jal	80004228 <iupdate>
  if(type == T_DIR){  // Create . and .. entries.
    80005b82:	032b0763          	beq	s6,s2,80005bb0 <create+0xce>
  if(dirlink(dp, name, ip->inum) < 0)
    80005b86:	004a2603          	lw	a2,4(s4)
    80005b8a:	fb040593          	addi	a1,s0,-80
    80005b8e:	8526                	mv	a0,s1
    80005b90:	ec9fe0ef          	jal	80004a58 <dirlink>
    80005b94:	06054563          	bltz	a0,80005bfe <create+0x11c>
  iunlockput(dp);
    80005b98:	8526                	mv	a0,s1
    80005b9a:	94dfe0ef          	jal	800044e6 <iunlockput>
  return ip;
    80005b9e:	8ad2                	mv	s5,s4
    80005ba0:	7a02                	ld	s4,32(sp)
    80005ba2:	bf71                	j	80005b3e <create+0x5c>
    iunlockput(dp);
    80005ba4:	8526                	mv	a0,s1
    80005ba6:	941fe0ef          	jal	800044e6 <iunlockput>
    return 0;
    80005baa:	8ad2                	mv	s5,s4
    80005bac:	7a02                	ld	s4,32(sp)
    80005bae:	bf41                	j	80005b3e <create+0x5c>
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80005bb0:	004a2603          	lw	a2,4(s4)
    80005bb4:	00003597          	auipc	a1,0x3
    80005bb8:	b1458593          	addi	a1,a1,-1260 # 800086c8 <etext+0x6c8>
    80005bbc:	8552                	mv	a0,s4
    80005bbe:	e9bfe0ef          	jal	80004a58 <dirlink>
    80005bc2:	02054e63          	bltz	a0,80005bfe <create+0x11c>
    80005bc6:	40d0                	lw	a2,4(s1)
    80005bc8:	00003597          	auipc	a1,0x3
    80005bcc:	b0858593          	addi	a1,a1,-1272 # 800086d0 <etext+0x6d0>
    80005bd0:	8552                	mv	a0,s4
    80005bd2:	e87fe0ef          	jal	80004a58 <dirlink>
    80005bd6:	02054463          	bltz	a0,80005bfe <create+0x11c>
  if(dirlink(dp, name, ip->inum) < 0)
    80005bda:	004a2603          	lw	a2,4(s4)
    80005bde:	fb040593          	addi	a1,s0,-80
    80005be2:	8526                	mv	a0,s1
    80005be4:	e75fe0ef          	jal	80004a58 <dirlink>
    80005be8:	00054b63          	bltz	a0,80005bfe <create+0x11c>
    dp->nlink++;  // for ".."
    80005bec:	04a4d783          	lhu	a5,74(s1)
    80005bf0:	2785                	addiw	a5,a5,1
    80005bf2:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80005bf6:	8526                	mv	a0,s1
    80005bf8:	e30fe0ef          	jal	80004228 <iupdate>
    80005bfc:	bf71                	j	80005b98 <create+0xb6>
  ip->nlink = 0;
    80005bfe:	040a1523          	sh	zero,74(s4)
  iupdate(ip);
    80005c02:	8552                	mv	a0,s4
    80005c04:	e24fe0ef          	jal	80004228 <iupdate>
  iunlockput(ip);
    80005c08:	8552                	mv	a0,s4
    80005c0a:	8ddfe0ef          	jal	800044e6 <iunlockput>
  iunlockput(dp);
    80005c0e:	8526                	mv	a0,s1
    80005c10:	8d7fe0ef          	jal	800044e6 <iunlockput>
  return 0;
    80005c14:	7a02                	ld	s4,32(sp)
    80005c16:	b725                	j	80005b3e <create+0x5c>
    return 0;
    80005c18:	8aaa                	mv	s5,a0
    80005c1a:	b715                	j	80005b3e <create+0x5c>

0000000080005c1c <sys_dup>:
{
    80005c1c:	7179                	addi	sp,sp,-48
    80005c1e:	f406                	sd	ra,40(sp)
    80005c20:	f022                	sd	s0,32(sp)
    80005c22:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0)
    80005c24:	fd840613          	addi	a2,s0,-40
    80005c28:	4581                	li	a1,0
    80005c2a:	4501                	li	a0,0
    80005c2c:	e21ff0ef          	jal	80005a4c <argfd>
    return -1;
    80005c30:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0)
    80005c32:	02054363          	bltz	a0,80005c58 <sys_dup+0x3c>
    80005c36:	ec26                	sd	s1,24(sp)
    80005c38:	e84a                	sd	s2,16(sp)
  if((fd=fdalloc(f)) < 0)
    80005c3a:	fd843903          	ld	s2,-40(s0)
    80005c3e:	854a                	mv	a0,s2
    80005c40:	e65ff0ef          	jal	80005aa4 <fdalloc>
    80005c44:	84aa                	mv	s1,a0
    return -1;
    80005c46:	57fd                	li	a5,-1
  if((fd=fdalloc(f)) < 0)
    80005c48:	00054d63          	bltz	a0,80005c62 <sys_dup+0x46>
  filedup(f);
    80005c4c:	854a                	mv	a0,s2
    80005c4e:	c3eff0ef          	jal	8000508c <filedup>
  return fd;
    80005c52:	87a6                	mv	a5,s1
    80005c54:	64e2                	ld	s1,24(sp)
    80005c56:	6942                	ld	s2,16(sp)
}
    80005c58:	853e                	mv	a0,a5
    80005c5a:	70a2                	ld	ra,40(sp)
    80005c5c:	7402                	ld	s0,32(sp)
    80005c5e:	6145                	addi	sp,sp,48
    80005c60:	8082                	ret
    80005c62:	64e2                	ld	s1,24(sp)
    80005c64:	6942                	ld	s2,16(sp)
    80005c66:	bfcd                	j	80005c58 <sys_dup+0x3c>

0000000080005c68 <sys_read>:
{
    80005c68:	7179                	addi	sp,sp,-48
    80005c6a:	f406                	sd	ra,40(sp)
    80005c6c:	f022                	sd	s0,32(sp)
    80005c6e:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80005c70:	fd840593          	addi	a1,s0,-40
    80005c74:	4505                	li	a0,1
    80005c76:	abdfd0ef          	jal	80003732 <argaddr>
  argint(2, &n);
    80005c7a:	fe440593          	addi	a1,s0,-28
    80005c7e:	4509                	li	a0,2
    80005c80:	a97fd0ef          	jal	80003716 <argint>
  if(argfd(0, 0, &f) < 0)
    80005c84:	fe840613          	addi	a2,s0,-24
    80005c88:	4581                	li	a1,0
    80005c8a:	4501                	li	a0,0
    80005c8c:	dc1ff0ef          	jal	80005a4c <argfd>
    80005c90:	87aa                	mv	a5,a0
    return -1;
    80005c92:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80005c94:	0007ca63          	bltz	a5,80005ca8 <sys_read+0x40>
  return fileread(f, p, n);
    80005c98:	fe442603          	lw	a2,-28(s0)
    80005c9c:	fd843583          	ld	a1,-40(s0)
    80005ca0:	fe843503          	ld	a0,-24(s0)
    80005ca4:	d4eff0ef          	jal	800051f2 <fileread>
}
    80005ca8:	70a2                	ld	ra,40(sp)
    80005caa:	7402                	ld	s0,32(sp)
    80005cac:	6145                	addi	sp,sp,48
    80005cae:	8082                	ret

0000000080005cb0 <sys_write>:
{
    80005cb0:	7179                	addi	sp,sp,-48
    80005cb2:	f406                	sd	ra,40(sp)
    80005cb4:	f022                	sd	s0,32(sp)
    80005cb6:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80005cb8:	fd840593          	addi	a1,s0,-40
    80005cbc:	4505                	li	a0,1
    80005cbe:	a75fd0ef          	jal	80003732 <argaddr>
  argint(2, &n);
    80005cc2:	fe440593          	addi	a1,s0,-28
    80005cc6:	4509                	li	a0,2
    80005cc8:	a4ffd0ef          	jal	80003716 <argint>
  if(argfd(0, 0, &f) < 0)
    80005ccc:	fe840613          	addi	a2,s0,-24
    80005cd0:	4581                	li	a1,0
    80005cd2:	4501                	li	a0,0
    80005cd4:	d79ff0ef          	jal	80005a4c <argfd>
    80005cd8:	87aa                	mv	a5,a0
    return -1;
    80005cda:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80005cdc:	0007ca63          	bltz	a5,80005cf0 <sys_write+0x40>
  return filewrite(f, p, n);
    80005ce0:	fe442603          	lw	a2,-28(s0)
    80005ce4:	fd843583          	ld	a1,-40(s0)
    80005ce8:	fe843503          	ld	a0,-24(s0)
    80005cec:	dc4ff0ef          	jal	800052b0 <filewrite>
}
    80005cf0:	70a2                	ld	ra,40(sp)
    80005cf2:	7402                	ld	s0,32(sp)
    80005cf4:	6145                	addi	sp,sp,48
    80005cf6:	8082                	ret

0000000080005cf8 <sys_close>:
{
    80005cf8:	1101                	addi	sp,sp,-32
    80005cfa:	ec06                	sd	ra,24(sp)
    80005cfc:	e822                	sd	s0,16(sp)
    80005cfe:	1000                	addi	s0,sp,32
  if(argfd(0, &fd, &f) < 0)
    80005d00:	fe040613          	addi	a2,s0,-32
    80005d04:	fec40593          	addi	a1,s0,-20
    80005d08:	4501                	li	a0,0
    80005d0a:	d43ff0ef          	jal	80005a4c <argfd>
    return -1;
    80005d0e:	57fd                	li	a5,-1
  if(argfd(0, &fd, &f) < 0)
    80005d10:	02054163          	bltz	a0,80005d32 <sys_close+0x3a>
  myproc()->ofile[fd] = 0;
    80005d14:	b0afc0ef          	jal	8000201e <myproc>
    80005d18:	fec42783          	lw	a5,-20(s0)
    80005d1c:	02278793          	addi	a5,a5,34
    80005d20:	078e                	slli	a5,a5,0x3
    80005d22:	953e                	add	a0,a0,a5
    80005d24:	00053423          	sd	zero,8(a0)
  fileclose(f);
    80005d28:	fe043503          	ld	a0,-32(s0)
    80005d2c:	ba6ff0ef          	jal	800050d2 <fileclose>
  return 0;
    80005d30:	4781                	li	a5,0
}
    80005d32:	853e                	mv	a0,a5
    80005d34:	60e2                	ld	ra,24(sp)
    80005d36:	6442                	ld	s0,16(sp)
    80005d38:	6105                	addi	sp,sp,32
    80005d3a:	8082                	ret

0000000080005d3c <sys_fstat>:
{
    80005d3c:	1101                	addi	sp,sp,-32
    80005d3e:	ec06                	sd	ra,24(sp)
    80005d40:	e822                	sd	s0,16(sp)
    80005d42:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    80005d44:	fe040593          	addi	a1,s0,-32
    80005d48:	4505                	li	a0,1
    80005d4a:	9e9fd0ef          	jal	80003732 <argaddr>
  if(argfd(0, 0, &f) < 0)
    80005d4e:	fe840613          	addi	a2,s0,-24
    80005d52:	4581                	li	a1,0
    80005d54:	4501                	li	a0,0
    80005d56:	cf7ff0ef          	jal	80005a4c <argfd>
    80005d5a:	87aa                	mv	a5,a0
    return -1;
    80005d5c:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80005d5e:	0007c863          	bltz	a5,80005d6e <sys_fstat+0x32>
  return filestat(f, st);
    80005d62:	fe043583          	ld	a1,-32(s0)
    80005d66:	fe843503          	ld	a0,-24(s0)
    80005d6a:	c2aff0ef          	jal	80005194 <filestat>
}
    80005d6e:	60e2                	ld	ra,24(sp)
    80005d70:	6442                	ld	s0,16(sp)
    80005d72:	6105                	addi	sp,sp,32
    80005d74:	8082                	ret

0000000080005d76 <sys_link>:
{
    80005d76:	7169                	addi	sp,sp,-304
    80005d78:	f606                	sd	ra,296(sp)
    80005d7a:	f222                	sd	s0,288(sp)
    80005d7c:	1a00                	addi	s0,sp,304
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005d7e:	08000613          	li	a2,128
    80005d82:	ed040593          	addi	a1,s0,-304
    80005d86:	4501                	li	a0,0
    80005d88:	9c7fd0ef          	jal	8000374e <argstr>
    return -1;
    80005d8c:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005d8e:	0c054e63          	bltz	a0,80005e6a <sys_link+0xf4>
    80005d92:	08000613          	li	a2,128
    80005d96:	f5040593          	addi	a1,s0,-176
    80005d9a:	4505                	li	a0,1
    80005d9c:	9b3fd0ef          	jal	8000374e <argstr>
    return -1;
    80005da0:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005da2:	0c054463          	bltz	a0,80005e6a <sys_link+0xf4>
    80005da6:	ee26                	sd	s1,280(sp)
  begin_op();
    80005da8:	f1ffe0ef          	jal	80004cc6 <begin_op>
  if((ip = namei(old)) == 0){
    80005dac:	ed040513          	addi	a0,s0,-304
    80005db0:	d43fe0ef          	jal	80004af2 <namei>
    80005db4:	84aa                	mv	s1,a0
    80005db6:	c53d                	beqz	a0,80005e24 <sys_link+0xae>
  ilock(ip);
    80005db8:	d24fe0ef          	jal	800042dc <ilock>
  if(ip->type == T_DIR){
    80005dbc:	04449703          	lh	a4,68(s1)
    80005dc0:	4785                	li	a5,1
    80005dc2:	06f70663          	beq	a4,a5,80005e2e <sys_link+0xb8>
    80005dc6:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    80005dc8:	04a4d783          	lhu	a5,74(s1)
    80005dcc:	2785                	addiw	a5,a5,1
    80005dce:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80005dd2:	8526                	mv	a0,s1
    80005dd4:	c54fe0ef          	jal	80004228 <iupdate>
  iunlock(ip);
    80005dd8:	8526                	mv	a0,s1
    80005dda:	db0fe0ef          	jal	8000438a <iunlock>
  if((dp = nameiparent(new, name)) == 0)
    80005dde:	fd040593          	addi	a1,s0,-48
    80005de2:	f5040513          	addi	a0,s0,-176
    80005de6:	d27fe0ef          	jal	80004b0c <nameiparent>
    80005dea:	892a                	mv	s2,a0
    80005dec:	cd21                	beqz	a0,80005e44 <sys_link+0xce>
  ilock(dp);
    80005dee:	ceefe0ef          	jal	800042dc <ilock>
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
    80005df2:	00092703          	lw	a4,0(s2)
    80005df6:	409c                	lw	a5,0(s1)
    80005df8:	04f71363          	bne	a4,a5,80005e3e <sys_link+0xc8>
    80005dfc:	40d0                	lw	a2,4(s1)
    80005dfe:	fd040593          	addi	a1,s0,-48
    80005e02:	854a                	mv	a0,s2
    80005e04:	c55fe0ef          	jal	80004a58 <dirlink>
    80005e08:	02054b63          	bltz	a0,80005e3e <sys_link+0xc8>
  iunlockput(dp);
    80005e0c:	854a                	mv	a0,s2
    80005e0e:	ed8fe0ef          	jal	800044e6 <iunlockput>
  iput(ip);
    80005e12:	8526                	mv	a0,s1
    80005e14:	e4afe0ef          	jal	8000445e <iput>
  end_op();
    80005e18:	f19fe0ef          	jal	80004d30 <end_op>
  return 0;
    80005e1c:	4781                	li	a5,0
    80005e1e:	64f2                	ld	s1,280(sp)
    80005e20:	6952                	ld	s2,272(sp)
    80005e22:	a0a1                	j	80005e6a <sys_link+0xf4>
    end_op();
    80005e24:	f0dfe0ef          	jal	80004d30 <end_op>
    return -1;
    80005e28:	57fd                	li	a5,-1
    80005e2a:	64f2                	ld	s1,280(sp)
    80005e2c:	a83d                	j	80005e6a <sys_link+0xf4>
    iunlockput(ip);
    80005e2e:	8526                	mv	a0,s1
    80005e30:	eb6fe0ef          	jal	800044e6 <iunlockput>
    end_op();
    80005e34:	efdfe0ef          	jal	80004d30 <end_op>
    return -1;
    80005e38:	57fd                	li	a5,-1
    80005e3a:	64f2                	ld	s1,280(sp)
    80005e3c:	a03d                	j	80005e6a <sys_link+0xf4>
    iunlockput(dp);
    80005e3e:	854a                	mv	a0,s2
    80005e40:	ea6fe0ef          	jal	800044e6 <iunlockput>
  ilock(ip);
    80005e44:	8526                	mv	a0,s1
    80005e46:	c96fe0ef          	jal	800042dc <ilock>
  ip->nlink--;
    80005e4a:	04a4d783          	lhu	a5,74(s1)
    80005e4e:	37fd                	addiw	a5,a5,-1
    80005e50:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80005e54:	8526                	mv	a0,s1
    80005e56:	bd2fe0ef          	jal	80004228 <iupdate>
  iunlockput(ip);
    80005e5a:	8526                	mv	a0,s1
    80005e5c:	e8afe0ef          	jal	800044e6 <iunlockput>
  end_op();
    80005e60:	ed1fe0ef          	jal	80004d30 <end_op>
  return -1;
    80005e64:	57fd                	li	a5,-1
    80005e66:	64f2                	ld	s1,280(sp)
    80005e68:	6952                	ld	s2,272(sp)
}
    80005e6a:	853e                	mv	a0,a5
    80005e6c:	70b2                	ld	ra,296(sp)
    80005e6e:	7412                	ld	s0,288(sp)
    80005e70:	6155                	addi	sp,sp,304
    80005e72:	8082                	ret

0000000080005e74 <sys_unlink>:
{
    80005e74:	7151                	addi	sp,sp,-240
    80005e76:	f586                	sd	ra,232(sp)
    80005e78:	f1a2                	sd	s0,224(sp)
    80005e7a:	1980                	addi	s0,sp,240
  if(argstr(0, path, MAXPATH) < 0)
    80005e7c:	08000613          	li	a2,128
    80005e80:	f3040593          	addi	a1,s0,-208
    80005e84:	4501                	li	a0,0
    80005e86:	8c9fd0ef          	jal	8000374e <argstr>
    80005e8a:	16054063          	bltz	a0,80005fea <sys_unlink+0x176>
    80005e8e:	eda6                	sd	s1,216(sp)
  begin_op();
    80005e90:	e37fe0ef          	jal	80004cc6 <begin_op>
  if((dp = nameiparent(path, name)) == 0){
    80005e94:	fb040593          	addi	a1,s0,-80
    80005e98:	f3040513          	addi	a0,s0,-208
    80005e9c:	c71fe0ef          	jal	80004b0c <nameiparent>
    80005ea0:	84aa                	mv	s1,a0
    80005ea2:	c945                	beqz	a0,80005f52 <sys_unlink+0xde>
  ilock(dp);
    80005ea4:	c38fe0ef          	jal	800042dc <ilock>
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    80005ea8:	00003597          	auipc	a1,0x3
    80005eac:	82058593          	addi	a1,a1,-2016 # 800086c8 <etext+0x6c8>
    80005eb0:	fb040513          	addi	a0,s0,-80
    80005eb4:	9c3fe0ef          	jal	80004876 <namecmp>
    80005eb8:	10050e63          	beqz	a0,80005fd4 <sys_unlink+0x160>
    80005ebc:	00003597          	auipc	a1,0x3
    80005ec0:	81458593          	addi	a1,a1,-2028 # 800086d0 <etext+0x6d0>
    80005ec4:	fb040513          	addi	a0,s0,-80
    80005ec8:	9affe0ef          	jal	80004876 <namecmp>
    80005ecc:	10050463          	beqz	a0,80005fd4 <sys_unlink+0x160>
    80005ed0:	e9ca                	sd	s2,208(sp)
  if((ip = dirlookup(dp, name, &off)) == 0)
    80005ed2:	f2c40613          	addi	a2,s0,-212
    80005ed6:	fb040593          	addi	a1,s0,-80
    80005eda:	8526                	mv	a0,s1
    80005edc:	9b1fe0ef          	jal	8000488c <dirlookup>
    80005ee0:	892a                	mv	s2,a0
    80005ee2:	0e050863          	beqz	a0,80005fd2 <sys_unlink+0x15e>
  ilock(ip);
    80005ee6:	bf6fe0ef          	jal	800042dc <ilock>
  if(ip->nlink < 1)
    80005eea:	04a91783          	lh	a5,74(s2)
    80005eee:	06f05763          	blez	a5,80005f5c <sys_unlink+0xe8>
  if(ip->type == T_DIR && !isdirempty(ip)){
    80005ef2:	04491703          	lh	a4,68(s2)
    80005ef6:	4785                	li	a5,1
    80005ef8:	06f70963          	beq	a4,a5,80005f6a <sys_unlink+0xf6>
  memset(&de, 0, sizeof(de));
    80005efc:	4641                	li	a2,16
    80005efe:	4581                	li	a1,0
    80005f00:	fc040513          	addi	a0,s0,-64
    80005f04:	ad4fb0ef          	jal	800011d8 <memset>
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80005f08:	4741                	li	a4,16
    80005f0a:	f2c42683          	lw	a3,-212(s0)
    80005f0e:	fc040613          	addi	a2,s0,-64
    80005f12:	4581                	li	a1,0
    80005f14:	8526                	mv	a0,s1
    80005f16:	853fe0ef          	jal	80004768 <writei>
    80005f1a:	47c1                	li	a5,16
    80005f1c:	08f51b63          	bne	a0,a5,80005fb2 <sys_unlink+0x13e>
  if(ip->type == T_DIR){
    80005f20:	04491703          	lh	a4,68(s2)
    80005f24:	4785                	li	a5,1
    80005f26:	08f70d63          	beq	a4,a5,80005fc0 <sys_unlink+0x14c>
  iunlockput(dp);
    80005f2a:	8526                	mv	a0,s1
    80005f2c:	dbafe0ef          	jal	800044e6 <iunlockput>
  ip->nlink--;
    80005f30:	04a95783          	lhu	a5,74(s2)
    80005f34:	37fd                	addiw	a5,a5,-1
    80005f36:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80005f3a:	854a                	mv	a0,s2
    80005f3c:	aecfe0ef          	jal	80004228 <iupdate>
  iunlockput(ip);
    80005f40:	854a                	mv	a0,s2
    80005f42:	da4fe0ef          	jal	800044e6 <iunlockput>
  end_op();
    80005f46:	debfe0ef          	jal	80004d30 <end_op>
  return 0;
    80005f4a:	4501                	li	a0,0
    80005f4c:	64ee                	ld	s1,216(sp)
    80005f4e:	694e                	ld	s2,208(sp)
    80005f50:	a849                	j	80005fe2 <sys_unlink+0x16e>
    end_op();
    80005f52:	ddffe0ef          	jal	80004d30 <end_op>
    return -1;
    80005f56:	557d                	li	a0,-1
    80005f58:	64ee                	ld	s1,216(sp)
    80005f5a:	a061                	j	80005fe2 <sys_unlink+0x16e>
    80005f5c:	e5ce                	sd	s3,200(sp)
    panic("unlink: nlink < 1");
    80005f5e:	00002517          	auipc	a0,0x2
    80005f62:	77a50513          	addi	a0,a0,1914 # 800086d8 <etext+0x6d8>
    80005f66:	87bfa0ef          	jal	800007e0 <panic>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80005f6a:	04c92703          	lw	a4,76(s2)
    80005f6e:	02000793          	li	a5,32
    80005f72:	f8e7f5e3          	bgeu	a5,a4,80005efc <sys_unlink+0x88>
    80005f76:	e5ce                	sd	s3,200(sp)
    80005f78:	02000993          	li	s3,32
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80005f7c:	4741                	li	a4,16
    80005f7e:	86ce                	mv	a3,s3
    80005f80:	f1840613          	addi	a2,s0,-232
    80005f84:	4581                	li	a1,0
    80005f86:	854a                	mv	a0,s2
    80005f88:	ee4fe0ef          	jal	8000466c <readi>
    80005f8c:	47c1                	li	a5,16
    80005f8e:	00f51c63          	bne	a0,a5,80005fa6 <sys_unlink+0x132>
    if(de.inum != 0)
    80005f92:	f1845783          	lhu	a5,-232(s0)
    80005f96:	efa1                	bnez	a5,80005fee <sys_unlink+0x17a>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80005f98:	29c1                	addiw	s3,s3,16
    80005f9a:	04c92783          	lw	a5,76(s2)
    80005f9e:	fcf9efe3          	bltu	s3,a5,80005f7c <sys_unlink+0x108>
    80005fa2:	69ae                	ld	s3,200(sp)
    80005fa4:	bfa1                	j	80005efc <sys_unlink+0x88>
      panic("isdirempty: readi");
    80005fa6:	00002517          	auipc	a0,0x2
    80005faa:	74a50513          	addi	a0,a0,1866 # 800086f0 <etext+0x6f0>
    80005fae:	833fa0ef          	jal	800007e0 <panic>
    80005fb2:	e5ce                	sd	s3,200(sp)
    panic("unlink: writei");
    80005fb4:	00002517          	auipc	a0,0x2
    80005fb8:	75450513          	addi	a0,a0,1876 # 80008708 <etext+0x708>
    80005fbc:	825fa0ef          	jal	800007e0 <panic>
    dp->nlink--;
    80005fc0:	04a4d783          	lhu	a5,74(s1)
    80005fc4:	37fd                	addiw	a5,a5,-1
    80005fc6:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80005fca:	8526                	mv	a0,s1
    80005fcc:	a5cfe0ef          	jal	80004228 <iupdate>
    80005fd0:	bfa9                	j	80005f2a <sys_unlink+0xb6>
    80005fd2:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    80005fd4:	8526                	mv	a0,s1
    80005fd6:	d10fe0ef          	jal	800044e6 <iunlockput>
  end_op();
    80005fda:	d57fe0ef          	jal	80004d30 <end_op>
  return -1;
    80005fde:	557d                	li	a0,-1
    80005fe0:	64ee                	ld	s1,216(sp)
}
    80005fe2:	70ae                	ld	ra,232(sp)
    80005fe4:	740e                	ld	s0,224(sp)
    80005fe6:	616d                	addi	sp,sp,240
    80005fe8:	8082                	ret
    return -1;
    80005fea:	557d                	li	a0,-1
    80005fec:	bfdd                	j	80005fe2 <sys_unlink+0x16e>
    iunlockput(ip);
    80005fee:	854a                	mv	a0,s2
    80005ff0:	cf6fe0ef          	jal	800044e6 <iunlockput>
    goto bad;
    80005ff4:	694e                	ld	s2,208(sp)
    80005ff6:	69ae                	ld	s3,200(sp)
    80005ff8:	bff1                	j	80005fd4 <sys_unlink+0x160>

0000000080005ffa <sys_open>:

uint64
sys_open(void)
{
    80005ffa:	7131                	addi	sp,sp,-192
    80005ffc:	fd06                	sd	ra,184(sp)
    80005ffe:	f922                	sd	s0,176(sp)
    80006000:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    80006002:	f4c40593          	addi	a1,s0,-180
    80006006:	4505                	li	a0,1
    80006008:	f0efd0ef          	jal	80003716 <argint>
  if((n = argstr(0, path, MAXPATH)) < 0)
    8000600c:	08000613          	li	a2,128
    80006010:	f5040593          	addi	a1,s0,-176
    80006014:	4501                	li	a0,0
    80006016:	f38fd0ef          	jal	8000374e <argstr>
    8000601a:	87aa                	mv	a5,a0
    return -1;
    8000601c:	557d                	li	a0,-1
  if((n = argstr(0, path, MAXPATH)) < 0)
    8000601e:	0a07c263          	bltz	a5,800060c2 <sys_open+0xc8>
    80006022:	f526                	sd	s1,168(sp)

  begin_op();
    80006024:	ca3fe0ef          	jal	80004cc6 <begin_op>

  if(omode & O_CREATE){
    80006028:	f4c42783          	lw	a5,-180(s0)
    8000602c:	2007f793          	andi	a5,a5,512
    80006030:	c3d5                	beqz	a5,800060d4 <sys_open+0xda>
    ip = create(path, T_FILE, 0, 0);
    80006032:	4681                	li	a3,0
    80006034:	4601                	li	a2,0
    80006036:	4589                	li	a1,2
    80006038:	f5040513          	addi	a0,s0,-176
    8000603c:	aa7ff0ef          	jal	80005ae2 <create>
    80006040:	84aa                	mv	s1,a0
    if(ip == 0){
    80006042:	c541                	beqz	a0,800060ca <sys_open+0xd0>
      end_op();
      return -1;
    }
  }

  if(ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)){
    80006044:	04449703          	lh	a4,68(s1)
    80006048:	478d                	li	a5,3
    8000604a:	00f71763          	bne	a4,a5,80006058 <sys_open+0x5e>
    8000604e:	0464d703          	lhu	a4,70(s1)
    80006052:	47a5                	li	a5,9
    80006054:	0ae7ed63          	bltu	a5,a4,8000610e <sys_open+0x114>
    80006058:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
    8000605a:	fd5fe0ef          	jal	8000502e <filealloc>
    8000605e:	892a                	mv	s2,a0
    80006060:	c179                	beqz	a0,80006126 <sys_open+0x12c>
    80006062:	ed4e                	sd	s3,152(sp)
    80006064:	a41ff0ef          	jal	80005aa4 <fdalloc>
    80006068:	89aa                	mv	s3,a0
    8000606a:	0a054a63          	bltz	a0,8000611e <sys_open+0x124>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if(ip->type == T_DEVICE){
    8000606e:	04449703          	lh	a4,68(s1)
    80006072:	478d                	li	a5,3
    80006074:	0cf70263          	beq	a4,a5,80006138 <sys_open+0x13e>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    80006078:	4789                	li	a5,2
    8000607a:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    8000607e:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    80006082:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    80006086:	f4c42783          	lw	a5,-180(s0)
    8000608a:	0017c713          	xori	a4,a5,1
    8000608e:	8b05                	andi	a4,a4,1
    80006090:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    80006094:	0037f713          	andi	a4,a5,3
    80006098:	00e03733          	snez	a4,a4
    8000609c:	00e904a3          	sb	a4,9(s2)

  if((omode & O_TRUNC) && ip->type == T_FILE){
    800060a0:	4007f793          	andi	a5,a5,1024
    800060a4:	c791                	beqz	a5,800060b0 <sys_open+0xb6>
    800060a6:	04449703          	lh	a4,68(s1)
    800060aa:	4789                	li	a5,2
    800060ac:	08f70d63          	beq	a4,a5,80006146 <sys_open+0x14c>
    itrunc(ip);
  }

  iunlock(ip);
    800060b0:	8526                	mv	a0,s1
    800060b2:	ad8fe0ef          	jal	8000438a <iunlock>
  end_op();
    800060b6:	c7bfe0ef          	jal	80004d30 <end_op>

  return fd;
    800060ba:	854e                	mv	a0,s3
    800060bc:	74aa                	ld	s1,168(sp)
    800060be:	790a                	ld	s2,160(sp)
    800060c0:	69ea                	ld	s3,152(sp)
}
    800060c2:	70ea                	ld	ra,184(sp)
    800060c4:	744a                	ld	s0,176(sp)
    800060c6:	6129                	addi	sp,sp,192
    800060c8:	8082                	ret
      end_op();
    800060ca:	c67fe0ef          	jal	80004d30 <end_op>
      return -1;
    800060ce:	557d                	li	a0,-1
    800060d0:	74aa                	ld	s1,168(sp)
    800060d2:	bfc5                	j	800060c2 <sys_open+0xc8>
    if((ip = namei(path)) == 0){
    800060d4:	f5040513          	addi	a0,s0,-176
    800060d8:	a1bfe0ef          	jal	80004af2 <namei>
    800060dc:	84aa                	mv	s1,a0
    800060de:	c11d                	beqz	a0,80006104 <sys_open+0x10a>
    ilock(ip);
    800060e0:	9fcfe0ef          	jal	800042dc <ilock>
    if(ip->type == T_DIR && omode != O_RDONLY){
    800060e4:	04449703          	lh	a4,68(s1)
    800060e8:	4785                	li	a5,1
    800060ea:	f4f71de3          	bne	a4,a5,80006044 <sys_open+0x4a>
    800060ee:	f4c42783          	lw	a5,-180(s0)
    800060f2:	d3bd                	beqz	a5,80006058 <sys_open+0x5e>
      iunlockput(ip);
    800060f4:	8526                	mv	a0,s1
    800060f6:	bf0fe0ef          	jal	800044e6 <iunlockput>
      end_op();
    800060fa:	c37fe0ef          	jal	80004d30 <end_op>
      return -1;
    800060fe:	557d                	li	a0,-1
    80006100:	74aa                	ld	s1,168(sp)
    80006102:	b7c1                	j	800060c2 <sys_open+0xc8>
      end_op();
    80006104:	c2dfe0ef          	jal	80004d30 <end_op>
      return -1;
    80006108:	557d                	li	a0,-1
    8000610a:	74aa                	ld	s1,168(sp)
    8000610c:	bf5d                	j	800060c2 <sys_open+0xc8>
    iunlockput(ip);
    8000610e:	8526                	mv	a0,s1
    80006110:	bd6fe0ef          	jal	800044e6 <iunlockput>
    end_op();
    80006114:	c1dfe0ef          	jal	80004d30 <end_op>
    return -1;
    80006118:	557d                	li	a0,-1
    8000611a:	74aa                	ld	s1,168(sp)
    8000611c:	b75d                	j	800060c2 <sys_open+0xc8>
      fileclose(f);
    8000611e:	854a                	mv	a0,s2
    80006120:	fb3fe0ef          	jal	800050d2 <fileclose>
    80006124:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    80006126:	8526                	mv	a0,s1
    80006128:	bbefe0ef          	jal	800044e6 <iunlockput>
    end_op();
    8000612c:	c05fe0ef          	jal	80004d30 <end_op>
    return -1;
    80006130:	557d                	li	a0,-1
    80006132:	74aa                	ld	s1,168(sp)
    80006134:	790a                	ld	s2,160(sp)
    80006136:	b771                	j	800060c2 <sys_open+0xc8>
    f->type = FD_DEVICE;
    80006138:	00f92023          	sw	a5,0(s2)
    f->major = ip->major;
    8000613c:	04649783          	lh	a5,70(s1)
    80006140:	02f91223          	sh	a5,36(s2)
    80006144:	bf3d                	j	80006082 <sys_open+0x88>
    itrunc(ip);
    80006146:	8526                	mv	a0,s1
    80006148:	a82fe0ef          	jal	800043ca <itrunc>
    8000614c:	b795                	j	800060b0 <sys_open+0xb6>

000000008000614e <sys_mkdir>:

uint64
sys_mkdir(void)
{
    8000614e:	7175                	addi	sp,sp,-144
    80006150:	e506                	sd	ra,136(sp)
    80006152:	e122                	sd	s0,128(sp)
    80006154:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    80006156:	b71fe0ef          	jal	80004cc6 <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
    8000615a:	08000613          	li	a2,128
    8000615e:	f7040593          	addi	a1,s0,-144
    80006162:	4501                	li	a0,0
    80006164:	deafd0ef          	jal	8000374e <argstr>
    80006168:	02054363          	bltz	a0,8000618e <sys_mkdir+0x40>
    8000616c:	4681                	li	a3,0
    8000616e:	4601                	li	a2,0
    80006170:	4585                	li	a1,1
    80006172:	f7040513          	addi	a0,s0,-144
    80006176:	96dff0ef          	jal	80005ae2 <create>
    8000617a:	c911                	beqz	a0,8000618e <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    8000617c:	b6afe0ef          	jal	800044e6 <iunlockput>
  end_op();
    80006180:	bb1fe0ef          	jal	80004d30 <end_op>
  return 0;
    80006184:	4501                	li	a0,0
}
    80006186:	60aa                	ld	ra,136(sp)
    80006188:	640a                	ld	s0,128(sp)
    8000618a:	6149                	addi	sp,sp,144
    8000618c:	8082                	ret
    end_op();
    8000618e:	ba3fe0ef          	jal	80004d30 <end_op>
    return -1;
    80006192:	557d                	li	a0,-1
    80006194:	bfcd                	j	80006186 <sys_mkdir+0x38>

0000000080006196 <sys_mknod>:

uint64
sys_mknod(void)
{
    80006196:	7135                	addi	sp,sp,-160
    80006198:	ed06                	sd	ra,152(sp)
    8000619a:	e922                	sd	s0,144(sp)
    8000619c:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    8000619e:	b29fe0ef          	jal	80004cc6 <begin_op>
  argint(1, &major);
    800061a2:	f6c40593          	addi	a1,s0,-148
    800061a6:	4505                	li	a0,1
    800061a8:	d6efd0ef          	jal	80003716 <argint>
  argint(2, &minor);
    800061ac:	f6840593          	addi	a1,s0,-152
    800061b0:	4509                	li	a0,2
    800061b2:	d64fd0ef          	jal	80003716 <argint>
  if((argstr(0, path, MAXPATH)) < 0 ||
    800061b6:	08000613          	li	a2,128
    800061ba:	f7040593          	addi	a1,s0,-144
    800061be:	4501                	li	a0,0
    800061c0:	d8efd0ef          	jal	8000374e <argstr>
    800061c4:	02054563          	bltz	a0,800061ee <sys_mknod+0x58>
     (ip = create(path, T_DEVICE, major, minor)) == 0){
    800061c8:	f6841683          	lh	a3,-152(s0)
    800061cc:	f6c41603          	lh	a2,-148(s0)
    800061d0:	458d                	li	a1,3
    800061d2:	f7040513          	addi	a0,s0,-144
    800061d6:	90dff0ef          	jal	80005ae2 <create>
  if((argstr(0, path, MAXPATH)) < 0 ||
    800061da:	c911                	beqz	a0,800061ee <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    800061dc:	b0afe0ef          	jal	800044e6 <iunlockput>
  end_op();
    800061e0:	b51fe0ef          	jal	80004d30 <end_op>
  return 0;
    800061e4:	4501                	li	a0,0
}
    800061e6:	60ea                	ld	ra,152(sp)
    800061e8:	644a                	ld	s0,144(sp)
    800061ea:	610d                	addi	sp,sp,160
    800061ec:	8082                	ret
    end_op();
    800061ee:	b43fe0ef          	jal	80004d30 <end_op>
    return -1;
    800061f2:	557d                	li	a0,-1
    800061f4:	bfcd                	j	800061e6 <sys_mknod+0x50>

00000000800061f6 <sys_chdir>:

uint64
sys_chdir(void)
{
    800061f6:	7135                	addi	sp,sp,-160
    800061f8:	ed06                	sd	ra,152(sp)
    800061fa:	e922                	sd	s0,144(sp)
    800061fc:	e14a                	sd	s2,128(sp)
    800061fe:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    80006200:	e1ffb0ef          	jal	8000201e <myproc>
    80006204:	892a                	mv	s2,a0
  
  begin_op();
    80006206:	ac1fe0ef          	jal	80004cc6 <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0){
    8000620a:	08000613          	li	a2,128
    8000620e:	f6040593          	addi	a1,s0,-160
    80006212:	4501                	li	a0,0
    80006214:	d3afd0ef          	jal	8000374e <argstr>
    80006218:	04054363          	bltz	a0,8000625e <sys_chdir+0x68>
    8000621c:	e526                	sd	s1,136(sp)
    8000621e:	f6040513          	addi	a0,s0,-160
    80006222:	8d1fe0ef          	jal	80004af2 <namei>
    80006226:	84aa                	mv	s1,a0
    80006228:	c915                	beqz	a0,8000625c <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    8000622a:	8b2fe0ef          	jal	800042dc <ilock>
  if(ip->type != T_DIR){
    8000622e:	04449703          	lh	a4,68(s1)
    80006232:	4785                	li	a5,1
    80006234:	02f71963          	bne	a4,a5,80006266 <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80006238:	8526                	mv	a0,s1
    8000623a:	950fe0ef          	jal	8000438a <iunlock>
  iput(p->cwd);
    8000623e:	19893503          	ld	a0,408(s2)
    80006242:	a1cfe0ef          	jal	8000445e <iput>
  end_op();
    80006246:	aebfe0ef          	jal	80004d30 <end_op>
  p->cwd = ip;
    8000624a:	18993c23          	sd	s1,408(s2)
  return 0;
    8000624e:	4501                	li	a0,0
    80006250:	64aa                	ld	s1,136(sp)
}
    80006252:	60ea                	ld	ra,152(sp)
    80006254:	644a                	ld	s0,144(sp)
    80006256:	690a                	ld	s2,128(sp)
    80006258:	610d                	addi	sp,sp,160
    8000625a:	8082                	ret
    8000625c:	64aa                	ld	s1,136(sp)
    end_op();
    8000625e:	ad3fe0ef          	jal	80004d30 <end_op>
    return -1;
    80006262:	557d                	li	a0,-1
    80006264:	b7fd                	j	80006252 <sys_chdir+0x5c>
    iunlockput(ip);
    80006266:	8526                	mv	a0,s1
    80006268:	a7efe0ef          	jal	800044e6 <iunlockput>
    end_op();
    8000626c:	ac5fe0ef          	jal	80004d30 <end_op>
    return -1;
    80006270:	557d                	li	a0,-1
    80006272:	64aa                	ld	s1,136(sp)
    80006274:	bff9                	j	80006252 <sys_chdir+0x5c>

0000000080006276 <sys_exec>:

uint64
sys_exec(void)
{
    80006276:	7121                	addi	sp,sp,-448
    80006278:	ff06                	sd	ra,440(sp)
    8000627a:	fb22                	sd	s0,432(sp)
    8000627c:	0380                	addi	s0,sp,448
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    8000627e:	e4840593          	addi	a1,s0,-440
    80006282:	4505                	li	a0,1
    80006284:	caefd0ef          	jal	80003732 <argaddr>
  if(argstr(0, path, MAXPATH) < 0) {
    80006288:	08000613          	li	a2,128
    8000628c:	f5040593          	addi	a1,s0,-176
    80006290:	4501                	li	a0,0
    80006292:	cbcfd0ef          	jal	8000374e <argstr>
    80006296:	87aa                	mv	a5,a0
    return -1;
    80006298:	557d                	li	a0,-1
  if(argstr(0, path, MAXPATH) < 0) {
    8000629a:	0c07c463          	bltz	a5,80006362 <sys_exec+0xec>
    8000629e:	f726                	sd	s1,424(sp)
    800062a0:	f34a                	sd	s2,416(sp)
    800062a2:	ef4e                	sd	s3,408(sp)
    800062a4:	eb52                	sd	s4,400(sp)
  }
  memset(argv, 0, sizeof(argv));
    800062a6:	10000613          	li	a2,256
    800062aa:	4581                	li	a1,0
    800062ac:	e5040513          	addi	a0,s0,-432
    800062b0:	f29fa0ef          	jal	800011d8 <memset>
  for(i=0;; i++){
    if(i >= NELEM(argv)){
    800062b4:	e5040493          	addi	s1,s0,-432
  memset(argv, 0, sizeof(argv));
    800062b8:	89a6                	mv	s3,s1
    800062ba:	4901                	li	s2,0
    if(i >= NELEM(argv)){
    800062bc:	02000a13          	li	s4,32
      goto bad;
    }
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    800062c0:	00391513          	slli	a0,s2,0x3
    800062c4:	e4040593          	addi	a1,s0,-448
    800062c8:	e4843783          	ld	a5,-440(s0)
    800062cc:	953e                	add	a0,a0,a5
    800062ce:	bbefd0ef          	jal	8000368c <fetchaddr>
    800062d2:	02054663          	bltz	a0,800062fe <sys_exec+0x88>
      goto bad;
    }
    if(uarg == 0){
    800062d6:	e4043783          	ld	a5,-448(s0)
    800062da:	c3a9                	beqz	a5,8000631c <sys_exec+0xa6>
      argv[i] = 0;
      break;
    }
    argv[i] = kalloc();
    800062dc:	84bfa0ef          	jal	80000b26 <kalloc>
    800062e0:	85aa                	mv	a1,a0
    800062e2:	00a9b023          	sd	a0,0(s3)
    if(argv[i] == 0)
    800062e6:	cd01                	beqz	a0,800062fe <sys_exec+0x88>
      goto bad;
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    800062e8:	6605                	lui	a2,0x1
    800062ea:	e4043503          	ld	a0,-448(s0)
    800062ee:	be8fd0ef          	jal	800036d6 <fetchstr>
    800062f2:	00054663          	bltz	a0,800062fe <sys_exec+0x88>
    if(i >= NELEM(argv)){
    800062f6:	0905                	addi	s2,s2,1
    800062f8:	09a1                	addi	s3,s3,8
    800062fa:	fd4913e3          	bne	s2,s4,800062c0 <sys_exec+0x4a>
    kfree(argv[i]);

  return ret;

 bad:
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800062fe:	f5040913          	addi	s2,s0,-176
    80006302:	6088                	ld	a0,0(s1)
    80006304:	c931                	beqz	a0,80006358 <sys_exec+0xe2>
    kfree(argv[i]);
    80006306:	f16fa0ef          	jal	80000a1c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000630a:	04a1                	addi	s1,s1,8
    8000630c:	ff249be3          	bne	s1,s2,80006302 <sys_exec+0x8c>
  return -1;
    80006310:	557d                	li	a0,-1
    80006312:	74ba                	ld	s1,424(sp)
    80006314:	791a                	ld	s2,416(sp)
    80006316:	69fa                	ld	s3,408(sp)
    80006318:	6a5a                	ld	s4,400(sp)
    8000631a:	a0a1                	j	80006362 <sys_exec+0xec>
      argv[i] = 0;
    8000631c:	0009079b          	sext.w	a5,s2
    80006320:	078e                	slli	a5,a5,0x3
    80006322:	fd078793          	addi	a5,a5,-48
    80006326:	97a2                	add	a5,a5,s0
    80006328:	e807b023          	sd	zero,-384(a5)
  int ret = kexec(path, argv);
    8000632c:	e5040593          	addi	a1,s0,-432
    80006330:	f5040513          	addi	a0,s0,-176
    80006334:	ba6ff0ef          	jal	800056da <kexec>
    80006338:	892a                	mv	s2,a0
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000633a:	f5040993          	addi	s3,s0,-176
    8000633e:	6088                	ld	a0,0(s1)
    80006340:	c511                	beqz	a0,8000634c <sys_exec+0xd6>
    kfree(argv[i]);
    80006342:	edafa0ef          	jal	80000a1c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80006346:	04a1                	addi	s1,s1,8
    80006348:	ff349be3          	bne	s1,s3,8000633e <sys_exec+0xc8>
  return ret;
    8000634c:	854a                	mv	a0,s2
    8000634e:	74ba                	ld	s1,424(sp)
    80006350:	791a                	ld	s2,416(sp)
    80006352:	69fa                	ld	s3,408(sp)
    80006354:	6a5a                	ld	s4,400(sp)
    80006356:	a031                	j	80006362 <sys_exec+0xec>
  return -1;
    80006358:	557d                	li	a0,-1
    8000635a:	74ba                	ld	s1,424(sp)
    8000635c:	791a                	ld	s2,416(sp)
    8000635e:	69fa                	ld	s3,408(sp)
    80006360:	6a5a                	ld	s4,400(sp)
}
    80006362:	70fa                	ld	ra,440(sp)
    80006364:	745a                	ld	s0,432(sp)
    80006366:	6139                	addi	sp,sp,448
    80006368:	8082                	ret

000000008000636a <sys_pipe>:

uint64
sys_pipe(void)
{
    8000636a:	7139                	addi	sp,sp,-64
    8000636c:	fc06                	sd	ra,56(sp)
    8000636e:	f822                	sd	s0,48(sp)
    80006370:	f426                	sd	s1,40(sp)
    80006372:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80006374:	cabfb0ef          	jal	8000201e <myproc>
    80006378:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    8000637a:	fd840593          	addi	a1,s0,-40
    8000637e:	4501                	li	a0,0
    80006380:	bb2fd0ef          	jal	80003732 <argaddr>
  if(pipealloc(&rf, &wf) < 0)
    80006384:	fc840593          	addi	a1,s0,-56
    80006388:	fd040513          	addi	a0,s0,-48
    8000638c:	850ff0ef          	jal	800053dc <pipealloc>
    return -1;
    80006390:	57fd                	li	a5,-1
  if(pipealloc(&rf, &wf) < 0)
    80006392:	0a054763          	bltz	a0,80006440 <sys_pipe+0xd6>
  fd0 = -1;
    80006396:	fcf42223          	sw	a5,-60(s0)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
    8000639a:	fd043503          	ld	a0,-48(s0)
    8000639e:	f06ff0ef          	jal	80005aa4 <fdalloc>
    800063a2:	fca42223          	sw	a0,-60(s0)
    800063a6:	08054463          	bltz	a0,8000642e <sys_pipe+0xc4>
    800063aa:	fc843503          	ld	a0,-56(s0)
    800063ae:	ef6ff0ef          	jal	80005aa4 <fdalloc>
    800063b2:	fca42023          	sw	a0,-64(s0)
    800063b6:	06054263          	bltz	a0,8000641a <sys_pipe+0xb0>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    800063ba:	4691                	li	a3,4
    800063bc:	fc440613          	addi	a2,s0,-60
    800063c0:	fd843583          	ld	a1,-40(s0)
    800063c4:	6cc8                	ld	a0,152(s1)
    800063c6:	959fb0ef          	jal	80001d1e <copyout>
    800063ca:	00054e63          	bltz	a0,800063e6 <sys_pipe+0x7c>
     copyout(p->pagetable, fdarray+sizeof(fd0), (char *)&fd1, sizeof(fd1)) < 0){
    800063ce:	4691                	li	a3,4
    800063d0:	fc040613          	addi	a2,s0,-64
    800063d4:	fd843583          	ld	a1,-40(s0)
    800063d8:	0591                	addi	a1,a1,4
    800063da:	6cc8                	ld	a0,152(s1)
    800063dc:	943fb0ef          	jal	80001d1e <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    800063e0:	4781                	li	a5,0
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    800063e2:	04055f63          	bgez	a0,80006440 <sys_pipe+0xd6>
    p->ofile[fd0] = 0;
    800063e6:	fc442783          	lw	a5,-60(s0)
    800063ea:	02278793          	addi	a5,a5,34
    800063ee:	078e                	slli	a5,a5,0x3
    800063f0:	97a6                	add	a5,a5,s1
    800063f2:	0007b423          	sd	zero,8(a5)
    p->ofile[fd1] = 0;
    800063f6:	fc042783          	lw	a5,-64(s0)
    800063fa:	02278793          	addi	a5,a5,34
    800063fe:	078e                	slli	a5,a5,0x3
    80006400:	94be                	add	s1,s1,a5
    80006402:	0004b423          	sd	zero,8(s1)
    fileclose(rf);
    80006406:	fd043503          	ld	a0,-48(s0)
    8000640a:	cc9fe0ef          	jal	800050d2 <fileclose>
    fileclose(wf);
    8000640e:	fc843503          	ld	a0,-56(s0)
    80006412:	cc1fe0ef          	jal	800050d2 <fileclose>
    return -1;
    80006416:	57fd                	li	a5,-1
    80006418:	a025                	j	80006440 <sys_pipe+0xd6>
    if(fd0 >= 0)
    8000641a:	fc442783          	lw	a5,-60(s0)
    8000641e:	0007c863          	bltz	a5,8000642e <sys_pipe+0xc4>
      p->ofile[fd0] = 0;
    80006422:	02278793          	addi	a5,a5,34
    80006426:	078e                	slli	a5,a5,0x3
    80006428:	97a6                	add	a5,a5,s1
    8000642a:	0007b423          	sd	zero,8(a5)
    fileclose(rf);
    8000642e:	fd043503          	ld	a0,-48(s0)
    80006432:	ca1fe0ef          	jal	800050d2 <fileclose>
    fileclose(wf);
    80006436:	fc843503          	ld	a0,-56(s0)
    8000643a:	c99fe0ef          	jal	800050d2 <fileclose>
    return -1;
    8000643e:	57fd                	li	a5,-1
}
    80006440:	853e                	mv	a0,a5
    80006442:	70e2                	ld	ra,56(sp)
    80006444:	7442                	ld	s0,48(sp)
    80006446:	74a2                	ld	s1,40(sp)
    80006448:	6121                	addi	sp,sp,64
    8000644a:	8082                	ret
    8000644c:	0000                	unimp
	...

0000000080006450 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80006450:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80006452:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80006454:	e80e                	sd	gp,16(sp)
        sd tp, 24(sp)
    80006456:	ec12                	sd	tp,24(sp)
        sd t0, 32(sp)
    80006458:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    8000645a:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    8000645c:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    8000645e:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    80006460:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    80006462:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    80006464:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    80006466:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    80006468:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    8000646a:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    8000646c:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    8000646e:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    80006470:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    80006472:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    80006474:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    80006476:	fbbfc0ef          	jal	80003430 <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    8000647a:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    8000647c:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    8000647e:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    80006480:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    80006482:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    80006484:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    80006486:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    80006488:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    8000648a:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    8000648c:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    8000648e:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    80006490:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    80006492:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    80006494:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    80006496:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    80006498:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    8000649a:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    8000649c:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    8000649e:	10200073          	sret
	...

00000000800064ae <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    800064ae:	1141                	addi	sp,sp,-16
    800064b0:	e422                	sd	s0,8(sp)
    800064b2:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32*)(PLIC + UART0_IRQ*4) = 1;
    800064b4:	0c0007b7          	lui	a5,0xc000
    800064b8:	4705                	li	a4,1
    800064ba:	d798                	sw	a4,40(a5)
  *(uint32*)(PLIC + VIRTIO0_IRQ*4) = 1;
    800064bc:	0c0007b7          	lui	a5,0xc000
    800064c0:	c3d8                	sw	a4,4(a5)
}
    800064c2:	6422                	ld	s0,8(sp)
    800064c4:	0141                	addi	sp,sp,16
    800064c6:	8082                	ret

00000000800064c8 <plicinithart>:

void
plicinithart(void)
{
    800064c8:	1141                	addi	sp,sp,-16
    800064ca:	e406                	sd	ra,8(sp)
    800064cc:	e022                	sd	s0,0(sp)
    800064ce:	0800                	addi	s0,sp,16
  int hart = cpuid();
    800064d0:	b23fb0ef          	jal	80001ff2 <cpuid>
  
  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(uint32*)PLIC_SENABLE(hart) = (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    800064d4:	0085171b          	slliw	a4,a0,0x8
    800064d8:	0c0027b7          	lui	a5,0xc002
    800064dc:	97ba                	add	a5,a5,a4
    800064de:	40200713          	li	a4,1026
    800064e2:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32*)PLIC_SPRIORITY(hart) = 0;
    800064e6:	00d5151b          	slliw	a0,a0,0xd
    800064ea:	0c2017b7          	lui	a5,0xc201
    800064ee:	97aa                	add	a5,a5,a0
    800064f0:	0007a023          	sw	zero,0(a5) # c201000 <_entry-0x73dff000>
}
    800064f4:	60a2                	ld	ra,8(sp)
    800064f6:	6402                	ld	s0,0(sp)
    800064f8:	0141                	addi	sp,sp,16
    800064fa:	8082                	ret

00000000800064fc <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    800064fc:	1141                	addi	sp,sp,-16
    800064fe:	e406                	sd	ra,8(sp)
    80006500:	e022                	sd	s0,0(sp)
    80006502:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80006504:	aeffb0ef          	jal	80001ff2 <cpuid>
  int irq = *(uint32*)PLIC_SCLAIM(hart);
    80006508:	00d5151b          	slliw	a0,a0,0xd
    8000650c:	0c2017b7          	lui	a5,0xc201
    80006510:	97aa                	add	a5,a5,a0
  return irq;
}
    80006512:	43c8                	lw	a0,4(a5)
    80006514:	60a2                	ld	ra,8(sp)
    80006516:	6402                	ld	s0,0(sp)
    80006518:	0141                	addi	sp,sp,16
    8000651a:	8082                	ret

000000008000651c <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    8000651c:	1101                	addi	sp,sp,-32
    8000651e:	ec06                	sd	ra,24(sp)
    80006520:	e822                	sd	s0,16(sp)
    80006522:	e426                	sd	s1,8(sp)
    80006524:	1000                	addi	s0,sp,32
    80006526:	84aa                	mv	s1,a0
  int hart = cpuid();
    80006528:	acbfb0ef          	jal	80001ff2 <cpuid>
  *(uint32*)PLIC_SCLAIM(hart) = irq;
    8000652c:	00d5151b          	slliw	a0,a0,0xd
    80006530:	0c2017b7          	lui	a5,0xc201
    80006534:	97aa                	add	a5,a5,a0
    80006536:	c3c4                	sw	s1,4(a5)
}
    80006538:	60e2                	ld	ra,24(sp)
    8000653a:	6442                	ld	s0,16(sp)
    8000653c:	64a2                	ld	s1,8(sp)
    8000653e:	6105                	addi	sp,sp,32
    80006540:	8082                	ret

0000000080006542 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80006542:	1141                	addi	sp,sp,-16
    80006544:	e406                	sd	ra,8(sp)
    80006546:	e022                	sd	s0,0(sp)
    80006548:	0800                	addi	s0,sp,16
  if(i >= NUM)
    8000654a:	479d                	li	a5,7
    8000654c:	04a7ca63          	blt	a5,a0,800065a0 <free_desc+0x5e>
    panic("free_desc 1");
  if(disk.free[i])
    80006550:	0041e797          	auipc	a5,0x41e
    80006554:	2c078793          	addi	a5,a5,704 # 80424810 <disk>
    80006558:	97aa                	add	a5,a5,a0
    8000655a:	0187c783          	lbu	a5,24(a5)
    8000655e:	e7b9                	bnez	a5,800065ac <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80006560:	00451693          	slli	a3,a0,0x4
    80006564:	0041e797          	auipc	a5,0x41e
    80006568:	2ac78793          	addi	a5,a5,684 # 80424810 <disk>
    8000656c:	6398                	ld	a4,0(a5)
    8000656e:	9736                	add	a4,a4,a3
    80006570:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    80006574:	6398                	ld	a4,0(a5)
    80006576:	9736                	add	a4,a4,a3
    80006578:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    8000657c:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80006580:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    80006584:	97aa                	add	a5,a5,a0
    80006586:	4705                	li	a4,1
    80006588:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    8000658c:	0041e517          	auipc	a0,0x41e
    80006590:	29c50513          	addi	a0,a0,668 # 80424828 <disk+0x18>
    80006594:	a96fc0ef          	jal	8000282a <wakeup>
}
    80006598:	60a2                	ld	ra,8(sp)
    8000659a:	6402                	ld	s0,0(sp)
    8000659c:	0141                	addi	sp,sp,16
    8000659e:	8082                	ret
    panic("free_desc 1");
    800065a0:	00002517          	auipc	a0,0x2
    800065a4:	17850513          	addi	a0,a0,376 # 80008718 <etext+0x718>
    800065a8:	a38fa0ef          	jal	800007e0 <panic>
    panic("free_desc 2");
    800065ac:	00002517          	auipc	a0,0x2
    800065b0:	17c50513          	addi	a0,a0,380 # 80008728 <etext+0x728>
    800065b4:	a2cfa0ef          	jal	800007e0 <panic>

00000000800065b8 <virtio_disk_init>:
{
    800065b8:	1101                	addi	sp,sp,-32
    800065ba:	ec06                	sd	ra,24(sp)
    800065bc:	e822                	sd	s0,16(sp)
    800065be:	e426                	sd	s1,8(sp)
    800065c0:	e04a                	sd	s2,0(sp)
    800065c2:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    800065c4:	00002597          	auipc	a1,0x2
    800065c8:	17458593          	addi	a1,a1,372 # 80008738 <etext+0x738>
    800065cc:	0041e517          	auipc	a0,0x41e
    800065d0:	36c50513          	addi	a0,a0,876 # 80424938 <disk+0x128>
    800065d4:	ab1fa0ef          	jal	80001084 <initlock>
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    800065d8:	100017b7          	lui	a5,0x10001
    800065dc:	4398                	lw	a4,0(a5)
    800065de:	2701                	sext.w	a4,a4
    800065e0:	747277b7          	lui	a5,0x74727
    800065e4:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    800065e8:	18f71063          	bne	a4,a5,80006768 <virtio_disk_init+0x1b0>
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    800065ec:	100017b7          	lui	a5,0x10001
    800065f0:	0791                	addi	a5,a5,4 # 10001004 <_entry-0x6fffeffc>
    800065f2:	439c                	lw	a5,0(a5)
    800065f4:	2781                	sext.w	a5,a5
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    800065f6:	4709                	li	a4,2
    800065f8:	16e79863          	bne	a5,a4,80006768 <virtio_disk_init+0x1b0>
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    800065fc:	100017b7          	lui	a5,0x10001
    80006600:	07a1                	addi	a5,a5,8 # 10001008 <_entry-0x6fffeff8>
    80006602:	439c                	lw	a5,0(a5)
    80006604:	2781                	sext.w	a5,a5
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    80006606:	16e79163          	bne	a5,a4,80006768 <virtio_disk_init+0x1b0>
     *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551){
    8000660a:	100017b7          	lui	a5,0x10001
    8000660e:	47d8                	lw	a4,12(a5)
    80006610:	2701                	sext.w	a4,a4
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80006612:	554d47b7          	lui	a5,0x554d4
    80006616:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    8000661a:	14f71763          	bne	a4,a5,80006768 <virtio_disk_init+0x1b0>
  *R(VIRTIO_MMIO_STATUS) = status;
    8000661e:	100017b7          	lui	a5,0x10001
    80006622:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    80006626:	4705                	li	a4,1
    80006628:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    8000662a:	470d                	li	a4,3
    8000662c:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    8000662e:	10001737          	lui	a4,0x10001
    80006632:	4b14                	lw	a3,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80006634:	c7ffe737          	lui	a4,0xc7ffe
    80006638:	75f70713          	addi	a4,a4,1887 # ffffffffc7ffe75f <end+0xffffffff47bd9a07>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    8000663c:	8ef9                	and	a3,a3,a4
    8000663e:	10001737          	lui	a4,0x10001
    80006642:	d314                	sw	a3,32(a4)
  *R(VIRTIO_MMIO_STATUS) = status;
    80006644:	472d                	li	a4,11
    80006646:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80006648:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    8000664c:	439c                	lw	a5,0(a5)
    8000664e:	0007891b          	sext.w	s2,a5
  if(!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    80006652:	8ba1                	andi	a5,a5,8
    80006654:	12078063          	beqz	a5,80006774 <virtio_disk_init+0x1bc>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80006658:	100017b7          	lui	a5,0x10001
    8000665c:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if(*R(VIRTIO_MMIO_QUEUE_READY))
    80006660:	100017b7          	lui	a5,0x10001
    80006664:	04478793          	addi	a5,a5,68 # 10001044 <_entry-0x6fffefbc>
    80006668:	439c                	lw	a5,0(a5)
    8000666a:	2781                	sext.w	a5,a5
    8000666c:	10079a63          	bnez	a5,80006780 <virtio_disk_init+0x1c8>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80006670:	100017b7          	lui	a5,0x10001
    80006674:	03478793          	addi	a5,a5,52 # 10001034 <_entry-0x6fffefcc>
    80006678:	439c                	lw	a5,0(a5)
    8000667a:	2781                	sext.w	a5,a5
  if(max == 0)
    8000667c:	10078863          	beqz	a5,8000678c <virtio_disk_init+0x1d4>
  if(max < NUM)
    80006680:	471d                	li	a4,7
    80006682:	10f77b63          	bgeu	a4,a5,80006798 <virtio_disk_init+0x1e0>
  disk.desc = kalloc();
    80006686:	ca0fa0ef          	jal	80000b26 <kalloc>
    8000668a:	0041e497          	auipc	s1,0x41e
    8000668e:	18648493          	addi	s1,s1,390 # 80424810 <disk>
    80006692:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    80006694:	c92fa0ef          	jal	80000b26 <kalloc>
    80006698:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    8000669a:	c8cfa0ef          	jal	80000b26 <kalloc>
    8000669e:	87aa                	mv	a5,a0
    800066a0:	e888                	sd	a0,16(s1)
  if(!disk.desc || !disk.avail || !disk.used)
    800066a2:	6088                	ld	a0,0(s1)
    800066a4:	10050063          	beqz	a0,800067a4 <virtio_disk_init+0x1ec>
    800066a8:	0041e717          	auipc	a4,0x41e
    800066ac:	17073703          	ld	a4,368(a4) # 80424818 <disk+0x8>
    800066b0:	0e070a63          	beqz	a4,800067a4 <virtio_disk_init+0x1ec>
    800066b4:	0e078863          	beqz	a5,800067a4 <virtio_disk_init+0x1ec>
  memset(disk.desc, 0, PGSIZE);
    800066b8:	6605                	lui	a2,0x1
    800066ba:	4581                	li	a1,0
    800066bc:	b1dfa0ef          	jal	800011d8 <memset>
  memset(disk.avail, 0, PGSIZE);
    800066c0:	0041e497          	auipc	s1,0x41e
    800066c4:	15048493          	addi	s1,s1,336 # 80424810 <disk>
    800066c8:	6605                	lui	a2,0x1
    800066ca:	4581                	li	a1,0
    800066cc:	6488                	ld	a0,8(s1)
    800066ce:	b0bfa0ef          	jal	800011d8 <memset>
  memset(disk.used, 0, PGSIZE);
    800066d2:	6605                	lui	a2,0x1
    800066d4:	4581                	li	a1,0
    800066d6:	6888                	ld	a0,16(s1)
    800066d8:	b01fa0ef          	jal	800011d8 <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    800066dc:	100017b7          	lui	a5,0x10001
    800066e0:	4721                	li	a4,8
    800066e2:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    800066e4:	4098                	lw	a4,0(s1)
    800066e6:	100017b7          	lui	a5,0x10001
    800066ea:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    800066ee:	40d8                	lw	a4,4(s1)
    800066f0:	100017b7          	lui	a5,0x10001
    800066f4:	08e7a223          	sw	a4,132(a5) # 10001084 <_entry-0x6fffef7c>
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    800066f8:	649c                	ld	a5,8(s1)
    800066fa:	0007869b          	sext.w	a3,a5
    800066fe:	10001737          	lui	a4,0x10001
    80006702:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    80006706:	9781                	srai	a5,a5,0x20
    80006708:	10001737          	lui	a4,0x10001
    8000670c:	08f72a23          	sw	a5,148(a4) # 10001094 <_entry-0x6fffef6c>
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80006710:	689c                	ld	a5,16(s1)
    80006712:	0007869b          	sext.w	a3,a5
    80006716:	10001737          	lui	a4,0x10001
    8000671a:	0ad72023          	sw	a3,160(a4) # 100010a0 <_entry-0x6fffef60>
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    8000671e:	9781                	srai	a5,a5,0x20
    80006720:	10001737          	lui	a4,0x10001
    80006724:	0af72223          	sw	a5,164(a4) # 100010a4 <_entry-0x6fffef5c>
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80006728:	10001737          	lui	a4,0x10001
    8000672c:	4785                	li	a5,1
    8000672e:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    80006730:	00f48c23          	sb	a5,24(s1)
    80006734:	00f48ca3          	sb	a5,25(s1)
    80006738:	00f48d23          	sb	a5,26(s1)
    8000673c:	00f48da3          	sb	a5,27(s1)
    80006740:	00f48e23          	sb	a5,28(s1)
    80006744:	00f48ea3          	sb	a5,29(s1)
    80006748:	00f48f23          	sb	a5,30(s1)
    8000674c:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    80006750:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    80006754:	100017b7          	lui	a5,0x10001
    80006758:	0727a823          	sw	s2,112(a5) # 10001070 <_entry-0x6fffef90>
}
    8000675c:	60e2                	ld	ra,24(sp)
    8000675e:	6442                	ld	s0,16(sp)
    80006760:	64a2                	ld	s1,8(sp)
    80006762:	6902                	ld	s2,0(sp)
    80006764:	6105                	addi	sp,sp,32
    80006766:	8082                	ret
    panic("could not find virtio disk");
    80006768:	00002517          	auipc	a0,0x2
    8000676c:	fe050513          	addi	a0,a0,-32 # 80008748 <etext+0x748>
    80006770:	870fa0ef          	jal	800007e0 <panic>
    panic("virtio disk FEATURES_OK unset");
    80006774:	00002517          	auipc	a0,0x2
    80006778:	ff450513          	addi	a0,a0,-12 # 80008768 <etext+0x768>
    8000677c:	864fa0ef          	jal	800007e0 <panic>
    panic("virtio disk should not be ready");
    80006780:	00002517          	auipc	a0,0x2
    80006784:	00850513          	addi	a0,a0,8 # 80008788 <etext+0x788>
    80006788:	858fa0ef          	jal	800007e0 <panic>
    panic("virtio disk has no queue 0");
    8000678c:	00002517          	auipc	a0,0x2
    80006790:	01c50513          	addi	a0,a0,28 # 800087a8 <etext+0x7a8>
    80006794:	84cfa0ef          	jal	800007e0 <panic>
    panic("virtio disk max queue too short");
    80006798:	00002517          	auipc	a0,0x2
    8000679c:	03050513          	addi	a0,a0,48 # 800087c8 <etext+0x7c8>
    800067a0:	840fa0ef          	jal	800007e0 <panic>
    panic("virtio disk kalloc");
    800067a4:	00002517          	auipc	a0,0x2
    800067a8:	04450513          	addi	a0,a0,68 # 800087e8 <etext+0x7e8>
    800067ac:	834fa0ef          	jal	800007e0 <panic>

00000000800067b0 <dispatch_next_request>:
  release(&disk.vdisk_lock);
}


void dispatch_next_request() {
  if (disk_queue.count == 0) return;
    800067b0:	0041e817          	auipc	a6,0x41e
    800067b4:	5a082803          	lw	a6,1440(a6) # 80424d50 <disk_queue+0x400>
    800067b8:	2e080d63          	beqz	a6,80006ab2 <dispatch_next_request+0x302>
void dispatch_next_request() {
    800067bc:	711d                	addi	sp,sp,-96
    800067be:	ec86                	sd	ra,88(sp)
    800067c0:	e8a2                	sd	s0,80(sp)
    800067c2:	e4a6                	sd	s1,72(sp)
    800067c4:	e0ca                	sd	s2,64(sp)
    800067c6:	fc4e                	sd	s3,56(sp)
    800067c8:	f852                	sd	s4,48(sp)
    800067ca:	f456                	sd	s5,40(sp)
    800067cc:	f05a                	sd	s6,32(sp)
    800067ce:	ec5e                	sd	s7,24(sp)
    800067d0:	e862                	sd	s8,16(sp)
    800067d2:	1080                	addi	s0,sp,96

  // find highest priority
  int highest_priority = 99999;
  for (int i = 0; i < disk_queue.count; i++) {
    800067d4:	0b005b63          	blez	a6,8000688a <dispatch_next_request+0xda>
    800067d8:	0041e597          	auipc	a1,0x41e
    800067dc:	17858593          	addi	a1,a1,376 # 80424950 <disk_queue>
    800067e0:	00381513          	slli	a0,a6,0x3
    800067e4:	952e                	add	a0,a0,a1
    800067e6:	87ae                	mv	a5,a1
  int highest_priority = 99999;
    800067e8:	66e1                	lui	a3,0x18
    800067ea:	69f68693          	addi	a3,a3,1695 # 1869f <_entry-0x7ffe7961>
    struct proc *p = disk_queue.reqs[i]->p;
    int priority = p ? p->current_level : 0; // Kernel I/O gets top priority (0)
    800067ee:	4881                	li	a7,0
    800067f0:	a031                	j	800067fc <dispatch_next_request+0x4c>
    if (priority < highest_priority) highest_priority = priority;
    800067f2:	0006069b          	sext.w	a3,a2
  for (int i = 0; i < disk_queue.count; i++) {
    800067f6:	07a1                	addi	a5,a5,8
    800067f8:	00a78c63          	beq	a5,a0,80006810 <dispatch_next_request+0x60>
    struct proc *p = disk_queue.reqs[i]->p;
    800067fc:	6398                	ld	a4,0(a5)
    800067fe:	6b10                	ld	a2,16(a4)
    int priority = p ? p->current_level : 0; // Kernel I/O gets top priority (0)
    80006800:	8746                	mv	a4,a7
    80006802:	c211                	beqz	a2,80006806 <dispatch_next_request+0x56>
    80006804:	5e18                	lw	a4,56(a2)
    if (priority < highest_priority) highest_priority = priority;
    80006806:	863a                	mv	a2,a4
    80006808:	fee6d5e3          	bge	a3,a4,800067f2 <dispatch_next_request+0x42>
    8000680c:	8636                	mv	a2,a3
    8000680e:	b7d5                	j	800067f2 <dispatch_next_request+0x42>
  }

  //Select Request based on Policy among Highest Priority
  int selected_idx = 0;
  
  if (disk_sched_policy == 0) { // FCFS
    80006810:	00002517          	auipc	a0,0x2
    80006814:	1e452503          	lw	a0,484(a0) # 800089f4 <disk_sched_policy>
    80006818:	1c051c63          	bnez	a0,800069f0 <dispatch_next_request+0x240>
    for (int i = 0; i < disk_queue.count; i++) {
    8000681c:	862a                	mv	a2,a0
    8000681e:	a039                	j	8000682c <dispatch_next_request+0x7c>
      int priority = disk_queue.reqs[i]->p ? disk_queue.reqs[i]->p->current_level : 0;
      if (priority == highest_priority) {
    80006820:	1cf68c63          	beq	a3,a5,800069f8 <dispatch_next_request+0x248>
    for (int i = 0; i < disk_queue.count; i++) {
    80006824:	2605                	addiw	a2,a2,1 # 1001 <_entry-0x7fffefff>
    80006826:	05a1                	addi	a1,a1,8
    80006828:	00c80863          	beq	a6,a2,80006838 <dispatch_next_request+0x88>
      int priority = disk_queue.reqs[i]->p ? disk_queue.reqs[i]->p->current_level : 0;
    8000682c:	619c                	ld	a5,0(a1)
    8000682e:	6b98                	ld	a4,16(a5)
    80006830:	87aa                	mv	a5,a0
    80006832:	d77d                	beqz	a4,80006820 <dispatch_next_request+0x70>
    80006834:	5f1c                	lw	a5,56(a4)
    80006836:	b7ed                	j	80006820 <dispatch_next_request+0x70>
  int selected_idx = 0;
    80006838:	862a                	mv	a2,a0
    8000683a:	aa7d                	j	800069f8 <dispatch_next_request+0x248>
    uint min_dist = 0xFFFFFFFF;
    for (int i = 0; i < disk_queue.count; i++) {
      int priority = disk_queue.reqs[i]->p ? disk_queue.reqs[i]->p->current_level : 0;
      if (priority == highest_priority) {
        uint block = disk_queue.reqs[i]->blockno;
        uint dist = block > current_head_pos ? block - current_head_pos : current_head_pos - block;
    8000683c:	00002e17          	auipc	t3,0x2
    80006840:	1b4e2e03          	lw	t3,436(t3) # 800089f0 <current_head_pos>
    80006844:	0041e717          	auipc	a4,0x41e
    80006848:	10c70713          	addi	a4,a4,268 # 80424950 <disk_queue>
    for (int i = 0; i < disk_queue.count; i++) {
    8000684c:	4781                	li	a5,0
    uint min_dist = 0xFFFFFFFF;
    8000684e:	5efd                	li	t4,-1
  int selected_idx = 0;
    80006850:	4601                	li	a2,0
      int priority = disk_queue.reqs[i]->p ? disk_queue.reqs[i]->p->current_level : 0;
    80006852:	4301                	li	t1,0
    80006854:	a819                	j	8000686a <dispatch_next_request+0xba>
        uint dist = block > current_head_pos ? block - current_head_pos : current_head_pos - block;
    80006856:	40be05bb          	subw	a1,t3,a1
        if (dist < min_dist) {
    8000685a:	01d5f463          	bgeu	a1,t4,80006862 <dispatch_next_request+0xb2>
          min_dist = dist;
    8000685e:	8eae                	mv	t4,a1
          selected_idx = i;
    80006860:	863e                	mv	a2,a5
    for (int i = 0; i < disk_queue.count; i++) {
    80006862:	2785                	addiw	a5,a5,1
    80006864:	0721                	addi	a4,a4,8
    80006866:	18f80963          	beq	a6,a5,800069f8 <dispatch_next_request+0x248>
      int priority = disk_queue.reqs[i]->p ? disk_queue.reqs[i]->p->current_level : 0;
    8000686a:	00073883          	ld	a7,0(a4)
    8000686e:	0108b503          	ld	a0,16(a7)
    80006872:	859a                	mv	a1,t1
    80006874:	c111                	beqz	a0,80006878 <dispatch_next_request+0xc8>
    80006876:	5d0c                	lw	a1,56(a0)
      if (priority == highest_priority) {
    80006878:	feb695e3          	bne	a3,a1,80006862 <dispatch_next_request+0xb2>
        uint block = disk_queue.reqs[i]->blockno;
    8000687c:	01c8a583          	lw	a1,28(a7)
        uint dist = block > current_head_pos ? block - current_head_pos : current_head_pos - block;
    80006880:	fcbe7be3          	bgeu	t3,a1,80006856 <dispatch_next_request+0xa6>
    80006884:	41c585bb          	subw	a1,a1,t3
    80006888:	bfc9                	j	8000685a <dispatch_next_request+0xaa>
  int selected_idx = 0;
    8000688a:	4601                	li	a2,0
    8000688c:	a2b5                	j	800069f8 <dispatch_next_request+0x248>
  }

  struct buf *b = disk_queue.reqs[selected_idx];
  
  //Compute Latency
  uint dist = b->blockno > current_head_pos ? b->blockno - current_head_pos : current_head_pos - b->blockno;
    8000688e:	9f99                	subw	a5,a5,a4
    80006890:	a279                	j	80006a1e <dispatch_next_request+0x26e>
      disk.free[i] = 0;
    80006892:	00fa8733          	add	a4,s5,a5
    80006896:	00070c23          	sb	zero,24(a4)
    idx[i] = alloc_desc();
    8000689a:	c19c                	sw	a5,0(a1)
    if(idx[i] < 0){
    8000689c:	0207c563          	bltz	a5,800068c6 <dispatch_next_request+0x116>
  for(int i = 0; i < 3; i++){
    800068a0:	2905                	addiw	s2,s2,1
    800068a2:	0611                	addi	a2,a2,4
    800068a4:	05490963          	beq	s2,s4,800068f6 <dispatch_next_request+0x146>
    idx[i] = alloc_desc();
    800068a8:	85b2                	mv	a1,a2
  for(int i = 0; i < NUM; i++){
    800068aa:	0041e717          	auipc	a4,0x41e
    800068ae:	f6670713          	addi	a4,a4,-154 # 80424810 <disk>
    800068b2:	87ce                	mv	a5,s3
    if(disk.free[i]){
    800068b4:	01874683          	lbu	a3,24(a4)
    800068b8:	fee9                	bnez	a3,80006892 <dispatch_next_request+0xe2>
  for(int i = 0; i < NUM; i++){
    800068ba:	2785                	addiw	a5,a5,1
    800068bc:	0705                	addi	a4,a4,1
    800068be:	fe979be3          	bne	a5,s1,800068b4 <dispatch_next_request+0x104>
    idx[i] = alloc_desc();
    800068c2:	57fd                	li	a5,-1
    800068c4:	c19c                	sw	a5,0(a1)
      for(int j = 0; j < i; j++)
    800068c6:	01205d63          	blez	s2,800068e0 <dispatch_next_request+0x130>
        free_desc(idx[j]);
    800068ca:	fa042503          	lw	a0,-96(s0)
    800068ce:	c75ff0ef          	jal	80006542 <free_desc>
      for(int j = 0; j < i; j++)
    800068d2:	4785                	li	a5,1
    800068d4:	0127d663          	bge	a5,s2,800068e0 <dispatch_next_request+0x130>
        free_desc(idx[j]);
    800068d8:	fa442503          	lw	a0,-92(s0)
    800068dc:	c67ff0ef          	jal	80006542 <free_desc>
  // Give to hardware
  uint64 sector = b->blockno * (BSIZE / 512);
  int idx[3];
  while(1){
    if(alloc3_desc(idx) == 0) break;
    sleep(&disk.free[0], &disk.vdisk_lock);
    800068e0:	85da                	mv	a1,s6
    800068e2:	0041e517          	auipc	a0,0x41e
    800068e6:	f4650513          	addi	a0,a0,-186 # 80424828 <disk+0x18>
    800068ea:	ef5fb0ef          	jal	800027de <sleep>
  for(int i = 0; i < 3; i++){
    800068ee:	fa040613          	addi	a2,s0,-96
    800068f2:	894e                	mv	s2,s3
    800068f4:	bf55                	j	800068a8 <dispatch_next_request+0xf8>
  }

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    800068f6:	fa042503          	lw	a0,-96(s0)
    800068fa:	00451693          	slli	a3,a0,0x4
  int write = b->write_req;
    800068fe:	008ba603          	lw	a2,8(s7) # fffffffffffff008 <end+0xffffffff7fbda2b0>

  buf0->type = write ? VIRTIO_BLK_T_OUT : VIRTIO_BLK_T_IN;
    80006902:	0041e797          	auipc	a5,0x41e
    80006906:	f0e78793          	addi	a5,a5,-242 # 80424810 <disk>
    8000690a:	00a50713          	addi	a4,a0,10
    8000690e:	0712                	slli	a4,a4,0x4
    80006910:	973e                	add	a4,a4,a5
    80006912:	00c035b3          	snez	a1,a2
    80006916:	c70c                	sw	a1,8(a4)
  buf0->reserved = 0;
    80006918:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    8000691c:	01873823          	sd	s8,16(a4)

  disk.desc[idx[0]].addr = (uint64) buf0;
    80006920:	6398                	ld	a4,0(a5)
    80006922:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80006924:	0a868593          	addi	a1,a3,168
    80006928:	95be                	add	a1,a1,a5
  disk.desc[idx[0]].addr = (uint64) buf0;
    8000692a:	e30c                	sd	a1,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    8000692c:	638c                	ld	a1,0(a5)
    8000692e:	00d58833          	add	a6,a1,a3
    80006932:	4741                	li	a4,16
    80006934:	00e82423          	sw	a4,8(a6)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    80006938:	4885                	li	a7,1
    8000693a:	01181623          	sh	a7,12(a6)
  disk.desc[idx[0]].next = idx[1];
    8000693e:	fa442703          	lw	a4,-92(s0)
    80006942:	00e81723          	sh	a4,14(a6)

  disk.desc[idx[1]].addr = (uint64) b->data;
    80006946:	0712                	slli	a4,a4,0x4
    80006948:	95ba                	add	a1,a1,a4
    8000694a:	068b8813          	addi	a6,s7,104
    8000694e:	0105b023          	sd	a6,0(a1)
  disk.desc[idx[1]].len = BSIZE;
    80006952:	0007b803          	ld	a6,0(a5)
    80006956:	9742                	add	a4,a4,a6
    80006958:	40000593          	li	a1,1024
    8000695c:	c70c                	sw	a1,8(a4)
  disk.desc[idx[1]].flags = write ? 0 : VRING_DESC_F_WRITE; 
    8000695e:	00163613          	seqz	a2,a2
    80006962:	0016161b          	slliw	a2,a2,0x1
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    80006966:	00166613          	ori	a2,a2,1
    8000696a:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    8000696e:	fa842583          	lw	a1,-88(s0)
    80006972:	00b71723          	sh	a1,14(a4)

  disk.info[idx[0]].status = 0xff; 
    80006976:	00250613          	addi	a2,a0,2
    8000697a:	0612                	slli	a2,a2,0x4
    8000697c:	963e                	add	a2,a2,a5
    8000697e:	577d                	li	a4,-1
    80006980:	00e60823          	sb	a4,16(a2)
  disk.desc[idx[2]].addr = (uint64) &disk.info[idx[0]].status;
    80006984:	0592                	slli	a1,a1,0x4
    80006986:	982e                	add	a6,a6,a1
    80006988:	03068713          	addi	a4,a3,48
    8000698c:	973e                	add	a4,a4,a5
    8000698e:	00e83023          	sd	a4,0(a6)
  disk.desc[idx[2]].len = 1;
    80006992:	6398                	ld	a4,0(a5)
    80006994:	972e                	add	a4,a4,a1
    80006996:	01172423          	sw	a7,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; 
    8000699a:	4689                	li	a3,2
    8000699c:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    800069a0:	00071723          	sh	zero,14(a4)

  b->disk = 1;
    800069a4:	011ba223          	sw	a7,4(s7)
  disk.info[idx[0]].b = b;
    800069a8:	01763423          	sd	s7,8(a2)

  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    800069ac:	6794                	ld	a3,8(a5)
    800069ae:	0026d703          	lhu	a4,2(a3)
    800069b2:	8b1d                	andi	a4,a4,7
    800069b4:	0706                	slli	a4,a4,0x1
    800069b6:	96ba                	add	a3,a3,a4
    800069b8:	00a69223          	sh	a0,4(a3)
  __sync_synchronize();
    800069bc:	0ff0000f          	fence
  disk.avail->idx += 1;
    800069c0:	6798                	ld	a4,8(a5)
    800069c2:	00275783          	lhu	a5,2(a4)
    800069c6:	2785                	addiw	a5,a5,1
    800069c8:	00f71123          	sh	a5,2(a4)
  __sync_synchronize();
    800069cc:	0ff0000f          	fence
  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; 
    800069d0:	100017b7          	lui	a5,0x10001
    800069d4:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>
}
    800069d8:	60e6                	ld	ra,88(sp)
    800069da:	6446                	ld	s0,80(sp)
    800069dc:	64a6                	ld	s1,72(sp)
    800069de:	6906                	ld	s2,64(sp)
    800069e0:	79e2                	ld	s3,56(sp)
    800069e2:	7a42                	ld	s4,48(sp)
    800069e4:	7aa2                	ld	s5,40(sp)
    800069e6:	7b02                	ld	s6,32(sp)
    800069e8:	6be2                	ld	s7,24(sp)
    800069ea:	6c42                	ld	s8,16(sp)
    800069ec:	6125                	addi	sp,sp,96
    800069ee:	8082                	ret
  } else if (disk_sched_policy == 1) { // SSTF
    800069f0:	4785                	li	a5,1
  int selected_idx = 0;
    800069f2:	4601                	li	a2,0
  } else if (disk_sched_policy == 1) { // SSTF
    800069f4:	e4f504e3          	beq	a0,a5,8000683c <dispatch_next_request+0x8c>
  struct buf *b = disk_queue.reqs[selected_idx];
    800069f8:	00361713          	slli	a4,a2,0x3
    800069fc:	0041e797          	auipc	a5,0x41e
    80006a00:	e1478793          	addi	a5,a5,-492 # 80424810 <disk>
    80006a04:	97ba                	add	a5,a5,a4
    80006a06:	1407bb83          	ld	s7,320(a5)
  uint dist = b->blockno > current_head_pos ? b->blockno - current_head_pos : current_head_pos - b->blockno;
    80006a0a:	01cba703          	lw	a4,28(s7)
    80006a0e:	00002797          	auipc	a5,0x2
    80006a12:	fe27a783          	lw	a5,-30(a5) # 800089f0 <current_head_pos>
    80006a16:	e6e7fce3          	bgeu	a5,a4,8000688e <dispatch_next_request+0xde>
    80006a1a:	40f707bb          	subw	a5,a4,a5
  if (b->p) {
    80006a1e:	010bb683          	ld	a3,16(s7)
    80006a22:	ca91                	beqz	a3,80006a36 <dispatch_next_request+0x286>
    b->p->total_disk_latency += latency;
    80006a24:	5af8                	lw	a4,116(a3)
    80006a26:	2715                	addiw	a4,a4,5
    80006a28:	9fb9                	addw	a5,a5,a4
    80006a2a:	dafc                	sw	a5,116(a3)
    b->p->disk_ops++;
    80006a2c:	010bb703          	ld	a4,16(s7)
    80006a30:	5f3c                	lw	a5,120(a4)
    80006a32:	2785                	addiw	a5,a5,1
    80006a34:	df3c                	sw	a5,120(a4)
  current_head_pos = b->blockno;
    80006a36:	01cba783          	lw	a5,28(s7)
    80006a3a:	00002717          	auipc	a4,0x2
    80006a3e:	faf72b23          	sw	a5,-74(a4) # 800089f0 <current_head_pos>
  for (int i = selected_idx; i < disk_queue.count - 1; i++) {
    80006a42:	0041e717          	auipc	a4,0x41e
    80006a46:	30e72703          	lw	a4,782(a4) # 80424d50 <disk_queue+0x400>
    80006a4a:	fff7059b          	addiw	a1,a4,-1
    80006a4e:	0005879b          	sext.w	a5,a1
    80006a52:	02f65963          	bge	a2,a5,80006a84 <dispatch_next_request+0x2d4>
    80006a56:	00361693          	slli	a3,a2,0x3
    80006a5a:	0041e797          	auipc	a5,0x41e
    80006a5e:	ef678793          	addi	a5,a5,-266 # 80424950 <disk_queue>
    80006a62:	97b6                	add	a5,a5,a3
    80006a64:	3779                	addiw	a4,a4,-2
    80006a66:	9f11                	subw	a4,a4,a2
    80006a68:	1702                	slli	a4,a4,0x20
    80006a6a:	9301                	srli	a4,a4,0x20
    80006a6c:	9732                	add	a4,a4,a2
    80006a6e:	070e                	slli	a4,a4,0x3
    80006a70:	0041e697          	auipc	a3,0x41e
    80006a74:	ee868693          	addi	a3,a3,-280 # 80424958 <disk_queue+0x8>
    80006a78:	9736                	add	a4,a4,a3
    disk_queue.reqs[i] = disk_queue.reqs[i + 1];
    80006a7a:	6794                	ld	a3,8(a5)
    80006a7c:	e394                	sd	a3,0(a5)
  for (int i = selected_idx; i < disk_queue.count - 1; i++) {
    80006a7e:	07a1                	addi	a5,a5,8
    80006a80:	fee79de3          	bne	a5,a4,80006a7a <dispatch_next_request+0x2ca>
  disk_queue.count--;
    80006a84:	0041e797          	auipc	a5,0x41e
    80006a88:	2cb7a623          	sw	a1,716(a5) # 80424d50 <disk_queue+0x400>
  uint64 sector = b->blockno * (BSIZE / 512);
    80006a8c:	01cbac03          	lw	s8,28(s7)
    80006a90:	001c1c1b          	slliw	s8,s8,0x1
    80006a94:	1c02                	slli	s8,s8,0x20
    80006a96:	020c5c13          	srli	s8,s8,0x20
  for(int i = 0; i < 3; i++){
    80006a9a:	4981                	li	s3,0
  for(int i = 0; i < NUM; i++){
    80006a9c:	44a1                	li	s1,8
      disk.free[i] = 0;
    80006a9e:	0041ea97          	auipc	s5,0x41e
    80006aa2:	d72a8a93          	addi	s5,s5,-654 # 80424810 <disk>
  for(int i = 0; i < 3; i++){
    80006aa6:	4a0d                	li	s4,3
    sleep(&disk.free[0], &disk.vdisk_lock);
    80006aa8:	0041eb17          	auipc	s6,0x41e
    80006aac:	e90b0b13          	addi	s6,s6,-368 # 80424938 <disk+0x128>
    80006ab0:	bd3d                	j	800068ee <dispatch_next_request+0x13e>
    80006ab2:	8082                	ret

0000000080006ab4 <virtio_disk_rw>:
void virtio_disk_rw(struct buf *b, int write) {
    80006ab4:	7179                	addi	sp,sp,-48
    80006ab6:	f406                	sd	ra,40(sp)
    80006ab8:	f022                	sd	s0,32(sp)
    80006aba:	ec26                	sd	s1,24(sp)
    80006abc:	e84a                	sd	s2,16(sp)
    80006abe:	1800                	addi	s0,sp,48
    80006ac0:	84aa                	mv	s1,a0
    80006ac2:	892e                	mv	s2,a1
  if(!holdingsleep(&b->lock)) panic("virtio_disk_rw");
    80006ac4:	02050513          	addi	a0,a0,32
    80006ac8:	cf8fe0ef          	jal	80004fc0 <holdingsleep>
    80006acc:	c551                	beqz	a0,80006b58 <virtio_disk_rw+0xa4>
  b->p = myproc(); 
    80006ace:	d50fb0ef          	jal	8000201e <myproc>
    80006ad2:	e888                	sd	a0,16(s1)
  b->write_req = write;
    80006ad4:	0124a423          	sw	s2,8(s1)
  if (b->p) {
    80006ad8:	c511                	beqz	a0,80006ae4 <virtio_disk_rw+0x30>
      if (write) b->p->disk_writes++;
    80006ada:	08090663          	beqz	s2,80006b66 <virtio_disk_rw+0xb2>
    80006ade:	593c                	lw	a5,112(a0)
    80006ae0:	2785                	addiw	a5,a5,1
    80006ae2:	d93c                	sw	a5,112(a0)
  acquire(&disk.vdisk_lock);
    80006ae4:	0041e517          	auipc	a0,0x41e
    80006ae8:	e5450513          	addi	a0,a0,-428 # 80424938 <disk+0x128>
    80006aec:	e18fa0ef          	jal	80001104 <acquire>
  if (disk_queue.count >= MAX_REQS) panic("virtio queue full");
    80006af0:	0041e797          	auipc	a5,0x41e
    80006af4:	2607a783          	lw	a5,608(a5) # 80424d50 <disk_queue+0x400>
    80006af8:	07f00713          	li	a4,127
    80006afc:	06f74963          	blt	a4,a5,80006b6e <virtio_disk_rw+0xba>
  disk_queue.reqs[disk_queue.count++] = b;
    80006b00:	0041e717          	auipc	a4,0x41e
    80006b04:	d1070713          	addi	a4,a4,-752 # 80424810 <disk>
    80006b08:	0017869b          	addiw	a3,a5,1
    80006b0c:	54d72023          	sw	a3,1344(a4)
    80006b10:	078e                	slli	a5,a5,0x3
    80006b12:	97ba                	add	a5,a5,a4
    80006b14:	1497b023          	sd	s1,320(a5)
  b->disk = 1;
    80006b18:	4785                	li	a5,1
    80006b1a:	c0dc                	sw	a5,4(s1)
  if (disk_queue.count == 1){
    80006b1c:	54072703          	lw	a4,1344(a4)
    80006b20:	04f70e63          	beq	a4,a5,80006b7c <virtio_disk_rw+0xc8>
    80006b24:	e44e                	sd	s3,8(sp)
    sleep(b, &disk.vdisk_lock);
    80006b26:	0041e997          	auipc	s3,0x41e
    80006b2a:	e1298993          	addi	s3,s3,-494 # 80424938 <disk+0x128>
  while(b->disk == 1) {
    80006b2e:	4905                	li	s2,1
    sleep(b, &disk.vdisk_lock);
    80006b30:	85ce                	mv	a1,s3
    80006b32:	8526                	mv	a0,s1
    80006b34:	cabfb0ef          	jal	800027de <sleep>
  while(b->disk == 1) {
    80006b38:	40dc                	lw	a5,4(s1)
    80006b3a:	ff278be3          	beq	a5,s2,80006b30 <virtio_disk_rw+0x7c>
    80006b3e:	69a2                	ld	s3,8(sp)
  release(&disk.vdisk_lock);
    80006b40:	0041e517          	auipc	a0,0x41e
    80006b44:	df850513          	addi	a0,a0,-520 # 80424938 <disk+0x128>
    80006b48:	e54fa0ef          	jal	8000119c <release>
}
    80006b4c:	70a2                	ld	ra,40(sp)
    80006b4e:	7402                	ld	s0,32(sp)
    80006b50:	64e2                	ld	s1,24(sp)
    80006b52:	6942                	ld	s2,16(sp)
    80006b54:	6145                	addi	sp,sp,48
    80006b56:	8082                	ret
    80006b58:	e44e                	sd	s3,8(sp)
  if(!holdingsleep(&b->lock)) panic("virtio_disk_rw");
    80006b5a:	00002517          	auipc	a0,0x2
    80006b5e:	ca650513          	addi	a0,a0,-858 # 80008800 <etext+0x800>
    80006b62:	c7ff90ef          	jal	800007e0 <panic>
      else b->p->disk_reads++;
    80006b66:	557c                	lw	a5,108(a0)
    80006b68:	2785                	addiw	a5,a5,1
    80006b6a:	d57c                	sw	a5,108(a0)
    80006b6c:	bfa5                	j	80006ae4 <virtio_disk_rw+0x30>
    80006b6e:	e44e                	sd	s3,8(sp)
  if (disk_queue.count >= MAX_REQS) panic("virtio queue full");
    80006b70:	00002517          	auipc	a0,0x2
    80006b74:	ca050513          	addi	a0,a0,-864 # 80008810 <etext+0x810>
    80006b78:	c69f90ef          	jal	800007e0 <panic>
    dispatch_next_request();
    80006b7c:	c35ff0ef          	jal	800067b0 <dispatch_next_request>
  while(b->disk == 1) {
    80006b80:	40d8                	lw	a4,4(s1)
    80006b82:	4785                	li	a5,1
    80006b84:	faf71ee3          	bne	a4,a5,80006b40 <virtio_disk_rw+0x8c>
    80006b88:	bf71                	j	80006b24 <virtio_disk_rw+0x70>

0000000080006b8a <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80006b8a:	7179                	addi	sp,sp,-48
    80006b8c:	f406                	sd	ra,40(sp)
    80006b8e:	f022                	sd	s0,32(sp)
    80006b90:	ec26                	sd	s1,24(sp)
    80006b92:	1800                	addi	s0,sp,48
  acquire(&disk.vdisk_lock);
    80006b94:	0041e497          	auipc	s1,0x41e
    80006b98:	c7c48493          	addi	s1,s1,-900 # 80424810 <disk>
    80006b9c:	0041e517          	auipc	a0,0x41e
    80006ba0:	d9c50513          	addi	a0,a0,-612 # 80424938 <disk+0x128>
    80006ba4:	d60fa0ef          	jal	80001104 <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80006ba8:	100017b7          	lui	a5,0x10001
    80006bac:	53b8                	lw	a4,96(a5)
    80006bae:	8b0d                	andi	a4,a4,3
    80006bb0:	100017b7          	lui	a5,0x10001
    80006bb4:	d3f8                	sw	a4,100(a5)

  __sync_synchronize();
    80006bb6:	0ff0000f          	fence

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while(disk.used_idx != disk.used->idx){
    80006bba:	689c                	ld	a5,16(s1)
    80006bbc:	0204d703          	lhu	a4,32(s1)
    80006bc0:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    80006bc4:	08f70363          	beq	a4,a5,80006c4a <virtio_disk_intr+0xc0>
    80006bc8:	e84a                	sd	s2,16(sp)
    80006bca:	e44e                	sd	s3,8(sp)
    80006bcc:	e052                	sd	s4,0(sp)
    __sync_synchronize();
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80006bce:	89a6                	mv	s3,s1
    __sync_synchronize();
    80006bd0:	0ff0000f          	fence
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80006bd4:	0109b703          	ld	a4,16(s3)
    80006bd8:	0209d783          	lhu	a5,32(s3)
    80006bdc:	8b9d                	andi	a5,a5,7
    80006bde:	078e                	slli	a5,a5,0x3
    80006be0:	97ba                	add	a5,a5,a4
    80006be2:	0047a903          	lw	s2,4(a5)

    if(disk.info[id].status != 0)
    80006be6:	00290793          	addi	a5,s2,2
    80006bea:	0792                	slli	a5,a5,0x4
    80006bec:	97ce                	add	a5,a5,s3
    80006bee:	0107c783          	lbu	a5,16(a5)
    80006bf2:	ebad                	bnez	a5,80006c64 <virtio_disk_intr+0xda>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    80006bf4:	00290793          	addi	a5,s2,2
    80006bf8:	0792                	slli	a5,a5,0x4
    80006bfa:	97ce                	add	a5,a5,s3
    80006bfc:	0087ba03          	ld	s4,8(a5)
    b->disk = 0;   // disk is done with buf
    80006c00:	000a2223          	sw	zero,4(s4)
    disk.info[id].b = 0;
    80006c04:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80006c08:	00491713          	slli	a4,s2,0x4
    80006c0c:	0009b783          	ld	a5,0(s3)
    80006c10:	97ba                	add	a5,a5,a4
    80006c12:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    80006c16:	854a                	mv	a0,s2
    80006c18:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    80006c1c:	927ff0ef          	jal	80006542 <free_desc>
    if(flag & VRING_DESC_F_NEXT)
    80006c20:	8885                	andi	s1,s1,1
    80006c22:	f0fd                	bnez	s1,80006c08 <virtio_disk_intr+0x7e>
    free_chain(id);
    wakeup(b);
    80006c24:	8552                	mv	a0,s4
    80006c26:	c05fb0ef          	jal	8000282a <wakeup>

    disk.used_idx += 1;
    80006c2a:	0209d783          	lhu	a5,32(s3)
    80006c2e:	2785                	addiw	a5,a5,1
    80006c30:	17c2                	slli	a5,a5,0x30
    80006c32:	93c1                	srli	a5,a5,0x30
    80006c34:	02f99023          	sh	a5,32(s3)
  while(disk.used_idx != disk.used->idx){
    80006c38:	0109b703          	ld	a4,16(s3)
    80006c3c:	00275703          	lhu	a4,2(a4)
    80006c40:	f8f718e3          	bne	a4,a5,80006bd0 <virtio_disk_intr+0x46>
    80006c44:	6942                	ld	s2,16(sp)
    80006c46:	69a2                	ld	s3,8(sp)
    80006c48:	6a02                	ld	s4,0(sp)
  }
  dispatch_next_request();  //next request
    80006c4a:	b67ff0ef          	jal	800067b0 <dispatch_next_request>
  release(&disk.vdisk_lock);
    80006c4e:	0041e517          	auipc	a0,0x41e
    80006c52:	cea50513          	addi	a0,a0,-790 # 80424938 <disk+0x128>
    80006c56:	d46fa0ef          	jal	8000119c <release>
}
    80006c5a:	70a2                	ld	ra,40(sp)
    80006c5c:	7402                	ld	s0,32(sp)
    80006c5e:	64e2                	ld	s1,24(sp)
    80006c60:	6145                	addi	sp,sp,48
    80006c62:	8082                	ret
      panic("virtio_disk_intr status");
    80006c64:	00002517          	auipc	a0,0x2
    80006c68:	bc450513          	addi	a0,a0,-1084 # 80008828 <etext+0x828>
    80006c6c:	b75f90ef          	jal	800007e0 <panic>

0000000080006c70 <disk_read>:
int raid_mode = RAID_5;
int failed_disk = -1; // -1 means no failure, 0-3 indicate which disk failed

void raid_init(void) {}

static void disk_read(int disk, uint p_block, char *data){
    80006c70:	1101                	addi	sp,sp,-32
    80006c72:	ec06                	sd	ra,24(sp)
    80006c74:	e822                	sd	s0,16(sp)
    80006c76:	e426                	sd	s1,8(sp)
    80006c78:	e04a                	sd	s2,0(sp)
    80006c7a:	1000                	addi	s0,sp,32
    80006c7c:	8932                	mv	s2,a2
    
    struct buf *b = bread(1, DISK_OFFSET(disk) + p_block);
    80006c7e:	6789                	lui	a5,0x2
    80006c80:	7107879b          	addiw	a5,a5,1808 # 2710 <_entry-0x7fffd8f0>
    80006c84:	02a787bb          	mulw	a5,a5,a0
    80006c88:	7d05859b          	addiw	a1,a1,2000
    80006c8c:	9dbd                	addw	a1,a1,a5
    80006c8e:	4505                	li	a0,1
    80006c90:	828fd0ef          	jal	80003cb8 <bread>
    80006c94:	84aa                	mv	s1,a0
    memmove(data, b->data, BSIZE);
    80006c96:	40000613          	li	a2,1024
    80006c9a:	06850593          	addi	a1,a0,104
    80006c9e:	854a                	mv	a0,s2
    80006ca0:	d94fa0ef          	jal	80001234 <memmove>
    brelse(b);
    80006ca4:	8526                	mv	a0,s1
    80006ca6:	872fd0ef          	jal	80003d18 <brelse>
}
    80006caa:	60e2                	ld	ra,24(sp)
    80006cac:	6442                	ld	s0,16(sp)
    80006cae:	64a2                	ld	s1,8(sp)
    80006cb0:	6902                	ld	s2,0(sp)
    80006cb2:	6105                	addi	sp,sp,32
    80006cb4:	8082                	ret

0000000080006cb6 <disk_write>:

static void disk_write(int disk, uint p_block, char *data) {
    80006cb6:	1101                	addi	sp,sp,-32
    80006cb8:	ec06                	sd	ra,24(sp)
    80006cba:	e822                	sd	s0,16(sp)
    80006cbc:	e426                	sd	s1,8(sp)
    80006cbe:	e04a                	sd	s2,0(sp)
    80006cc0:	1000                	addi	s0,sp,32
    80006cc2:	8932                	mv	s2,a2
    struct buf *b = bget(1, DISK_OFFSET(disk) + p_block);
    80006cc4:	6789                	lui	a5,0x2
    80006cc6:	7107879b          	addiw	a5,a5,1808 # 2710 <_entry-0x7fffd8f0>
    80006cca:	02a787bb          	mulw	a5,a5,a0
    80006cce:	7d05859b          	addiw	a1,a1,2000
    80006cd2:	9dbd                	addw	a1,a1,a5
    80006cd4:	4505                	li	a0,1
    80006cd6:	f1ffc0ef          	jal	80003bf4 <bget>
    80006cda:	84aa                	mv	s1,a0
    memmove(b->data, data, BSIZE);
    80006cdc:	40000613          	li	a2,1024
    80006ce0:	85ca                	mv	a1,s2
    80006ce2:	06850513          	addi	a0,a0,104
    80006ce6:	d4efa0ef          	jal	80001234 <memmove>
    bwrite(b);
    80006cea:	8526                	mv	a0,s1
    80006cec:	ff9fc0ef          	jal	80003ce4 <bwrite>
    brelse(b);
    80006cf0:	8526                	mv	a0,s1
    80006cf2:	826fd0ef          	jal	80003d18 <brelse>
}
    80006cf6:	60e2                	ld	ra,24(sp)
    80006cf8:	6442                	ld	s0,16(sp)
    80006cfa:	64a2                	ld	s1,8(sp)
    80006cfc:	6902                	ld	s2,0(sp)
    80006cfe:	6105                	addi	sp,sp,32
    80006d00:	8082                	ret

0000000080006d02 <raid_init>:
void raid_init(void) {}
    80006d02:	1141                	addi	sp,sp,-16
    80006d04:	e422                	sd	s0,8(sp)
    80006d06:	0800                	addi	s0,sp,16
    80006d08:	6422                	ld	s0,8(sp)
    80006d0a:	0141                	addi	sp,sp,16
    80006d0c:	8082                	ret

0000000080006d0e <raid_read>:

void raid_read(uint blockno, char *data) {
    80006d0e:	bc010113          	addi	sp,sp,-1088
    80006d12:	42113c23          	sd	ra,1080(sp)
    80006d16:	42813823          	sd	s0,1072(sp)
    80006d1a:	43213023          	sd	s2,1056(sp)
    80006d1e:	44010413          	addi	s0,sp,1088
    80006d22:	892e                	mv	s2,a1
    int disk, p_block;
    if (raid_mode == RAID_0) {
    80006d24:	00002797          	auipc	a5,0x2
    80006d28:	c987a783          	lw	a5,-872(a5) # 800089bc <raid_mode>
    80006d2c:	c7b1                	beqz	a5,80006d78 <raid_read+0x6a>
        disk = blockno % N_DISKS;
        p_block = blockno / N_DISKS;

        disk_read(disk, p_block, data);
    } else if (raid_mode == RAID_1) {
    80006d2e:	4705                	li	a4,1
    80006d30:	06e78363          	beq	a5,a4,80006d96 <raid_read+0x88>
        p_block = blockno / 2;
        if(disk== failed_disk) {
            disk = (disk + 2) % 4; // Read from mirror if primary failed
        }
        disk_read(disk, p_block, data); // Read from primary mirror
    } else if (raid_mode == RAID_5) {
    80006d34:	4715                	li	a4,5
    80006d36:	04e79763          	bne	a5,a4,80006d84 <raid_read+0x76>
    80006d3a:	41313c23          	sd	s3,1048(sp)
        uint stripe = blockno / (N_DISKS - 1);
    80006d3e:	478d                	li	a5,3
    80006d40:	02f5573b          	divuw	a4,a0,a5
    80006d44:	0007099b          	sext.w	s3,a4
        uint d_idx = blockno % (N_DISKS - 1);
    80006d48:	02f577bb          	remuw	a5,a0,a5
    80006d4c:	0007869b          	sext.w	a3,a5
        int parity_disk = stripe % N_DISKS; // rotating parity
        
        
        int target_disk = (d_idx >= parity_disk) ? d_idx + 1 : d_idx;
    80006d50:	8b0d                	andi	a4,a4,3
    80006d52:	8536                	mv	a0,a3
    80006d54:	00e6e563          	bltu	a3,a4,80006d5e <raid_read+0x50>
    80006d58:	2785                	addiw	a5,a5,1
    80006d5a:	0007851b          	sext.w	a0,a5
        p_block = stripe;

        
        if(target_disk == failed_disk) {
    80006d5e:	00002797          	auipc	a5,0x2
    80006d62:	c5a7a783          	lw	a5,-934(a5) # 800089b8 <failed_disk>
    80006d66:	04a78a63          	beq	a5,a0,80006dba <raid_read+0xac>
            }
            return; 
        }
        
        
        disk_read(target_disk, p_block, data);
    80006d6a:	864a                	mv	a2,s2
    80006d6c:	85ce                	mv	a1,s3
    80006d6e:	f03ff0ef          	jal	80006c70 <disk_read>
    80006d72:	41813983          	ld	s3,1048(sp)
    80006d76:	a039                	j	80006d84 <raid_read+0x76>
        disk_read(disk, p_block, data);
    80006d78:	862e                	mv	a2,a1
    80006d7a:	0025559b          	srliw	a1,a0,0x2
    80006d7e:	890d                	andi	a0,a0,3
    80006d80:	ef1ff0ef          	jal	80006c70 <disk_read>
    }
}
    80006d84:	43813083          	ld	ra,1080(sp)
    80006d88:	43013403          	ld	s0,1072(sp)
    80006d8c:	42013903          	ld	s2,1056(sp)
    80006d90:	44010113          	addi	sp,sp,1088
    80006d94:	8082                	ret
        disk = blockno % 2; 
    80006d96:	00157793          	andi	a5,a0,1
        p_block = blockno / 2;
    80006d9a:	0015559b          	srliw	a1,a0,0x1
        if(disk== failed_disk) {
    80006d9e:	00002717          	auipc	a4,0x2
    80006da2:	c1a72703          	lw	a4,-998(a4) # 800089b8 <failed_disk>
    80006da6:	00f70763          	beq	a4,a5,80006db4 <raid_read+0xa6>
        disk_read(disk, p_block, data); // Read from primary mirror
    80006daa:	864a                	mv	a2,s2
    80006dac:	853e                	mv	a0,a5
    80006dae:	ec3ff0ef          	jal	80006c70 <disk_read>
    80006db2:	bfc9                	j	80006d84 <raid_read+0x76>
            disk = (disk + 2) % 4; // Read from mirror if primary failed
    80006db4:	2789                	addiw	a5,a5,2
    80006db6:	8b8d                	andi	a5,a5,3
    80006db8:	bfcd                	j	80006daa <raid_read+0x9c>
    80006dba:	42913423          	sd	s1,1064(sp)
    80006dbe:	41413823          	sd	s4,1040(sp)
    80006dc2:	41513423          	sd	s5,1032(sp)
    80006dc6:	41613023          	sd	s6,1024(sp)
            memset(data, 0, BSIZE); // Start with 0 (XOR identity)
    80006dca:	40000613          	li	a2,1024
    80006dce:	4581                	li	a1,0
    80006dd0:	854a                	mv	a0,s2
    80006dd2:	c06fa0ef          	jal	800011d8 <memset>
            for(int d = 0; d < N_DISKS; d++){
    80006dd6:	4a01                	li	s4,0
                if(d == failed_disk)
    80006dd8:	00002b17          	auipc	s6,0x2
    80006ddc:	be0b0b13          	addi	s6,s6,-1056 # 800089b8 <failed_disk>
    80006de0:	fc040493          	addi	s1,s0,-64
            for(int d = 0; d < N_DISKS; d++){
    80006de4:	4a91                	li	s5,4
    80006de6:	a021                	j	80006dee <raid_read+0xe0>
    80006de8:	2a05                	addiw	s4,s4,1
    80006dea:	035a0b63          	beq	s4,s5,80006e20 <raid_read+0x112>
                if(d == failed_disk)
    80006dee:	000b2783          	lw	a5,0(s6)
    80006df2:	ff478be3          	beq	a5,s4,80006de8 <raid_read+0xda>
                disk_read(d, stripe, temp);
    80006df6:	bc040613          	addi	a2,s0,-1088
    80006dfa:	85ce                	mv	a1,s3
    80006dfc:	8552                	mv	a0,s4
    80006dfe:	e73ff0ef          	jal	80006c70 <disk_read>
                for(int i = 0; i < BSIZE; i++){
    80006e02:	874a                	mv	a4,s2
    80006e04:	bc040793          	addi	a5,s0,-1088
                    data[i] ^= temp[i]; // Accumulate XOR sum from all surviving disks
    80006e08:	00074683          	lbu	a3,0(a4)
    80006e0c:	0007c503          	lbu	a0,0(a5)
    80006e10:	8ea9                	xor	a3,a3,a0
    80006e12:	00d70023          	sb	a3,0(a4)
                for(int i = 0; i < BSIZE; i++){
    80006e16:	0705                	addi	a4,a4,1
    80006e18:	0785                	addi	a5,a5,1
    80006e1a:	fe9797e3          	bne	a5,s1,80006e08 <raid_read+0xfa>
    80006e1e:	b7e9                	j	80006de8 <raid_read+0xda>
    80006e20:	42813483          	ld	s1,1064(sp)
    80006e24:	41813983          	ld	s3,1048(sp)
    80006e28:	41013a03          	ld	s4,1040(sp)
    80006e2c:	40813a83          	ld	s5,1032(sp)
    80006e30:	40013b03          	ld	s6,1024(sp)
    80006e34:	bf81                	j	80006d84 <raid_read+0x76>

0000000080006e36 <raid_write>:

void raid_write(uint blockno, char *data) {
    80006e36:	715d                	addi	sp,sp,-80
    80006e38:	e486                	sd	ra,72(sp)
    80006e3a:	e0a2                	sd	s0,64(sp)
    80006e3c:	fc26                	sd	s1,56(sp)
    80006e3e:	f84a                	sd	s2,48(sp)
    80006e40:	f44e                	sd	s3,40(sp)
    80006e42:	f052                	sd	s4,32(sp)
    80006e44:	ec56                	sd	s5,24(sp)
    80006e46:	0880                	addi	s0,sp,80
    80006e48:	81010113          	addi	sp,sp,-2032
    80006e4c:	84ae                	mv	s1,a1
    int disk, p_block;
    if (raid_mode == RAID_0) {
    80006e4e:	00002797          	auipc	a5,0x2
    80006e52:	b6e7a783          	lw	a5,-1170(a5) # 800089bc <raid_mode>
    80006e56:	c395                	beqz	a5,80006e7a <raid_write+0x44>
        disk = blockno % N_DISKS;
        p_block = blockno / N_DISKS;
        disk_write(disk, p_block, data);
    } else if (raid_mode == RAID_1) {
    80006e58:	4705                	li	a4,1
    80006e5a:	02e78763          	beq	a5,a4,80006e88 <raid_write+0x52>
        disk = blockno % 2;
        p_block = blockno / 2;
        disk_write(disk, p_block, data);
        disk_write(disk + 2, p_block, data); // Write to mirror
    } else if (raid_mode == RAID_5) {
    80006e5e:	4715                	li	a4,5
    80006e60:	04e78463          	beq	a5,a4,80006ea8 <raid_write+0x72>
        }
        
        disk_write(disk, p_block, data);
        disk_write(parity_disk, p_block, parity);
    }
}
    80006e64:	7f010113          	addi	sp,sp,2032
    80006e68:	60a6                	ld	ra,72(sp)
    80006e6a:	6406                	ld	s0,64(sp)
    80006e6c:	74e2                	ld	s1,56(sp)
    80006e6e:	7942                	ld	s2,48(sp)
    80006e70:	79a2                	ld	s3,40(sp)
    80006e72:	7a02                	ld	s4,32(sp)
    80006e74:	6ae2                	ld	s5,24(sp)
    80006e76:	6161                	addi	sp,sp,80
    80006e78:	8082                	ret
        disk_write(disk, p_block, data);
    80006e7a:	862e                	mv	a2,a1
    80006e7c:	0025559b          	srliw	a1,a0,0x2
    80006e80:	890d                	andi	a0,a0,3
    80006e82:	e35ff0ef          	jal	80006cb6 <disk_write>
    80006e86:	bff9                	j	80006e64 <raid_write+0x2e>
        disk = blockno % 2;
    80006e88:	00157993          	andi	s3,a0,1
        p_block = blockno / 2;
    80006e8c:	0015591b          	srliw	s2,a0,0x1
        disk_write(disk, p_block, data);
    80006e90:	862e                	mv	a2,a1
    80006e92:	85ca                	mv	a1,s2
    80006e94:	854e                	mv	a0,s3
    80006e96:	e21ff0ef          	jal	80006cb6 <disk_write>
        disk_write(disk + 2, p_block, data); // Write to mirror
    80006e9a:	8626                	mv	a2,s1
    80006e9c:	85ca                	mv	a1,s2
    80006e9e:	00298513          	addi	a0,s3,2
    80006ea2:	e15ff0ef          	jal	80006cb6 <disk_write>
    80006ea6:	bf7d                	j	80006e64 <raid_write+0x2e>
        uint stripe = blockno / (N_DISKS - 1);
    80006ea8:	478d                	li	a5,3
    80006eaa:	02f5593b          	divuw	s2,a0,a5
    80006eae:	0009099b          	sext.w	s3,s2
        uint d_idx = blockno % (N_DISKS - 1);
    80006eb2:	02f5753b          	remuw	a0,a0,a5
    80006eb6:	0005071b          	sext.w	a4,a0
        int parity_disk = stripe % N_DISKS;
    80006eba:	00397793          	andi	a5,s2,3
    80006ebe:	893e                	mv	s2,a5
        disk = (d_idx >= parity_disk) ? d_idx + 1 : d_idx;
    80006ec0:	8a3a                	mv	s4,a4
    80006ec2:	00f76563          	bltu	a4,a5,80006ecc <raid_write+0x96>
    80006ec6:	2505                	addiw	a0,a0,1
    80006ec8:	00050a1b          	sext.w	s4,a0
        disk_read(disk, p_block, old_data);
    80006ecc:	7afd                	lui	s5,0xfffff
    80006ece:	7d0a8613          	addi	a2,s5,2000 # fffffffffffff7d0 <end+0xffffffff7fbdaa78>
    80006ed2:	ff040793          	addi	a5,s0,-16
    80006ed6:	963e                	add	a2,a2,a5
    80006ed8:	85ce                	mv	a1,s3
    80006eda:	8552                	mv	a0,s4
    80006edc:	d95ff0ef          	jal	80006c70 <disk_read>
        disk_read(parity_disk, p_block, parity);
    80006ee0:	bc040613          	addi	a2,s0,-1088
    80006ee4:	85ce                	mv	a1,s3
    80006ee6:	854a                	mv	a0,s2
    80006ee8:	d89ff0ef          	jal	80006c70 <disk_read>
        for(int i = 0; i < BSIZE; i++) {
    80006eec:	7d0a8693          	addi	a3,s5,2000
    80006ef0:	ff040793          	addi	a5,s0,-16
    80006ef4:	96be                	add	a3,a3,a5
    80006ef6:	bc040713          	addi	a4,s0,-1088
    80006efa:	8526                	mv	a0,s1
    80006efc:	85ba                	mv	a1,a4
            parity[i] = old_data[i] ^ parity[i] ^ data[i];
    80006efe:	0006c783          	lbu	a5,0(a3)
    80006f02:	00074603          	lbu	a2,0(a4)
    80006f06:	8fb1                	xor	a5,a5,a2
    80006f08:	00054803          	lbu	a6,0(a0)
    80006f0c:	0107c7b3          	xor	a5,a5,a6
    80006f10:	00f70023          	sb	a5,0(a4)
        for(int i = 0; i < BSIZE; i++) {
    80006f14:	0685                	addi	a3,a3,1
    80006f16:	0705                	addi	a4,a4,1
    80006f18:	0505                	addi	a0,a0,1
    80006f1a:	feb692e3          	bne	a3,a1,80006efe <raid_write+0xc8>
        disk_write(disk, p_block, data);
    80006f1e:	8626                	mv	a2,s1
    80006f20:	85ce                	mv	a1,s3
    80006f22:	8552                	mv	a0,s4
    80006f24:	d93ff0ef          	jal	80006cb6 <disk_write>
        disk_write(parity_disk, p_block, parity);
    80006f28:	bc040613          	addi	a2,s0,-1088
    80006f2c:	85ce                	mv	a1,s3
    80006f2e:	854a                	mv	a0,s2
    80006f30:	d87ff0ef          	jal	80006cb6 <disk_write>
}
    80006f34:	bf05                	j	80006e64 <raid_write+0x2e>
	...

0000000080007000 <_trampoline>:
    80007000:	14051073          	csrw	sscratch,a0
    80007004:	02000537          	lui	a0,0x2000
    80007008:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    8000700a:	0536                	slli	a0,a0,0xd
    8000700c:	02153423          	sd	ra,40(a0)
    80007010:	02253823          	sd	sp,48(a0)
    80007014:	02353c23          	sd	gp,56(a0)
    80007018:	04453023          	sd	tp,64(a0)
    8000701c:	04553423          	sd	t0,72(a0)
    80007020:	04653823          	sd	t1,80(a0)
    80007024:	04753c23          	sd	t2,88(a0)
    80007028:	f120                	sd	s0,96(a0)
    8000702a:	f524                	sd	s1,104(a0)
    8000702c:	fd2c                	sd	a1,120(a0)
    8000702e:	e150                	sd	a2,128(a0)
    80007030:	e554                	sd	a3,136(a0)
    80007032:	e958                	sd	a4,144(a0)
    80007034:	ed5c                	sd	a5,152(a0)
    80007036:	0b053023          	sd	a6,160(a0)
    8000703a:	0b153423          	sd	a7,168(a0)
    8000703e:	0b253823          	sd	s2,176(a0)
    80007042:	0b353c23          	sd	s3,184(a0)
    80007046:	0d453023          	sd	s4,192(a0)
    8000704a:	0d553423          	sd	s5,200(a0)
    8000704e:	0d653823          	sd	s6,208(a0)
    80007052:	0d753c23          	sd	s7,216(a0)
    80007056:	0f853023          	sd	s8,224(a0)
    8000705a:	0f953423          	sd	s9,232(a0)
    8000705e:	0fa53823          	sd	s10,240(a0)
    80007062:	0fb53c23          	sd	s11,248(a0)
    80007066:	11c53023          	sd	t3,256(a0)
    8000706a:	11d53423          	sd	t4,264(a0)
    8000706e:	11e53823          	sd	t5,272(a0)
    80007072:	11f53c23          	sd	t6,280(a0)
    80007076:	140022f3          	csrr	t0,sscratch
    8000707a:	06553823          	sd	t0,112(a0)
    8000707e:	00853103          	ld	sp,8(a0)
    80007082:	02053203          	ld	tp,32(a0)
    80007086:	01053283          	ld	t0,16(a0)
    8000708a:	00053303          	ld	t1,0(a0)
    8000708e:	12000073          	sfence.vma
    80007092:	18031073          	csrw	satp,t1
    80007096:	12000073          	sfence.vma
    8000709a:	9282                	jalr	t0

000000008000709c <userret>:
    8000709c:	12000073          	sfence.vma
    800070a0:	18051073          	csrw	satp,a0
    800070a4:	12000073          	sfence.vma
    800070a8:	02000537          	lui	a0,0x2000
    800070ac:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    800070ae:	0536                	slli	a0,a0,0xd
    800070b0:	02853083          	ld	ra,40(a0)
    800070b4:	03053103          	ld	sp,48(a0)
    800070b8:	03853183          	ld	gp,56(a0)
    800070bc:	04053203          	ld	tp,64(a0)
    800070c0:	04853283          	ld	t0,72(a0)
    800070c4:	05053303          	ld	t1,80(a0)
    800070c8:	05853383          	ld	t2,88(a0)
    800070cc:	7120                	ld	s0,96(a0)
    800070ce:	7524                	ld	s1,104(a0)
    800070d0:	7d2c                	ld	a1,120(a0)
    800070d2:	6150                	ld	a2,128(a0)
    800070d4:	6554                	ld	a3,136(a0)
    800070d6:	6958                	ld	a4,144(a0)
    800070d8:	6d5c                	ld	a5,152(a0)
    800070da:	0a053803          	ld	a6,160(a0)
    800070de:	0a853883          	ld	a7,168(a0)
    800070e2:	0b053903          	ld	s2,176(a0)
    800070e6:	0b853983          	ld	s3,184(a0)
    800070ea:	0c053a03          	ld	s4,192(a0)
    800070ee:	0c853a83          	ld	s5,200(a0)
    800070f2:	0d053b03          	ld	s6,208(a0)
    800070f6:	0d853b83          	ld	s7,216(a0)
    800070fa:	0e053c03          	ld	s8,224(a0)
    800070fe:	0e853c83          	ld	s9,232(a0)
    80007102:	0f053d03          	ld	s10,240(a0)
    80007106:	0f853d83          	ld	s11,248(a0)
    8000710a:	10053e03          	ld	t3,256(a0)
    8000710e:	10853e83          	ld	t4,264(a0)
    80007112:	11053f03          	ld	t5,272(a0)
    80007116:	11853f83          	ld	t6,280(a0)
    8000711a:	7928                	ld	a0,112(a0)
    8000711c:	10200073          	sret
	...
