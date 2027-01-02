---
verdict: fail
comment: "A project includes this file after its first target"
source: >-
  luainkernel/crater#17, version 2 of the head of a makefile that projects include, as luainkernel/harness#1194
  records it as case 2: short, and prose that defines variables.
---
+++ b/lua.mk
@@ -1,3 +1,9 @@
+# lunatic is luac built for the host with _KERNEL, which configures Lua as in the kernel, so it compiles bytecode for
+# the kernel's Lua. A project includes this file after its first target, once it has set LUNATIC, the path of the
+# binary, and LUNATIC_LUA and LUNATIC_LUAC, the directories of its lua and luac forks. Its own C that reads the
+# kernel's Lua compiles with LUNATIC_CFLAGS.
+
+LUNATIC_CFLAGS := -std=gnu99 -O2 -Wall -D_KERNEL -DLUA_USE_LINUX -I${LUNATIC_LUA}
 
 ${LUNATIC}: ${LUNATIC_LUAC}/*.c
 	${CC} ${LUNATIC_CFLAGS} -o $@ $^
