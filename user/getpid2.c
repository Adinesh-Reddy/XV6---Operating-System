#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

int main(void){

  // Basic test using different syscalls
  if(getpid()!=getpid2()){
    printf("FAIL parent PIDs not matched\n");}

  // Child test for pid matching
  int c=fork();
  if(c==0){

    if(getpid()!=getpid2()){
      printf("FAIL child PIDs not matched\n");}
    exit(0);  }

  wait(0);
  // child of child,s pid test
  int p=fork();
  if(p==0){
    int gc=fork();
    if(gc==0){

    if(getpid()!=getpid2()){
        printf("FAIL PIDs not matched\n");}

    exit(0);}

    wait(0);


    exit(0);
  }
  wait(0);
  // Multiple children test for pids 
  for(int i=0;i<5;i++){
    int f=fork();

    if(f==0){
      int x =getpid2();
      if(x<=0){
      printf("FAIL invalid PID from getpid2 (%d)\n", x);}
      exit(0);}

    }

  while(wait(0)>0); //wait to for all child to exit

  for(int i=0;i<100;i++){
    if(getpid()!=getpid2()){
      printf("FAIL repeated not matched on iteration %d\n",i);}
    }

  printf("PASS getpid2 simple tests completed\n");
  exit(0);
}
