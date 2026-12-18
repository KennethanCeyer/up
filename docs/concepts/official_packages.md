# Official First-Party `upkg` Packages

Core system utilities including compression (`compress`), encodings (`encoding`), structured serialization (`json`, `jsonl`, `csv`, `toml`, `yaml`, `xlsx`, `ini`, `xml`, `msgpack`, `cbor`), cryptography (`crypto`), regex, networking, and concurrency ship built-in with the `up` standard library. Specialized domain libraries are distributed as modular first-party [`upkg`](https://upkg.uplang.dev) packages so the core compiler and runtime stay compact.

## Official Domain Modules

| Package | Domain | Install Command | Documentation and Repository |
| --- | --- | --- | --- |
| `up.data` | Columnar DataFrames, Series, GroupBy, joins, pivot tables, rolling windows, time series, CSV/JSONL/XLSX/TOML/YAML I/O, parallel `upflow` transforms | `up pkg add up.data` | [data.uplang.dev](https://data.uplang.dev), [GitHub](https://github.com/KennethanCeyer/up.data) |
| `up.orm` | Zero-GC, type-safe database ORM, schema migrations, diff/introspect/ERD, native `upquery` SQL pushdown, testing toolkit, and 10-dialect multi-DB driver suite | `up pkg add up.orm` | [orm.uplang.dev](https://orm.uplang.dev), [GitHub](https://github.com/KennethanCeyer/up.orm) |
| `up.plot` | Declarative charts (line, bar, scatter, histogram, box, violin, heatmap, candlestick, radar, treemap, facets), SVG/PNG renderers, `upterm` OSC 1337 inline display | `up pkg add up.plot` | [plot.uplang.dev](https://plot.uplang.dev), [GitHub](https://github.com/KennethanCeyer/up.plot) |
| `up.image` | 2D vector and raster graphics rendering, filters, typography, PNG/JPEG/BMP/TGA/QOI/SVG codecs | `up pkg add up.image` | [image.uplang.dev](https://image.uplang.dev), [GitHub](https://github.com/KennethanCeyer/up.image) |
| `up.audio` | Audio buffers, WAV/AIFF/AU codecs, PolyBLEP/FM/Karplus-Strong synthesis, Biquad/SVF/Moog/FIR filters, FFT/STFT/MFCC, studio FX | `up pkg add up.audio` | [audio.uplang.dev](https://audio.uplang.dev), [GitHub](https://github.com/KennethanCeyer/up.audio) |
| `up.num` | N-dimensional arrays, broadcasting, blocked and parallel linear algebra, FFT, statistics, calculus/ODEs, sparse matrices, `.npy` I/O | `up pkg add up.num` | [num.uplang.dev](https://num.uplang.dev), [GitHub](https://github.com/KennethanCeyer/up.num) |
| `up.ml` | Reverse-mode autograd, CNN/RNN/LSTM/GRU/Transformer, regression, Llama/Qwen/Gemma LLMs with HuggingFace `safetensors`/GGUF loading, LoRA/DPO, RL (DQN/PPO/GRPO), distributed training, edge serving, and hardware backends | `up pkg add up.ml` | [ml.uplang.dev](https://ml.uplang.dev), [GitHub](https://github.com/KennethanCeyer/up.ml) |
| `upnote` | Reactive interactive notebook environment (`.upnb` and `.ipynb`) with `uptrans` web UI, live chart controls, audio/image/video outputs, `upterm` inline runner, and built-in cell profiler | `up pkg add upnote` | [note.uplang.dev](https://note.uplang.dev), [GitHub](https://github.com/KennethanCeyer/upnote) |

## Installing and Importing Official Packages

Add any official module to your project with `up pkg`:

```bash
up pkg init my_app
up pkg add up.data
up pkg add up.orm
up pkg add up.plot
up pkg add up.num
up pkg add up.image
up pkg add up.audio
up pkg add up.ml
up pkg install
```

This records the packages in `upkg.toml` and pins exact commits in `up.lock`:

```toml
[package]
name = "my_app"
version = "0.1.0"

[dependencies]
"up.data" = "github.com/KennethanCeyer/up.data"
"up.orm" = "github.com/KennethanCeyer/up.orm"
"up.plot" = "github.com/KennethanCeyer/up.plot"
"up.num" = "github.com/KennethanCeyer/up.num"
"up.image" = "github.com/KennethanCeyer/up.image"
"up.audio" = "github.com/KennethanCeyer/up.audio"
"up.ml" = "github.com/KennethanCeyer/up.ml"
```

Once installed, explicitly import the symbols you need (or bind a qualified namespace alias) so dependencies stay obvious and demand-driven tree-shaking compiles only reachable code:

```up
import { DataFrame, Series } from up.data
import { DbTable, dbSqlite, Migrator } from up.orm
import { Chart } from up.plot
import { NdArray, linspace, toNdArray } from up.num
import { Image, Color, toColor } from up.image
import { AudioBuffer, sineWave } from up.audio
import { Linear, AdamW, HuberLoss, sequential, toTensor } from up.ml

# Or bind a qualified module namespace (never pollutes unqualified scope):
import up.ml as ml
```

You can also browse and search all official and community packages via the CLI or web registry:

```bash
up pkg search up.
```
