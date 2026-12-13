
#include <stdio.h>
#include <stdlib.h>
typedef struct Node { struct Node *l, *r; } Node;
static Node *make(int d) {
    Node *n = (Node*)malloc(sizeof(Node));
    if (d == 0) { n->l = n->r = NULL; } else { n->l = make(d-1); n->r = make(d-1); }
    return n;
}
static int check(Node *n) { return n->l ? 1 + check(n->l) + check(n->r) : 1; }
static void destroy(Node *n) { if (!n) return; destroy(n->l); destroy(n->r); free(n); }
int main(void) {
    int minD = 4, maxD = 16, stD = maxD + 1;
    Node *st = make(stD);
    printf("stretch tree of depth %d\t check: %d\n", stD, check(st));
    destroy(st);
    Node *ll = make(maxD);
    for (int d = minD; d <= maxD; d += 2) {
        int iters = 1 << (maxD - d + minD), chk = 0;
        for (int i = 0; i < iters; i++) { Node *t = make(d); chk += check(t); destroy(t); }
        printf("%d\t trees of depth %d\t check: %d\n", iters, d, chk);
    }
    printf("long lived tree of depth %d\t check: %d\n", maxD, check(ll));
    destroy(ll);
    return 0;
}
