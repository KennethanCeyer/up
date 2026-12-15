// Android 4-Stack Benchmark App — Native Android NDK C++17 (-O2) + JNI + Native Views
// Implements the exact shared specification with byte-for-byte parity against `up`, Kotlin, and Flutter.

#include <jni.h>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <chrono>
#include <memory>
#include <sstream>
#include <string>
#include <vector>

struct TodoItem {
    int64_t id;
    std::string title;
    bool done;
    int priority;
};

struct BenchState {
    std::vector<TodoItem> items;
    std::string filter;
    int64_t step;
    int64_t checksum;
    std::string lastComputeSummary;

    BenchState() : filter("all"), step(0), checksum(0) {
        items.reserve(160);
        for (int i = 0; i < 50; i++) {
            items.push_back({i + 1, "Task #" + std::to_string(i + 1), (i % 3) == 0, i % 3});
        }
    }
};

static BenchState g_state;

// --- Compute Kernel 1: N-Body (500,000 steps) ---
static double benchNbody(int steps) {
    constexpr double pi = 3.141592653589793;
    constexpr double solarMass = 4.0 * pi * pi;
    constexpr double daysPerYear = 365.24;

    double x[5] = {0.0, 4.84143144246472090, 8.34336671824457987, 12.8943695621391310, 15.3796971148509165};
    double y[5] = {0.0, -1.16032004402742839, 4.12479856412430479, -15.1111514016986312, -25.9193146099879641};
    double z[5] = {0.0, -0.103622044471123109, -0.403523417114321381, -0.223307578892655734, 0.179258772950371181};
    double vx[5] = {0.0, 1.66007664274403694e-03 * daysPerYear, -2.76742510726862411e-03 * daysPerYear, 2.96460137564761618e-03 * daysPerYear, 2.68067772490389322e-03 * daysPerYear};
    double vy[5] = {0.0, 7.69901118419740425e-03 * daysPerYear, 4.99852801234917238e-03 * daysPerYear, 2.37847173959480950e-03 * daysPerYear, 1.62824170038242295e-03 * daysPerYear};
    double vz[5] = {0.0, -6.90460016972063023e-05 * daysPerYear, 2.30417297573763929e-05 * daysPerYear, -2.96589568540237556e-05 * daysPerYear, -9.51592254519715870e-05 * daysPerYear};
    double mass[5] = {solarMass, 9.54791938424326609e-04 * solarMass, 2.85885980666130812e-04 * solarMass, 4.36624404335156298e-05 * solarMass, 5.15138902046611451e-05 * solarMass};

    double px = 0.0, py = 0.0, pz = 0.0;
    for (int i = 0; i < 5; i++) {
        px += vx[i] * mass[i];
        py += vy[i] * mass[i];
        pz += vz[i] * mass[i];
    }
    vx[0] = -px / solarMass;
    vy[0] = -py / solarMass;
    vz[0] = -pz / solarMass;

    constexpr double dt = 0.01;
    for (int s = 0; s < steps; s++) {
        for (int i = 0; i < 5; i++) {
            for (int j = i + 1; j < 5; j++) {
                double dx = x[i] - x[j];
                double dy = y[i] - y[j];
                double dz = z[i] - z[j];
                double d2 = dx * dx + dy * dy + dz * dz;
                double mag = dt / (d2 * std::sqrt(d2));
                double mi = mass[i] * mag;
                double mj = mass[j] * mag;
                vx[i] -= dx * mj;
                vy[i] -= dy * mj;
                vz[i] -= dz * mj;
                vx[j] += dx * mi;
                vy[j] += dy * mi;
                vz[j] += dz * mi;
            }
        }
        for (int i = 0; i < 5; i++) {
            x[i] += dt * vx[i];
            y[i] += dt * vy[i];
            z[i] += dt * vz[i];
        }
    }

    double e = 0.0;
    for (int i = 0; i < 5; i++) {
        e += 0.5 * mass[i] * (vx[i] * vx[i] + vy[i] * vy[i] + vz[i] * vz[i]);
        for (int j = i + 1; j < 5; j++) {
            double dx = x[i] - x[j];
            double dy = y[i] - y[j];
            double dz = z[i] - z[j];
            e -= (mass[i] * mass[j]) / std::sqrt(dx * dx + dy * dy + dz * dz);
        }
    }
    return e;
}

// --- Compute Kernel 2: Binary Trees (maxDepth = 14, standard new/delete) ---
struct BNode {
    BNode* left;
    BNode* right;
    BNode(BNode* l, BNode* r) : left(l), right(r) {}
    ~BNode() { delete left; delete right; }
};

static BNode* makeBTree(int depth) {
    if (depth <= 0) return new BNode(nullptr, nullptr);
    return new BNode(makeBTree(depth - 1), makeBTree(depth - 1));
}

static int64_t checkBTree(const BNode* n) {
    if (!n) return 0;
    if (!n->left) return 1;
    return 1 + checkBTree(n->left) + checkBTree(n->right);
}

static int64_t benchBinaryTrees(int maxDepth) {
    int stretchDepth = maxDepth + 1;
    BNode* stretch = makeBTree(stretchDepth);
    int64_t totalCheck = checkBTree(stretch);
    delete stretch;

    BNode* longLived = makeBTree(maxDepth);
    for (int d = 4; d <= maxDepth; d += 2) {
        int iters = 1 << (maxDepth - d + 4);
        int64_t c = 0;
        for (int i = 0; i < iters; i++) {
            BNode* t = makeBTree(d);
            c += checkBTree(t);
            delete t;
        }
        totalCheck += c;
    }
    totalCheck += checkBTree(longLived);
    delete longLived;
    return totalCheck;
}

// --- Compute Kernel 3: TODO State + JSON Serialization (2,000 cycles) ---
static int64_t benchTodoJson(int cycles) {
    int64_t acc = 0;
    for (int c = 0; c < cycles; c++) {
        std::string s;
        s.reserve(2400);
        s.push_back('[');
        int64_t doneCnt = 0;
        for (int i = 0; i < 50; i++) {
            if (i > 0) s.push_back(',');
            bool isDone = ((i + c) % 3) == 0;
            if (isDone) doneCnt++;
            s.append("{\"id\":");
            s.append(std::to_string(i + 1));
            s.append(",\"title\":\"Task #");
            s.append(std::to_string(i + 1));
            s.append("\",\"done\":");
            s.append(isDone ? "true" : "false");
            s.push_back('}');
        }
        s.push_back(']');
        acc = (acc * 31 + static_cast<int64_t>(s.size()) + doneCnt) & 2147483647LL;
    }
    return acc;
}

static std::string jsonEscape(const std::string& s) {
    std::string out;
    out.reserve(s.size() + 4);
    for (char ch : s) {
        if (ch == '"') out.append("\\\"");
        else if (ch == '\\') out.append("\\\\");
        else out.push_back(ch);
    }
    return out;
}

static std::string renderUiJson(const BenchState& st) {
    int64_t total = static_cast<int64_t>(st.items.size());
    int64_t doneCnt = 0;
    for (const auto& it : st.items) if (it.done) doneCnt++;
    int64_t activeCnt = total - doneCnt;
    int64_t pct = total > 0 ? (doneCnt * 100) / total : 0;

    std::string j;
    j.reserve(total * 180 + 1024);
    j.append("{\"kind\":\"scaffold\",\"text\":\"Native C++ Bench TODO\",\"props\":{\"dark\":\"false\"},\"children\":[");
    j.append("{\"kind\":\"column\",\"props\":{\"gap\":\"12\",\"padding\":\"16\",\"align\":\"stretch\"},\"children\":[");
    // Summary card
    j.append("{\"kind\":\"card\",\"props\":{\"padding\":\"14\",\"gap\":\"8\",\"radius\":\"10\"},\"children\":[");
    j.append("{\"kind\":\"text\",\"text\":\"Total: " + std::to_string(total) + " | Active: " + std::to_string(activeCnt) + " | Done: " + std::to_string(doneCnt) + "\",\"props\":{\"size\":\"16\",\"color\":\"primary\",\"align\":\"left\",\"bold\":\"true\"}},");
    j.append("{\"kind\":\"progress\",\"props\":{\"value\":\"" + std::to_string(pct) + "\",\"max\":\"100\"}}");
    if (!st.lastComputeSummary.empty()) {
        j.append(",{\"kind\":\"text\",\"text\":\"" + jsonEscape(st.lastComputeSummary) + "\",\"props\":{\"size\":\"12\",\"color\":\"secondary\",\"align\":\"left\"}}");
    }
    j.append("]},");
    // Filter row
    j.append("{\"kind\":\"row\",\"props\":{\"gap\":\"8\",\"align\":\"center\",\"mainAlign\":\"start\"},\"children\":[");
    j.append("{\"kind\":\"chip\",\"text\":\"All\",\"props\":{\"selected\":\"" + std::string(st.filter == "all" ? "true" : "false") + "\",\"onClick\":\"filter:all\"}},");
    j.append("{\"kind\":\"chip\",\"text\":\"Active\",\"props\":{\"selected\":\"" + std::string(st.filter == "active" ? "true" : "false") + "\",\"onClick\":\"filter:active\"}},");
    j.append("{\"kind\":\"chip\",\"text\":\"Done\",\"props\":{\"selected\":\"" + std::string(st.filter == "done" ? "true" : "false") + "\",\"onClick\":\"filter:done\"}}");
    j.append("]},");
    // Scroll list
    j.append("{\"kind\":\"scroll\",\"children\":[{\"kind\":\"column\",\"props\":{\"gap\":\"6\",\"align\":\"stretch\"},\"children\":[");
    bool first = true;
    for (const auto& item : st.items) {
        bool show = (st.filter == "all") ? true : (st.filter == "active" ? !item.done : item.done);
        if (!show) continue;
        if (!first) j.push_back(',');
        first = false;
        const char* pLbl = item.priority == 0 ? "Low" : (item.priority == 1 ? "Med" : "High");
        j.append("{\"kind\":\"row\",\"props\":{\"gap\":\"8\",\"padding\":\"8\",\"align\":\"center\",\"mainAlign\":\"start\"},\"children\":[");
        j.append("{\"kind\":\"checkbox\",\"id\":\"cb_" + std::to_string(item.id) + "\",\"text\":\"" + jsonEscape(item.title) + "\",\"props\":{\"checked\":\"" + std::string(item.done ? "true" : "false") + "\",\"onToggle\":\"toggle:" + std::to_string(item.id) + "\"}},");
        j.append("{\"kind\":\"badge\",\"text\":\"" + std::string(pLbl) + "\",\"props\":{\"variant\":\"subtle\"}}");
        j.append("]}");
    }
    j.append("]}]}]}]}");
    return j;
}

static void runUiStep(BenchState& st) {
    int64_t k = st.step;
    int64_t newId = 51 + k;
    st.items.push_back({newId, "Bench Task #" + std::to_string(newId), false, static_cast<int>(k % 3)});
    int64_t n = static_cast<int64_t>(st.items.size());
    int64_t tIdx = (k * 7) % n;
    st.items[tIdx].done = !st.items[tIdx].done;
    int fmod = static_cast<int>(k % 3);
    st.filter = fmod == 0 ? "all" : (fmod == 1 ? "active" : "done");
    int64_t doneCnt = 0;
    int64_t visCnt = 0;
    for (const auto& it : st.items) {
        if (it.done) doneCnt++;
        bool show = (st.filter == "all") ? true : (st.filter == "active" ? !it.done : it.done);
        if (show) visCnt++;
    }
    int64_t activeCnt = n - doneCnt;
    st.checksum = (st.checksum * 31 + n * 7 + activeCnt * 13 + doneCnt * 17 + visCnt * 23) & 2147483647LL;
    st.step++;
}

extern "C" {

JNIEXPORT jstring JNICALL
Java_dev_uplang_android_UpBridge_nativeInit(JNIEnv* env, jclass) {
    g_state = BenchState();
    std::string j = renderUiJson(g_state);
    return env->NewStringUTF(j.c_str());
}

JNIEXPORT jstring JNICALL
Java_dev_uplang_android_UpBridge_nativeRender(JNIEnv* env, jclass) {
    std::string j = renderUiJson(g_state);
    return env->NewStringUTF(j.c_str());
}

JNIEXPORT jstring JNICALL
Java_dev_uplang_android_UpBridge_nativeDispatch(JNIEnv* env, jclass, jstring jAction, jstring jPayload) {
    const char* aPtr = env->GetStringUTFChars(jAction, nullptr);
    std::string action = aPtr ? aPtr : "";
    if (aPtr) env->ReleaseStringUTFChars(jAction, aPtr);

    if (action == "bench_reset") {
        g_state = BenchState();
        std::string j = renderUiJson(g_state);
        return env->NewStringUTF(j.c_str());
    }
    if (action == "bench_ui_step") {
        runUiStep(g_state);
        std::string j = renderUiJson(g_state);
        return env->NewStringUTF(j.c_str());
    }
    if (action == "bench_ui_checksum") {
        std::string s = std::to_string(g_state.checksum);
        return env->NewStringUTF(s.c_str());
    }
    if (action == "bench_compute") {
        auto t0 = std::chrono::steady_clock::now();
        double nb = benchNbody(500000);
        auto t1 = std::chrono::steady_clock::now();
        int64_t bt = benchBinaryTrees(14);
        auto t2 = std::chrono::steady_clock::now();
        int64_t tj = benchTodoJson(2000);
        auto t3 = std::chrono::steady_clock::now();
        double nbMs = std::chrono::duration<double, std::milli>(t1 - t0).count();
        double btMs = std::chrono::duration<double, std::milli>(t2 - t1).count();
        double tjMs = std::chrono::duration<double, std::milli>(t3 - t2).count();
        double totMs = std::chrono::duration<double, std::milli>(t3 - t0).count();
        char buf[512];
        std::snprintf(buf, sizeof(buf),
            "BENCH_COMPUTE|nbody_ms=%.2f|trees_ms=%.2f|json_ms=%.2f|total_ms=%.2f|energy=%.9f|trees_chk=%lld|json_chk=%lld",
            nbMs, btMs, tjMs, totMs, nb, static_cast<long long>(bt), static_cast<long long>(tj));
        g_state.lastComputeSummary = buf;
        return env->NewStringUTF(buf);
    }
    if (action.rfind("filter:", 0) == 0) {
        g_state.filter = action.substr(7);
    } else if (action.rfind("toggle:", 0) == 0) {
        int64_t tid = std::stoll(action.substr(7));
        for (auto& it : g_state.items) {
            if (it.id == tid) { it.done = !it.done; break; }
        }
    }
    std::string j = renderUiJson(g_state);
    return env->NewStringUTF(j.c_str());
}

JNIEXPORT jlong JNICALL
Java_dev_uplang_android_UpBridge_nativeMemLive(JNIEnv*, jclass) {
    return 0;
}

} // extern "C"
