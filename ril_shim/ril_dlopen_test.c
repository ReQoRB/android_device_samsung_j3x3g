#include <dlfcn.h>
#include <stdio.h>

int main(int argc, char **argv) {
    const char *path = (argc > 1) ? argv[1] : "/system/lib/libreference-ril_sp.so";
    void *h = dlopen(path, RTLD_NOW);
    if (!h) {
        printf("[FAIL] dlopen(%s): %s\n", path, dlerror());
        return 1;
    }
    void *sym = dlsym(h, "RIL_Init");
    printf("[OK] dlopen(%s)=%p RIL_Init=%p\n", path, h, sym);
    dlclose(h);
    return sym ? 0 : 2;
}
