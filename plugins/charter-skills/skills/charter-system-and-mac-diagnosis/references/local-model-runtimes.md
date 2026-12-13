# Local Model Runtimes

Load this reference when MLX, Ollama, LM Studio, llama.cpp, a Python model host,
or another local inference runtime may own CPU, GPU, ANE, or unified memory.

## State model

Keep these states separate:

```text
UI installed or open
  != background service listening
  != runner process present
  != model weights resident
  != inference request active
  != GPU or ANE work active
```

A service can listen with no loaded model. A model can remain resident and idle.
A UI GPU helper can exist without inference. A Python process can run MLX under
a generic executable name. Closing a window may leave its server and model alive.

On Apple silicon, model weights, KV cache, runtime allocations, CPU work, and GPU
work contend for unified memory. Diagnose system pressure and active compute
separately; do not search for a separate VRAM pool.

## No-wake discovery first

Start from operating-system state so observation does not launch a runtime.
Use short executable names (`ucomm`), not argument strings: a command line
can contain a prompt, a credential or the search expression itself.

```zsh
ps -axo pid=,ppid=,uid=,lstart=,%cpu=,rss=,state=,ucomm= \
  | rg -i 'ollama|lm studio|llmster|mlx|llama|python|metal'
```

Names can be truncated and hosts can be generic. Include candidates from
the resource samples and known controller tree. For an observed PID,
confirm start time and parent, then look for children, listeners or weight
file types. The last probe reports extensions, not private paths:

```zsh
pid=1234  # replace with the observed literal PID
ps -p "$pid" -o pid=,ppid=,uid=,lstart=,%cpu=,%mem=,rss=,etime=,state=,ucomm=
pgrep -P "$pid"
lsof -nP -a -p "$pid" -iTCP -sTCP:LISTEN -Fpn
lsof -nP -p "$pid" -Fn | awk -F. '/^n/ && tolower($NF) ~ /^(gguf|safetensors|mlx)$/ {print tolower($NF)}'
```

An extension suggests a file type, not a particular model. If identity
matters, match an expected weight path locally or read the specific model
identifier from the running service. Open weights do not prove all mapped
bytes are resident or that inference is active. Use footprint, pressure,
GPU time and request activity for those claims.

## Ollama

An app or listener on port `11434` is not evidence of an active model.
Verify that the intended Ollama service is already running and owns the
local endpoint before querying it. For the default loopback endpoint,
with `jq` available, a count can settle whether the registry is empty:

```zsh
curl -q --noproxy '*' --fail --silent --show-error --max-time 5 \
  http://127.0.0.1:11434/api/ps | jq -e '.models | arrays | length'
```

Check both command results; a failed probe is not an empty registry.
`ollama ps` (when configured for that same service) and `/api/ps` are
views of models retained by the current runtime, not independent evidence;
process CPU/GPU series and request activity distinguish residency from
inference. Do not kill `ollama serve` merely because the port is listening. If
the user wants memory released, unload or stop the exact model through Ollama's
current public surface and verify the model registry, runner tree, pressure, and
swap afterward.

## LM Studio

Check the process tree before calling `lms`:

- `/Applications/LM Studio.app/... --run-as-service` means the service app is
  present, not that a model is loaded;
- Electron `Helper (GPU)` is UI infrastructure and does not prove inference;
- a model runner, runtime log, loaded-model registry, or open weight files are
  stronger model-residency evidence.

On the locally observed LM Studio CLI, `lms ps` **wakes LM Studio when its service
is asleep**. It is therefore not a no-effect status command. Run it only when the
service is already present or the user authorizes waking it. If already running,
`lms ps` can distinguish loaded models from an empty service. `lms ls`, with or
without `--json`, goes through the same client start-up, so listing the models on
disk is not a no-wake check either.

`lms unload` changes model state, `lms daemon down` changes the daemon lifecycle,
and quitting LM Studio changes the application lifecycle. Choose the narrowest
effect that matches the user's goal and verify it; do not treat them as
interchangeable cleanup commands.

## MLX and Python-hosted inference

MLX may appear as `python`, `uv`, a product CLI, `python -m mlx_lm.server`, or an
application-owned worker rather than a process named `mlx`. Correlate the
parent process, working directory, open weights and ports. When two Python
workers still look alike, check the candidate's launch record locally for
the expected module and return just the match, not its arguments or log.

Distinguish:

- model load or compilation;
- active prompt or generation;
- resident weights and KV cache after generation;
- a serialized worker waiting for the next request;
- a wedged or abandoned process whose controller is gone.

GPU History or `powermetrics --show-process-gpu` can establish active GPU time;
process footprint and system pressure establish memory consequence. Neither
surface alone establishes the model name, so join them through PID and start
time, open weights, runtime events or product-owned state.

## Intervention and verification

Before unloading or terminating anything, preserve:

- exact PID and parent/controller;
- model identity and runtime;
- whether inference is active;
- memory pressure, compression, and swap;
- CPU/GPU/ANE activity;
- listening endpoints and dependent clients.

Prefer unloading one idle model over stopping its service, and stopping one
orphaned runner over quitting an unrelated UI. After the authorized action,
verify the owning surface: loaded-model registry, process tree, open weights,
memory pressure, footprint, GPU time, and any client error. A falling RSS or
free-memory increase does not by itself prove swap has been reclaimed or the
runtime will not reload the model on the next request.
