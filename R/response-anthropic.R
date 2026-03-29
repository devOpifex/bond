AnthropicResponseToolCall <- S7::new_class(
  "AnthropicResponseToolCall",
  parent = StreamResponse,
  properties = list(
    id = S7::class_character,
    name = S7::class_character,
    input = S7::class_any
  )
)

AnthropicResponseToolCalled <- S7::new_class(
  "AnthropicResponseToolCalled",
  parent = StreamResponse,
  properties = list(
    call = AnthropicResponseToolCall,
    result = S7::class_any
  )
)

AnthropicResponseText <- S7::new_class(
  "AnthropicResponseText",
  parent = StreamResponse,
  properties = list(
    text = S7::class_character
  )
)

AnthropicResponseTextChunk <- S7::new_class(
  "AnthropicResponseTextChunk",
  parent = StreamResponse,
  properties = list(
    text = S7::class_character
  )
)

AnthropicResponseThinking <- S7::new_class(
  "AnthropicResponseThinking",
  parent = StreamResponse,
  properties = list(
    thinking = S7::class_character,
    signature = S7::class_character
  )
)

AnthropicResponseThinkingChunk <- S7::new_class(
  "AnthropicResponseThinkingChunk",
  parent = StreamResponse,
  properties = list(
    thinking = S7::class_character
  )
)

AnthropicResponseDone <- S7::new_class(
  "AnthropicResponseDone",
  parent = StreamResponse,
  properties = list(
    message = Message,
    stop_reason = S7::class_character
  )
)

AnthropicResponseError <- S7::new_class(
  "AnthropicResponseDone",
  parent = StreamResponse,
  properties = list(
    type = S7::class_character,
    message = S7::class_character
  )
)

is_anthropic_response_tool_call <- function(x) {
  S7::S7_inherits(x, AnthropicResponseToolCall)
}

is_anthropic_response_tool_called <- function(x) {
  S7::S7_inherits(x, AnthropicResponseToolCalled)
}

is_anthropic_response_text <- function(x) {
  S7::S7_inherits(x, AnthropicResponseText)
}

is_anthropic_response_text_chunk <- function(x) {
  S7::S7_inherits(x, AnthropicResponseTextChunk)
}

is_anthropic_response_done <- function(x) {
  S7::S7_inherits(x, AnthropicResponseDone)
}

is_anthropic_response_thinking <- function(x) {
  S7::S7_inherits(x, AnthropicResponseThinking)
}

is_anthropic_response_thinking_chunk <- function(x) {
  S7::S7_inherits(x, AnthropicResponseThinkingChunk)
}

add_input <- S7::new_generic("add_input", "x")

S7::method(add_input, AnthropicResponseToolCall) <- function(x, input) {
  x@input <- paste0(x@input, input)
  invisible(x)
}

add_text <- S7::new_generic("add_text", "x")

S7::method(add_text, AnthropicResponseText) <- function(x, text) {
  x@text <- paste0(x@text, text)
  invisible(x)
}

add_thinking <- S7::new_generic("add_thinking", "x")

S7::method(add_thinking, AnthropicResponseThinking) <- function(x, thinking) {
  x@thinking <- paste0(x@thinking, thinking)
  invisible(x)
}

S7::method(tool_call, list(Client, AnthropicResponseToolCall)) <- function(
  x,
  tool
) {
  for (t in x@tools) {
    if (t@name != tool@name) {
      next
    }
    called <- .tool_call(t@handler, tool@input)
    res <- AnthropicResponseToolCalled(tool, called)
    add(x, res)
    return(res)
  }
}

S7::method(serialise, AnthropicResponseText) <- function(x) {
  list(type = "text", text = x@text)
}

S7::method(serialise, AnthropicResponseToolCall) <- function(x) {
  list(type = "tool_use", id = x@id, name = x@name, input = x@input)
}

S7::method(serialise, AnthropicResponseThinking) <- function(x) {
  list(type = "thinking", thinking = x@thinking, signature = x@signature)
}
