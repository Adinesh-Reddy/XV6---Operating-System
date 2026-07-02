#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

int main(void){
  int before=getsyscount();  // initial count 

  
  getpid();        // +1
  getppid();       // +1
  getnumchild();   // +1
  getsyscount();   // +1

  int mid =getsyscount(); // +1

  if(mid-before !=5){
    printf("FAIL Count did not increase after syscalls (before=%d mid=%d)\n",before,mid); // more than 1
  }
  mid=getsyscount(); //+1

  if(mid - before !=6){
    printf("FAIL Count increased too little: diff=%d expected>=4\n", mid-before);
  }

  // using fork
  int f = fork();

  if(f <0){
    printf("FAIL fork failed\n");
    exit(1);
  }

  if(f ==0){
    // CHILD counter
    int c1 =getsyscount();

    // Child making  some syscalls
    getpid();
    getpid();
    getppid();
    getsyscount();

    int c2 =getsyscount();

    if(c2 <=c1){
      printf("FAIL child counter did not increase (c1=%d c2=%d)\n",c1,c2);
    }

    exit(0);
  }

  // PARENT
  wait(0);      // +1

  int after_wait=getsyscount();  // +1

  if(after_wait <=mid){
    printf("FAIL Parent counter did not grow after fork/wait (mid=%d now=%d)\n",mid,after_wait);
  }

 
  int pid2 =fork();
  if(pid2 ==0){
    char *argv[] ={"echo",0};
    exec("echo",argv);

    // exec failed if execution continues
    printf("FAIL exec failed\n");
    exit(1);
  }

  wait(0);   // +1

  int final_count =getsyscount();  // +1

  if(final_count <=after_wait){
    printf("FAIL Parent final count not increasing (prev=%d final=%d)\n",
           after_wait,final_count);
  }

  printf("PASS getsyscount() full tests completed\n");
  exit(0);
}
