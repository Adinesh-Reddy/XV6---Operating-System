// Physical memory allocator, for user processes,
// kernel stacks, page-table pages,
// and pipe buffers. Allocates whole 4096-byte pages.

#include "types.h"
#include "param.h"
#include "memlayout.h"
#include "spinlock.h"
#include "riscv.h"
#include "defs.h"
#include "raid.h"
#include "fs.h"

//PA3-start
#include "proc.h"
//PA3-end

void freerange(void *pa_start, void *pa_end);

extern char end[]; // first address after kernel.
                   // defined by kernel.ld.

struct run {
  struct run *next;
};

struct {
  struct spinlock lock;
  struct run *freelist;
} kmem;

//PA3-start
#define MAX_USER_FRAMES 64
#define MAX_SWAP_FRAMES 1024

// Global Swap Space
char swap_space[MAX_SWAP_FRAMES][PGSIZE];
int swap_in_use[MAX_SWAP_FRAMES];
struct spinlock swap_lock;

// Global Frame Table
struct frame {
  uint64 pa;
  uint64 va;
  struct proc *p;
  int in_use;
  int refbit;
};

struct frame frame_table[MAX_USER_FRAMES];
struct spinlock frame_lock;
int clock_hand = 0;
//PA3-end

void
kinit()
{
  initlock(&kmem.lock, "kmem");
  //PA3-start
  initlock(&swap_lock, "swap");
  initlock(&frame_lock, "frame");
  //PA3-end
  freerange(end, (void*)PHYSTOP);
}

void
freerange(void *pa_start, void *pa_end)
{
  char *p;
  p = (char*)PGROUNDUP((uint64)pa_start);
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    kfree(p);
}

// Free the page of physical memory pointed at by pa,
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
  struct run *r;

  if(((uint64)pa % PGSIZE) != 0 || (char*)pa < end || (uint64)pa >= PHYSTOP)
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);

  r = (struct run*)pa;

  acquire(&kmem.lock);
  r->next = kmem.freelist;
  kmem.freelist = r;
  release(&kmem.lock);

  //PA3
  
}


// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
  struct run *r;

  acquire(&kmem.lock);
  r = kmem.freelist;
  if(r)
    kmem.freelist = r->next;
  release(&kmem.lock);

  if(r)
    memset((char*)r, 5, PGSIZE); // fill with junk
  return (void*)r;
}

//PA3-start
// The Page Replacement Algorithm




/*int get_victim(){
  int victim = -1;
  int victim_current_level = -1; 

  for(int i=0;i<MAX_USER_FRAMES*2;i++){
    int slot= clock_hand;
    clock_hand = (clock_hand + 1)%MAX_USER_FRAMES;

    if(frame_table[slot].in_use && frame_table[slot].p) {

      if(frame_table[slot].p->pagetable == 0){
        continue;
      }

      pte_t *pte = walk(frame_table[slot].p->pagetable, frame_table[slot].va,0);

      if(!pte || !(*pte & PTE_V)){ 
        continue; 
      }
      
      if(PTE2PA(*pte) != frame_table[slot].pa){
        continue;
      }

      //check pte is valid and pte_a is valid
      if(*pte & PTE_A){
        frame_table[slot].refbit = 1;
        *pte &= ~PTE_A;     //update hardware pte
        sfence_vma();
      }

      
      if(frame_table[slot].refbit == 0){
        int current_level = frame_table[slot].p->current_current_level;

        if(current_level > victim_current_level) {  //check for lowel current_levels 
          victim_current_level = current_level;
          victim = slot;

          if(victim_current_level == 3)  //return if we reach 3rd current_level
            return victim;
        }
      } 
      else{
        frame_table[slot].refbit = 0;
      }
    }
   
  }

  if(victim ==-1)
    panic("get_victim: no victim found");

  return victim;
}*/

int get_victim(){
  
  int lowest_priority = -1;
  int scan_idx= 0;

  // find the lowest priority 
  for(int i = 0;i < MAX_USER_FRAMES;i++){
    struct frame *f = &frame_table[i];
    if(f->in_use==1 && f->p){
      if(f->p->current_level > lowest_priority){
        lowest_priority = f->p->current_level;
      }
    }   
  }

  if(lowest_priority ==-1)
    panic("get_victim: no valid frames");

  // use clock scan on within lower lowel
  while(scan_idx < MAX_USER_FRAMES*2){
    int idx = clock_hand;
    clock_hand = (clock_hand + 1) % MAX_USER_FRAMES;
    struct frame *f = &frame_table[idx];

    if(f->in_use==1 && f->p && f->p->pagetable){

      // dont consider above prioritys
      if(f->p->current_level!=lowest_priority){
        scan_idx++;
        continue;
      }

      pte_t *pte = walk(f->p->pagetable,f->va,0);

      if(!pte || !(*pte & PTE_V)){
        scan_idx++;
        continue;
      }

      if(PTE2PA(*pte) != f->pa){
        scan_idx++;
        continue;
      }

      
      // CLOCK: use hardware accessed bit ONLY
      if(*pte & PTE_A){
        *pte &= ~PTE_A;
        sfence_vma();
      } else {
        return idx; // victim found
      }
    }

    scan_idx++;
  }

  // no striction
  scan_idx= 0;
  while(scan_idx < MAX_USER_FRAMES * 2){

    int idx = clock_hand;
    clock_hand = (clock_hand + 1) % MAX_USER_FRAMES;
    struct frame *f = &frame_table[idx];

    if(f->in_use==1 && f->p && f->p->pagetable) {
      pte_t *pte = walk(f->p->pagetable, f->va, 0);

      if(!pte || !(*pte & PTE_V)){
        scan_idx++;
        continue;
      }


      if(PTE2PA(*pte) != f->pa){
        scan_idx++;
        continue;
      }

      if(*pte & PTE_A){
        *pte &= ~PTE_A;
        sfence_vma();
      } else {
        return idx;
      }
    }

    scan_idx++;
  }

  panic("get_victim: no victim found Error");
}


void swap_out_victim(struct proc *p,uint64 va,uint64 pa){
  int slot = -1;
  int blocks_per_page = PGSIZE / BSIZE;

  // Find a free slot in swap table 
  acquire(&swap_lock);
  for(int i = 0; i < MAX_SWAP_FRAMES; i++){
    if(swap_in_use[i] == 0){
      swap_in_use[i] = 1;
      slot= i;
      break;
    }
  }
  release(&swap_lock);

  if(slot< 0){
    panic("not found slot: swap space full");
  }

  pte_t *pte = walk(p->pagetable,va,0);

  if(pte == 0 || (*pte & PTE_V) ==0)
    panic("swap_out_victim: invalid PTE");

  // 1. Mark PTE as swapped (PTE_S) and invalid (NOT PTE_V)
  int flags = PTE_FLAGS(*pte);
  flags = (flags & ~PTE_V) | PTE_S;
  *pte = ((uint64)slot << 10) | flags;

  // drop old tlb
  sfence_vma();

  // move data to swap
  for (int i = 0; i < blocks_per_page; i++) {
    raid_write(slot * blocks_per_page + i, (char*)pa + (i * BSIZE));
  }

  p->pages_evicted++;
  p->pages_swapped_out++;
}


void restore_from_swap(struct proc *p,uint64 va,uint64 new_pa){

  int blocks_per_page = PGSIZE / BSIZE;
  pte_t *pte = walk(p->pagetable,va,0);

  if(pte == 0){
    panic("restore_from_swap: no pte found");
  }

  int idx = (*pte >> 10);  //extract swap index from hardware bit
  if(idx < 0 || idx >= MAX_SWAP_FRAMES)
    panic("restore_from_swap: invalid swap index");

  //Move data from swap_space back to RAM
  for (int i = 0; i < blocks_per_page; i++) {
    raid_read(idx * blocks_per_page + i, (char*)new_pa + (i * BSIZE));
    
  }
  
  //Mark the swap slot as free again
  acquire(&swap_lock);
//clear data in swap page
  swap_in_use[idx] = 0;
  release(&swap_lock);

  //update the page table entry
  int flags = PTE_FLAGS(*pte);
  flags = (flags & ~PTE_S) | PTE_V;
  *pte = PA2PTE(new_pa) | flags;

  p->pages_swapped_in++;
  sfence_vma();  //flush TLB
}

void* kalloc_user(uint64 va,struct proc *p){
  
  acquire(&frame_lock);
  int slot = -1;
  uint64 pa = 0;

  //Look for an not in_use slot in frame table
  for(int i = 0; i < MAX_USER_FRAMES; i++){
    if(frame_table[i].in_use == 0) {
      slot = i;
      break;
    }
  }

  //get from ram 
  if(slot != -1){
    void *mem = kalloc();
    if(mem != 0){
      pa = (uint64)mem;
    }
  }

  //if kalloc not able to find use get_victim()
  if(slot == -1 || pa == 0){
    slot = get_victim();
    struct frame *f = &frame_table[slot];

    //copy the victim data to the swap_space array
    frame_table[slot].in_use = 2; //reset ref bit before swap out
    release(&frame_lock);
    swap_out_victim(f->p,f->va,f->pa);
    acquire(&frame_lock);

    pa = f->pa;   //assign 
    if(f->p) {
      f->p->resident_pages--;
    }
  }

  //Register the new owner in the frame table
  frame_table[slot].in_use = 1;
  frame_table[slot].pa = pa;
  frame_table[slot].va = va;
  frame_table[slot].p  = p;
  frame_table[slot].refbit = 1; 

  p->resident_pages++;

  release(&frame_lock);
  return (void*)pa;
}

/*
void
kfree_user(uint64 pa){

  acquire(&frame_lock);
  for(int i = 0;i < MAX_USER_FRAMES;i++){

    if(frame_table[i].in_use==1 && frame_table[i].pa == pa){
      //Decrement the specific process resident count
      if(frame_table[i].p){

        frame_table[i].p->resident_pages--;
      }
      
      //Clear the frame table slot
      frame_table[i].pa = 0;
      frame_table[i].va = 0;
      frame_table[i].p = 0;
      frame_table[i].in_use = 0;
      break;

    }
  }
  release(&frame_lock);

  //clear data in frame and add to kernel's free list

  kfree((void*)pa);
}*/

void kfree_user(uint64 pa){
  acquire(&frame_lock);
  int disk_undergoing = 0;
  
  for(int i=0;i<MAX_USER_FRAMES;i++){
    
    if(frame_table[i].in_use == 2 && frame_table[i].pa == pa) {
      disk_undergoing = 1; 
      break;
    }
    
    if(frame_table[i].in_use == 1 && frame_table[i].pa == pa){
      frame_table[i].in_use=0;
      if(frame_table[i].p){
        frame_table[i].p->resident_pages--;
      }
      frame_table[i].p=0;
      frame_table[i].va=0;
      frame_table[i].pa=0;
     
      break;
    }
  }
  release(&frame_lock);
  
  if(!disk_undergoing){
    kfree((void*)pa);
  }
}


