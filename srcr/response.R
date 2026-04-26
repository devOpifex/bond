#' Response Item
#'
#' A S7 class representing a response item.
#' Intended for Tool Responses.
#'
#' @param type The type of the response item.
#'
#' @name ResponseItem
#'
#' @export
ResponseItem <- S7::new_class(
  "ResponseItem",
  package = "bond",
  properties = list(
    type = S7::class_character
  )
)

#' Response Item Text
#'
#' A S7 class representing a text response item.
#' Intended for Tool Responses.
#'
#' @param text The text of the response item.
#'
#' @name ResponseItemText
#'
#' @export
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

#' Tool Response
#'
#' A S7 class representing a tool response.
#' Intended for Tool Responses.
#'
#' @param content The content of the response.
#' @param is_error Whether the response is an error.
#'
#' @name ToolResponse
#'
#' @export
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

S7::method(serialise, list(Client, ResponseItemText)) <- function(client, x) {
  list(
    type = x@type,
    text = x@text
  )
}

S7::method(serialise, list(Client, ToolResponse)) <- function(client, x) {
  list(
    content = serialise(client, x@content),
    is_error = x@is_error
  )
}
