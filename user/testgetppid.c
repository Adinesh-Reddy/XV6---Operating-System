// Test that fork fails gracefully.
// Tiny executable so that the limit can be filling the proc table.

#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"



void
print(const char *s)
{
  write(1, s, strlen(s));
}

int
main(void)
{ int n = fork();
    if(n==0){  // child runs
        printf("Parent in child Pid: %d\n",getppid());
        int n=1000;
        for(int i=0;i<n;){
            i++;
        }
         
        exit(0);
    }
     
    printf("Parent itself Pid: %d\n",getpid());
    printf("No of child process: %d\n",getnumchild());
    wait(0);
    printf("No of child process: %d\n",getnumchild());
     
  exit(0);
}
