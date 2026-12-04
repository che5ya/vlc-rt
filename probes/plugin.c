#include <windows.h>
typedef int (__cdecl *probe_callback)(int);
__declspec(dllexport) int __cdecl probe_call(probe_callback callback, int value)
{
    return callback(value) + 1;
}
BOOL WINAPI DllMain(HINSTANCE instance, DWORD reason, LPVOID reserved)
{
    (void)instance; (void)reason; (void)reserved;
    return TRUE;
}
