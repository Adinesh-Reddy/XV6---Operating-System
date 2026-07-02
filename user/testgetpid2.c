// Test that fork fails gracefully.
// Tiny executable so that the limit can be filling the proc table.

#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

#define N  1000

void
print(const char *s)
{
  write(1, s, strlen(s));
}

void
getpid2test(void)
{  
    printf("%d\n",getpid());
    printf("%d\n",getpid2());
    if(getpid()==getpid2()){
        printf("test passed\n");
    }

}

int
main(void)
{ 
  getpid2test();
  exit(0);
}
