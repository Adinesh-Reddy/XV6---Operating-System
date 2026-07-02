#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

void
print(const char *s)
{
  write(1, s, strlen(s));
}


int main(void){
    int n1 = getnumchild();
    printf("no of child process: %d\n",n1);
    int n2= getpid2();
    printf("process id: %d\n",n2);
    int n3= getpid();
    printf("process_id: %d\n",n3);
    int n4= getppid();
    printf("Parent process_id: %d\n",n4);
    hello();
    printf("No of sys calls: %d\n",getsyscount());


    exit(0);
}