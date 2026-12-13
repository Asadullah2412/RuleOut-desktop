# RuleOut — Desktop

<p align="center">
  <strong>Evidence-Grounded Pediatric Clinical Intelligence</strong>
  <br />
  A local-first clinical decision support assistant, designed to work offline.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platform-Windows%20Desktop-536878?style=flat-square" />
  <img src="https://img.shields.io/badge/AI-Local%20Inference-536878?style=flat-square" />
  <img src="https://img.shields.io/badge/RAG-Hybrid%20Retrieval-536878?style=flat-square" />
  <img src="https://img.shields.io/badge/Status-Under%20Development-orange?style=flat-square" />
</p>

---

## Overview

**RuleOut** is an offline-first pediatric clinical intelligence assistant designed to help healthcare professionals explore clinical cases and access relevant medical knowledge through natural language.

Instead of relying entirely on cloud-based AI services, RuleOut brings the retrieval pipeline, language model, and application backend onto the local machine.

The goal is to provide an evidence-grounded workflow where clinicians can interact with a local knowledge base, retrieve relevant medical literature, and receive structured AI-generated responses with supporting references.

The desktop application is being developed around a local AI architecture, with privacy, accessibility, and control over clinical data as core design principles.

## Core Features

- **Offline-first architecture** — designed to operate without requiring external AI APIs or an internet connection at runtime.
- **Local LLM inference** — powered by Gemma 4 E2B through Google's LiteRT-LM runtime.
- **Retrieval-Augmented Generation (RAG)** — retrieves relevant information from a locally stored medical knowledge base.
- **Agentic RAG** — evolving beyond single-pass retrieval towards a controlled, multi-step reasoning and tool-execution workflow.
- **Evidence-grounded responses** — connects generated answers to retrieved knowledge sources.
- **Local knowledge storage** — uses ChromaDB for persistent vector storage and semantic retrieval.
- **Desktop interface** — Flutter-based application backed by a local Python API.

## Architecture

```text
                  Flutter Desktop
                        |
                        v
                Local FastAPI Backend
                        |
                        v
                LangGraph Orchestrator
                        |
             +----------+----------+
             |          |          |
             v          v          v
          Retriever  Evidence   Clinical
             |        Checker    Tools
             v          |          |
          ChromaDB      |          |
             |          |          |
             +----------+----------+
                        |
                        v
                 Local LLM Runtime
                     LiteRT-LM
                        |
                        v
                Gemma 4 E2B IT
                        |
                        v
              Structured Response
                        |
                        v
                 Flutter Desktop
```

*Architecture represents the intended desktop workflow; individual agent tools and integrations are being developed.*

## Technology Stack

| Component | Technology |
| --- | --- |
| Desktop application | Flutter |
| Backend API | Python, FastAPI |
| Agent orchestration | LangGraph |
| Retrieval pipeline | LangChain |
| Vector database | ChromaDB |
| Embedding model | BAAI/bge-small-en-v1.5 |
| Local language model | Gemma 4 E2B IT |
| Inference runtime | Google LiteRT-LM |

## Local AI Model

RuleOut uses:

**[Gemma 4 E2B IT — LiteRT-LM](https://huggingface.co/litert-community/gemma-4-E2B-it-litert-lm)**

Repository: `litert-community/gemma-4-E2B-it-litert-lm`

The model is packaged in LiteRT-LM format for local inference and deployment across supported platforms.

Why this model?

- Lightweight architecture intended for on-device inference.
- Local execution without depending on hosted inference APIs.
- Support for function-calling workflows through LiteRT-LM.
- Up to 32K context length according to the model card.
- Potential for domain adaptation through compatible fine-tuning and model conversion workflows.

The longer-term goal is to explore pediatric-domain customization while retaining a compact, locally deployable model.

## Retrieval-Augmented Generation

RuleOut uses a local vector database to retrieve relevant information from its medical knowledge base.

Current retrieval foundation:

- Medical document extraction and preprocessing.
- Embedding generation using `BAAI/bge-small-en-v1.5`.
- Persistent vector storage using ChromaDB.
- Semantic similarity search.
- Retrieved document content and metadata passed into the generation pipeline.

The existing knowledge base contains **11,489 indexed chunks**.

The next stage is to expand this foundation into a controlled agentic workflow, where the system can decide when to retrieve additional evidence, inspect results, and produce a grounded response.

## Project Structure

```text
RuleOut-Desktop/
│
├── lib/
│   ├── main.dart
│   ├── screens/
│   ├── widgets/
│   └── services/
│
├── backend/
│   ├── main.py
│   ├── routers/
│   ├── services/
│   ├── agents/
│   ├── retrieval/
│   └── chroma_db/
│
├── models/
│   └── gemma-4-E2B-it.litertlm
│
├── knowledge_base/
│
├── requirements.txt
└── README.md
```

*Illustrative target structure; adjust paths to match the actual repository.*

<!-- ## Development Roadmap

- [x] Flutter desktop application foundation
- [x] FastAPI backend foundation
- [x] Local ChromaDB persistence
- [x] Medical document indexing
- [x] Semantic retrieval pipeline
- [x] Local embedding model integration
- [ ] Gemma 4 E2B integration through LiteRT-LM
- [ ] End-to-end offline desktop inference
- [ ] LangGraph agent orchestration
- [ ] Controlled retrieval and evidence-validation tools
- [ ] Structured clinical response generation
- [ ] Local model customization and fine-tuning workflow
- [ ] Desktop packaging and installation
- [ ] Clinical validation and pediatrician feedback -->

## Clinical Safety

RuleOut is being developed as a **clinical decision support tool**, not as a replacement for professional medical judgment.

AI-generated information may be incomplete or incorrect. Outputs must be evaluated against reliable clinical sources and reviewed by qualified healthcare professionals before being used in clinical decisions.

Clinical validation, evidence traceability, uncertainty handling, and appropriate human oversight are essential parts of the project.

## Project Vision

The long-term vision is to build a self-contained clinical intelligence environment that can run locally, retrieve relevant medical evidence, and assist clinicians through a transparent, tool-driven AI workflow.

**No cloud dependency. No mandatory external inference API. Local control over the knowledge base and inference pipeline.**

---

<p align="center">
  Built independently with a focus on Python, AI systems, retrieval engineering, and local inference.
  <br />
  <strong>RuleOut — Evidence grounded. Locally powered.</strong>
</p>
