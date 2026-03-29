stream <- S7::new_generic("stream", "x")

StreamResponse <- S7::new_class("StreamResponse")

S7::method(serialise, StreamResponse) <- function(x) {
  S7::props(x)
}
