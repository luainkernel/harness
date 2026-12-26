---
verdict: pass
comment: "first object in lunatik.runtime"
source: >-
  luainkernel/lunatik#2885, lunatik_core.h at 7e8975d84, the same line as rewritten and merged.
---
+++ b/lunatik_core.h
@@ -1,30 +1,32 @@
 /*
 * SPDX-FileCopyrightText: (c) 2023-2026 Ring Zero Desenvolvimento de Software LTDA
 * SPDX-License-Identifier: MIT OR GPL-2.0-only
 */
 
 #ifndef lunatik_core_h
 #define lunatik_core_h
 
+#define LUNATIK_OBJECTIX	3	/* first object in lunatik.runtime(script, context, object, ...) */
+
 int lunatik_newruntime(lunatik_object_t **pruntime, lua_State *Lfrom, const char *script, lunatik_opt_t opt,
+	lunatik_object_t *percpu, int cpu, int nobjects);
 int lunatik_resume(lua_State *Lto, lua_State *Lfrom, int ixfrom, int nargs);
 int lunatik_closekillable(lunatik_object_t *object);
 
 extern const lunatik_class_t lunatik_percpu_class;
 int lunatik_percpu(lua_State *L);
 
 #ifdef MODULE
 void lunatik_resolve(void);
 #else
 #define lunatik_resolve()
 #endif
 
 static inline lunatik_opt_t lunatik_inheritopt(const lunatik_class_t *class, lunatik_opt_t opt)
 {
 	lunatik_opt_t inherited = opt | class->opt;
 	return lunatik_issingle(opt) ? inherited & ~LUNATIK_OPT_MONITOR : inherited;
 }
 
 static inline void lunatik_pushmetatable(lua_State *L, const lunatik_class_t *class, bool monitor)
 {
