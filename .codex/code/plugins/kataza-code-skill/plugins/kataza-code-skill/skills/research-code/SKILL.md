---
name: research-code
description: Implement and review research repositories for VLM compression, CAGE, UAP, discrete compression distributions, and surrogate backward methods while preserving experiment semantics and reproducibility.
---

# Research code workflow

Use this workflow for CAGE, VisionZip, DivPrune, ToMe, SCMerge, PrunMerge, UAP, Gibbs/EBM compression distributions, and RL backward projection experiments.

## Procedure

1. Identify the model, vision encoder, compressor, attacker, dataset, target construction, budget, epsilon, steps, seed, and evaluation judge.
2. Trace the actual forward graph and explicitly mark hard selection, partition, merge, or truncation operations.
3. If a surrogate backward is introduced, verify that the forward output remains the real compressor output and only the gradient route changes.
4. Keep source image, target image, adversarial image, compressed output, and language-model response as separate artifacts.
5. Record whether a loss is pixel-space, CLIP-space, compressor-output-space, language-response-space, or distribution-space.
6. Preserve sample identity and position labels when the modeled object is a complete compressed matrix rather than an isolated token selection.
7. Add checks for budget, retained ratio, matrix shape, assignment shape, Sinkhorn normalization, and residual-mixture coefficients.
8. Compare against a native-backward baseline and a no-attack baseline before interpreting a gain.
9. Report failed judges, skipped samples, and unsupported compressor cases separately from the main metrics.

## Interpretation rules

- Do not claim that a compressor repairs an attack merely because a particular ranking flip fails.
- Do not treat merge behavior as independent token selection unless the implementation proves that equivalence.
- Distinguish optimization success, transfer success, and language-model task success.
- Preserve the exact configuration used to produce every plotted number.
