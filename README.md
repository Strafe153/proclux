# Proclux

**A simple Linux process monitor written in Swift.**

Proclux is a command-line utility for inspecting running processes and their resource usage on Linux. It reads process information directly from the `/proc` filesystem and presents it in a structured table.
The project is inspired by the [`top`](https://man7.org/linux/man-pages/man1/top.1.html) utility, but currently implements only a small subset of its functionality.
Unlike `top`, Proclux does not support periodic updates. Consequently, `%CPU` utilization is NOT available, as calculating it requires measuring the delta rather than taking a single snapshot.

## Build

Build the project:

```bash
swift build -c release
```

The executable will be available at:

```bash
.build/release/Proclux
```

## Usage

Run Proclux:

```bash
proclux
```

If running directly from the build directory:

```bash
.build/debug/Proclux
```

## Example

```text
Processes: 294 total, 1 running, 293 sleep, 0 d-sleep, 0 zombie

  PID  USER       PR  NI     VIRT     RES     SHR  S  %MEM  TIME+    COMMAND
--------------------------------------------------------------------------------
52841  test       -2   0  2251416  161327  124708  S   1.1  21:65   kwin_wayland
 1234  root        0   0   512000   32000   12000  R   0.2   0:12   systemd
```

## Disclaimer

Even though the program aims to be useful, it is distributed under the MIT License WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND.  
The users are solely responsible for determining the appropriateness of using or redistributing the Work and assume any risks associated with their exercise of permissions under the License.
