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

### How stripes turn into diamonds

Imagine drawing a horizontal stripe every five rows, starting at row 0. Now shuffle the dots up and down within each column. Keep the column number `x` and replace the row number `z` with `x ^ z`.

Here's what happens to the first eight dots on stripe 5.

| Column | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|---|
| Starting row | 5 | 5 | 5 | 5 | 5 | 5 | 5 | 5 |
| After one shuffle | 5 | 4 | 7 | 6 | 1 | 0 | 3 | 2 |
| After two shuffles | 5 | 5 | 5 | 5 | 5 | 5 | 5 | 5 |

Shuffle all the stripes once to get the opening diamonds. Now use each dot’s **new row** as the input to the same shuffle. The stripes come back.

Why does it work? Think of the bits in a row number as a row of light switches. The column number tells XOR which switches to flip. Flip the same switches twice and they're back where they started. In column 2, for example, `2 ^ 5` gives 7 and `2 ^ 7` gives 5.

This reversible change of coordinates gives us two ways to draw the same picture. The intro checks which dots belong to the pattern. In C, we could also start with the stripes and move each dot straight to its destination.

```c
for (int z = 0; z < 128; z += 5)
    for (int x = 0; x < 128; ++x)
        plot(x, x ^ z);
```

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

At any fixed height `z`, each column `x` contains exactly one point, since `y = x ^ z`. Keep the 26 horizontal slices at heights 0, 5, …, 125 and project them onto the grid by dropping the height coordinate. That gives exactly the 26 × 128 = 3,328 dots in the opening frame.

You can trace one of the lines by hand. Along `x + y = 15`, the four bits of each number are the opposite of its partner's. For example, `6 ^ 9` is `0110 ^ 1001`, or `1111`. Every point on that diagonal has height 15, so the entire line lights up.

### How the triangle appears

The program gradually lowers the largest value of `x & y` (bitwise AND) it will draw. When that limit reaches zero, only pairs that can be added without a binary carry remain. The identity

```text
x + y = (x ^ y) + 2 * (x & y)
```

puts all those points on the plane `z = x + y`, one face of the tetrahedron. The last row of the table is now excluded at every bit position. The three remaining choices give 3⁷ = 2,187 points arranged in a Sierpiński triangle.

One number controls both filters. The assembly stores `distance = abs(phase - 256)` at `[bp+2]`. It falls from 256 to 0 as the diamonds give way to the triangle, then rises again. At distances of 128 or more, the program keeps points where `16 * ((x ^ y) % 5) + distance <= 256`. Below 128, it keeps points where `(x & y) <= distance`. All points pass at the switch.

| Stage | Selection in C | Points before projection |
|---|---|---:|
| Opening diamonds | `(x ^ y) % 5 == 0` | 3,328 |
| Full tetrahedron | All pairs | 16,384 |
| Triangular face | `(x & y) == 0` | 2,187 |

![The point cloud twisted into a ribbon during the transition](twist.png)

The ribbon is a rendering effect. For part of the transition, the program rotates each horizontal slice by a slightly different angle. The twist disappears as the triangle comes into view. The sequence then runs back through the selections to the opening pattern.

## Counting paths to a pixel

Imagine a robot travelling from the origin to `(x, y)` by moving right, up or diagonally up and right. Group the routes by the number of diagonal steps. Exactly one group contains an odd number of routes. The total is therefore always odd. What varies from pixel to pixel is **which group has the odd count**.

For example, the routes to `(6, 5)` fall into six groups.

| Diagonal steps | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---:|---:|---:|---:|---:|---:|
| Routes | 462 | 1,260 | 1,260 | 560 | **105** | 6 |

The 105 routes in that group each have four diagonal steps, two right and one up. The same three bitwise operations describe the odd group at every destination.

| Steps in each route of the odd group | Expression | At (6, 5) |
|---|---|---:|
| Diagonal | `x & y` | 4 |
| Right and up combined | `x ^ y` | 3 |
| Total | `x \| y` | 7 |

The triangle selects destinations where this group uses no diagonals. The diamonds select destinations where its number of non-diagonal steps is divisible by five.

[Proof and cellular automaton](PATHS.md) · [Verification code](verify.py)

Run `python3 verify.py` with Python 3.8 or later to check the path counts, triangular face and cellular automaton on the 128 × 128 grid. The test covers register lengths 1 through 13, including the five-bit register for the opening diamonds. The DOS intro uses the bitwise expressions directly. The Python experiment runs separately.

## Build it

With Borland Turbo Assembler 3.1 and Turbo Link 5.1 on the DOS path, run

```dos
TASM XENO.ASM
TLINK /t XENO.OBJ
```

To generate a listing, add `/l` to the TASM command. The rebuilt `XENO.COM` and both distributed binaries are 496 bytes each and share this SHA-256 digest.

```text
fcd55e6c0d3582a82a3b2ca046bb8b2c1a912fe0f67c1591d4582f9a752effa1
```

The sine table alone takes up 512 bytes in memory, 16 bytes more than the entire executable. To fit the intro into the 512-byte limit, the program generates the table at startup using a parabolic approximation. It also builds the VGA palette and uses integer arithmetic throughout. No maths coprocessor is required.

The renderer uses VGA mode 13h (320 × 200, 256 colours) and assumes a 64,000-byte buffer is available at `8000h:0000h`. It fades the buffer between frames to leave short trails. One loop lasts 544 frames. The program walks through 512 phase values and holds each flat view for 16 extra frames. Counting the first frame at each endpoint gives 17 frames apiece.

Each frame tests 16,384 points. The program waits until vertical retrace is active before copying the buffer to VGA memory. The copy can outlast retrace, so tearing is possible. Playback speed depends on the CPU and video hardware.

The screenshots and GIF were recorded in DOSBox with frame-capture code added. The source targets the 80286. Changing only the assembler directive from `.286` to `.186` produced an identical executable with TASM 3.1 and TLINK 5.1. This checks instruction compatibility. Performance and operation on physical 80186 and 80286 systems remain untested.

## Related work

This project illustrates connections between established mathematical ideas. It makes no claim of priority for the pattern, the cellular automaton or the formula.

- Al Sweigart's [Algorithmic Art with the BitFieldDraw Module](https://inventwithpython.com/blog/bitfielddraw.html) includes the same `(x ^ y) % 5` pattern.
- Kevin Gibbons explores the tetrahedron through the game of Nim in [The Geometry of Nim](https://arxiv.org/abs/1109.6712). In the demo's coordinates, the zero nim-sum condition is `(x ^ y ^ z) == 0`.
- Nikita A. Gladkov, Alexander V. Kolesnikov and Alexander P. Zimin describe the graph of bitwise XOR as a Sierpiński tetrahedron in [On multistochastic Monge–Kantorovich problem, bitwise operations, and fractals](https://arxiv.org/abs/1803.10447).
- For background on additive cellular automata, see Olivier Martin, Andrew M. Odlyzko and Stephen Wolfram, [Algebraic Properties of Cellular Automata](https://doi.org/10.1007/BF01223745), *Communications in Mathematical Physics* **93**, 219–258 (1984). The [path argument](PATHS.md) derives the formula for the rotating register used here.

## Credits

[Raúl (velorek1)](https://github.com/velorek1) wrote the original SDL2 experiment and proposed the 512-byte intro. ChatGPT generated the assembly and verification code and helped write the documentation. Claude reviewed the mathematics and suggested improvements to the explanations and tests.
