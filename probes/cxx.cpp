#include <cstdio>
struct First { virtual ~First() = default; virtual int first() { return 1; } };
struct Second { virtual ~Second() = default; virtual int value(int n) = 0; };
struct Derived final : First, Second {
    int member = 35;
    int value(int n) override { return member + n; }
};
__attribute__((noinline)) int dispatch(Second *object) { return object->value(7); }
__attribute__((noinline)) void raise_error() { throw 42; }
int main()
{
    Derived object;
    if (dispatch(&object) != 42) return 1;
    bool caught = false;
    try { raise_error(); }
    catch (const char *) { return 2; }
    catch (int value) { caught = value == 42; }
    if (!caught) return 3;
    std::puts("PASS: virtual thunk and C++ exception (MinGW ABI only)");
    return 0;
}
