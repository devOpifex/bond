Client <- S7::new_class(
  "Client",
  properties = list(
    base_url = S7::class_character,
    messages = S7::class_list,
    version = S7::class_character,
    api_key = S7::class_character,
    model = S7::class_character
  )
)
