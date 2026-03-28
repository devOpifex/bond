BatchResponse <- S7::new_class(
  "BatchResponse"
)

BatchStreamResponse <- S7::new_class(
  "BatchStreamResponse"
)

batch <- S7::new_generic("batch", "x")

batch_get <- S7::new_generic("batch_get", c("x", "batch"))

batch_list <- S7::new_generic("batch_list", "x")

batch_cancel <- S7::new_generic("batch_cancel", c("x", "batch"))

batch_delete <- S7::new_generic("batch_delete", c("x", "batch"))

batch_results_stream <- S7::new_generic("batch_results_stream", c("x", "batch"))
