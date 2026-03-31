Graph <- S7::new_class(
  "Graph",
  properties = list(
    nodes = S7::class_list,
    edges = S7::class_list
  ),
  validator = function(self) {
    node_ids <- c()
    for (node in self@nodes) {
      if (length(node@id) != 1) {
        return("Node `id` must be a single string")
      }

      node_ids <- c(node_ids, node@id)
    }

    f <- Filter(Negate(is.null), c(ns, es))

    if (length(f) > 0) {
      return(f)
    }

    NULL
  }
)

Node <- S7::new_class(
  "Node",
  properties = list(
    id = S7::class_character,
    client = Client
  ),
  validator = function(self) {
    problems <- NULL

    if (length(self@id) != 1) {
      problems <- c(problems, "Node `id` must be a single string")
    }

    if (length(self@client) != 1) {
      problems <- c(problems, "Node `client` must be a single Client")
    }

    problems
  }
)

Edge <- S7::new_class(
  "Node",
  properties = list(
    from = Node,
    to = Node
  ),
  validator = function(self) {
    problems <- NULL

    if (length(self@from) != 1 || length(self@to) != 1) {
      problems <- c(problems, "Edge `from` and `to` must be single Nodes")
    }

    problems
  }
)

add_node <- S7::new_generic("add_node", c("graph", "node"))

S7::method(add_node, list(Graph, Node)) <- function(graph, node) {
  graph@nodes <- append(graph@nodes, node)
  invisible(graph)
}

S7::method(add_node, list(Graph, Client)) <- function(graph, node, id = NULL) {
  if (is.null(id)) {
    id <- node@name
  }

  if (is.null(id)) {
    id <- deparse(substitute(node))
  }

  node <- Node(id = id, client = node)
  graph@nodes <- append(graph@nodes, node)
  invisible(graph)
}

add_edge <- S7::new_generic("add_edge", c("graph", "edge"))

S7::method(add_edge, list(Graph, Edge)) <- function(graph, edge) {
  graph@edges <- append(graph@edges, edge)
  invisible(graph)
}
