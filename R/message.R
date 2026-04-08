USER <- "user"
ASSISSTANT <- "assistant"
DEVELOPER <- "developer"
SYSTEM <- "system"

#' Message
#'
#' An S7 class representing a message.
#'
#' @param role The role of the message.
#' @param content The content of the message.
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
MessageAssisstant <- S7::new_class(
  "MessageAssisstant",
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

S7::method(serialise, Message) <- function(x) {
  list(
    role = x@role,
    content = serialise(x@content)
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
