ResponseItem <- S7::new_class(
  "ResponseItem",
  package = "bond",
  properties = list(
    type = S7::class_character
  )
)

ResponseItemText <- S7::new_class(
  "ResponseItemText",
  package = "bond",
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
  package = "bond",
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
