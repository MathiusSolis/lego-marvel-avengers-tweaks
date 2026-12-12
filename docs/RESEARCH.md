# Reverse-engineering notes

All addresses are for the **Steam** `LEGOMARVELAvengers_DX11.exe` (64-bit, PE time stamp `0x578CDDB0`, image base
`0x140000000`). Offsets are given as `exe+0x...`. There are no symbols. The code is in
`src/legomarvelavengerstweaks.c`.

Work was done on Linux (CachyOS, Proton, DXVK, NVIDIA) with the game running at 120 fps, and the change was checked in
game by a human player. Only the 64-bit DX11 exe (the one Steam starts) was studied; the folder also has a 32-bit
`LEGOMARVELAvengers.exe`. The exe has no SteamStub section, so it can be disassembled straight from disk.

## The hitch and the fix

The symptom is the same as in LEGO Jurassic World (see
[lego-jurassic-world-tweaks](https://github.com/MathiusSolis/lego-jurassic-world-tweaks), whose `docs/RESEARCH.md`
explains how it was measured): hitches in the hubs whenever the player crosses from one sector to another. That
investigation found that the engine's frame limiter caps the game at 60 fps while the streamer is loading. This exe
was searched for the same code, and it is there almost unchanged:

```
exe+1BB360  call   exe+1650C0               ; returns the streamer
exe+1BB365  mov    rcx, rax
exe+1BB368  call   exe+16B180               ; "the streamer is idle"
exe+1BB36D  movss  xmm7, [1.0]
exe+1BB375  test   al, al
exe+1BB377  jne    exe+1BB38E               ; idle: keep the target               <- EB
exe+1BB379  movss  xmm0, [60.0]
exe+1BB381  comiss xmm0, xmm8
exe+1BB385  ja     ...                      ; target = min(target, 60)
```

The only difference with Jurassic World is how the streamer object is obtained (a call instead of a global load), so
the pattern starts at the `call idle`. Making the `jne` unconditional (`75` → `EB`) keeps the normal target while
loading. Live test (one byte through `/proc/PID/mem`): crossing sectors became completely smooth.

Pattern used by the mod, from `exe+0x1BB368`:

```
E8 ?? ?? ?? ??               call   idle
F3 0F 10 3D <1.0>            movss  xmm7, [rip+1.0]
84 C0                        test   al, al
75 15                        jne    <keep target>          <- EB
F3 0F 10 05 <60.0>           movss  xmm0, [rip+60.0]
41 0F 2F C0                  comiss xmm0, xmm8
77 04                        ja
```

with both rip-relative constants checked (1.0 and 60.0). Exactly one match is required.

`tools/frame_diag64.c` is the frame-time diagnostic used for Jurassic World (a `dinput8.dll` proxy that times
`IDXGISwapChain::Present` and samples the threads of late frames); it works the same with this game.
