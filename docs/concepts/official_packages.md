# Official First-Party `upkg` Packages

While core system utilities—including compression (`compress`), cryptography (`crypto`), JSON, regex, networking, and concurrency—ship built-in with the `up` standard library, specialized domain libraries are distributed as modular first-party [`upkg`](https://upkg.uplang.dev) packages so the core compiler and runtime remain compact.

## Official Domain Modules

| Package | Domain | Install Command | Documentation & Repository |
| --- | --- | --- | --- |
| **`up.image`** | 2D vector & raster graphics rendering, filters, typography, PNG/JPEG/BMP/TGA/QOI/SVG codecs | `up pkg add up.image` | [image.uplang.dev](https://image.uplang.dev) · [GitHub](https://github.com/KennethanCeyer/up.image) |
| **`up.audio`** | Audio buffers, WAV/AIFF/AU codecs, PolyBLEP/FM/Karplus-Strong synthesis, Biquad/SVF/Moog/FIR filters, FFT/STFT/MFCC, studio FX | `up pkg add up.audio` | [audio.uplang.dev](https://audio.uplang.dev) · [GitHub](https://github.com/KennethanCeyer/up.audio) |
| **`up.num`** | N-dimensional arrays, broadcasting, BLAS-style blocked/parallel linear algebra, FFT, statistics, calculus/ODEs, sparse matrices, `.npy` I/O | `up pkg add up.num` | [num.uplang.dev](https://num.uplang.dev) · [GitHub](https://github.com/KennethanCeyer/up.num) |
| **`up.ml`** | Reverse-mode autograd, CNN/RNN/LSTM/GRU/Transformer, regression, Llama/Qwen/Gemma LLMs with HuggingFace `safetensors`/GGUF loading, LoRA/DPO, RL (DQN/PPO/GRPO), distributed training, edge serving, and multi-backend hardware dispatch | `up pkg add up.ml` | [ml.uplang.dev](https://ml.uplang.dev) · [GitHub](https://github.com/KennethanCeyer/up.ml) |

## Installing and Importing Official Packages

Add any official module to your project with `up pkg`:

```bash
up pkg init my_app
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
"up.num" = "github.com/KennethanCeyer/up.num"
"up.image" = "github.com/KennethanCeyer/up.image"
"up.audio" = "github.com/KennethanCeyer/up.audio"
"up.ml" = "github.com/KennethanCeyer/up.ml"
```

Once installed, import the module root or any submodule directly in `.up` source files:

```up
import up.num
import up.image
import up.audio
import up.ml
```

You can also browse and search all official and community packages via the CLI or web registry:

```bash
up pkg search up.
```
