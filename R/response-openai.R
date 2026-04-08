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
