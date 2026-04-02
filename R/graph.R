Graph <- S7::new_class(
  "Graph",
  properties = list(
    nodes = S7::class_list,
    edges = S7::class_list,
    messages = S7::class_environment
  ),
  constructor = function(nodes = list(), edges = list()) {
    S7::new_object(
      S7::S7_object(),
      nodes = nodes,
      edges = edges,
      messages = new.env(parent = emptyenv())
    )
  }
)

Node <- S7::new_class(
  "Node",
  properties = list(
    name = S7::class_character,
    client = Client | S7::class_function
  ),

  constructor = function(client, name = character()) {
    if (!length(name)) {
      name <- client@name
    }

    S7::new_object(
      S7::S7_object(),
      name = name,
      client = client
    )
  },
  validator = function(self) {
    problems <- NULL

    if (length(self@name) != 1) {
      problems <- c(problems, "Node `name` must be a single string")
    }

    if (length(self@client) != 1) {
      problems <- c(problems, "Node `client` must be a single Client")
    }

    problems
  }
)

Edge <- S7::new_class(
  "Edge",
  properties = list(
    from = S7::new_union(Node, NULL),
    to = S7::new_union(Node, NULL)
  )
)

EdgeConditional <- S7::new_class(
  "EdgeConditional",
  parent = Edge,
  properties = list(
    condition = S7::class_function
  ),
  validator = function(self) {
    problems <- NULL

    if (length(self@from) != 1 || length(self@to) != 1) {
      problems <- c(problems, "Edge `from` and `to` must be single Nodes")
    }

    if (!length(self@condition)) {
      problems <- c(problems, "Edge `condition` must be a function")
    }

    problems
  }
)

add_node <- S7::new_generic("add_node", c("graph", "node"))

S7::method(add_node, list(Graph, S7::class_any)) <- function(graph, node) {
  graph@nodes <- append(graph@nodes, node)
  invisible(graph)
}

get_node <- S7::new_generic("get_node", c("graph", "name"))

S7::method(get_node, list(Graph, S7::class_character)) <- function(
  graph,
  name
) {
  n <- graph@nodes |>
    Filter(\(node) node@name == name, x = _)

  if (!length(n)) {
    return()
  }

  n[[1]]
}

has_node <- S7::new_generic("has_node", c("graph", "name"))

S7::method(has_node, list(Graph, S7::class_character)) <- function(
  graph,
  name
) {
  get_node(graph, name) |> length() |> as.logical()
}

S7::method(add, list(Graph, Edge)) <- function(x, object) {
  if (!is.null(object@from) && !has_node(x, object@from@name)) {
    x <- add_node(x, object@from)
  }

  if (!is.null(object@to) && !has_node(x, object@to@name)) {
    x <- add_node(x, object@to)
  }

  x@edges <- append(x@edges, object)

  invisible(x)
}

S7::method(add, list(Graph, Message)) <- function(x, object) {
  cat("TODO: add message\n")
  entry_point <- get_entry_point(x)
  add(entry_point@client, object)
  invisible(x)
}

S7::method(send, Graph) <- function(x) {
  cat("TODO: send messages\n")
  entry_point <- get_entry_point(x)
  send(entry_point@client)
}

get_entry_point <- S7::new_generic("get_entry_point", "x")

S7::method(get_entry_point, Graph) <- function(x) {
  e <- x@edges |>
    Filter(\(edge) is.null(edge@from), x = _) |>
    unlist()

  if (!length(e)) {
    stop("No entry point found")
  }

  e[[1]]@to
}
