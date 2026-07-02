#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

void run_cpu() {
    volatile int x = 0;
    // pure CPU work
    while(1){
        x += 1;
    }
    exit(0);
}

void run_interactive() {
    // many system calls
         while(1){
        getpid();
        getppid();
        int mlfq_level = getlevel();
        if(mlfq_level!=0){
            printf("Error\n");
        }
    }

    exit(0);
    
}

int main(void) {

    printf("Spawning MIXED workload processes...\n");

    int cpu_pids[3];
    int io_pids[3];

    // spawn CPU-bound processes
    for(int i=0;i<3;i++){

        int pid = fork();

        if(pid < 0){
            printf("fork failed\n");
            exit(1);
        }

        if(pid == 0){
            run_cpu();
        }

        cpu_pids[i] = pid;
    }

    // spawn interactive processes
    for(int i=0;i<3;i++){

        int pid =fork();

        if(pid < 0){
            printf("fork failed\n");
            exit(1);
        }

        if(pid == 0){
            run_interactive();
        }

        io_pids[i] =pid;
    }
    pause(200);

    

    struct mlfqinfo info;

    // observe scheduler behaviour
    for(int j=0;j<3;j++){

        printf("\nObservation %d\n", j+1);

        // CPU-bound processes
        for(int i=0;i<3;i++){

            if(getmlfqinfo(cpu_pids[i], &info) == 0){

                printf("\nCPU PROCESS %d (PID %d)\n", i+1, cpu_pids[i]);

                printf("Level: %d (Expected: 0 or 1)\n", info.level);

                printf("Ticks [L0:%d L1:%d L2:%d L3:%d]\n",
                       info.ticks[0],
                       info.ticks[1],
                       info.ticks[2],
                       info.ticks[3]);
            }
        }

        // interactive processes
        for(int i=0;i<3;i++){

            if(getmlfqinfo(io_pids[i], &info) == 0){

                printf("\nINTERACTIVE PROCESS %d (PID %d)\n", i+1, io_pids[i]);

                printf("Level: %d (Expected: 0)\n", info.level);

                printf("Ticks [L0:%d L1:%d L2:%d L3:%d]\n",
                       info.ticks[0],
                       info.ticks[1],
                       info.ticks[2],
                       info.ticks[3]);
            }
        }

        
    }

    // kill all children
    for(int i=0;i<3;i++)
        kill(cpu_pids[i]);

    for(int i=0;i<3;i++)
        kill(io_pids[i]);

    for(int i=0;i<6;i++)
        wait(0);

    printf("\nMixed workload experiment finished.\n");

    exit(0);
}