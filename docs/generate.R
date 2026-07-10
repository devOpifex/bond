#!/usr/bin/env Rscript
#
# Regenerate docs/api.md from man/*.Rd and docs/recipes/*.md from recipes/*.R.
#
#   Rscript docs/generate.R      # run from the package root
#
# Run this after `builder -profile prod` and `devtools::document()`, otherwise
# the API page reflects the previous NAMESPACE.

`%||%` <- function(a, b) if (is.null(a)) b else a

flatten <- function(x) {
  if (is.list(x)) {
    return(paste0(vapply(x, flatten, character(1)), collapse = ""))
  }
  as.character(x)
}

# Render an Rd node, translating inline markup to markdown.
inline <- function(x) {
  tag <- attr(x, "Rd_tag") %||% ""
  if (tag %in% c("\\code", "\\pkg", "\\env")) {
    return(paste0("`", flatten(x), "`"))
  }
  if (tag == "\\link") {
    return(paste0("[", flatten(x), "](#", tolower(flatten(x)), ")"))
  }
  if (tag == "\\emph") {
    return(paste0("*", flatten(x), "*"))
  }
  if (tag %in% c("\\strong", "\\bold")) {
    return(paste0("**", flatten(x), "**"))
  }
  if (tag == "\\href") {
    return(paste0("[", flatten(x[[2]]), "](", flatten(x[[1]]), ")"))
  }
  if (is.list(x)) {
    return(paste0(vapply(x, inline, character(1)), collapse = ""))
  }
  as.character(x)
}

section <- function(rd, name) {
  tags <- vapply(rd, function(x) attr(x, "Rd_tag") %||% "", character(1))
  i <- which(tags == name)
  if (!length(i)) {
    return(NULL)
  }
  rd[[i[1]]]
}

txt <- function(node) {
  if (is.null(node)) {
    return("")
  }
  collapsed <- paste0(vapply(node, inline, character(1)), collapse = "")
  trimws(gsub("\n{3,}", "\n\n", collapsed))
}

args_md <- function(rd) {
  a <- section(rd, "\\arguments")
  if (is.null(a)) {
    return("")
  }
  items <- Filter(function(x) identical(attr(x, "Rd_tag"), "\\item"), a)
  if (!length(items)) {
    return("")
  }
  rows <- vapply(
    items,
    function(it) {
      sprintf(
        "| `%s` | %s |",
        trimws(flatten(it[[1]])),
        trimws(gsub("\n", " ", txt(it[[2]])))
      )
    },
    character(1)
  )
  paste0(
    "**Arguments**\n\n| Argument | Description |\n| --- | --- |\n",
    paste(rows, collapse = "\n"),
    "\n"
  )
}

rd_to_md <- function(path) {
  rd <- tools::parse_Rd(path)
  name <- trimws(txt(section(rd, "\\name")))
  title <- trimws(txt(section(rd, "\\title")))
  usage <- section(rd, "\\usage")

  out <- c(
    sprintf("### `%s`", name),
    "",
    sprintf("**%s**", title),
    "",
    txt(section(rd, "\\description")),
    ""
  )

  if (!is.null(usage)) {
    out <- c(out, "```r", trimws(flatten(usage)), "```", "")
  }

  a <- args_md(rd)
  if (nzchar(a)) {
    out <- c(out, a, "")
  }

  val <- txt(section(rd, "\\value"))
  if (nzchar(val)) {
    out <- c(out, "**Value**", "", val, "")
  }

  det <- txt(section(rd, "\\details"))
  if (nzchar(det)) {
    out <- c(out, "**Details**", "", det, "")
  }

  paste(c(out, "", "---", ""), collapse = "\n")
}

# Rd basenames in the order they should appear. Unlisted topics land in "Other",
# which is how you notice a new export that has not been filed anywhere.
GROUPS <- list(
  "Clients" = c("Client", "Anthropic", "OpenAI"),
  "Configuration" = c(
    "set_api_key",
    "set_base_url",
    "set_model",
    "set_version",
    "set_max_tokens",
    "set_id",
    "set_name",
    "set_description",
    "set_options",
    "set_system",
    "set_thinking",
    "set_cache_control",
    "get_beta"
  ),
  "Messages" = c(
    "Message",
    "add",
    "get_messages",
    "set_messages",
    "clear_messages",
    "Image",
    "read_image",
    "as_base64",
    "get_mime_type"
  ),
  "Requests" = c("send", "run", "stream", "StreamResponse"),
  "Tools" = c(
    "Tool",
    "Schema",
    "Property",
    "tool_call",
    "tool_calls",
    "tool_call_reject",
    "tool_choice",
    "tool_get",
    "ResponseItem",
    "ResponseItemText",
    "ToolResponse"
  ),
  "Responses" = c(
    "AnthropicResponseText",
    "AnthropicResponseTextChunk",
    "AnthropicResponseThinking",
    "AnthropicResponseThinkingChunk",
    "AnthropicResponseToolCall",
    "AnthropicResponseToolCalled",
    "AnthropicResponseToolRejected",
    "AnthropicResponseDone",
    "AnthropicResponseError",
    "is_anthropic_response_check",
    "OpenAIResponseText",
    "OpenAIResponseToolCall",
    "OpenAIResponseToolRejected",
    "is_openai_response"
  ),
  "Structured output" = c("set_structured_output", "set_output_config"),
  "Batch" = c(
    "batch",
    "BatchResponse",
    "BatchStreamResponse",
    "AnthropicBatchResponse"
  ),
  "Orchestration" = c(
    "Orchestrator",
    "Function",
    "set_entry_point",
    "set_orchestrator"
  ),
  "Skills" = c(
    "skill_create",
    "skill_list",
    "skill_get",
    "skill_delete",
    "Skill",
    "SkillCreate",
    "AnthropicSkill",
    "AnthropicSkillCreate"
  ),
  "Observability" = c("usage", "store", "serialise")
)

rd_files <- list.files("man", pattern = "\\.Rd$", full.names = TRUE)
stems <- tools::file_path_sans_ext(basename(rd_files))
names(rd_files) <- stems

seen <- character()
body <- c(
  "# API reference",
  "",
  "<!-- Generated by docs/generate.R - do not edit by hand. -->",
  ""
)

for (g in names(GROUPS)) {
  members <- intersect(GROUPS[[g]], stems)
  if (!length(members)) {
    next
  }
  seen <- c(seen, members)
  body <- c(body, sprintf("## %s", g), "")
  for (m in members) {
    body <- c(body, rd_to_md(rd_files[[m]]))
  }
}

other <- setdiff(stems, seen)
if (length(other)) {
  body <- c(body, "## Other", "")
  for (m in sort(other)) {
    body <- c(body, rd_to_md(rd_files[[m]]))
  }
}

writeLines(body, "docs/api.md")
message("wrote docs/api.md (", length(stems), " topics, ", length(other), " ungrouped)")

# Each recipes/*.R becomes docs/recipes/<name>.md. A leading `#'` block, if
# present, is lifted out as prose and the remainder becomes a code fence.
dir.create("docs/recipes", showWarnings = FALSE, recursive = TRUE)

titleise <- function(x) {
  x <- gsub("-", " ", x)
  paste0(toupper(substring(x, 1, 1)), substring(x, 2))
}

recipes <- list.files("recipes", pattern = "\\.R$", full.names = TRUE)
index <- c(
  "# Recipes",
  "",
  "Complete, runnable scripts from the package's `recipes/` directory.",
  "Each needs an API key in the environment, see",
  "[Install and set up](/guides/get-started.md).",
  ""
)

for (f in recipes) {
  stem <- tools::file_path_sans_ext(basename(f))
  lines <- readLines(f, warn = FALSE)

  is_doc <- startsWith(lines, "#'")
  lead <- if (length(is_doc) && is_doc[1]) {
    cumsum(!is_doc) == 0
  } else {
    rep(FALSE, length(lines))
  }
  prose <- sub("^#' ?", "", lines[lead])
  code <- lines[!lead]

  # recipes/ scripts load the package under development; readers use library().
  code <- sub("^devtools::load_all\\(\\)$", "library(bond)", code)
  code <- code[cumsum(nzchar(code)) > 0]

  md <- c(
    sprintf("# %s", titleise(stem)),
    "",
    prose,
    "",
    sprintf(
      "> Source: [`recipes/%s.R`](https://github.com/devOpifex/bond/blob/master/recipes/%s.R)",
      stem,
      stem
    ),
    "",
    "```r",
    code,
    "```",
    ""
  )
  writeLines(md, file.path("docs/recipes", paste0(stem, ".md")))
  index <- c(index, sprintf("- [%s](/recipes/%s.md)", titleise(stem), stem))
}

writeLines(index, "docs/recipes/README.md")
message("wrote ", length(recipes), " recipe pages")
