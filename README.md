# Expectation Management in Humans and LLMs

Code, stimuli, and results accompanying **Menashe, B., Drake, A., & Ben-Shachar, M. (2026)**, [*Expectation management in humans and LLMs*](https://doi.org/10.1038/s41598-026-62526-y), *Scientific Reports*, 16, 33306.

Full data, prompts, and supplementary materials are archived on OSF: **[osf.io/qf9gs/overview](https://osf.io/qf9gs/overview)**

## Overview

Mirative markers (e.g., *"surprisingly"*) explicitly signal a violation of expectations. We compare human and LLM sensitivity to mirative markers across two core paradigms plus adversarial framing and vocabulary controls:

### 1. Part 1 — Next-Token Probability & Entropy Calibration (`Part 1 - Sentence completion/`)
- **Handcrafted sentence completions:** Measured full-vocabulary next-token Shannon entropy and top-10K token probability shifts across **6 base LLMs** (`Llama-3-8B/70B`, `Llama-3.1-8B/70B`, `Llama-3.2-1B/3B`) against human sentence completions across 30 fragments, plus **46 supplementary mirative markers** (`Llama-3.1-8B`). Mirative markers reduce probability mass on the top 10–20 predictions and increase overall next-token entropy.
- **Window of altered expectations (*Provo* corpus):** Evaluated **1,365 incremental sentence fragments** from 30 passages (`Llama-3.1-8B`), mapping a 2-sentence / 5–40 word window of elevated entropy via LOESS and linear mixed-effects models across distance, part-of-speech, and contextual constraint.

![Next-token entropy & probability shift](figures/fig1_entropy.png)

![Window of altered expectations across Provo passages](figures/fig2_window.png)

### 2. Part 2 — Mirative Polarity Selection Benchmark & Bias Diagnostics (`Part 2 - Mirative polarity selection/`)
- **Benchmark:** Tested **9 instruction-tuned / chat LLMs** (`Llama-3-8B-Instruct`, `Llama-3.1-8B-Instruct`, `Llama-3.2-1B/3B-Instruct`, `GPT-3.5`, `GPT-4/4-0613`, `GPT-4o/4o-mini`) against human raters on **1,000 natural-discourse sentence pairs** from the *Discovery* corpus (*"surprisingly"* vs. *"unsurprisingly"*).
- **Results:** `GPT-4o` (`84.8%`) exceeded mean human accuracy (`75.5% ± 1%`, range `46.7%–90%`, Gwet's AC1 = `0.376`) and approached top human performance.
- **Ablations & Bias Diagnostics:** Evaluated surface-feature/shortcut controls (sentence length, `Llama-3-8B` perplexity, embedding similarity), single-sentence / shuffled-pair ablations (`S1_only`, `S2_only`, `shuffle`), and logistic mixed-effects models exposing **prior-label biases** (`Llama` mirative preference, `GPT-4` anti-mirative preference) and **choice-order biases** (first- vs. last-choice preference).

![Mirative polarity selection benchmark](figures/fig3_benchmark.png)

### 3. Supplementary — Common Sense & Vocabulary Controls (`Supp - Common sense & Vocabulary/`)
- Evaluates adversarial single-token framing effects on *Com2Sense* alongside a lexical vocabulary control across `Llama-3/3.1-8B-Instruct`, `GPT-3.5`, `GPT-4`, and `GPT-4o`.

## Conference Poster (COSYNE)

[Download Full-Resolution COSYNE Poster (PDF)](poster/COSYNE_Poster_Menashe_et_al.pdf)

[![COSYNE Conference Poster](figures/cosyne_poster_preview.png)](poster/COSYNE_Poster_Menashe_et_al.pdf)

## Repository Structure

```text
├── Part 1 - Sentence completion/
│   ├── Handcrafted sentences/            # Human & 6 Llama base-model cloze scripts + data
│   ├── Provo sentence/                   # 1,365-fragment entropy window scripts + data
│   └── Supplementary analysis - all markers/ # 46-marker follow-up scripts + data
├── Part 2 - Mirative polarity selection/ # 1,000-pair benchmark, ablations, & bias diagnostics
├── Supp - Common sense & Vocabulary/     # Com2Sense framing & vocabulary control experiments
├── poster/                               # COSYNE conference poster (PDF)
└── figures/                              # Publication figures (Fig. 1–3) & poster preview
```

> **Note on large files:** `Part 1 - Sentence completion/Provo sentence/data/cloze_provo_LLAMA3_8B.csv` (~180 MB) is omitted from this repository due to GitHub's 100 MB file-size limit and is available in full on [OSF](https://osf.io/qf9gs/overview).

## Citation

> Menashe, B., Drake, A., & Ben-Shachar, M. (2026). Expectation management in humans and LLMs. *Scientific Reports*, 16, 33306. https://doi.org/10.1038/s41598-026-62526-y
