<!-- badges: start -->
<!-- badges: end -->

# bond

Create (secret) agents.

:warning: You're probably looking for [ellmer](https://github.com/tidyverse/ellmer).

<details>
<summary>Rationale</summary>
<p>I'm increasingly being asked to integrate LLMs into my work: applications, pipelines, etc.
must now all feature some form of LLM interaction.</p>

<p>I mainly created this package to further my understanding of LLMs and develop some improvements over {ellmer} (imo).
The code required to integrate {bond} into your own application is lengthier and more complex
than the code required to integrate {ellmer} into your own application
but it's a tool I understand better and allows more control over my interactions with LLMs.</p>
</details>

The code is 100% written by a human, the documentation website is llm-generated.

## Installation

``` r
pak::pak("devOpifex/bond")
```

## Build

Source code in `srcr/`, see [builder](https://github.com/devOpifex/builder).

```
builder -profile prod
```

## Features

- [x] Multi-agent
- [x] Anthropic API
- [x] OpenAI API
- [x] Workflows & orchestration
- [x] Streaming
- [x] Observability
- [x] Parallel queries
- [x] Vision/Image input
- [x] Skills
- [ ] MCP
- [ ] RAG
- [ ] Rate limiting
- [ ] Gemini provider
