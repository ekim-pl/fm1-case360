# Native Linux installation

## Prerequisites

- A Linux computer with a terminal. The package commands below are for Debian
  and Ubuntu. Use Python 3.9 or newer with `venv` and OpenSCAD 2021.01 or newer
  available as `openscad` on PATH.
- A WebGL-capable browser. English is the default. The language selector also
  offers Polish and Simplified Chinese.
- The project source from GitHub. Use **Code → Download ZIP** and extract it,
  or copy the HTTPS URL from **Code** and pass it to `git clone`. Open a
  terminal in the project directory containing `setup` and `start`.
- For physical fit checks, have your FM‑1, the cables you plan to use and a
  caliper handy. Use a slicer for your printer to prepare the actual print.

## Install and run

```sh
sudo apt update
sudo apt install python3 python3-venv openscad
python3 --version
openscad --version
./setup
./start
```

`./setup` creates `.venv` and installs the Python dependencies from
`requirements.txt`. `./start` uses that environment automatically. Open
[http://127.0.0.1:18766/](http://127.0.0.1:18766/) and keep the terminal running.
Press `Ctrl+C` to stop. If the port is in use, run `./start --port 18767` and
open the URL shown in the terminal.
