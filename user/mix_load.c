#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

void cpu_task(){
    volatile long x = 0;
    // heavy computation (CPU bound)
    while(1){
        for(long i=0;i<500000000;i++)
            x+=i;
    }
}

void interactive_task(){
    // frequent syscalls
    while(1){
        getpid();
        getppid();
    }
}

void mixed_task(){
    volatile int x = 0;

    while(1){
        // short CPU work
        for(int i = 0; i < 200000; i++)
            x += i;

        // occasional syscall
        getpid();
    }
}

int main(){
    printf("SC-MLFQ Mixed Workload Test\n");

    int cpu, interactive, mixed;
    int pids[3];

    // CPU-bound process
    cpu = fork();
    if(cpu == 0)
        cpu_task();
    pids[0] = cpu;

    // interactive process
    interactive = fork();
    if(interactive == 0)
        interactive_task();
    pids[1] = interactive;

    // mixed process
    mixed = fork();
    if(mixed == 0)
        mixed_task();
    pids[2] = mixed;

    // allow scheduler to run
    pause(350);

    printf("\n---- Scheduler Snapshot ----\n");

    struct mlfqinfo info;

    for(int i=0;i<3;i++){

        if(getmlfqinfo(pids[i], &info) < 0){
            printf("Failed to get info for %d\n",pids[i]);
            exit(1);
        }

        if(i == 0)
            printf("\n[CPU PROCESS] PID %d\n",pids[i]);
        else if(i == 1)
            printf("\n[INTERACTIVE PROCESS] PID %d\n",pids[i]);
        else
            printf("\n[MIXED PROCESS] PID %d\n",pids[i]);

        printf("level: %d\n",info.level);

        printf("ticks: %d %d %d %d\n",
               info.ticks[0],
               info.ticks[1],
               info.ticks[2],
               info.ticks[3]);

        printf("syscalls: %d\n", info.total_syscalls);
    }

    // kill
    for(int i=0;i<3;i++)
        kill(pids[i]);

    wait(0);
    wait(0);
    wait(0);

    printf("\nTest finished.\n");

    exit(0);
}