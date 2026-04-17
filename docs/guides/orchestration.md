# Orchestration

Orchestration in bond is very simple in a way.

In most other frameworks you will be provided with an API to build graphs or workflows.
Bond somewhat simplifies this by providing an `Orchestrator` which consists of an 
entry point and a callback which manages the dispatch of messages to the graph.

## Components

### Function

You can use the `Function` component to create a function which can be called by the orchestrator.
This is useful where you want the output of an llm to be processed by a traditional function,
maybe before being sent to another llm.

### Client

The `Client` component is used to create a client which can be used to call the orchestrator.

## Orchestrator

The `Orchestrator` manages and orchestrates the flow of messages through the graph.
It is initialised with an entry point and an orchestrator function.
It may be confusing at first becasue there is no statically defined graph,
it's more like a dynamic graph.

The reason for this is that 1) it still allows for a statically defined graph, and 2) the orchestrator
function allows much more dynamic dispatching of messages which most useful graphs will require.
Think of this as building a graph using only conditional gates.

The orchestrator function is called with the current buffer of messages and the history of steps taken.
The orchestrator function should return a `Function`, or `Client` object, or `NULL`
if there is no more work to do.

You can always build static "edges" by simply looking up the last step (`steps[[length(steps)]]`)
and dispatching accordingly.

## Example

Below is an example that adds one or ten to a number depending on the difference between the number and 
target of 100.

```r
library(bond)

o <- Orchestrator()

add_one <- function(msgs) {
  x <- msgs[[length(msgs)]]@content
  MessageAssisstant(x + 1L)
}

add_one_f <- Function(
  name = "add_one",
  fn = add_one
)

add_ten <- function(msgs) {
  x <- msgs[[length(msgs)]]@content
  MessageAssisstant(x + 10L)
}

add_ten_f <- Function(
  name = "add_ten",
  fn = add_ten
)

orchestrator <- function(msg, steps) {
  target <- 100L

  diff <- target - msg@content

  cat("Diff: ", diff, "\n")

  # we're done!
  if (diff == 0) {
    return(NULL)
  }

  # if the diff is greater than 10, we add ten
  if (diff > 10) {
    return(add_ten_f)
  }

  # otherwise we add one
  add_one_f
}

o <- set_entry_point(o, add_one_f)
o <- set_orchestrator(o, orchestrator)

add(o, MessageUser(1L))

r <- send(o)

print(r)
```
