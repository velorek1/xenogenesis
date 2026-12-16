"""Regression checks for the mathematics in README.md. Python 3.8+."""
from math import comb

N = 128
LENGTHS = range(1, 14)


def check(ok, *details):
    if not ok:
        raise AssertionError(details)


def path_counts(x, y):
    # Choose the x steps that advance horizontally, then mark d as diagonal.
    for d in range(min(x, y) + 1):
        yield comb(x + y - d, x) * comb(x, d)


def evolve(m):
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
            rotated = ((v << 1) & ((1 << m) - 1)) | (v >> (m - 1))
            future[j] = rotated ^ past[j]
        past, now = now, future


def check_paths():
    steps = {}
    triples = face = 0
    for x in range(N):
        for y in range(N):
            odd = []
            for d, count in enumerate(path_counts(x, y)):
                triples += 1
                if count % 2:
                    odd.append(d)
            check(odd == [x & y], x, y, odd)
            z = x ^ y
            steps[x, y] = x + y - 2 * odd[0]
            check(steps[x, y] == z and z + odd[0] == (x | y), x, y)
            on_face = (x & y) == 0
            check(on_face == (z == x + y), "face", x, y)
            face += on_face
    check(triples == 707264 and len(steps) == 4**7, triples, len(steps))
    check(face == 3**7, face)
    print(f"OK: {triples:,} path counts, {len(steps):,} points, {face:,} face points")
    return steps


def check_register(m, steps):
    lit = set()
    seen = set()
    for x, y, state in evolve(m):
        check((x, y) not in seen, "duplicate", m, x, y)
        seen.add((x, y))
        expected = 1 << (steps[x, y] % m)
        check(state == expected, "state", m, x, y, state, expected)
        if state & 1:
            lit.add((x, y))
    stripes = {(x, x ^ z) for z in range(0, N, m) for x in range(N)}
    check(seen == steps.keys(), "coverage", m)
    check(lit == stripes, "stripe mismatch", m)
    if m == 5:
        check(len(lit) == 3328, len(lit))
        print(f"OK: {len(lit):,} lit pixels at m = 5")
    return len(seen)


def main():
    steps = check_paths()
    total = sum(check_register(m, steps) for m in LENGTHS)
    print(f"OK: {total:,} CA states across register lengths {LENGTHS.start} to {LENGTHS.stop - 1}")


if __name__ == "__main__":
    main()
