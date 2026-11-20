---
name: ml-experiment
description: Implement and verify reproducible Python or PyTorch research code with Conda environments, configuration files, checkpoints, metrics, and controlled GPU execution.
---

# ML experiment workflow

Use this workflow when changing model code, attack code, token compression, training loops, evaluation scripts, or research data pipelines.

## Procedure

1. Identify the environment, Python version, model checkpoint, dataset split, device, seed, and output directory.
2. Trace the data path from input image or batch through encoder, compressor, model, loss, optimizer, and metrics.
3. Preserve the distinction between hard forward behavior and any surrogate backward or auxiliary training path.
4. Keep experiment parameters in a structured config rather than hidden constants.
5. Make random seeds, batch order, precision, device placement, and checkpoint loading explicit.
6. Log the configuration hash, code revision, dataset subset, model identifier, and metrics for every run.
7. Validate on a small deterministic subset before launching a long GPU job.
8. Add a regression check for tensor shapes, dtype/device, gradients, metric ranges, and checkpoint compatibility.
9. Do not overwrite an existing run directory; create a new run ID or require an explicit resume mode.

## Research-specific checks

- distinguish clean, robust, targeted, and untargeted metrics;
- record judge failures separately from wrong predictions;
- verify compression budget and retained-token ratio;
- check that the intended compressor is actually active;
- compare baseline and attacked paths with matched seeds and samples;
- preserve intermediate artifacts needed for later figure and paper generation.
