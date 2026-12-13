#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <thread>
#include <vector>
static int64_t taskWork(int64_t id) {
    int64_t x = (id * 2654435761LL + 1013904223LL) & 2147483647LL;
    int64_t acc = 0;
    for (int64_t j = 0; j < 2000; j++) {
        x = ((x * 1103515245LL + 12345LL) ^ (x >> 13)) & 2147483647LL;
        acc += x & 1023LL;
    }
    return acc;
}
int main(int argc, char** argv) {
    int n = std::atoi(argv[1]);
    std::vector<int64_t> res(n, 0);
    std::vector<std::thread> ts;
    ts.reserve(n);
    for (int i = 0; i < n; i++) {
        ts.emplace_back([&, i]() { res[i] = taskWork(i); });
    }
    for (auto& t : ts) t.join();
    int64_t tot = 0;
    for (int64_t v : res) tot += v;
    std::cout << tot << "\n";
    return 0;
}
