# Xenogenesis

A 496-byte DOS intro for the 80286 and VGA. It draws a pattern of diamonds, rotates a Sierpiński tetrahedron and gradually leaves just one triangular face on screen.

![Three frames from Xenogenesis showing the diamond pattern, the rotating tetrahedron and the Sierpiński triangle](views.png)

[Watch the animation](XENO.gif) · [Download XENO.COM](XENO.COM) · [Read the assembly](XENO.ASM)

## Run it

In DOSBox, switch to the mounted directory containing `XENO.COM` and run

```dos
CYCLES MAX
XENO.COM
```

Press **Esc** to return to DOS. The program needs no other files. [XENO.BIN](XENO.BIN) is a byte-for-byte copy of the executable.

## From pixels to points

This started with a few lines of SDL2 code. I was changing the divisor and watching how the pattern changed. At `i = 5`, what caught my eye was the arrangement of the pixels I *wasn't* drawing.

```c
if ((x ^ y) % i) {
    SDL_RenderDrawPoint(renderer, x, y);
}
```

The intro lights up those gaps. It uses a 128 × 128 grid and gives each point a height equal to `x ^ y` (bitwise XOR). The opening frame looks straight down the height axis and shows only levels divisible by five.

You can trace one of the lines by hand. Along `x + y = 15`, the four bits of each number are the opposite of its partner's. For example, `6 ^ 9` is `0110 ^ 1001`, or `1111`. Every point on that diagonal has height 15, so the entire line lights up.

### Why a tetrahedron?

As the figure turns, the program brings in the remaining height levels. To see the shape they form, consider a single bit of each coordinate.

| x | y | z = x XOR y |
|---|---|---|
| 0 | 0 | 0 |
| 0 | 1 | 1 |
| 1 | 0 | 1 |
| 1 | 1 | 0 |

These four points are the corners of a regular tetrahedron. Each pair differs in exactly two coordinates, so all six edges have length √2.

Adding another bit places a copy of the previous figure at each of four corners. After seven bits, the result is a discrete Sierpiński tetrahedron with 4⁷ = 16,384 points.

### How the triangle appears

The program gradually lowers the largest value of `x & y` (bitwise AND) it will draw. When that limit reaches zero, only pairs that can be added without a binary carry remain. The identity

```text
x + y = (x ^ y) + 2 * (x & y)
```

puts all those points on the plane `z = x + y`, one face of the tetrahedron. The last row of the table is now excluded at every bit position. The three remaining choices give 3⁷ = 2,187 points arranged in a Sierpiński triangle.

| Stage | Selection in C | Points before projection |
|---|---|---:|
| Opening diamonds | `(x ^ y) % 5 == 0` | 3,328 |
| Full tetrahedron | All pairs | 16,384 |
| Triangular face | `(x & y) == 0` | 2,187 |

![The point cloud twisted into a ribbon during the transition](twist.png)

The ribbon is a rendering effect. For part of the transition, the program rotates each horizontal slice by a slightly different angle. The twist disappears as the triangle comes into view. The sequence then runs back through the selections to the opening pattern.

## Build it

With Borland Turbo Assembler 3.1 and Turbo Link 5.1 on the DOS path, run

```dos
TASM XENO.ASM
TLINK /t XENO.OBJ
```

The sine table alone takes up 512 bytes in memory, 16 bytes more than the entire executable. To fit the intro into the 512-byte limit, the program generates the table at startup using a parabolic approximation. It also builds the VGA palette and uses integer arithmetic throughout. No maths coprocessor is required.

The renderer uses VGA mode 13h (320 × 200, 256 colours) and assumes a 64,000-byte buffer is available at `8000h:0000h`. It fades the buffer between frames to leave short trails. One loop lasts 544 frames.

The screenshots and GIF were recorded in DOSBox with frame-capture code added. Playback speed depends on the machine. The intro hasn't been tested on a physical 286.

## Related work

- Al Sweigart's [Algorithmic Art with the BitFieldDraw Module](https://inventwithpython.com/blog/bitfielddraw.html) includes the same `(x ^ y) % 5` pattern.
- Kevin Gibbons explores the tetrahedron through the game of Nim in [The Geometry of Nim](https://arxiv.org/abs/1109.6712). In the demo's coordinates, the zero nim-sum condition is `(x ^ y ^ z) == 0`.
- Nikita A. Gladkov, Alexander V. Kolesnikov and Alexander P. Zimin describe the graph of bitwise XOR as a Sierpiński tetrahedron in [On multistochastic Monge–Kantorovich problem, bitwise operations, and fractals](https://arxiv.org/abs/1803.10447).

## Credits

[Raúl (velorek1)](https://github.com/velorek1) wrote the original SDL2 experiment and proposed the 512-byte intro. ChatGPT generated the assembly code and helped with the mathematical explanation and documentation.
