---
verdict: pass
comment: "Include this file after the project's first target"
source: >-
  luainkernel/crater#17, version 5 of the same head, which replaced version 2: a line on each definition.
---
+++ b/lua.mk
@@ -1,3 +1,14 @@
+# Builds lunatic, the host's compiler of bytecode for the kernel's Lua: luac with _KERNEL.
+# Include this file after the project's first target.
+
+# the binary to build
+LUNATIC ?= bin/lunatic
+# the directories of the lua and luac forks
+LUNATIC_LUA ?= lua
+LUNATIC_LUAC ?= luac
+
+# also for a host program that reads lunatic's bytecode
+LUNATIC_CFLAGS := -std=gnu99 -O2 -Wall -D_KERNEL -DLUA_USE_LINUX -I${LUNATIC_LUA}
 
 ${LUNATIC}: ${LUNATIC_LUAC}/*.c
 	${CC} ${LUNATIC_CFLAGS} -o $@ $^
