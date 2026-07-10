# Orchestration

Orchestration in bond is very simple in a way.

In most other frameworks you will be provided with an API to build graphs or workflows.
Bond somewhat simplifies this by providing an `Orchestrator` which consists of an 
entry point and a callback which manages the dispatch of messages to the graph.

Use this when *you* want to decide the route in R. When you want the model to
decide, use [multi-agent](/guides/multi.md) sub-agents instead.

## Components

### Function

You can use the `Function` component to create a function which can be called by the orchestrator.
This is useful where you want the output of an llm to be processed by a traditional function,
maybe before being sent to another llm.

```r
add_one_f <- Function(
  name = "add_one",
  fn = function(msgs) {
    x <- msgs[[length(msgs)]]@content
    MessageAssistant(x + 1L)
  }
)
```

The `fn` receives the node's accumulated list of messages and must return a
`Message`. The `name` is what shows up in the step trace.

### Client

The `Client` component is used to create a client which can be used to call the orchestrator.
Any `Anthropic()` or `OpenAI()` client is a valid node.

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

### The loop

`send(orchestrator)` runs this, and nothing more:

1. Send the entry point. Its result becomes the **buffer**.
2. Record a step.
3. Call `orchestrator(buffer, steps)`.
4. If it returned a `Client` or a `Function`, feed the buffer into that node,
   send it, record a step, and go back to 3.
5. Otherwise stop and return the buffer.

So the router's return value is the edge. Return a node to continue, `NULL` to
halt. The `steps` argument is the accumulated trace, which is what lets you
write conditional edges based on where you have already been.

## Example

Below is an example that adds one or ten to a number depending on the difference between the number and 
target of 100.

```r
library(bond)

o <- Orchestrator()

add_one <- function(msgs) {
  x <- msgs[[length(msgs)]]@content
  MessageAssistant(x + 1L)
}

add_one_f <- Function(
  name = "add_one",
  fn = add_one
)

add_ten <- function(msgs) {
  x <- msgs[[length(msgs)]]@content
  MessageAssistant(x + 10L)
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

`set_entry_point()` and `set_orchestrator()` are copy-on-modify, hence the
`o <-`. `add(o, MessageUser(1L))` forwards the message to the entry point's
history and mutates in place, hence no assignment. See
[Clients](/guides/clients.md).

## Inspecting the trace

The steps taken are recorded on the orchestrator's environment:

```r
print(o@.env$steps)
```

Each entry is a `Step` with the node's `name` and its class, in execution
order. This is the same list handed to your router as `steps`, which is how you
branch on history:

```r
orchestrator <- function(msg, steps) {
  last <- steps[[length(steps)]]

  if (last@name == "add_ten") {
    return(add_one_f)
  }

  add_ten_f
}
```
