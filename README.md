# XENOGENESIS

**Two shadows of the same mathematical object**  
496 bytes · DOS · 80286 · VGA · No maths coprocessor

![Three DOSBox frames showing the XOR lattice, a rotating Sierpiński tetrahedron and its triangular face](views.png)

*From left to right, the pattern that started it all, the shape hiding behind it and the triangle that gave it away.* [Watch the animation](XENO.gif)

## A hunch in a few lines of C

While experimenting with SDL2, I came across a pattern I kept coming back to.

```c
for (unsigned y = 1; y < Height; ++y) {
    for (unsigned x = 1; x < Width; ++x) {
        if ((x ^ y) % i) {
            SDL_RenderDrawPoint(renderer, x, y);
        }
    }
}
```

With `i = 5`, the gaps in the drawing form something like embroidery. Diamonds sit inside larger diamonds. A small change to the condition brings out the Sierpiński triangle. I had a hunch that the two pictures were somehow connected. As I put it in a conversation with ChatGPT, perhaps I was looking at

> a sort of projection of a hyperdimensional geometrical object or pattern that connects the two

We had just made *Singularity*, a black hole in 512 bytes of DOS assembly. This time the challenge was to take that hunch, find the geometry behind it and make it turn on screen within the same byte budget.

## Give XOR a height

Take every point on a 128 × 128 grid and give it a third coordinate, `z = x ^ y`. To see what shape that makes, start with a single bit.

| x | y | z = x XOR y |
|---|---|---|
| 0 | 0 | 0 |
| 0 | 1 | 1 |
| 1 | 0 | 1 |
| 1 | 1 | 0 |

Pick any two rows. Their coordinates differ in exactly two places, so the distance between them is always √2. Those four points are the corners of a regular tetrahedron.

Now add a second bit. The high bit picks one of four corners, and the low bit places a smaller tetrahedron there. Repeat for all seven bits and you get **16,384 points arranged as a discrete Sierpiński tetrahedron**.

### Where the diamonds come from

The intro opens by lighting the pixels the C loop skipped. It keeps heights divisible by five and looks straight down the z-axis. The result is a stack of horizontal slices projected onto the screen.

One diagonal gives the game away. Along `x + y = 15`, the two four-bit numbers are complements. For example, `6 ^ 9` is `0110 ^ 1001`, which gives `1111`. Every point on that diagonal has the same height, 15, so the whole line lights up. The same trick works at 255, 4095 and every height of the form 16ⁿ − 1 for positive n.

### Where the triangle comes from

Ordinary addition and XOR agree wherever no binary carries occur.

```text
x + y = (x ^ y) + 2 * (x & y)
```

On the plane `z = x + y`, our points must therefore satisfy `(x & y) == 0`. That rules out just one row of the table, the one where both input bits are 1. Three choices remain at each of seven bit positions, giving **3⁷ = 2,187 points** on a single triangular face.

## What we found

The hunch held up. Three dimensions are enough. The diamond lattice comes from selecting many parallel slices of the tetrahedron. The Sierpiński triangle comes from selecting one sloping face. **Turning the camera alone cannot take you from one picture to the other. You also have to change which points are visible.**

![A DOSBox frame in which the tetrahedron curls into a luminous ribbon](twist.png)

*Frame 196, captured in DOSBox and enlarged 2×.*

The ribbon in the middle is where we took an artistic liberty. The program gradually admits the other remainders modulo five, then narrows the selection towards the triangular face. During that transition it gives each layer a different angle of rotation. The twist disappears as the triangle settles into view.

We checked the two flat views pixel by pixel against the original rules on the 128 × 128 grid. The opening lights all 3,328 points with `(x ^ y) % 5 == 0`. Halfway through, the 2,187 points match `(x & y) == 0` with the vertical axis flipped.

## Run it

In DOSBox, mount the directory containing [XENO.COM](XENO.COM) and run

```dos
CYCLES MAX
XENO.COM
```

Press **Esc** to return to text mode. [XENO.BIN](XENO.BIN) is the same executable under a different extension.

## Build it

With Borland Turbo Assembler 3.1 and Turbo Link 5.1 on your DOS path, assemble [XENO.ASM](XENO.ASM) with

```dos
TASM XENO.ASM
TLINK /t XENO.OBJ
```

The 496-byte program generates its sine table and palette at startup. It uses integer arithmetic, VGA mode 13h and a 64,000-byte drawing buffer at segment `8000h`. The animation loops every 544 frames. No external assets are needed.

The screenshots and GIF came from a DOSBox build with extra frame-capture code. Playback speed varies with the machine. Performance on a physical 286 remains unverified.

---

Original SDL2 experiment and geometric intuition by [Raúl (velorek1)](https://github.com/velorek1). Mathematical exploration and x86 assembly implementation in collaboration with ChatGPT.
