#include "types.h"
#include "param.h"
#include "memlayout.h"  
#include "riscv.h"      
#include "spinlock.h"
#include "sleeplock.h"
#include "fs.h"         
#include "buf.h"
#include "proc.h"       
#include "defs.h"       
#include "raid.h"

#define N_DISKS 4
#define DISK_SIZE 10000 
#define DISK_OFFSET(d) (2000 + (d) * DISK_SIZE) 

int raid_mode = RAID_5;
int failed_disk = -1; // -1 means no failure, 0-3 indicate which disk failed

void raid_init(void) {}

static void disk_read(int disk, uint p_block, char *data){
    
    struct buf *b = bread(1, DISK_OFFSET(disk) + p_block);
    memmove(data, b->data, BSIZE);
    brelse(b);
}

static void disk_write(int disk, uint p_block, char *data) {
    struct buf *b = bget(1, DISK_OFFSET(disk) + p_block);
    memmove(b->data, data, BSIZE);
    bwrite(b);
    brelse(b);
}

void raid_read(uint blockno, char *data) {
    int disk, p_block;
    if (raid_mode == RAID_0) {
        disk = blockno % N_DISKS;
        p_block = blockno / N_DISKS;

        disk_read(disk, p_block, data);
    } else if (raid_mode == RAID_1) {
        disk = blockno % 2; 
        p_block = blockno / 2;
        if(disk== failed_disk) {
            disk = (disk + 2) % 4; // Read from mirror if primary failed
        }
        disk_read(disk, p_block, data); // Read from primary mirror
    } else if (raid_mode == RAID_5) {
        uint stripe = blockno / (N_DISKS - 1);
        uint d_idx = blockno % (N_DISKS - 1);
        int parity_disk = stripe % N_DISKS; // rotating parity
        
        
        int target_disk = (d_idx >= parity_disk) ? d_idx + 1 : d_idx;
        p_block = stripe;

        
        if(target_disk == failed_disk) {
            // RAID 5 Reconstruction missing block = XOR sum of all OTHER disks in the stripe
            char temp[BSIZE];
            memset(data, 0, BSIZE); // Start with 0 (XOR identity)

            for(int d = 0; d < N_DISKS; d++){
                if(d == failed_disk)
                    continue; // Skip the disk we are trying to reconstruct

                disk_read(d, stripe, temp);
                for(int i = 0; i < BSIZE; i++){
                    data[i] ^= temp[i]; // Accumulate XOR sum from all surviving disks
                }
            }
            return; 
        }
        
        
        disk_read(target_disk, p_block, data);
    }
}

void raid_write(uint blockno, char *data) {
    int disk, p_block;
    if (raid_mode == RAID_0) {
        disk = blockno % N_DISKS;
        p_block = blockno / N_DISKS;
        disk_write(disk, p_block, data);
    } else if (raid_mode == RAID_1) {
        disk = blockno % 2;
        p_block = blockno / 2;
        disk_write(disk, p_block, data);
        disk_write(disk + 2, p_block, data); // Write to mirror
    } else if (raid_mode == RAID_5) {
        uint stripe = blockno / (N_DISKS - 1);
        uint d_idx = blockno % (N_DISKS - 1);
        int parity_disk = stripe % N_DISKS;
        
        disk = (d_idx >= parity_disk) ? d_idx + 1 : d_idx;
        p_block = stripe;
        
        char old_data[BSIZE];
        char parity[BSIZE];
        
        disk_read(disk, p_block, old_data);
        disk_read(parity_disk, p_block, parity);
        
        // XOR parity: new_parity = old_data ^ old_parity ^ new_data
        for(int i = 0; i < BSIZE; i++) {
            parity[i] = old_data[i] ^ parity[i] ^ data[i];
        }
        
        disk_write(disk, p_block, data);
        disk_write(parity_disk, p_block, parity);
    }
}
