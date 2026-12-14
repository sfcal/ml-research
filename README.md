# ML Research

Notebooks and code for working through ML books, papers, and experiments. Each topic gets a
folder under `playground/`; they all share one Python environment managed by [uv](https://docs.astral.sh/uv/), and
notebooks are [marimo](https://marimo.io) files (plain `.py`, git-friendly, reactive).

## Setup

From the repo root:

```bash
uv sync
```

Then run things through the environment:

```bash
uv run marimo edit                                             # file browser for the whole repo
uv run marimo edit playground/ISLP/labs/Ch03-linreg-lab.py     # one notebook
uv run marimo new                                              # a new notebook
uv run python playground/ISLP/labs/Ch03-linreg-lab.py          # run a notebook as a script
```

Or point your editor at `.venv/bin/python`.

`.venv` is a symlink to `.venv.nosync`: this folder lives in iCloud Drive, which skips anything
ending in `.nosync`, so the environment is not synced. If you ever delete it, recreate the link
before `uv sync`: `mkdir .venv.nosync && ln -s .venv.nosync .venv`.

## Docker (marimo server)

The same environment, packaged as a container that serves the repo with `marimo edit`. Use it
to move the setup to a server you host.

```bash
docker compose up -d --build      # build the image and start the server
docker compose logs marimo        # login URL with the access token
docker compose down               # stop
```

Then open http://localhost:2718 (marimo's usual port, the same one a local `uv run marimo edit`
uses; set `MARIMO_PORT` in `.env` to change it). How it fits together:

- The image holds only the environment (`uv sync --frozen` from `uv.lock`, into `/opt/venv`).
  The repo is mounted at `/workspace`, so notebooks you edit in the browser are the files here,
  and `datasets/` and lab outputs land here too. Rebuild after changing dependencies.
- The image is also published to `ghcr.io/sfcal/ml-research-marimo` by a GitHub Actions workflow
  whenever `Dockerfile`, `pyproject.toml` or `uv.lock` change on `main`. On another machine, skip
  the build: `docker compose pull && docker compose up -d --no-build`.
- Torch on Linux is the CPU build (from PyTorch's CPU index, set in `pyproject.toml`); your Mac
  keeps the regular build, which uses the Apple GPU. For an NVIDIA GPU server: change the
  `pytorch` index URL in `pyproject.toml` to `https://download.pytorch.org/whl/cu130`, run
  `uv lock`, uncomment the `deploy:` block in `docker-compose.yml`, and rebuild. The server needs
  the NVIDIA driver and the NVIDIA Container Toolkit.
- Auth: marimo prints a random token at each start. For a fixed password, put
  `MARIMO_TOKEN_PASSWORD=...` in a `.env` file next to `docker-compose.yml` (gitignored).
- The port is published on `127.0.0.1` only. The server runs arbitrary code, so on a remote
  machine reach it through an SSH tunnel, a VPN (e.g. Tailscale) or a reverse proxy with TLS
  rather than opening the port to the internet.
- Files the server writes are owned by UID 1000 (the container's `marimo` user), which is the
  first user on most Linux servers. On a Mac, Docker maps ownership for you.
- Hugging Face and torch-hub downloads go to the `cache` volume, so they survive restarts.

## Dependencies

One list in `pyproject.toml`, locked in `uv.lock`:

| What | Used by |
| --- | --- |
| marimo, numpy, scipy, pandas, matplotlib, seaborn, plotly, scikit-learn, statsmodels | everything |
| torch, torchvision, pytorch-lightning, torchmetrics, torchinfo, umap-learn | ISLP Ch10, NNandDL |
| ISLP, lifelines, pygam, l0bnb (fork), lxml, numba; scikit-learn pinned to 1.8 | ISLP labs |
| mnist1d, networkx, transformers, pillow; numpy pinned below 2.4 | udlbook notebooks |
| ortools, python-sat | autoresearch search script |
| jupyterlab, ipykernel, ruff | legacy `.ipynb`, linting |

```bash
uv add <pkg>
```

marimo's "install missing package" prompt runs `uv add` too, so it ends up in `pyproject.toml`.

## Layout

```
playground/    the topic folders (gitignored)
  ISLP/          An Introduction to Statistical Learning (Python): labs as marimo notebooks
  udlbook/       Understanding Deep Learning: exercise notebooks as marimo notebooks
  NNandDL/       Neural Networks and Deep Learning experiments
  autoresearch/  separate git repo (fork of karpathy/autoresearch); no uv project of its own, so
                 `uv run train.py` inside it uses this environment
books/         PDFs (gitignored)
datasets/      shared datasets and downloads (gitignored)
notes/         study notes (gitignored)
```
