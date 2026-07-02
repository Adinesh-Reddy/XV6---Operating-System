#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

#define WORc 50000000   //loop to pause child

void busy(){
  int x=0;
  for(int i=0;i<WORc;i++){
    x+=i;
    x-=i;
   }
 }

int main(void){
  int child[4];
  int c=0;

  
  if(getnumchild()!= 0){
    printf("FAIL Expected 0 children initially, got %d\n", getnumchild());
  }

  // Create first child
  child[c]=fork();
  if(child[c]==0){
    busy();      // mace child pause;
    exit(0);
  }
  c++;

  if(getnumchild()!=1){
    printf("FAIL Expected 1 child, got %d\n",getnumchild());
  }

  // Create 3 more children
  for(int i=0;i<3;i++){
    child[c]=fork();
    if(child[c]==0){
      busy();    // make pause
      exit(0);
    }
    c++;
  }

  if(getnumchild()!= 4){
    printf("FAIL Expected 4 children, got %d\n",getnumchild());
  }

  // Wait for one child 
  wait(0);

  if(getnumchild()>3){
    printf("FAIL Expected 3 alive children after one exited, got %d\n",getnumchild());
  }

  // Wait for all remaining children
  while(wait(0)> 0);

  if(getnumchild()!= 0){
    printf("FAIL Expected 0 children after all exited, got %d\n", getnumchild());
  }

  printf("PASS getnumchild() tests completed\n");
  exit(0);
}
