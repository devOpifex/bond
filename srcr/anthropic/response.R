#' Anthropic Response Tool Call
#'
#' An S7 class representing a tool call response from the Anthropic API,
#' inheriting from [StreamResponse].
#'
#' @param id The ID of the tool call.
#' @param name The name of the tool call.
#' @param input The input of the tool call.
#'
#' @name AnthropicResponseToolCall
#'
#' @export
AnthropicResponseToolCall <- S7::new_class(
  "AnthropicResponseToolCall",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    id = S7::class_character,
    name = S7::class_character,
    input = S7::class_any
  )
)

#' Anthropic Response Tool Called
#'
#' An S7 class representing a tool called response from the Anthropic API,
#' inheriting from [StreamResponse].
#'
#' @param call The tool call, an [AnthropicResponseToolCall] object.
#' @param result The result of the tool call.
#'
#' @name AnthropicResponseToolCalled
#'
#' @export
AnthropicResponseToolCalled <- S7::new_class(
  "AnthropicResponseToolCalled",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    call = AnthropicResponseToolCall,
    result = S7::class_any
  )
)

#' Anthropic Response Tool Call Rejected
#'
#' An S7 class representing a tool called rejection response,
#' inheriting from [StreamResponse].
#'
#' @param call The tool call, an [AnthropicResponseToolCall] object.
#' @param content Content of the rejection.
#'
#' @name AnthropicResponseToolRejected
#'
#' @export
AnthropicResponseToolRejected <- S7::new_class(
  "AnthropicResponseToolRejected",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    call = AnthropicResponseToolCall,
    content = S7::class_character
  ),
  constructor = function(call, content = "User rejected the tool call") {
    S7::new_object(
      StreamResponse,
      call = call,
      content = content
    )
  }
)

#' Anthropic Response Text
#'
#' An S7 class representing a text response from the Anthropic API,
#' inheriting from [StreamResponse].
#'
#' @param text The text of the response.
#'
#' @name AnthropicResponseText
#'
#' @export
AnthropicResponseText <- S7::new_class(
  "AnthropicResponseText",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    text = S7::class_character
  )
)

#' Anthropic Response Text Chunk
#'
#' An S7 class representing a text chunk response from the Anthropic API,
#' inheriting from [StreamResponse].
#'
#' @param text The text of the chunk.
#'
#' @name AnthropicResponseTextChunk
#'
#' @export
AnthropicResponseTextChunk <- S7::new_class(
  "AnthropicResponseTextChunk",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    text = S7::class_character
  )
)

#' Anthropic Response Thinking
#'
#' An S7 class representing a thinking response from the Anthropic API,
#' inheriting from [StreamResponse].
#'
#' @param thinking The thinking of the response.
#' @param signature The signature of the response.
#'
#' @name AnthropicResponseThinking
#'
#' @export
#'
#' @seealso [set_thinking]
AnthropicResponseThinking <- S7::new_class(
  "AnthropicResponseThinking",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    thinking = S7::class_character,
    signature = S7::class_character
  )
)

#' Anthropic Response Thinking Chunk
#'
#' An S7 class representing a thinking chunk response from the Anthropic API,
#' inheriting from [StreamResponse].
#'
#' @param thinking The thinking of the chunk.
#'
#' @name AnthropicResponseThinkingChunk
#'
#' @export
AnthropicResponseThinkingChunk <- S7::new_class(
  "AnthropicResponseThinkingChunk",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    thinking = S7::class_character
  )
)

#' Anthropic Response Done
#'
#' An S7 class representing a done response from the Anthropic API,
#' inheriting from [StreamResponse].
#'
#' @param message The message of the response.
#' @param stop_reason The stop reason of the response.
#'
#' @name AnthropicResponseDone
#'
#' @export
AnthropicResponseDone <- S7::new_class(
  "AnthropicResponseDone",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    message = Message,
    stop_reason = S7::class_character
  )
)

#' Anthropic Response Error
#'
#' An S7 class representing an error response from the Anthropic API,
#' inheriting from [StreamResponse].
#'
#' @param type The type of the error.
#' @param message The message of the error.
#'
#' @name AnthropicResponseError
#'
#' @export
AnthropicResponseError <- S7::new_class(
  "AnthropicResponseError",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    type = S7::class_character,
    message = S7::class_character
  )
)

#' Anthropic Response Type Check
#'
#' Check if an object is an [AnthropicResponseToolCall] object.
#'
#' @param x An object.
#'
#' @name is_anthropic_response_check
#'
#' @export
is_anthropic_response_tool_call <- function(x) {
  S7::S7_inherits(x, AnthropicResponseToolCall)
}

#' @rdname is_anthropic_response_check
#' @export
is_anthropic_response_tool_called <- function(x) {
  S7::S7_inherits(x, AnthropicResponseToolCalled)
}

#' @rdname is_anthropic_response_check
#' @export
is_anthropic_response_text <- function(x) {
  S7::S7_inherits(x, AnthropicResponseText)
}

#' @rdname is_anthropic_response_check
#' @export
is_anthropic_response_text_chunk <- function(x) {
  S7::S7_inherits(x, AnthropicResponseTextChunk)
}

#' @rdname is_anthropic_response_check
#' @export
is_anthropic_response_done <- function(x) {
  S7::S7_inherits(x, AnthropicResponseDone)
}

#' @rdname is_anthropic_response_check
#' @export
is_anthropic_response_thinking <- function(x) {
  S7::S7_inherits(x, AnthropicResponseThinking)
}

#' @rdname is_anthropic_response_check
#' @export
is_anthropic_response_thinking_chunk <- function(x) {
  S7::S7_inherits(x, AnthropicResponseThinkingChunk)
}

#' @rdname is_anthropic_response_check
#' @export
is_anthropic_response_error <- function(x) {
  S7::S7_inherits(x, AnthropicResponseError)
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

S7::method(serialise, list(Anthropic, AnthropicResponseText)) <- function(
  client,
  x
) {
  list(type = "text", text = x@text)
}

S7::method(serialise, list(Anthropic, AnthropicResponseToolCall)) <- function(
  client,
  x
) {
  list(type = "tool_use", id = x@id, name = x@name, input = x@input)
}

S7::method(serialise, list(Anthropic, AnthropicResponseToolCalled)) <- function(
  client,
  x
) {
  list(
    type = "tool_used",
    id = x@call@id,
    call = serialise(client, x@call),
    input = serialise(client, x@result)
  )
}

S7::method(serialise, list(Anthropic, AnthropicResponseThinking)) <- function(
  client,
  x
) {
  list(type = "thinking", thinking = x@thinking, signature = x@signature)
}
