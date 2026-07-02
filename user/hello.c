#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

int main(void){
  

  int r =hello();
  if(r!= 0){
     printf("FAIL hello() returned %d\n",r);
     exit(1);
   } 
  else {
    printf("PASS Basic hello() call\n");
  }

  int pid=fork();
  if(pid==0){
    int c =hello();
    if(c!=0){
    printf("FAIL Child hello() returned %d\n",c);}
    else{
      printf("PASS Child hello() call\n");}
    exit(0);
    }
  wait(0);

  int a =hello();
  int b = hello();
  if(a!=0 || b!= 0){
    printf("FAIL Consecutive calls failed\n");}
  else{
    printf("PASS Consecutive hello() calls\n");}

  printf("hello() testing completed.\n");
  exit(0);
}
