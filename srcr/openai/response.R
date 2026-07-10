#' OpenAI Response Text
#'
#' An S7 class representing a text response from the OpenAI API,
#' inheriting from [StreamResponse].
#'
#' @param content The content of the response.
#' @param reasoning_content The reasoning content of the response.
#'
#' @name OpenAIResponseText
#'
#' @export
OpenAIResponseText <- S7::new_class(
  "OpenAIResponseText",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    content = S7::class_character,
    reasoning_content = S7::new_union(S7::class_character, NULL)
  )
)

#' OpenAI Response Tool Call
#'
#' An S7 class representing a tool call response from the Anthropic API,
#' inheriting from [StreamResponse].
#'
#' @param id The ID of the tool call.
#' @param name The name of the tool call.
#' @param arguments The arguments of the tool call.
#' @param call The `OpenAIResponseToolCall` object.
#' @param result The result of the tool call.
#' @param calls List of `OpenAIResponseToolCall` objects.
#'
#' @name OpenAIResponseToolCall
#'
#' @export
OpenAIResponseToolCall <- S7::new_class(
  "OpenAIResponseToolCall",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    id = S7::class_character,
    name = S7::class_character,
    arguments = S7::class_any
  )
)

#' @rdname OpenAIResponseToolCall
#' @export
OpenAIResponseToolCalls <- S7::new_class(
  "OpenAIResponseToolCalls",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    calls = S7::class_list
  )
)

#' @rdname OpenAIResponseToolCall
OpenAIResponseToolCalled <- S7::new_class(
  "OpenAIResponseToolCalled",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    call = OpenAIResponseToolCall,
    result = S7::class_any
  )
)

#' OpenAI Response Tool Call Rejected
#'
#' An S7 class representing a tool call rejection response,
#' inheriting from [StreamResponse].
#'
#' @param call The tool call, an [OpenAIResponseToolCall] object.
#' @param content Content of the rejection.
#'
#' @name OpenAIResponseToolRejected
#'
#' @export
OpenAIResponseToolRejected <- S7::new_class(
  "OpenAIResponseToolRejected",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    call = OpenAIResponseToolCall,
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

OpenAIResponseTextChunk <- S7::new_class(
  "OpenAIResponseTextChunk",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    text = S7::class_character
  )
)

OpenAIResponseDone <- S7::new_class(
  "OpenAIResponseDone",
  parent = StreamResponse,
  package = "bond",
  properties = list(
    message = Message,
    stop_reason = S7::class_character
  )
)

#' Check Response Type
#'
#' Check if an object is an [OpenAIResponseText] object.
#'
#' @param x An object.
#'
#' @name is_openai_response
#'
#' @export
is_openai_response_text <- function(x) {
  S7::S7_inherits(x, OpenAIResponseText)
}

#' @rdname is_openai_response
#' @export
is_openai_response_text_chunk <- function(x) {
  S7::S7_inherits(x, OpenAIResponseTextChunk)
}

#' @rdname is_openai_response
#' @export
is_openai_response_tool_call <- function(x) {
  S7::S7_inherits(x, OpenAIResponseToolCall)
}

#' @rdname is_openai_response
#' @export
is_openai_response_done <- function(x) {
  S7::S7_inherits(x, OpenAIResponseDone)
}

