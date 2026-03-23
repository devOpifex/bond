ResponseItem <- S7::new_class(
  "ResponseItem",
  properties = list(
    type = S7::class_character
  )
)

ResponseItemText <- S7::new_class(
  "ResponseItemText",
  parent = ResponseItem,
  constructor = function(text) {
    S7::new_object(
      ResponseItem(type = "text"),
      text = text
    )
  },
  properties = list(
    text = S7::class_character
  )
)

ToolResponse <- S7::new_class(
  "ToolResponse",
  properties = list(
    content = S7::class_list,
    is_error = S7::class_logical
  ),
  constructor = function(content, is_error = FALSE) {
    S7::new_object(
      S7::S7_object(),
      content = content,
      is_error = is_error
    )
  },
  validator = function(self) {
    if (length(self@content) == 0L) {
      return("@content must have at least one item")
    }
  }
)

response_force <- S7::new_generic("response_force", "x")

S7::method(response_force, S7::class_any) <- function(x) {
  ToolResponse(list(ResponseItemText(as.character(x))))
}

S7::method(response_force, ToolResponse) <- function(x) {
  x
}

S7::method(response_force, ResponseItem) <- function(x) {
  ToolResponse(list(x))
}

S7::method(response_force, S7::new_S3_class("error")) <- function(x) {
  ToolResponse(list(ResponseItemText(x$message)), is_error = TRUE)
}

S7::method(serialise, ResponseItemText) <- function(x) {
  list(
    type = x@type,
    text = x@text
  )
}

S7::method(serialise, ToolResponse) <- function(x) {
  list(
    content = serialise(x@content),
    is_error = x@is_error
  )
}

ResponseToolCall <- S7::new_class(
  "ResponseToolCall",
  properties = list(
    id = S7::class_character,
    name = S7::class_character,
    input = S7::class_any
  )
)

ResponseToolCalled <- S7::new_class(
  "ResponseToolCalled",
  properties = list(
    call = ResponseToolCall,
    result = S7::class_any
  )
)

ResponseText <- S7::new_class(
  "ResponseText",
  properties = list(
    text = S7::class_character
  )
)

ResponseTextChunk <- S7::new_class(
  "ResponseTextChunk",
  properties = list(
    text = S7::class_character
  )
)

ResponseDone <- S7::new_class(
  "ResponseDone",
  properties = list(
    message = Message,
    stop_reason = S7::class_character
  )
)

is_reponse_tool_call <- function(x) {
  S7::S7_inherits(x, ResponseToolCall)
}

is_reponse_tool_called <- function(x) {
  S7::S7_inherits(x, ResponseToolCalled)
}

is_reponse_text <- function(x) {
  S7::S7_inherits(x, ResponseText)
}

is_reponse_text_chunk <- function(x) {
  S7::S7_inherits(x, ResponseTextChunk)
}

is_reponse_done <- function(x) {
  S7::S7_inherits(x, ResponseDone)
}

add_input <- S7::new_generic("add_input", "x")

S7::method(add_input, ResponseToolCall) <- function(x, input) {
  x@input <- paste0(x@input, input)
  invisible(x)
}

add_text <- S7::new_generic("add_text", "x")

S7::method(add_text, ResponseText) <- function(x, text) {
  x@text <- paste0(x@text, text)
  invisible(x)
}
