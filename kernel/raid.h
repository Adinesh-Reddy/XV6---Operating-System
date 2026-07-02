#ifndef RAID_H
#define RAID_H

#include "types.h"

#define RAID_0 0
#define RAID_1 1
#define RAID_5 5

extern int raid_mode;

void raid_init(void);
void raid_read(uint blockno, char *data);
void raid_write(uint blockno, char *data);
void rebuild_raid1(int failed_disk);
void rebuild_raid5(int failed_disk);

#endif