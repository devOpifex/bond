Client <- S7::new_class(
  "Client",
  properties = list(
    name,
    base_url = base_url,
    messages = list()
  )
)
