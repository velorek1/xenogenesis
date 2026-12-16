"""Regression checks for the mathematics in README.md. Python 3.8+."""
from math import comb

N = 128
M = 5


def check(ok, *details):
    if not ok:
        raise AssertionError(details)


def path_counts(x, y):
    # Choose the x steps that advance horizontally, then mark d as diagonal.
    for d in range(min(x, y) + 1):
        yield comb(x + y - d, x) * comb(x, d)


def evolve():
    """Single seed at position 0, zero past, unbounded line up to time 2N-2."""
    end = 2 * (N - 1)
    centre = end + 1
    width = 2 * centre + 1
    past = [0] * width
    now = [0] * width
    now[centre] = 1
    for t in range(end + 1):
        for x in range(max(0, t - N + 1), min(N, t + 1)):
            y = t - x
            yield x, y, now[centre + x - y]
        if t == end:
            break
        future = [0] * width
        for j in range(1, width - 1):
            v = now[j - 1] ^ now[j + 1]
            rotated = ((v << 1) & ((1 << M) - 1)) | (v >> (M - 1))
            future[j] = rotated ^ past[j]
        past, now = now, future


def main():
    triples = 0
    lit = set()
    seen = set()
    for x, y, state in evolve():
        seen.add((x, y))
        odd = []
        for d, count in enumerate(path_counts(x, y)):
            triples += 1
            if count % 2:
                odd.append(d)
        check(odd == [x & y], x, y, odd)
        steps = x + y - 2 * odd[0]
        check(steps == x ^ y and steps + odd[0] == x | y, x, y)
        check(state == 1 << (steps % M), x, y, state)
        if state & 1:
            lit.add((x, y))
    stripes = {(x, x ^ z) for z in range(0, N, M) for x in range(N)}
    check(len(seen) == N * N and triples == 707264, len(seen), triples)
    check(lit == stripes and len(lit) == 3328, len(lit))
    print(f"OK: {triples:,} path counts, {len(seen):,} CA states, {len(lit):,} lit pixels")


if __name__ == "__main__":
    main()
