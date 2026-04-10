#' Send Messages and Handle Tool Calls.
#'
#' @param x The [Client] object.
#' @param ... Passed to methods.
#'
#' @return The result of the tool.
#'
#' @export
run <- S7::new_generic(name = "run", "x")
