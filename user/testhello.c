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

void
hellotest(void)
{
    for(int i=0;i<100;i++){
        hello();
    }
    printf("Hello test Ok\n");

  
}

int
main(void)
{
  hellotest();
  exit(0);
}
