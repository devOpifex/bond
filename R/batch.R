BatchResponse <- S7::new_class(
  "BatchResponse"
)

batch <- S7::new_generic("batch", "x")

batch_get <- S7::new_generic("batch_get", c("x", "batch"))

batch_list <- S7::new_generic("batch_list", "x")
