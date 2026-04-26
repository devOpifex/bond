USER <- "user"
ASSISSTANT <- "assistant"
DEVELOPER <- "developer"
SYSTEM <- "system"
TOOL <- "tool"

#' Message
#'
#' An S7 class representing a message.
#'
#' @param role The role of the message.
#' @param content The content of the message.
#' @param tool_call_id The ID of the tool call.
#'
#' @name Message
#'
#' @export
Message <- S7::new_class(
  "Message",
  package = "bond",
  properties = list(
    role = S7::class_character,
    content = S7::class_any
  )
)

#' @rdname Message
#' @export
MessageUser <- S7::new_class(
  "MessageUser",
  package = "bond",
  parent = Message,
  constructor = function(content = NULL) {
    S7::new_object(
      Message(USER, content)
    )
  }
)

#' @rdname Message
#' @export
MessageTool <- S7::new_class(
  "MessageTool",
  package = "bond",
  parent = Message,
  properties = list(
    tool_call_id = S7::class_character
  ),
  constructor = function(content = NULL, tool_call_id = NULL) {
    S7::new_object(
      Message(TOOL, content),
      tool_call_id = tool_call_id
    )
  }
)

#' @rdname Message
#' @export
MessageAssistant <- S7::new_class(
  "MessageAssistant",
  package = "bond",
  parent = Message,
  constructor = function(content = NULL) {
    S7::new_object(
      Message(ASSISSTANT, content)
    )
  }
)

#' @rdname Message
#' @export
MessageDeveloper <- S7::new_class(
  "MessageDeveloper",
  package = "bond",
  parent = Message,
  constructor = function(content = NULL) {
    S7::new_object(
      Message(DEVELOPER, content)
    )
  }
)

S7::method(serialise, list(Client, Message)) <- function(client, x) {
  list(
    role = x@role,
    content = serialise(client, x@content)
  )
}

S7::method(serialise, list(Client, MessageTool)) <- function(client, x) {
  list(
    role = x@role,
    content = serialise(client, x@content),
    tool_call_id = x@tool_call_id
  )
}

#' Clear Messages
#'
#' A S7 generic for clearing the messages.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param ... ignored
#'
#' @export
clear_messages <- S7::new_generic("clear_messages", "x")

S7::method(clear_messages, Client) <- function(x, ...) {
  x@.env$messages <- list()
  invisible(x)
}

#' Get Messages
#'
#' A S7 generic for getting the messages.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param ... ignored
#'
#' @export
get_messages <- S7::new_generic("get_messages", "x")

S7::method(get_messages, Client) <- function(x, ...) {
  x@.env$messages
}

#' Set Messages
#'
#' A S7 generic for setting the messages.
#' Note that this will clear history.
#' Intended for things like compaction.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param ... Passed to methods.
#'
#' @export
set_messages <- S7::new_generic("set_messages", "x")

S7::method(set_messages, Client) <- function(x, messages) {
  x@.env$messages <- messages
  invisible(x)
}
