#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

int main(void){
  int parent=getpid();

  //basic test 
  if(getppid()<=0){
    printf("FAIL invalid parent PID for main process (%d)\n",getppid());
  }

  //using child
  int c=fork();
  if(c==0){
    int p=getppid();
    if(p!=parent){
      printf("FAIL child parent PID mismatch (got %d, expected %d)\n",p,parent);
    }
    exit(0);
    }
  wait(0);

// grand child test
  int c2=fork();


  if(c2==0){
    int gc=fork();
    if(gc==0){
      int p=getppid();
      
      if(p<=1){
        printf("FAIL grandchild got invalid parent PID (%d)\n",p);}
      exit(0);
    }
    wait(0);
    
    exit(0);
  }
  wait(0);

  
  for(int i=0;i<4;i++){
    int f=fork();
    if(f==0){
      if(getppid()!=parent){
      printf("FAIL multi-child parent PID mismatch\n");
      }
      exit(0);
    }
  }
  while(wait(0)>0);

  printf("PASS getppid tests completed\n");
  exit(0);
}
