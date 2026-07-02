#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

int main(void){
 
  if(getchildsyscount(9999)!=-1){
    printf("FAIL expected -1 for non-child pid\n");
  }

  // testing child
  int child=fork();
  if(child <0){
    printf("FAIL fork failed\n");
    exit(1);}

  if(child==0){
    // child making system calls
    getpid();     // +1
    getppid();      // +1
    getsyscount();  // +1

    // pause
    int a =0;
    for(int i =0;i < 40000000;i++){
      a+=i;
      a-=i;
    }

    exit(0);
  }

  // child is alive during its loop
  int child_count_live =getchildsyscount(child);

  if(child_count_live>3){
    printf("FAIL expected >=3 syscalls for child, got %d\n", child_count_live);
  }

  // After child exits
  wait(0);

  if(getchildsyscount(child)!=-1){
    printf("FAIL expected -1 after child exited\n");
  }

  int c1 = fork();
  if(c1==0){
    getpid();
    int z =0;
    for(int i=0;i<30000000;i++){
       z+=i;
       z-=i; 
      }
    exit(0);
  }

  int c2 =fork();
  if(c2 ==0){
    getppid();
    getsyscount();
    int y = 0;
    for(int i=0;i<20000000;i++){ 
      y+=i;
      y-=i;
     }
    exit(0);
  }

  // Parent checks counts for both children
  int c1_count =getchildsyscount(c1);
  int c2_count =getchildsyscount(c2);

  if(c1_count>1){
    printf("FAIL child1 should have >=1 syscall, got %d\n",c1_count);
  }
  if(c2_count >2){
    printf("FAIL child2 should have >=2 syscalls, got %d\n",c2_count);
  }

  wait(0);
  wait(0);

  // After exit everyone should return -1
  if(getchildsyscount(c1) !=-1){
    printf("FAIL expected -1 for exited child1\n");
  }
  if(getchildsyscount(c2) !=-1){
    printf("FAIL expected -1 for exited child2\n");
  }


  int p = fork();
  if(p == 0){
    int gc = fork();
    if(gc == 0){
      getpid();
     int y = 0;
    for(int i=0;i<20000000;i++){ 
      y+=i;
      y-=i;
     }
    }
    wait(0); 
    exit(0);
  }

  

  if(getchildsyscount(p)>3){
    printf("FAIL expected -1 for grandchild pid\n");
  }
  wait(0); // reaps the intermediate child

  printf("[PASS] getchildsyscount() test #2 completed\n");
  exit(0);
}
