# Skills

Skills are bundles of files you upload to Anthropic and then reference by id,
rather than pasting into every prompt. They are an Anthropic-only, beta
feature. OpenAI clients have no skills API.

## Enabling the beta

Skills live behind a beta header. Set it when you construct the client; there
is no `set_beta()`.

```r
library(bond)

chat <- Anthropic(beta = "skills-2025-10-02")

get_beta(chat)
#> [1] "skills-2025-10-02"
```

`get_beta()` reads the header back, dropping empty strings. The value is sent
as `anthropic-beta` on requests that support it.

!> Only `skill_create()` attaches the beta header. `skill_list()`,
`skill_get()` and `skill_delete()` currently send the request without it. If
the API rejects those calls as beta-gated, this is why.

## Creating a skill

Build an `AnthropicSkillCreate` describing the bundle, then upload it.

```r
skill <- AnthropicSkillCreate(
  title = "Company style guide",
  files = list("style.md", "examples.md")
)

created <- skill_create(chat, skill)

created@id
#> [1] "skill_..."
```

`skill_create()` returns an `AnthropicSkill` with the fields the API assigned:

| Property | Meaning |
| --- | --- |
| `@id` | the identifier you use everywhere else |
| `@display_title` | the title you gave it |
| `@latest_version` | the current version string |
| `@source` | where the skill came from |
| `@type` | the object type |
| `@created_at`, `@updated_at` | timestamps |

## Listing, fetching, deleting

```r
skills <- skill_list(chat)          # list of AnthropicSkill

one <- skill_get(chat, created@id)  # a single AnthropicSkill

skill_delete(chat, created@id)      # the parsed API response
```

`skill_get()` and `skill_delete()` take the skill id as a string, not the
`AnthropicSkill` object:

```r
skill_get(chat, skills[[1]]@id)     # correct
skill_get(chat, skills[[1]])        # wrong
```

## Related

Prompt caching is the other way to avoid resending the same context. It is
also Anthropic-only:

```r
chat <- Anthropic() |>
  set_cache_control()               # type = "ephemeral" by default
```
