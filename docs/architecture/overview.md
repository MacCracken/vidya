# Architecture Overview

> Vidya is a Cyrius CLI binary plus a content directory. This document
> describes how the two fit together and how the program runs at startup,
> per-command, and per-HTTP-request.
>
> Last updated: v3.0.3.

## Two Layers

```
┌─────────────────────────────────────────────────┐
│  Content Layer (content/)                       │
│  920 files: 80 topics in 14 groups, 12 langs    │
│  Human-readable, AI-trainable, CI-tested        │
└─────────────┬───────────────────────────────────┘
              │ load_all() at startup (one-shot)
┌─────────────▼───────────────────────────────────┐
│  Cyrius CLI (src/main.cyr → build/vidya)        │
│  Registry + search + compare + validate + serve │
│  static ELF, no runtime deps (size: state.md)   │
└─────────────────────────────────────────────────┘
```

### Content Layer

Since 3.0.0 `content/` holds groups (`content/<group>/group.toml`), and
each topic is a directory inside a group. Its id is its path,
`<group>/<topic>`, and every surface takes that id. A topic contains:

- `concept.toml` — structured metadata (parsed by the loader; its `id`
  must be its path)
- up to 12 language files (`rust.rs`, `python.py`, `c.c`, `go.go`,
  `typescript.ts`, `shell.sh`, `zig.zig`, `asm_x86_64.s`,
  `asm_aarch64.s`, `openqasm.qasm`, `cyrius.cyr`, `blood.blood`) — each
  tested by `scripts/validate-content.sh` against its native toolchain.
  Blood covers `fundamentals`, `languages`, `systems` and `data`
  so far.

`content/cyrius/` is a group too. Its root holds the Cyrius language
reference and field-notes corpus (CYML format: TOML header + markdown
body, separated by `---`), which has no `concept.toml` and so is not
read as topics: it is consumed by hoosh and human readers. P6's Cyrius
concept topics will be `cyrius/<topic>/`. Layout rules:
[content-grouping.md](../development/content-grouping.md).

See [content-format.md](../development/content-format.md) for the spec.

### Cyrius CLI Layer

```
src/
├── main.cyr           # Entry point — CLI dispatch, the HTTP route
│                      # table, the send_* leaves, and main().
└── vidya_core.cyr     # Domain + JSON layer — language enum, concept
                       # types, registry, TOML loader, hot-reload,
                       # search, compare, code, validate, and the
                       # json_*_response builders. Included by
                       # main.cyr and by both test entry points.

lib/                   # Vendored Cyrius stdlib snapshot (85 entries at
                       # cyrius 6.8.5). Rehydrate with `cyrius lib sync` then
                       # `cyrius deps`. Sandhi and sakshi are the
                       # load-bearing service-layer modules:
├── sandhi.cyr         # HTTP/TLS/discovery service stdlib
├── sakshi.cyr         # Structured tracing. NOT git-pinned as of
                       # vidya 2.8.1 — cyrius folds sakshi into the
                       # stdlib snapshot at 6.5.24, so it is declared
                       # in `[deps] stdlib`. A `[deps.sakshi]` git
                       # block shadow-overrides the folded module.
└── ...                # alloc, str, fmt, vec, hashmap, bayan (the
                       # 6.1.x bundle that absorbed json/toml/base64/
                       # cyml), fnptr, args, regex, net, fs, io, ...

tests/
├── vidya.tcyr         # 230 tests — language enum, TOML loading,
│                      # registry, file discovery, content layout,
│                      # JSON builder goldens, escaping, corpus sweep,
│                      # memory across requests and reloads, hot reload
├── vidya.bcyr         # 12 benchmarks — load_concept, load_all,
│                      # reg_get, search, JSON builders, field escape
├── languages/         # four programs in C, Rust, Blood and Cyrius, for
│                      # scripts/compare_languages.py (BENCHMARKS.md)
└── fixtures/          # json_golden + json_hostile concepts backing
                       # the JSON goldens. They sit outside content/
                       # on purpose: load_all and the content gate
                       # never see them.

fuzz/                  # fuzz_http, fuzz_search, fuzz_toml (.fcyr):
                       # random requests, searches and TOML against
                       # vidya_core.cyr and bayan's parser
```

Build: `cyrius build src/main.cyr build/vidya`. Test: `cyrius test`.
Fuzz: `cyrius fuzz`. Bench: `cyrius bench`.

## Data Flow

### Startup

```
main()
  ├─ alloc_init()          # bump allocator
  ├─ args_init()           # argv table
  ├─ reg_init()            # _reg_entries (vec) + _reg_index (hashmap) + _groups + _content_dir
  ├─ (dispatch help/usage if argc < 2 — does NOT load content)
  ├─ load_all()            # scan_content(): every content/<group>/ with a
  │                        # group.toml, sorted by its `order`; inside each,
  │                        # every <topic>/ with a concept.toml, sorted by
  │                        # name. Parse concept.toml + read each language
  │                        # file, build Concept records, push into
  │                        # _reg_entries, key by id in _reg_index.
  │                        # ~19ms per process start at 77 topics
  │                        # (847 examples; 2.9.3, median of 7). The walk
  │                        # adds ~3 % (3.0.0, `load_all` bench A/B).
  └─ command dispatch      # streq() chain on argv(1)
```

### Per-command (CLI mode)

`list`, `search`, `info`, `compare`, `validate`, `stats`, `gaps`,
`languages` all read from the loaded registry, write to stdout, exit.
The process terminates after one command — registry is freed implicitly
by process teardown.

### Per-request (`serve` mode)

```
cmd_serve(port)
  ├─ inotify_init_watches()                         # IN_NONBLOCK fd,
  │                                                  # one watch per group
  │                                                  # and per topic dir
  └─ sandhi_server_run(INADDR_ANY(), port, &handle_request, 0)
       │       (blocking accept loop — process lifetime)
       │
       └─ handle_request(ctx, cfd, buf, blen)        # one per connection
            ├─ inotify_drain()                       # non-blocking poll;
            │                                         # sets _reload_pending
            ├─ if _reload_pending: do_reload()       # rebuild + swap inline
            ├─ sandhi_server_get_path(buf, blen)
            └─ http_route(cfd, path)                 # streq() chain
                 ├─ /stats       → json_stats_response()
                 ├─ /groups      → json_groups_response()
                 ├─ /list[?group=G] → json_list_response(G or 0)
                 ├─ /languages   → json_languages_response()
                 ├─ /search      → json_search_response(q)
                 ├─ /info/G/T    → json_info_response("G/T")   # rest of the path
                 ├─ /compare     → json_compare_response(X, l1, l2)
                 ├─ /code/G/T/L  → json_code_response("G/T", L)  # last segment = L
                 └─ /gaps        → json_gaps_response()
```

Every JSON builder reads only from `reg_list()` / `reg_get()` /
`vec_get()` — pure in-memory hashmap and vec ops. **No content
file I/O during routing.** The only filesystem touch on the
request path is `inotify_drain` (a non-blocking `read(2)` on a
single fd, returns EAGAIN cheaply when no events are queued)
and, when events are present, `do_reload` (a one-shot rebuild
of the staging registry — see "Hot-reload contract" below).

## Memory-resident corpus contract (P0B-2)

The `serve` command depends on this invariant; document it here so
future edits don't quietly break it.

**Contract.** Per-request handlers read the live registry
(`_reg_entries`, `_reg_index`) and **never load concepts
themselves**. The only mutation point is `do_reload`, called
inline at the top of `handle_request` after `inotify_drain`
detects a content change — see "Hot-reload contract" below.

**What the contract guarantees.**

- Sub-millisecond per-request latency on the no-events path. Measured
  at 2.9.3 (77 topics, server-side from the access log, median of 20):
  `/stats` 39µs, `/compare` 43µs, `/info` 49µs, `/list` 183µs,
  `/search` 430µs, `/code` 852µs (it tokenizes; one run took 2.7ms).
  2.9.2 read 45 / 48 / 53 / 208 / 418 / 911µs; v2.3.5, 20µs–139µs. No TOML parse, no `dir_list`, no
  `read_file` on the hot path.
- Single-threaded vidya means the registry pointer pair
  (`_reg_entries`, `_reg_index`) is observed atomically — a
  request either sees the entire pre-swap registry or the
  entire post-swap one, never half of each.
- All-or-nothing reload. A malformed `concept.toml` mid-reload
  leaves the live registry untouched (verified by smoke test
  in v2.3.6).

**What the contract forbids inside the route handlers
(`http_route` and everything it transitively calls).**

- `dir_list`, `read_file`, `is_dir`, `path_join`, `load_concept`,
  `load_all`, `reg_init`, `reg_add` — none of these on the
  routing path. Reload is the only place new concepts get built;
  routing only reads.
- Mutation of `_reg_entries` / `_reg_index` from inside a route
  handler. The handler observes whatever the most recent
  `do_reload` swapped in.
- Response building allocates through `rq_alloc()`, never bare
  `alloc()`. `handle_request` brackets each request with `rq_enter` /
  `rq_leave`, so the response is built on a growable arena that is
  reset afterwards (2.9.3). A bare `alloc()` here lands on the bump
  heap, which never frees, and accumulates for the life of the
  process. The `rq_arena_flat` test catches it.

**Verified by** `grep -E "read_file|file_read|dir_list|load_concept|fopen|open\(" src/main.cyr src/vidya_core.cyr` over the line range of `http_route` and `json_*_response` — empty match as of 2.8.1 (the builders moved to `src/vidya_core.cyr`; `/code` reads its source from the in-memory `Example`, never from disk). (`handle_request` itself does call `inotify_drain`/`do_reload`, but those are explicitly part of the contract; the prohibition is on the routing branches that follow.) Re-run after any edit to the serve path.

## Hot-reload contract (P0B-4)

Landed in v2.3.6. Replaces the prior "registry is immutable from
serve start" invariant with a controlled mutation point.

**Detection.** `inotify_init_watches()` opens a non-blocking
inotify fd at `cmd_serve` start and adds a watch on `content/`,
each group dir (a topic added or removed) and each topic dir (an
edit), using the same walk as the loader, so `content/cyrius/`'s
reference subtree generates no noise. Mask: `IN_MODIFY | IN_CLOSE_WRITE |
IN_MOVED_FROM | IN_MOVED_TO | IN_CREATE | IN_DELETE` (= 970).

**Drain.** `inotify_drain()` runs at the top of every
`handle_request`. On the no-events path it's a single
`read(2)` returning -EAGAIN — typically sub-microsecond. When
events are present, the drain loop reads until EAGAIN and sets
`_reload_pending = 1`. The drain doesn't parse event records;
"any bytes read" is sufficient to trigger a reload, which is
itself a full re-scan.

**Build.** `build_next_registry()` populates a *staging*
set (`_reg_entries_next`, `_reg_index_next`, `_groups_next`)
by running `scan_content` in strict mode. All-or-nothing: any
group whose `group.toml` fails to load, or topic whose
`concept.toml` fails (including an `id` that is not its path),
aborts the reload, leaves the partial staging set on its arena
(the next reload empties it), and leaves the live registry
untouched. Directories
without a `group.toml` / `concept.toml` are skipped silently,
the same filter `load_all` uses.

**Memory.** Each registry is built on one of two growable arenas
(3.0.1): `reg_scope_open` empties the one the live registry is not on and
routes `alloc()` to it, bayan's `toml_parse` included, and
`reg_arena_flip` makes the other one next once the new registry is live.
So nothing may keep a pointer into the registry from one request to the
next, and whatever must outlive a registry (the read buffer) is allocated
before the scope opens. A reload's log lines and watch paths go on the
request arena. The `reload_memory` test holds both.

**Swap.** `swap_registry()` flips the arenas and makes three pointer
assignments (`_reg_entries`, `_reg_index` and `_groups` take the staging set).
Single-threaded means it's atomic by construction; no barrier
or lock. The next request reads the new pair.

**Re-watch.** After every reload, successful or not, `inotify_init_watches()`
runs again — closes the prior fd and re-adds watches against
the now-current topic set. New topic dirs added by the reload
get watched; deleted ones stop being watched. The init is
idempotent (closes the prior fd first).

**Observability.** Every reload emits a sakshi event:
- `INFO reload OK: <n> topics in <ns>ns (reload #<count>)`
- `WARN reload aborted: a group or concept failed to load (failure #<count>); live registry untouched`

Verified end-to-end at v2.3.6 across five scenarios: baseline,
add a topic dir, remove a topic dir, corrupt a concept.toml
(reload aborts, live registry survives), restore (reload
succeeds). Reload latency: 22–26ms at 77 topics (2.9.3, seven reloads,
median 22ms), from the `reload OK` log line. It was 22–27ms (median 26ms)
at 2.9.2 and 17–22ms at 60 topics.

### Known limits (serve mode)

- **Memory is flat after warm-up** (3.0.1, resident, 80 topics): 12 to
  15 MB at startup, and 23 to 26 MB from the first hot reload on (two
  registries). `/code` takes a stream and a token buffer and grows the
  request arena, and all three keep the size they grew to: 0.2 to 0.7 MB
  after `fundamentals/strings` in Rust, 2 to 6 MB after all 880. The
  kernel's transparent huge pages make these vary from run to run; with
  those off they are 12.1, 23.1, 0.7 and 3.2 to 4.0 MB. The 19 reloads
  after the first added 4 KB at most, and 300 `/code` requests for one
  example and a second round of all 880 nothing. Through 3.0.0 each reload
  left the registry it replaced and each `/code` request its tokenizer
  stream.
- **Single-threaded accept.** Sandhi's `sandhi_server_run`
  serves one connection at a time. Adequate for the local
  agnoshi/hoosh use case; not for public exposure, and it does listen
  on every interface (`INADDR_ANY`). A client that connects and sends
  nothing holds up the others for 30 seconds, sandhi's idle limit.
- **The method is not looked at.** `http_route` gets the path only, so a
  POST, HEAD or DELETE is answered as a GET is, body included. sandhi
  answers a malformed request itself (400, or 413 over 64 KiB), before
  `handle_request` and so without an access-log line.
- **Reload is triggered by the next request, not immediately.**
  Because the drain runs in `handle_request`, content changes
  during an idle period don't reload until the next HTTP hit.
  Acceptable for an interactive dev tool; if "automatic on
  edit" semantics are needed, drive a periodic curl (e.g. a
  10s `curl -s /stats > /dev/null` in another terminal).
- **No partial reload.** A single touched file triggers a full
  re-scan of the whole corpus. ~22ms at 77 topics; not worth optimising until
  topic count crosses ~500.

## Key Design Decisions

1. **CYML for the Cyrius corpus, TOML for concept metadata.**
   `content/cyrius/**` uses CYML (TOML header + markdown body) because
   field-note bodies are long-form prose with code blocks. The
   per-topic `content/<group>/<topic>/concept.toml` files use plain TOML
   because they're pure structured metadata.

2. **Sandhi over hand-rolled HTTP.** Pre-v2.3.0 vidya carried a
   ~270-LOC `lib/http_server.cyr`. v2.3.0 deleted it in favour of
   `lib/sandhi.cyr` (the cyrius 5.7.0 service-boundary stdlib).
   Sandhi handles parsing, query strings, URL decoding, and the
   accept loop; vidya only writes routes.

3. **Memory-resident, not lazy.** `load_all` runs unconditionally
   for every command except `help`/`usage` — even though `list`
   could in theory just glob the directory. The win: every command
   has the same data view, the same latency profile, and the
   `serve` path can re-use the same loader without a code split.

4. **Two files: `src/vidya_core.cyr` + `src/main.cyr`.** Single-file
   until 2.8.1, when the trigger this entry had named actually fired:
   the JSON builders needed testing independently of the serve loop.
   A `tcyr` cannot bind a port, and it could not reach into a file
   whose only entry point is `main()` — so the test suite had been
   re-implementing helpers locally and asserting on the copies, which
   is how the `/info` count bug and the `/search` injection bug both
   shipped. `vidya_core.cyr` now holds everything computable and is
   included by `main.cyr`, `tests/vidya.tcyr`, and `tests/vidya.bcyr`;
   `main.cyr` keeps CLI presentation, the route table, the `send_*`
   leaves, and `main()`. Cyrius compiles in two passes, so include
   order never affects resolution, and DCE strips whatever a given
   entry point does not reach.

5. **TOML keys are bare cstr literals.** Cyrius 5.x stdlib
   `toml_get*` helpers compare via `str_eq_cstr`; passing a `Str`
   silently returns 0 (the v2.3.0 dangling-pointer bug). All
   lookups in `src/vidya_core.cyr` use
   `bayan_toml_get_by_cstr(pairs, "key")`, never a `str_from("key")`
   key. Since bayan 1.11.0 (cyrius 6.7.17) the name says which key
   type it takes, and the bare `toml_get` / `toml_get_sections` are
   deprecated; vidya moved at 2.9.1. See field note
   `stdlib_str_to_cstr_key_migration`.

6. **Sentinel returns, not exceptions.** Cyrius has no
   throw/catch. Every fallible call returns 0 (or -1) and the
   caller checks. `json_compare_response` uses `0` for "topic not
   found" and `0 - 1` for "unknown language" so `http_route` can
   route them to 404 vs 400.

## Consumers

- **agnoshi** — shell uses `vidya search` / `vidya info` for
  programming help responses.
- **hoosh** — LLM consumes `content/` directly (TOML + source) and
  the corpus under `content/cyrius/` for grounded programming advice.
- **Cyrius** — vidya documents compiler patterns being implemented
  in real-time; field notes capture gotchas as they surface.
- **mabda** — vidya documents the GPU patterns mabda implements;
  mabda's field notes feed back into
  `content/cyrius/field_notes/mabda_v3_gpu/`.
- **sandhi** — vidya's HTTP service runs on sandhi (cyrius stdlib).
- **vyakarana** — tokenizes examples for `code` and `/code/...`, and
  snapshots `content/compilers/lexing_and_parsing/<lang>` as its own test corpus
  (vyakarana ADR 0001), so moving that directory affects it.
- **sakshi** — vidya uses sakshi for structured tracing (stderr-only
  profile today).
