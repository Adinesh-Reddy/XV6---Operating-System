#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

void run_cpubound(int id){

    volatile int x = 0;
    while(1){
        x+=1;
    }
    exit(0);
}

int main(void) {

    printf("MULTIPLE CPU-Bound processes...\n");
    int pids[3];

    // create 3 CPU bound children
    for(int i=0;i<3;i++){
        int pid =fork();

        if(pid<0){
            printf("fork failed\n");
            exit(1);
        }

        if(pid==0){
            run_cpubound(i+1);
        }
        pids[i] = pid;
    }

    // allow them to run for some time
    pause(200);

    struct mlfqinfo info;

    // print scheduler stats
    
    for(int i=0;i<3;i++){
        pause(10);
        if(getmlfqinfo(pids[i],&info)==0){
            printf("\nCPU-BOUND CHILD %d (PID %d) ---\n",i+1,pids[i]);

            printf("Final Level: %d (Expected:3)\n",info.level);

            printf("Ticks [L0:%d L1:%d L2:%d L3:%d]\n",
                   info.ticks[0],
                   info.ticks[1],
                   info.ticks[2],
                   info.ticks[3]);

            printf("Times Scheduled: %d\n",info.times_scheduled);
            printf("Total Syscalls: %d\n",info.total_syscalls);
        }
    }
    for(int i=0;i<3;i++){
        kill(pids[i]);
    }

    // wait for children
    for(int i=0;i<3;i++)
        wait(0);

    // for parent
    if(getmlfqinfo(getpid(),&info)==0){

            printf("\nParent\n");

            printf("Ticks [L0:%d L1:%d L2:%d L3:%d]\n",
                   info.ticks[0],
                   info.ticks[1],
                   info.ticks[2],
                   info.ticks[3]);

            printf("Times Scheduled: %d\n", info.times_scheduled);
            printf("Total Syscalls: %d\n", info.total_syscalls);
    }

    printf("\nAll CPU-bound processes finished.\n");

    exit(0);
}