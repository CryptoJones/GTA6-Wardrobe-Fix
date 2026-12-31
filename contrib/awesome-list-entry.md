# Awesome-list PR draft: add DiVIne

`CONTRIBUTING.md` asks for one item per PR, in alphabetical or logical order inside the matching
table, copying a neighbouring row. `AGENTS.md` also requires the `MODS` list in
`assets/src/ecosystem-map.html` to stay in sync with README entries.

## `README.md` — "Loaders & trainers" table, after the `VIper` row

```
| **[DiVIne](https://github.com/balukaa00/DiVIne)**&nbsp;<a href="https://github.com/balukaa00/DiVIne/stargazers"><img src="https://img.shields.io/github/stars/balukaa00/DiVIne?style=flat&label=&color=30363d&logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9Ii0xLjUgLTEuNSAyNyAyNyI%2BPHBhdGggZmlsbD0iI2ZmZiIgZD0iTTEyIDEuNmwzLjIgNi42IDcuMiAxLTUuMiA1LjEgMS4yIDcuMkwxMiAxOC4xbC02LjQgMy40IDEuMi03LjJMMS42IDkuMmw3LjItMXoiLz48L3N2Zz4%3D" alt="GitHub stars" height="24" align="texttop"></a><br><sub>C++ (`MIT`) · Windows x64</sub> | Trainer and plugin loader in one `.asi` file, with its own menu, wardrobe/closet pages, saved outfits and an in-game native-handler index. Targets story mode on Xbox Series build `1.0.2.1`. |
```

## `assets/src/ecosystem-map.html` — `MODS` list

Insert `"DiVIne"` after `"VIper"`, then re-render with `uv run assets/src/render.py` (the repo's
AGENTS.md requires graphics to be rendered, not hand-edited). `uv` is not installed in this
workspace, so the re-render step is outstanding.

## Verification

- `gh repo view balukaa00/DiVIne`: public, MIT, default branch `main`, active (v2.3 release).
- `README.md` currently has no DiVIne entry; the repo is listed in `ViceLauncher`'s
  `mods-fallback.json` as a story-mode menu.
