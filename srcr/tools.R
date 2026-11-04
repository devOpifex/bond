#' Property
#'
#' An S7 class representing a property of a schema.
#'
#' @param name The name of the property.
#' @param type The type of the property.
#' @param description The description of the property.
#' @param enum Allowed values of the property.
#' @param items A [Property] describing the elements, when `type` is `"array"`.
#' @param properties A list of [Property] objects, when `type` is `"object"`.
#' @param required Names of required nested properties, when `type` is
#'   `"object"`.
#'
#' @name Property
#'
#' @export
Property <- S7::new_class(
  "Property",
  package = "bond",
  properties = list(
    name = S7::class_character,
    type = S7::class_character,
    description = S7::class_character,
    enum = S7::class_atomic,
    items = S7::class_any,
    properties = S7::class_list,
    required = S7::class_character
  ),
  validator = function(self) {
    if (length(self@items) && !S7::S7_inherits(self@items, Property)) {
      return("@items must be a Property")
    }

    is_prop <- vapply(self@properties, S7::S7_inherits, logical(1), Property)
    if (!all(is_prop)) {
      return("@properties must be a list of Property objects")
    }
  }
)

#' Schema
#'
#' An S7 class representing a schema.
#'
#' @param type The type of the schema.
#' @param properties The properties of the schema.
#' @param required The required properties of the schema.
#'
#' @name Schema
#'
#' @export
Schema <- S7::new_class(
  "Schema",
  package = "bond",
  properties = list(
    type = S7::class_character,
    properties = S7::class_list,
    required = S7::class_list
  )
)

#' Tool
#'
#' An S7 class representing a tool.
#'
#' @param name The name of the tool.
#' @param description The description of the tool.
#' @param schema The schema of the tool.
#' @param handler The handler of the tool.
#'
#' @name Tool
#'
#' @export
Tool <- S7::new_class(
  "Tool",
  package = "bond",
  properties = list(
    name = S7::class_character,
    description = S7::class_character,
    schema = Schema,
    handler = S7::class_any
  ),
  validator = function(self) {
    if (!is.function(self@handler)) {
      return("@handler must be a function")
    }
  }
)

#' Tool Choice
#'
#' Control whether, and which, tools the model may call. The accepted values of
#' `method` follow each provider's own API.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param ... Passed to methods. All methods take `method`, the way the model
#'   should choose a tool: on [Anthropic] one of `"auto"` (the default),
#'   `"any"`, `"tool"` or `"none"`; on [OpenAI] one of `"auto"` (the default),
#'   `"none"`, `"required"` or `"function"`. Both take `name`, the tool to
#'   force, required when `method` is `"tool"` ([Anthropic]) or `"function"`
#'   ([OpenAI]) and an error otherwise. [Anthropic] also takes
#'   `disable_parallel_tool_use`, which caps the model at one tool call per
#'   turn and is not valid when `method` is `"none"`.
#'
#' @details
#' Forcing a tool - `"any"` or `"tool"` on Anthropic, `"required"` or
#' `"function"` on OpenAI - makes the model call a tool on every turn. [run()]
#' would therefore never terminate, and errors if a forced choice is set. Drive
#' the loop yourself with [send()] and [tool_call()] instead.
#'
#' @return The client, invisibly.
#'
#' @export
tool_choice <- S7::new_generic("tool_choice", "x")

# Is a forced tool choice set? Consulted by run(), which cannot terminate under
# one. Provider methods live beside their tool_choice() method.
.tool_choice_forced <- S7::new_generic(".tool_choice_forced", "x")

S7::method(.tool_choice_forced, Client) <- function(x) FALSE

.abort_forced_tool_choice <- function() {
  stop(
    "`run()` cannot be used with a forced `tool_choice`: the model calls a ",
    "tool on every turn, so `run()` never terminates.\n",
    "Set `tool_choice(x, \"auto\")`, or drive the loop yourself with `send()` ",
    "and `tool_call()`.",
    call. = FALSE
  )
}

S7::method(serialise, list(Client, Property)) <- function(client, x) {
  out <- list(type = x@type)

  if (length(x@description)) {
    out$description <- x@description
  }

  if (length(x@enum)) {
    out$enum <- as.list(x@enum)
  }

  if (length(x@items)) {
    out$items <- serialise(client, x@items)
  }

  if (length(x@properties)) {
    out$properties <- .serialise_properties(client, x@properties)
  }

  if (length(x@required)) {
    out$required <- as.list(x@required)
  }

  out
}

.serialise_properties <- function(client, properties) {
  out <- lapply(properties, \(p) serialise(client, p))
  names(out) <- vapply(properties, \(p) p@name, character(1))
  out
}

S7::method(serialise, list(Client, Tool)) <- function(client, x) {
  tool <- list(
    name = x@name,
    description = x@description,
    input_schema = list(
      type = x@schema@type,
      properties = .serialise_properties(client, x@schema@properties),
      required = x@schema@required
    )
  )

  invisible(tool)
}

#' Tool Get
#'
#' A S7 generic for getting a tool.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param tool The name of the tool to get.
#' @param ... ignored
#'
#' @export
tool_get <- S7::new_generic("tool_get", c("x", "tool"))

S7::method(tool_get, list(Client, S7::class_character)) <- function(
  x,
  tool
) {
  for (t in x@tools) {
    if (t@name != tool) {
      next
    }
    return(t)
  }
}

#' Tool Call
#'
#' A S7 generic for calling a tool.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param tool The name of the tool to call.
#' @param ... Additional arguments.
#'
#' @details It does not add the tool call to the client, but returns the
#'   response from the tool call. You can use [add] to add the response to
#'   the client. This is to allow human-in-the-loop interactions.
#'
#' @export
tool_call <- S7::new_generic("tool_call", c("x", "tool"))

S7::method(tool_call, list(Client, S7::class_character)) <- function(
  x,
  tool,
  arguments
) {
  for (t in x@tools) {
    if (t@name != tool) {
      next
    }
    return(.tool_call(t@handler, arguments))
  }
}

#' Call Multiple Tools
#'
#' Call several tools, in order.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param tools A list of tool calls, as returned by the provider.
#' @param ... Passed to methods.
#'
#' @return A list of tool results, one per element of `tools`.
#'
#' @seealso [tool_call] to call a single tool.
#'
#' @export
tool_calls <- S7::new_generic("tool_calls", c("x", "tools"))

S7::method(tool_calls, list(Client, S7::class_list)) <- function(x, tools, ...) {
  lapply(tools, \(tool) tool_call(x, tool))
}

.tool_call <- function(handler, arguments = list()) {
  result <- tryCatch(do.call(handler, arguments), error = \(e) e)
  response_force(result)
}

#' Reject a tool call
#'
#' A S7 generic for rejecting a tool call.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param tool The name of the tool to call.
#' @param ... Additional arguments.
#'
#' @export
tool_call_reject <- S7::new_generic("tool_call_reject", c("x", "tool"))
