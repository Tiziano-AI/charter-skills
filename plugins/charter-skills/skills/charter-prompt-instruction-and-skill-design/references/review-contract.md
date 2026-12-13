# Blinded review of prompt candidates

For a close choice, give each reviewer the same complete candidates and
governing question without authors, other verdicts, emerging rankings or
an expected winner. Compare drafts of similar length or flag the difference:
a preference for detail can look like a preference for the longer prompt's
instructions. Keep the actual candidates intact.

When the person has made a reviewer from a different model family available,
use it to reduce preference for the author's own text. Opaque labels cannot
hide a recognizable style or remove the instructions a judge works under.
When these controls aren't available, give the text-based assessment with
its limits, including whether you wrote a candidate.

## Packet helper

The manifest is a JSON object with a nonempty `question` and at least two
`variants`. Each variant has a unique private `id` and exactly one of `path`
or `text`; paths are relative to the manifest. Any other variant fields, such
as `source` or `author`, stay in the private mapping. An optional `top_n` adds
a ranking of that many candidates to the requested answer.

```json
{
  "question": "Which prompt makes the extractor keep table structure on scanned invoices?",
  "variants": [
    {"id": "baseline", "path": "baseline.md"},
    {"id": "rewrite", "path": "rewrite.md", "author": "drafted in this session"}
  ]
}
```

The [packet builder](../scripts/build_blind_packet.py) needs Python 3 and only
its standard library. Run this command from the package directory that holds
the loaded `SKILL.md`, with the paths to your manifest and private output
directory:

```sh
python3 scripts/build_blind_packet.py "/absolute/path/to/manifest.json" --output-dir "/absolute/path/to/prompt-review"
```

The helper shuffles the candidates under opaque labels (`C1`, `C2`, ...) and
writes `review-packet-1.md` and `review-packet-2.md`, which list the same
labels in opposite orders, plus the private `mapping.json`. With two
candidates the second packet swaps them. With three or more, reversal moves
every candidate except the center candidate when the count is odd; only the
two original end candidates are ever read first. The pair of packets therefore
does not balance every candidate across positions. Narrow to the two finalists
and review that pair in both orders before calling a preference. `--orders 1`
writes only the first packet; `--seed` makes the shuffle reproducible. Each
packet states the governing question and the answer it asks for: the
recommended candidate or a coherent synthesis, the decisive language, its
strongest plausible failure, and what makes the nearest alternative lose. The
helper creates each output exclusively, refusing existing files or symlinks,
and rejects duplicate candidate text. If a later output cannot be created, the
earlier files can survive as a partial packet set; use a new output directory
rather than retrying into it. It reads UTF-8 with universal newlines, so the
hashes in the mapping describe the decoded text; keep the source files when
byte identity matters.

Give each packet to a separate fresh reviewer context, or to the same judge in
two fresh contexts. Neither context sees the other packet or its verdict.
Rereading the reverse order in the same context does not test position in
isolation. Two fresh contexts on the same model still share its biases.
Keep the mapping from every reviewer. It records the labels, private ids and
metadata, candidate hashes, packet hashes and orders, and the seed.

## Integrating the reviews

Read the two orders together. Agreement supports a preference that survived
this order check, not its correctness. A flip leaves the preference unresolved.
It doesn't establish a tie: the candidates may be close, the criterion
unclear, or the judge sensitive to position or ordinary sampling variation.
Inspect the reasons against the governing question. A direct trial or expert
judgment may settle more than additional verdicts. Integrate the substance of
disagreement, such as a different assumption or failure mode, instead of
tallying first places. A review that did not finish contributes no verdict.

Several personas in one context are one review. Record any contamination,
such as a reviewer that saw another review, where it changes how much
independence can be claimed.
