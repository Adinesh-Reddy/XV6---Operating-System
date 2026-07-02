struct proc; // Forward declaration

struct buf {
  int valid;   
  int disk;    
  int write_req;  // PA4: 1 if write, 0 if read
  struct proc *p; // PA4: Process issuing the request (for Priority and Stats)
  uint dev;
  uint blockno;
  struct sleeplock lock;
  uint refcnt;
  struct buf *prev; 
  struct buf *next;
  uchar data[BSIZE];
};

