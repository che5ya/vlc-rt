#include <windows.h>
#include <stdio.h>
#include <string.h>

typedef int (__cdecl *probe_callback)(int);
typedef int (__cdecl *probe_call_fn)(probe_callback, int);
static volatile LONG thread_value;
static int timer_received;
static int callback(int value) { return value * 2; }
static DWORD WINAPI worker(LPVOID argument)
{
    (void)argument;
    InterlockedExchange(&thread_value, 42);
    return 0;
}
static LRESULT CALLBACK window_proc(HWND window, UINT message, WPARAM wp, LPARAM lp)
{
    if (message == WM_TIMER) { timer_received = 1; return 0; }
    return DefWindowProcW(window, message, wp, lp);
}
static int failed(const char *stage)
{
    fprintf(stderr, "FAIL: %s (Win32 error %lu)\n", stage, GetLastError());
    return 1;
}
int main(void)
{
    WCHAR path[MAX_PATH];
    DWORD length = GetModuleFileNameW(NULL, path, MAX_PATH);
    if (!length || length >= MAX_PATH) return failed("module path");
    WCHAR *slash = wcsrchr(path, L'\\');
    if (!slash) return failed("module directory");
    size_t prefix = (size_t)(slash + 1 - path);
    const WCHAR dll[] = L"probe-plugin.dll";
    if (prefix + sizeof(dll) / sizeof(*dll) > MAX_PATH) return failed("DLL path length");
    memcpy(path + prefix, dll, sizeof(dll));
    HMODULE module = LoadLibraryW(path);
    if (!module) return failed("LoadLibrary probe-plugin.dll");
    probe_call_fn call = (probe_call_fn)GetProcAddress(module, "probe_call");
    if (!call || call(callback, 20) != 41) return failed("DLL callback");
    if (!FreeLibrary(module)) return failed("FreeLibrary");
    puts("PASS: DLL load, export and callback");

    HANDLE thread = CreateThread(NULL, 0, worker, NULL, 0, NULL);
    if (!thread) return failed("CreateThread");
    DWORD waited = WaitForSingleObject(thread, 5000);
    CloseHandle(thread);
    if (waited != WAIT_OBJECT_0 || thread_value != 42) return failed("thread completion");
    LARGE_INTEGER frequency, start, end;
    if (!QueryPerformanceFrequency(&frequency) || frequency.QuadPart <= 0 ||
        !QueryPerformanceCounter(&start)) return failed("performance counter");
    Sleep(20);
    if (!QueryPerformanceCounter(&end) || end.QuadPart <= start.QuadPart)
        return failed("monotonic performance counter");
    puts("PASS: thread, synchronization and timer");

    WCHAR tempdir[MAX_PATH], tempfile[MAX_PATH];
    DWORD temp_length = GetTempPathW(MAX_PATH, tempdir);
    if (!temp_length || temp_length >= MAX_PATH ||
        !GetTempFileNameW(tempdir, L"vlp", 0, tempfile)) return failed("temporary file");
    HANDLE file = CreateFileW(tempfile, GENERIC_READ | GENERIC_WRITE, 0, NULL,
                              OPEN_EXISTING, FILE_FLAG_DELETE_ON_CLOSE, NULL);
    if (file == INVALID_HANDLE_VALUE) { DeleteFileW(tempfile); return failed("file open"); }
    const char payload[] = "VLC ARM32 probe";
    char received[sizeof(payload)] = {0};
    DWORD written, read;
    BOOL ok = WriteFile(file, payload, sizeof(payload), &written, NULL) &&
              written == sizeof(payload) && SetFilePointer(file, 0, NULL, FILE_BEGIN) != INVALID_SET_FILE_POINTER &&
              ReadFile(file, received, sizeof(received), &read, NULL) &&
              read == sizeof(payload) && memcmp(payload, received, sizeof(payload)) == 0;
    CloseHandle(file);
    if (!ok) return failed("file round trip");
    puts("PASS: temporary file write/read");

    WNDCLASSW wc = {0};
    wc.lpfnWndProc = window_proc;
    wc.hInstance = GetModuleHandleW(NULL);
    wc.lpszClassName = L"VlcArm32EnvironmentProbe";
    if (!RegisterClassW(&wc)) return failed("RegisterClass");
    HWND window = CreateWindowW(wc.lpszClassName, L"ARM32 probe", WS_OVERLAPPEDWINDOW,
                                0, 0, 320, 160, NULL, NULL, wc.hInstance, NULL);
    if (!window) return failed("CreateWindow");
    if (!SetTimer(window, 1, 20, NULL)) return failed("SetTimer");
    DWORD began = GetTickCount();
    while (!timer_received && GetTickCount() - began < 5000) {
        MSG msg;
        while (PeekMessageW(&msg, NULL, 0, 0, PM_REMOVE)) {
            TranslateMessage(&msg);
            DispatchMessageW(&msg);
        }
        Sleep(5);
    }
    KillTimer(window, 1);
    DestroyWindow(window);
    UnregisterClassW(wc.lpszClassName, wc.hInstance);
    if (!timer_received) return failed("window timer callback");
    puts("PASS: hidden window and message dispatch");
    puts("Environment probe passed. This does not test VLC or video playback.");
    return 0;
}
