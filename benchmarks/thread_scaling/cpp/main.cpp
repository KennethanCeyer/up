#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <thread>
#include <vector>
static int64_t taskWork(int64_t id) {
    int64_t acc = 0;
    for (int64_t j = 0; j < 200; j++) acc += ((id * 31 + j) ^ (j * 7)) & 1023;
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
