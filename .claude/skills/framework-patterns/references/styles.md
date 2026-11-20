# Architecture Style Index

Observed: 2026-10-16. Labels are interpretations, not upstream guarantees.
Evidence comes from source-reading summaries; some large files were only partially read.
No upstream tests were executed. CI declarations do not prove passing runs or maintenance quality.
These patterns are alternatives, not a checklist; preserve current project exclusions.

## Task-oriented facade: Ultralytics
[Source](https://github.com/ultralytics/ultralytics/blob/501a59775bd6b2157deb5255792aa3c69c336be0/ultralytics/models/yolo/model.py): `YOLO.task_map`; engine `Model.predict` selects/caches task-specific predictors.
Fit: related tasks sharing an API; avoid a task framework for one direct function.
Extension: pass a compatible predictor class or override the map; a new file is insufficient.
Gap: inherited prediction loop, training internals, and extension execution unverified.

## Multimodal adapter: LLaVA
[Source](https://github.com/haotian-liu/LLaVA/blob/c121f0432da27facab705978f83c4ada465e46fd/llava/model/llava_arch.py): `encode_images` and multimodal preparation connect vision, projector, and language embeddings.
Fit: representation alignment; avoid treating a projector as full backbone integration.
Extension: projector builder uses explicit branches; preserve widths, label masking, and checkpoint contracts.
Gap: training, numerical compatibility, and automated test guarantees unverified.

## Composable execution protocol: LangChain
[Source](https://github.com/langchain-ai/langchain/blob/c088db971097f0f12c7b8c30d473e8dbde09c823/libs/core/langchain_core/runnables/base.py): `RunnableSequence`/`RunnableParallel` compose execution and propagate config/callbacks.
Fit: reusable execution semantics; prefer functions for a small fixed pipeline.
Extension: `RunnableLambda` wraps callables; incremental inputs need appropriate transform/generator implementations.
Gap: default async/stream wrappers do not guarantee native async/incrementality; agents/providers not traced.

## Scheduling/execution separation: vLLM
[Source](https://github.com/vllm-project/vllm/blob/fa75d3456d60a5ffe923818c4b495295675b38e1/vllm/v1/engine/core.py): `EngineCore.step` schedules, executes, handles aborts, and updates outputs.
Fit: concurrent resource contention; avoid serving infrastructure for a local experiment.
Extension: model registry supports class or lazy module/class references; validate weights and execution separately.
Gap: entry-to-core bridge, cache internals, and complete custom-model integration unverified.

## Event-driven application assembly: browser-use Web UI
[Source](https://github.com/browser-use/web-ui/blob/61962296c38a0d064e0ba02c827192b7a81d1819/src/webui/components/browser_use_agent_tab.py): callbacks assemble browser, controller, models, and agent tasks.
Fit: interactive prototypes; shared manager state is not evidence of per-user isolation.
Extension: wire events and configuration for both new and reused agent instances.
Gap: authentication/isolation/cancellation guarantees unverified; inspected test is a manual integration example.

## Orchestration/native-runtime boundary: BitNet
[Source](https://github.com/microsoft/BitNet/blob/0b341e582afbf9e1011f24744b554c96a3477eb5/run_inference.py): Python arguments launch native `llama-cli`; compute resides outside the wrapper.
Fit: specialized compute with measured need; avoid native build complexity without justification.
Extension: distinguish launcher arguments from kernel source/build/runtime-dispatch changes.
Gap: kernels, dependency gitlink, and performance unverified; metric tooling is not a regression threshold.

## Transport adapters/stateful engine: Hindsight
[Source](https://github.com/vectorize-io/hindsight/blob/9a499b1759084a86598eff8af30ed59f7354e76c/hindsight-api-slim/hindsight_api/api/http.py): recall/reflect handlers delegate through context, admission, cancellation, and lifecycle boundaries.
Fit: persistent memory services; avoid database/tenant infrastructure for stateless work.
Extension: inspect the actual transport/extension contract before proposing wiring.
Gap: retain, storage/retrieval internals, extension contracts, and tenant isolation unverified.
