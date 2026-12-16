# Why one group of paths has an odd count

[Back to Xenogenesis](README.md) · [Run the checks](verify.py)

These grid walks are called [Delannoy paths](https://mathworld.wolfram.com/DelannoyNumber.html). A route to `(x, y)` with `d` diagonals has `h = x - d` right steps and `v = y - d` up steps. Ordering the steps gives

$$
N_d = \frac{(h+v+d)!}{h!\,v!\,d!}.
$$

## A binary counting trick

Write a letter H, V or D for each step. In the expansion of $(H+V+D)^n$, the coefficient of $H^hV^vD^d$ counts the routes with those step counts, where $n=h+v+d$.

We only want parity, so pairs cancel. Squaring gives $(H+V+D)^2=H^2+V^2+D^2$ modulo two. Squaring repeatedly gives the same rule for every power of two.

For example, seven steps split into blocks of 4, 2 and 1. Modulo two,

$$
(H+V+D)^7=(H^4+V^4+D^4)(H^2+V^2+D^2)(H+V+D).
$$

Each power of two goes to exactly one letter. Binary representation is unique, so a term appears once if its three exponents share no set bits, and never otherwise. This works for any length, including the empty path.

For an odd count, adding `h + d = x` and `v + d = y` therefore involves no carries. Reading each bit separately forces the following assignment.

| x bit | y bit | Where that power of two goes |
|---|---|---|
| 0 | 0 | Unused |
| 1 | 0 | Right |
| 0 | 1 | Up |
| 1 | 1 | Diagonal |

Conversely, those assignments reach the destination and use disjoint bits, so they give an odd count. This proves uniqueness. Shared bits give `d = x & y`, differing bits give `h + v = x ^ y`, and all occupied bits give the total `x | y`.

## From paths to a cellular automaton

Picture a wheel with five positions. Start at position zero. Turn it one click for each right or up step and leave it alone for a diagonal. Each route toggles the bit at its final wheel position.

First group routes by their step counts `(h, v, d)`. Every route in a group turns the wheel exactly `h + v` times. Pair off routes within each group. Each pair toggles the same bit twice and cancels. Different groups can land on the same wheel position, but only one group has an unpaired route. That route leaves the bit at position `(x ^ y) % 5` set.

The same calculation works locally. Group paths by their last step. Right and up arrivals need one click, while diagonal arrivals keep their previous position. With `R` denoting a circular left rotation of five bits, the update away from the origin is

```text
A(x,y) = R(A(x-1,y) XOR A(x,y-1)) XOR A(x-1,y-1)
```

Set `A(0,0) = 1` and take values outside the first quadrant as zero. Now use time `t = x + y` and position `j = x - y`. The first two inputs are neighbours one tick ago. The third is the same cell two ticks ago. That gives the one-dimensional rule in [verify.py](verify.py).

```text
next[j] = R(now[j-1] XOR now[j+1]) XOR past[j]
```

With a single seed and a zero past, the state at that time and position is `1 << ((x ^ y) % 5)`. Replacing the wheel with one of length m changes the divisor to m. The shortcut describes this seed and these coordinates.

## What the regression test checks

Run `python3 verify.py` from the project directory. It counts paths once using exact integer binomial coefficients. For every point it checks that `(x & y) == 0` is equivalent to lying on the plane `z = x + y`, where `z = x ^ y`. It counts the points on that face.

For each register length from 1 to 13, it independently evolves the local rule, checks every bit of every sampled state against the path calculation and compares the lit pixels with the shuffled stripes. The expected output is

```text
OK: 707,264 path counts, 16,384 points, 2,187 face points
OK: 3,328 lit pixels at m = 5
OK: 212,992 CA states across register lengths 1 to 13
```

The check covers the demo grid. The argument above applies to all nonnegative integer coordinates.
